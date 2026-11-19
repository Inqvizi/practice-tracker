import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/local_storage_service.dart';

/// Cubit managing application [ThemeMode] with persistence via [LocalStorageService].
class ThemeCubit extends Cubit<ThemeMode> {
  final LocalStorageService _storage;

  ThemeCubit(this._storage, {ThemeMode initialMode = ThemeMode.light})
      : super(initialMode);

  /// Loads the saved theme preference from local storage.
  Future<void> loadTheme() async {
    final saved = await _storage.loadThemeMode();
    emit(saved);
  }

  /// Toggles between light and dark themes and saves the preference locally.
  Future<void> toggleTheme() async {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setTheme(next);
  }

  /// Sets an explicit [ThemeMode] and persists it locally.
  Future<void> setTheme(ThemeMode mode) async {
    emit(mode);
    await _storage.saveThemeMode(mode);
  }
}
