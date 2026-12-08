import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../widgets/brand.dart';
import '../../widgets/labels.dart';

/// Shared chrome for login / register.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.eyebrow, required this.title, required this.subtitle, required this.child});
  final String eyebrow;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Wordmark(size: 13),
          centerTitle: true,
          leading: const BackButton(),
        ),
        body: SafeArea(
          top: false,
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                MonoLabel(eyebrow, color: AppColors.brandText),
                const SizedBox(height: 8),
                Text(title, style: AppText.heading(30, weight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(subtitle, style: AppText.ui(14.5, color: AppColors.inkMuted)),
                const SizedBox(height: 28),
                child,
              ]),
            ),
          ),
        ),
      );
}
