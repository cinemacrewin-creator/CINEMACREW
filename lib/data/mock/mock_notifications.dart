import '../models/app_notification.dart';

List<AppNotification> buildMockNotifications() {
  final now = DateTime.now();
  return [
    AppNotification(
      id: 'n0',
      kind: NotificationKind.casting,
      title: 'New crew call matches you',
      body: 'Deccan Reel Co. is looking for a Telugu-speaking director in Hyderabad. Applications close in 6 days.',
      time: now.subtract(const Duration(minutes: 12)),
      opportunityId: 'opp_004',
    ),
    AppNotification(
      id: 'n00',
      kind: NotificationKind.application,
      title: 'You’ve been shortlisted',
      body: 'Seventh Take Productions shortlisted you for “Second-unit director — action schedule”.',
      time: now.subtract(const Duration(hours: 20)),
      opportunityId: 'opp_005',
      read: true,
    ),
    AppNotification(
      id: 'n1',
      kind: NotificationKind.featured,
      title: 'You’re in this week’s spotlight',
      body: 'Your profile was selected for the Featured Directors carousel on the Discover screen.',
      time: now.subtract(const Duration(minutes: 42)),
    ),
    AppNotification(
      id: 'n2',
      kind: NotificationKind.approval,
      title: 'Profile approved',
      body: 'Your CinemaCinema profile passed review and is now visible to producers and casting teams.',
      time: now.subtract(const Duration(hours: 5)),
    ),
    AppNotification(
      id: 'n3',
      kind: NotificationKind.update,
      title: 'Portfolio updated',
      body: '3 new photos were added to your portfolio gallery.',
      time: now.subtract(const Duration(days: 1, hours: 2)),
      read: true,
    ),
    AppNotification(
      id: 'n4',
      kind: NotificationKind.system,
      title: 'Complete your dossier',
      body: 'Profiles with a showreel and at least 6 portfolio images get 3× more views.',
      time: now.subtract(const Duration(days: 3)),
      read: true,
    ),
    AppNotification(
      id: 'n5',
      kind: NotificationKind.system,
      title: 'Welcome to CinemaCinema',
      body: 'Every talent deserves a platform. Start by exploring the 24 film crafts.',
      time: now.subtract(const Duration(days: 10)),
      read: true,
    ),
  ];
}
