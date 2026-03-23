import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class NetworkClipPlayer extends StatefulWidget {
  final String url;
  const NetworkClipPlayer({super.key, required this.url});

  @override
  State<NetworkClipPlayer> createState() => _NetworkClipPlayerState();
}

class _NetworkClipPlayerState extends State<NetworkClipPlayer> {
  late VideoPlayerController _ctl;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _ctl = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _ctl
        .initialize()
        .then((_) {
          if (!mounted) return;
          setState(() => _ready = true);
        })
        .catchError((_) {
          if (!mounted) return;
          setState(() => _ready = false);
        });
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Center(
        child: Text(
          "กำลังโหลดคลิป...",
          style: TextStyle(color: Colors.white54),
        ),
      );
    }

    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        AspectRatio(
          aspectRatio: _ctl.value.aspectRatio,
          child: VideoPlayer(_ctl),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                color: Colors.white,
                icon: Icon(
                  _ctl.value.isPlaying ? Icons.pause : Icons.play_arrow,
                ),
                onPressed: () {
                  setState(() {
                    _ctl.value.isPlaying ? _ctl.pause() : _ctl.play();
                  });
                },
              ),
              IconButton(
                color: Colors.white,
                icon: const Icon(Icons.replay),
                onPressed: () async {
                  await _ctl.pause();
                  await _ctl.seekTo(Duration.zero);
                  await _ctl.play();
                  setState(() {});
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
