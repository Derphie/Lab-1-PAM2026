import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_state_lab/main.dart';
import 'package:flutter_state_lab/features/learning/cubit/learning_cubit.dart';
import 'package:flutter_state_lab/features/learning/data/learning_repository.dart';
import 'package:flutter_state_lab/features/learning/models/learning_data.dart';

LearningData fixture() => LearningData.fromJson(
  jsonDecode(File('assets/data/lab_v4.json').readAsStringSync())
      as Map<String, dynamic>,
);

class FakeRepository implements LearningRepository {
  Future<LearningData> Function()? loader;
  Set<String> favorites = {};
  bool failSave = false;
  @override
  Future<LearningData> load() async =>
      loader == null ? fixture() : await loader!();
  @override
  Future<Set<String>> loadFavorites() async => {...favorites};
  @override
  Future<void> saveFavorites(Set<String> ids) async {
    if (failSave) throw StateError('Storage unavailable');
    favorites = {...ids};
  }
}

class BadBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(Uint8List.fromList(utf8.encode('{broken json')));
}

void main() {
  test(
    'Original JSON preserves all four lesson records and summary discrepancy',
    () {
      final data = fixture();
      expect(data.lessons.length, 4);
      expect(data.declaredLessonCount, 7);
      expect(data.lessons.last.locked, true);
      expect(data.plans.length, 2);
    },
  );

  test('Malformed JSON produces a parsing failure', () async {
    await expectLater(
      AssetLearningRepository(bundle: BadBundle()).load(),
      throwsFormatException,
    );
  });

  test('Loading transitions to success; errors can be retried', () async {
    final repository = FakeRepository();
    final cubit = LearningCubit(repository);
    addTearDown(cubit.close);
    final pending = Completer<LearningData>();
    repository.loader = () => pending.future;
    final loading = cubit.load();
    expect(cubit.state.status, LoadStatus.loading);
    pending.complete(fixture());
    await loading;
    expect(cubit.state.status, LoadStatus.success);
    repository.loader = () async => throw const FormatException('bad data');
    await cubit.load();
    expect(cubit.state.status, LoadStatus.error);
    repository.loader = null;
    await cubit.load();
    expect(cubit.state.status, LoadStatus.success);
  });

  test('Search, filters and sorting compose and reset correctly', () async {
    final cubit = LearningCubit(FakeRepository());
    addTearDown(cubit.close);
    await cubit.load();
    cubit.search('  REACT  ');
    expect(cubit.state.visibleLessons.length, 4);
    cubit.setFilter(LessonFilter.available);
    expect(cubit.state.visibleLessons.length, 3);
    cubit.setSort(LessonSort.longest);
    expect(cubit.state.visibleLessons.first.id, 'lesson-3');
    cubit.setSort(LessonSort.shortest);
    expect(cubit.state.visibleLessons.first.id, 'lesson-1');
    cubit.setSort(LessonSort.title);
    expect(cubit.state.visibleLessons.first.id, 'lesson-3');
    cubit.setFilter(LessonFilter.completed);
    expect(cubit.state.status, LoadStatus.empty);
    cubit.resetFilters();
    expect(cubit.state.status, LoadStatus.success);
    cubit.search('no matches');
    expect(cubit.state.status, LoadStatus.empty);
    cubit.resetFilters();
    cubit.setFilter(LessonFilter.locked);
    expect(cubit.state.visibleLessons.single.id, 'lesson-4');
  });

  test(
    'Favorite persists across Cubits and removal updates favorites-only view',
    () async {
      final repository = FakeRepository();
      final first = LearningCubit(repository);
      final second = LearningCubit(repository);
      addTearDown(first.close);
      addTearDown(second.close);
      await first.load();
      await first.toggleFavorite('lesson-1');
      await second.load();
      second.showFavorites(true);
      expect(second.state.visibleLessons.single.id, 'lesson-1');
      await second.toggleFavorite('lesson-1');
      expect(second.state.status, LoadStatus.empty);
      expect(repository.favorites, isEmpty);
    },
  );

  test(
    'Failed favorite storage keeps existing data and allows retry',
    () async {
      final repository = FakeRepository()..failSave = true;
      final cubit = LearningCubit(repository);
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.toggleFavorite('lesson-1');
      expect(cubit.state.favorites, isEmpty);
      expect(cubit.state.status, LoadStatus.success);
      expect(cubit.state.notice, isNotNull);
      repository.failSave = false;
      await cubit.toggleFavorite('lesson-1');
      expect(cubit.state.favorites, contains('lesson-1'));
    },
  );

  test('Older async load cannot overwrite newer data', () async {
    final repository = FakeRepository();
    final cubit = LearningCubit(repository);
    addTearDown(cubit.close);
    final pending = Completer<LearningData>();
    repository.loader = () => pending.future;
    final oldLoad = cubit.load();
    repository.loader = null;
    await cubit.load();
    cubit.search('Build');
    pending.complete(fixture());
    await oldLoad;
    expect(cubit.state.query, 'Build');
    expect(cubit.state.visibleLessons.single.id, 'lesson-4');
  });

  testWidgets('Loading and error UI offer retry', (tester) async {
    final repository = FakeRepository();
    final pending = Completer<LearningData>();
    repository.loader = () => pending.future;
    await tester.pumpWidget(LearningApp(repository: repository));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    pending.completeError(const FormatException('bad JSON'));
    await tester.pumpAndSettle();
    expect(find.text('Încărcarea a eșuat'), findsOneWidget);
    expect(find.text('Încearcă din nou'), findsOneWidget);
  });

  testWidgets('Browse lessons, reach detail, favorite, and show empty search', (
    tester,
  ) async {
    await tester.pumpWidget(LearningApp(repository: FakeRepository()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Explorează cursul'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Explorează cursul'));
    await tester.pumpAndSettle();
    expect(find.text('Introduction to React'), findsOneWidget);
    await tester.tap(find.text('Introduction to React'));
    await tester.pumpAndSettle();
    expect(find.text('Detalii lecție'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Adaugă la favorite'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Adaugă la favorite'));
    await tester.pumpAndSettle();
    expect(find.text('Elimină din favorite'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byTooltip('Elimină din favorite'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pumpAndSettle();
    expect(find.text('Nicio lecție găsită'), findsOneWidget);
    await tester.ensureVisible(find.text('Resetează filtrele'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Resetează filtrele'));
    await tester.pumpAndSettle();
    expect(find.text('Introduction to React'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
