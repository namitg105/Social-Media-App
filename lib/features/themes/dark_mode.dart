import 'package:flutter/material.dart';

ThemeData darkMode = ThemeData(
  colorScheme: ColorScheme.dark(
    // Background color for the scaffolding of screens
    background: const Color.fromARGB(255, 9, 9, 9),
    
    // Primary color for main interface structural elements (like cards/tiles)
    primary: const Color.fromARGB(255, 26, 26, 26),
    
    // Secondary color for accents and subtle highlights (like borders/dividers)
    secondary: const Color.fromARGB(255, 37, 37, 37),
    
    // Tertiary color typically used for low-emphasis background containers
    tertiary: const Color.fromARGB(255, 48, 48, 48),
    
    // Inverse primary color often used to make prominent text stand out
    inversePrimary: Colors.grey.shade300,
  ),
  
  // Custom theme settings for components to ensure structural visibility
  scaffoldBackgroundColor: const Color.fromARGB(255, 9, 9, 9),
);