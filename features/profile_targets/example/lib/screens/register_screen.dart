import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';
import '../widgets/labeled_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.onSubmit,
    required this.onBackToLogin,
    required this.onToggleLocale,
    required this.onToggleTheme,
  });

  final Future<String?> Function(String name, String email, String password)
  onSubmit;
  final VoidCallback onBackToLogin;
  final VoidCallback onToggleLocale;
  final VoidCallback onToggleTheme;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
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
        _nameCtrl.text.trim(),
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
        leading: IconButton(
          onPressed: widget.onBackToLogin,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(s.createAccount),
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
                      s.registerHeadline,
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.registerSubtitle,
                      style: TextStyle(fontSize: 13, color: c.textSecondary),
                    ),
                    const SizedBox(height: 22),
                    LabeledField(
                      label: s.nameLabel,
                      child: TextFormField(
                        controller: _nameCtrl,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          hintText: s.nameHint,
                          prefixIcon: Icon(
                            Icons.person_outline_rounded,
                            size: 20,
                            color: c.textSecondary,
                          ),
                        ),
                        validator: (v) =>
                            (v ?? '').trim().length >= 2
                            ? null
                            : s.invalidNameMsg,
                        onFieldSubmitted: (_) => _emailFocus.requestFocus(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    LabeledField(
                      label: s.emailLabel,
                      child: TextFormField(
                        controller: _emailCtrl,
                        focusNode: _emailFocus,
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
                        textInputAction: TextInputAction.next,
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
                            tooltip:
                                _obscure ? s.showPassword : s.hidePassword,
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
                        onFieldSubmitted: (_) => _confirmFocus.requestFocus(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    LabeledField(
                      label: s.confirmPasswordLabel,
                      child: TextFormField(
                        controller: _confirmCtrl,
                        focusNode: _confirmFocus,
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
                        ),
                        validator: (v) =>
                            v == _passwordCtrl.text
                            ? null
                            : s.passwordMismatchMsg,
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
                          : Text(s.createAccount),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          s.haveAccount,
                          style: TextStyle(
                            fontSize: 13,
                            color: c.textSecondary,
                          ),
                        ),
                        TextButton(
                          onPressed: widget.onBackToLogin,
                          child: Text(
                            s.loginBtn,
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