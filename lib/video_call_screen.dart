import 'package:flutter/material.dart';

class VideoCallScreen extends StatefulWidget {
  const VideoCallScreen({Key? key}) : super(key: key);

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  bool _isCameraOn = true;
  bool _isMicOn = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Main video
          Container(
            color: Colors.black,
            child: const Center(
              child: Icon(Icons.videocam, color: Colors.white, size: 80),
            ),
          ),
          // Small video
          Positioned(
            bottom: 20,
            right: 20,
            child: Container(
              width: 80,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(Icons.person, color: Colors.white, size: 40),
            ),
          ),
          // Controls
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FloatingActionButton(
                    backgroundColor: _isCameraOn ? Colors.grey[700] : Colors.red,
                    onPressed: () => setState(() => _isCameraOn = !_isCameraOn),
                    child: Icon(_isCameraOn ? Icons.videocam : Icons.videocam_off, color: Colors.white),
                  ),
                  const SizedBox(width: 20),
                  FloatingActionButton(
                    backgroundColor: Colors.red,
                    onPressed: () => Navigator.pop(context),
                    child: const Icon(Icons.call_end, color: Colors.white),
                  ),
                  const SizedBox(width: 20),
                  FloatingActionButton(
                    backgroundColor: _isMicOn ? Colors.grey[700] : Colors.red,
                    onPressed: () => setState(() => _isMicOn = !_isMicOn),
                    child: Icon(_isMicOn ? Icons.mic : Icons.mic_off, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
