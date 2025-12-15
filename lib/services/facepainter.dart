import 'package:flutter/material.dart';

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