import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:video_player/video_player.dart';

class GamePage extends StatefulWidget {
  final int level;
  const GamePage({super.key, required this.level});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  VideoPlayerController? _videoController;
  CameraController? _cameraController;
  Future<void>? _initializeVideoFuture;
  Future<void>? _initializeCameraFuture;
  int failCounter = 0;
  Timer? _timer;
  int _timeLeft = 15;

  final Map<int, String> levelVideos = {
    1: 'assets/videos/level1.mp4',
    2: 'assets/videos/level2.mp4',
    3: 'assets/videos/level3.mp4',
    4: 'assets/videos/level4.mp4',
  };

  @override
  void initState() {
    super.initState();
    _initializeVideo();
    _initializeCamera();
  }

  Future<void> _initializeVideo() async {
    final videoPath = levelVideos[widget.level];
    if (videoPath != null) {
      _videoController = VideoPlayerController.asset(videoPath);
      _initializeVideoFuture = _videoController!.initialize();
      setState(() {});
    }
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.isNotEmpty) {
      _cameraController = CameraController(cameras.first, ResolutionPreset.medium);
      _initializeCameraFuture = _cameraController!.initialize();
      setState(() {});
    }
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _timeLeft = 15);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() => _timeLeft--);
      } else {
        timer.cancel();
        _videoController?.pause();
        setState(() => _timeLeft = 15);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _videoController?.dispose();
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final videoWidth = screenWidth * 0.4;
    final videoHeight = videoWidth * 0.67;

    return Scaffold(
      backgroundColor: Colors.lightGreen[100],
      appBar: AppBar(
        toolbarHeight: 80,
        title: Text(
          'PokerPlays - Level ${widget.level}',
          style: TextStyle(
            fontSize: screenWidth * 0.035,
            fontWeight: FontWeight.bold,
            fontStyle: FontStyle.italic,
            color: Colors.green[800],
            letterSpacing: 2,
          ),
        ),
        backgroundColor: Colors.lightGreen[300],
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: videoWidth,
                child: Center(
                  child: Container(
                    padding: EdgeInsets.all(screenWidth * 0.02),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.green[300]!, width: 2),
                    ),
                    child: Text(
                      'Fail Counter: $failCounter',
                      style: TextStyle(
                        fontSize: screenWidth * 0.025,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[800],
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: screenWidth * 0.05),
              SizedBox(
                width: videoWidth,
                child: Center(
                  child: Container(
                    padding: EdgeInsets.all(screenWidth * 0.02),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.orange[300]!, width: 2),
                    ),
                    child: Text(
                      'Timer: $_timeLeft s',
                      style: TextStyle(
                        fontSize: screenWidth * 0.025,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange[800],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Text(
                      'Tutorial Video',
                      style: TextStyle(fontSize: screenWidth * 0.015),
                    ),
                    Container(
                      width: videoWidth,
                      height: videoHeight,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.green[800]!, width: 5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: _videoController != null
                          ? FutureBuilder<void>(
                              future: _initializeVideoFuture,
                              builder: (context, snapshot) {
                                if (snapshot.connectionState == ConnectionState.done) {
                                  return ClipRRect(
                                    borderRadius: BorderRadius.circular(9),
                                    child: VideoPlayer(_videoController!),
                                  );
                                } else {
                                  return const Center(child: CircularProgressIndicator());
                                }
                              },
                            )
                          : Container(
                              color: Colors.black,
                              child: Center(
                                child: Icon(Icons.play_circle, color: Colors.white, size: screenWidth * 0.04),
                              ),
                            ),
                    ),
                  ],
                ),
                SizedBox(width: screenWidth * 0.05),
                Column(
                  children: [
                    Text(
                      'Your Camera',
                      style: TextStyle(fontSize: screenWidth * 0.015),
                    ),
                    Container(
                      width: videoWidth,
                      height: videoHeight,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.green[800]!, width: 5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: _cameraController != null
                          ? FutureBuilder<void>(
                              future: _initializeCameraFuture,
                              builder: (context, snapshot) {
                                if (snapshot.connectionState == ConnectionState.done) {
                                  return ClipRRect(
                                    borderRadius: BorderRadius.circular(9),
                                    child: Transform.scale(
                                      scaleX: -1,
                                      child: CameraPreview(_cameraController!),
                                    ),
                                  );
                                } else {
                                  return const Center(child: CircularProgressIndicator());
                                }
                              },
                            )
                          : Container(
                              color: Colors.black,
                              child: Center(
                                child: Icon(Icons.camera_alt, color: Colors.white, size: screenWidth * 0.04),
                              ),
                            ),
                    ),
                  ],
                ),
              ],
            ),
          FilledButton(
            onPressed: () {
              if (_videoController?.value.isPlaying == true) {
                _videoController?.pause();
                _timer?.cancel();
              } else {
                _videoController?.play();
                _startTimer();
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: Colors.green[800],
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.06,
                vertical: screenWidth * 0.02,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            child: Text(
              _timer?.isActive == true ? 'Video is Playing' : 'Start Video',
              style: TextStyle(
                fontSize: screenWidth * 0.025,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}