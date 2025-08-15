import 'dart:math';
import 'package:flutter/material.dart';
import '../widgets/background_sound_button.dart';
import 'add_journal_screen.dart';
import 'dart:ui';
import 'write_journal_screen.dart';
import 'upload_handwriting_page.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'journal_entry_detail.dart';
import 'profile_settings_page.dart';

// Placeholder screens
class JournalSessionScreen extends StatelessWidget {
  const JournalSessionScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Journal Entry')),
      body: const Center(child: Text('Journal session screen (to be implemented)')),
    );
  }
}

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: const Center(child: Text('History screen (to be implemented)')),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: const Center(child: Text('Profile screen (to be implemented)')),
    );
  }
}

class HomeShell extends StatefulWidget {
  final String userName;
  const HomeShell({super.key, required this.userName});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;
  late String _quote;

  final List<Map<String, String>> _quotes = [
    {
      'quote': 'Do not wait to strike till the iron is hot, but make it hot by striking.',
      'author': 'William Butler Yeats',
    },
    {
      'quote': 'The best way out is always through.',
      'author': 'Robert Frost',
    },
    {
      'quote': 'Start where you are. Use what you have. Do what you can.',
      'author': 'Arthur Ashe',
    },
    {
      'quote': 'Action is the foundational key to all success.',
      'author': 'Pablo Picasso',
    },
    {
      'quote': 'The secret of getting ahead is getting started.',
      'author': 'Mark Twain',
    },
  ];

  @override
  void initState() {
    super.initState();
    _randomizeQuote();
  }

  void _randomizeQuote() {
    final random = Random();
    final idx = random.nextInt(_quotes.length);
    _quote = _quotes[idx]['quote']!;
  }

  void _onTabTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<String> _getFullName() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('user_name') ?? '';
    final surname = prefs.getString('user_surname') ?? '';
    return (name + ' ' + surname).trim();
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    switch (_selectedIndex) {
      case 0:
        body = _buildHome(context);
        break;
      case 1:
        body = SavedJournalsScreen();
        break;
      case 2:
        body = FutureBuilder<String>(
          future: _getFullName(),
          builder: (context, snapshot) {
            final fullName = snapshot.data ?? '';
            return ProfileSettingsPage(fullName: fullName);
          },
        );
        break;
      default:
        body = _buildHome(context);
    }
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
      backgroundColor: const Color(0xFFF6EEDC),
        appBar: _selectedIndex == 0 ? PreferredSize(
              preferredSize: Size.fromHeight(kToolbarHeight),
              child: Container(
                color: const Color(0xFFF6EEDC),
                child: Stack(
                  children: [
                    // Headphone icon on the right
                    Positioned(
                      right: 0,
                      top: 0,
                      bottom: 0,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: BackgroundSoundButton(),
                      ),
                    ),
                  ],
                ),
              ),
        ) : null,
      body: SafeArea(child: body),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              onPressed: () {
                  showGeneralDialog(
                    context: context,
                    barrierDismissible: true,
                    barrierLabel: 'Add Journal',
                    pageBuilder: (context, anim1, anim2) {
                      return BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                        child: Container(
                          color: Colors.black.withOpacity(0.25),
                          width: double.infinity,
                          height: double.infinity,
                          child: Stack(
                            children: [
                              // Close button (top left)
                              Positioned(
                                top: 24,
                                left: 16,
                                child: IconButton(
                                  icon: const Icon(Icons.close, color: Color(0xFFF6EEDC), size: 28),
                                  onPressed: () => Navigator.of(context).pop(),
                                  tooltip: 'Close',
                                ),
                              ),
                              // Headphone button (top right)
                              Positioned(
                                top: 24,
                                right: 16,
                                child: IconTheme(
                                  data: const IconThemeData(color: Color(0xFFF6EEDC)),
                                  child: BackgroundSoundButton(),
                                ),
                              ),
                              // Main content
                              Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Add Journal Entry',
                                      style: const TextStyle(
                                        fontFamily: 'PlayfairDisplay',
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                        color: Color(0xFFF6EEDC),
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 32),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        _buildAnimatedOptionButton(
                                          label: 'Type Text',
                                          color: const Color(0xFFE39678),
                                          onTap: () {
                                            Navigator.of(context).pop();
                                            Navigator.of(context).push(
                                              MaterialPageRoute(builder: (_) => const WriteJournalScreen()),
                                            );
                                          },
                                        ),
                                        const SizedBox(width: 24),
                                        _buildAnimatedOptionButton(
                                          label: 'Upload\nHandwriting',
                                          color: const Color(0xFF9AB8AD),
                                          onTap: () {
                                            Navigator.of(context).pop();
                Navigator.of(context).push(
                                              MaterialPageRoute(builder: (_) => const UploadHandwritingPage()),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                );
              },
              backgroundColor: Colors.brown[800],
              child: const Icon(Icons.add, color: Colors.white),
              tooltip: 'Start new journal entry',
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        backgroundColor: const Color(0xFFEAC56E),
        selectedItemColor: Colors.brown[800],
        unselectedItemColor: Colors.brown[400],
        onTap: _onTabTapped,
          type: BottomNavigationBarType.fixed,
          iconSize: 26,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
              label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_outlined),
              label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
              label: '',
          ),
        ],
        ),
      ),
    );
  }

  Widget _buildHome(BuildContext context) {
    final author = _quotes.firstWhere((q) => q['quote'] == _quote)['author'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, ${widget.userName.split(' ')[0]}',
              style: const TextStyle(
                fontFamily: 'PlayfairDisplay',
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF5D4037),
              ),
            ),
            const SizedBox(height: 40),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 12.0),
                    child: Text(
                      '“' + _quote + '“',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16,
                        fontStyle: FontStyle.italic,
                        color: Color(0xFF3E2723),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '- $author',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      color: Color(0xFF6D4C41),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildAnimatedOptionButton({
  required String label,
  required Color color,
  required VoidCallback onTap,
}) {
  return _AnimatedOptionButton(label: label, color: color, onTap: onTap);
}

class _AnimatedOptionButton extends StatefulWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _AnimatedOptionButton({required this.label, required this.color, required this.onTap});

  @override
  State<_AnimatedOptionButton> createState() => _AnimatedOptionButtonState();
}

class _AnimatedOptionButtonState extends State<_AnimatedOptionButton> with SingleTickerProviderStateMixin {
  double _scale = 1.0;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      lowerBound: 0.95,
      upperBound: 1.0,
      value: 1.0,
    );
    _controller.addListener(() {
      setState(() {
        _scale = _controller.value;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _controller.reverse();
  }

  void _onTapUp(TapUpDetails details) {
    _controller.forward();
  }

  void _onTapCancel() {
    _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: Transform.scale(
        scale: _scale,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: widget.onTap,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.brown.withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                widget.label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SavedJournalsScreen extends StatefulWidget {
  @override
  _SavedJournalsScreenState createState() => _SavedJournalsScreenState();
}

class _SavedJournalsScreenState extends State<SavedJournalsScreen> {
  bool isListView = true;
  String? selectedMonth;
  Map<String, Map<int, List<Map<String, dynamic>>>> groupedEntries = {};
  List<String> monthOrder = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    setState(() { _loading = true; });
    final prefs = await SharedPreferences.getInstance();
    final List<String> textEntries = prefs.getStringList('journal_entries') ?? [];
    final List<String> handwritingEntries = prefs.getStringList('handwriting_entries') ?? [];
    final List<Map<String, dynamic>> allEntries = [];
    // Parse text entries
    for (final entry in textEntries) {
      try {
        final decoded = jsonDecode(entry);
        if (decoded is Map<String, dynamic> && decoded.containsKey('timestamp')) {
          allEntries.add(decoded);
        } else {
          // Old format: just text
          allEntries.add({
            'type': 'text',
            'content': entry,
            'timestamp': '2025-07-15T09:00:00.000', // fallback for your only old entry
          });
        }
      } catch (_) {
        // Old format: just text
        allEntries.add({
          'type': 'text',
          'content': entry,
          'timestamp': '2025-07-15T09:00:00.000', // fallback for your only old entry
        });
      }
    }
    // Parse handwriting entries
    for (final entry in handwritingEntries) {
      try {
        final decoded = jsonDecode(entry);
        if (decoded is Map<String, dynamic> && decoded.containsKey('timestamp')) {
          allEntries.add(decoded);
        } else {
          // Old format: comma-separated paths
          allEntries.add({
            'type': 'handwriting',
            'content': (entry as String).split(','),
            'timestamp': '2025-07-15T09:00:00.000', // fallback for your only old entry
          });
        }
      } catch (_) {
        // Old format: comma-separated paths
        allEntries.add({
          'type': 'handwriting',
          'content': (entry as String).split(','),
          'timestamp': '2025-07-15T09:00:00.000', // fallback for your only old entry
        });
      }
    }
    // Group by month and day
    Map<String, Map<int, List<Map<String, dynamic>>>> grouped = {};
    for (final entry in allEntries) {
      final dt = DateTime.tryParse(entry['timestamp'] ?? '') ?? DateTime(2025, 7, 15);
      final monthKey = '${DateFormat.MMMM().format(dt)} ${dt.year}';
      grouped.putIfAbsent(monthKey, () => {});
      grouped[monthKey]!.putIfAbsent(dt.day, () => []);
      grouped[monthKey]![dt.day]!.add(entry);
    }
    // Sort months (descending)
    final months = grouped.keys.toList();
    months.sort((a, b) {
      final aParts = a.split(' ');
      final bParts = b.split(' ');
      final aDt = DateTime(int.parse(aParts[1]), DateFormat.MMMM().parse(aParts[0]).month);
      final bDt = DateTime(int.parse(bParts[1]), DateFormat.MMMM().parse(bParts[0]).month);
      return bDt.compareTo(aDt);
    });
    setState(() {
      groupedEntries = grouped;
      monthOrder = months;
      selectedMonth = months.isNotEmpty ? months.first : null;
      _loading = false;
    });
  }

  void toggleView() {
    setState(() {
      isListView = !isListView;
    });
  }

  int _daysInMonth(String monthYear) {
    final parts = monthYear.split(' ');
    final month = parts[0];
    final year = int.parse(parts[1]);
    final monthNum = DateFormat.MMMM().parse(month).month;
    final firstDay = DateTime(year, monthNum, 1);
    final nextMonth = DateTime(year, monthNum + 1, 1);
    return nextMonth.difference(firstDay).inDays;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF6EEDC),
      appBar: AppBar(
        backgroundColor: Color(0xFFF6EEDC),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.menu, color: Colors.brown[800]),
          onPressed: toggleView,
        ),
        title: Text(
          'My Entries',
          style: TextStyle(color: Colors.brown[800], fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 8.0),
            child: BackgroundSoundButton(),
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : (selectedMonth == null
              ? Center(child: Text('No journal entries yet.', style: TextStyle(color: Colors.brown[800], fontSize: 18)))
              : (isListView ? _buildListView() : _buildCalendarView())),
    );
  }

  Widget _buildListView() {
    final monthData = groupedEntries[selectedMonth] ?? {};
    final entries = <MapEntry<int, List<Map<String, dynamic>>>>[];
    monthData.forEach((day, ids) {
      entries.add(MapEntry(day, ids));
    });
    entries.sort((a, b) => b.key.compareTo(a.key)); // Most recent first
    // Flatten and sort all entries for this month by date
    final flatEntries = <Map<String, dynamic>>[];
    for (final entry in entries) {
      flatEntries.addAll(entry.value);
    }
    flatEntries.sort((a, b) {
      final aDt = DateTime.tryParse(a['timestamp'] ?? '') ?? DateTime(2025, 7, 15);
      final bDt = DateTime.tryParse(b['timestamp'] ?? '') ?? DateTime(2025, 7, 15);
      return aDt.compareTo(bDt);
    });
    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: flatEntries.length,
      itemBuilder: (context, idx) {
        final e = flatEntries[idx];
        final dt = DateTime.tryParse(e['timestamp'] ?? '') ?? DateTime(2025, 7, 15);
        final date = DateFormat('d MMM').format(dt);
        return _buildJournalEntry(date, e, idx + 1);
      },
    );
  }

  Widget _buildJournalEntry(String date, Map<String, dynamic> entry, int entryNumber) {
    String label;
    if (entry['type'] == 'text') {
      label = 'Journal #$entryNumber';
    } else if (entry['type'] == 'handwriting') {
      label = 'Journal #$entryNumber';
    } else {
      label = '';
    }
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => JournalEntryDetailScreen(
              entry: entry,
              entryNumber: entryNumber,
            ),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            date,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.brown[800]),
          ),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 16, color: Colors.brown[600]),
          ),
          Divider(color: Colors.brown[300]),
        ],
      ),
    );
  }

  Widget _buildCalendarView() {
    final days = _daysInMonth(selectedMonth!);
    final monthData = groupedEntries[selectedMonth] ?? {};
    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: DropdownButton<String>(
            value: selectedMonth,
            isExpanded: true,
            icon: Icon(Icons.arrow_drop_down, color: Colors.brown[800]),
            style: TextStyle(color: Colors.brown[800], fontWeight: FontWeight.bold),
            dropdownColor: Color(0xFFF6EEDC),
            underline: Container(height: 1, color: Colors.brown[300]),
            onChanged: (String? newValue) {
              setState(() {
                selectedMonth = newValue!;
              });
            },
            items: monthOrder.map<DropdownMenuItem<String>>((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: EdgeInsets.all(16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: days,
            itemBuilder: (context, index) {
              int day = index + 1;
              final entries = monthData[day] ?? [];
              bool hasEntry = entries.isNotEmpty;
              return GestureDetector(
                onTap: hasEntry
                    ? () {
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: Color(0xFFF6EEDC),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                          ),
                          builder: (context) {
                            return ListView(
                              padding: EdgeInsets.all(16),
                              shrinkWrap: true,
                              children: [
                                Text(
                                  '${day.toString().padLeft(2, '0')} ${selectedMonth!.split(' ')[0]}',
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.brown[800]),
                                ),
                                SizedBox(height: 12),
                                ...List.generate(entries.length, (i) {
                                  final entry = entries[i];
                                  final entryNumber = _getEntryNumberForMonth(selectedMonth!, entry);
                                  String label = 'Journal #$entryNumber';
                                  return ListTile(
                                    title: Text(label, style: TextStyle(color: Colors.brown[800], fontWeight: FontWeight.w500)),
                                    onTap: () {
                                      Navigator.of(context).pop();
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => JournalEntryDetailScreen(
                                            entry: entry,
                                            entryNumber: entryNumber,
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                }),
                              ],
                            );
                          },
                        );
                      }
                    : null,
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.brown[300]!),
                    color: hasEntry ? Colors.brown[100] : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  alignment: Alignment.center,
                  child: Stack(
                    children: [
                      Center(
                        child: Text(
                          '$day',
                          style: TextStyle(color: Colors.brown[800], fontWeight: FontWeight.bold),
                        ),
                      ),
                      if (hasEntry)
                        Positioned(
                          right: 4,
                          bottom: 4,
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: Colors.brown[800],
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  int _getEntryNumberForMonth(String month, Map<String, dynamic> entry) {
    // Flatten and sort all entries for this month by date
    final monthData = groupedEntries[month] ?? {};
    final entries = <MapEntry<int, List<Map<String, dynamic>>>>[];
    monthData.forEach((day, ids) {
      entries.add(MapEntry(day, ids));
    });
    entries.sort((a, b) => b.key.compareTo(a.key));
    final flatEntries = <Map<String, dynamic>>[];
    for (final entry in entries) {
      flatEntries.addAll(entry.value);
    }
    flatEntries.sort((a, b) {
      final aDt = DateTime.tryParse(a['timestamp'] ?? '') ?? DateTime(2025, 7, 15);
      final bDt = DateTime.tryParse(b['timestamp'] ?? '') ?? DateTime(2025, 7, 15);
      return aDt.compareTo(bDt);
    });
    for (int i = 0; i < flatEntries.length; i++) {
      if (identical(flatEntries[i], entry) || flatEntries[i] == entry) {
        return i + 1;
      }
    }
    return 1;
  }
} 