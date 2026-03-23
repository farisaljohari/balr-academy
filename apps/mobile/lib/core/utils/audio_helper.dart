import 'package:audioplayers/audioplayers.dart';

class AudioHelper {
  // Singleton pattern
  static final AudioHelper _instance = AudioHelper._internal();
  factory AudioHelper() => _instance;
  AudioHelper._internal();

  // Audio players for each countdown sound
  final AudioPlayer _player5 = AudioPlayer();
  final AudioPlayer _player4 = AudioPlayer();
  final AudioPlayer _player3 = AudioPlayer();
  final AudioPlayer _player2 = AudioPlayer();
  final AudioPlayer _player1 = AudioPlayer();
  final AudioPlayer _playerGo = AudioPlayer();
  final AudioPlayer _playerBeep = AudioPlayer();
  final AudioPlayer _playerTenSecLeft = AudioPlayer();

  bool _isInitialized = false;

  /// Initialize and preload all countdown sounds
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Set audio mode to low latency for instant playback
      await _player5.setPlayerMode(PlayerMode.lowLatency);
      await _player4.setPlayerMode(PlayerMode.lowLatency);
      await _player3.setPlayerMode(PlayerMode.lowLatency);
      await _player2.setPlayerMode(PlayerMode.lowLatency);
      await _player1.setPlayerMode(PlayerMode.lowLatency);
      await _playerGo.setPlayerMode(PlayerMode.lowLatency);
      await _playerBeep.setPlayerMode(PlayerMode.lowLatency);
      await _playerTenSecLeft.setPlayerMode(PlayerMode.lowLatency);

      // Preload all sounds
      await _player5.setSource(AssetSource('sounds/5.aiff'));
      await _player4.setSource(AssetSource('sounds/4.aiff'));
      await _player3.setSource(AssetSource('sounds/3.aiff'));
      await _player2.setSource(AssetSource('sounds/2.aiff'));
      await _player1.setSource(AssetSource('sounds/1.aiff'));
      await _playerGo.setSource(AssetSource('sounds/go.aiff'));
      await _playerBeep.setSource(AssetSource('sounds/beep.aiff'));
      await _playerTenSecLeft.setSource(AssetSource('sounds/ten-sec-left.aiff'));

      _isInitialized = true;
    } catch (e) {
      print('Error initializing AudioHelper: $e');
    }
  }

  /// Play "5" countdown sound
  Future<void> playCountdown5() async {
    if (!_isInitialized) await initialize();
    try {
      await _player5.stop();
      await _player5.play(AssetSource('sounds/5.aiff'));
    } catch (e) {
      print('Error playing countdown 5: $e');
    }
  }

  /// Play "4" countdown sound
  Future<void> playCountdown4() async {
    if (!_isInitialized) await initialize();
    try {
      await _player4.stop();
      await _player4.play(AssetSource('sounds/4.aiff'));
    } catch (e) {
      print('Error playing countdown 4: $e');
    }
  }

  /// Play "3" countdown sound
  Future<void> playCountdown3() async {
    if (!_isInitialized) await initialize();
    try {
      await _player3.stop();
      await _player3.play(AssetSource('sounds/3.aiff'));
    } catch (e) {
      print('Error playing countdown 3: $e');
    }
  }

  /// Play "2" countdown sound
  Future<void> playCountdown2() async {
    if (!_isInitialized) await initialize();
    try {
      await _player2.stop();
      await _player2.play(AssetSource('sounds/2.aiff'));
    } catch (e) {
      print('Error playing countdown 2: $e');
    }
  }

  /// Play "1" countdown sound
  Future<void> playCountdown1() async {
    if (!_isInitialized) await initialize();
    try {
      await _player1.stop();
      await _player1.play(AssetSource('sounds/1.aiff'));
    } catch (e) {
      print('Error playing countdown 1: $e');
    }
  }

  /// Play "GO" countdown sound
  Future<void> playCountdownGo() async {
    if (!_isInitialized) await initialize();
    try {
      await _playerGo.stop();
      await _playerGo.play(AssetSource('sounds/go.aiff'));
    } catch (e) {
      print('Error playing countdown go: $e');
    }
  }

  /// Play beep sound
  Future<void> playBeep() async {
    if (!_isInitialized) await initialize();
    try {
      await _playerBeep.stop();
      await _playerBeep.play(AssetSource('sounds/beep.aiff'));
    } catch (e) {
      print('Error playing beep: $e');
    }
  }

  /// Play "10 seconds left" voice alert
  Future<void> playTenSecondsLeft() async {
    if (!_isInitialized) await initialize();
    try {
      await _playerTenSecLeft.stop();
      await _playerTenSecLeft.play(AssetSource('sounds/ten-sec-left.aiff'));
    } catch (e) {
      print('Error playing ten seconds left: $e');
    }
  }

  /// Play countdown sound based on seconds remaining
  Future<void> playCountdownForSeconds(int seconds) async {
    print('🎵 AudioHelper: playCountdownForSeconds called with $seconds');
    switch (seconds) {
      case 5:
        print('🎵 AudioHelper: Playing countdown 5');
        await playCountdown5();
        break;
      case 4:
        print('🎵 AudioHelper: Playing countdown 4');
        await playCountdown4();
        break;
      case 3:
        print('🎵 AudioHelper: Playing countdown 3');
        await playCountdown3();
        break;
      case 2:
        print('🎵 AudioHelper: Playing countdown 2');
        await playCountdown2();
        break;
      case 1:
        print('🎵 AudioHelper: Playing countdown 1');
        await playCountdown1();
        break;
      case 0:
        print('🎵 AudioHelper: Playing countdown GO');
        await playCountdownGo();
        break;
    }
  }

  /// Play countdown with beep (voice + beep sound)
  void playCountdownWithBeep(int seconds) {
    print('🎵 AudioHelper: playCountdownWithBeep called for $seconds seconds');
    // Play voice countdown immediately (fire and forget)
    playCountdownForSeconds(seconds);
    print('🎵 AudioHelper: Voice countdown triggered');
    // Schedule beep to play after voice (non-blocking)
    // Increased delay to 600ms to let voice finish
    Future.delayed(const Duration(milliseconds: 600)).then((_) {
      print('🎵 AudioHelper: Playing beep now');
      playBeep();
    });
  }

  /// Dispose all audio players
  Future<void> dispose() async {
    await _player5.dispose();
    await _player4.dispose();
    await _player3.dispose();
    await _player2.dispose();
    await _player1.dispose();
    await _playerGo.dispose();
    await _playerBeep.dispose();
    await _playerTenSecLeft.dispose();
    _isInitialized = false;
  }
}
