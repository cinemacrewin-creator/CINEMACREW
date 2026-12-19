import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/models/review.dart';
import '../../state/app_scope.dart';
import '../../widgets/buttons.dart';
import '../../widgets/inputs.dart';
import '../../widgets/labels.dart';
import '../../widgets/media.dart';
import '../shell/main_shell.dart';

/// Movie reviews written by members and admins. Used as the Reviews tab and,
/// with [standalone], as a full page opened from the admin dashboard.
class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key, this.standalone = false});
  final bool standalone;

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  String _q = '';

  /// Which section is showing: admin reviews or user (member) reviews.
  /// Admins start on their own section, everyone else on user reviews.
  late bool _admin = context.readState.isAdmin;

  Future<void> _write() async {
    final posted = await showWriteReview(context);
    // Jump to the section the new review landed in.
    if (posted && mounted) setState(() => _admin = context.readState.isAdmin);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    if (!state.isLoaded) return const PageSkeleton();

    final adminCount = state.reviews.where((r) => r.authorIsAdmin).length;
    final userCount = state.reviews.length - adminCount;
    final all = state.reviews.where((r) => r.authorIsAdmin == _admin).toList();
    final q = _q.trim().toLowerCase();
    final shown = q.isEmpty
        ? all
        : all
              .where((r) => r.movieTitle.toLowerCase().contains(q) || (r.language?.toLowerCase().contains(q) ?? false))
              .toList();

    final body = CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (widget.standalone) ...[
                        RoundIconButton(
                          icon: Icons.arrow_back_rounded,
                          tooltip: 'Back',
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Text('Movie Reviews', style: AppText.heading(26, weight: FontWeight.w800)),
                      ),
                      GoldButton(
                        label: 'Write',
                        icon: Icons.rate_review_outlined,
                        expand: false,
                        pill: true,
                        height: 38,
                        onPressed: _write,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Watched something? Tell the industry what you thought.',
                    style: AppText.ui(14, color: AppColors.inkMuted),
                  ),
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        FilterPill(
                          label: 'User Reviews · $userCount',
                          icon: Icons.groups_outlined,
                          selected: !_admin,
                          onTap: () => setState(() => _admin = false),
                        ),
                        const SizedBox(width: 8),
                        FilterPill(
                          label: 'Admin Reviews · $adminCount',
                          icon: Icons.verified_outlined,
                          selected: _admin,
                          onTap: () => setState(() => _admin = true),
                        ),
                      ],
                    ),
                  ),
                  if (all.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    SearchField(hint: 'Search by movie or language', onChanged: (v) => setState(() => _q = v)),
                  ],
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
        if (all.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 40),
              child: EmptyState(
                icon: Icons.movie_filter_outlined,
                title: _admin ? 'No admin reviews yet' : 'No user reviews yet',
                message: _admin
                    ? 'Reviews posted by the CinemaCinema admin team appear here.'
                    : 'Reviews from members appear here. Be the first to review a movie.',
                action: state.isAdmin == _admin
                    ? GoldButton(
                        label: 'Write a review',
                        icon: Icons.rate_review_outlined,
                        expand: false,
                        onPressed: _write,
                      )
                    : null,
              ),
            ),
          )
        else if (shown.isEmpty)
          const SliverToBoxAdapter(
            child: EmptyState(icon: Icons.search_off_rounded, title: 'No matches', message: 'Try another movie name.'),
          )
        else
          SliverList.separated(
            itemCount: shown.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ReviewCard(review: shown[i]),
            ),
          ),
        SliverToBoxAdapter(child: SizedBox(height: widget.standalone ? 32 : kNavClearance + 16)),
      ],
    );

    return widget.standalone ? Scaffold(backgroundColor: AppColors.bg, body: body) : body;
  }
}

/// One movie review: title, stars, text, author, "helpful" and delete.
class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key, required this.review});
  final Review review;

  static String _ago(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inDays >= 30) return '${d.inDays ~/ 30} mo ago';
    if (d.inDays >= 1) return '${d.inDays}d ago';
    if (d.inHours >= 1) return '${d.inHours}h ago';
    if (d.inMinutes >= 1) return '${d.inMinutes}m ago';
    return 'just now';
  }

  Future<void> _delete(BuildContext context) async {
    final state = context.readState;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this review?'),
        content: Text('“${review.movieTitle}” review by ${review.authorName} will be removed.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) await state.deleteReview(review);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    final helpful = state.isHelpful(review.id);
    return SurfaceCard(
      elevated: true,
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: AppColors.brandTint, borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.movie_outlined, color: AppColors.brandText, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review.movieTitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.heading(17)),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        StarRow(rating: review.rating.toDouble(), size: 15),
                        if (review.language != null) ...[
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              review.language!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.ui(12.5, color: AppColors.inkMuted),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (state.canDeleteReview(review))
                IconButton(
                  tooltip: 'Delete review',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _delete(context),
                  icon: const Icon(Icons.delete_outline_rounded, size: 20, color: AppColors.inkMuted),
                )
              else
                const SizedBox(width: 8),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 10, right: 8),
            child: Text(review.text, style: AppText.ui(14, height: 1.45)),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Avatar(path: review.authorPhoto, initials: review.authorInitials, size: 26),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  review.authorName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.ui(13, weight: FontWeight.w600),
                ),
              ),
              if (review.authorIsAdmin) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(6)),
                  child: Text(
                    'ADMIN',
                    style: AppText.tech(9, color: Colors.white, weight: FontWeight.w700),
                  ),
                ),
              ],
              const SizedBox(width: 6),
              Text('· ${_ago(review.createdAt)}', style: AppText.ui(12, color: AppColors.inkFaint)),
              const Spacer(),
              Pressable(
                onTap: () {
                  HapticFeedback.selectionClick();
                  state.toggleHelpful(review.id);
                },
                borderRadius: 16,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        helpful ? Icons.thumb_up_alt_rounded : Icons.thumb_up_alt_outlined,
                        size: 16,
                        color: helpful ? AppColors.brandText : AppColors.inkMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${state.helpfulCount(review)}',
                        style: AppText.ui(
                          12.5,
                          weight: FontWeight.w600,
                          color: helpful ? AppColors.brandText : AppColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Read-only stars.
class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.rating, this.size = 16});
  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 1; i <= 5; i++)
        Icon(
          rating >= i
              ? Icons.star_rounded
              : rating >= i - 0.5
              ? Icons.star_half_rounded
              : Icons.star_outline_rounded,
          size: size,
          color: AppColors.gold,
        ),
    ],
  );
}

/// Opens the "write a movie review" sheet. Guests are asked to log in.
/// Returns true when a review was posted.
Future<bool> showWriteReview(BuildContext context) async {
  final state = context.readState;
  if (!state.canReview) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Log in to write a review')));
    Routes.openLogin(context);
    return false;
  }
  final posted = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.bg,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => const _WriteReviewSheet(),
  );
  if (posted == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(state.isAdmin ? 'Posted to Admin Reviews.' : 'Thanks! Your review is live in User Reviews.'),
      ),
    );
  }
  return posted == true;
}

class _WriteReviewSheet extends StatefulWidget {
  const _WriteReviewSheet();

  @override
  State<_WriteReviewSheet> createState() => _WriteReviewSheetState();
}

class _WriteReviewSheetState extends State<_WriteReviewSheet> {
  int _rating = 0;
  final _title = TextEditingController();
  final _language = TextEditingController();
  final _text = TextEditingController();
  late final _fields = Listenable.merge([_title, _text]);
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _language.dispose();
    _text.dispose();
    super.dispose();
  }

  bool get _valid => _title.text.trim().isNotEmpty && _rating > 0 && _text.text.trim().length >= 10;

  Future<void> _post() async {
    if (!_valid) return;
    setState(() => _saving = true);
    await context.readState.addReview(
      movieTitle: _title.text,
      language: _language.text,
      rating: _rating,
      text: _text.text,
    );
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 14),
            Text('Review a movie', style: AppText.heading(22, weight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(
              context.readState.isAdmin ? 'Posting as admin · appears in Admin Reviews' : 'Appears in User Reviews',
              style: AppText.ui(13, color: AppColors.inkMuted),
            ),
            const SizedBox(height: 14),
            LabeledField(
              label: 'Movie name',
              controller: _title,
              hint: 'Which movie did you watch?',
              prefixIcon: Icons.movie_outlined,
            ),
            const SizedBox(height: 12),
            LabeledField(
              label: 'Language (optional)',
              controller: _language,
              hint: 'e.g. Telugu',
              prefixIcon: Icons.translate_rounded,
            ),
            const SizedBox(height: 14),
            Text(
              'Your rating',
              style: AppText.ui(13, weight: FontWeight.w600, color: AppColors.inkMuted),
            ),
            Row(
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    tooltip: '$i star${i == 1 ? '' : 's'}',
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      setState(() => _rating = i);
                    },
                    icon: Icon(
                      i <= _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                      size: 34,
                      color: AppColors.gold,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            LabeledField(
              label: 'Your review',
              controller: _text,
              hint: 'What worked, what didn’t? No spoilers please.',
              maxLines: 4,
              maxLength: 500,
              textInputAction: TextInputAction.newline,
              keyboardType: TextInputType.multiline,
            ),
            const SizedBox(height: 12),
            ListenableBuilder(
              listenable: _fields,
              builder: (_, _) => GoldButton(label: 'Post review', loading: _saving, onPressed: _valid ? _post : null),
            ),
          ],
        ),
      ),
    ),
  );
}
