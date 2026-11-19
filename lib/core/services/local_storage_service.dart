import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/practice_entry.dart';

/// Local key-value persistence wrapper built on top of [SharedPreferences].
/// Stores practice entries, user theme preference, academic metadata, and view settings.
class LocalStorageService {
  static const String _entriesKey = 'practice_entries_v1';
  static const String _themeModeKey = 'app_theme_mode';
  static const String _academicGroupPrefix = 'academic_group_';
  static const String _viewModeKey = 'entries_view_mode';
  static const String _sortOrderKey = 'entries_sort_order';
  static const String _notificationsPrefix = 'notifications_enabled_';

  SharedPreferences? _prefs;

  LocalStorageService({this._prefs});

  Future<SharedPreferences> get _instance async =>
      _prefs ??= await SharedPreferences.getInstance();

  /// Loads stored practice entries, or returns `null` when nothing is saved yet.
  Future<List<PracticeEntry>?> loadEntries() async {
    final prefs = await _instance;
    final raw = prefs.getString(_entriesKey);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => PracticeEntry.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  /// Persists the complete list of [PracticeEntry] objects as JSON.
  Future<void> saveEntries(List<PracticeEntry> entries) async {
    final prefs = await _instance;
    final encoded = jsonEncode(entries.map((e) => e.toJson()).toList());
    await prefs.setString(_entriesKey, encoded);
  }

  /// Removes all persisted practice entries from local storage.
  Future<void> clearEntries() async {
    final prefs = await _instance;
    await prefs.remove(_entriesKey);
  }

  /// Loads persisted theme mode, defaulting to [ThemeMode.light].
  Future<ThemeMode> loadThemeMode() async {
    final prefs = await _instance;
    final value = prefs.getString(_themeModeKey);
    return value == 'dark' ? ThemeMode.dark : ThemeMode.light;
  }

  /// Persists the active [ThemeMode].
  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await _instance;
    await prefs.setString(
      _themeModeKey,
      mode == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  /// Loads per-user academic group/specialty string if saved locally.
  Future<String?> loadAcademicGroup(String uid) async {
    final prefs = await _instance;
    return prefs.getString('$_academicGroupPrefix$uid');
  }

  /// Persists per-user academic group/specialty string.
  Future<void> saveAcademicGroup(String uid, String group) async {
    final prefs = await _instance;
    await prefs.setString('$_academicGroupPrefix$uid', group.trim());
  }

  /// Loads preferred entries view layout mode (`'list'` or `'grid'`).
  Future<String> loadEntriesViewMode() async {
    final prefs = await _instance;
    return prefs.getString(_viewModeKey) ?? 'list';
  }

  /// Persists preferred entries view layout mode (`'list'` or `'grid'`).
  Future<void> saveEntriesViewMode(String mode) async {
    final prefs = await _instance;
    await prefs.setString(_viewModeKey, mode);
  }

  /// Loads preferred entries sort order key (`'dateDesc'`, `'dateAsc'`, etc.).
  Future<String> loadEntriesSortOrder() async {
    final prefs = await _instance;
    return prefs.getString(_sortOrderKey) ?? 'dateDesc';
  }

  /// Persists preferred entries sort order key.
  Future<void> saveEntriesSortOrder(String sortOrder) async {
    final prefs = await _instance;
    await prefs.setString(_sortOrderKey, sortOrder);
  }

  /// Loads per-user local practice reminder toggle state (defaults to `true`).
  Future<bool> loadNotificationsEnabled(String uid) async {
    final prefs = await _instance;
    return prefs.getBool('$_notificationsPrefix$uid') ?? true;
  }

  /// Persists per-user local practice reminder toggle state.
  Future<void> saveNotificationsEnabled(String uid, bool enabled) async {
    final prefs = await _instance;
    await prefs.setBool('$_notificationsPrefix$uid', enabled);
  }
}
