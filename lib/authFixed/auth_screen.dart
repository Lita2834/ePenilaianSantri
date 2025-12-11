
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:e_penilaian_santri/home/home_admin.dart';
import 'package:e_penilaian_santri/home/home_ustadz.dart';
import 'package:e_penilaian_santri/walisan/home_walisantri.dart';
import 'package:e_penilaian_santri/authFixed/login_screen.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Loading state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // User sudah login
        if (snapshot.hasData) {
          final uid = FirebaseAuth.instance.currentUser!.uid;

          return FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance.collection('users').doc(uid).get(),
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              if (userSnapshot.hasData && userSnapshot.data!.exists) {
                final role = userSnapshot.data!['role'];

                if (role == "admin") {
                  return const HomeAdmin();
                } else if (role == "ustadz") {
                  return const HomeUstadz();
                } else {
                  return const HomeWaliSantri();
                }
              }

              // Default fallback kalau Firestore error
              return const LoginScreen();
            },
          );
        }

        // User belum login
        return const LoginScreen();
      },
    );
  }
}
