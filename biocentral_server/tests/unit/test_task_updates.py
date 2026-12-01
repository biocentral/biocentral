"""Polling a task delivers every update it reported before the one saying it finished."""

from types import SimpleNamespace

import pytest
from rq import Queue
from rq.job import Job, JobStatus

from biocentral_server.server_management import (
    ActiveLearningIterationResult,
    ActiveLearningScreeningSimulationResult,
    TaskDTO,
    TaskManager,
    TaskStatus,
)


class InMemoryRedis:
    """The Redis commands RQ jobs and TaskManager use.

    after_snapshot runs once, right after the next HGETALL has read the hash: between a
    poll fetching the job and checking its status.
    """

    def __init__(self):
        self.data = {}
        self.after_snapshot = None

    @staticmethod
    def _encode(value):
        if isinstance(value, bytes):
            return value
        return (value if isinstance(value, str) else str(value)).encode()

    def hset(self, key, field=None, value=None, mapping=None):
        fields = dict(mapping or {})
        if field is not None:
            fields[field] = value
        self.data.setdefault(key, {}).update(
            {self._encode(f): self._encode(v) for f, v in fields.items()}
        )

    def hget(self, key, field):
        return self.data.get(key, {}).get(self._encode(field))

    def hgetall(self, key):
        snapshot = dict(self.data.get(key, {}))
        hook, self.after_snapshot = self.after_snapshot, None
        if hook is not None:
            hook()
        return snapshot

    def get(self, key):
        return self.data.get(key)

    def set(self, key, value):
        self.data[key] = self._encode(value)


def _iteration_dto(status: TaskStatus, suggestion: str) -> TaskDTO:
    return TaskDTO(
        status=status,
        al_iteration_result=ActiveLearningIterationResult(
            iteration=8, results=[], suggestions=[suggestion]
        ),
    )


# Last round of an engineering simulation: the iteration subtask's result with different
# descriptors, then the simulation's version with seq_ids
RAW = _iteration_dto(TaskStatus.FINISHED, "L63M:A174L")
CANONICAL = _iteration_dto(TaskStatus.RUNNING, "variant_17")
FINISHED = TaskDTO(
    status=TaskStatus.FINISHED,
    al_simulation_result=ActiveLearningScreeningSimulationResult(
        campaign_name="test", potential_hits=[]
    ),
)


@pytest.mark.parametrize("n_reported_before_poll", [0, 1])
def test_task_finishing_during_poll_loses_no_updates(
    monkeypatch, n_reported_before_poll
):
    redis = InMemoryRedis()
    task_manager = object.__new__(TaskManager)
    task_manager.redis_conn = redis
    task_manager.default_queue = Queue("default", connection=redis)

    job = Job.create(print, connection=redis, id="biocentral-test", origin="default")
    job.set_status(JobStatus.STARTED)
    job.save()
    monkeypatch.setattr(
        Job,
        "latest_result",
        lambda self, timeout=0: SimpleNamespace(return_value=FINISHED),
    )

    def report(dto: TaskDTO):  # as run_task_with_updates reports for the worker
        job.meta.setdefault("dto", []).append(dto)
        job.save_meta()

    last_round = [RAW, CANONICAL]
    for dto in last_round[:n_reported_before_poll]:
        report(dto)

    def report_rest_and_finish():
        for dto in last_round[n_reported_before_poll:]:
            report(dto)
        job.set_status(JobStatus.FINISHED)

    redis.after_snapshot = report_rest_and_finish

    delivered = [
        dto for _ in range(2) for dto in task_manager.get_new_task_updates(job.id)
    ]

    # Clients stop polling once they receive FINISHED
    assert delivered[: delivered.index(FINISHED)] == last_round
