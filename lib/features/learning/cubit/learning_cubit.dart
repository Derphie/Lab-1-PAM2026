import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/learning_repository.dart';
import 'learning_state.dart';
export 'learning_state.dart';

class LearningCubit extends Cubit<LearningState> {
  LearningCubit(this._repository) : super(const LearningState());
  final LearningRepository _repository;
  int _loadVersion = 0;
  Future<void> load() async {
    final version = ++_loadVersion;
    emit(state.copyWith(status: LoadStatus.loading));
    try {
      final data = await _repository.load();
      final favorites = await _repository.loadFavorites();
      if (isClosed || version != _loadVersion) return;
      final ids = data.lessons.map((e) => e.id).toSet();
      _show(state.copyWith(data: data, favorites: favorites.intersection(ids)));
    } catch (_) {
      if (!isClosed && version == _loadVersion) {
        emit(
          state.copyWith(
            status: LoadStatus.error,
            error: 'Datele nu au putut fi încărcate. Verifică fișierul JSON și încearcă din nou.',
          ),
        );
      }
    }
  }

  void search(String query) => _show(state.copyWith(query: query));
  void setFilter(LessonFilter filter) => _show(state.copyWith(filter: filter));
  void setSort(LessonSort sort) => _show(state.copyWith(sort: sort));
  void showFavorites(bool value) => _show(state.copyWith(favoritesOnly: value));
  void resetFilters() => _show(
    state.copyWith(
      query: '',
      filter: LessonFilter.all,
      sort: LessonSort.original,
      favoritesOnly: false,
    ),
  );
  Future<void> toggleFavorite(String id) async {
    if (state.savingFavorite ||
        !(state.data?.lessons.any((e) => e.id == id) ?? false)) {
      return;
    }
    final updated = {...state.favorites};
    if (!updated.add(id)) updated.remove(id);
    emit(state.copyWith(savingFavorite: true));
    try {
      await _repository.saveFavorites(updated);
      if (!isClosed) {
        _show(state.copyWith(favorites: updated, savingFavorite: false));
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            savingFavorite: false,
            notice: 'Favoritul nu a putut fi salvat. Încearcă din nou.',
          ),
        );
      }
    }
  }

  void _show(LearningState next) => emit(
    next.copyWith(
      status: next.visibleLessons.isEmpty
          ? LoadStatus.empty
          : LoadStatus.success,
    ),
  );
}
