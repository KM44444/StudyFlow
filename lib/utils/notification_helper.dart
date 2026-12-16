import '../models/task_model.dart';
import '../services/notification_service.dart';

class NotificationHelper {
  static int notificationId(String taskId) {
    int hash = 0;

    for (final unit in taskId.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }

    return hash == 0 ? 1 : hash;
  }

  static Future<void> scheduleTask(TaskModel task) async {
    final id = notificationId(task.id);

    await NotificationService.instance.cancelReminder(id);

    if (task.isCompleted) return;

    final now = DateTime.now();

    if (!task.dueDate.isAfter(now)) return;

    DateTime reminderTime = task.dueDate.subtract(const Duration(hours: 24));

    if (!reminderTime.isAfter(now)) {
      reminderTime = now.add(const Duration(minutes: 1));
    }

    if (!reminderTime.isBefore(task.dueDate)) return;

    await NotificationService.instance.scheduleReminder(
      id: id,
      title: task.title,
      reminderTime: reminderTime,
    );
  }

  static Future<void> cancelTask(String taskId) async {
    await NotificationService.instance.cancelReminder(notificationId(taskId));
  }
}
