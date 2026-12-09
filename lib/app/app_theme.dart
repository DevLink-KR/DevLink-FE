import 'package:flutter/material.dart';

import 'selection_colors.dart';

const devLinkInk = Color(0xFF2F2F2F);
const devLinkAccent = Color(0xFFA8B77D);
const devLinkBg = Color(0xFFF8F9FA);

const _devLinkTextTheme = TextTheme(
  displaySmall: TextStyle(
    fontFamily: 'NotoSansKR',
    fontSize: 30,
    height: 1.3,
    fontWeight: FontWeight.w700,
    color: devLinkInk,
  ),
  headlineSmall: TextStyle(
    fontFamily: 'NotoSansKR',
    fontSize: 24,
    height: 1.35,
    fontWeight: FontWeight.w700,
    color: devLinkInk,
  ),
  titleLarge: TextStyle(
    fontFamily: 'NotoSansKR',
    fontSize: 20,
    height: 1.4,
    fontWeight: FontWeight.w700,
    color: devLinkInk,
  ),
  titleMedium: TextStyle(
    fontFamily: 'NotoSansKR',
    fontSize: 16,
    height: 1.45,
    fontWeight: FontWeight.w600,
    color: devLinkInk,
  ),
  bodyLarge: TextStyle(
    fontFamily: 'NotoSansKR',
    fontSize: 16,
    height: 1.55,
    color: devLinkInk,
  ),
  bodyMedium: TextStyle(
    fontFamily: 'NotoSansKR',
    fontSize: 14,
    height: 1.55,
    color: devLinkInk,
  ),
  bodySmall: TextStyle(
    fontFamily: 'NotoSansKR',
    fontSize: 13,
    height: 1.5,
    color: Color(0xFF646367),
  ),
  labelLarge: TextStyle(
    fontFamily: 'NotoSansKR',
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: devLinkInk,
  ),
);

final _scheme = ColorScheme.fromSeed(
  seedColor: devLinkInk,
  primary: devLinkInk,
  secondary: devLinkAccent,
  onSecondary: devLinkInk,
  surface: Colors.white,
);
final _selection = SelectionColors(_scheme);

final devLinkTheme = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: devLinkBg,
  colorScheme: _scheme,
  fontFamily: 'NotoSansKR',
  textTheme: _devLinkTextTheme,
  inputDecorationTheme: InputDecorationTheme(
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
    hintStyle: const TextStyle(
      fontFamily: 'NotoSansKR',
      fontSize: 14,
      color: Color(0xFF737277),
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFDDDCE1)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFDDDCE1)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: devLinkInk, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: _scheme.error),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: _scheme.error, width: 1.5),
    ),
  ),
  focusColor: _selection.overlay.resolve({WidgetState.focused}),
  highlightColor: _selection.overlay.resolve({WidgetState.pressed}),
  tabBarTheme: TabBarThemeData(
    labelColor: _scheme.primary,
    unselectedLabelColor: _scheme.onSurfaceVariant,
    indicatorColor: _scheme.primary,
    overlayColor: _selection.overlay,
  ),
  navigationBarTheme: NavigationBarThemeData(
    indicatorColor: _selection.selectedSurface,
    iconTheme: WidgetStateProperty.resolveWith(
      (states) => IconThemeData(
        color: _selection.foreground(states, _scheme.onSurfaceVariant),
      ),
    ),
    labelTextStyle: WidgetStateProperty.resolveWith(
      (states) => TextStyle(
        color: _selection.foreground(states, _scheme.onSurfaceVariant),
      ),
    ),
    overlayColor: _selection.overlay,
  ),
  segmentedButtonTheme: SegmentedButtonThemeData(
    style: ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => _selection.background(states, _scheme.surface),
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => _selection.foreground(states, _scheme.onSurfaceVariant),
      ),
      side: _selection.border(BorderSide(color: _scheme.outlineVariant)),
      overlayColor: _selection.overlay,
    ),
  ),
  checkboxTheme: CheckboxThemeData(
    fillColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) {
        return _selection.disabledSurface;
      }
      return states.contains(WidgetState.selected)
          ? _scheme.primary
          : Colors.transparent;
    }),
    checkColor: WidgetStatePropertyAll(_scheme.onPrimary),
    overlayColor: _selection.overlay,
  ),
  radioTheme: RadioThemeData(
    fillColor: WidgetStateProperty.resolveWith(
      (states) => _selection.foreground(states, _scheme.onSurfaceVariant),
    ),
    overlayColor: _selection.overlay,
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
    selectedColor: _selection.selectedSurface,
    secondarySelectedColor: _selection.selectedSurface,
    disabledColor: _selection.disabledSurface,
    checkmarkColor: _scheme.primary,
    side: _selection.border(BorderSide.none),
    labelStyle: _selection.label(
      const TextStyle(fontSize: 12),
      const Color(0xFF495057),
    ),
    secondaryLabelStyle: _selection.label(
      const TextStyle(fontSize: 12),
      const Color(0xFF495057),
    ),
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
  bottomNavigationBarTheme: BottomNavigationBarThemeData(
    backgroundColor: Colors.white,
    selectedItemColor: _scheme.primary,
    unselectedItemColor: const Color(0xFF646367),
    type: BottomNavigationBarType.fixed,
    elevation: 8,
    selectedLabelStyle: const TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: 12,
    ),
    unselectedLabelStyle: const TextStyle(
      fontWeight: FontWeight.normal,
      fontSize: 12,
    ),
  ),
);
