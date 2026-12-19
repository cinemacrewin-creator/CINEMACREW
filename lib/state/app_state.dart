import 'package:flutter/material.dart';

import '../data/models/app_notification.dart';
import '../data/models/app_user.dart';
import '../data/models/craft_category.dart';
import '../data/models/matching.dart';
import '../data/models/opportunity.dart';
import '../data/models/reel.dart';
import '../data/models/review.dart';
import '../data/models/professional.dart';
import '../data/repositories/mock/mock_repositories.dart' show MockReviewRepository;
import '../data/repositories/repositories.dart';

class AppSettings {
  const AppSettings({
    this.profileVisible = true,
    this.showContactDetails = true,
    this.notifyApprovals = true,
    this.notifyFeatured = true,
    this.notifyTips = false,
    this.autoplayReels = true,
    this.dataSaver = false,
  });

  final bool profileVisible;
  final bool showContactDetails;
  final bool notifyApprovals;
  final bool notifyFeatured;
  final bool notifyTips;
  final bool autoplayReels;
  final bool dataSaver;

  AppSettings copyWith({
    bool? profileVisible,
    bool? showContactDetails,
    bool? notifyApprovals,
    bool? notifyFeatured,
    bool? notifyTips,
    bool? autoplayReels,
    bool? dataSaver,
  }) =>
      AppSettings(
        profileVisible: profileVisible ?? this.profileVisible,
        showContactDetails: showContactDetails ?? this.showContactDetails,
        notifyApprovals: notifyApprovals ?? this.notifyApprovals,
        notifyFeatured: notifyFeatured ?? this.notifyFeatured,
        notifyTips: notifyTips ?? this.notifyTips,
        autoplayReels: autoplayReels ?? this.autoplayReels,
        dataSaver: dataSaver ?? this.dataSaver,
      );
}

/// Single source of truth for the demo. Screens read from here and call
/// methods to mutate; all persistence goes through the repositories.
class AppState extends ChangeNotifier {
  AppState({
    required this.professionalRepo,
    required this.categoryRepo,
    required this.authRepo,
    required this.notificationRepo,
    required this.opportunityRepo,
    required this.reelRepo,
    ReviewRepository? reviewRepo,
  }) : reviewRepo = reviewRepo ?? MockReviewRepository();

  final ProfessionalRepository professionalRepo;
  final CategoryRepository categoryRepo;
  final AuthRepository authRepo;
  final NotificationRepository notificationRepo;
  final OpportunityRepository opportunityRepo;
  final ReelRepository reelRepo;
  final ReviewRepository reviewRepo;

  List<Review> _reviews = [];
  final Set<String> _helpful = {};

  List<Reel> _reels = [];
  final Set<String> _likedReels = {};

  List<Opportunity> _opportunities = [];
  List<Application> _applications = [];
  final Set<String> _demoResponsesScheduled = {};
  String? _homeCity;

  bool _loaded = false;
  bool get isLoaded => _loaded;

  List<Professional> _professionals = [];
  List<CraftCategory> _categories = [];
  /// Per-account inboxes, so notifications reach a member even if the
  /// event happened while someone else (e.g. the admin) was signed in.
  final Map<String, List<AppNotification>> _inbox = {};
  final Set<String> _seededInboxes = {};
  List<AppNotification> get _notifications => _inbox[_user?.id] ?? const [];
  set _notifications(List<AppNotification> v) {
    if (_user != null) _inbox[_user!.id] = v;
  }

  /// Which professional profile belongs to which account.
  final Map<String, String> _profileOf = {'user_demo': 'pro_demo'};
  String? _ownerOf(String professionalId) {
    for (final e in _profileOf.entries) {
      if (e.value == professionalId) return e.key;
    }
    return null;
  }
  AppUser? _user;
  String? _myProfileId;
  final Set<String> _shortlist = {};
  final Map<String, List<int>> _reelBookmarks = {};
  AppSettings _settings = const AppSettings();

  // ---------------------------------------------------------------- loading
  Future<void> load() async {
    if (_loaded) return;
    final results = await Future.wait([
      professionalRepo.fetchAll(),
      categoryRepo.fetchAll(),
      opportunityRepo.fetchAll(),
      opportunityRepo.fetchApplications(),
      reelRepo.fetchAll(),
      reviewRepo.fetchAll(),
    ]);
    _professionals = [...results[0] as List<Professional>];
    _categories = [...results[1] as List<CraftCategory>];
    _opportunities = [...results[2] as List<Opportunity>];
    _applications = [...results[3] as List<Application>];
    _reels = [...results[4] as List<Reel>];
    _reviews = [...results[5] as List<Review>];
    _loaded = true;
    notifyListeners();
  }

  // ------------------------------------------------------------------- auth
  AppUser? get user => _user;

  /// A signed-in *member* (admins have their own separate session).
  bool get isLoggedIn => _user != null && !_user!.isAdmin;
  bool get isAdmin => _user?.isAdmin ?? false;

  Future<void> loginAdmin(String email, String password) async {
    final u = await authRepo.loginAdmin(email, password);
    _user = u;
    _myProfileId = null;
    _shortlist.clear();
    notifyListeners();
  }

  Future<void> login(String identifier, String password) async {
    _onSignedIn(await authRepo.login(identifier, password));
  }

  Future<void> loginAsDemo() async => _onSignedIn(await authRepo.loginAsDemo());

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String city,
    required String craftId,
  }) async {
    final u = await authRepo.register(
        name: name, email: email, phone: phone, password: password, city: city, craftId: craftId);
    _onSignedIn(u);
    _seededInboxes.add(u.id);
    _notifications = [
      AppNotification(
        id: 'welcome_${u.id}',
        kind: NotificationKind.system,
        title: 'Welcome to CinemaCinema, ${u.firstName}',
        body: 'Create your professional profile so producers and casting teams can discover you.',
        time: DateTime.now(),
      ),
    ];
    notifyListeners();
  }

  Future<void> requestPasswordReset(String identifier) => authRepo.requestPasswordReset(identifier);

  void _onSignedIn(AppUser u) {
    _user = u;
    _shortlist.clear();
    _myProfileId = _profileOf[u.id];
    if (u.isDemo && _seededInboxes.add(u.id)) {
      notificationRepo.fetchForUser(u.id).then((n) {
        _inbox[u.id] = [...?_inbox[u.id], ...n];
        notifyListeners();
      });
    }
    notifyListeners();
  }

  Future<void> logout() async {
    await authRepo.logout();
    _user = null;
    _myProfileId = null;
    _shortlist.clear();
    notifyListeners();
  }

  // ---------------------------------------------------------- categories
  List<CraftCategory> get allCategories => List.unmodifiable(_categories);
  List<CraftCategory> get categories => _categories.where((c) => c.isActive).toList();

  CraftCategory categoryById(String id) => _categories.firstWhere(
        (c) => c.id == id,
        orElse: () => _categories.isNotEmpty
            ? _categories.last
            : const CraftCategory(
                id: 'unknown', name: 'Other', singular: 'Professional', icon: Icons.work_outline, cover: '', blurb: ''),
      );

  int countInCategory(String id) => directory.where((p) => p.craftId == id).length;

  /// Poster for a craft tile: a featured/verified member's photo if there is
  /// one, otherwise the craft's artwork.
  String coverFor(String craftId) {
    final people = directory.where((p) => p.craftId == craftId && p.photo.isNotEmpty).toList()
      ..sort((a, b) => (b.isFeatured ? 2 : 0) + (b.isVerified ? 1 : 0) - (a.isFeatured ? 2 : 0) - (a.isVerified ? 1 : 0));
    return people.isEmpty ? categoryById(craftId).cover : people.first.photo;
  }

  Future<void> toggleCategory(String id) async {
    final i = _categories.indexWhere((c) => c.id == id);
    if (i < 0) return;
    _categories[i] = await categoryRepo.save(_categories[i].copyWith(isActive: !_categories[i].isActive));
    notifyListeners();
  }

  Future<void> renameCategory(String id, String name) async {
    final i = _categories.indexWhere((c) => c.id == id);
    if (i < 0 || name.trim().isEmpty) return;
    _categories[i] = await categoryRepo.save(_categories[i].copyWith(name: name.trim()));
    notifyListeners();
  }

  Future<void> addCategory(String name, IconData icon, String cover) async {
    final clean = name.trim();
    final singular = clean.endsWith('s') ? clean.substring(0, clean.length - 1) : clean;
    final c = CraftCategory(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      name: clean,
      singular: singular,
      icon: icon,
      cover: cover,
      blurb: 'Custom category added by admin',
      isCustom: true,
    );
    _categories.add(await categoryRepo.save(c));
    notifyListeners();
  }

  // -------------------------------------------------------- professionals
  List<Professional> get allProfessionals => List.unmodifiable(_professionals);

  /// Publicly visible directory: approved profiles only (and hidden if the
  /// owner turned off visibility).
  List<Professional> get directory => _professionals
      .where((p) => p.isApproved && !(p.id == _myProfileId && !_settings.profileVisible))
      .toList();

  List<Professional> get featured => directory.where((p) => p.isFeatured).toList();

  List<Professional> get recentlyAdded =>
      ([...directory]..sort((a, b) => b.joinedAt.compareTo(a.joinedAt))).take(8).toList();

  List<String> get cities {
    final s = directory.map((p) => p.city).toSet().toList()..sort();
    return s;
  }

  Map<String, int> get cityCounts {
    final m = <String, int>{};
    for (final p in directory) {
      m[p.city] = (m[p.city] ?? 0) + 1;
    }
    return Map.fromEntries(m.entries.toList()..sort((a, b) => b.value.compareTo(a.value)));
  }

  Professional? byId(String id) {
    for (final p in _professionals) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<Professional> search({
    String query = '',
    String? craftId,
    String? city,
    ExperienceBand band = ExperienceBand.any,
    PeopleFilter who = PeopleFilter.all,
  }) {
    final q = query.trim().toLowerCase();
    return directory.where((p) {
      if (craftId != null && p.craftId != craftId) return false;
      if (city != null && p.city != city) return false;
      if (!band.matches(p.experienceYears)) return false;
      if (!who.matches(p)) return false;
      if (q.isEmpty) return true;
      final craft = categoryById(p.craftId).singular.toLowerCase();
      return p.name.toLowerCase().contains(q) ||
          craft.contains(q) ||
          p.city.toLowerCase().contains(q) ||
          p.skills.any((s) => s.toLowerCase().contains(q));
    }).toList()
      ..sort((a, b) {
        if (a.isFeatured != b.isFeatured) return a.isFeatured ? -1 : 1;
        return b.experienceYears.compareTo(a.experienceYears);
      });
  }

  // ----------------------------------------------------------- my profile
  Professional? get myProfile => _myProfileId == null ? null : byId(_myProfileId!);
  bool isMine(String id) => id == _myProfileId;

  /// Creates (first save) or updates the signed-in user's profile.
  Future<Professional> saveMyProfile(Professional draft) async {
    final isNew = _myProfileId == null;
    final saved = await professionalRepo.save(draft);
    _upsert(saved);
    _myProfileId = saved.id;
    _profileOf[_user!.id] = saved.id;
    _pushNotification(
      isNew ? NotificationKind.system : NotificationKind.update,
      isNew ? 'Profile submitted for review' : 'Profile updated',
      isNew
          ? 'Thanks, ${saved.name.split(' ').first}! An admin will review your profile shortly. (Demo: approve it from the Admin Dashboard.)'
          : 'Your changes are live on your dossier.',
    );
    return saved;
  }

  String newProfileId() => 'pro_user_${DateTime.now().millisecondsSinceEpoch}';

  Future<bool> addPortfolioPhotos(String proId, List<String> paths) async {
    final p = byId(proId);
    if (p == null) return false;
    final room = Professional.maxPortfolio - p.portfolio.length;
    if (room <= 0) return false;
    final updated = p.copyWith(portfolio: [...p.portfolio, ...paths.take(room)]);
    _upsert(await professionalRepo.save(updated));
    return true;
  }

  Future<void> removePortfolioPhoto(String proId, int index) async {
    final p = byId(proId);
    if (p == null || index < 0 || index >= p.portfolio.length) return;
    final list = [...p.portfolio]..removeAt(index);
    _upsert(await professionalRepo.save(p.copyWith(portfolio: list)));
  }

  Future<void> reorderPortfolio(String proId, int from, int to) async {
    final p = byId(proId);
    if (p == null) return;
    final list = [...p.portfolio];
    final item = list.removeAt(from);
    list.insert(to, item);
    _upsert(await professionalRepo.save(p.copyWith(portfolio: list)));
  }

  void _upsert(Professional p) {
    final i = _professionals.indexWhere((e) => e.id == p.id);
    i >= 0 ? _professionals[i] = p : _professionals.add(p);
    notifyListeners();
  }

  // ------------------------------------------------------------ shortlist
  Set<String> get shortlistIds => Set.unmodifiable(_shortlist);
  List<Professional> get shortlist => _shortlist.map(byId).whereType<Professional>().toList();
  bool isShortlisted(String id) => _shortlist.contains(id);

  void toggleShortlist(String id) {
    _shortlist.contains(id) ? _shortlist.remove(id) : _shortlist.add(id);
    notifyListeners();
  }

  // --------------------------------------------------------- reel marks
  List<int> bookmarksFor(String proId) => List.unmodifiable(_reelBookmarks[proId] ?? const []);

  void addBookmark(String proId, int second) {
    final list = _reelBookmarks.putIfAbsent(proId, () => []);
    if (list.any((s) => (s - second).abs() < 2)) return;
    list
      ..add(second)
      ..sort();
    notifyListeners();
  }

  void removeBookmark(String proId, int second) {
    _reelBookmarks[proId]?.remove(second);
    notifyListeners();
  }

  // -------------------------------------------------------- notifications
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  int get unreadCount => _notifications.where((n) => !n.read).length;

  void markRead(String id) {
    _notifications = [for (final n in _notifications) n.id == id ? n.markRead() : n];
    notifyListeners();
  }

  void markAllRead() {
    _notifications = [for (final n in _notifications) n.markRead()];
    notifyListeners();
  }

  void clearNotifications() {
    _notifications = [];
    notifyListeners();
  }

  void _pushNotification(NotificationKind kind, String title, String body,
      {String? opportunityId, String? toUserId}) {
    final allowed = switch (kind) {
      NotificationKind.approval || NotificationKind.rejected => _settings.notifyApprovals,
      NotificationKind.featured => _settings.notifyFeatured,
      _ => true,
    };
    final target = toUserId ?? (isLoggedIn ? _user!.id : null);
    if (!allowed || target == null) return;
    _inbox[target] = [
      AppNotification(
        id: 'n_${DateTime.now().microsecondsSinceEpoch}',
        kind: kind,
        title: title,
        body: body,
        time: DateTime.now(),
        opportunityId: opportunityId,
      ),
      ...?_inbox[target],
    ];
  }

  // ----------------------------------------------------------------- reels
  /// Reels from visible members (plus the signed-in member's own), newest first.
  List<Reel> get reels {
    final visible = directory.map((p) => p.id).toSet();
    return _reels.where((r) => visible.contains(r.professionalId) || isMine(r.professionalId)).toList()
      ..sort((a, b) => b.postedAt.compareTo(a.postedAt));
  }

  List<Reel> filteredReels({String? craftId, PeopleFilter who = PeopleFilter.all, String? city}) => reels.where((r) {
        final p = byId(r.professionalId);
        if (p == null) return false;
        if (craftId != null && p.craftId != craftId) return false;
        if (city != null && p.city != city) return false;
        return who.matches(p);
      }).toList();

  List<Reel> reelsBy(String professionalId) => reels.where((r) => r.professionalId == professionalId).toList();

  /// Crafts that currently have at least one reel (for the filter chips).
  List<String> get reelCraftIds {
    final ids = reels.map((r) => byId(r.professionalId)?.craftId).whereType<String>().toSet();
    return categories.where((c) => ids.contains(c.id)).map((c) => c.id).toList();
  }

  bool isLiked(String reelId) => _likedReels.contains(reelId);
  int likesFor(Reel r) => r.likes + (_likedReels.contains(r.id) ? 1 : 0);

  void toggleLike(String reelId) {
    _likedReels.contains(reelId) ? _likedReels.remove(reelId) : _likedReels.add(reelId);
    notifyListeners();
  }

  /// Posts a reel recorded/picked on the phone. Kept for this session only.
  Future<Reel> uploadReel({required String filePath, required String caption}) async {
    final me = myProfile!;
    final reel = await reelRepo.save(Reel(
      id: 'reel_user_${DateTime.now().millisecondsSinceEpoch}',
      professionalId: me.id,
      source: filePath,
      poster: me.photo,
      caption: caption.trim(),
      postedAt: DateTime.now(),
    ));
    _reels.insert(0, reel);
    _pushNotification(NotificationKind.update, 'Reel posted', 'Your reel is live in the Reels feed.');
    notifyListeners();
    return reel;
  }

  Future<void> deleteReel(String id) async {
    await reelRepo.delete(id);
    _reels.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  // --------------------------------------------------------------- reviews
  /// Movie reviews, newest first.
  List<Review> get reviews => [..._reviews]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  /// Members and admins can review movies; guests can't.
  bool get canReview => _user != null;

  bool canDeleteReview(Review r) => isAdmin || (_user != null && r.authorId == (myProfile?.id ?? _user!.id));

  bool isHelpful(String reviewId) => _helpful.contains(reviewId);
  int helpfulCount(Review r) => r.helpful + (_helpful.contains(r.id) ? 1 : 0);

  void toggleHelpful(String reviewId) {
    _helpful.contains(reviewId) ? _helpful.remove(reviewId) : _helpful.add(reviewId);
    notifyListeners();
  }

  /// Posts a movie review as the signed-in member or admin.
  Future<Review> addReview({
    required String movieTitle,
    required int rating,
    required String text,
    String? language,
  }) async {
    final u = _user;
    if (u == null) throw StateError('Log in to write a review');
    final me = u.isAdmin ? null : myProfile;
    final review = await reviewRepo.save(Review(
      id: 'rev_${DateTime.now().microsecondsSinceEpoch}',
      movieTitle: movieTitle.trim(),
      language: (language?.trim().isEmpty ?? true) ? null : language!.trim(),
      authorId: me?.id ?? u.id,
      authorName: me?.name ?? u.name,
      authorPhoto: me?.photo ?? '',
      authorIsAdmin: u.isAdmin,
      rating: rating.clamp(1, 5),
      text: text.trim(),
      createdAt: DateTime.now(),
    ));
    _reviews.insert(0, review);
    notifyListeners();
    return review;
  }

  Future<void> deleteReview(Review r) async {
    if (!canDeleteReview(r)) return;
    await reviewRepo.delete(r.id);
    _reviews.removeWhere((e) => e.id == r.id);
    notifyListeners();
  }

  // ------------------------------------------------- auditions & events
  String? get homeCity => _homeCity;
  void setHomeCity(String? city) {
    _homeCity = city;
    notifyListeners();
  }

  List<Opportunity> get allOpportunities => List.unmodifiable(_opportunities);

  /// Live postings that are still accepting applications, soonest deadline first.
  List<Opportunity> get openOpportunities =>
      _opportunities.where((o) => o.isOpen).toList()..sort((a, b) => a.deadline.compareTo(b.deadline));

  Opportunity? opportunityById(String id) {
    for (final o in _opportunities) {
      if (o.id == id) return o;
    }
    return null;
  }

  MatchResult matchFor(Opportunity o, [Professional? p]) =>
      evaluate(o, p ?? myProfile, craftName: (id) => categoryById(id).singular);

  /// Number of directory members a posting is delivered to.
  int matchingMemberCount(Opportunity o) =>
      directory.where((p) => p.id != _myProfileId || o.postedById != _user?.id).where((p) => matchFor(o, p).eligible).length;

  bool isMyPosting(Opportunity o) => _user != null && o.postedById == _user!.id;

  /// "For you": open postings the signed-in member qualifies for.
  List<Opportunity> get forYou {
    final me = myProfile;
    if (me == null) return [];
    return openOpportunities.where((o) => !isMyPosting(o) && matchFor(o, me).eligible).toList();
  }

  List<Opportunity> searchOpportunities({
    String query = '',
    OpportunityType? type,
    String? city,
    String? craftId,
    int? withinDays,
  }) {
    final q = query.trim().toLowerCase();
    final now = DateTime.now();
    return openOpportunities.where((o) {
      if (type != null && o.type != type) return false;
      if (city != null && o.city != city) return false;
      if (craftId != null && o.crafts.isNotEmpty && !o.crafts.contains(craftId)) return false;
      if (withinDays != null && o.eventDate.difference(now).inDays > withinDays) return false;
      if (q.isEmpty) return true;
      return o.title.toLowerCase().contains(q) ||
          o.organiser.toLowerCase().contains(q) ||
          o.city.toLowerCase().contains(q) ||
          (o.roleName?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  List<String> get opportunityCities => (openOpportunities.map((o) => o.city).toSet().toList()..sort());

  // Applications -------------------------------------------------------
  Application? myApplicationFor(String opportunityId) {
    if (_myProfileId == null) return null;
    for (final a in _applications) {
      if (a.opportunityId == opportunityId && a.professionalId == _myProfileId) return a;
    }
    return null;
  }

  List<Application> get myApplications =>
      _applications.where((a) => a.professionalId == _myProfileId).toList()..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  List<Application> applicantsFor(String opportunityId) =>
      _applications.where((a) => a.opportunityId == opportunityId).toList()
        ..sort((a, b) {
          final s = b.status.step.compareTo(a.status.step);
          return s != 0 ? s : b.appliedAt.compareTo(a.appliedAt);
        });

  int applicantCount(String opportunityId) => _applications.where((a) => a.opportunityId == opportunityId).length;

  Future<Application> apply(String opportunityId, {String note = ''}) async {
    final o = opportunityById(opportunityId)!;
    final now = DateTime.now();
    final app = await opportunityRepo.saveApplication(Application(
      id: 'app_${now.microsecondsSinceEpoch}',
      opportunityId: opportunityId,
      professionalId: _myProfileId!,
      note: note.trim(),
      appliedAt: now,
      updatedAt: now,
    ));
    _applications.add(app);
    _pushNotification(
      NotificationKind.application,
      o.type == OpportunityType.event ? 'You’re registered' : 'Application sent',
      '${o.organiser} received your profile, portfolio and showreel for “${o.title}”.',
      opportunityId: o.id,
    );
    notifyListeners();
    _scheduleDemoResponse(app, o);
    return app;
  }

  /// Demo only: a fictional organiser shortlists the member a few seconds
  /// after they apply, so presenters can show the full notification loop.
  void _scheduleDemoResponse(Application app, Opportunity o) {
    if (o.type == OpportunityType.event || isMyPosting(o) || !_demoResponsesScheduled.add(app.id)) return;
    Future.delayed(const Duration(seconds: 12), () async {
      final current = _applications.where((a) => a.id == app.id).firstOrNull;
      if (current == null || current.status != ApplicationStatus.applied || _ownerOf(app.professionalId) == null) return;
      await setApplicationStatus(app.id, ApplicationStatus.shortlisted);
    });
  }

  Future<void> withdraw(String applicationId) async {
    _applications.removeWhere((a) => a.id == applicationId);
    notifyListeners();
  }

  Future<void> setApplicationStatus(String applicationId, ApplicationStatus status) async {
    final i = _applications.indexWhere((a) => a.id == applicationId);
    if (i < 0) return;
    final updated = await opportunityRepo.saveApplication(_applications[i].copyWith(status: status));
    _applications[i] = updated;
    final applicantAccount = _ownerOf(updated.professionalId);
    if (applicantAccount != null) {
      final o = opportunityById(updated.opportunityId);
      final (title, body) = switch (status) {
        ApplicationStatus.shortlisted => ('You’ve been shortlisted', '${o?.organiser} shortlisted you for “${o?.title}”.'),
        ApplicationStatus.auditionCall => ('Audition call!', '${o?.organiser} invited you to audition for “${o?.title}”.'),
        ApplicationStatus.selected => ('You’re selected 🎬', 'Congratulations — ${o?.organiser} selected you for “${o?.title}”.'),
        ApplicationStatus.notSelected => ('Application update', '${o?.organiser} has moved ahead with other applicants for “${o?.title}”.'),
        ApplicationStatus.applied => ('Application updated', 'Your application for “${o?.title}” was updated.'),
      };
      _pushNotification(NotificationKind.application, title, body, opportunityId: o?.id, toUserId: applicantAccount);
    }
    notifyListeners();
  }

  // Posting ------------------------------------------------------------
  List<Opportunity> get myPostings =>
      _opportunities.where(isMyPosting).toList()..sort((a, b) => b.postedAt.compareTo(a.postedAt));

  String newOpportunityId() => 'opp_user_${DateTime.now().millisecondsSinceEpoch}';

  /// Members' postings go to the admin review queue first.
  Future<Opportunity> submitOpportunity(Opportunity draft) async {
    final saved = await opportunityRepo.save(draft.copyWith(status: PostingStatus.pending));
    _opportunities.add(saved);
    _pushNotification(
      NotificationKind.system,
      'Casting call submitted',
      '“${saved.title}” is in review. Once approved it will be sent to ${matchingMemberCount(saved)} matching members. '
          '(Demo: log out and approve it via Admin login.)',
      opportunityId: saved.id,
    );
    notifyListeners();
    return saved;
  }

  List<Opportunity> get pendingPostings => _opportunities.where((o) => o.status == PostingStatus.pending).toList();

  Future<void> setPostingStatus(String id, PostingStatus status) async {
    final i = _opportunities.indexWhere((o) => o.id == id);
    if (i < 0) return;
    final o = await opportunityRepo.save(_opportunities[i].copyWith(status: status));
    _opportunities[i] = o;
    if (status == PostingStatus.live) {
      _pushNotification(NotificationKind.approval, 'Your ${o.type.label.toLowerCase()} is live',
          '“${o.title}” was approved and sent to ${matchingMemberCount(o)} matching members.',
          opportunityId: o.id, toUserId: o.postedById);
      // Targeted delivery: every member account whose profile matches gets
      // the posting straight away.
      for (final e in _profileOf.entries) {
        final p = byId(e.value);
        if (e.key == o.postedById || p == null || !matchFor(o, p).eligible) continue;
        _pushNotification(
          NotificationKind.casting,
          'New ${o.type.label.toLowerCase()} matches you',
          '${o.organiser} · ${o.city}. ${o.title}.',
          opportunityId: o.id,
          toUserId: e.key,
        );
      }
    } else if (status == PostingStatus.rejected) {
      _pushNotification(NotificationKind.rejected, 'Posting not approved',
          '“${o.title}” didn’t pass review. Edit the details and submit again.',
          opportunityId: o.id, toUserId: o.postedById);
    }
    notifyListeners();
  }

  // -------------------------------------------------------------- settings
  AppSettings get settings => _settings;

  void updateSettings(AppSettings s) {
    _settings = s;
    notifyListeners();
  }

  // ----------------------------------------------------------------- admin
  int get totalProfessionals => _professionals.length;
  int get pendingCount => _professionals.where((p) => p.status == ProfileStatus.pending).length;
  int get approvedCount => _professionals.where((p) => p.status == ProfileStatus.approved).length;
  int get rejectedCount => _professionals.where((p) => p.status == ProfileStatus.rejected).length;
  int get featuredCount => _professionals.where((p) => p.isFeatured && p.isApproved).length;

  List<Professional> get recentRegistrations =>
      ([..._professionals]..sort((a, b) => b.joinedAt.compareTo(a.joinedAt))).take(6).toList();

  Future<void> setStatus(String id, ProfileStatus status) async {
    final p = byId(id);
    if (p == null) return;
    final updated = p.copyWith(
      status: status,
      // Rejected profiles can't stay featured.
      isFeatured: status == ProfileStatus.approved ? p.isFeatured : false,
    );
    _upsert(await professionalRepo.save(updated));
    final owner = _ownerOf(id);
    if (owner != null && status != ProfileStatus.pending) {
      status == ProfileStatus.approved
          ? _pushNotification(NotificationKind.approval, 'Profile approved',
              'Your profile passed review and is now visible in the CinemaCinema directory.', toUserId: owner)
          : _pushNotification(NotificationKind.rejected, 'Profile needs changes',
              'Your profile was not approved. Please update your details and resubmit.', toUserId: owner);
      notifyListeners();
    }
  }

  Future<void> toggleFeatured(String id) async {
    final p = byId(id);
    if (p == null || !p.isApproved) return;
    _upsert(await professionalRepo.save(p.copyWith(isFeatured: !p.isFeatured)));
    final owner = _ownerOf(id);
    if (owner != null && !p.isFeatured) {
      _pushNotification(NotificationKind.featured, 'You’re featured!',
          'Your profile now appears in the Featured Professionals carousel.', toUserId: owner);
      notifyListeners();
    }
  }

  Future<void> toggleVerified(String id) async {
    final p = byId(id);
    if (p == null) return;
    _upsert(await professionalRepo.save(p.copyWith(isVerified: !p.isVerified)));
  }
}
