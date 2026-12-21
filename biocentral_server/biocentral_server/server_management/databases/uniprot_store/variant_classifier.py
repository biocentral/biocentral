from __future__ import annotations

import logging
from functools import lru_cache
from typing import Dict, List

from biotrainer_core.data_classes import VariantSourceAnnotation, VariantSource, VariantEffectAnnotation, VariantEffect

logger = logging.getLogger(__name__)

# Probability above which a question is answered with "yes"
_THRESHOLD = 0.5

_QUESTIONS_FUNCTION = {
    VariantEffect.detrimental: "Does the statement describe a loss, reduction or abolishment of activity or function?",
    VariantEffect.beneficial: "Does the statement describe an increase or gain of activity or function?",
    VariantEffect.neutral: "Does the statement describe no change or a wild-type-like activity or function?",
}

_QUESTIONS_CLINICAL = {
    VariantEffect.pathogenic: "Does the statement describe a pathogenic variant?",
    VariantEffect.likely_pathogenic: "Does the statement describe a likely pathogenic variant?",
    VariantEffect.uncertain_significance: "Does the statement describe a variant of uncertain significance?",
    VariantEffect.likely_benign: "Does the statement describe a likely benign variant?",
    VariantEffect.benign: "Does the statement describe a benign variant?",
}


class VariantClassifier:

    def __init__(self, router):
        self._router = router

    @classmethod
    def initialize(cls):
        logger.info("Initializing variant classifier..")
        from laya import Router
        router = Router()
        logger.info("Variant classifier initialized.")
        return cls(router)

    @lru_cache(maxsize=8192)
    def classify_effect_annotation(self, source_annotation: VariantSourceAnnotation, description: str) -> VariantEffectAnnotation:
        """Classify the effect of a variant (on enzymatic activity or function) from its plain UniProt annotation"""
        if not description or not description.strip():
            return VariantEffectAnnotation(effect=VariantEffect.unknown, score=1.0)

        questions = {}
        if source_annotation.source == VariantSource.experimental:
            questions = _QUESTIONS_FUNCTION
        elif source_annotation.source == VariantSource.predicted:
            questions = {**_QUESTIONS_FUNCTION, **_QUESTIONS_CLINICAL}
        else:
            questions = _QUESTIONS_CLINICAL

        questions_to_model = {
            effect.value: {"type": "noul", "instructions": question} for effect, question in questions.items()
        }

        result = self._router.predict(description, questions_to_model)
        probabilities: List[tuple] = [
            (result["answers"][effect]["noul"], effect) for effect in questions_to_model
        ]
        best_probability, best_effect = max(probabilities, key=lambda x: x[0])
        result_effect = best_effect if best_probability > _THRESHOLD else VariantEffect.unknown
        return VariantEffectAnnotation(effect=result_effect, score=best_probability)
