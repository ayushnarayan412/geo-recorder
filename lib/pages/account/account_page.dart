import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geo_recorder/auth_services/auth_checker.dart';
import 'package:get/get.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final _auth = FirebaseAuth.instance;

  Future<User?> _reloadUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    try {
      await user.reload();
      return _auth.currentUser;
    } catch (_) {
      return user;
    }
  }

  Future<Map<String, dynamic>?> _loadUserDoc(String uid) async {
    try {
      final snap =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();
      return snap.data();
    } catch (_) {
      return null;
    }
  }

  Future<void> _logout() async {
    try {
      await _auth.signOut();
      Get.offAll(() => const AuthChecker());
    } catch (e) {
      Fluttertoast.showToast(msg: 'Logout failed: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<User?>(
      future: _reloadUser(),
      builder: (context, userSnapshot) {
        final user = userSnapshot.data;

        if (user == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Account')),
            body: const Center(
              child: Text('Not signed in'),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Account'),
          ),
          body: FutureBuilder<Map<String, dynamic>?>(
            future: _loadUserDoc(user.uid),
            builder: (context, snapshot) {
              final data = snapshot.data ?? const <String, dynamic>{};
              final name = (data['name'] as String?)?.trim().isNotEmpty == true
                  ? data['name'] as String
                  : (user.displayName ?? '—');
              final email = (data['email'] as String?)?.trim().isNotEmpty == true
                  ? data['email'] as String
                  : (user.email ?? '—');

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            child: Text(
                              (name.isNotEmpty && name != '—')
                                  ? name.trim().substring(0, 1).toUpperCase()
                                  : 'U',
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  email,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              const SizedBox(height: 12),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          title: const Text('Email verified'),
                          subtitle: Text(user.emailVerified ? 'Yes' : 'No'),
                          trailing: user.emailVerified
                              ? null
                              : TextButton(
                                  onPressed: () async {
                                    try {
                                      await user.sendEmailVerification();
                                      Fluttertoast.showToast(
                                        msg: 'Verification email sent',
                                      );
                                    } catch (e) {
                                      Fluttertoast.showToast(
                                        msg:
                                            'Failed to send email: ${e.toString()}',
                                      );
                                    }
                                  },
                                  child: const Text('Send'),
                                ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          title: const Text('Created'),
                          subtitle: Text(
                            user.metadata.creationTime
                                    ?.toLocal()
                                    .toString() ??
                                '—',
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          title: const Text('Last sign-in'),
                          subtitle: Text(
                            user.metadata.lastSignInTime
                                    ?.toLocal()
                                    .toString() ??
                                '—',
                          ),
                        ),
                      ],
                    ),
                  ),
              const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _logout,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Logout'),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}