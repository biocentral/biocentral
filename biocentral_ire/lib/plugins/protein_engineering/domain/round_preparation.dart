import 'dart:math';

import 'package:biocentral/plugins/protein_engineering/domain/mutation_descriptor.dart';
import 'package:biocentral/plugins/protein_engineering/domain/sequence_validation.dart';
import 'package:biocentral/plugins/protein_engineering/model/engineering_campaign.dart';
import 'package:biocentral_api/biocentral_api.dart';
import 'package:built_collection/built_collection.dart';

const int engineeringDefaultNMutations = 1000;
const int engineeringDefaultNSubstitutions = 1;

/// Prepares the campaign config for a round, including the current restrictions.
ActiveLearningEngineeringCampaignConfig prepareRoundCampaignConfig(EngineeringCampaign campaign) {
  if (!hasAllowedSubstitution(campaign)) {
    throw const FormatException('The amino acid restrictions exclude every possible substitution.');
  }
  final exclusions = campaign.aminoAcidRestrictions.toSubstitutionExclusions();
  return campaign.config.rebuild((builder) {
    // Delta embeddings did not improve results in testing (if I remember the meeting correctly)
    builder.useDeltaEmbeddings = false;
    if (exclusions == null) {
      builder.excludedSubstitutions = null;
    } else {
      builder.excludedSubstitutions.replace(exclusions);
    }
  });
}

/// Prepares measured training data and parameters for backend mutant generation.
ActiveLearningEngineeringIterationConfig prepareRoundIterationConfig({
  required EngineeringCampaign campaign,
  required List<String> baseSequences,
  required int nSuggestions,
  required double coefficient,
  required int nMutations,
  required int nSubstitutions,
}) {
  if (baseSequences.isEmpty) throw const FormatException('Choose at least one starting sequence.');
  if (baseSequences.any(
    (sequence) => sequence.length != campaign.wildtypeSequence.length || findInvalidResidueIndex(sequence) != null,
  )) {
    throw const FormatException('Starting sequences must contain standard amino acids and match the wildtype length.');
  }
  if (nSuggestions < 1 || !coefficient.isFinite || coefficient < 0 || coefficient > 1) {
    throw const FormatException('Invalid suggestion count or exploration coefficient.');
  }
  if (nSubstitutions < 1) throw const FormatException('Each candidate needs at least one substitution.');
  if (nMutations < nSuggestions) {
    throw const FormatException('Score at least as many candidates per round as variants you want suggested.');
  }
  final measured = campaign.measurements.values.where((value) => value.fitness != null).toList();
  if (measured.isEmpty) throw const FormatException('Enter at least one measured fitness before running a round.');
  final trainingData = measured.map((value) {
    final descriptor = wildtypeRelativeDescriptor(campaign.wildtypeSequence, value.sequence);
    if (descriptor != null) checkAscendingPositions(descriptor);
    return SequenceData(
      (builder) => builder
        ..seqId = descriptor ?? value.seqId
        ..seq = value.sequence
        ..set_ = 'train'
        ..label = value.fitness.toString(),
    );
  }).toList();
  return ActiveLearningEngineeringIterationConfig(
    (builder) => builder
      ..iteration = campaign.rounds.length + 1
      ..baseSequences = ListBuilder(baseSequences.toSet())
      ..trainingData = ListBuilder(trainingData)
      ..coefficient = coefficient
      ..nSuggestions = nSuggestions
      ..nMutations = nMutations
      ..nSubstitutions = nSubstitutions,
  );
}

/// Returns whether the restrictions leave at least one substitution.
bool hasAllowedSubstitution(EngineeringCampaign campaign) {
  final restrictions = campaign.aminoAcidRestrictions;
  final wildtype = campaign.wildtypeSequence;
  for (var index = 0; index < wildtype.length; index++) {
    final excluded = restrictions.excludedAt(index + 1);
    if (standardAminoAcids.any((aminoAcid) => aminoAcid != wildtype[index] && !excluded.contains(aminoAcid))) {
      return true;
    }
  }
  return false;
}

/// Throws a [FormatException] if the round cannot generate as many new variants as it requests.
void checkReachableCandidates(
  ActiveLearningEngineeringCampaignConfig campaignConfig,
  ActiveLearningEngineeringIterationConfig iterationConfig,
) {
  final nSuggestions = iterationConfig.nSuggestions;
  final nMutations = iterationConfig.nMutations ?? engineeringDefaultNMutations;
  final reachable = countReachableCandidates(campaignConfig, iterationConfig, limit: max(nSuggestions, nMutations));
  final available =
      'Only $reachable new variants can be generated from the chosen starting sequences with the current settings';
  if (reachable < nSuggestions) throw FormatException('$available, but $nSuggestions suggestions were requested.');
  if (reachable < nMutations) throw FormatException('$available, but a round scores $nMutations.');
}

/// Returns how many distinct new variants a round can generate, counting at most [limit].
int countReachableCandidates(
  ActiveLearningEngineeringCampaignConfig campaignConfig,
  ActiveLearningEngineeringIterationConfig iterationConfig, {
  required int limit,
}) {
  final wildtype = campaignConfig.wildtypeSequence;
  final space = _designSpace(wildtype, campaignConfig.excludedSubstitutions);
  final bases = (iterationConfig.baseSequences?.toSet() ?? {wildtype}).toList();
  final nSubstitutions = iterationConfig.nSubstitutions ?? engineeringDefaultNSubstitutions;
  final excluded = {wildtype, for (final data in iterationConfig.trainingData) data.seq};

  // A single base reaching the limit settles it; otherwise every base is small enough to enumerate.
  for (final base in bases) {
    final excludedNeighbours = excluded.where((sequence) => _isNeighbour(base, sequence, space, nSubstitutions));
    if (_neighbourCount(base, space, nSubstitutions) - BigInt.from(excludedNeighbours.length) >= BigInt.from(limit)) {
      return limit;
    }
  }
  final reachable = <String>{};
  for (final base in bases) {
    _addNeighbours(base, space, nSubstitutions, reachable);
  }
  reachable.removeAll(excluded);
  return min(reachable.length, limit);
}

/// Residues each 0-based position may take, leaving out positions without any allowed substitution.
Map<int, Set<String>> _designSpace(String wildtype, SubstitutionExclusions? exclusions) {
  final space = <int, Set<String>>{};
  for (var index = 0; index < wildtype.length; index++) {
    final excluded = '${exclusions?.everywhere ?? ''}${exclusions?.atPositions?['${index + 1}'] ?? ''}';
    final allowed = standardAminoAcids.where((residue) => residue != wildtype[index] && !excluded.contains(residue));
    if (allowed.isNotEmpty) space[index] = {wildtype[index], ...allowed};
  }
  return space;
}

BigInt _neighbourCount(String base, Map<int, Set<String>> space, int nSubstitutions) {
  final counts = List.filled(nSubstitutions + 1, BigInt.zero)..[0] = BigInt.one;
  for (final MapEntry(key: index, value: residues) in space.entries) {
    final alternatives = BigInt.from(residues.length - (residues.contains(base[index]) ? 1 : 0));
    for (var k = nSubstitutions; k > 0; k--) {
      counts[k] += counts[k - 1] * alternatives;
    }
  }
  return counts[nSubstitutions];
}

bool _isNeighbour(String base, String sequence, Map<int, Set<String>> space, int nSubstitutions) {
  var differences = 0;
  for (var index = 0; index < base.length; index++) {
    if (base[index] == sequence[index]) continue;
    if (!(space[index]?.contains(sequence[index]) ?? false) || ++differences > nSubstitutions) return false;
  }
  return differences == nSubstitutions;
}

void _addNeighbours(String base, Map<int, Set<String>> space, int nSubstitutions, Set<String> into) {
  final positions = space.keys.toList()..sort();
  final residues = base.split('');
  void visit(int start, int remaining) {
    if (remaining == 0) {
      into.add(residues.join());
      return;
    }
    for (var i = start; i <= positions.length - remaining; i++) {
      final index = positions[i];
      for (final residue in space[index]!) {
        if (residue == base[index]) continue;
        residues[index] = residue;
        visit(i + 1, remaining - 1);
      }
      residues[index] = base[index];
    }
  }

  visit(0, nSubstitutions);
}
