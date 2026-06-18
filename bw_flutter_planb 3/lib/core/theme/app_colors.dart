// ─────────────────────────────────────────────────────────────────
// AppColors — Plan B Design System
// Night: Deep Space OLED + Neon accents
// Day:   Warm Parchment + Ink accents
// ONLY file in the app with hardcoded Color values.
// ─────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';

abstract class AppColors {
  // ── NIGHT PALETTE ────────────────────────────────────────────────
  static const nightVoid   = Color(0xFF02040A);
  static const nightBg1    = Color(0xFF080C18);
  static const nightBg2    = Color(0xFF0D1128);
  static const nightPanel  = Color(0xFF121630);
  static const nightGlass1 = Color(0x0AFFFFFF); // 4% white
  static const nightGlass2 = Color(0x12FFFFFF); // 7% white
  static const nightBord1  = Color(0x0FFFFFFF); // 6% white
  static const nightBord2  = Color(0x1EFFFFFF); // 12% white
  static const nightBord3  = Color(0x38FFFFFF); // 22% white
  static const nightT1     = Color(0xFFF0F4FF);
  static const nightT2     = Color(0xFF8892B0);
  static const nightT3     = Color(0xFF3A4060);

  // ── DAY PALETTE ──────────────────────────────────────────────────
  static const dayCanvas   = Color(0xFFF2EDE6);
  static const dayBg1      = Color(0xFFEDE7DF);
  static const dayBg2      = Color(0xFFE5DFD7);
  static const dayPanel    = Color(0xFFFBF8F4);
  static const dayGlass1   = Color(0xA6FFFFFF); // 65% white
  static const dayGlass2   = Color(0xD1FFFFFF); // 82% white
  static const dayBord1    = Color(0x12000000); // 7% black
  static const dayBord2    = Color(0x1F000000); // 12% black
  static const dayT1       = Color(0xFF16110A);
  static const dayT2       = Color(0xFF5A4F42);
  static const dayT3       = Color(0xFFA89A8A);

  // ── ACCENT — NIGHT (neons) ────────────────────────────────────────
  static const neonCyan    = Color(0xFF00FFFF);
  static const neonLime    = Color(0xFF39FF14);
  static const neonAmber   = Color(0xFFFFAA00);
  static const neonPink    = Color(0xFFFF2D78);
  static const neonBlue    = Color(0xFF4488FF);
  static const neonViolet  = Color(0xFF9B6DFF);

  // ── ACCENT — DAY (ink) ────────────────────────────────────────────
  static const inkBlue     = Color(0xFF0055E0);
  static const inkGreen    = Color(0xFF006B2F);
  static const inkAmber    = Color(0xFFB85C00);
  static const inkRed      = Color(0xFFC4001A);
  static const inkViolet   = Color(0xFF5B2DA8);

  // ── SEMANTIC ─────────────────────────────────────────────────────
  // Night
  static const upNight    = Color(0xFF00E676);
  static const downNight  = Color(0xFFFF3D71);
  static const warnNight  = Color(0xFFFFAA00);
  // Day
  static const upDay      = Color(0xFF007A35);
  static const downDay    = Color(0xFFC4001A);
  static const warnDay    = Color(0xFFB85C00);
}