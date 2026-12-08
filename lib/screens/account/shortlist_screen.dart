import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../state/app_scope.dart';
import '../../widgets/buttons.dart';
import '../../widgets/labels.dart';
import '../../widgets/media.dart';
import '../../widgets/professional_cards.dart';

class ShortlistScreen extends StatelessWidget {
  const ShortlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final list = context.watchState.shortlist;
    return Scaffold(
      appBar: AppBar(title: const Text('Shortlist')),
      body: list.isEmpty
          ? Center(
              child: EmptyState(
                icon: Icons.bookmarks_outlined,
                title: 'No one shortlisted yet',
                message: 'Tap the bookmark on any profile to save it here for your next production.',
                action: GoldButton(label: 'Browse professionals', expand: false, onPressed: () => Routes.openListing(context)),
              ),
            )
          : ListView.separated(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 32 + MediaQuery.paddingOf(context).bottom),
              itemCount: list.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) => i == 0
                  ? MonoLabel('${list.length} saved')
                  : ProfessionalListCard(pro: list[i - 1]),
            ),
    );
  }
}
