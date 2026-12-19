import 'package:flutter/material.dart';

import '../../core/motion.dart';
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
import 'auth_scaffold.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _pass = TextEditingController();
  bool _obscure = true;
  bool _busy = false;
  bool _demoBusy = false;
  String? _error;

  @override
  void dispose() {
    _id.dispose();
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
      await state.login(_id.text, _pass.text);
      if (mounted) Routes.goHome(context);
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _demo() async {
    setState(() => _demoBusy = true);
    final state = context.readState;
    await state.load();
    await state.loginAsDemo();
    if (mounted) Routes.goHome(context);
  }

  Future<void> _forgot() async {
    final ctrl = TextEditingController(text: _id.text);
    final key = GlobalKey<FormState>();
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        var sending = false;
        return StatefulBuilder(
          builder: (ctx, setSheet) => Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.viewInsetsOf(ctx).bottom + 24),
            child: Form(
              key: key,
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Reset password', style: AppText.heading(20)),
                const SizedBox(height: 6),
                Text('We’ll send a reset link to your email or an OTP to your mobile. (Demo — nothing is actually sent.)',
                    style: AppText.ui(13.5, color: AppColors.inkMuted)),
                const SizedBox(height: 20),
                LabeledField(
                  label: 'Email or mobile',
                  controller: ctrl,
                  prefixIcon: Icons.alternate_email,
                  validator: Validators.emailOrMobile,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 20),
                GoldButton(
                  label: 'Send reset link',
                  loading: sending,
                  onPressed: () async {
                    if (!key.currentState!.validate()) return;
                    setSheet(() => sending = true);
                    await context.readState.requestPasswordReset(ctrl.text);
                    if (ctx.mounted) Navigator.pop(ctx, true);
                  },
                ),
              ]),
            ),
          ),
        );
      },
    );
    ctrl.dispose();
    if (sent == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reset link sent (demo). Use demo1234 for the demo account.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      eyebrow: 'Sign in',
      title: 'Welcome back',
      subtitle: 'Log in to manage your profile, portfolio and shortlists.',
      child: Form(
        key: _form,
        child: AutofillGroup(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            LabeledField(
              label: 'Email or mobile number',
              controller: _id,
              hint: 'you@example.com',
              prefixIcon: Icons.alternate_email,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.emailOrMobile,
              autofillHints: const [AutofillHints.email, AutofillHints.telephoneNumber],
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
              autofillHints: const [AutofillHints.password],
              suffix: IconButton(
                icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            Align(alignment: Alignment.centerRight, child: LinkText('Forgot password?', onTap: _forgot, size: 13)),
            AnimatedSize(
              duration: const Duration(milliseconds: 260),
              curve: const Cubic(0.22, 1, 0.36, 1),
              child: _error == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: SurfaceCard(
                        borderColor: AppColors.danger.withValues(alpha: 0.5),
                        padding: const EdgeInsets.all(12),
                        child: Row(children: [
                          const Icon(Icons.error_outline, color: AppColors.danger, size: 18),
                          const SizedBox(width: 10),
                          Expanded(child: Text(_error!, style: AppText.ui(13, color: AppColors.ink))),
                        ]),
                      ),
                    ),
            ),
            const SizedBox(height: 20),
            GoldButton(label: 'Login', loading: _busy, onPressed: _login),
            const SizedBox(height: 24),
            Row(children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('OR', style: AppText.tech(10)),
              ),
              const Expanded(child: Divider()),
            ]),
            const SizedBox(height: 24),
            OutlineAction(
              label: _demoBusy ? 'Signing in…' : 'Continue as Demo User',
              icon: Icons.play_circle_outline,
              onPressed: _demoBusy ? null : _demo,
            ),
            const SizedBox(height: 16),
            Pressable(
              onTap: () => setState(() {
                _id.text = MockAuthRepository.demoEmail;
                _pass.text = MockAuthRepository.demoPassword;
                _error = null;
              }),
              child: SurfaceCard(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  const Icon(Icons.key_outlined, size: 18, color: AppColors.brandText),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('DEMO CREDENTIALS · TAP TO FILL', style: AppText.tech(9.5)),
                      const SizedBox(height: 4),
                      Text('${MockAuthRepository.demoEmail}  /  ${MockAuthRepository.demoPassword}',
                          style: AppText.tech(11.5, color: AppColors.ink)),
                    ]),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 24),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('New to CinemaCinema? ', style: AppText.ui(14, color: AppColors.inkMuted)),
              // Replace (not push) so Login and Register never stack on each other.
              LinkText('Create an account', onTap: () => Navigator.of(context).pushReplacement(
                    CinemaPageRoute(builder: (_) => const RegisterScreen()),
                  )),
            ]),
            const SizedBox(height: 4),
            Center(
              child: LinkText('Admin? Sign in here', size: 13, color: AppColors.inkMuted,
                  onTap: () => Routes.openAdminLogin(context)),
            ),
          ]),
        ),
      ),
    );
  }
}
