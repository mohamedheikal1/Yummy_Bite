import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';
import '../widgets/labeled_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.onSubmit,
    required this.onToggleLocale,
    required this.onToggleTheme,
    this.onCreateAccount,
  });

  final Future<String?> Function(String email, String password) onSubmit;
  final VoidCallback onToggleLocale;
  final VoidCallback onToggleTheme;
  final VoidCallback? onCreateAccount;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _passwordFocus = FocusNode();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });
    String? result;
    try {
      result = await widget.onSubmit(
        _emailCtrl.text.trim(),
        _passwordCtrl.text,
      );
    } catch (_) {
      result = AppStrings.of(context).loginFailedMsg;
    }
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.yummy;
    final s = AppStrings.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final textAlign = s.isArabic ? TextAlign.right : TextAlign.left;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.loginTitle),
        actions: [
          IconButton(
            onPressed: widget.onToggleTheme,
            icon: Icon(
              dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              size: 20,
            ),
          ),
          TextButton(
            onPressed: widget.onToggleLocale,
            child: Text(
              s.isArabic ? 'EN' : 'عربي',
              style: TextStyle(fontWeight: FontWeight.w700, color: c.primary),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      s.loginHeadline,
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.loginSubtitle,
                      style: TextStyle(fontSize: 13, color: c.textSecondary),
                    ),
                    const SizedBox(height: 22),
                    LabeledField(
                      label: s.emailLabel,
                      child: TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        textDirection: TextDirection.ltr,
                        textAlign: textAlign,
                        decoration: InputDecoration(
                          hintText: s.emailHint,
                          prefixIcon: Icon(
                            Icons.mail_outline_rounded,
                            size: 20,
                            color: c.textSecondary,
                          ),
                        ),
                        validator: (v) =>
                            _emailPattern.hasMatch((v ?? '').trim())
                            ? null
                            : s.invalidEmailMsg,
                        onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    LabeledField(
                      label: s.passwordLabel,
                      child: TextFormField(
                        controller: _passwordCtrl,
                        focusNode: _passwordFocus,
                        obscureText: _obscure,
                        textInputAction: TextInputAction.done,
                        textDirection: TextDirection.ltr,
                        textAlign: textAlign,
                        decoration: InputDecoration(
                          hintText: s.passwordHint,
                          prefixIcon: Icon(
                            Icons.lock_outline_rounded,
                            size: 20,
                            color: c.textSecondary,
                          ),
                          suffixIcon: IconButton(
                            tooltip: _obscure ? s.showPassword : s.hidePassword,
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 20,
                              color: c.textSecondary,
                            ),
                          ),
                        ),
                        validator: (v) => (v ?? '').length >= 6
                            ? null
                            : s.passwordTooShortMsg,
                        onFieldSubmitted: (_) => _submit(),
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        _error!,
                        style: TextStyle(
                          fontSize: 13,
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _loading ? null : _submit,
                      child: _loading
                          ? SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: c.onCtaFill,
                              ),
                            )
                          : Text(s.loginBtn),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          s.noAccount,
                          style: TextStyle(
                            fontSize: 13,
                            color: c.textSecondary,
                          ),
                        ),
                        TextButton(
                          onPressed: widget.onCreateAccount,
                          child: Text(
                            s.createAccount,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: c.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}