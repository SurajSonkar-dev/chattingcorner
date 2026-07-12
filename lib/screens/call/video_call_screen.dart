import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../services/call_service.dart';
import '../../utils/colors.dart';

// Assuming global call service instance is available or handled via service locator/provider
// For this implementation, we'll use a local mock or placeholder if not provided.
// Based on user snippet, there is a `_call` object used.

class VideoCallScreen extends StatefulWidget {
  final String channelId;
  final String token;

  const VideoCallScreen({
    super.key,
    required this.channelId,
    required this.token,
  });

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  int? _remoteUid;
  bool _localUserJoined = false;
  bool _screenSharing = false;
  late RtcEngine _engine;
  
  // Placeholder for the call service mentioned in user snippet
  // In a real app, this might come from a provider or global instance
  final CallService _call = CallService(); 

  @override
  void initState() {
    super.initState();
    initAgora();
  }

  Future<void> initAgora() async {
    // Request permissions
    await [Permission.microphone, Permission.camera].request();

    // Initialize the engine (using global instance if CallService manages it)
    // For consistency with user's logic, we use the engine from service if available
    _engine = createAgoraRtcEngine();
    await _engine.initialize(const RtcEngineContext(
      appId: "YOUR_AGORA_APP_ID", // Replace with your App ID
    ));
    
    // Assign engine to service
    _call.engine = _engine;

    _engine.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
          debugPrint("local user ${connection.localUid} joined");
          setState(() {
            _localUserJoined = true;
          });
        },
        onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
          debugPrint("remote user $remoteUid joined");
          setState(() {
            _remoteUid = remoteUid;
          });
        },
        onUserOffline: (RtcConnection connection, int remoteUid,
            UserOfflineReasonType reason) {
          debugPrint("remote user $remoteUid left channel");
          setState(() {
            _remoteUid = null;
          });
        },
      ),
    );

    await _engine.enableVideo();
    await _engine.startPreview();

    await _engine.joinChannel(
      token: widget.token,
      channelId: widget.channelId,
      uid: 0,
      options: const ChannelMediaOptions(),
    );
  }

  void _toggleScreenShare() async {
    if (_screenSharing) {
      await _call.stopScreenShare();
    } else {
      // User ko choice do: kya share karna hai
      final choice = await showModalBottomSheet<String>(
        context: context,
        builder: (_) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Kya share karna hai?',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              ListTile(
                leading: const Icon(Icons.smartphone),
                title: const Text('Poori screen share karo'),
                subtitle: const Text('Aapki puri screen dikhegi'),
                onTap: () => Navigator.pop(context, 'full'),
              ),
              ListTile(
                leading: const Icon(Icons.videocam),
                title: const Text('Sirf apna video (camera)'),
                subtitle: const Text('Wapas camera pe aa jao'),
                onTap: () => Navigator.pop(context, 'camera'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );

      if (choice == 'full') {
        await _call.startScreenShare();
      } else {
        return; // camera hi rehne do
      }
    }
    setState(() => _screenSharing = _call.isScreenSharing);
  }

  void _switchCamera() {
    _engine.switchCamera();
  }

  @override
  void dispose() {
    _engine.leaveChannel();
    _engine.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: _remoteVideo(),
          ),
          Align(
            alignment: Alignment.topLeft,
            child: Container(
              margin: const EdgeInsets.only(top: 40, left: 20),
              width: 120,
              height: 180,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white24),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _localUserJoined
                    ? AgoraVideoView(
                        controller: VideoViewController(
                          rtcEngine: _engine,
                          canvas: const VideoCanvas(uid: 0),
                        ),
                      )
                    : const Center(child: CircularProgressIndicator()),
              ),
            ),
          ),
          _toolbar(),
        ],
      ),
    );
  }

  Widget _remoteVideo() {
    if (_remoteUid != null) {
      return AgoraVideoView(
        controller: VideoViewController.remote(
          rtcEngine: _engine,
          canvas: VideoCanvas(uid: _remoteUid),
          connection: RtcConnection(channelId: widget.channelId),
        ),
      );
    } else {
      return const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppColors.accent),
          SizedBox(height: 20),
          Text(
            'Waiting for others to join...',
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      );
    }
  }

  Widget _toolbar() {
    return Container(
      alignment: Alignment.bottomCenter,
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Camera Switch Button
          _btn(Icons.switch_camera, Colors.white24, _switchCamera),
          
          const SizedBox(width: 20),
          
          // Screen Share Button
          _btn(
            _screenSharing ? Icons.stop_screen_share : Icons.screen_share,
            _screenSharing ? AppColors.accent : Colors.white24,
            _toggleScreenShare,
          ),
          
          const SizedBox(width: 20),
          
          // End Call Button
          _btn(Icons.call_end, Colors.redAccent, () => Navigator.pop(context)),
        ],
      ),
    );
  }

  Widget _btn(IconData icon, Color color, VoidCallback onTap) {
    return RawMaterialButton(
      onPressed: onTap,
      shape: const CircleBorder(),
      elevation: 2.0,
      fillColor: color,
      padding: const EdgeInsets.all(12.0),
      child: Icon(icon, color: Colors.white, size: 28.0),
    );
  }
}
