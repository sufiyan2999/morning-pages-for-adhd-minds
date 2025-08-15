import 'package:flutter/material.dart';
import '../widgets/background_sound_button.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class WriteJournalScreen extends StatefulWidget {
  const WriteJournalScreen({super.key});

  @override
  _WriteJournalScreenState createState() => _WriteJournalScreenState();
}

class _WriteJournalScreenState extends State<WriteJournalScreen> {
  final TextEditingController _controller = TextEditingController();
  int wordCount = 0;

  void _updateWordCount(String text) {
    setState(() {
      wordCount = text.trim().split(RegExp(r'\s+')).where((word) => word.isNotEmpty).length;
    });
  }

  Future<void> _saveEntry() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> entries = prefs.getStringList('journal_entries') ?? [];
    final now = DateTime.now();
    final entry = jsonEncode({
      'type': 'text',
      'content': _controller.text.trim(),
      'timestamp': now.toIso8601String(),
    });
    entries.add(entry);
    await prefs.setStringList('journal_entries', entries);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Journal entry saved!')),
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
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(12),
                child: TextField(
                  controller: _controller,
                  maxLines: null,
                  onChanged: _updateWordCount,
                  style: const TextStyle(fontSize: 16, color: Color(0xFF3E2723), fontFamily: 'Inter'),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: "Start writing your journal...",
                    hintStyle: TextStyle(color: Colors.brown, fontFamily: 'Inter'),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '$wordCount / 750',
                  style: const TextStyle(fontSize: 14, color: Colors.brown, fontFamily: 'Inter'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: wordCount >= 750 ? _saveEntry : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.brown[800],
                  disabledBackgroundColor: Colors.brown[200],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  'Save Entry',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
} 