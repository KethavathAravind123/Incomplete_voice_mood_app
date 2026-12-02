import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class ArtReelsScreen extends StatefulWidget {
  const ArtReelsScreen({super.key});

  @override
  State<ArtReelsScreen> createState() => _ArtReelsScreenState();
}

class _ArtReelsScreenState extends State<ArtReelsScreen> {
  // Replace these with your local assets (e.g., 'assets/videos/rain.mp4') 
  // and use VideoPlayerController.asset() inside the item if needed.
  final List<String> reelUrls = [
  'https://interactive-examples.mdn.mozilla.net/media/cc0-videos/flower.mp4',
  'https://media.w3.org/2010/05/sintel/trailer.mp4',
  'https://media.w3.org/2010/05/bunny/trailer.mp4',
  'https://media.w3.org/2010/05/video/movie_300.mp4',
  'https://interactive-examples.mdn.mozilla.net/media/cc0-videos/flower.mp4',

  'https://media.w3.org/2010/05/sintel/trailer.mp4',

  'https://media.w3.org/2010/05/bunny/trailer.mp4',

  'https://media.w3.org/2010/05/video/movie_300.mp4',

  'https://media.w3.org/2010/05/video/movie_300.webm',
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: PageView.builder(
        scrollDirection: Axis.vertical,
        // Omitting itemCount enables infinite scrolling
        itemBuilder: (context, index) {
          // Modulo math loops the index back to 0 when it reaches the end
          final videoIndex = index % reelUrls.length;
          return ReelPlayerItem(videoUrl: reelUrls[videoIndex]);
        },
      ),
    );
  }
}

class ReelPlayerItem extends StatefulWidget {
  final String videoUrl;

  const ReelPlayerItem({super.key, required this.videoUrl});

  @override
  State<ReelPlayerItem> createState() => _ReelPlayerItemState();
}

class _ReelPlayerItemState extends State<ReelPlayerItem> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;
  bool _isLiked = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));

    _controller.initialize().then((_) {
      setState(() {
        _isInitialized = true;
      });
      _controller.setLooping(true);
      _controller.play();
    }).catchError((error) {
      debugPrint("Video initialization failed: $error");
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePlay() {
    setState(() {
      _controller.value.isPlaying ? _controller.pause() : _controller.play();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _togglePlay,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 1. The Video Player
          _isInitialized
              ? FittedBox(
                  fit: BoxFit.contain,
                  child: SizedBox(
                    width: _controller.value.size.width,
                    height: _controller.value.size.height,
                    child: VideoPlayer(_controller),
                  ),
                )
              : const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),

          // 2. Dark Bottom Gradient (Makes icons & text readable)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 250,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.8),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // 3. Center Pause Icon overlay
          if (_isInitialized && !_controller.value.isPlaying)
            Center(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.4),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  size: 64,
                  color: Colors.white,
                ),
              ),
            ),

          // 4. Right Side Actions (Like, Share)
          Positioned(
            right: 16,
            bottom: 60,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    _isLiked ? Icons.favorite : Icons.favorite_border,
                    color: _isLiked ? const Color(0xFFE94057) : Colors.white,
                    size: 40,
                  ),
                  onPressed: () {
                    setState(() {
                      _isLiked = !_isLiked;
                    });
                  },
                ),
                Text(
                  _isLiked ? '1' : '0',
                  style: const TextStyle(
                    color: Colors.white, 
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                IconButton(
                  icon: const Icon(
                    Icons.share_rounded,
                    color: Colors.white,
                    size: 36,
                  ),
                  onPressed: () {
                    // Share action logic
                  },
                ),
                const Text(
                  'Share',
                  style: TextStyle(
                    color: Colors.white, 
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // 5. Bottom Timeline / Progress Bar
          if (_isInitialized)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: VideoProgressIndicator(
                _controller,
                allowScrubbing: true,
                padding: const EdgeInsets.symmetric(vertical: 8),
                colors: const VideoProgressColors(
                  playedColor: Color(0xFF6C63FF),
                  bufferedColor: Colors.white30,
                  backgroundColor: Colors.white10,
                ),
              ),
            ),
        ],
      ),
    );
  }
}