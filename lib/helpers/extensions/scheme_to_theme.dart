import "package:flutter/material.dart";

extension SchemeToTheme on ColorScheme {
  ThemeData getTheme(bool useSystemFont) => .from(colorScheme: this).copyWith(
    cardTheme: .new(color: primaryContainer),
    popupMenuTheme: .new(
      shape: RoundedRectangleBorder(borderRadius: .circular(16)),
      color: surfaceContainerHigh,
    ),
    appBarTheme: AppBarTheme(
      titleSpacing: 0,
      backgroundColor: surfaceContainerLow,
    ),
    textTheme: useSystemFont
        ? ThemeData(
            fontFamilyFallback: ["Noto Color Emoji", "sans", "emoji"],
            brightness: brightness,
          ).textTheme
        : null,
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
  );
}
