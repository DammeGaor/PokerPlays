import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'dart:convert';
import 'dart:async';
import 'levels_page.dart';
import '../services/fer_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  CameraController? _controller;
  Future<void>? _initializeControllerFuture;
  
  final FerService _ferService = FerService();
  StreamSubscription? _ferSubscription;
  
  List<dynamic> _faces = []; // Store face data here
  Timer? _frameTimer;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
    _ferService.connect();
    _ferSubscription = _ferService.emotionStream.listen((response){
      if (response['type'] == 'processed_frame' && response['emotion'] != null){
        if (mounted){
          setState(() {
            
          });
          _isProcessing = true;
        }
      } else if (response['type'] == 'result'){
        if (mounted){
          setState(() {
            _faces = response['faces'];
          });
          _isProcessing = false;
        }
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _stopFrameCapture();
    } else if (state == AppLifecycleState.resumed) {
      _startFrameCapture();
    }
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.isNotEmpty) {
      final frontCamera = cameras.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      _controller = CameraController(frontCamera, ResolutionPreset.low, enableAudio: false);
      _initializeControllerFuture = _controller!.initialize();
      
      await _initializeControllerFuture;
      _startFrameCapture();
      if (mounted) setState(() {});
    }
  }

  void _startFrameCapture() {
    if (_frameTimer?.isActive == true) return; // Don't start if already running
    //10FPS(100ms) capture loop
    _frameTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (_controller?.value.isInitialized == true && _ferService.isConnected && !_isProcessing && mounted) {
        _captureAndSendFrame();
      }
    });
  }

  void _stopFrameCapture() {
    _frameTimer?.cancel();
    _frameTimer = null;
  }

  Future<void> _captureAndSendFrame() async {
    try {
      _isProcessing = true; //Stop sending new fraes

      final image = await _controller!.takePicture();
      final bytes = await image.readAsBytes();
      final base64Frame = base64Encode(bytes);
      
      _ferService.sendFrame(base64Frame);
    } catch (e) {
      print('Error capturing frame: $e');
      _isProcessing = false;
    }
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Makers of PokerPlays'),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildStudentCard('Carl Ivanne Froyalde', 'BSCS 4A', 'civf2022-4767-90012@bicol-u.edu.ph', 'assets/images/froyalde.png'),
                const SizedBox(height: 16),
                _buildStudentCard('Marc Damme Gaor', 'BSCS 4A', ' mdrg2022-7905-23596@bicol-u.edu.ph', 'assets/images/gaor.png'),
                const SizedBox(height: 16),
                _buildStudentCard('Roshan Pearl Recomendable', 'BSCS 4A', 'rpar2022-2321-61645@bicol-u.edu.ph', 'assets/images/recomendable.png'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStudentCard(String name, String major, String email, [String? imagePath]) {
    return Row(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: Colors.green[300],
          backgroundImage: imagePath != null ? AssetImage(imagePath) : null,
          child: imagePath == null ? Icon(Icons.person, size: 40, color: Colors.white) : null,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text(major, style: TextStyle(color: Colors.grey[600])),
              Text(email, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopFrameCapture();
    _ferSubscription?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final cameraWidth = screenWidth * 0.3;
    final cameraHeight = cameraWidth * 0.67;
    
    return Scaffold(
      backgroundColor: Colors.lightGreen[100],
      appBar: AppBar(
        toolbarHeight: 80,
        leading: IconButton(
          icon: const Icon(Icons.info_outline),
          onPressed: () => _showAboutDialog(context),
          tooltip: 'About',
        ),
        title: Text(
          'PokerPlays',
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
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Column(
              children: [
                Text(
                  'Live Camera',
                  style: TextStyle(fontSize: screenWidth * 0.015, color: Colors.green[700], fontWeight: FontWeight.w500),
                ),
                Container(
                  width: cameraWidth,
                  height: cameraHeight,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.green[800]!, width: 5),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: (_controller != null && _controller!.value.isInitialized)
                      ? Stack(
                        fit: StackFit.expand,
                        children: [
                          // 1. The Camera Feed
                          ClipRRect(
                            borderRadius: BorderRadius.circular(9),
                            child: Transform.scale(
                              scaleX: 1,
                              child: CameraPreview(_controller!),
                            ),
                          ),
                          // 2. The AI Overlay
                          ClipRRect(
                            borderRadius: BorderRadius.circular(9),
                            child: CustomPaint(
                              painter: FacePainter(
                                faces: _faces, 
                                isMirrored: true // Front camera is usually mirrored
                              ),
                            ),
                          ),
                        ],
                      )
                      : Center( // Show a loading indicator while waiting for initialization
                      child: FutureBuilder<void>(
                        future: _initializeControllerFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.done) {
                            // If done, but controller state is still somehow false, show the icon
                            return Icon(Icons.camera_alt, color: Colors.white, size: screenWidth * 0.04);
                          }
                          // While waiting
                          return const CircularProgressIndicator();
                        },
                      ),
                    ),
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.02),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _ferService.isConnected ? Icons.wifi : Icons.wifi_off,
                  color: _ferService.isConnected ? Colors.green : Colors.red,
                  size: 16,
                ),
                SizedBox(width: 8),
                Text(
                  _ferService.isConnected ? 'Connected to Python Websocket' : 'Disconnected',
                  style: TextStyle(
                    fontSize: screenWidth * 0.012,
                    color: _ferService.isConnected ? Colors.green[700] : Colors.red[700],
                  ),
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.03),
            Text(
              'Keep your poker face while the JOKER watches!',
              style: TextStyle(
                fontSize: screenWidth * 0.018,
                color: Colors.green[700],
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: screenHeight * 0.03),
            FilledButton.tonal(
              onPressed: () {
                _stopFrameCapture(); // Stop capturing when leaving page
                Navigator.push(context, MaterialPageRoute(builder: (context) => const LevelsPage())).then((_) {
                  // Resume capturing when returning to this page
                  if (mounted) _startFrameCapture();
                });
              },
              style: FilledButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.08,
                  vertical: screenHeight * 0.02,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.play_arrow,
                    size: screenWidth * 0.025,
                  ),
                  SizedBox(width: screenWidth * 0.01),
                  Text(
                    'Start Playing',
                    style: TextStyle(
                      fontSize: screenWidth * 0.016,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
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
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    for (var face in faces) {
      final emotion = face['emotion'];
      final box = face['box']; // [x, y, w, h] (normalized 0.0-1.0)

      // Choose color based on emotion
      paint.color = emotion == 'Neutral' ? Colors.green : Colors.red;

      // Calculate pixel coordinates
      // NOTE: Because front camera is mirrored, we might need to flip X
      double x = box[0] * size.width;
      double y = box[1] * size.height;
      double w = box[2] * size.width;
      double h = box[3] * size.height;

      if (isMirrored) {
        x = size.width - x - w; // Mirror the X coordinate
      }

      final rect = Rect.fromLTWH(x, y, w, h);
      canvas.drawRect(rect, paint);

      // Draw Text
      final textSpan = TextSpan(
        text: emotion,
        style: TextStyle(
          color: paint.color, 
          fontSize: 16, 
          fontWeight: FontWeight.bold,
          backgroundColor: Colors.black45
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(x, y - 20));
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}