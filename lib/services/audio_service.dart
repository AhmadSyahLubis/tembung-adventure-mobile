import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import '../game/engine/data.dart';
import '../game/engine/types.dart';

enum LobbyPlayback { idle, loading, playing, unavailable }

class AudioService {
  static const int _sfxPoolSize = 8;
  static final AudioContext _sfxContext = AudioContext(
    android: const AudioContextAndroid(
      isSpeakerphoneOn: false,
      stayAwake: false,
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.none,
    ),
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.ambient,
      options: const {AVAudioSessionOptions.mixWithOthers},
    ),
  );

  static final AudioContext _bgmContext = AudioContext(
    android: const AudioContextAndroid(
      isSpeakerphoneOn: false,
      stayAwake: false,
      contentType: AndroidContentType.music,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.gain,
    ),
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.ambient,
      options: const {AVAudioSessionOptions.mixWithOthers},
    ),
  );

  final ValueChanged<LobbyPlayback>? onLobbyPlayback;
  final AudioPlayer _bgmPlayer = AudioPlayer();
  final List<AudioPlayer> _sfxPool =
      List<AudioPlayer>.generate(_sfxPoolSize, (_) => AudioPlayer());

  int _sfxCursor = 0;
  bool _initialized = false;
  bool _disposed = false;
  bool _muted = false;
  bool _subdued = false;
  int? _stageIndex;
  bool _inLobby = true;
  String? _currentBgmAsset;
  LobbyPlayback _lobbyStatus = LobbyPlayback.idle;

  AudioService({this.onLobbyPlayback});

  Future<void> init({bool muted = false}) async {
    _muted = muted;
    if (_initialized || _disposed) return;
    _initialized = true;
    try {
      await _bgmPlayer.setAudioContext(_bgmContext);
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      for (final player in _sfxPool) {
        await player.setAudioContext(_sfxContext);
        await player.setPlayerMode(PlayerMode.lowLatency);
        await player.setReleaseMode(ReleaseMode.stop);
      }
      await _syncScene();
    } catch (_) {
      _reportLobby(LobbyPlayback.unavailable);
    }
  }

  void _reportLobby(LobbyPlayback status) {
    if (_lobbyStatus == status) return;
    _lobbyStatus = status;
    onLobbyPlayback?.call(status);
  }

  double get _bgmVolume => _muted ? 0.0 : (_subdued ? 0.25 : 0.68);

  Future<void> setMuted(bool muted) async {
    _muted = muted;
    if (!_initialized || _disposed) return;
    try {
      await _bgmPlayer.setVolume(_bgmVolume);
      if (muted) {
        _reportLobby(LobbyPlayback.idle);
      } else {
        await _syncScene();
      }
    } catch (_) {}
  }

  Future<void> setScene({
    required int? stageIndex,
    required bool subdued,
    required bool inLobby,
  }) async {
    final trackChanged = stageIndex != _stageIndex || inLobby != _inLobby;
    _stageIndex = stageIndex;
    _subdued = subdued;
    _inLobby = inLobby;
    if (!_initialized || _disposed) return;
    if (trackChanged) {
      await _syncScene();
    } else {
      try {
        await _bgmPlayer.setVolume(_bgmVolume);
      } catch (_) {}
    }
  }

  Future<void> playLobby() async {
    await init(muted: _muted);
    _inLobby = true;
    _stageIndex = null;
    await _syncScene(forceRestart: true);
  }

  Future<void> _syncScene({bool forceRestart = false}) async {
    if (_disposed) return;
    if (_muted) {
      _reportLobby(LobbyPlayback.idle);
      try {
        await _bgmPlayer.setVolume(0);
      } catch (_) {}
      return;
    }

    final String? targetAsset;
    if (_inLobby) {
      targetAsset = 'game/audio/hei-tembung.mp3';
    } else if (_stageIndex != null) {
      targetAsset = 'game/audio/bgm/stage_$_stageIndex.wav';
    } else {
      targetAsset = null;
    }

    if (targetAsset == null) {
      _currentBgmAsset = null;
      _reportLobby(LobbyPlayback.idle);
      try {
        await _bgmPlayer.stop();
      } catch (_) {}
      return;
    }

    if (_currentBgmAsset == targetAsset && !forceRestart) {
      try {
        await _bgmPlayer.setVolume(_bgmVolume);
        if (_bgmPlayer.state != PlayerState.playing) {
          await _bgmPlayer.resume();
        }
        if (_inLobby) _reportLobby(LobbyPlayback.playing);
      } catch (_) {}
      return;
    }

    _currentBgmAsset = targetAsset;
    if (_inLobby) _reportLobby(LobbyPlayback.loading);
    try {
      await _bgmPlayer.stop();
      await _bgmPlayer.setVolume(_bgmVolume);
      await _bgmPlayer.play(AssetSource(targetAsset));
      if (_inLobby) {
        _reportLobby(LobbyPlayback.playing);
      } else {
        _reportLobby(LobbyPlayback.idle);
      }
    } catch (_) {
      if (_inLobby) _reportLobby(LobbyPlayback.unavailable);
    }
  }

  Future<void> pauseAll() async {
    if (!_initialized || _disposed) return;
    try {
      await _bgmPlayer.pause();
    } catch (_) {}
  }

  Future<void> resumeIfNeeded() async {
    if (!_initialized || _disposed || _muted) return;
    try {
      await _bgmPlayer.setVolume(_bgmVolume);
      if (_currentBgmAsset != null && _bgmPlayer.state != PlayerState.playing) {
        await _bgmPlayer.resume();
      }
    } catch (_) {}
  }

  void playEvent(BrawlEvent event, FighterId fighter, int stageIndex) {
    if (_muted || !_initialized || _disposed) return;
    final cues = _resolveEventSfx(event, fighter, stageIndex);
    for (final asset in cues) {
      _playSfx(asset);
    }
  }

  List<String> _resolveEventSfx(
    BrawlEvent event,
    FighterId fighter,
    int stageIndex,
  ) {
    switch (event.type) {
      case BrawlEventType.jump:
        return const ['game/audio/sfx/jump.wav'];
      case BrawlEventType.land:
        if (event.kind == EnemyKind.boss) {
          return const ['game/audio/sfx/land_boss.wav'];
        }
        if (event.kind == EnemyKind.preman) {
          return const ['game/audio/sfx/land_preman.wav'];
        }
        return const ['game/audio/sfx/land_hero.wav'];
      case BrawlEventType.step:
        return const ['game/audio/sfx/step.wav'];
      case BrawlEventType.guard:
        return const ['game/audio/sfx/guard.wav'];
      case BrawlEventType.hit:
        return const ['game/audio/sfx/hit.wav'];
      case BrawlEventType.ko:
        return const ['game/audio/sfx/ko.wav'];
      case BrawlEventType.flee:
        return const ['game/audio/sfx/flee.wav'];
      case BrawlEventType.wave:
        return const ['game/audio/sfx/wave.wav'];
      case BrawlEventType.charge:
        return [
          event.move == Move.ultimate
              ? 'game/audio/sfx/charge_ultimate.wav'
              : 'game/audio/sfx/charge_skill.wav',
        ];
      case BrawlEventType.attack:
        final out = <String>[];
        if (event.finisher != null) {
          out.add('game/audio/sfx/finisher_${event.finisher!.name}.wav');
        }
        final abilityId = event.move?.asAbilityId;
        if (abilityId != null) {
          if (event.source == EventSource.hero) {
            final elem = fighters[fighter]!.elementType.name;
            out.add('game/audio/sfx/elem_${elem}_${abilityId.name}.wav');
          } else {
            final elem = bosses[stageIndex].elementType.name;
            out.add('game/audio/sfx/elem_boss_${elem}_${abilityId.name}.wav');
          }
          return out;
        }
        final isBoss = event.kind == EnemyKind.boss;
        final role = isBoss ? 'boss' : 'hero';
        if (event.move == Move.punch ||
            event.attackKind == EnemyAttackKind.punch) {
          out.add('game/audio/sfx/punch_$role.wav');
        } else if (event.move == Move.kick ||
            event.attackKind == EnemyAttackKind.kick) {
          final style = (event.kickStyle ?? KickStyle.front).name;
          out.add('game/audio/sfx/kick_${style}_$role.wav');
        } else if (event.kind == EnemyKind.bocil) {
          out.add('game/audio/sfx/attack_bocil.wav');
        } else {
          out.add('game/audio/sfx/attack_preman_special.wav');
        }
        return out;
      case BrawlEventType.shield:
      case BrawlEventType.dash:
        return const [];
    }
  }

  void _playSfx(String asset) {
    final player = _sfxPool[_sfxCursor];
    _sfxCursor = (_sfxCursor + 1) % _sfxPoolSize;
    player.play(AssetSource(asset), volume: 0.92).catchError((_) {});
  }

  Future<void> dispose() async {
    _disposed = true;
    try {
      await _bgmPlayer.dispose();
    } catch (_) {}
    for (final player in _sfxPool) {
      try {
        await player.dispose();
      } catch (_) {}
    }
  }
}
