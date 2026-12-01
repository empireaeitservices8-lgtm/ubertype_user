import 'package:zipo_user/providers/view_model.dart';

class SafetyToolkitViewModel extends ViewModel {
  bool _isRecordingAudio = false;
  bool get isRecordingAudio => _isRecordingAudio;

  bool _isSharingLive = false;
  bool get isSharingLive => _isSharingLive;

  void toggleAudioRecording() {
    _isRecordingAudio = !_isRecordingAudio;
    notifyListeners();
  }

  void toggleLiveShare() {
    _isSharingLive = !_isSharingLive;
    notifyListeners();
  }
}
