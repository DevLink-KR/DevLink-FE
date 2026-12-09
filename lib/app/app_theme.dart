import 'package:flutter/material.dart';

const devLinkInk = Color(0xFF2F2F2F);
const devLinkAccent = Color(0xFFA8B77D);
const devLinkBg = Color(0xFFF8F9FA);

final devLinkTheme = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: devLinkBg,
  colorScheme: ColorScheme.fromSeed(
    seedColor: devLinkInk,
    primary: devLinkInk,
    secondary: devLinkAccent,
    onSecondary: devLinkInk,
    surface: Colors.white,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.white,
    foregroundColor: devLinkInk,
    elevation: 0,
    scrolledUnderElevation: 1,
    centerTitle: false,
    titleTextStyle: TextStyle(
      color: devLinkInk,
      fontSize: 18,
      fontWeight: FontWeight.bold,
    ),
  ),
  cardTheme: CardThemeData(
    color: Colors.white,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: Color(0xFFE9ECEF)),
    ),
  ),
  chipTheme: ChipThemeData(
    backgroundColor: const Color(0xFFF1F3F5),
    selectedColor: const Color(0xFFD9E4C2),
    secondarySelectedColor: const Color(0xFFD9E4C2),
    checkmarkColor: devLinkInk,
    labelStyle: const TextStyle(fontSize: 12, color: Color(0xFF495057)),
    secondaryLabelStyle: const TextStyle(fontSize: 12, color: devLinkInk),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
      side: BorderSide.none,
    ),
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: devLinkInk,
    foregroundColor: Colors.white,
    elevation: 2,
    shape: StadiumBorder(),
  ),
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: Colors.white,
    selectedItemColor: devLinkInk,
    unselectedItemColor: Color(0xFF868E96),
    type: BottomNavigationBarType.fixed,
    elevation: 8,
    selectedLabelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
    unselectedLabelStyle: TextStyle(
      fontWeight: FontWeight.normal,
      fontSize: 12,
    ),
  ),
);
