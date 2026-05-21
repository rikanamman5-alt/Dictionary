import 'package:audioplayers/audioplayers.dart';

class AudioService {
  static final AudioService instance = AudioService._();
  AudioService._();

  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;

  bool get isPlaying => _isPlaying;

  Future<void> playFromUrl(String url) async {
    if (url.isEmpty) return;

    try {
      await _player.stop();
      _isPlaying = true;
      await _player.play(UrlSource(url));
      _player.onPlayerComplete.listen((_) {
        _isPlaying = false;
      });
    } catch (e) {
      _isPlaying = false;
    }
  }

  Future<void> stop() async {
    try {
      await _player.stop();
      _isPlaying = false;
    } catch (e) {
      _isPlaying = false;
    }
  }

  void dispose() {
    _player.dispose();
  }
}