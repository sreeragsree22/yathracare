import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:yathra_care/core/constants/app_colors.dart';
import 'package:yathra_care/features/demo_videos/data/models/demo_video_model.dart';

class AppVideoLauncher {
  const AppVideoLauncher._();

  static bool isYouTubeUrl(String url) {
    final lower = url.toLowerCase();
    return lower.contains('youtube.com') || lower.contains('youtu.be');
  }

  static bool isVimeoUrl(String url) {
    final lower = url.toLowerCase();
    return lower.contains('vimeo.com');
  }

  static Future<void> playVideo(BuildContext context, DemoVideoModel video) async {
    final rawUrl = video.videoUrl.trim();
    if (rawUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Video URL not available.')),
      );
      return;
    }

    final uri = Uri.tryParse(rawUrl);
    if (uri == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid video URL.')),
      );
      return;
    }

    // 1. YouTube handling
    if (isYouTubeUrl(rawUrl)) {
      debugPrint('▶️ [AppVideoLauncher] Launching YouTube video: $rawUrl');
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        await launchUrl(uri);
      }
      return;
    }

    // 2. Vimeo handling
    if (isVimeoUrl(rawUrl)) {
      debugPrint('▶️ [AppVideoLauncher] Launching Vimeo video: $rawUrl');
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        await launchUrl(uri);
      }
      return;
    }

    // 3. MP4 / Direct stream -> In-App Video Player modal
    debugPrint('▶️ [AppVideoLauncher] Opening In-App Video Player for MP4: $rawUrl');
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => VideoPlayerModal(video: video),
    );
  }
}

class VideoPlayerModal extends StatefulWidget {
  final DemoVideoModel video;

  const VideoPlayerModal({super.key, required this.video});

  @override
  State<VideoPlayerModal> createState() => _VideoPlayerModalState();
}

class _VideoPlayerModalState extends State<VideoPlayerModal> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _hasError = false;
  String _errorMessage = '';
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  void _initController() {
    _controller?.removeListener(_onControllerUpdate);
    _controller?.dispose();

    setState(() {
      _isInitialized = false;
      _hasError = false;
      _errorMessage = '';
    });

    final uri = Uri.tryParse(widget.video.videoUrl.trim());
    if (uri == null) {
      setState(() {
        _hasError = true;
        _errorMessage = 'Invalid URL format';
      });
      return;
    }

    _controller = VideoPlayerController.networkUrl(uri)
      ..addListener(_onControllerUpdate);

    _controller!.initialize().then((_) {
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
        _controller!.play();
      }
    }).catchError((err) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = err.toString();
        });
      }
    });
  }

  void _onControllerUpdate() {
    if (mounted) {
      setState(() {});
    }
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    // Explicit lifecycle management & disposal to prevent memory leaks
    _controller?.removeListener(_onControllerUpdate);
    _controller?.pause();
    _controller?.dispose();
    _controller = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final size = MediaQuery.of(context).size;

    return Container(
      constraints: BoxConstraints(maxHeight: size.height * 0.85),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(50),
            blurRadius: 16.0,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Drag Handle & Close
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
              child: Row(
                children: [
                  Container(
                    width: 36.0,
                    height: 4.0,
                    decoration: BoxDecoration(
                      color: cs.outlineVariant,
                      borderRadius: BorderRadius.circular(2.0),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: cs.onSurface),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Video Player Container
            Container(
              width: double.infinity,
              color: Colors.black,
              child: AspectRatio(
                aspectRatio: _isInitialized && _controller!.value.aspectRatio > 0
                    ? _controller!.value.aspectRatio
                    : 16 / 9,
                child: _buildVideoContent(cs),
              ),
            ),

            // Video Metadata (Title, Description, Duration)
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            widget.video.title,
                            style: TextStyle(
                              fontSize: 16.0,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                        if (widget.video.durationText.isNotEmpty) ...[
                          const SizedBox(width: 8.0),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8.0, vertical: 4.0),
                            decoration: BoxDecoration(
                              color: cs.primaryContainer,
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.access_time_rounded,
                                    size: 13.0, color: cs.primary),
                                const SizedBox(width: 4.0),
                                Text(
                                  widget.video.durationText,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: cs.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (widget.video.description.isNotEmpty) ...[
                      const SizedBox(height: 8.0),
                      Text(
                        widget.video.description,
                        style: TextStyle(
                          fontSize: 13.0,
                          color: cs.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12.0),
                    // External Launch Fallback Button
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: cs.outline, width: 0.8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                      ),
                      onPressed: () async {
                        final uri = Uri.tryParse(widget.video.videoUrl);
                        if (uri != null) {
                          await launchUrl(uri,
                              mode: LaunchMode.externalApplication);
                        }
                      },
                      icon: const Icon(Icons.open_in_new_rounded, size: 16.0),
                      label: const Text('Open Video Externally'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoContent(ColorScheme cs) {
    if (_hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded,
                  color: Colors.redAccent, size: 40.0),
              const SizedBox(height: 8.0),
              const Text(
                'Unable to play video',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4.0),
              Text(
                _errorMessage.contains('init()') ||
                        _errorMessage.contains('MissingPluginException')
                    ? 'Native player plugin requires a full app restart (stop app and re-run flutter run).'
                    : (_errorMessage.isNotEmpty
                        ? _errorMessage
                        : 'Playback error occurred'),
                style: const TextStyle(color: Colors.white70, fontSize: 11.0),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _initController,
                    icon: const Icon(Icons.refresh_rounded, size: 18.0),
                    label: const Text('Retry'),
                  ),
                  const SizedBox(width: 8.0),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white54),
                    ),
                    onPressed: () async {
                      final uri = Uri.tryParse(widget.video.videoUrl);
                      if (uri != null) {
                        await launchUrl(uri,
                            mode: LaunchMode.externalApplication);
                      }
                    },
                    icon: const Icon(Icons.open_in_new_rounded, size: 16.0),
                    label: const Text('Play Externally'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    if (!_isInitialized) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
          strokeWidth: 2.5,
        ),
      );
    }

    final isPlaying = _controller!.value.isPlaying;
    final position = _controller!.value.position;
    final duration = _controller!.value.duration;
    final isCompleted = position >= duration && duration > Duration.zero;

    return GestureDetector(
      onTap: () {
        setState(() {
          _showControls = !_showControls;
        });
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          VideoPlayer(_controller!),

          // Controls Overlay
          if (_showControls || !isPlaying)
            Container(
              color: Colors.black38,
              child: Stack(
                children: [
                  // Play/Pause / Replay Center Button
                  Center(
                    child: IconButton(
                      iconSize: 52.0,
                      icon: Icon(
                        isCompleted
                            ? Icons.replay_rounded
                            : isPlaying
                                ? Icons.pause_circle_filled_rounded
                                : Icons.play_circle_fill_rounded,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        if (isCompleted) {
                          _controller!.seekTo(Duration.zero);
                          _controller!.play();
                        } else if (isPlaying) {
                          _controller!.pause();
                        } else {
                          _controller!.play();
                        }
                      },
                    ),
                  ),

                  // Bottom Controls Bar (Slider + Duration)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12.0, vertical: 6.0),
                      color: Colors.black54,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          VideoProgressIndicator(
                            _controller!,
                            allowScrubbing: true,
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            colors: const VideoProgressColors(
                              playedColor: AppColors.primary,
                              bufferedColor: Colors.white24,
                              backgroundColor: Colors.white10,
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatDuration(position),
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 11.0),
                              ),
                              Text(
                                _formatDuration(duration),
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 11.0),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
