import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/auth_service.dart';
import 'data/cart.dart';
import 'data/catalog.dart';
import 'data/store_service.dart';
import 'firebase_options.dart';
import 'screens/auth/auth_gate.dart';
import 'theme.dart';
import 'widgets/brand.dart';

/// Run against local emulators with:
///   flutter run --dart-define=USE_EMULATOR=true
/// On an Android emulator also pass --dart-define=EMULATOR_HOST=10.0.2.2
const _useEmulator = bool.fromEnvironment('USE_EMULATOR');
const _emulatorHost = String.fromEnvironment(
  'EMULATOR_HOST',
  defaultValue: 'localhost',
);

/// The emulators accept any values. Using a demo project here means test runs
/// can never reach the real one.
const _emulatorOptions = FirebaseOptions(
  apiKey: 'demo-key',
  appId: '1:000000000000:android:0000000000000000000000',
  messagingSenderId: '000000000000',
  projectId: 'demo-padel',
);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PadelApp());
}

Future<AuthService> _start() async {
  await Firebase.initializeApp(
    options: _useEmulator
        ? _emulatorOptions
        : DefaultFirebaseOptions.currentPlatform,
  );
  if (_useEmulator) {
    await FirebaseAuth.instance.useAuthEmulator(_emulatorHost, 9099);
    FirebaseFirestore.instance.useFirestoreEmulator(_emulatorHost, 8085);
  }
  final auth = AuthService(await SharedPreferences.getInstance());
  await auth.applyRememberMe();
  return auth;
}

class PadelApp extends StatefulWidget {
  const PadelApp({super.key});

  @override
  State<PadelApp> createState() => _PadelAppState();
}

class _PadelAppState extends State<PadelApp> {
  Future<AuthService> _ready = _start();

  @override
  Widget build(BuildContext context) => FutureBuilder<AuthService>(
    future: _ready,
    builder: (context, snapshot) {
      final auth = snapshot.data;
      if (auth != null) {
        // Above the navigator, so every pushed screen can reach them.
        return MultiProvider(
          providers: [
            Provider.value(value: auth),
            Provider(create: (_) => StoreService()),
            ChangeNotifierProvider(create: (_) => Catalog()),
            ChangeNotifierProvider(create: (_) => Cart()),
          ],
          child: _app(const AuthGate()),
        );
      }
      final failed =
          snapshot.hasError && snapshot.connectionState == ConnectionState.done;
      return _app(
        failed
            ? SplashView(
                message: 'The app could not start. Check your connection.',
                onRetry: () => setState(() => _ready = _start()),
              )
            : const SplashView(),
      );
    },
  );

  Widget _app(Widget home) => MaterialApp(
    title: 'Padel Rental',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    home: home,
  );
}
