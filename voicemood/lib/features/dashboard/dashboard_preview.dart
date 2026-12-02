
import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import 'package:voicemood/features/memory_record/providers/record_providers.dart';
import 'package:voicemood/features/auth/presentations/login_screen.dart';
import 'package:voicemood/features/auth/presentations/register_screen.dart';

class DashboardPreviewScreen extends ConsumerStatefulWidget {
  const DashboardPreviewScreen({super.key});

  @override
  ConsumerState<DashboardPreviewScreen> createState() => _DashboardPreviewScreenState();
}

class _DashboardPreviewScreenState extends ConsumerState<DashboardPreviewScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _splashController;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _opacityAnimation;
  bool _isSplashFinished = false;

  @override
  void initState() {
    super.initState();
    
    // 1.4-second cinematic entrance transition
    _splashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    // Zoom out from a massive scale (4.0x screen size) down to normal (1.0x)
    _scaleAnimation = Tween<double>(begin: 4.0, end: 1.0).animate(
      CurvedAnimation(parent: _splashController, curve: Curves.easeInOutCubic),
    );

    // Fade in elements smoothly as the mic scales down
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _splashController, curve: const Interval(0.4, 1.0, curve: Curves.easeIn)),
    );

    // Trigger animation immediately on load
    _splashController.forward().then((_) {
      if (mounted) {
        setState(() {
          _isSplashFinished = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _splashController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recordState = ref.watch(recordProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0B0D17),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: AppBar(
              backgroundColor: const Color(0xFF0B0D17).withOpacity(0.7),
              elevation: 0,
              centerTitle: false,
              title: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF6C63FF),
                      boxShadow: [
                        BoxShadow(color: Color(0xFF6C63FF), blurRadius: 8),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'VoiceMood',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              actions: [
                Container(
                  margin: const EdgeInsets.only(right: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                  child: Text(
                    'Guest Preview',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FadeTransition(
                opacity: _isSplashFinished ? const AlwaysStoppedAnimation(1.0) : _opacityAnimation,
                child: Text(
                  _getHeaderText(recordState),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FadeTransition(
                opacity: _isSplashFinished ? const AlwaysStoppedAnimation(1.0) : _opacityAnimation,
                child: Text(
                  _getSubText(recordState),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.6),
                    height: 1.6,
                  ),
                ),
              ),
              const SizedBox(height: 60),
              
              // Cinematic Zoom-out Intro transitioning into standard interactive actions
              !_isSplashFinished && recordState == RecordState.idle
                  ? AnimatedBuilder(
                      animation: _splashController,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _scaleAnimation.value,
                          child: Container(
                            padding: const EdgeInsets.all(32),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [Color(0xFF6C63FF), Color(0xFFE94057)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF6C63FF).withOpacity(0.5),
                                  blurRadius: 40,
                                  spreadRadius: 15,
                                ),
                              ],
                            ),
                            child: const Icon(Icons.mic_rounded, color: Colors.white, size: 48),
                          ),
                        );
                      },
                    )
                  : _buildMainAction(context, ref, recordState),
            ],
          ),
        ),
      ),
    );
  }

  String _getHeaderText(RecordState state) {
    switch (state) {
      case RecordState.idle:
        return 'Try VoiceMood';
      case RecordState.recording:
        return 'Recording Thought...';
      case RecordState.completed:
        return 'Memory Captured';
    }
  }

  String _getSubText(RecordState state) {
    switch (state) {
      case RecordState.idle:
        return 'Tap the microphone to record\nyour first thought.';
      case RecordState.recording:
        return 'Speak freely. Tap button to stop.';
      case RecordState.completed:
        return 'Guests cannot save memories.\nLog in to keep this permanently.';
    }
  }

  Widget _buildMainAction(BuildContext context, WidgetRef ref, RecordState state) {
    final notifier = ref.read(recordProvider.notifier);

    switch (state) {
      case RecordState.idle:
        return Column(
          children: [
            PulsingMicButton(
              onTap: () => notifier.startRecording(),
            ),
            const SizedBox(height: 60),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                    );
                  },
                  child: const Text(
                    'Log In',
                    style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 24),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6C63FF), Color(0xFFE94057)],
                    ),
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const RegisterScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text(
                      'Create Account',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );

      case RecordState.recording:
        return Column(
          children: [
            const ActiveRecordingVisualizer(),
            const SizedBox(height: 40),
            GestureDetector(
              onTap: () => notifier.stopRecording(),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFFE94057).withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE94057), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFE94057).withOpacity(0.5),
                      blurRadius: 30,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: const Icon(Icons.stop_rounded, color: Color(0xFFE94057), size: 48),
              ),
            ),
          ],
        );

      case RecordState.completed:
        return Column(
          children: [
            if (notifier.lastRecordedPath != null)
              PlaybackCard(audioPath: notifier.lastRecordedPath!),
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Container(
                width: double.infinity,
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFFE94057)],
                  ),
                ),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text(
                    'Log In to Save',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                ref.read(recordProvider.notifier).state = RecordState.idle;
              },
              child: const Text(
                'Discard and try again',
                style: TextStyle(color: Colors.white54),
              ),
            ),
          ],
        );
    }
  }
}

// --- Live Recording Visualizer & Timeline ---
class ActiveRecordingVisualizer extends StatefulWidget {
  const ActiveRecordingVisualizer({super.key});

  @override
  State<ActiveRecordingVisualizer> createState() => _ActiveRecordingVisualizerState();
}

class _ActiveRecordingVisualizerState extends State<ActiveRecordingVisualizer> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  int _seconds = 0;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _seconds++;
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final minutes = (_seconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_seconds % 60).toString().padLeft(2, '0');

    return Column(
      children: [
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Container(
              padding: EdgeInsets.all(24 + (12 * _controller.value)),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFE94057).withOpacity(0.15 + (0.15 * _controller.value)),
                border: Border.all(color: const Color(0xFFE94057).withOpacity(0.5), width: 1.5),
              ),
              child: const Icon(Icons.mic_rounded, color: Color(0xFFE94057), size: 40),
            );
          },
        ),
        const SizedBox(height: 24),
        Text(
          "$minutes:$seconds",
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            letterSpacing: 2.0,
          ),
        ),
      ],
    );
  }
}

// --- Active Playback Card Widget ---
class PlaybackCard extends StatefulWidget {
  final String audioPath;

  const PlaybackCard({super.key, required this.audioPath});

  @override
  State<PlaybackCard> createState() => _PlaybackCardState();
}

class _PlaybackCardState extends State<PlaybackCard> {
  final _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  Duration _totalDuration = Duration.zero;
  Duration _currentPosition = Duration.zero;

  @override
  void initState() {
    super.initState();
    _initAudio();
  }

  Future<void> _initAudio() async {
    try {
      final duration = await _audioPlayer.setFilePath(widget.audioPath);
      if (duration != null && mounted) {
        setState(() {
          _totalDuration = duration;
        });
      }

      _audioPlayer.positionStream.listen((position) {
        if (mounted) {
          setState(() {
            _currentPosition = position;
          });
        }
      });

      _audioPlayer.playerStateStream.listen((state) {
        if (state.processingState == ProcessingState.completed) {
          if (mounted) {
            setState(() {
              _isPlaying = false;
              _currentPosition = Duration.zero;
            });
          }
          _audioPlayer.seek(Duration.zero);
          _audioPlayer.pause();
        }
      });
    } catch (e) {
      debugPrint("Error loading audio: $e");
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  void _togglePlayPause() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
      setState(() {
        _isPlaying = false;
      });
    } else {
      if (_currentPosition >= _totalDuration) {
        await _audioPlayer.seek(Duration.zero);
      }
      await _audioPlayer.play();
      setState(() {
        _isPlaying = true;
      });
    }
  }

  void _stopAudio() async {
    await _audioPlayer.stop();
    await _audioPlayer.seek(Duration.zero);
    if (mounted) {
      setState(() {
        _isPlaying = false;
        _currentPosition = Duration.zero;
      });
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    final displayTime = _isPlaying || _currentPosition > Duration.zero 
        ? _currentPosition 
        : _totalDuration;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 40),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: _togglePlayPause,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: Color(0xFF6C63FF),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 12),
          
          if (_isPlaying || _currentPosition > Duration.zero)
            GestureDetector(
              onTap: _stopAudio,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.stop_rounded,
                  color: Colors.white54,
                  size: 20,
                ),
              ),
            ),
            
          const SizedBox(width: 8),
          const Text(
            'Preview Memory',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          
          Text(
            _formatDuration(displayTime),
            style: const TextStyle(color: Colors.white54),
          ),
        ],
      ),
    );
  }
}

class PulsingMicButton extends StatefulWidget {
  final VoidCallback onTap;
  
  const PulsingMicButton({super.key, required this.onTap});

  @override
  State<PulsingMicButton> createState() => _PulsingMicButtonState();
}

class _PulsingMicButtonState extends State<PulsingMicButton> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _pulseAnimation.value,
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFFE94057)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6C63FF).withOpacity(0.4),
                    blurRadius: 30,
                    spreadRadius: 10 * _pulseAnimation.value,
                  ),
                ],
              ),
              child: const Icon(Icons.mic_rounded, color: Colors.white, size: 48),
            ),
          );
        }
      ),
    );
  }
}


