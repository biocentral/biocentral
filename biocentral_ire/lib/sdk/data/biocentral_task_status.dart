enum BiocentralTaskStatus {
  pending,
  running,
  finished,
  failed;

  bool isFinished() {
    return [BiocentralTaskStatus.finished, BiocentralTaskStatus.failed].contains(this);
  }
}
