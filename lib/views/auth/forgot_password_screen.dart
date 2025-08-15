import 'package:flutter/material.dart';

class ForgotPasswordScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF6EEDC),
      appBar: AppBar(
        backgroundColor: Color(0xFFF6EEDC),
        elevation: 0,
        title: Text('Forgot password', style: TextStyle(color: Colors.brown[800])),
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.brown[800]),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              buildTextField('E-mail'),
              SizedBox(height: 12),
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFEAC56E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    elevation: 6,
                    shadowColor: Colors.brown.withOpacity(0.25),
                  ),
                  child: Text('Continue', style: TextStyle(color: Colors.black)),
                ),
              ),
              SizedBox(height: 12),
              Center(
                child: Text(
                  'Please check your inbox and follow instructions to reset your password.',
                  style: TextStyle(color: Colors.black87),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildTextField(String hint) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: SizedBox(
        height: 38,
        child: TextField(
          textAlign: TextAlign.start,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Color(0xFFEAD9B7),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          style: TextStyle(fontFamily: 'Inter', fontSize: 14),
        ),
      ),
    );
  }
} 