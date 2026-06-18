// ─────────────────────────────────────────────────────────────────
// AppTextStyles — Plan B type system
// Display:  Bebas Neue (brutalist headers)
// Body:     Space Grotesk (readable body)
// Data:     JetBrains Mono (numbers, labels, terminal UI)
// ─────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';

abstract class AppTextStyles {
  // ── BEBAS NEUE — Display ─────────────────────────────────────────
  static const _bebas = 'BebasNeue';
  static TextStyle display1(Color color) => TextStyle(
    fontFamily: _bebas, fontSize: 48, letterSpacing: 0.04 * 48,
    color: color, height: 0.95,
  );
  static TextStyle display2(Color color) => TextStyle(
    fontFamily: _bebas, fontSize: 34, letterSpacing: 0.04 * 34,
    color: color, height: 1.0,
  );
  static TextStyle display3(Color color) => TextStyle(
    fontFamily: _bebas, fontSize: 28, letterSpacing: 0.02 * 28,
    color: color, height: 1.0,
  );

  // ── SPACE GROTESK — Body ─────────────────────────────────────────
  static const _grotesk = 'SpaceGrotesk';
  static TextStyle body1(Color color) => TextStyle(
    fontFamily: _grotesk, fontSize: 14, fontWeight: FontWeight.w500,
    color: color, height: 1.55,
  );
  static TextStyle body2(Color color) => TextStyle(
    fontFamily: _grotesk, fontSize: 12, fontWeight: FontWeight.w500,
    color: color, height: 1.5,
  );
  static TextStyle label(Color color) => TextStyle(
    fontFamily: _grotesk, fontSize: 13, fontWeight: FontWeight.w600,
    color: color,
  );

  // ── JETBRAINS MONO — Terminal / Data ─────────────────────────────
  static const _mono = 'JetBrainsMono';
  static TextStyle mono(Color color, {double size = 11}) => TextStyle(
    fontFamily: _mono, fontSize: size, fontWeight: FontWeight.w400,
    color: color, letterSpacing: 0.08 * size,
  );
  static TextStyle monoSm(Color color) => mono(color, size: 9);
  static TextStyle monoMd(Color color) => mono(color, size: 11);
  static TextStyle monoLg(Color color) => mono(color, size: 14);
  static TextStyle monoHero(Color color) => TextStyle(
    fontFamily: _mono, fontSize: 22, fontWeight: FontWeight.w700,
    color: color, letterSpacing: -0.02 * 22,
  );
  static TextStyle monoMega(Color color) => TextStyle(
    fontFamily: _mono, fontSize: 36, fontWeight: FontWeight.w700,
    color: color, letterSpacing: -0.03 * 36,
  );

  // ── CTA button ───────────────────────────────────────────────────
  static TextStyle ctaLabel(Color color) => TextStyle(
    fontFamily: _mono, fontSize: 11, fontWeight: FontWeight.w700,
    color: color, letterSpacing: 0.12 * 11,
  );
}