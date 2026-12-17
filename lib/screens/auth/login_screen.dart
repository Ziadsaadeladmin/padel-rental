import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/auth_service.dart';
import '../../theme.dart';
import '../../widgets/brand.dart';
import '../../widgets/common.dart';
import 'sign_up_screen.dart';

String? validateEmail(String? value) =>
    RegExp(r'^\S+@\S+\.\S+$').hasMatch(value?.trim() ?? '')
    ? null
    : 'Enter a valid email address';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  late final AuthService _auth = context.read<AuthService>();
  late final _email = TextEditingController(text: _auth.rememberedEmail);
  final _password = TextEditingController();
  late bool _remember = _auth.rememberMe;
  bool _hidePassword = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _logIn() async {
    if (!_form.currentState!.validate()) return;
    await _auth.signIn(_email.text.trim(), _password.text, _remember);
  }

  Future<void> _forgotPassword() async {
    final sentTo = await showDialog<String>(
      context: context,
      builder: (_) => _ResetDialog(email: _email.text.trim()),
    );
    if (sentTo != null && mounted) {
      showMessage(
        context,
        'If $sentTo has an account, a reset link is on its way.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cobalt,
      body: ColoredBox(
        color: AppColors.cobalt,
        child: SafeArea(
          bottom: false,
          child: CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(24, 32, 24, 28),
                  child: ContentWidth(
                    maxWidth: 480,
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Headline(
                                'Rent padel gear',
                                size: 26,
                                color: Colors.white,
                              ),
                              Headline(
                                'by the day',
                                size: 26,
                                color: AppColors.gold,
                              ),
                            ],
                          ),
                        ),
                        RacketMark(size: 112),
                      ],
                    ),
                  ),
                ),
              ),
              SliverFillRemaining(
                hasScrollBody: false,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.canvas,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                    child: ContentWidth(maxWidth: 480, child: _fields()),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fields() => Form(
    key: _form,
    autovalidateMode: AutovalidateMode.onUserInteractionIfError,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: _email,
          validator: validateEmail,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Email',
            prefixIcon: Icon(Icons.mail_outline),
          ),
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: _password,
          validator: (v) => (v ?? '').isEmpty ? 'Enter your password' : null,
          obscureText: _hidePassword,
          autofillHints: const [AutofillHints.password],
          decoration: InputDecoration(
            labelText: 'Password',
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              tooltip: _hidePassword ? 'Show password' : 'Hide password',
              icon: Icon(
                _hidePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
              onPressed: () => setState(() => _hidePassword = !_hidePassword),
            ),
          ),
        ),
        const SizedBox(height: 4),
        CheckboxListTile(
          value: _remember,
          onChanged: (v) => setState(() => _remember = v!),
          title: const Text('Remember me'),
          contentPadding: EdgeInsets.zero,
          horizontalTitleGap: 4,
          controlAffinity: ListTileControlAffinity.leading,
        ),
        const SizedBox(height: 8),
        AsyncButton(label: 'Log in', onPressed: _logIn),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _forgotPassword,
          child: const Text('Forgot password?'),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(64, 52),
            foregroundColor: AppColors.cobaltDeep,
            side: const BorderSide(color: AppColors.cobalt, width: 1.5),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            textStyle: displayStyle(13),
          ),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const SignUpScreen()),
          ),
          child: const ButtonLabel('Create an account'),
        ),
      ],
    ),
  );
}

class _ResetDialog extends StatefulWidget {
  const _ResetDialog({required this.email});

  final String email;

  @override
  State<_ResetDialog> createState() => _ResetDialogState();
}

class _ResetDialogState extends State<_ResetDialog> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.email);
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    final email = _email.text.trim();
    try {
      await context.read<AuthService>().sendPasswordReset(email);
      if (mounted) Navigator.pop(context, email);
    } catch (e) {
      // A snack bar would be hidden behind the dialog.
      if (mounted) setState(() => _error = errorText(e));
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Reset password'),
    content: Form(
      key: _form,
      autovalidateMode: AutovalidateMode.onUserInteractionIfError,
      child: TextFormField(
        controller: _email,
        validator: validateEmail,
        autofocus: true,
        keyboardType: TextInputType.emailAddress,
        decoration: InputDecoration(
          labelText: 'Email',
          helperText: 'We will email you a link to set a new one.',
          helperMaxLines: 2,
          errorText: _error,
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      AsyncButton(label: 'Send link', onPressed: _send),
    ],
  );
}
