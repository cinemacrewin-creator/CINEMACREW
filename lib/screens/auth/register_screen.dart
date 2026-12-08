import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/validators.dart';
import '../../data/repositories/repositories.dart';
import '../../state/app_scope.dart';
import '../../widgets/buttons.dart';
import '../../widgets/inputs.dart';
import '../../widgets/labels.dart';
import 'auth_scaffold.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  String? _city;
  String? _craftId;
  bool _obscure = true;
  bool _agreed = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // Categories are needed for the craft picker.
    WidgetsBinding.instance.addPostFrameCallback((_) => context.readState.load());
  }

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _pass, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fix the highlighted fields.')));
      return;
    }
    if (!_agreed) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please accept the demo terms to continue.')));
      return;
    }
    setState(() => _busy = true);
    try {
      await context.readState.register(
        name: _name.text,
        email: _email.text,
        phone: _phone.text,
        password: _pass.text,
        city: _city!,
        craftId: _craftId!,
      );
      if (!mounted) return;
      Routes.goHome(context);
    } on AuthException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watchState;
    return AuthScaffold(
      eyebrow: 'Create account',
      title: 'Join the crew',
      subtitle: 'Register to build your professional profile and portfolio.',
      child: Form(
        key: _form,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          LabeledField(label: 'Full name', controller: _name, hint: 'e.g. Riya Kapoor', prefixIcon: Icons.person_outline, validator: Validators.name),
          const SizedBox(height: 18),
          LabeledField(
            label: 'Email',
            controller: _email,
            hint: 'you@example.com',
            prefixIcon: Icons.alternate_email,
            keyboardType: TextInputType.emailAddress,
            validator: Validators.email,
          ),
          const SizedBox(height: 18),
          LabeledField(
            label: 'Mobile number',
            controller: _phone,
            hint: '98765 43210',
            prefixIcon: Icons.phone_iphone,
            keyboardType: TextInputType.phone,
            validator: Validators.mobile,
          ),
          const SizedBox(height: 18),
          LabeledField(
            label: 'Password',
            controller: _pass,
            obscure: _obscure,
            prefixIcon: Icons.lock_outline,
            validator: Validators.password,
            suffix: IconButton(
              icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
          ),
          const SizedBox(height: 18),
          LabeledField(
            label: 'Confirm password',
            controller: _confirm,
            obscure: _obscure,
            prefixIcon: Icons.lock_outline,
            validator: (v) => (v == null || v.isEmpty)
                ? 'Please confirm your password'
                : v != _pass.text
                    ? 'Passwords do not match'
                    : null,
          ),
          const SizedBox(height: 18),
          SelectField(
            label: 'City',
            hint: 'Select your city',
            value: _city,
            icon: Icons.place_outlined,
            display: (v) => v,
            validator: (_) => _city == null ? 'Please select a city' : null,
            onChanged: (v) => setState(() => _city = v),
            onPick: () => showOptionSheet(context, title: 'Select city', options: kIndianCities, selected: _city),
          ),
          const SizedBox(height: 18),
          SelectField(
            label: 'Professional craft',
            hint: 'Select your craft',
            value: _craftId,
            icon: Icons.movie_filter_outlined,
            display: (v) => state.categoryById(v).singular,
            validator: (_) => _craftId == null ? 'Please select your craft' : null,
            onChanged: (v) => setState(() => _craftId = v),
            onPick: () => showOptionSheet(
              context,
              title: 'Select your craft',
              options: state.categories.map((c) => c.id).toList(),
              label: (id) => state.categoryById(id).name,
              icon: (id) => state.categoryById(id).icon,
              selected: _craftId,
            ),
          ),
          const SizedBox(height: 16),
          Pressable(
            onTap: () => setState(() => _agreed = !_agreed),
            child: Row(children: [
              Checkbox(value: _agreed, onChanged: (v) => setState(() => _agreed = v ?? false)),
              Expanded(
                child: Text('I understand this is a demo and no real account is created.',
                    style: AppText.ui(13, color: AppColors.inkMuted)),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          GoldButton(label: 'Register', loading: _busy, onPressed: _submit),
          const SizedBox(height: 16),
          const DemoRibbon(text: 'Demo: details are validated locally and kept only for this session'),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('Already registered? ', style: AppText.ui(14, color: AppColors.inkMuted)),
            LinkText('Login', onTap: () => Navigator.of(context).pushReplacement(
                  CinemaPageRoute(builder: (_) => const LoginScreen()),
                )),
          ]),
        ]),
      ),
    );
  }
}
