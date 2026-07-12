import 'package:agora_rtc_engine/agora_rtc_engine.dart';

class CallService {
  // Singleton pattern for global access
  static final CallService _instance = CallService._internal();
  factory CallService() => _instance;
  CallService._internal();

  RtcEngine? engine;
  bool _screenSharing = false;
  bool get isScreenSharing => _screenSharing;

  /// Screen share START karo. Android system dialog pop hoga
  /// jahan user "Start now" tap karega (poori screen capture).
  Future<void> startScreenShare() async {
    await engine?.startScreenCapture(
      const ScreenCaptureParameters2(
        captureAudio: true, // screen ka audio bhi share
        captureVideo: true,
        videoParams: ScreenVideoParameters(
          dimensions: VideoDimensions(width: 1280, height: 720),
          frameRate: 15,
          bitrate: 2000,
        ),
      ),
    );
    // Publish: camera band, screen chalu
    await engine?.updateChannelMediaOptions(
      const ChannelMediaOptions(
        publishCameraTrack: false,
        publishScreenCaptureVideo: true,
        publishScreenCaptureAudio: true,
      ),
    );
    _screenSharing = true;
  }

  /// Wapas camera pe aao (screen share band).
  Future<void> stopScreenShare() async {
    await engine?.stopScreenCapture();
    await engine?.updateChannelMediaOptions(
      const ChannelMediaOptions(
        publishCameraTrack: true,
        publishScreenCaptureVideo: false,
        publishScreenCaptureAudio: false,
      ),
    );
    _screenSharing = false;
  }
}
