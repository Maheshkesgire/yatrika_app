import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 60,
              backgroundColor: Colors.grey,
              child: Icon(Icons.person, size: 80, color: Colors.white),
            ),
            const SizedBox(height: 20),
            Text(
              user?.email ?? 'User Email Not Found',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Divider(height: 40),
            ListTile(
              leading: Icon(Icons.history, color: Theme.of(context).primaryColor),
              title: const Text('Booking History'),
              onTap: () {
                // Navigate to a new Booking History screen if you want to create one
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Booking History feature coming soon!')),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.logout, color: Theme.of(context).primaryColor),
              title: const Text('Logout'),
              onTap: () async {
                await FirebaseAuth.instance.signOut();
                Navigator.of(context).pushNamedAndRemoveUntil('/auth', (route) => false);
              },
            ),
          ],
        ),
      ),
    );
  }
}