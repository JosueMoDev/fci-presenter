class StartupState {
  const new({
    this.progress = 0,
    this.isFinished = false,
    this.isOverdue = false,
  });

  final double progress;
  final bool isFinished;
  final bool isOverdue;
}
