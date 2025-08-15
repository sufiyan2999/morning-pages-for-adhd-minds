import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../home_screen.dart';

class SignUpScreen extends StatefulWidget {
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _surnameController = TextEditingController();
  final _dobController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _passwordValid = false;
  bool _passwordsMatch = true;
  bool _submitted = false;

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }
    // Allow letters, spaces, hyphens, apostrophes
    if (!RegExp(r"^[a-zA-Z\s\-']+").hasMatch(value)) {
      return 'Only letters, spaces, hyphens, and apostrophes allowed';
    }
    return null;
  }

  String? _validateSurname(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Surname is required';
    }
    if (!RegExp(r'^[a-zA-Z]+[\s]*').hasMatch(value)) {
      return 'Only letters allowed';
    }
    return null;
  }

  String? _validateDOB(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Date of birth is required';
    }
    try {
      final date = DateFormat('dd-MM-yyyy').parseStrict(value);
      final now = DateTime.now();
      final age = now.year - date.year - ((now.month < date.month || (now.month == date.month && now.day < date.day)) ? 1 : 0);
      if (age < 10 || age > 120) {
        return 'Enter a valid age (10-120)';
      }
    } catch (_) {
      return 'Invalid date format (dd-mm-yyyy)';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    // Standard email regex
    if (!RegExp(r'^[\w\.-]+@[\w\.-]+\.[a-zA-Z]{2,} 9]*').hasMatch(value)) {
      return 'Enter a valid email';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      _passwordValid = false;
      return 'Password is required';
    }
    final valid = value.length >= 8 && RegExp(r'[0-9]').hasMatch(value);
    _passwordValid = valid;
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      _passwordsMatch = false;
      return 'Please confirm password';
    }
    if (value != _passwordController.text) {
      _passwordsMatch = false;
      return 'Passwords do not match';
    }
    _passwordsMatch = true;
    return null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _surnameController.dispose();
    _dobController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onDOBChanged(String value) {
    String numbersOnly = value.replaceAll(RegExp(r'[^0-9]'), '');
    String formatted = '';
    for (int i = 0; i < numbersOnly.length && i < 8; i++) {
      formatted += numbersOnly[i];
      if (i == 1 || i == 3) formatted += '-';
    }
    if (formatted != value) {
      _dobController.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF6EEDC),
      appBar: AppBar(
        backgroundColor: Color(0xFFF6EEDC),
        elevation: 0,
        title: Text('Sign up', style: TextStyle(color: Colors.brown[800], fontFamily: 'PlayfairDisplay', fontWeight: FontWeight.bold, fontSize: 20)),
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.brown[800]),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            autovalidateMode: _submitted ? AutovalidateMode.always : AutovalidateMode.disabled,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 16),
                _buildTextField(
                  controller: _nameController,
                  label: 'Name',
                  validator: _validateName,
                  hint: 'e.g. Alex',
                  showError: _submitted,
                ),
                _buildTextField(
                  controller: _surnameController,
                  label: 'Surname',
                  validator: _validateSurname,
                  hint: 'e.g. Smith',
                  showError: _submitted,
                ),
                _buildTextField(
                  controller: _dobController,
                  label: 'Date of birth',
                  validator: _validateDOB,
                  hint: 'dd-mm-yyyy',
                  keyboardType: TextInputType.number,
                  onChanged: _onDOBChanged,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  showError: _submitted,
                ),
                _buildTextField(
                  controller: _emailController,
                  label: 'E-mail',
                  validator: _validateEmail,
                  hint: 'example@examplemail.com',
                  keyboardType: TextInputType.emailAddress,
                  showError: _submitted,
                ),
                _buildTextField(
                  controller: _passwordController,
                  label: 'Password',
                  validator: _validatePassword,
                  hint: 'Enter password',
                  obscureText: true,
                  onChanged: (_) => setState(() {}),
                  showError: true,
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _passwordController.text.isEmpty
                        ? ''
                        : _passwordValid
                          ? 'acceptable password'
                          : '8 characters with atleast one number',
                      style: TextStyle(
                        color: _passwordController.text.isEmpty
                          ? Colors.transparent
                          : _passwordValid
                            ? Colors.green
                            : Colors.red,
                        fontSize: 13,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                ),
                _buildTextField(
                  controller: _confirmPasswordController,
                  label: 'Re-enter password',
                  validator: _validateConfirmPassword,
                  hint: 'Re-enter password',
                  obscureText: true,
                  onChanged: (_) => setState(() {}),
                  showError: true,
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _confirmPasswordController.text.isEmpty
                        ? ''
                        : _confirmPasswordController.text == _passwordController.text && _passwordController.text.isNotEmpty
                          ? 'passwords match'
                          : 'passwords do not match',
                      style: TextStyle(
                        color: _confirmPasswordController.text.isEmpty
                          ? Colors.transparent
                          : _confirmPasswordController.text == _passwordController.text && _passwordController.text.isNotEmpty
                            ? Colors.green
                            : Colors.red,
                        fontSize: 13,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 12),
                Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      setState(() => _submitted = true);
                      if (_formKey.currentState!.validate()) {
                        // Save the user's details to SharedPreferences
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setString('user_name', _nameController.text.trim());
                        await prefs.setString('user_surname', _surnameController.text.trim());
                        await prefs.setString('user_dob', _dobController.text.trim());
                        await prefs.setString('user_email', _emailController.text.trim());
                        // Save the password securely
                        const secureStorage = FlutterSecureStorage();
                        await secureStorage.write(key: 'user_password', value: _passwordController.text);
                        // Debug print to confirm values are saved
                        final debugEmail = prefs.getString('user_email');
                        final debugPassword = await secureStorage.read(key: 'user_password');
                        print('Saved email: ' + (debugEmail ?? 'null'));
                        print('Saved password: ' + (debugPassword ?? 'null'));
                        // Proceed with sign up
                        final userName = _nameController.text.trim();
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => HomeShell(userName: userName)),
                        );
                      }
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
                    child: Text('Sign up', style: TextStyle(fontFamily: 'Inter', color: Colors.black, fontSize: 14)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String? Function(String?) validator,
    String? hint,
    bool obscureText = false,
    TextInputType? keyboardType,
    void Function(String)? onChanged,
    List<TextInputFormatter>? inputFormatters,
    bool showError = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: SizedBox(
        height: 48,
        child: TextFormField(
          controller: controller,
          validator: showError ? validator : (_) => null,
          obscureText: obscureText,
          keyboardType: keyboardType,
          onChanged: onChanged,
          inputFormatters: inputFormatters,
          textAlign: TextAlign.start,
          decoration: InputDecoration(
            labelText: label,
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