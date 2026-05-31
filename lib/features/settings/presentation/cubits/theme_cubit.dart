import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instagram_app/features/themes/dark_mode.dart';
import 'package:instagram_app/features/themes/light_mode.dart';


class ThemeCubit extends Cubit<ThemeData> {
  // Initially start the application context in Light Mode configuration
  ThemeCubit() : super(lightMode);

  // Getter verification hook to discover if Dark Mode is active
  bool get isDarkMode => state == darkMode;

  // Toggle theme routine switching back and forth smoothly
  void toggleTheme() {
    if (isDarkMode) {
      emit(lightMode);
    } else {
      emit(darkMode);
    }
  }
}