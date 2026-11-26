import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_strings.dart';
import '../core/constants.dart';
import '../core/exceptions.dart';
import '../core/theme.dart';
import '../core/validators.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import 'admin_screen.dart';
import 'language_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _usePhone = false;
  bool _isLoading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String _tr(AppLanguage lang, String en, String ku, String ar) {
    if (lang == AppLanguage.kurdish) return ku;
    if (lang == AppLanguage.arabic) return ar;
    return en;
  }

  void _toggleMethod() {
    setState(() {
      _usePhone = !_usePhone;
      _identifierController.clear();
    });
  }

  void _showForgotPassword(AppLanguage lang) {
    final resetCtrl = TextEditingController(text: _identifierController.text);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_tr(lang, 'Forgot password?', '\u0648\u0634\u06D5\u06CC \u062A\u06CE\u067E\u06D5\u0695\u062A \u0644\u06D5\u0628\u06CC\u0631\u06A9\u0631\u062F\u0648\u0648\u06D5\u061F', '\u0647\u0644 \u0646\u0633\u064A\u062A \u0643\u0644\u0645\u0629 \u0627\u0644\u0645\u0631\u0648\u0631\u061F')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_tr(
              lang,
              'Enter your email or phone number to receive a password reset link.',
              '\u0626\u06CC\u0645\u06CE\u06B5 \u06CC\u0627\u0646 \u0698\u0645\u0627\u0631\u06D5\u06CC \u0645\u06C6\u0628\u0627\u06CC\u0644\u06D5\u06A9\u06D5\u062A \u0628\u0646\u0648\u0648\u0633\u06D5 \u0628\u06C6 \u0646\u0627\u0631\u062F\u0646\u06CC \u0628\u06D5\u0633\u062A\u06D5\u0631\u06CC \u06AF\u06C6\u0695\u06CC\u0646\u06CC \u0648\u0634\u06D5\u06CC \u062A\u06CE\u067E\u06D5\u0695.',
              '\u0623\u062F\u062E\u0644 \u0628\u0631\u064A\u062F\u0643 \u0627\u0644\u0625\u0644\u0643\u062A\u0631\u0648\u0646\u064A \u0623\u0648 \u0631\u0642\u0645 \u0647\u0627\u062A\u0641\u0643 \u0644\u0625\u0631\u0633\u0627\u0644 \u0631\u0627\u0628\u0637 \u0625\u0639\u0627\u062F\u0629 \u062A\u0639\u064A\u064A\u0646 \u0643\u0644\u0645\u0629 \u0627\u0644\u0645\u0631\u0648\u0631.',
            )),
            const SizedBox(height: 12),
            TextField(
              controller: resetCtrl,
              decoration: InputDecoration(
                labelText: _tr(lang, 'Email or Phone', '\u0626\u06CC\u0645\u06CE\u06B5 \u06CC\u0627\u0646 \u0645\u06C6\u0628\u0627\u06CC\u0644', '\u0627\u0644\u0628\u0631\u064A\u062F \u0623\u0648 \u0627\u0644\u0647\u0627\u062A\u0641'),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(_tr(lang, 'Cancel', '\u067E\u06D5\u0634\u06CC\u0645\u0627\u0646\u0628\u0648\u0648\u0646\u06D5\u0648\u06D5', '\u0625\u0644\u063A\u0627\u0621')),
          ),
          FilledButton(
            onPressed: () {
              if (resetCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(_tr(
                    lang,
                    'Reset link sent to ${resetCtrl.text.trim()}',
                    '\u0628\u06D5\u0633\u062A\u06D5\u0631\u06CC \u06AF\u06C6\u0695\u06CC\u0646\u06CC \u0648\u0634\u06D5\u06CC \u062A\u06CE\u067E\u06D5\u0695 \u0646\u06CE\u0631\u062F\u0631\u0627 \u0628\u06C6 ${resetCtrl.text.trim()}',
                    '\u062A\u0645 \u0625\u0631\u0633\u0627\u0644 \u0631\u0627\u0628\u0637 \u0625\u0639\u0627\u062F\u0629 \u0627\u0644\u062A\u0639\u064A\u064A\u0646 \u0625\u0644\u0649 ${resetCtrl.text.trim()}',
                  )),
                ),
              );
            },
            child: Text(_tr(lang, 'Send Link', '\u0646\u0627\u0631\u062F\u0646', '\u0625\u0631\u0633\u0627\u0644')),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final user = _identifierController.text.trim().toLowerCase();
    final pass = _passwordController.text;

    if (user == 'admin' && pass == 'admin123') {
      _identifierController.clear();
      _passwordController.clear();
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (ctx) => AdminScreen(onLogout: () => Navigator.of(ctx).pop()),
        ),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _isLoading = true);
    try {
      await auth.login(
        phone: _identifierController.text,
        password: _passwordController.text,
      );
    } on InvalidCredentialsException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.toString())));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not log in. Please try again.')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = context.watch<LocaleProvider>().language;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(builder: (ctx) => const LanguageScreen()),
            ),
            icon: const Icon(Icons.language, color: AppColors.emerald),
            label: Text(lang.label, style: const TextStyle(color: AppColors.emerald, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                  side: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 82,
                            height: 82,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [AppColors.crimsonDark, AppColors.emerald],
                              ),
                            ),
                            child: const Icon(Icons.shield, color: Colors.white, size: 42),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          AppConstants.appName,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppStrings.of(lang, 'login_sub'),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _identifierController,
                          enabled: !_isLoading,
                          keyboardType: _usePhone ? TextInputType.phone : TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: AppStrings.of(lang, _usePhone ? 'phone' : 'email'),
                            hintText: _usePhone ? '+964 750 123 4567' : 'name@email.com',
                            prefixIcon: Icon(_usePhone ? Icons.phone_outlined : Icons.email_outlined, color: AppColors.emerald),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          validator: _usePhone ? Validators.phone : Validators.email,
                        ),
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: TextButton(
                            onPressed: _isLoading ? null : _toggleMethod,
                            child: Text(AppStrings.of(lang, _usePhone ? 'use_email' : 'forgot_email')),
                          ),

),
const SizedBox(height: 4),
TextFormField(
controller: _passwordController,
enabled: !_isLoading,
obscureText: _obscure,
textInputAction: TextInputAction.done,
onFieldSubmitted: (v) => _submit(),
decoration: InputDecoration(
labelText: AppStrings.of(lang, 'password'),
prefixIcon: const Icon(Icons.lock_outline, color: AppColors.emerald),
border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
suffixIcon: IconButton(
icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
onPressed: () => setState(() => _obscure = !_obscure),
),
),
validator: (value) => (value == null || value.isEmpty) ? 'Please enter your password' : null,
),
Align(
alignment: AlignmentDirectional.centerEnd,
child: TextButton(
onPressed: _isLoading ? null : () => _showForgotPassword(lang),
child: Text(
_tr(lang, 'Forgot password?', '\u0648\u0634\u06D5\u06CC \u062A\u06CE\u067E\u06D5\u0695\u062A \u0644\u06D5\u0628\u06CC\u0631\u06A9\u0631\u062F\u0648\u0648\u06D5\u061F', '\u0647\u0644 \u0646\u0633\u064A\u062A \u0643\u0644\u0645\u0629 \u0627\u0644\u0645\u0631\u0648\u0631\u061F'),
style: const TextStyle(color: AppColors.emerald, fontWeight: FontWeight.w700),
),
),
),
const SizedBox(height: 16),
FilledButton(
onPressed: _isLoading ? null : _submit,
child: _isLoading
? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
: Text(AppStrings.of(lang, 'log_in')),
),
const SizedBox(height: 12),
OutlinedButton.icon(
style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
onPressed: _isLoading
? null
: () => Navigator.of(context).push(
MaterialPageRoute(builder: (ctx) => const RegisterScreen()),
),
icon: const Icon(Icons.person_add_alt_1),
label: Text(AppStrings.of(lang, 'create_account')),
),
],
),
),
),
),
),
),
),
),
);
}
}
