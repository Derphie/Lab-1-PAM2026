import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/learning_data.dart';

abstract class LearningRepository {
  Future<LearningData> load();
  Future<Set<String>> loadFavorites();
  Future<void> saveFavorites(Set<String> ids);
}

class AssetLearningRepository implements LearningRepository {
  AssetLearningRepository({AssetBundle? bundle, this.preferences})
    : _bundle = bundle ?? rootBundle;
  final AssetBundle _bundle;
  final SharedPreferencesAsync? preferences;
  SharedPreferencesAsync? _cachedPreferences;
  SharedPreferencesAsync get _store =>
      preferences ?? (_cachedPreferences ??= SharedPreferencesAsync());
  static const assetPath = 'assets/data/lab_v4.json';
  static const _favoritesKey = 'lab_v4_favorite_lessons';
  @override
  Future<LearningData> load() async {
    final source = await _bundle.loadString(assetPath);
    return LearningData.fromJson(jsonDecode(source) as Map<String, dynamic>);
  }

  @override
  Future<Set<String>> loadFavorites() async =>
      (await _store.getStringList(_favoritesKey) ?? []).toSet();
  @override
  Future<void> saveFavorites(Set<String> ids) =>
      _store.setStringList(_favoritesKey, ids.toList()..sort());
}
