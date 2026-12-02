import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';

enum RecordState { idle, recording, completed }

class RecordNotifier extends StateNotifier<RecordState> {
  RecordNotifier() : super(RecordState.idle);

  final _audioRecorder = AudioRecorder();
  String? lastRecordedPath;
  
  // New: Timer tracking
  Timer? _timer;
  int recordDuration = 0;

  Future<void> startRecording() async {
    if (await _audioRecorder.hasPermission()) {
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/memory_${DateTime.now().millisecondsSinceEpoch}.m4a';
      
      await _audioRecorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc), 
        path: filePath,
      );
      
      lastRecordedPath = filePath;
      recordDuration = 0;
      state = RecordState.recording;
      
      // Start counting up the seconds
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        recordDuration++;
      });
    }
  }

  Future<void> stopRecording() async {
    _timer?.cancel();
    final path = await _audioRecorder.stop();
    
    if (path != null) {
      lastRecordedPath = path;
    }
    
    state = RecordState.completed;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioRecorder.dispose();
    super.dispose();
  }
}

final recordProvider = StateNotifierProvider<RecordNotifier, RecordState>((ref) {
  return RecordNotifier();
});