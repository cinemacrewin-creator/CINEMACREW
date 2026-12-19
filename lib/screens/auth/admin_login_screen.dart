import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/validators.dart';
import '../../data/repositories/mock/mock_repositories.dart';
import '../../data/repositories/repositories.dart';
import '../../state/app_scope.dart';
import '../../widgets/buttons.dart';
import '../../widgets/inputs.dart';
import '../../widgets/media.dart';

/// Separate sign-in for platform administrators. Admin accounts cannot use
/// the member login, and members cannot sign in here.
class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _obscure = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final state = context.readState;
    try {
      await state.load();
      await state.loginAdmin(_email.text, _pass.text);
      if (mounted) Routes.goAdmin(context);
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(),
        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Form(
            key: _form,
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.centerLeft,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(18)),
                  child: const Icon(Icons.admin_panel_settings_outlined, color: AppColors.brand, size: 28),
                ),
              ),
              const SizedBox(height: 16),
              Text('Admin login', style: AppText.heading(30, weight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text('For CinemaCinema staff only. Review profiles, casting calls and categories.',
                  style: AppText.ui(14.5, color: AppColors.inkMuted)),
              const SizedBox(height: 28),
              LabeledField(
                label: 'Admin email',
                controller: _email,
                prefixIcon: Icons.alternate_email,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
              ),
              const SizedBox(height: 18),
              LabeledField(
                label: 'Password',
                controller: _pass,
                obscure: _obscure,
                prefixIcon: Icons.lock_outline,
                validator: Validators.password,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _login(),
                suffix: IconButton(
                  icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                SurfaceCard(
                  color: AppColors.tintRose,
                  borderColor: AppColors.tintRose,
                  padding: const EdgeInsets.all(12),
                  child: Row(children: [
                    const Icon(Icons.error_outline, color: AppColors.danger, size: 18),
                    const SizedBox(width: 10),
                    Expanded(child: Text(_error!, style: AppText.ui(13))),
                  ]),
                ),
              ],
              const SizedBox(height: 24),
              GoldButton(label: 'Sign in as admin', loading: _busy, onPressed: _login),
              const SizedBox(height: 20),
              Pressable(
                onTap: () => setState(() {
                  _email.text = MockAuthRepository.adminEmail;
                  _pass.text = MockAuthRepository.adminPassword;
                  _error = null;
                }),
                child: SurfaceCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(children: [
                    const Icon(Icons.key_outlined, size: 18, color: AppColors.brandDeep),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('DEMO ADMIN CREDENTIALS · TAP TO FILL', style: AppText.tech(9.5)),
                        const SizedBox(height: 4),
                        Text('${MockAuthRepository.adminEmail}  /  ${MockAuthRepository.adminPassword}',
                            style: AppText.tech(11.5, color: AppColors.ink)),
                      ]),
                    ),
                  ]),
                ),
              ),
            ]),
          ),
        ),
      );
}
