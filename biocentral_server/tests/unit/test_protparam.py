import pytest

from biocentral_server.proteins.protparam import calculate_protparam

# ColH, Expasy ProtParam reference values
COLH = (
    "MKRKCLSKRLMLAITMATIFTVNSTLPIYAAVDKNNATAAVQNESKRYTVSYLKTLNYYDLVDLLVKTEIENLPDLFQYSSDAKEFYGNKTRMSFIMDEIGRRAPQYTEI"
    "DHKGIPTLVEVVRAGFYLGFHNKELNEINKRSFKERVIPSILAIQKNPNFKLGTEVQDKIVSATGLLAGNETAPPEVVNNFTPILQDCIKNIDRYALDDLKSKALFNVLA"
    "APTYDITEYLRATKEKPENTPWYGKIDGFINELKKLALYGKINDNNSWIIDNGIYHIAPLGKLHSNNKIGIETLTEVMKVYPYLSMQHLQSADQIKRHYDSKDAEGNKIP"
    "LDKFKKEGKEKYCPKTYTFDDGKVIIKAGARVEEEKVKRLYWASKEVNSQFFRVYGIDKPLEEGNPDDILTMVIYNSPEEYKLNSVLYGYDTNNGGMYIEPEGTFFTYER"
    "EAQESTYTLEELFRHEYTHYLQGRYAVPGQWGRTKLYDNDRLTWYEEGGAELFAGSTRTSGILPRKSIVSNIHNTTRNNRYKLSDTVHSKYGASFEFYNYACMFMDYMYN"
    "KDMGILNKLNDLAKNNDVDGYDNYIRDLSSNYALNDKYQDHMQERIDNYENLTVPFVADDYLVRHAYKNPNEIYSEISEVAKLKDAKSEVKKSQYFSTFTLRGSYTGGAS"
    "KGKLEDQKAMNKFIDDSLKKLDTYSWSGYKTLTAYFTNYKVDSSNRVTYDVVFHGYLPNEGDSKNSLPYGKINGTYKGTEKEKIKFSSEGSFDPDGKIVSYEWDFGDGNK"
    "SNEENPEHSYDKVGTYTVKLKVTDDKGESSVSTTTAEIKDLSENKLPVIYMHVPKSGALNQKVVFYGKGTYDPDGSIAGYQWDFGDGSDFSSEQNPSHVYTKKGEYTVTL"
    "RVMDSSGQMSEKTMKIKITDPVYPIGTEKEPNNSKETASGPIVPGIPVSGTIENTSDQDYFYFDVITPGEVKIDINKLGYGGATWVVYDENNNAVSYATDDGQNLSGKFK"
    "ADKPGRYYIHLYMFNGSYMPYRINIEGSVGR"
)


def test_colh_matches_expasy():
    r = calculate_protparam(COLH)
    assert r.length == 1021 and r.n_analyzed == 1021
    # Biopython uses a slightly different average residue mass table than Expasy (~12 ppm)
    assert r.molecular_weight == pytest.approx(116377.48, abs=2.0)
    assert r.theoretical_pi == pytest.approx(5.82, abs=0.01)
    assert (r.n_negative, r.n_positive) == (142, 128)
    assert r.formula == "C5220H7993N1353O1617S25" and r.n_atoms == 16208
    assert r.extinction_cystines.coefficient == 165970
    assert r.extinction_reduced.coefficient == 165720
    assert r.extinction_cystines.abs_01_percent == pytest.approx(1.426, abs=0.001)
    assert r.n_terminal_residue == "M"
    assert r.half_life_mammalian.hours == 30 and not r.half_life_mammalian.is_lower_bound
    assert r.half_life_yeast.hours == 20 and r.half_life_yeast.is_lower_bound
    assert r.half_life_e_coli.hours == 10 and r.half_life_e_coli.is_lower_bound
    assert r.instability_index == pytest.approx(35.44, abs=0.01) and r.is_stable
    assert r.aliphatic_index == pytest.approx(70.93, abs=0.01)
    assert r.gravy == pytest.approx(-0.672, abs=0.001)
    assert r.composition["A"].count == 49 and r.composition["A"].percent == 4.8
    assert r.composition["X"].count == 0


def test_ambiguous_residues_are_skipped_but_reported():
    r = calculate_protparam("MKTAYIAKQRXXBZ")
    assert r.length == 14 and r.n_analyzed == 10
    assert r.composition["X"].count == 2 and r.composition["X"].percent == 14.3
    assert r.composition["B"].count == 1 and r.composition["Z"].count == 1
    assert r.molecular_weight == pytest.approx(calculate_protparam("MKTAYIAKQR").molecular_weight)


def test_only_ambiguous_sequence_is_rejected():
    with pytest.raises(ValueError):
        calculate_protparam("XXXXXXXX")
