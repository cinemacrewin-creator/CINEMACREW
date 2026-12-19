import '../../mock/mock_categories.dart';
import '../../mock/mock_notifications.dart';
import '../../mock/mock_opportunities.dart';
import '../../mock/mock_reels.dart';
import '../../models/review.dart';
import '../../models/opportunity.dart';
import '../../models/reel.dart';
import '../../mock/mock_professionals.dart';
import '../../models/app_notification.dart';
import '../../models/app_user.dart';
import '../../models/craft_category.dart';
import '../../models/professional.dart';
import '../repositories.dart';

/// Simulated network latency so loading states are visible in the demo.
Future<void> _latency([int ms = 250]) => Future.delayed(Duration(milliseconds: ms));

class MockProfessionalRepository implements ProfessionalRepository {
  final List<Professional> _store = [...buildMockProfessionals(), buildDemoUserProfile()];

  @override
  Future<List<Professional>> fetchAll() async {
    await _latency();
    return List.unmodifiable(_store);
  }

  @override
  Future<Professional> save(Professional p) async {
    await _latency(150);
    final i = _store.indexWhere((e) => e.id == p.id);
    i >= 0 ? _store[i] = p : _store.add(p);
    return p;
  }

  @override
  Future<void> delete(String id) async {
    await _latency(150);
    _store.removeWhere((e) => e.id == id);
  }
}

class MockCategoryRepository implements CategoryRepository {
  final List<CraftCategory> _store = [...mockCategories];

  @override
  Future<List<CraftCategory>> fetchAll() async {
    await _latency(100);
    return List.unmodifiable(_store);
  }

  @override
  Future<CraftCategory> save(CraftCategory c) async {
    await _latency(100);
    final i = _store.indexWhere((e) => e.id == c.id);
    i >= 0 ? _store[i] = c : _store.add(c);
    return c;
  }
}

class MockOpportunityRepository implements OpportunityRepository {
  final List<Opportunity> _store = buildMockOpportunities();
  final List<Application> _apps = buildMockApplications();

  @override
  Future<List<Opportunity>> fetchAll() async {
    await _latency();
    return List.unmodifiable(_store);
  }

  @override
  Future<Opportunity> save(Opportunity o) async {
    await _latency(150);
    final i = _store.indexWhere((e) => e.id == o.id);
    i >= 0 ? _store[i] = o : _store.add(o);
    return o;
  }

  @override
  Future<List<Application>> fetchApplications() async {
    await _latency(100);
    return List.unmodifiable(_apps);
  }

  @override
  Future<Application> saveApplication(Application a) async {
    await _latency(250);
    final i = _apps.indexWhere((e) => e.id == a.id);
    i >= 0 ? _apps[i] = a : _apps.add(a);
    return a;
  }
}

class MockReelRepository implements ReelRepository {
  final List<Reel> _store = buildMockReels();

  @override
  Future<List<Reel>> fetchAll() async {
    await _latency(150);
    return List.unmodifiable(_store);
  }

  @override
  Future<Reel> save(Reel r) async {
    await _latency(300);
    final i = _store.indexWhere((e) => e.id == r.id);
    i >= 0 ? _store[i] = r : _store.insert(0, r);
    return r;
  }

  @override
  Future<void> delete(String id) async {
    await _latency(100);
    _store.removeWhere((e) => e.id == id);
  }
}

/// Starts empty: reviews come only from members and admins using the app.
class MockReviewRepository implements ReviewRepository {
  final List<Review> _store = [];

  @override
  Future<List<Review>> fetchAll() async {
    await _latency(100);
    return List.unmodifiable(_store);
  }

  @override
  Future<Review> save(Review r) async {
    await _latency(250);
    final i = _store.indexWhere((e) => e.id == r.id);
    i >= 0 ? _store[i] = r : _store.insert(0, r);
    return r;
  }

  @override
  Future<void> delete(String id) async {
    await _latency(100);
    _store.removeWhere((e) => e.id == id);
  }
}

class MockNotificationRepository implements NotificationRepository {
  @override
  Future<List<AppNotification>> fetchForUser(String userId) async {
    await _latency(100);
    return buildMockNotifications();
  }
}

class MockAuthRepository implements AuthRepository {
  static const demoEmail = 'demo@cinemacrew.app';
  static const demoPhone = '0000012345'; // matches the demo user's dummy number
  static const demoPassword = 'demo1234';
  static const adminEmail = 'admin@cinemacrew.app';
  static const adminPassword = 'admin1234';

  static const _adminUser = AppUser(
    id: 'admin_1',
    name: 'Platform Admin',
    email: adminEmail,
    phone: '',
    city: 'Hyderabad',
    craftId: '',
    isAdmin: true,
  );

  static const _demoUser = AppUser(
    id: 'user_demo',
    name: 'Aarav Sharma',
    email: demoEmail,
    phone: '+91 00000 12345',
    city: 'Hyderabad',
    craftId: 'directors',
    isDemo: true,
    // id must stay 'user_demo' — seeded casting calls are posted by it.
  );

  // In-memory "accounts" created through the Register screen this session.
  final Map<String, (AppUser, String)> _accounts = {};

  @override
  Future<AppUser> login(String identifier, String password) async {
    await _latency(700);
    final id = identifier.trim().toLowerCase();
    if (id == adminEmail) {
      throw const AuthException('This is an admin account. Use “Admin login” on the welcome screen.');
    }
    final digits = _last10(id);
    if ((id == demoEmail || digits == demoPhone) && password == demoPassword) return _demoUser;
    for (final (user, pass) in _accounts.values) {
      final matches = user.email == id || (digits != null && digits == _last10(user.phone));
      if (matches && pass == password) return user;
    }
    throw const AuthException('Those details don’t match a demo account. Try demo@cinemacrew.app / demo1234.');
  }

  /// Last 10 digits of a phone-like string, or null if it isn't one.
  static String? _last10(String s) {
    if (s.contains('@')) return null;
    final d = s.replaceAll(RegExp(r'\D'), '');
    return d.length >= 10 ? d.substring(d.length - 10) : null;
  }

  @override
  Future<AppUser> loginAdmin(String email, String password) async {
    await _latency(700);
    if (email.trim().toLowerCase() == adminEmail && password == adminPassword) return _adminUser;
    throw const AuthException('Invalid admin credentials.');
  }

  @override
  Future<AppUser> loginAsDemo() async {
    await _latency(500);
    return _demoUser;
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String city,
    required String craftId,
  }) async {
    await _latency(900);
    final key = email.trim().toLowerCase();
    if (key == demoEmail || _accounts.containsKey(key)) {
      throw const AuthException('An account with this email already exists in this demo session.');
    }
    final user = AppUser(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: key,
      phone: phone.trim(),
      city: city,
      craftId: craftId,
    );
    _accounts[key] = (user, password);
    return user;
  }

  @override
  Future<void> requestPasswordReset(String identifier) => _latency(600);

  @override
  Future<void> logout() => _latency(150);
}
