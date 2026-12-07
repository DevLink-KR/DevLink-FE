import 'package:flutter/material.dart';

const devLinkInk = Color(0xFF2F2F2F);
const _accent = Color(0xFFA8B77D);

final devLinkTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: devLinkInk,
    primary: devLinkInk,
    secondary: _accent,
    onSecondary: devLinkInk,
  ),
);
