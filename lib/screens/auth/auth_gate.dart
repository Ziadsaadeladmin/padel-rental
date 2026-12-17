import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/auth_service.dart';
import '../../data/cart.dart';
import '../../data/models.dart';
import '../../widgets/brand.dart';
import '../../widgets/common.dart';
import '../owner/owner_home.dart';
import '../player/player_home.dart';
import 'login_screen.dart';
import 'sign_up_screen.dart';

/// Shows login, the player app or the owner app depending on the account.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthService>();
    return Material(
      child: StreamView<User?>(
        create: () => auth.authChanges,
        loading: const SplashView(),
        builder: (context, user) => user == null
            ? const LoginScreen()
            : _SignedIn(key: ValueKey(user.uid), uid: user.uid),
      ),
    );
  }
}

class _SignedIn extends StatefulWidget {
  const _SignedIn({super.key, required this.uid});

  final String uid;

  @override
  State<_SignedIn> createState() => _SignedInState();
}

class _SignedInState extends State<_SignedIn> {
  @override
  void initState() {
    super.initState();
    // The previous account's cart must not leak into this one.
    final cart = context.read<Cart>();
    WidgetsBinding.instance.addPostFrameCallback((_) => cart.clear());
  }

  @override
  Widget build(BuildContext context) => StreamView<AppUser?>(
    create: () => context.read<AuthService>().profile(widget.uid),
    loading: const SplashView(message: 'Getting your account ready'),
    builder: (context, profile) {
      // Sign-up was interrupted after the account was made: ask again.
      if (profile == null) return const SignUpScreen(profileOnly: true);
      return profile.isOwner
          ? OwnerHome(user: profile)
          : PlayerHome(user: profile);
    },
  );
}
