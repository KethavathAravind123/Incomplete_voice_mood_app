import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:voicemood/features/auth/data/auth_services.dart';
import 'package:voicemood/features/auth/providers/auth_providers.dart';
import 'package:voicemood/features/settings/theme_provider.dart';

// Make sure these imports match your actual file structure
import 'art_details_screen.dart';
import 'dashboard_preview.dart';
import 'memory_detail_screen.dart';
import 'art_reel_screen.dart';
import 'profile_screen.dart';

// ==========================================================
// MODELS & PROVIDERS
// ==========================================================
class VoiceMemory {
  final String path;
  final String date;
  final String duration;

  VoiceMemory({required this.path, required this.date, required this.duration});
}

final memoriesProvider = StateProvider<List<VoiceMemory>>((ref) => []);

// NEW: Riverpod FutureProvider for fetching the user profile
final userProfileProvider = FutureProvider.autoDispose<Map<String, dynamic>?>((ref) async {
  final authService = AuthService();
  return await authService.fetchUserProfile();
});

// ==========================================================
// DASHBOARD SCREEN
// ==========================================================
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final isDarkMode = themeMode == ThemeMode.dark;

    return DefaultTabController(
      length: 5,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          toolbarHeight: 90,
          title: Padding(
            padding: const EdgeInsets.only(top: 24.0),
            child: Text(
              'VoiceMood',
              style: GoogleFonts.dancingScript(
                color: isDarkMode ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 32,
              ),
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(64),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12.0, left: 16.0, right: 16.0),
              child: Container(
                height: 52,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isDarkMode ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.08),
                  ),
                ),
                child: TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6C63FF), Color(0xFFE94057)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6C63FF).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: isDarkMode ? Colors.white54 : Colors.black54,
                  labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 13),
                  unselectedLabelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 12),
                  tabs: const [
                    Tab(text: 'Record'),
                    Tab(text: 'Memories'),
                    Tab(text: 'Music'),
                    Tab(text: 'Visuals Arts'),
                    Tab(text: 'Settings'),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: const TabBarView(
          children: [
            RecordTab(),
            MemoriesTab(),
            MusicTab(),
            ArtGalleryTab(),
            SettingsTab(),
          ],
        ),
      ),
    );
  }
}

// ==========================================================
// TAB 1: RECORD
// ==========================================================
class RecordTab extends ConsumerStatefulWidget {
  const RecordTab({super.key});

  @override
  ConsumerState<RecordTab> createState() => _RecordTabState();
}

class _RecordTabState extends ConsumerState<RecordTab> {
  final _audioRecorder = AudioRecorder();
  bool _isRecording = false;
  bool _isPaused = false;
  int _seconds = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _audioRecorder.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    if (await _audioRecorder.hasPermission()) {
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/memory_${DateTime.now().millisecondsSinceEpoch}.m4a';

      await _audioRecorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: filePath);

      setState(() {
        _isRecording = true;
        _isPaused = false;
        _seconds = 0;
      });

      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!_isPaused) {
          setState(() => _seconds++);
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Microphone active. Ready to record.',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.white,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _pauseRecording() async {
    await _audioRecorder.pause();
    setState(() => _isPaused = true);
  }

  Future<void> _resumeRecording() async {
    await _audioRecorder.resume();
    setState(() => _isPaused = false);
  }

  Future<void> _stopRecording() async {
    _timer?.cancel();
    final path = await _audioRecorder.stop();

    setState(() {
      _isRecording = false;
      _isPaused = false;
    });

    if (path != null) {
      final minutes = (_seconds ~/ 60).toString().padLeft(2, '0');
      final secs = (_seconds % 60).toString().padLeft(2, '0');
      final durationStr = "$minutes:$secs";
      
      final now = DateTime.now();
      final dateStr = "${now.day}/${now.month}/${now.year}";

      final newMemory = VoiceMemory(path: path, date: dateStr, duration: durationStr);
      ref.read(memoriesProvider.notifier).update((state) => [...state, newMemory]);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Memory saved! Visual Arts & Music vibes updated.', style: TextStyle(color: Colors.black)),
            backgroundColor: Colors.white,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = ref.watch(themeProvider) == ThemeMode.dark;
    final textColor = isDarkMode ? Colors.white : Colors.black87;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Capture Your Voice',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: textColor),
          ),
          const SizedBox(height: 12),
          Text(
            _isRecording 
                ? (_isPaused ? 'Recording Paused' : 'Listening & Recording...') 
                : 'Tap microphone to begin your session.',
            style: TextStyle(fontSize: 16, color: textColor.withOpacity(0.6)),
          ),
          const SizedBox(height: 60),

          if (_isRecording) ...[
            Text(
              "0${_seconds ~/ 60}:${(_seconds % 60).toString().padLeft(2, '0')}",
              style: TextStyle(color: textColor, fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),
          ],

          if (!_isRecording)
            GestureDetector(
              onTap: _startRecording,
              child: Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [Color(0xFF6C63FF), Color(0xFFE94057)]),
                  boxShadow: [
                    BoxShadow(color: const Color(0xFF6C63FF).withOpacity(0.4), blurRadius: 30, spreadRadius: 10),
                  ],
                ),
                child: const Icon(Icons.mic_rounded, color: Colors.white, size: 48),
              ),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: _isPaused ? _resumeRecording : _pauseRecording,
                  icon: Icon(_isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded),
                  color: isDarkMode ? Colors.white : Colors.black87,
                  iconSize: 32,
                  style: IconButton.styleFrom(
                    backgroundColor: isDarkMode ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
                    padding: const EdgeInsets.all(16),
                  ),
                ),
                const SizedBox(width: 32),
                IconButton(
                  onPressed: _stopRecording,
                  icon: const Icon(Icons.stop_rounded),
                  color: Colors.white,
                  iconSize: 32,
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFE94057),
                    padding: const EdgeInsets.all(16),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

// ==========================================================
// TAB 2: MEMORIES
// ==========================================================
class MemoriesTab extends ConsumerWidget {
  const MemoriesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memories = ref.watch(memoriesProvider);
    final isDarkMode = ref.watch(themeProvider) == ThemeMode.dark;
    final textColor = isDarkMode ? Colors.white : Colors.black87;

    if (memories.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.mic_off_outlined, size: 64, color: textColor.withOpacity(0.3)),
            const SizedBox(height: 16),
            Text(
              'No Saved Memories Yet',
              style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Record your thoughts in the Record tab to see them here.',
              style: TextStyle(color: textColor.withOpacity(0.5)),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: memories.length,
      itemBuilder: (context, index) {
        final memory = memories[index];
        return SavedMemoryCard(memory: memory);
      },
    );
  }
}

class SavedMemoryCard extends ConsumerStatefulWidget {
  final VoiceMemory memory;

  const SavedMemoryCard({super.key, required this.memory});

  @override
  ConsumerState<SavedMemoryCard> createState() => _SavedMemoryCardState();
}

class _SavedMemoryCardState extends ConsumerState<SavedMemoryCard> {
  @override
  Widget build(BuildContext context) {
    final isDarkMode = ref.watch(themeProvider) == ThemeMode.dark;
    final textColor = isDarkMode ? Colors.white : Colors.black87;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MemoryDetailScreen(memory: widget.memory),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDarkMode ? Colors.white.withOpacity(0.05) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDarkMode ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.06),
          ),
          boxShadow: isDarkMode ? [] : [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: Color(0xFF6C63FF),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.play_arrow_rounded, color: Colors.white),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Voice Memory • ${widget.memory.date}',
                    style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Duration: ${widget.memory.duration}',
                    style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 13),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: textColor.withOpacity(0.3)),
          ],
        ),
      ),
    );
  }
}

// ==========================================================
// TAB 3: MUSIC VIBES
// ==========================================================
class MusicTab extends ConsumerWidget {
  const MusicTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(themeProvider) == ThemeMode.dark;
    final textColor = isDarkMode ? Colors.white : Colors.black87;

    final List<Map<String, String>> aiPlaylists = [
      {'title': 'Calm Lo-Fi Reflection', 'vibe': '😌 Relaxed & Peaceful', 'duration': '15 mins'},
      {'title': 'Productive Deep Focus', 'vibe': '🚀 High Energy', 'duration': '30 mins'},
      {'title': 'Midnight Ambient Rain', 'vibe': '🌧️ Melancholic & Deep', 'duration': '20 mins'},
      {'title': 'Creative Morning Flow', 'vibe': '💡 Inspired', 'duration': '25 mins'},
    ];

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'AI Curated Soundscapes',
          style: TextStyle(color: textColor, fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          'Tailored music vibes matched to your recent voice thoughts.',
          style: TextStyle(color: textColor.withOpacity(0.6), fontSize: 14),
        ),
        const SizedBox(height: 24),
        ...aiPlaylists.map((playlist) {
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDarkMode ? Colors.white.withOpacity(0.05) : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDarkMode ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.06),
              ),
              boxShadow: isDarkMode ? [] : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(colors: [Color(0xFF6C63FF), Color(0xFFE94057)]),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.music_note_rounded, color: Colors.white),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        playlist['title']!,
                        style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${playlist['vibe']} • ${playlist['duration']}',
                        style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 13),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.play_circle_fill_rounded, color: Color(0xFF6C63FF), size: 36),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Playing ${playlist['title']}...'), behavior: SnackBarBehavior.floating),
                    );
                  },
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

// ==========================================================
// TAB 4: VISUAL ARTS
// ==========================================================
class ArtGalleryTab extends ConsumerWidget {
  const ArtGalleryTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(themeProvider) == ThemeMode.dark;
    final textColor = isDarkMode ? Colors.white : Colors.black87;

    final List<Map<String, String>> artPieces = [
      {
        'title': 'Mist Forest Serenity',
        'category': '😌 Calm & Grounded',
        'imageUrl': 'https://images.unsplash.com/photo-1542273917363-3b1817f69a2d?auto=format&fit=crop&w=800&q=80',
      },
      {
        'title': 'Cosmic Starlight Dream',
        'category': '💡 Inspired & Creative',
        'imageUrl': 'https://images.unsplash.com/photo-1534447677768-be436bb09401?auto=format&fit=crop&w=800&q=80',
      },
      {
        'title': 'Golden Sunset Horizon',
        'category': '🚀 Productive Vibe',
        'imageUrl': 'https://images.unsplash.com/photo-1495616811223-4d98c6e9c869?auto=format&fit=crop&w=800&q=80',
      },
      {
        'title': 'Raindrops on Glass',
        'category': '🌧️ Melancholic & Deep',
        'imageUrl': 'https://images.unsplash.com/photo-1519692933481-e162a57d6721?auto=format&fit=crop&w=800&q=80',
      },
    ];

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ArtReelsScreen()),
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 24),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF6C63FF), Color(0xFFE94057)]),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: const Color(0xFF6C63FF).withOpacity(0.4), blurRadius: 15, offset: const Offset(0, 5)),
              ],
            ),
            child: const Row(
              children: [
                Icon(Icons.play_circle_filled_rounded, color: Colors.white, size: 40),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Explore Mood Reels', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      SizedBox(height: 2),
                      Text('Immersive vertical video soundscapes', style: TextStyle(color: Colors.white70, fontSize: 13)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: Colors.white),
              ],
            ),
          ),
        ),

        Text(
          'Mood Visual Arts & Nature',
          style: TextStyle(color: textColor, fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          'Immersive imagery curated to match your emotional headspace.',
          style: TextStyle(color: textColor.withOpacity(0.6), fontSize: 14),
        ),
        const SizedBox(height: 24),

        ...artPieces.map((art) {
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ArtDetailScreen(art: art),
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: isDarkMode ? Colors.white.withOpacity(0.05) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDarkMode ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.06),
                ),
                boxShadow: isDarkMode ? [] : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Hero(
                    tag: art['imageUrl']!,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                      child: Image.network(
                        art['imageUrl']!,
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                art['title']!,
                                style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                art['category']!,
                                style: const TextStyle(color: Color(0xFF6C63FF), fontWeight: FontWeight.w600, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded, color: textColor.withOpacity(0.3)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

// ==========================================================
// TAB 5: SETTINGS (Now a ConsumerWidget using Riverpod)
// ==========================================================
class SettingsTab extends ConsumerWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentThemeMode = ref.watch(themeProvider);
    final isDarkMode = currentThemeMode == ThemeMode.dark;
    
    // Watch the network request state
    final profileState = ref.watch(userProfileProvider);

    return profileState.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
      ),
      
      error: (error, stackTrace) => Center(
        child: Text('Failed to load profile', style: TextStyle(color: isDarkMode ? Colors.white : Colors.black)),
      ),
      
      data: (profileData) {
        final name = profileData?['first_name'] ?? 'User';
        final email = profileData?['email'] ?? 'No email provided';

        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDarkMode ? Colors.white.withOpacity(0.05) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDarkMode ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
                ),
              ),
              child: GestureDetector(
                onTap: () async {
                  // Wait for the user to return from the Profile screen
                  await Navigator.push(
                    context, 
                    MaterialPageRoute(builder: (context) => const ProfileScreen()),
                  );
                  // Invalidate to fetch fresh data in case the user edited their profile
                  ref.invalidate(userProfileProvider);
                },
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(colors: [Color(0xFF6C63FF), Color(0xFFE94057)]),
                      ),
                      child: Center(
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : 'U',
                          style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: TextStyle(
                              color: isDarkMode ? Colors.white : Colors.black87,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            email,
                            style: TextStyle(
                              color: isDarkMode ? Colors.white54 : Colors.black54,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 32),
            Text(
              'Preferences',
              style: TextStyle(
                color: isDarkMode ? Colors.white70 : Colors.black54,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            _buildSettingTile(
              isDarkMode: isDarkMode,
              icon: Icons.dark_mode_outlined,
              title: 'Dark Aesthetics',
              trailing: Switch(
                value: isDarkMode,
                activeColor: const Color(0xFF6C63FF),
                onChanged: (val) {
                  ref.read(themeProvider.notifier).toggleTheme(val);
                },
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Session',
              style: TextStyle(
                color: isDarkMode ? Colors.white70 : Colors.black54,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: isDarkMode ? Colors.white.withOpacity(0.03) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDarkMode ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.05),
                ),
              ),
              child: ListTile(
                leading: const Icon(Icons.logout_rounded, color: Color(0xFFE94057)),
                title: Text('Log Out', style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87, fontWeight: FontWeight.bold)),
                onTap: () async {
                  final authService = AuthService();

                  await authService.logout();

                  if(context.mounted){
                    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context)=>DashboardPreviewScreen()), (route)=>false);
                  }
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSettingTile({
    required bool isDarkMode,
    required IconData icon,
    required String title,
    required Widget trailing,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.white.withOpacity(0.03) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDarkMode ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.05),
        ),
      ),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF6C63FF)),
        title: Text(title, style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87)),
        trailing: trailing,
      ),
    );
  }
}