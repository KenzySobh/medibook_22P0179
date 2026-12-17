import 'dart:ui' show PointMode, lerpDouble;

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

/// An [OutlineInputBorder] drawn with dots instead of a solid line.
class DottedInputBorder extends OutlineInputBorder {
  const DottedInputBorder({
    super.borderSide,
    super.borderRadius,
    super.gapPadding,
  });

  static const double _dotSpacing = 5;

  // Flutter copies and animates borders (focus, error), so these must return
  // a dotted border too.
  @override
  DottedInputBorder copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
    double? gapPadding,
  }) => DottedInputBorder(
    borderSide: borderSide ?? this.borderSide,
    borderRadius: borderRadius ?? this.borderRadius,
    gapPadding: gapPadding ?? this.gapPadding,
  );

  @override
  DottedInputBorder scale(double t) => DottedInputBorder(
    borderSide: borderSide.scale(t),
    borderRadius: borderRadius * t,
    gapPadding: gapPadding * t,
  );

  static DottedInputBorder _lerp(
    DottedInputBorder a,
    DottedInputBorder b,
    double t,
  ) => DottedInputBorder(
    borderSide: BorderSide.lerp(a.borderSide, b.borderSide, t),
    borderRadius: BorderRadius.lerp(a.borderRadius, b.borderRadius, t)!,
    gapPadding: b.gapPadding,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) =>
      a is DottedInputBorder ? _lerp(a, this, t) : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      b is DottedInputBorder ? _lerp(this, b, t) : super.lerpTo(b, t);

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0.0,
    double gapPercentage = 0.0,
    TextDirection? textDirection,
  }) {
    if (borderSide.style == BorderStyle.none) return;

    final outline = borderRadius.toRRect(rect).deflate(borderSide.width / 2);

    // The space on the top edge where the floating label sits.
    var gapLeft = 0.0;
    var gapRight = 0.0;
    if (gapStart != null && gapExtent > 0 && gapPercentage > 0) {
      final width = lerpDouble(0, gapExtent + gapPadding * 2, gapPercentage)!;
      gapLeft =
          rect.left +
          (textDirection == TextDirection.rtl
              ? gapStart + gapPadding - width
              : gapStart - gapPadding);
      gapRight = gapLeft + width;
    }

    final dots = <Offset>[];
    for (final metric in (Path()..addRRect(outline)).computeMetrics()) {
      final count = (metric.length / _dotSpacing).round();
      for (var i = 0; i < count; i++) {
        final dot = metric
            .getTangentForOffset(metric.length * i / count)!
            .position;
        final onTopEdge = dot.dy < outline.top + 1;
        if (onTopEdge && dot.dx > gapLeft && dot.dx < gapRight) continue;
        dots.add(dot);
      }
    }
    canvas.drawPoints(
      PointMode.points,
      dots,
      Paint()
        ..color = borderSide.color
        ..strokeWidth = borderSide.width + 1
        ..strokeCap = StrokeCap.round,
    );
  }
}

ThemeData buildTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: kPrimary,
    primary: kPrimary,
    error: kError,
  );
  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(8),
  );
  final inputBorder = DottedInputBorder(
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
