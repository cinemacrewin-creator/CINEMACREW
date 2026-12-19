import 'package:cinema_crew/app.dart';
import 'package:cinema_crew/data/models/opportunity.dart';
import 'package:cinema_crew/data/models/professional.dart';
import 'package:cinema_crew/data/repositories/mock/mock_repositories.dart';
import 'package:cinema_crew/data/repositories/repositories.dart';
import 'package:cinema_crew/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

AppState _state() => AppState(
      professionalRepo: MockProfessionalRepository(),
      categoryRepo: MockCategoryRepository(),
      authRepo: MockAuthRepository(),
      notificationRepo: MockNotificationRepository(),
      opportunityRepo: MockOpportunityRepository(),
      reelRepo: MockReelRepository(),
    );

void main() {
  test('mock data meets the brief', () async {
    final s = _state();
    await s.load();
    expect(s.allCategories.length, 24);
    expect(s.allProfessionals.length, greaterThanOrEqualTo(15));
    expect(s.pendingCount, greaterThan(0));
    for (final p in s.allProfessionals) {
      expect(p.portfolio.length, lessThanOrEqualTo(Professional.maxPortfolio));
    }
  });

  test('search filters by craft, city and experience', () async {
    final s = _state();
    await s.load();
    expect(s.search(craftId: 'cinematographers').every((p) => p.craftId == 'cinematographers'), isTrue);
    expect(s.search(city: 'Mumbai').every((p) => p.city == 'Mumbai'), isTrue);
    expect(s.search(band: ExperienceBand.veteran).every((p) => p.experienceYears >= 13), isTrue);
    expect(s.search(query: 'meera').single.name, 'Meera Krishnan');
  });

  test('mock auth accepts demo credentials and rejects others', () async {
    final s = _state();
    await s.load();
    await expectLater(s.login('nobody@example.com', 'wrong'), throwsA(isA<AuthException>()));
    await s.login('demo@cinemacrew.app', 'demo1234');
    expect(s.isLoggedIn, isTrue);
    expect(s.myProfile, isNotNull);
  });

  test('admin approval publishes a pending profile', () async {
    final s = _state();
    await s.load();
    final pending = s.allProfessionals.firstWhere((p) => p.status == ProfileStatus.pending);
    expect(s.directory.contains(pending), isFalse);
    await s.setStatus(pending.id, ProfileStatus.approved);
    expect(s.directory.any((p) => p.id == pending.id), isTrue);
  });

  test('portfolio is capped at 10 photos', () async {
    final s = _state();
    await s.load();
    final id = s.allProfessionals.first.id;
    await s.addPortfolioPhotos(id, List.generate(20, (i) => 'x$i'));
    expect(s.byId(id)!.portfolio.length, Professional.maxPortfolio);
  });

  test('matching engine targets the right members', () async {
    final s = _state();
    await s.load();
    final leadActress = s.opportunityById('opp_001')!; // female, 20–28, Telugu/Hindi, actors
    expect(s.matchFor(leadActress, s.byId('pro_002')).eligible, isTrue); // Ananya Iyer
    expect(s.matchFor(leadActress, s.byId('pro_001')).eligible, isFalse); // male
    expect(s.matchFor(leadActress, s.byId('pro_004')).eligible, isFalse); // cinematographer
    final workshop = s.opportunityById('opp_008')!; // open to all
    expect(s.matchFor(workshop, s.byId('pro_010')).eligible, isTrue);
  });

  test('demo user sees matched postings and can apply', () async {
    final s = _state();
    await s.load();
    await s.loginAsDemo();
    expect(s.forYou.map((o) => o.id), contains('opp_004')); // Telugu director crew call
    expect(s.forYou.any((o) => o.id == 'opp_001'), isFalse); // own posting excluded
    expect(s.applicantsFor('opp_001').length, 3);
    await s.apply('opp_004', note: 'Keen!');
    expect(s.myApplicationFor('opp_004')?.status, ApplicationStatus.applied);
  });

  test('member postings need admin approval', () async {
    final s = _state();
    await s.load();
    await s.loginAsDemo();
    final draft = s.opportunityById('opp_002')!;
    final saved = await s.submitOpportunity(Opportunity(
      id: s.newOpportunityId(),
      type: OpportunityType.audition,
      title: 'Test audition',
      organiser: 'Test',
      postedById: s.user!.id,
      poster: draft.poster,
      city: 'Hyderabad',
      venue: 'Studio',
      description: 'A test description for the audition.',
      eventDate: DateTime.now().add(const Duration(days: 10)),
      deadline: DateTime.now().add(const Duration(days: 5)),
      postedAt: DateTime.now(),
      crafts: const ['actors'],
    ));
    expect(saved.status, PostingStatus.pending);
    expect(s.openOpportunities.any((o) => o.id == saved.id), isFalse);
    await s.setPostingStatus(saved.id, PostingStatus.live);
    expect(s.openOpportunities.any((o) => o.id == saved.id), isTrue);
  });

  testWidgets('splash leads to the welcome screen', (tester) async {
    final s = _state();
    await tester.pumpWidget(CinemaCrewApp(state: s));
    expect(find.text('EVERY TALENT DESERVES A PLATFORM'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1500)); // after clap 2
    expect(find.text('CINEMA'), findsNWidgets(2));
    expect(find.text('CAMERA'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 900)); // after clap 3
    expect(find.text('ACTION'), findsOneWidget);
    expect(find.text('CINEMA'), findsNWidgets(2)); // only two strips
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('ADMIN LOGIN'), findsOneWidget);
  });

  test('admin and member sessions are separate', () async {
    final s = _state();
    await s.load();
    await expectLater(s.login('admin@cinemacrew.app', 'admin1234'), throwsA(isA<AuthException>()));
    await s.loginAdmin('admin@cinemacrew.app', 'admin1234');
    expect(s.isAdmin, isTrue);
    expect(s.isLoggedIn, isFalse); // admins don't get member features
    expect(s.myProfile, isNull);
  });

  test('approval notification reaches the member after the admin acts', () async {
    final s = _state();
    await s.load();
    await s.register(
        name: 'Test Member', email: 'test@example.com', phone: '9876543210', password: 'secret1', city: 'Pune', craftId: 'editors');
    final me = await s.saveMyProfile(s.byId('pro_005')!.copyWith(name: 'Test Member'));
    await s.logout();
    await s.loginAdmin('admin@cinemacrew.app', 'admin1234');
    await s.setStatus(me.id, ProfileStatus.approved);
    await s.logout();
    await s.login('test@example.com', 'secret1');
    expect(s.myProfile?.id, me.id);
    expect(s.notifications.any((n) => n.title == 'Profile approved'), isTrue);
  });

  test('reels and listings filter by craft, gender and children', () async {
    final s = _state();
    await s.load();
    expect(s.filteredReels(craftId: 'actors').every((r) => s.byId(r.professionalId)!.craftId == 'actors'), isTrue);
    expect(s.filteredReels(who: PeopleFilter.children).every((r) => s.byId(r.professionalId)!.isChild), isTrue);
    expect(s.filteredReels(who: PeopleFilter.children), isNotEmpty);
    final kids = s.search(craftId: 'actors', who: PeopleFilter.children);
    expect(kids.map((p) => p.id), containsAll(['pro_026', 'pro_027']));
    expect(s.search(craftId: 'actors', who: PeopleFilter.female).every((p) => p.gender == Gender.female && !p.isChild), isTrue);
  });

  test('members and admins can write movie reviews; guests cannot', () async {
    final s = _state();
    await s.load();
    expect(s.reviews, isEmpty);
    await expectLater(s.addReview(movieTitle: 'Guest Movie', rating: 5, text: 'Guest review attempt'), throwsStateError);
    await s.login('demo@cinemacrew.app', 'demo1234');
    final r = await s.addReview(movieTitle: 'Monsoon Letters', language: 'Telugu', rating: 4, text: 'Lovely rain scenes.');
    expect(s.reviews.single.id, r.id);
    expect(s.canDeleteReview(r), isTrue);
    s.toggleHelpful(r.id);
    expect(s.helpfulCount(r), 1);
    await s.logout();
    await s.loginAdmin('admin@cinemacrew.app', 'admin1234');
    final a = await s.addReview(movieTitle: 'Silent Frame', rating: 5, text: 'A beautiful tribute to silent cinema.');
    expect(a.authorIsAdmin, isTrue);
    expect(s.reviews.length, 2);
    expect(s.canDeleteReview(r), isTrue); // admins can moderate
    await s.deleteReview(r);
    expect(s.reviews.single.id, a.id);
  });
}
