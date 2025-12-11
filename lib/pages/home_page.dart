import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'levels_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  CameraController? _controller;
  Future<void>? _initializeControllerFuture;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.isNotEmpty) {
      _controller = CameraController(cameras.first, ResolutionPreset.medium);
      _initializeControllerFuture = _controller!.initialize();
      setState(() {});
    }
  }

  @override
  void dispose() {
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
          onPressed: () => print('About page'),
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
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Column(
                    children: [
                      Text(
                        'Live Camera',
                        style: TextStyle(fontSize: screenWidth * 0.015),
                      ),
                      Container(
                        width: cameraWidth,
                        height: cameraHeight,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.green[800]!, width: 5),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: _controller != null
                            ? FutureBuilder<void>(
                                future: _initializeControllerFuture,
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState == ConnectionState.done) {
                                    return ClipRRect(
                                      borderRadius: BorderRadius.circular(9),
                                      child: Transform.scale(
                                        scaleX: -1,
                                        child: CameraPreview(_controller!),
                                      ),
                                    );
                                  } else {
                                    return const Center(child: CircularProgressIndicator());
                                  }
                                },
                              )
                            : Container(
                                color: Colors.black,
                                child: Icon(Icons.camera_alt, color: Colors.white, size: screenWidth * 0.04),
                              ),
                      ),
                    ],
                  ),
                  SizedBox(width: screenWidth * 0.05),
                  Column(
                    children: [
                      Text(
                        'What the Computer Sees',
                        style: TextStyle(fontSize: screenWidth * 0.015),
                      ),
                      Container(
                        width: cameraWidth,
                        height: cameraHeight,
                        decoration: BoxDecoration(
                          color: Colors.black,
                          border: Border.all(color: Colors.green[800]!, width: 5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.camera_alt, color: Colors.white, size: screenWidth * 0.04),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: screenHeight * 0.05),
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
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const LevelsPage())),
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