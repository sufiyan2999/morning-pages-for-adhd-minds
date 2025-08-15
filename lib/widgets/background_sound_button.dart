import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'dart:async';

class BackgroundSoundButton extends StatefulWidget {
  const BackgroundSoundButton({Key? key}) : super(key: key);

  @override
  State<BackgroundSoundButton> createState() => _BackgroundSoundButtonState();
}

class _BackgroundSoundButtonState extends State<BackgroundSoundButton> {
  static final AudioPlayer _audioPlayer = AudioPlayer();
  static bool isPlaying = false;
  static int selectedSoundIndex = 0;
  static bool useLocal = true;
  StreamSubscription<PlayerState>? _playerStateSub;
  final List<_SoundOption> localSoundOptions = [
    _SoundOption(
      name: 'Brown Noise',
      asset: 'sounds/brown_noise.mp3',
    ),
    _SoundOption(
      name: 'Rain',
      asset: 'sounds/calming_rain.mp3',
    ),
    _SoundOption(
      name: 'Deep Noise',
      asset: 'sounds/deep_noise.mp3',
    ),
    _SoundOption(
      name: 'Fireplace',
      asset: 'sounds/fireplace.mp3',
    ),
    _SoundOption(
      name: 'Ocean waves',
      asset: 'sounds/ocean_waves.mp3',
    ),
    _SoundOption(
      name: 'Waterfall',
      asset: 'sounds/waterfall.mp3',
    ),
  ];
  final List<_SoundOption> onlineSoundOptions = [];

  @override
  void initState() {
    super.initState();
    _playerStateSub = _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          isPlaying = state == PlayerState.playing;
        });
      }
    });
  }

  @override
  void dispose() {
    _playerStateSub?.cancel();
    super.dispose();
  }

  Future<void> _play() async {
    await _audioPlayer.setReleaseMode(ReleaseMode.loop);
    final sound = useLocal ? localSoundOptions[selectedSoundIndex] : onlineSoundOptions[selectedSoundIndex];
    if (useLocal && sound.asset != null) {
      await _audioPlayer.play(AssetSource(sound.asset!));
    } else if (!useLocal && sound.url != null) {
      await _audioPlayer.play(UrlSource(sound.url!));
    }
    setState(() {
      isPlaying = true;
    });
  }

  Future<void> _pause() async {
    await _audioPlayer.pause();
    setState(() {
      isPlaying = false;
    });
  }

  Future<void> toggleSound() async {
    final wasPlaying = isPlaying;
    setState(() {
      isPlaying = !isPlaying;
    });
    try {
      if (wasPlaying) {
        await _pause();
      } else {
        await _play();
      }
    } catch (e) {
      print('Audio error: ' + e.toString());
    }
  }

  void _selectSound(int index) async {
    setState(() {
      selectedSoundIndex = index;
    });
    if (isPlaying) {
      await _play(); // Switch to new sound
    }
  }

  void _nextSound() {
    int nextIndex = (selectedSoundIndex + 1) % (useLocal ? localSoundOptions.length : onlineSoundOptions.length);
    _selectSound(nextIndex);
  }

  void _previousSound() {
    int prevIndex = (selectedSoundIndex - 1 + (useLocal ? localSoundOptions.length : onlineSoundOptions.length)) % (useLocal ? localSoundOptions.length : onlineSoundOptions.length);
    _selectSound(prevIndex);
  }

  void _toggleSource() {
    setState(() {
      useLocal = !useLocal;
      selectedSoundIndex = 0;
    });
    if (isPlaying) {
      _play();
    }
  }

  void showSoundMenu() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Background noise menu",
      pageBuilder: (context, anim1, anim2) {
        final soundOptions = useLocal ? localSoundOptions : onlineSoundOptions;
        int tempSelectedIndex = selectedSoundIndex;
        bool tempIsPlaying = isPlaying;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            void selectAndPlay(int i) async {
              setDialogState(() {
                tempSelectedIndex = i;
              });
              setState(() {
                selectedSoundIndex = i;
              });
              if (isPlaying) {
                await _play();
              }
            }
            return BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  color: Colors.black.withOpacity(0.3),
                  child: Center(
                    child: GestureDetector(
                      onTap: () {},
                      child: Container(
                        width: 320,
                        padding: const EdgeInsets.all(24.0),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5E9DA).withOpacity(0.95),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.brown.withOpacity(0.1),
                              blurRadius: 16,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    'Background noise',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.brown[800],
                                      decoration: TextDecoration.none,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(Icons.swap_horiz, color: Colors.brown[700]),
                                  tooltip: useLocal ? 'Switch to online sounds' : 'Switch to local sounds',
                                  onPressed: () {
                                    _toggleSource();
                                    Navigator.of(context).pop();
                                    Future.delayed(Duration(milliseconds: 200), showSoundMenu);
                                  },
                                ),
                              ],
                            ),
                            SizedBox(height: 16),
                            ...List.generate(soundOptions.length, (i) {
                              final selected = i == tempSelectedIndex;
                              final isCurrentPlaying = isPlaying && i == selectedSoundIndex;
                              return Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: () => selectAndPlay(i),
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(vertical: 6),
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: selected ? Colors.brown[100] : Colors.transparent,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      children: [
                                        if (isCurrentPlaying)
                                          Icon(Icons.equalizer, color: Colors.green[700], size: 20),
                                        if (selected && !isCurrentPlaying)
                                          Icon(Icons.check_circle, color: Colors.brown[700], size: 20),
                                        if (selected || isCurrentPlaying) SizedBox(width: 8),
                                        Text(
                                          soundOptions[i].name,
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: Colors.brown[700],
                                            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                                            decoration: TextDecoration.none,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                            SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                IconButton(
                                  icon: Icon(Icons.skip_previous, size: 28),
                                  color: Colors.brown[700],
                                  splashRadius: 24,
                                  onPressed: () {
                                    _previousSound();
                                    setDialogState(() {
                                      tempSelectedIndex = selectedSoundIndex;
                                    });
                                  },
                                ),
                                IconButton(
                                  icon: Icon(isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled, size: 32),
                                  color: isPlaying ? Colors.green[700] : Colors.brown[700],
                                  splashRadius: 28,
                                  onPressed: () {
                                    toggleSound();
                                    setDialogState(() {
                                      tempIsPlaying = isPlaying;
                                    });
                                  },
                                ),
                                IconButton(
                                  icon: Icon(Icons.skip_next, size: 28),
                                  color: Colors.brown[700],
                                  splashRadius: 24,
                                  onPressed: () {
                                    _nextSound();
                                    setDialogState(() {
                                      tempSelectedIndex = selectedSoundIndex;
                                    });
                                  },
                                ),
                              ],
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: toggleSound,
        onLongPress: showSoundMenu,
        child: Padding(
          padding: const EdgeInsets.all(4.0),
          child: isPlaying
              ? Icon(
                  Icons.headphones,
                  size: 28,
                  color: Colors.brown[800],
                )
              : Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      Icons.headphones,
                      size: 28,
                      color: Colors.grey[600],
                    ),
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _DiagonalLinePainter(),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _SoundOption {
  final String name;
  final String? url;
  final String? asset;
  const _SoundOption({required this.name, this.url, this.asset});
}

class _DiagonalLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.redAccent
      ..strokeWidth = 1 / WidgetsBinding.instance.window.devicePixelRatio
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.15, size.height * 0.2),
      Offset(size.width * 0.85, size.height * 0.8),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
} 