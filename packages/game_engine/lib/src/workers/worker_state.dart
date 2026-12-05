/// Where a worker is in the task lifecycle (GAME_DESIGN §7.1).
enum WorkerState {
  /// Waiting for a task.
  idle,

  /// Walking to the task location.
  toTask,

  /// Performing the task (gathering, digging...).
  working,

  /// Carrying resources to storage.
  toStorage,
}
