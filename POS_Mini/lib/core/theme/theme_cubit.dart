import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../storage/local_storage.dart';
import '../storage/storage_keys.dart';

/// Light / dark / system theme, remembered across app restarts.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._storage) : super(_load(_storage));

  final LocalStorage _storage;

  static ThemeMode _load(LocalStorage storage) {
    final saved = storage.getString(StorageKeys.themeMode);
    return ThemeMode.values.firstWhere(
      (m) => m.name == saved,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == state) return;
    emit(mode);
    await _storage.setString(StorageKeys.themeMode, mode.name);
  }

  /// Switches between light and dark, given the brightness currently shown.
  Future<void> toggle(Brightness current) => setThemeMode(
        current == Brightness.dark ? ThemeMode.light : ThemeMode.dark,
      );
}
