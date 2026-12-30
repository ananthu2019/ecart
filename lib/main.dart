import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'models/app_user.dart';
import 'pages/firebase_setup.dart';
import 'pages/home.dart';
import 'pages/login.dart';
import 'services/ecart_backend.dart';
import 'services/firebase_ecart_backend.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!EcartFirebaseOptions.isConfigured) {
    runApp(const EcartApp());
    return;
  }

  try {
    await Firebase.initializeApp(options: EcartFirebaseOptions.current);
    runApp(EcartApp(backend: FirebaseEcartBackend()));
  } catch (error) {
    runApp(EcartApp(firebaseError: error.toString()));
  }
}

class EcartApp extends StatelessWidget {
  final EcartBackend? backend;
  final String? firebaseError;

  const EcartApp({super.key, this.backend, this.firebaseError});

  @override
  Widget build(BuildContext context) {
    final activeBackend = backend;
    if (activeBackend == null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'E-cart',
        theme: _theme,
        home: FirebaseSetupPage(error: firebaseError),
      );
    }

    return EcartBackendScope(
      backend: activeBackend,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'E-cart',
        theme: _theme,
        home: _AuthGate(backend: activeBackend),
      ),
    );
  }

  static final _theme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E6B55)),
  );
}

class _AuthGate extends StatelessWidget {
  final EcartBackend backend;

  const _AuthGate({required this.backend});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AppUser?>(
      stream: backend.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text('Unable to load your account.')),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: Text('Loading your shop...')),
          );
        }
        final user = snapshot.data;
        return user == null ? const LoginPage() : HomePage(user: user);
      },
    );
  }
}
