import 'package:flutter/material.dart';
import '../widgets/background_sound_button.dart';
import 'dart:io';
import 'package:photo_view/photo_view_gallery.dart';
import 'dart:ui';

class JournalEntryDetailScreen extends StatelessWidget {
  final Map<String, dynamic> entry;
  final int entryNumber;

  const JournalEntryDetailScreen({Key? key, required this.entry, required this.entryNumber}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isText = entry['type'] == 'text';
    return Scaffold(
      backgroundColor: const Color(0xFFF6EEDC),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6EEDC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF5D4037)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Journal #$entryNumber',
          style: const TextStyle(color: Color(0xFF5D4037), fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: BackgroundSoundButton(),
          ),
        ],
      ),
      body: isText ? _buildTextEntry(context) : _buildHandwritingEntry(context),
    );
  }

  Widget _buildTextEntry(BuildContext context) {
    final text = (entry['content'] ?? '').toString();
    final wordCount = text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: const TextStyle(fontSize: 16, color: Color(0xFF3E2723), fontFamily: 'Inter'),
          ),
          const SizedBox(height: 32),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '$wordCount / 750',
              style: const TextStyle(fontSize: 15, color: Colors.brown, fontFamily: 'Inter'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHandwritingEntry(BuildContext context) {
    final List images = entry['content'] ?? [];
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      children: [
        ...List.generate(images.length, (i) {
          final path = images[i];
          return GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => _GalleryView(
                    images: images,
                    initialIndex: i,
                  ),
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 20),
              height: 220,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.brown[100],
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.file(
                File(path),
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _GalleryView extends StatelessWidget {
  final List images;
  final int initialIndex;
  const _GalleryView({required this.images, required this.initialIndex});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PhotoViewGallery.builder(
            itemCount: images.length,
            pageController: PageController(initialPage: initialIndex),
            builder: (context, index) {
              return PhotoViewGalleryPageOptions(
                imageProvider: FileImage(File(images[index])),
                // Use default scaling for compatibility with photo_view 0.15.0
              );
            },
            scrollPhysics: const BouncingScrollPhysics(),
            backgroundDecoration: const BoxDecoration(color: Colors.black),
          ),
          Positioned(
            top: 40,
            left: 16,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 32),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }
} 