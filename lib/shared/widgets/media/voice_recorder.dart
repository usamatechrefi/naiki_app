import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/constants/text_styles.dart';

class VoiceRecorderComponent extends StatefulWidget {
  final Function(String path) onRecordingComplete;
  final VoidCallback onDelete;
  final String? existingVoicePath;

  const VoiceRecorderComponent({
    Key? key,
    required this.onRecordingComplete,
    required this.onDelete,
    this.existingVoicePath,
  }) : super(key: key);

  @override
  State<VoiceRecorderComponent> createState() => _VoiceRecorderComponentState();
}

class _VoiceRecorderComponentState extends State<VoiceRecorderComponent> with TickerProviderStateMixin {
  late final AudioRecorder _audioRecorder;
  late final AudioPlayer _audioPlayer;

  bool _isRecording = false;
  bool _isPlaying = false;

  Duration _recordDuration = Duration.zero;
  Duration _totalDuration = Duration.zero;
  Duration _playbackPosition = Duration.zero;

  Timer? _timer;

  // For wave animation
  late AnimationController _waveController;
  StreamSubscription? _playerCompleteSubscription;
  StreamSubscription? _playerPositionSubscription;
  StreamSubscription? _playerDurationSubscription;

  @override
  void initState() {
    super.initState();
    _audioRecorder = AudioRecorder();
    _audioPlayer = AudioPlayer();

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();

    _setupAudioPlayerListeners();

    // If there is an existing file, try to get its duration
    if (widget.existingVoicePath != null) {
      _initializeExistingFile(widget.existingVoicePath!);
    }
  }

  @override
  void didUpdateWidget(VoiceRecorderComponent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.existingVoicePath != oldWidget.existingVoicePath) {
      if (widget.existingVoicePath == null) {
        _resetState();
      } else {
        _initializeExistingFile(widget.existingVoicePath!);
      }
    }
  }

  void _setupAudioPlayerListeners() {
    _playerCompleteSubscription = _audioPlayer.onPlayerComplete.listen((event) {
      setState(() {
        _isPlaying = false;
        _playbackPosition = Duration.zero;
      });
    });

    _playerPositionSubscription = _audioPlayer.onPositionChanged.listen((position) {
      setState(() {
        _playbackPosition = position;
      });
    });

    _playerDurationSubscription = _audioPlayer.onDurationChanged.listen((duration) {
      setState(() {
        _totalDuration = duration;
      });
    });
  }

  Future<void> _initializeExistingFile(String path) async {
    try {
      await _audioPlayer.setSource(DeviceFileSource(path));
      final duration = await _audioPlayer.getDuration();
      if (duration != null) {
        setState(() {
          _totalDuration = duration;
        });
      }
    } catch (e) {
      debugPrint('Error initializing audio file: $e');
    }
  }

  void _resetState() {
    _audioPlayer.stop();
    _audioPlayer.release(); // Fully release resources and clear source
    setState(() {
      _recordDuration = Duration.zero;
      _totalDuration = Duration.zero;
      _playbackPosition = Duration.zero;
      _isPlaying = false;
      _isRecording = false;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _waveController.dispose();
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    _playerCompleteSubscription?.cancel();
    _playerPositionSubscription?.cancel();
    _playerDurationSubscription?.cancel();
    super.dispose();
  }

  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final directory = await getApplicationDocumentsDirectory();
        final path = '${directory.path}/voice_message_${DateTime.now().millisecondsSinceEpoch}.m4a';

        await _audioRecorder.start(const RecordConfig(), path: path);

        setState(() {
          _isRecording = true;
          _recordDuration = Duration.zero;
        });

        _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
          setState(() {
            _recordDuration = Duration(seconds: timer.tick);
          });
        });
      } else {
        _showPermissionError();
      }
    } catch (e) {
      debugPrint('Error starting recording: $e');
    }
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _audioRecorder.stop();
      _timer?.cancel();

      setState(() {
        _isRecording = false;
        _totalDuration = _recordDuration; // Set total duration from recording time
      });

      if (path != null) {
        widget.onRecordingComplete(path);
        // Prepare player for the new file
        await _audioPlayer.setSource(DeviceFileSource(path));
      }
    } catch (e) {
      debugPrint('Error stopping recording: $e');
    }
  }

  Future<void> _deleteRecording() async {
    _timer?.cancel();
    _waveController.stop();
    await _audioPlayer.stop();
    await _audioPlayer.release();
    widget.onDelete();
    _resetState();
  }

  Future<void> _togglePlay() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
      setState(() => _isPlaying = false);
    } else {
      if (widget.existingVoicePath != null) {
        await _audioPlayer.play(DeviceFileSource(widget.existingVoicePath!));
        setState(() => _isPlaying = true);
      }
    }
  }

  Future<void> _seekTo(double value) async {
    final position = Duration(milliseconds: (value * _totalDuration.inMilliseconds).toInt());
    await _audioPlayer.seek(position);
  }

  void _showPermissionError() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Microphone permission is required to record voice messages.'),
        backgroundColor: AppColors.error,
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    final hasRecording = widget.existingVoicePath != null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: hasRecording
              ? AppColors.success.withAlpha(128)
              : _isRecording
              ? AppColors.error.withAlpha(128)
              : AppColors.backgroundDarkLeaf,
          width: 1.0,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Keep column compact
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_isRecording)
            _buildRecordingState()
          else if (hasRecording)
            _buildPlaybackState()
          else
             _buildIdleState(),
        ],
      ),
    );
  }

  Widget _buildIdleState() {
    return InkWell(
      onTap: _startRecording,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.backgroundDarkLeaf.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.mic_none_rounded, color: AppColors.backgroundDarkLeaf, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Voice Message (Optional)',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    'Tap to explain your situation',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.add_circle_outline, color: AppColors.backgroundDarkLeaf, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildRecordingState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          // Pulsing/Wave animation
          Container(
            padding: const EdgeInsets.all(AppDimensions.paddingSM),
            decoration: BoxDecoration(
              color: AppColors.error.withAlpha(26), // 0.1 opacity
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.mic, color: AppColors.error),
          ),
          const SizedBox(width: AppDimensions.marginMD),

          // Timer
          Text(
            _formatDuration(_recordDuration),
            style: AppTextStyles.titleMedium.copyWith(
              color: AppColors.error,
              fontFamily: 'Courier', // Monospace for timer
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(width: AppDimensions.marginMD),

          // Waveform visualization (simulated)
          Expanded(
            child: SizedBox(
              height: 30,
              child: AnimatedBuilder(
                animation: _waveController,
                builder: (context, child) {
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      // Calculate how many bars can fit (3px width + 4px spacing)
                      int barCount = (constraints.maxWidth / 7).floor();
                      // Constrain bar count between 3 and 15 for aesthetics
                      barCount = barCount.clamp(3, 15);
                      
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(barCount, (index) {
                          // Create a wave effect
                          final value = sin((_waveController.value * 2 * pi) + (index * 0.5));
                          final height = 10 + (value.abs() * 15);
                          return Container(
                            width: 3,
                            height: height,
                            decoration: BoxDecoration(
                            color: AppColors.error.withAlpha(153), // 0.6 opacity
                              borderRadius: BorderRadius.circular(1.5),
                            ),
                          );
                        }),
                      );
                    },
                  );
                },
              ),
            ),
          ),

          const SizedBox(width: AppDimensions.marginMD),

          // Stop Button
          IconButton(
            onPressed: _stopRecording,
            icon: const Icon(Icons.stop_circle_outlined, color: AppColors.error, size: 36),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaybackState() {
    // Calculate progress
    final totalMilliseconds = _totalDuration.inMilliseconds;
    final currentMilliseconds = _playbackPosition.inMilliseconds;
    final progress = totalMilliseconds > 0 ? (currentMilliseconds / totalMilliseconds).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          IconButton(
            onPressed: _togglePlay,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: Icon(
              _isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_filled_rounded,
              color: AppColors.backgroundDarkLeaf,
              size: 36,
            ),
          ),
          const SizedBox(width: AppDimensions.marginSM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                    trackHeight: 4,
                    activeTrackColor: AppColors.backgroundDarkLeaf,
                    inactiveTrackColor: AppColors.textTertiary.withAlpha(51), // 0.2 opacity
                    thumbColor: AppColors.backgroundDarkLeaf,
                  ),
                  child: Slider(
                    value: progress,
                    onChanged: (v) {
                      _seekTo(v);
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_formatDuration(_playbackPosition), style: AppTextStyles.labelSmall),
                      Text(_formatDuration(_totalDuration), style: AppTextStyles.labelSmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _deleteRecording,
            icon: const Icon(Icons.delete_outline, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
