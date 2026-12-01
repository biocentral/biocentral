import io
import os
import unittest
from unittest import mock

from biotrainer_core.data_classes import (
    BiotrainerModelResult,
    BiotrainerModelUpdate,
    EpochMetrics,
)
from tqdm.auto import tqdm

from biocentral_api import BiocentralAPI, batched
from biocentral_api._generated import (
    BiocentralServiceApi,
    TaskDTO,
    TaskStatus,
    TaskStatusResponse,
)
from biocentral_api._generated.rest import should_bypass_proxies
from biocentral_api.clients.custom_models_client import _TrainingDTOHandler
from biocentral_api.clients.tasks import BiocentralServerTask, DTOHandler


class TestProxyConfig(unittest.TestCase):
    """_make_configuration wires the proxy from the env (the chokepoint both the
    client and health-check paths use)."""

    PROXY = "http://proxy.example:8080"
    cases = [
        ("https from env", {"HTTPS_PROXY": PROXY}, "https://example.org", PROXY),
        ("no env", {}, "https://example.org", None),
        (
            "NO_PROXY bypass",
            {"HTTPS_PROXY": PROXY, "NO_PROXY": "example.org"},
            "https://example.org",
            None,
        ),
        (
            "scheme mismatch (https proxy, http url)",
            {"HTTPS_PROXY": PROXY},
            "http://localhost:9540",
            None,
        ),
    ]

    def test_proxy_from_env(self):
        for name, env, url, expected in self.cases:
            with self.subTest(name), mock.patch.dict(os.environ, env, clear=True):
                configuration = BiocentralAPI._make_configuration(url=url)
                effective_proxy = (
                    configuration.proxy
                    if configuration.proxy
                    and not should_bypass_proxies(
                        configuration.host, configuration.no_proxy or ""
                    )
                    else None
                )

                self.assertEqual(effective_proxy, expected)


class TestBatching(unittest.TestCase):
    def test_batching(self):
        normal_case = [1, 2, 3, 4, 5]
        limit = 2
        batches = list(batched(normal_case, limit))
        self.assertEqual(len(batches), 3)
        self.assertEqual(batches[0], [1, 2])
        self.assertEqual(batches[1], [3, 4])
        self.assertEqual(batches[2], [5])

        empty_case = []
        batches = list(batched(empty_case, limit))
        self.assertEqual(len(batches), 0)

        large_case = list(range(1001))
        limit = 1000
        batches = list(batched(large_case, limit))
        self.assertEqual(len(batches), 2)
        self.assertEqual(len(batches[0]), 501)
        self.assertEqual(len(batches[1]), 500)

        limit = 2000
        batches = list(batched(large_case, limit))
        self.assertEqual(len(batches), 1)
        self.assertEqual(len(batches[0]), 1001)

        single_item_case = [42]
        limit = 1
        batches = list(batched(single_item_case, limit))
        self.assertEqual(len(batches), 1)
        self.assertEqual(batches[0], [42])

        exact_fit_case = [1, 2, 3, 4, 5, 6]
        limit = 3
        batches = list(batched(exact_fit_case, limit))
        self.assertEqual(len(batches), 2)
        self.assertEqual(batches[0], [1, 2, 3])
        self.assertEqual(batches[1], [4, 5, 6])

        small_limit_case = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
        limit = 1
        batches = list(batched(small_limit_case, limit))
        self.assertEqual(len(batches), 10)
        self.assertEqual(batches[0], [1])
        self.assertEqual(batches[9], [10])

        large_limit_case = [1, 2, 3]
        limit = 100
        batches = list(batched(large_limit_case, limit))
        self.assertEqual(len(batches), 1)
        self.assertEqual(batches[0], [1, 2, 3])


class TestPerplexityClient(unittest.TestCase):
    def test_perplexity_dto_handler(self):
        from biocentral_api.clients.proteins_client import _PerplexityDTOHandler
        from biocentral_api._generated.models import TaskDTO, TaskStatus, PerplexityResult, ZeroShotMethod

        handler = _PerplexityDTOHandler()
        perp_res = PerplexityResult(method=ZeroShotMethod.PERPLEXITY, seq2perplexity={"seq1": 1.23})
        dtos = [
            TaskDTO(status=TaskStatus.FINISHED, perplexity_result=perp_res)
        ]
        result = handler.handle_result(dtos)
        self.assertEqual(result, perp_res)

        pending_dtos = [TaskDTO(status=TaskStatus.PENDING)]
        self.assertIsNone(handler.handle_result(pending_dtos))

    def test_biocentral_api_perplexity(self):
        from biocentral_api import BiocentralAPI
        api = BiocentralAPI(fixed_server_url="http://localhost:9540", local_only=True)
        with mock.patch("biocentral_api.clients.proteins_client.ProteinsClient.perplexity") as mock_perp:
            mock_perp.return_value = "mock_task"
            task = api.perplexity({"seq1": "MKTL"}, "facebook/esm2_t6_8M_UR50D")
            self.assertEqual(task, "mock_task")
            mock_perp.assert_called_once()


class TestTypeMappings(unittest.TestCase):
    def test_biotrainer_core_type_identity(self):
        import biocentral_api
        import biocentral_api._generated as gen
        import biocentral_api._generated.models as models
        import biotrainer_core.data_classes as core_dc

        # Ensure types exported at top-level biocentral_api match biotrainer_core exactly
        self.assertIs(biocentral_api.SequenceData, core_dc.SequenceData)
        self.assertIs(biocentral_api.Protocol, core_dc.Protocol)
        self.assertIs(biocentral_api.ZeroShotMethod, core_dc.ZeroShotMethod)
        self.assertIs(biocentral_api.BiotrainerModelResult, core_dc.BiotrainerModelResult)
        self.assertIs(biocentral_api.BiotrainerInferenceResult, core_dc.BiotrainerInferenceResult)
        self.assertIs(biocentral_api.BiotrainerModelUpdate, core_dc.BiotrainerModelUpdate)
        self.assertIs(biocentral_api.BiotrainerPrediction, core_dc.BiotrainerPrediction)
        self.assertIs(biocentral_api.TrainingResult, core_dc.TrainingResult)
        self.assertIs(biocentral_api.TestResult, core_dc.TestResult)
        self.assertIs(biocentral_api.DerivedValues, core_dc.DerivedValues)
        self.assertIs(biocentral_api.EpochMetrics, core_dc.EpochMetrics)
        self.assertIs(biocentral_api.BootstrappedMetric, core_dc.BootstrappedMetric)
        self.assertIs(biocentral_api.MetricEstimate, core_dc.MetricEstimate)
        self.assertIs(biocentral_api.EmbeddingStats, core_dc.EmbeddingStats)
        self.assertIs(biocentral_api.Mutation, core_dc.Mutation)

        # Ensure types in models/__init__.py and _generated/__init__.py match
        self.assertIs(models.TrainingResult, core_dc.TrainingResult)
        self.assertIs(models.TestResult, core_dc.TestResult)
        self.assertIs(models.DerivedValues, core_dc.DerivedValues)
        self.assertIs(models.EpochMetrics, core_dc.EpochMetrics)
        self.assertIs(models.BootstrappedMetric, core_dc.BootstrappedMetric)
        self.assertIs(models.MetricEstimate, core_dc.MetricEstimate)
        self.assertIs(models.BiotrainerModelUpdate, core_dc.BiotrainerModelUpdate)
        self.assertIs(models.BiotrainerPrediction, core_dc.BiotrainerPrediction)
        self.assertIs(models.EmbeddingStats, core_dc.EmbeddingStats)
        self.assertIs(models.Mutation, core_dc.Mutation)
        self.assertIs(models.Protocol, core_dc.Protocol)
        self.assertIs(models.SequenceData, core_dc.SequenceData)
        self.assertIs(models.ZeroShotMethod, core_dc.ZeroShotMethod)


class _FakeTaskServer:
    """The server's polling endpoints, counting what they have handed out as it does.

    The first normal response is lost on the way to the client, after the server counted it.
    Updates that arrive after the first resumed response are released with it.
    """

    def __init__(self):
        self.updates = [TaskDTO(status=TaskStatus.RUNNING, error="update-1")]
        self.later = [
            TaskDTO(status=TaskStatus.RUNNING, error="update-2"),
            TaskDTO(status=TaskStatus.FINISHED, error="finished"),
        ]
        self.counter = 0
        self.normal_calls = self.resumed_calls = 0

    def task_status(self, task_id):
        self.normal_calls += 1
        new, self.counter = self.updates[self.counter :], len(self.updates)
        if self.normal_calls == 1:
            raise ConnectionError("response lost")
        return TaskStatusResponse(dtos=new)

    def task_status_resumed(self, task_id):
        self.resumed_calls += 1
        self.counter = len(self.updates)
        snapshot = list(self.updates)
        self.updates += self.later
        return TaskStatusResponse(dtos=snapshot)


class _CollectingHandler(DTOHandler):
    def __init__(self):
        self.seen = []

    def handle_result(self, dtos):
        self.seen += [dto.error for dto in dtos]
        return self.seen if any(d.status == TaskStatus.FINISHED for d in dtos) else None

    def update_tqdm(self, dtos, pbar):
        return pbar

    def get_tqdm_initial_description(self):
        return ""


class TestPollingAfterLostResponse(unittest.TestCase):
    """A response lost on its way to the client must not lose the updates it carried."""

    def test_updates_of_a_lost_response_are_fetched_again(self):
        server = _FakeTaskServer()
        normal = "task_status_api_v1_biocentral_service_task_status_task_id_get"
        resumed = "task_status_resumed_api_v1_biocentral_service_task_status_resumed_task_id_get"
        task = BiocentralServerTask("task-1", None, _CollectingHandler())
        with (
            mock.patch.object(
                BiocentralServiceApi, normal, new=lambda self, i: server.task_status(i)
            ),
            mock.patch.object(
                BiocentralServiceApi,
                resumed,
                new=lambda self, i: server.task_status_resumed(i),
            ),
            mock.patch.object(BiocentralServerTask, "TIMEOUT", 0),
            mock.patch.object(BiocentralServerTask, "MAX_TRIES", 5),
        ):
            result = task.run()

        self.assertEqual(result, ["update-1", "update-2", "finished"])
        # Only the poll after a failure re-reads from the start
        self.assertEqual((server.normal_calls, server.resumed_calls), (2, 1))


class TestTrainingProgress(unittest.TestCase):
    @staticmethod
    def _epoch_update(epoch):
        return TaskDTO(
            status=TaskStatus.RUNNING,
            biotrainer_update=BiotrainerModelUpdate(
                current_model_result=BiotrainerModelResult(),
                training_iteration=(
                    "hold_out",
                    EpochMetrics(epoch=epoch, training={}, validation={}),
                ),
            ),
        )

    def test_a_training_update_moves_the_bar_and_names_its_epoch(self):
        handler, pbar = _TrainingDTOHandler(), tqdm(total=None, file=io.StringIO())
        handler.update_tqdm([self._epoch_update(0)], pbar)
        self.assertEqual((pbar.n, pbar.desc), (1, "Training epoch 0: "))

    def test_the_bar_follows_the_epoch_when_updates_are_replayed(self):
        handler, pbar = _TrainingDTOHandler(), tqdm(total=None, file=io.StringIO())
        updates = [self._epoch_update(epoch) for epoch in range(3)]
        handler.update_tqdm(updates, pbar)
        # A resumed poll sends the updates again, with a new one
        handler.update_tqdm(updates + [self._epoch_update(3)], pbar)
        self.assertEqual(pbar.n, 4)


class TestFailuresDuringLongTask(unittest.TestCase):
    """Occasional failed polls over a long task are not consecutive failures."""

    def test_failures_between_successful_polls_do_not_abort_the_task(self):
        calls = []

        def poll(self, task_id):
            calls.append(task_id)
            if len(calls) % 2 == 1:
                raise ConnectionError("tunnel dropped")
            status = TaskStatus.FINISHED if len(calls) >= 30 else TaskStatus.RUNNING
            return TaskStatusResponse(dtos=[TaskDTO(status=status, error="update")])

        normal = "task_status_api_v1_biocentral_service_task_status_task_id_get"
        resumed = "task_status_resumed_api_v1_biocentral_service_task_status_resumed_task_id_get"
        task = BiocentralServerTask("task-1", None, _CollectingHandler())
        with (
            mock.patch.object(BiocentralServiceApi, normal, new=poll),
            mock.patch.object(BiocentralServiceApi, resumed, new=poll),
            mock.patch.object(BiocentralServerTask, "TIMEOUT", 0),
        ):
            result = task.run()

        # 15 failures in total, more than MAX_CONSECUTIVE_FAILURES, but never in a row
        self.assertIsNotNone(result)

    def test_a_failing_handler_still_aborts_the_task(self):
        class FailingHandler(_CollectingHandler):
            def handle_result(self, dtos):
                raise ValueError("handler bug")

        def poll(self, task_id):
            return TaskStatusResponse(dtos=[TaskDTO(status=TaskStatus.RUNNING)])

        normal = "task_status_api_v1_biocentral_service_task_status_task_id_get"
        resumed = "task_status_resumed_api_v1_biocentral_service_task_status_resumed_task_id_get"
        task = BiocentralServerTask("task-1", None, FailingHandler())
        with (
            mock.patch.object(BiocentralServiceApi, normal, new=poll),
            mock.patch.object(BiocentralServiceApi, resumed, new=poll),
            mock.patch.object(BiocentralServerTask, "TIMEOUT", 0),
            mock.patch.object(BiocentralServerTask, "MAX_TRIES", 50),
        ):
            with self.assertRaisesRegex(Exception, "max consecutive failures"):
                task.run()


if __name__ == "__main__":
    unittest.main()
