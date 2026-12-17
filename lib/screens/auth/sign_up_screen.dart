import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/auth_service.dart';
import '../../widgets/brand.dart';
import '../../widgets/common.dart';
import 'login_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key, this.profileOnly = false});

  /// True when the account exists but its profile was never saved.
  final bool profileOnly;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _birthdateText = TextEditingController();
  DateTime? _birthdate;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _birthdateText.dispose();
    super.dispose();
  }

  Future<void> _pickBirthdate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthdate ?? DateTime(now.year - 20),
      firstDate: DateTime(now.year - 100),
      lastDate: now,
      initialDatePickerMode: DatePickerMode.year,
      helpText: 'Select your birthdate',
    );
    if (picked == null) return;
    _birthdate = picked;
    _birthdateText.text = formatDate(picked);
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final auth = context.read<AuthService>();
    final navigator = Navigator.of(context);
    if (widget.profileOnly) {
      await auth.saveProfile(name: _name.text.trim(), birthdate: _birthdate!);
      return;
    }
    await auth.signUp(
      name: _name.text.trim(),
      email: _email.text.trim(),
      password: _password.text,
      birthdate: _birthdate!,
    );
    navigator.popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Headline(
        size: 18,
        widget.profileOnly ? 'Finish your profile' : 'Create account',
      ),
      actions: [
        if (widget.profileOnly)
          TextButton(
            onPressed: () => context.read<AuthService>().signOut(),
            child: const Text('Log out'),
          ),
      ],
    ),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ContentWidth(
          maxWidth: 400,
          child: Form(
            key: _form,
            autovalidateMode: AutovalidateMode.onUserInteractionIfError,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [
                TextFormField(
                  controller: _name,
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? 'Enter your name' : null,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                if (!widget.profileOnly) ...[
                  TextFormField(
                    controller: _email,
                    validator: validateEmail,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.mail_outline),
                    ),
                  ),
                  TextFormField(
                    controller: _password,
                    validator: (v) => (v ?? '').length < 6
                        ? 'Use at least 6 characters'
                        : null,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock_outline),
                      helperText: 'At least 6 characters',
                    ),
                  ),
                ],
                TextFormField(
                  controller: _birthdateText,
                  readOnly: true,
                  onTap: _pickBirthdate,
                  validator: (_) =>
                      _birthdate == null ? 'Select your birthdate' : null,
                  decoration: const InputDecoration(
                    labelText: 'Birthdate',
                    prefixIcon: Icon(Icons.cake_outlined),
                    suffixIcon: Icon(Icons.calendar_month_outlined),
                  ),
                ),
                AsyncButton(
                  label: widget.profileOnly ? 'Save profile' : 'Create account',
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
