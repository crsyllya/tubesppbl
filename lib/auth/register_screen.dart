import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../theme.dart';
import '../constans.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl     = TextEditingController();
  final _emailCtrl    = TextEditingController();
  final _passCtrl     = TextEditingController();
  final _confirmCtrl  = TextEditingController();
  bool _obscurePass    = true;
  bool _obscureConfirm = true;
  bool _agreed         = false;
  String _role         = AppConstants.roleVisitor;
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose();
    _passCtrl.dispose(); _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreed) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Setujui Terms of Service terlebih dahulu'),
        backgroundColor: AppColors.warningMain,
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    final prov = context.read<UserProvider>();
    final ok = await prov.register(
      name: _nameCtrl.text,
      email: _emailCtrl.text,
      password: _passCtrl.text,
      role: _role,
    );
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(prov.errorMessage ?? 'Registrasi gagal'),
        backgroundColor: AppColors.errorMain,
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    switch (prov.role) {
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
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                        color: AppColors.primaryMain,
                        borderRadius: AppRadius.pillBorderRadius),
                    child: Text('EventEast',
                        style: AppTextStyles.brandLogo.copyWith(fontSize: 18)),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Create Account', style: AppTextStyles.h2, textAlign: TextAlign.center),
                const SizedBox(height: 4),
                Text('Join thousands of music lovers',
                    style: AppTextStyles.caption, textAlign: TextAlign.center),
                const SizedBox(height: 28),

                // Role picker
                Row(children: [
                  Expanded(
                    child: _RoleTile(
                      label: 'Visitor',
                      icon: Icons.person_outline,
                      selected: _role == AppConstants.roleVisitor,
                      onTap: () => setState(() => _role = AppConstants.roleVisitor),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _RoleTile(
                      label: 'Organizer',
                      icon: Icons.business_outlined,
                      selected: _role == AppConstants.roleOrganizer,
                      onTap: () => setState(() => _role = AppConstants.roleOrganizer),
                    ),
                  ),
                ]),
                const SizedBox(height: 20),

                _Label('Full Name'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    hintText: 'James Miller',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Nama harus diisi' : null,
                ),
                const SizedBox(height: 14),

                _Label('Email'),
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
                const SizedBox(height: 14),

                _Label('Password'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _passCtrl,
                  obscureText: _obscurePass,
                  decoration: InputDecoration(
                    hintText: '········',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePass
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined),
                      onPressed: () => setState(() => _obscurePass = !_obscurePass),
                    ),
                  ),
                  validator: (v) => (v == null || v.length < 6)
                      ? 'Password minimal 6 karakter'
                      : null,
                ),
                const SizedBox(height: 14),

                _Label('Confirm Password'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _confirmCtrl,
                  obscureText: _obscureConfirm,
                  decoration: InputDecoration(
                    hintText: '········',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(_obscureConfirm
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined),
                      onPressed: () =>
                          setState(() => _obscureConfirm = !_obscureConfirm),
                    ),
                  ),
                  validator: (v) => v != _passCtrl.text
                      ? 'Password tidak cocok'
                      : null,
                ),
                const SizedBox(height: 16),

                // Terms checkbox
                Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                  Checkbox(
                    value: _agreed,
                    onChanged: (v) => setState(() => _agreed = v ?? false),
                  ),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: AppTextStyles.bodySmall,
                        children: [
                          const TextSpan(text: "I agree to EventEast's "),
                          TextSpan(
                              text: 'Terms of Service',
                              style: TextStyle(
                                  color: AppColors.primaryMain,
                                  fontWeight: FontWeight.w600)),
                          const TextSpan(text: ' and '),
                          TextSpan(
                              text: 'Privacy Policy',
                              style: TextStyle(
                                  color: AppColors.primaryMain,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 20),

                FilledButton(
                  onPressed: prov.isLoading ? null : _register,
                  child: prov.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : Text('Create account', style: AppTextStyles.buttonLarge),
                ),
                const SizedBox(height: 16),

                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text('Already have an account? ', style: AppTextStyles.body),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Text('Sign In',
                        style: AppTextStyles.labelLarge
                            .copyWith(color: AppColors.primaryMain)),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);
  @override
  Widget build(BuildContext context) =>
      Text(text, style: AppTextStyles.labelLarge);
}

class _RoleTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _RoleTile(
      {required this.label,
      required this.icon,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryTint : AppColors.surfaceCard,
          border: Border.all(
            color: selected ? AppColors.primaryMain : AppColors.borderDefault,
            width: selected ? 1.5 : 1,
          ),
          borderRadius: AppRadius.mdBorderRadius,
        ),
        child: Column(children: [
          Icon(icon,
              color: selected ? AppColors.primaryMain : AppColors.textMuted,
              size: 22),
          const SizedBox(height: 4),
          Text(label,
              style: AppTextStyles.labelLarge.copyWith(
                  color: selected ? AppColors.primaryMain : AppColors.textBody)),
        ]),
      ),
    );
  }
}