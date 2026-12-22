import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../game/engine/data.dart';
import '../game/engine/encounters.dart';
import '../game/engine/story.dart';
import '../game/engine/types.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import 'screens/ending_screen.dart';
import 'screens/fight_screen.dart';
import 'screens/home_screen.dart';
import 'screens/map_screen.dart';
import 'screens/result_screen.dart';
import 'screens/select_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/story_view.dart';
import 'theme.dart';

enum AppScreen {
  home,
  select,
  map,
  story,
  fight,
  result,
  ending,
  settings,
}

class TembungAdventureApp extends StatefulWidget {
  final StorageService storage;
  final AudioService? audio;

  const TembungAdventureApp({
    super.key,
    required this.storage,
    this.audio,
  });

  @override
  State<TembungAdventureApp> createState() => _TembungAdventureAppState();
}

class _TembungAdventureAppState extends State<TembungAdventureApp>
    with WidgetsBindingObserver {
  late final AudioService _audio;
  late final bool _ownsAudio;

  AppScreen _screen = AppScreen.home;
  FighterId _player = FighterId.raka;
  int _stageIndex = 0;
  late Map<FighterId, int> _progress;
  late Difficulty _difficulty;
  late bool _muted;
  late bool _hapticsEnabled;

  LobbyPlayback _lobbyPlayback = LobbyPlayback.idle;
  bool _won = false;
  int _resultWave = 1;
  bool _fightPaused = false;
  bool _fightDialogueOpen = false;
  bool _appBackgrounded = false;
  int _fightKey = 0;
  StoryBeat _storyBeat = StoryBeat.arrival;
  int _storyLine = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _progress = widget.storage.loadProgress();
    final maxCleared = _progress.values.fold<int>(0, math.max);
    _difficulty = widget.storage.loadDifficulty(maxCleared);
    _muted = widget.storage.loadMuted();
    _hapticsEnabled = widget.storage.loadHapticsEnabled();

    _ownsAudio = widget.audio == null;
    _audio = widget.audio ??
        AudioService(
          onLobbyPlayback: (status) {
            if (mounted) setState(() => _lobbyPlayback = status);
          },
        );
    _audio.init(muted: _muted);
    _syncAudioScene();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final backgrounded = state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden;
    if (backgrounded != _appBackgrounded) {
      setState(() => _appBackgrounded = backgrounded);
    }
    if (backgrounded) {
      _audio.pauseAll();
    } else {
      _audio.resumeIfNeeded();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_ownsAudio) {
      _audio.dispose();
    }
    super.dispose();
  }

  void _syncAudioScene() {
    final playingStage = _screen == AppScreen.story ||
        _screen == AppScreen.fight ||
        _screen == AppScreen.result;
    final inLobby = _screen == AppScreen.home ||
        _screen == AppScreen.select ||
        _screen == AppScreen.map ||
        _screen == AppScreen.settings;
    final subdued = playingStage &&
        (_screen != AppScreen.fight || _fightPaused || _fightDialogueOpen);
    _audio.setScene(
      stageIndex: playingStage ? _stageIndex : null,
      subdued: subdued,
      inLobby: inLobby,
    );
  }

  void _navigateTo(AppScreen next) {
    setState(() => _screen = next);
    _syncAudioScene();
  }

  void _setMuted(bool silent) {
    setState(() => _muted = silent);
    widget.storage.saveMuted(silent);
    _audio.setMuted(silent);
  }

  void _toggleSound() {
    _setMuted(!_muted);
  }

  void _toggleLobbySound() {
    if (_lobbyPlayback == LobbyPlayback.playing) {
      _setMuted(true);
      return;
    }
    _setMuted(false);
    _audio.playLobby();
  }

  void _toggleHaptics() {
    final next = !_hapticsEnabled;
    setState(() => _hapticsEnabled = next);
    widget.storage.saveHapticsEnabled(next);
  }

  Future<void> _resetProgress() async {
    await widget.storage.resetAllProgress();
    final reloaded = widget.storage.loadProgress();
    final maxCleared = reloaded.values.fold<int>(0, math.max);
    final diff = widget.storage.loadDifficulty(maxCleared);
    if (!mounted) return;
    setState(() {
      _progress = reloaded;
      _difficulty = diff;
    });
  }

  void _beginStage(int index) {
    setState(() {
      _stageIndex = index;
      _storyBeat = StoryBeat.arrival;
      _storyLine = 0;
      _screen = AppScreen.story;
    });
    _syncAudioScene();
  }

  void _beginFight(int index) {
    setState(() {
      _stageIndex = index;
      _won = false;
      _fightPaused = false;
      _fightDialogueOpen = false;
      _fightKey++;
      _screen = AppScreen.fight;
    });
    _syncAudioScene();
  }

  void _finishFight(bool victory, int wave) {
    if (!mounted) return;
    setState(() {
      _won = victory;
      _resultWave = wave;
      _fightPaused = false;
      _fightDialogueOpen = false;
      if (victory) {
        final next = math.min(stages.length, _stageIndex + 1);
        if (next > (_progress[_player] ?? 0)) {
          _progress = {..._progress, _player: next};
          widget.storage.saveProgress(_player, next);
        }
        _storyBeat = StoryBeat.bossDefeat;
        _storyLine = 0;
        _screen = AppScreen.story;
      } else {
        _screen = AppScreen.result;
      }
    });
    _syncAudioScene();
  }

  void _closeStory() {
    if (_storyBeat == StoryBeat.arrival) {
      _beginFight(_stageIndex);
    } else {
      _navigateTo(AppScreen.result);
    }
  }

  void _nextFromResult() {
    if (!_won) {
      _navigateTo(AppScreen.map);
      return;
    }
    if (_stageIndex == stages.length - 1) {
      _navigateTo(AppScreen.ending);
    } else {
      _beginStage(_stageIndex + 1);
    }
  }

  void _handleSystemBack() {
    switch (_screen) {
      case AppScreen.home:
        break;
      case AppScreen.select:
      case AppScreen.settings:
        _navigateTo(AppScreen.home);
        break;
      case AppScreen.map:
        _navigateTo(AppScreen.select);
        break;
      case AppScreen.story:
        _closeStory();
        break;
      case AppScreen.fight:
        _navigateTo(AppScreen.map);
        break;
      case AppScreen.result:
      case AppScreen.ending:
        _navigateTo(AppScreen.home);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final fullScene = getStoryScene(_stageIndex, _player, _storyBeat);

    Widget screenWidget;
    switch (_screen) {
      case AppScreen.home:
        screenWidget = HomeScreen(
          lobbyPlayback: _lobbyPlayback,
          onToggleSound: _toggleLobbySound,
          onOpenSettings: () => _navigateTo(AppScreen.settings),
          onStartStory: () => _navigateTo(AppScreen.select),
        );
      case AppScreen.select:
        screenWidget = SelectScreen(
          progress: _progress,
          musicPlaying: _lobbyPlayback == LobbyPlayback.playing,
          onToggleMusic: _toggleLobbySound,
          onBack: () => _navigateTo(AppScreen.home),
          onSelectFighter: (id) {
            setState(() => _player = id);
            _navigateTo(AppScreen.map);
          },
        );
      case AppScreen.map:
        screenWidget = MapScreen(
          player: _player,
          progress: _progress,
          difficulty: _difficulty,
          musicPlaying: _lobbyPlayback == LobbyPlayback.playing,
          onToggleMusic: _toggleLobbySound,
          onBack: () => _navigateTo(AppScreen.select),
          onSelectDifficulty: (level) {
            setState(() => _difficulty = level);
            widget.storage.saveDifficulty(level);
          },
          onSelectStage: _beginStage,
        );
      case AppScreen.story:
        screenWidget = StoryView(
          scene: fullScene,
          lineIndex: _storyLine,
          onNext: () {
            if (_storyLine < fullScene.lines.length - 1) {
              setState(() => _storyLine++);
            } else {
              _closeStory();
            }
          },
          onSkip: _closeStory,
        );
      case AppScreen.fight:
        screenWidget = FightScreen(
          key: ValueKey(_fightKey),
          player: _player,
          stageIndex: _stageIndex,
          difficulty: _difficulty,
          muted: _muted,
          hapticsEnabled: _hapticsEnabled,
          externalPaused: _appBackgrounded,
          onToggleMute: _toggleSound,
          onLeaveToMap: () => _navigateTo(AppScreen.map),
          onAudioEvent: (event, fighter) =>
              _audio.playEvent(event, fighter, _stageIndex),
          onFinish: _finishFight,
          onDialogueChanged: (open) {
            _fightDialogueOpen = open;
            _syncAudioScene();
          },
          onPausedChanged: (paused) {
            _fightPaused = paused;
            _syncAudioScene();
          },
        );
      case AppScreen.result:
        screenWidget = ResultScreen(
          player: _player,
          stageIndex: _stageIndex,
          won: _won,
          lostToMiniBoss: !_won && _resultWave == miniBossWave,
          onNext: _nextFromResult,
          onRetry: () => _beginFight(_stageIndex),
          onHome: () => _navigateTo(AppScreen.home),
        );
      case AppScreen.ending:
        screenWidget = EndingScreen(
          player: _player,
          onReturnHome: () => _navigateTo(AppScreen.home),
        );
      case AppScreen.settings:
        screenWidget = SettingsScreen(
          muted: _muted,
          hapticsEnabled: _hapticsEnabled,
          progress: _progress,
          onBack: () => _navigateTo(AppScreen.home),
          onToggleSound: _toggleSound,
          onToggleHaptics: _toggleHaptics,
          onResetProgress: _resetProgress,
        );
    }

    return MaterialApp(
      title: 'Tembung Adventure',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: PopScope(
        canPop: _screen == AppScreen.home,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _handleSystemBack();
        },
        child: screenWidget,
      ),
    );
  }
}
