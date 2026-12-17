import 'package:flutter/material.dart';

const Color kPrimary = Color(0xFF00897B);
const Color kBackground = Color(0xFFF5F5F5);
const Color kSecondaryText = Color(0xFF757575);

const Color kError = Color(0xFFD32F2F);
const Color kTint = Color(0xFFE0F2F1);

const double kPagePadding = 16;
const double kCardGap = 8;
const RoundedRectangleBorder kCardShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(8)),
);

const TextStyle kNameStyle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.bold,
);
const TextStyle kSecondaryStyle = TextStyle(
  fontSize: 14,
  color: kSecondaryText,
);
const TextStyle kErrorStyle = TextStyle(fontSize: 14, color: kError);

ThemeData buildTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: kPrimary,
    primary: kPrimary,
    error: kError,
  );
  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(8),
  );
  final inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    primaryColor: kPrimary,
    scaffoldBackgroundColor: kBackground,
    appBarTheme: const AppBarTheme(
      backgroundColor: kPrimary,
      foregroundColor: Colors.white,
      iconTheme: IconThemeData(color: Colors.white),
      actionsIconTheme: IconThemeData(color: Colors.white),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48), // full width, 48dp
        shape: buttonShape, // 8dp corners
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: kPrimary,
        minimumSize: const Size.fromHeight(48),
        shape: buttonShape,
        side: const BorderSide(color: kPrimary),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: inputBorder,
      enabledBorder: inputBorder,
      errorStyle: const TextStyle(color: kError),
    ),
  );
}
