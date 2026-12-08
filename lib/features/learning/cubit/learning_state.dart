import '../models/learning_data.dart';

enum LoadStatus { loading, success, empty, error }

enum LessonFilter { all, available, locked, completed }

enum LessonSort { original, title, shortest, longest }

class LearningState {
  const LearningState({
    this.status = LoadStatus.loading,
    this.data,
    this.query = '',
    this.filter = LessonFilter.all,
    this.sort = LessonSort.original,
    this.favoritesOnly = false,
    this.favorites = const {},
    this.error,
    this.notice,
    this.savingFavorite = false,
  });
  final LoadStatus status;
  final LearningData? data;
  final String query;
  final LessonFilter filter;
  final LessonSort sort;
  final bool favoritesOnly, savingFavorite;
  final Set<String> favorites;
  final String? error, notice;
  List<Lesson> get visibleLessons {
    final search = query.trim().toLowerCase();
    final items = (data?.lessons ?? const <Lesson>[])
        .where(
          (lesson) =>
              lesson.title.toLowerCase().contains(search) &&
              (!favoritesOnly || favorites.contains(lesson.id)) &&
              switch (filter) {
                LessonFilter.all => true,
                LessonFilter.available => !lesson.locked,
                LessonFilter.locked => lesson.locked,
                LessonFilter.completed => lesson.completed,
              },
        )
        .toList();
    int tie(Lesson a, Lesson b) => a.id.compareTo(b.id);
    switch (sort) {
      case LessonSort.original:
        break;
      case LessonSort.title:
        items.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
      case LessonSort.shortest:
        items.sort((a, b) {
          final c = a.durationSeconds.compareTo(b.durationSeconds);
          return c == 0 ? tie(a, b) : c;
        });
      case LessonSort.longest:
        items.sort((a, b) {
          final c = b.durationSeconds.compareTo(a.durationSeconds);
          return c == 0 ? tie(a, b) : c;
        });
    }
    return List.unmodifiable(items);
  }

  LearningState copyWith({
    LoadStatus? status,
    LearningData? data,
    String? query,
    LessonFilter? filter,
    LessonSort? sort,
    bool? favoritesOnly,
    Set<String>? favorites,
    String? error,
    String? notice,
    bool? savingFavorite,
  }) => LearningState(
    status: status ?? this.status,
    data: data ?? this.data,
    query: query ?? this.query,
    filter: filter ?? this.filter,
    sort: sort ?? this.sort,
    favoritesOnly: favoritesOnly ?? this.favoritesOnly,
    favorites: Set.unmodifiable(favorites ?? this.favorites),
    error: error,
    notice: notice,
    savingFavorite: savingFavorite ?? this.savingFavorite,
  );
}
