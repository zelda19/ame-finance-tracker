import 'package:material_ui/material_ui.dart';

const paperWhite = Color(0xFFF8F7F4);
const inkBlack = Color(0xFF050505);
const cornflowerBlue = Color(0xFF548CFF);

final appTheme = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: paperWhite,
  colorScheme: const ColorScheme.light(
    primary: inkBlack,
    onPrimary: Colors.white,
    secondary: Color(0xFF454545),
    surface: Colors.white,
    onSurface: inkBlack,
    onSurfaceVariant: Color(0xFF535353),
    outline: Color(0xFF727272),
    outlineVariant: Color(0xFFDDDDDD),
    error: Color(0xFFA52C2B),
  ),
);
