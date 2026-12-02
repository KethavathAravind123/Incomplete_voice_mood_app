import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:voicemood/features/settings/theme_provider.dart';
import 'dashboard_screen.dart'; 

class MemoryDetailScreen extends ConsumerStatefulWidget {
  final VoiceMemory memory;

  const MemoryDetailScreen({super.key, required this.memory});

  @override
  ConsumerState<MemoryDetailScreen> createState() => _MemoryDetailScreenState();
}

class _MemoryDetailScreenState extends ConsumerState<MemoryDetailScreen> with SingleTickerProviderStateMixin {
  final _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
    
    _initAudio();
  }

  Future<void> _initAudio() async {
    try {
      final dur = await _audioPlayer.setFilePath(widget.memory.path);
      if (dur != null && mounted) {
        setState(() => _duration = dur);
      }

      _audioPlayer.positionStream.listen((pos) {
        if (mounted) setState(() => _position = pos);
      });

      _audioPlayer.playerStateStream.listen((state) {
        if (state.processingState == ProcessingState.completed) {
          if (mounted) {
            setState(() {
              _isPlaying = false;
              _position = Duration.zero;
            });
          }
          _audioPlayer.seek(Duration.zero);
          _audioPlayer.pause();
          _waveController.stop();
        }
      });
    } catch (e) {
      debugPrint("Error loading audio: $e");
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _togglePlayPause() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
      _waveController.stop();
      setState(() => _isPlaying = false);
    } else {
      if (_position >= _duration) {
        await _audioPlayer.seek(Duration.zero);
      }
      await _audioPlayer.play();
      _waveController.repeat(reverse: true);
      setState(() => _isPlaying = true);
    }
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return "${twoDigits(d.inMinutes.remainder(60))}:${twoDigits(d.inSeconds.remainder(60))}";
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = ref.watch(themeProvider) == ThemeMode.dark;
    final bgColor = isDarkMode ? const Color(0xFF0B0D17) : const Color(0xFFF4F6F9);
    final textColor = isDarkMode ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
        title: Text(
          'Memory Details',
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Top Icon / Badge
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFFE94057)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6C63FF).withOpacity(0.4),
                    blurRadius: 30,
                    spreadRadius: 10,
                  ),
                ],
              ),
              child: const Icon(Icons.mic_rounded, color: Colors.white, size: 48),
            ),
            const SizedBox(height: 32),

            Text(
              'Voice Memory • ${widget.memory.date}',
              style: TextStyle(color: textColor, fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              '💡 Inspired Thought',
              style: TextStyle(color: Color(0xFF6C63FF), fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 60),

            // --- LIVE MUSIC WAVEFORM PULSES ---
            SizedBox(
              height: 100,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: List.generate(22, (index) {
                  // Stagger height calculation dynamically based on playback state
                  final double multiplier = (_isPlaying ? ((index % 5 + 1) * 0.3) : 0.15);
                  return AnimatedBuilder(
                    animation: _waveController,
                    builder: (context, child) {
                      final waveHeight = _isPlaying 
                          ? (15 + (45 * multiplier * (_waveController.value * (index % 2 == 0 ? 1 : 0.7))))
                          : 10.0;
                      return Container(
                        width: 4,
                        height: waveHeight,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: _isPlaying ? const Color(0xFF6C63FF) : textColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      );
                    },
                  );
                }),
              ),
            ),
            const SizedBox(height: 20),

            // Timeline Progress Slider / Texts
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_formatDuration(_position), style: TextStyle(color: textColor.withOpacity(0.6))),
                Text(_formatDuration(_duration), style: TextStyle(color: textColor.withOpacity(0.6))),
              ],
            ),
            const SizedBox(height: 40),

            
            GestureDetector(
              onTap: _togglePlayPause,
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFFE94057)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6C63FF).withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(
                  _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 40,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}