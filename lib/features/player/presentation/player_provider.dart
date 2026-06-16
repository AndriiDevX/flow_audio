import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

class PlayerState {
  final bool isPlaying;
  final String? currentTitle;
  final Duration position;
  final Duration duration;

  PlayerState({
    this.isPlaying = false,
    this.currentTitle,
    this.position = Duration.zero,
    this.duration = Duration.zero,
  });

  PlayerState copyWith({
    bool? isPlaying,
    String? currentTitle,
    Duration? position,
    Duration? duration,
  }) {
    return PlayerState(
      isPlaying: isPlaying ?? this.isPlaying,
      currentTitle: currentTitle ?? this.currentTitle,
      position: position ?? this.position,
      duration: duration ?? this.duration,
    );
  }
}

class AudioPlayerNotifier extends StateNotifier<PlayerState> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final YoutubeExplode _yt = YoutubeExplode();

  AudioPlayerNotifier() : super(PlayerState()) {
    _audioPlayer.playerStateStream.listen((audioState) {
      state = state.copyWith(isPlaying: audioState.playing);
    });

    _audioPlayer.positionStream.listen((pos) {
      state = state.copyWith(position: pos);
    });

    _audioPlayer.durationStream.listen((dur) {
      state = state.copyWith(duration: dur ?? Duration.zero);
    });
  }

  Future<void> playYoutubeTrack(String videoId) async {
    try {
      final video = await _yt.videos.get(videoId);
      state = state.copyWith(currentTitle: video.title);

      final manifest = await _yt.videos.streamsClient.getManifest(videoId);
      final audioStream = manifest.audioOnly.withHighestBitrate();

      await _audioPlayer.setUrl(audioStream.url.toString());
      _audioPlayer.play();
    } catch (e) {
      print("Track loading error: $e");
    }
  }

  void togglePlay() {
    if (_audioPlayer.playing) {
      _audioPlayer.pause();
    } else {
      _audioPlayer.play();
    }
  }

  void seek(Duration position) {
    _audioPlayer.seek(position);
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _yt.close();
    super.dispose();
  }
}

final audioPlayerProvider =
    StateNotifierProvider<AudioPlayerNotifier, PlayerState>((ref) {
      return AudioPlayerNotifier();
    });
