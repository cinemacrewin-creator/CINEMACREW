enum NotificationKind { approval, update, featured, rejected, system, casting, application }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.time,
    this.read = false,
    this.opportunityId,
  });

  /// Deep link: tapping the notification opens this opportunity.
  final String? opportunityId;

  final String id;
  final NotificationKind kind;
  final String title;
  final String body;
  final DateTime time;
  final bool read;

  AppNotification markRead() => AppNotification(
      id: id, kind: kind, title: title, body: body, time: time, read: true, opportunityId: opportunityId);
}
