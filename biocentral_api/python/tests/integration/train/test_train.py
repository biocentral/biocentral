import unittest
from unittest import mock

from ...utils import create_random_sequence
from biocentral_api import CommonEmbedder, SequenceData, Protocol
from biocentral_api._generated import BiocentralServiceApi
from biocentral_api.clients.tasks import BiocentralServerTask


class TestTrainAndInference(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        from tests.integration.conftest import _make_api, _wait_or_skip

        cls.api = _wait_or_skip(_make_api())

    def test_train_then_infer(self):
        config = {
            "embedder_name": CommonEmbedder.ONE_HOT_ENCODING,
            "model_choice": "FNN",
            "protocol": Protocol.sequence_to_class,
        }

        training_data = [
            SequenceData(
                seq_id="Seq1", seq="MMALSLALM", label="Membrane", set="train", mask=None
            ),
            SequenceData(
                seq_id="Seq2", seq="PRTEIN", label="Membrane", set="train", mask=None
            ),
            SequenceData(
                seq_id="Seq3", seq="PRT", label="Soluble", set="train", mask=None
            ),
            SequenceData(
                seq_id="Seq4", seq="SEQWENCE", label="Membrane", set="val", mask=None
            ),
            SequenceData(
                seq_id="Seq5", seq="PRTE", label="Soluble", set="val", mask=None
            ),
            SequenceData(
                seq_id="Seq6", seq="MMALSM", label="Membrane", set="test", mask=None
            ),
            SequenceData(
                seq_id="Seq7", seq="PRSEQ", label="Soluble", set="test", mask=None
            ),
            SequenceData(
                seq_id="Seq8", seq=create_random_sequence(), label="Soluble", set="test", mask=None
            ),
        ]

        training_result = self.api.train(
            config=config, training_data=training_data
        ).run_with_progress()
        model_hash = training_result.derived_values.model_hash or ""
        self.assertTrue(len(model_hash) > 0, "Training did not return a model hash")

        inference_data = {
            "Seq8": "PRTPRT",
            "Seq9": "SEQPRT",
            "Seq10": create_random_sequence(length=8),
        }

        inference_result = self.api.inference(
            model_hash=model_hash, inference_data=inference_data
        ).run_with_progress()
        prediction_keys = [pred.seq_id for pred in inference_result.predictions]
        self.assertEqual(set(prediction_keys), set(inference_data.keys()))
        for pred in inference_result.predictions:
            self.assertTrue(len(pred.seq_id) > 0)
            self.assertTrue(pred.prediction is not None)

    def test_training_survives_lost_responses(self):
        """Every other poll loses its response after the server has counted its updates."""
        training_data = [
            SequenceData(
                seq_id=f"Seq{i}",
                seq=create_random_sequence(length=10),
                label="Membrane" if i % 2 else "Soluble",
                set=("train", "val", "test")[i // 2 if i < 6 else i % 3],
                mask=None,
            )
            for i in range(24)
        ]
        config = {
            "embedder_name": CommonEmbedder.ONE_HOT_ENCODING,
            "model_choice": "FNN",
            "protocol": Protocol.sequence_to_class,
            "num_epochs": 100,
        }

        poll = BiocentralServiceApi.task_status_api_v1_biocentral_service_task_status_task_id_get
        polls = []

        def poll_losing_every_other_response(api, task_id):
            response = poll(api, task_id)
            polls.append(task_id)
            if len(polls) % 2 == 1:
                raise ConnectionError("response lost")
            return response

        task = self.api.train(config=config, training_data=training_data)
        epochs, bars = [], []
        update_tqdm = task.dto_handler.update_tqdm

        def record_epochs(dtos, pbar):
            for dto in dtos:
                update = dto.biotrainer_update
                if update is not None and update.training_iteration is not None:
                    epochs.append(update.training_iteration[1].epoch)
            bars.append(pbar)
            return update_tqdm(dtos, pbar)

        with (
            mock.patch.object(
                BiocentralServiceApi,
                "task_status_api_v1_biocentral_service_task_status_task_id_get",
                new=poll_losing_every_other_response,
            ),
            mock.patch.object(task.dto_handler, "update_tqdm", new=record_epochs),
            mock.patch.object(BiocentralServerTask, "TIMEOUT", 0.05),
        ):
            training_result = task.run_with_progress()

        self.assertGreater(
            len(polls) // 2,
            BiocentralServerTask.MAX_CONSECUTIVE_FAILURES,
            "Too few lost responses to test the failure limit",
        )
        self.assertTrue(training_result.derived_values.model_hash)
        # Updates of lost responses come again with the next poll: replayed, but none missing
        self.assertEqual(set(epochs), set(range(max(epochs) + 1)))
        self.assertEqual(bars[-1].n, max(epochs) + 1)


if __name__ == "__main__":
    unittest.main()
