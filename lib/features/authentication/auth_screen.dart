import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/widgets/primary_button.dart';
import '../../providers/auth_provider.dart';
import '../home/app_shell.dart';
import 'forgot_password_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _signup = false;
  bool _showPassword = false;
  bool _busy = false;

  @override
  void dispose() { _name.dispose(); _email.dispose(); _password.dispose(); _confirm.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: RadialGradient(center: Alignment(.85, -.9), radius: 1.1, colors: [Color(0xFF31204F), AppColors.background, AppColors.background])),
          child: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Row(children: [Icon(Icons.graphic_eq_rounded, color: AppColors.accent, size: 28), SizedBox(width: 9), Text('DESVELO', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 3))]),
            const SizedBox(height: 54),
            Text(_signup ? 'Create your space.' : 'Welcome back.', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -1.2)),
            const SizedBox(height: 10),
            Text(_signup ? 'A universe of sound, shaped around you.' : 'Your next favourite sound is waiting.', style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 30),
            Form(key: _formKey, child: Column(children: [
              if (_signup) ...[
                TextFormField(controller: _name, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Your name', prefixIcon: Icon(Icons.person_outline_rounded)), validator: (v) => (v == null || v.trim().length < 2) ? 'Enter at least 2 characters.' : null),
                const SizedBox(height: 14),
              ],
              TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, autofillHints: const [AutofillHints.email], decoration: const InputDecoration(labelText: 'Email address', prefixIcon: Icon(Icons.alternate_email_rounded)), validator: (v) {
                final value = v?.trim() ?? '';
                return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value) ? null : 'Enter a valid email address.';
              }),
              const SizedBox(height: 14),
              TextFormField(controller: _password, obscureText: !_showPassword, autofillHints: _signup ? const [AutofillHints.newPassword] : const [AutofillHints.password], decoration: InputDecoration(labelText: 'Password', prefixIcon: const Icon(Icons.lock_outline_rounded), suffixIcon: IconButton(onPressed: () => setState(() => _showPassword = !_showPassword), icon: Icon(_showPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded))), validator: (v) {
                final value = v ?? '';
                final minimum = _signup ? 8 : 6;
                return value.length >= minimum ? null : 'Use at least $minimum characters.';
              }),
              if (_signup) ...[
                const SizedBox(height: 14),
                TextFormField(controller: _confirm, obscureText: !_showPassword, decoration: const InputDecoration(labelText: 'Confirm password', prefixIcon: Icon(Icons.verified_user_outlined)), validator: (v) => v == _password.text ? null : 'Passwords do not match.'),
              ],
            ])),
            if (!_signup) Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordScreen())), child: const Text('Forgot password?'))),
            const SizedBox(height: 14),
            PrimaryButton(label: _signup ? 'Create account' : 'Sign in', icon: Icons.arrow_forward_rounded, busy: _busy, onPressed: _busy ? null : _submit),
            const SizedBox(height: 18),
            Row(children: [const Expanded(child: Divider()), Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text('OR', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.muted, letterSpacing: 1.5))), const Expanded(child: Divider())]),
            const SizedBox(height: 18),
            SizedBox(width: double.infinity, height: 50, child: OutlinedButton.icon(onPressed: _busy ? null : _demo, icon: const Icon(Icons.explore_outlined), label: const Text('Explore demo mode'), style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)), side: const BorderSide(color: AppColors.border)))),
            const SizedBox(height: 20),
            Center(child: Wrap(alignment: WrapAlignment.center, children: [Text(_signup ? 'Already have an account? ' : 'New to DESVELO? ', style: const TextStyle(color: AppColors.muted)), TextButton(onPressed: () => setState(() { _signup = !_signup; _formKey.currentState?.reset(); }), child: Text(_signup ? 'Sign in' : 'Create account', style: const TextStyle(fontWeight: FontWeight.w800)))])),
            const SizedBox(height: 24),
            const Center(child: Text('DEMO AUTHENTICATION  •  YOUR DATA STAYS ON THIS DEVICE', textAlign: TextAlign.center, style: TextStyle(fontSize: 9, letterSpacing: 1.2, color: AppColors.muted))),
          ]))))),
        ),
      );

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final auth = context.read<AuthProvider>();
      if (_signup) {
        await auth.signUp(_name.text, _email.text, _password.text);
      } else {
        await auth.signIn(_email.text, _password.text);
      }
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const AppShell()), (_) => false);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('ArgumentError: ', ''))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _demo() async {
    setState(() => _busy = true);
    await context.read<AuthProvider>().enterDemoMode();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const AppShell()), (_) => false);
  }
}
