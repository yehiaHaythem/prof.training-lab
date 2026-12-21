import 'package:flutter/material.dart';

/// Colours and type from the "Stadium night" style guide in
/// design/Jersey_Shop_app_design.html.
abstract final class Pitch {
  static const black = Color(0xFF0A0D0B);
  static const surface = Color(0xFF141915);
  static const raised = Color(0xFF1C231E);
  static const bar = Color(0xFF0F1310);
  static const line = Color(0xFF242C26);
  static const lineStrong = Color(0xFF3A453D);
  static const floodlight = Color(0xFFC8F031);
  static const flare = Color(0xFFFF6B2C);
  static const text = Color(0xFFF4F7F2);
  static const muted = Color(0xFF9AA59D);
  static const turf = Color(0xFF10291A);
  static const switchOff = Color(0xFF2A332C);
}

const _body = 'SourceSans3';
const _display = 'BebasNeue';

/// Bebas Neue, used for headlines and prices.
TextStyle display(double size, {Color color = Pitch.text, double? height}) =>
    TextStyle(
      fontFamily: _display,
      fontSize: size,
      height: height ?? 1,
      letterSpacing: .5,
      color: color,
    );

/// Source Sans 3 for everything else.
TextStyle body(
  double size, {
  Color color = Pitch.text,
  FontWeight weight = FontWeight.w400,
  double? letterSpacing,
}) =>
    TextStyle(
      fontFamily: _body,
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
    );

/// Small all-caps label such as "NEW SEASON DROP".
TextStyle eyebrow({Color color = Pitch.text}) =>
    body(12, weight: FontWeight.w700, letterSpacing: 1.5, color: color);

ThemeData buildTheme() {
  final scheme = const ColorScheme.dark(
    primary: Pitch.floodlight,
    onPrimary: Pitch.black,
    secondary: Pitch.flare,
    onSecondary: Pitch.black,
    surface: Pitch.black,
    onSurface: Pitch.text,
    error: Pitch.flare,
    outline: Pitch.line,
  );
  OutlineInputBorder border(Color c) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c),
      );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Pitch.black,
    fontFamily: _body,
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: Pitch.floodlight,
      selectionColor: Color(0x55C8F031),
      selectionHandleColor: Pitch.floodlight,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Pitch.surface,
      hintStyle: body(16, color: Pitch.muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: border(Pitch.line),
      enabledBorder: border(Pitch.line),
      focusedBorder: border(Pitch.floodlight),
      errorBorder: border(Pitch.flare),
      focusedErrorBorder: border(Pitch.flare),
      errorStyle: body(12, color: Pitch.flare),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: Pitch.raised,
      contentTextStyle: body(15),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Pitch.surface,
      showDragHandle: true,
      dragHandleColor: Pitch.lineStrong,
    ),
    dialogTheme: const DialogThemeData(backgroundColor: Pitch.surface),
  );
}
