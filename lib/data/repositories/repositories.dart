import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/craft_category.dart';
import '../models/opportunity.dart';
import '../models/reel.dart';
import '../models/review.dart';
import '../models/professional.dart';

/// Backend-agnostic contracts. The demo ships with in-memory mock
/// implementations (see `mock/`); a Firebase/REST implementation can be
/// dropped in later without touching any screen.

abstract interface class ProfessionalRepository {
  Future<List<Professional>> fetchAll();
  Future<Professional> save(Professional professional);
  Future<void> delete(String id);
}

abstract interface class CategoryRepository {
  Future<List<CraftCategory>> fetchAll();
  Future<CraftCategory> save(CraftCategory category);
}

abstract interface class OpportunityRepository {
  Future<List<Opportunity>> fetchAll();
  Future<Opportunity> save(Opportunity opportunity);
  Future<List<Application>> fetchApplications();
  Future<Application> saveApplication(Application application);
}

abstract interface class ReelRepository {
  Future<List<Reel>> fetchAll();
  Future<Reel> save(Reel reel);
  Future<void> delete(String id);
}

abstract interface class NotificationRepository {
  Future<List<AppNotification>> fetchForUser(String userId);
}

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;
  @override
  String toString() => message;
}

abstract interface class AuthRepository {
  /// [identifier] is an email or mobile number.
  Future<AppUser> login(String identifier, String password);
  Future<AppUser> loginAsDemo();

  /// Admin accounts are separate from member accounts.
  Future<AppUser> loginAdmin(String email, String password);
  Future<AppUser> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String city,
    required String craftId,
  });
  Future<void> requestPasswordReset(String identifier);
  Future<void> logout();
}

abstract interface class ReviewRepository {
  Future<List<Review>> fetchAll();
  Future<Review> save(Review review);
  Future<void> delete(String id);
}
