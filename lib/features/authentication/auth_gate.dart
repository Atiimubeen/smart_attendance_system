import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:smart_attendance_system/features/authentication/login_screen.dart';
import 'package:smart_attendance_system/features/dashboard/admin_home_screen.dart';
import 'package:smart_attendance_system/features/dashboard/student_home_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        // User is not logged in
        if (!authSnapshot.hasData) {
          return const LoginScreen();
        }

        // User is logged in, now check their role
        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('users')
              .doc(authSnapshot.data!.uid)
              .get(),
          builder: (context, userSnapshot) {
            // Loading state while fetching user role
            if (userSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            // If we can't find the user document for some reason
            if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
              // You can show an error or just log them out
              return const LoginScreen();
            }

            // Get the role from the document
            final userRole = userSnapshot.data!.get('role');

            // Navigate based on the role
            if (userRole == 'admin') {
              return const AdminHomeScreen();
            } else {
              return const StudentHomeScreen();
            }
          },
        );
      },
    );
  }
}
