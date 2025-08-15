import 'package:flutter/material.dart';
import '../widgets/background_sound_button.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ProfileSettingsPage extends StatelessWidget {
  final String fullName;
  const ProfileSettingsPage({super.key, required this.fullName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6EEDC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6EEDC),
        elevation: 0,
        automaticallyImplyLeading: false, // No back button
        title: const Text(
          'Settings',
          style: TextStyle(
            fontSize: 20,
            color: Colors.brown,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: BackgroundSoundButton(),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  fullName,
                  style: const TextStyle(
                    fontFamily: 'PlayfairDisplay',
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.brown,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 24),
              _buildMenuOption(context, 'Personal Info'),
              _buildMenuOption(context, 'Notifications'),
              _buildMenuOption(context, 'Display'),
              _buildMenuOption(context, 'Account Settings'),
              _buildMenuOption(context, 'Security'),
              const Spacer(),
              Center(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.brown),
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: () async {
                    // Log out: mark user as logged out, do not delete credentials
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setBool('logged_in', false);
                    if (context.mounted) {
                      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                    }
                  },
                  child: const Text(
                    'Log Out',
                    style: TextStyle(fontSize: 16, color: Colors.brown),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuOption(BuildContext context, String title) {
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            title,
            style: const TextStyle(fontSize: 16, color: Colors.brown),
          ),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.brown),
          onTap: () {
            // Add navigation or action for each setting here
          },
        ),
        const Divider(height: 1, color: Color(0x1F795548)),
      ],
    );
  }
} 