import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import 'package:flow_audio/features/search/domain/track_model.dart';

class SearchNotifier extends StateNotifier<AsyncValue<List<Track>>> {
  final YoutubeExplode _yt = YoutubeExplode();

  // На старті стан порожній (просто порожній список даних)
  SearchNotifier() : super(const AsyncValue.data([]));

  Future<void> searchTracks(String query) async {
    if (query.trim().isEmpty) return;

    // Вмикаємо стан завантаження в UI
    state = const AsyncValue.loading();

    try {
      // 1. Шукаємо відео за запитом користувача
      final searchResult = await _yt.search.search(query);

      // 2. Трансформуємо результати YouTube у наші об'єкти TrackModel
      final tracks = searchResult.map((video) {
        return Track(
          id: video.id.value,
          title: video.title,
          artist: video.author,
          thumbnailUrl: video.thumbnails.mediumResUrl,
          // Якщо твоя модель має інші поля (наприклад, тривалість чи обкладинку) — додай їх сюди
        );
      }).toList();

      // 3. Віддаємо готові дані в UI
      state = AsyncValue.data(tracks);
    } catch (e, stack) {
      // Якщо щось пішло не так (немає інтернету тощо) — кидаємо помилку
      state = AsyncValue.error(e, stack);
    }
  }

  @override
  void dispose() {
    _yt.close(); // Обов'язково закриваємо клієнт для уникнення витоку пам'яті
    super.dispose();
  }
}

// Провайдер, який ми вже заюзали в SearchScreen
final searchProvider =
    StateNotifierProvider<SearchNotifier, AsyncValue<List<Track>>>((ref) {
      return SearchNotifier();
    });
