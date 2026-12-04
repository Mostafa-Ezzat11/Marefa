import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:marefa/constants.dart';
import 'package:marefa/general%20pages/login.dart';
import 'package:marefa/general%20pages/services/auth_service.dart';

import 'package:marefa/student/views/edit_profile_view.dart';
import 'package:marefa/student/views/payment_methods_view.dart';
import 'package:marefa/student/views/privacy_policy_view.dart';
import 'package:marefa/student/views/security_view.dart';

// ================= TEACHER PROFILE =================

class TeacherProfileView extends StatelessWidget {
  const TeacherProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('No user is currently logged in.')),
      );
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),

      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryColor,
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text('Something went wrong.')),
          );
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Scaffold(
            body: Center(child: Text('User profile not found.')),
          );
        }

        final userData = snapshot.data!.data()!;

        return _TeacherProfileContent(userData: userData);
      },
    );
  }
}

// ================= PROFILE CONTENT =================

class _TeacherProfileContent extends StatelessWidget {
  final Map<String, dynamic> userData;

  const _TeacherProfileContent({required this.userData});

  @override
  Widget build(BuildContext context) {
    final name = userData['fullName'] ?? 'Teacher';
    final email = userData['email'] ?? '';
    final photoUrl = userData['photoUrl'] ?? '';

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(
              top: 40,
              right: 20,
              left: 20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),

                // ================= AVATAR =================
                Center(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: AppColors.primaryColor,
                        backgroundImage: photoUrl.isNotEmpty
                            ? NetworkImage(photoUrl)
                            : null,
                        child: photoUrl.isEmpty
                            ? Text(
                                name.isNotEmpty
                                    ? name[0].toUpperCase()
                                    : 'T',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 34,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : null,
                      ),

                      Positioned(
                        right: -2,
                        bottom: 0,
                        child: GestureDetector(
                          onTap: () {
                            // هنضيف اختيار الصورة لاحقاً
                          },
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: AppColors.orangeColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.edit,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ================= NAME =================
                Center(
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.orangeColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                    ),
                  ),
                ),

                const SizedBox(height: 3),

                // ================= EMAIL =================
                Center(
                  child: Text(
                    email,
                    style: const TextStyle(
                      color: AppColors.primaryDarkColor,
                      fontSize: 14,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // ================= MENU =================
                _TeacherProfileTile(
                  icon: Icons.person_outline,
                  title: 'Edit Profile',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => EditProfileView(),
                    ),
                  ),
                ),

                _TeacherProfileTile(
                  icon: Icons.lock_outline,
                  title: 'Security Settings',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const SecurityView(),
                    ),
                  ),
                ),

                _TeacherProfileTile(
                  icon: Icons.credit_card,
                  title: 'Payment Methods',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PaymentMethodsView(),
                    ),
                  ),
                ),

                _TeacherProfileTile(
                  icon: Icons.description_outlined,
                  title: 'Privacy Policy',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PrivacyPolicyView(),
                    ),
                  ),
                ),

                // ================= LOGOUT =================
                _TeacherProfileTile(
                  icon: Icons.logout,
                  title: 'Logout',
                  iconBg: AppColors.orangeColor.withValues(
                    alpha: 0.12,
                  ),
                  color: AppColors.orangeColor,
                  showArrow: false,
                  onTap: () => showLogoutDialog(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= LOGOUT DIALOG =================

  void showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text('Log out?', textAlign: TextAlign.center),
        content: const Text(
          "You'll need to log in again to continue teaching.",
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.primaryColor),
            ),
          ),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.orangeColor,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(dialogContext);

              try {
                await AuthService.instance.logout();

                if (!context.mounted) return;

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const Login()),
                  (route) => false,
                );
              } catch (e) {
                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Logout failed: $e')),
                );
              }
            },
            child: const Text('Log out'),
          ),
        ],
      ),
    );
  }
}

// ================= REUSABLE TILE =================

class _TeacherProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color iconBg;
  final Color color;
  final bool showArrow;
  final VoidCallback? onTap;

  const _TeacherProfileTile({
    required this.icon,
    required this.title,
    this.iconBg = const Color(0xFFD6EBDF),
    this.color = AppColors.largeTextColor,
    this.showArrow = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: iconBg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 18,
          color: color == AppColors.largeTextColor
              ? AppColors.primaryColor
              : color,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: color,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: showArrow
          ? const Icon(
              Icons.chevron_right,
              color: AppColors.subTextColor,
            )
          : null,
    );
  }
}
