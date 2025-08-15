import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/background_sound_button.dart';
import 'dart:convert';

class UploadHandwritingPage extends StatefulWidget {
  const UploadHandwritingPage({super.key});

  @override
  State<UploadHandwritingPage> createState() => _UploadHandwritingPageState();
}

class _UploadHandwritingPageState extends State<UploadHandwritingPage> {
  final List<File> _images = [];
  bool _isSaving = false;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null && _images.length < 3) {
      setState(() {
        _images.add(File(pickedFile.path));
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _images.removeAt(index);
    });
  }

  Future<void> _saveEntry() async {
    setState(() { _isSaving = true; });
    final prefs = await SharedPreferences.getInstance();
    final List<String> entries = prefs.getStringList('handwriting_entries') ?? [];
    final now = DateTime.now();
    final entry = jsonEncode({
      'type': 'handwriting',
      'content': _images.map((f) => f.path).toList(),
      'timestamp': now.toIso8601String(),
    });
    entries.add(entry);
    await prefs.setStringList('handwriting_entries', entries);
    setState(() { _isSaving = false; });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Handwriting entry saved!')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = const Color(0xFFF6EEDC);
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF5D4037)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: BackgroundSoundButton(),
          ),
        ],
        title: const Text(
          'Upload Handwriting',
          style: TextStyle(
            fontFamily: 'PlayfairDisplay',
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Color(0xFF5D4037),
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: List.generate(_images.length, (index) {
                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        _images[index],
                        width: 100,
                        height: 120,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 2,
                      right: 2,
                      child: GestureDetector(
                        onTap: () => _removeImage(index),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.brown[800],
                          ),
                          padding: const EdgeInsets.all(2),
                          child: const Icon(Icons.close, size: 18, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _images.length < 3 ? _pickImage : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.brown[800],
                disabledBackgroundColor: Colors.brown[200],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Text(
                  'Upload',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (_images.length == 3 && !_isSaving) ? _saveEntry : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _images.length == 3 ? Colors.brown[800] : Colors.brown[300],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text(
                        'Save Entry',
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
} 