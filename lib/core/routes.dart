import 'package:flutter/material.dart';

import '../screens/account/notifications_screen.dart';
import '../screens/account/settings_screen.dart';
import '../screens/account/shortlist_screen.dart';
import '../screens/admin/admin_categories_screen.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/admin/admin_postings_screen.dart';
import '../screens/admin/admin_professionals_screen.dart';
import '../screens/auditions/applicants_screen.dart';
import '../screens/auditions/my_applications_screen.dart';
import '../screens/auditions/my_postings_screen.dart';
import '../screens/auditions/opportunity_detail_screen.dart';
import '../screens/auditions/post_opportunity_screen.dart';
import '../screens/auth/admin_login_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/listing/listing_screen.dart';
import '../screens/my_profile/profile_form_screen.dart';
import '../screens/profile/artist_profile_screen.dart';
import '../screens/profile/portfolio_screen.dart';
import '../screens/reel/screening_room_screen.dart';
import '../screens/shell/main_shell.dart';
import '../screens/welcome_screen.dart';
import '../data/models/professional.dart';
import 'motion.dart';

/// Central, type-safe navigation helpers. Every screen transition in the
/// app goes through here so back-stack behaviour stays consistent.
abstract final class Routes {
  static Future<T?> _push<T>(BuildContext context, Widget page, {String? name, bool fullscreen = false}) =>
      Navigator.of(context).push<T>(
        CinemaPageRoute(builder: (_) => page, settings: RouteSettings(name: name), fullscreenDialog: fullscreen),
      );

  // ---- entry / auth
  static void goWelcome(BuildContext context) => Navigator.of(context).pushAndRemoveUntil(
        CinemaPageRoute(builder: (_) => const WelcomeScreen(), settings: const RouteSettings(name: '/')),
        (_) => false,
      );

  static void goHome(BuildContext context) => Navigator.of(context).pushAndRemoveUntil(
        CinemaPageRoute(builder: (_) => const MainShell(), settings: const RouteSettings(name: '/home')),
        (_) => false,
      );

  static Future<void> openLogin(BuildContext context) => _push(context, const LoginScreen(), name: '/login');
  static Future<void> openRegister(BuildContext context) => _push(context, const RegisterScreen(), name: '/register');

  // ---- discovery
  static Future<void> openListing(BuildContext context, {String? craftId, String? city, String? query, bool focusSearch = false}) =>
      _push(context, ListingScreen(craftId: craftId, city: city, query: query, focusSearch: focusSearch), name: '/listing');

  static Future<void> openProfile(BuildContext context, String id) =>
      _push(context, ArtistProfileScreen(professionalId: id), name: '/profile/$id');

  static Future<void> openPortfolio(BuildContext context, String id, {bool editable = false}) =>
      _push(context, PortfolioScreen(professionalId: id, editable: editable), name: '/portfolio/$id');

  static Future<void> openReel(BuildContext context, String id, {bool fromProfile = false}) => _push(
      context, ScreeningRoomScreen(professionalId: id, fromProfile: fromProfile),
      name: '/reel/$id', fullscreen: true);

  // ---- account
  static Future<Professional?> openProfileForm(BuildContext context, {bool edit = false}) =>
      _push<Professional>(context, ProfileFormScreen(isEdit: edit), name: edit ? '/profile/edit' : '/profile/create');

  static Future<void> openSettings(BuildContext context) => _push(context, const SettingsScreen(), name: '/settings');
  static Future<void> openNotifications(BuildContext context) =>
      _push(context, const NotificationsScreen(), name: '/notifications');
  static Future<void> openShortlist(BuildContext context) => _push(context, const ShortlistScreen(), name: '/shortlist');

  // ---- auditions & events
  static Future<void> openOpportunity(BuildContext context, String id, {bool apply = false}) =>
      _push(context, OpportunityDetailScreen(opportunityId: id, openApply: apply), name: '/opportunity/$id');

  static Future<void> openPostOpportunity(BuildContext context) =>
      _push(context, const PostOpportunityScreen(), name: '/opportunity/new', fullscreen: true);

  static Future<void> openMyApplications(BuildContext context) =>
      _push(context, const MyApplicationsScreen(), name: '/applications');

  static Future<void> openMyPostings(BuildContext context) =>
      _push(context, const MyPostingsScreen(), name: '/postings');

  static Future<void> openApplicants(BuildContext context, String opportunityId) =>
      _push(context, ApplicantsScreen(opportunityId: opportunityId), name: '/postings/$opportunityId/applicants');

  // ---- admin (separate session)
  static Future<void> openAdminLogin(BuildContext context) =>
      _push(context, const AdminLoginScreen(), name: '/admin/login');

  /// Admin dashboard becomes the root — admins never see member tabs.
  static void goAdmin(BuildContext context) => Navigator.of(context).pushAndRemoveUntil(
        CinemaPageRoute(builder: (_) => const AdminDashboardScreen(), settings: const RouteSettings(name: '/admin')),
        (_) => false,
      );

  static Future<void> openAdminPostings(BuildContext context) =>
      _push(context, const AdminPostingsScreen(), name: '/admin/postings');

  static Future<void> openAdminProfessionals(BuildContext context, {AdminFilter filter = AdminFilter.all}) =>
      _push(context, AdminProfessionalsScreen(initialFilter: filter), name: '/admin/professionals');
  static Future<void> openAdminCategories(BuildContext context) =>
      _push(context, const AdminCategoriesScreen(), name: '/admin/categories');
}
