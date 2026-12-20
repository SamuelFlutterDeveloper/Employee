import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Manages the application's [ThemeMode] (defaults to [ThemeMode.system]).
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({ThemeMode initialMode = ThemeMode.system}) : super(initialMode);

  void setThemeMode(ThemeMode mode) {
    if (state != mode) {
      emit(mode);
    }
  }

  /// Cycles `system -> light -> dark -> system` for compact icon buttons.
  void cycle() {
    final next = switch (state) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    emit(next);
  }
}
