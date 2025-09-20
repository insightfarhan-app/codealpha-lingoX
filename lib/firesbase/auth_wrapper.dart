import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lingo_x/HomePage/homepage.dart';
import 'package:lingo_x/firesbase/loginpage.dart';
import 'package:lingo_x/firesbase/email_verification_page.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: const Color(0xFF121212),
            body: const Center(
              child: CircularProgressIndicator(color: Color(0xFF3B82F6)),
            ),
          );
        }

        final user = snapshot.data;

        if (user != null) {
          if (user.emailVerified) {
            return const HomePage();
          } else {
            return const EmailVerificationPage();
          }
        }

        return const LoginPage();
      },
    );
  }
}
