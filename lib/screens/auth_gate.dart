import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lost_found_app/screens/main_screen.dart';
import 'package:provider/provider.dart';

import 'Authentication_Screens/login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    // Keeping this line active in case you watch it for other states
    final auth = context.watch<AuthProvider>();

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance
          .authStateChanges(), // Direct native stream fix
      builder: (context, snapshot) {
        // Still checking auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Colors.white,
            body: Center(child: CircularProgressIndicator(color: Colors.brown)),
          );
        }

        // User is logged in → show home screen
        if (snapshot.hasData && snapshot.data != null) {
          return const MainScreen();
        }

        // Not logged in → show login screen
        return const LoginScreen();
      },
    );
  }
}
