import 'package:flutter/material.dart';
import '../../main.dart'; // for fadeRoute if needed
import 'signup_screen.dart';
import 'login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morning_pages_for_adhd_minds/views/home_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  Future<bool> _isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('user_email');
    final name = prefs.getString('user_name');
    final loggedIn = prefs.getBool('logged_in') ?? false;
    return email != null && name != null && email.isNotEmpty && name.isNotEmpty && loggedIn;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _isLoggedIn(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFFF6EEDC),
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.data == true) {
          // Get user name and go to HomeShell
          return FutureBuilder<Widget>(
            future: () async {
              final prefs = await SharedPreferences.getInstance();
              final userName = prefs.getString('user_name') ?? '';
              return HomeShell(userName: userName);
            }(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
                return snapshot.data!;
              }
              return const Scaffold(
                backgroundColor: Color(0xFFF6EEDC),
                body: Center(child: CircularProgressIndicator()),
              );
            },
          );
        }
    return Scaffold(
      backgroundColor: Color(0xFFF6EEDC),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          final isSmall = height < 500 || width < 300;
          final titleFontSize = (width * 0.12).clamp(28.0, 48.0);
          final buttonFontSize = (width * 0.045).clamp(12.0, 18.0);
          final buttonPaddingV = (height * 0.02).clamp(10.0, 18.0);
          final buttonPaddingH = (width * 0.18).clamp(24.0, 60.0);
          final verticalSpacing = (height * 0.06).clamp(24.0, 60.0);
          return Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'MorningPages',
                      style: TextStyle(
                        fontFamily: 'PlayfairDisplay',
                        fontSize: titleFontSize,
                        fontWeight: FontWeight.bold,
                        color: Colors.brown[800],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: verticalSpacing),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(fadeRoute(SignUpScreen()));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFFEAC56E),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: buttonPaddingH,
                          vertical: buttonPaddingV,
                        ),
                      ),
                      child: Text(
                        'Sign-up',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: buttonFontSize,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    SizedBox(height: verticalSpacing * 0.33),
                    OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).push(fadeRoute(LoginScreen()));
                      },
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.black),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: buttonPaddingH,
                          vertical: buttonPaddingV,
                        ),
                      ),
                      child: Text(
                        'Log in',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: buttonFontSize,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
      },
    );
  }
} 