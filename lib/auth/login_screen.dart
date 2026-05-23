import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../theme.dart';
import '../constans.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final prov = context.read<UserProvider>();
    final ok = await prov.login(_emailCtrl.text, _passwordCtrl.text);
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(prov.errorMessage ?? 'Login gagal'),
        backgroundColor: AppColors.errorMain,
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    switch (prov.role) {
      case AppConstants.roleAdmin:
        Navigator.pushReplacementNamed(context, AppRoutes.adminDashboard);
        break;
      case AppConstants.roleOrganizer:
        Navigator.pushReplacementNamed(context, AppRoutes.organizerHome);
        break;
      default:
        Navigator.pushReplacementNamed(context, AppRoutes.visitorHome);
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<UserProvider>();
    return Scaffold(
      backgroundColor: AppColors.surfaceCard,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 32),
                // Logo
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.primaryMain,
                      borderRadius: AppRadius.pillBorderRadius,
                    ),
                    child: Text('EventEast',
                        style: AppTextStyles.brandLogo.copyWith(fontSize: 18)),
                  ),
                ),
                const SizedBox(height: 28),
                Text('Welcome Back',
                    style: AppTextStyles.h2, textAlign: TextAlign.center),
                const SizedBox(height: 6),
                Text(AppConstants.appTagline,
                    style: AppTextStyles.caption, textAlign: TextAlign.center),
                const SizedBox(height: 36),

                // Email
                Text('Email', style: AppTextStyles.labelLarge),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    hintText: 'millers@gmail.com',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (v) =>
                      (v == null || !v.contains('@')) ? 'Email tidak valid' : null,
                ),
                const SizedBox(height: 16),

                // Password
                Text('Password', style: AppTextStyles.labelLarge),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _passwordCtrl,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    hintText: '········',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(_obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Password harus diisi' : null,
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {},
                    child: Text('Forgot Password?',
                        style: AppTextStyles.label
                            .copyWith(color: AppColors.primaryMain)),
                  ),
                ),
                const SizedBox(height: 16),

                // Sign In button
                FilledButton(
                  onPressed: prov.isLoading ? null : _login,
                  child: prov.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : Text('Sign In', style: AppTextStyles.buttonLarge),
                ),
                const SizedBox(height: 20),

                Row(children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('or continue with',
                        style: AppTextStyles.caption),
                  ),
                  const Expanded(child: Divider()),
                ]),
                const SizedBox(height: 16),

                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.g_mobiledata, size: 22),
                  label: Text('Continue with Google',
                      style: AppTextStyles.button
                          .copyWith(color: AppColors.primaryMain)),
                ),
                const SizedBox(height: 24),

                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text("No account? ", style: AppTextStyles.body),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, AppRoutes.register),
                    child: Text('Sign up free',
                        style: AppTextStyles.labelLarge
                            .copyWith(color: AppColors.primaryMain)),
                  ),
                ]),

                // Hint for demo
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryTint,
                    borderRadius: AppRadius.mdBorderRadius,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Demo Accounts:',
                          style: AppTextStyles.labelSmall
                              .copyWith(color: AppColors.primaryDark)),
                      const SizedBox(height: 4),
                      Text('Admin:     admin@eventeast.com / admin123',
                          style: AppTextStyles.caption
                              .copyWith(fontFamily: 'monospace')),
                      Text('Organizer: soundwave@gmail.com / organizer123',
                          style: AppTextStyles.caption
                              .copyWith(fontFamily: 'monospace')),
                      Text('Visitor:   miller@gmail.com / visitor123',
                          style: AppTextStyles.caption
                              .copyWith(fontFamily: 'monospace')),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}