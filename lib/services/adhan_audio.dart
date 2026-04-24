import 'dart:io';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../models/app_settings.dart';

class AdhanAudio {
  AdhanAudio._();
  static final AdhanAudio instance = AdhanAudio._();

  final AudioPlayer _player = AudioPlayer();
  bool _configured = false;

  Future<void> ensureConfigured() async {
    if (_configured) return;
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
    _configured = true;
  }

  String assetForVoice(AdhanVoice v) {
    switch (v) {
      case AdhanVoice.makkah:
        return 'assets/audio/adhan_makkah.mp3';
      case AdhanVoice.abdulBasit:
        return 'assets/audio/adhan_abdul_basit.mp3';
    }
  }

  Future<void> playAdhan(AdhanVoice voice, {String? customPath}) async {
    await ensureConfigured();
    try {
      if (customPath != null && File(customPath).existsSync()) {
        await _player.setFilePath(customPath);
      } else {
        await _player.setAsset(assetForVoice(voice));
      }
      await _player.play();
    } catch (e) {
      debugPrint('Adhan play error: $e');
    }
  }

  Future<void> playMorningDua({String? customPath}) async {
    await ensureConfigured();
    try {
      if (customPath != null && File(customPath).existsSync()) {
        await _player.setFilePath(customPath);
      } else {
        await _player.setAsset('assets/audio/dua_sabah.mp3');
      }
      await _player.play();
    } catch (e) {
      debugPrint('Morning dua error: $e');
    }
  }

  Future<void> playEveningDua({String? customPath}) async {
    await ensureConfigured();
    try {
      if (customPath != null && File(customPath).existsSync()) {
        await _player.setFilePath(customPath);
      } else {
        await _player.setAsset('assets/audio/dua_masa.mp3');
      }
      await _player.play();
    } catch (e) {
      debugPrint('Evening dua error: $e');
    }
  }

  Future<void> playFromPath(String path) async {
    await ensureConfigured();
    try {
      await _player.setFilePath(path);
      await _player.play();
    } catch (e) {
      debugPrint('Play from path error: $e');
    }
  }

  Future<void> stop() => _player.stop();

  bool get isPlaying => _player.playing;

  void dispose() => _player.dispose();
}
