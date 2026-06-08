import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:video_player/video_player.dart';
import '../services/fer_service.dart'; // Import service

class GamePage extends StatefulWidget {
  final int level;
  const GamePage({super.key, required this.level});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  VideoPlayerController? _videoController;
  CameraController? _cameraController;
  
  // Service & Logic
  final FerService _ferService = FerService();
  StreamSubscription? _ferSubscription;
  Timer? _frameTimer;
  bool _isProcessing = false;
  
  int failCounter = 0;
  Timer? _gameTimer;
  int _timeLeft = 15;
  
  // Face detection data
  List<Map<String, dynamic>> _faces = [];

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
    
    // 1. Ensure Service is Connected
    _ferService.connect();

    // 2. Listen for Emotions
    _ferSubscription = _ferService.emotionStream.listen((data) {
      _isProcessing = false; // Response received, ready for next frame
      
      // Always update face data for real-time display
      _updateFaceData(data);
      
      // ONLY check game rules if video is actually playing
      if (_videoController != null && _videoController!.value.isPlaying) {
        _checkGameRules(data);
      }
    });
  }

  Future<void> _initializeVideo() async {
    final videoPath = levelVideos[widget.level];
    if (videoPath != null) {
      _videoController = VideoPlayerController.asset(videoPath);
      await _videoController!.initialize();
      setState(() {});
    }
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.isNotEmpty) {
      _cameraController = CameraController(cameras.first, ResolutionPreset.medium);
      await _cameraController!.initialize();
      
      // Start sending frames once camera is ready
      _startFrameCapture();
      setState(() {});
    }
  }

  void _startFrameCapture() {
    // Send frames every 200ms (5 FPS) to avoid overloading
    _frameTimer = Timer.periodic(const Duration(milliseconds: 200), (timer) async {
      if (_cameraController != null && 
          _cameraController!.value.isInitialized && 
          !_isProcessing) {
        _captureAndSendFrame();
      }
    });
  }

  Future<void> _captureAndSendFrame() async {
    try {
      _isProcessing = true;
      final image = await _cameraController!.takePicture();
      final bytes = await image.readAsBytes();
      final base64Frame = base64Encode(bytes);
      _ferService.sendFrame(base64Frame);
    } catch (e) {
      _isProcessing = false;
    }
  }

  // Update face data for real-time display
  void _updateFaceData(dynamic data) {
    // Debug
    if (data['type'] == 'result' || data['type'] == 'processed_frame') {
      if (data['faces'] != null) {
        setState(() {
          _faces = List<Map<String, dynamic>>.from(data['faces']);
        });
      }
    }
  }

  // --- CORE GAME LOGIC ---
  void _checkGameRules(dynamic data) {
    if (data['type'] == 'result' || data['type'] == 'processed_frame') {
      String? detectedEmotion;
      
      // Handle Python backend variations
      if (data['faces'] != null && (data['faces'] as List).isNotEmpty) {
        detectedEmotion = data['faces'][0]['emotion'];
      } else if (data['emotion'] != null) {
        detectedEmotion = data['emotion'];
      }

      if (detectedEmotion != null && detectedEmotion != 'None') {
        if (detectedEmotion != 'Neutral') {
          _handleLoss(detectedEmotion);
        }
      }
    }
  }

  void _handleLoss(String emotion) {
    // 1. Pause everything
    _videoController?.pause();
    _gameTimer?.cancel();
    
    // 2. Update State
    setState(() {
      failCounter++;
    });

    // 3. Show Dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("Caught!"),
        content: Text("You showed emotion: $emotion\nYou must keep a Poker Face (Neutral)!\n\nPress Start to continue."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Continue"),
          )
        ],
      ),
    );
  }

  void _startTimer() {
    _gameTimer?.cancel();
    setState(() => _timeLeft = 15);
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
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
    _gameTimer?.cancel();
    _frameTimer?.cancel();
    _ferSubscription?.cancel(); // Important: Stop listening to service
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
        title: Text('PokerPlays - Level ${widget.level}'),
        backgroundColor: Colors.lightGreen[300],
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Scoreboard
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildScoreCard('Fail Counter: $failCounter', Colors.green, screenWidth),
              SizedBox(width: screenWidth * 0.05),
              _buildScoreCard('Timer: $_timeLeft s', Colors.orange, screenWidth),
            ],
          ),
          // Video & Camera Row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Video Player
              Column(
                children: [
                  const Text('Challenge Video'),
                  Container(
                    width: videoWidth,
                    height: videoHeight,
                    decoration: BoxDecoration(border: Border.all(color: Colors.green[800]!, width: 5)),
                    child: _videoController != null && _videoController!.value.isInitialized
                        ? AspectRatio(
                            aspectRatio: _videoController!.value.aspectRatio,
                            child: VideoPlayer(_videoController!),
                          )
                        : const Center(child: CircularProgressIndicator()),
                  ),
                ],
              ),
              SizedBox(width: screenWidth * 0.05),
              // Live Camera Feedback
              Column(
                children: [
                  const Text('Live Emotion Check'),
                  Container(
                    width: videoWidth,
                    height: videoHeight,
                    decoration: BoxDecoration(border: Border.all(color: Colors.green[800]!, width: 5)),
                    child: _cameraController != null && _cameraController!.value.isInitialized
                        ? Stack(
                            children: [
                              CameraPreview(_cameraController!),
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: FacePainter(
                                    faces: _faces,
                                    isMirrored: true
                                    ),
                                ),
                              ),
                            ],
                          )
                        : const Center(child: Icon(Icons.camera_alt)),
                  ),
                ],
              ),
            ],
          ),
          // Control Button
          FilledButton(
            onPressed: () {
              if (_videoController?.value.isPlaying == true) {
                _videoController?.pause();
                _gameTimer?.cancel();
              } else {
                _videoController?.seekTo(Duration.zero);
                _videoController?.play();
                _startTimer();
              }
              setState(() {});
            },
            child: Text(_videoController?.value.isPlaying == true ? 'Pause' : 'Start'),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreCard(String text, MaterialColor color, double screenWidth) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.02),
      decoration: BoxDecoration(
        color: color[50],
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color[300]!, width: 2),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: screenWidth * 0.025,
          fontWeight: FontWeight.bold,
          color: color[800],
        ),
      ),
    );
  }
}

class FacePainter extends CustomPainter {
  final List<dynamic> faces;
  final bool isMirrored;
  FacePainter({required this.faces, this.isMirrored = true});

  @override
  void paint(Canvas canvas, Size size) {
    if (faces.isEmpty) return;

    final paint = Paint()
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    for (var face in faces) {
      final emotion = face['emotion'];
      
      // Handle different possible bbox formats
      List<double>? bbox;
      if (face['bbox'] != null) {
        bbox = List<double>.from(face['bbox']);
      } else if (face['box'] != null) {
        bbox = List<double>.from(face['box']);
      }
      
      if (bbox != null && bbox.length >= 4) {
        // Choose color based on emotion
        paint.color = emotion == 'Neutral' ? Colors.green : Colors.red;
        
        double x = bbox[0] * size.width;
        double y = bbox[1] * size.height;
        double w = bbox[2] * size.width;
        double h = bbox[3] * size.height;

        if (isMirrored) x = size.width - x - w;
        
        final rect = Rect.fromLTWH(x,y,w,h);
        canvas.drawRect(rect, paint);
        
        // Draw emotion label
        if (emotion != null) {
          final textSpan = TextSpan(
            text: emotion,
            style: TextStyle(
              color: paint.color,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              backgroundColor: Colors.black45,
            ),
          );
          final textPainter = TextPainter(
            text: textSpan,
            textDirection: TextDirection.ltr,
          );
          textPainter.layout();
          textPainter.paint(canvas, Offset(rect.left, rect.top - 20));
        }
      } else {
        print("No valid bbox found for face"); // Debug
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}