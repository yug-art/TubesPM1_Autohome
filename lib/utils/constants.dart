import 'package:flutter/material.dart';

/// Warna utama aplikasi AutoHome.
const Color kAutoBlue = Color(0xFF0D47A1);

/// Palet pendukung untuk tampilan baru (tetap memakai kAutoBlue sebagai identitas).
const Color kAutoBlueDark = Color(0xFF0A2E66);
const Color kAutoBlueMid = Color(0xFF1565C0);
const Color kAutoBlueLight = Color(0xFFE8F1FF);

/// Aksen: biru-baja hangat untuk CTA sekunder & status.
const Color kAutoAccent = Color(0xFF00A8A0);
const Color kAutoAccentLight = Color(0xFFE2F8F6);
const Color kAutoOrange = Color(0xFFF59E0B);
const Color kAutoOrangeLight = Color(0xFFFFF4E2);

/// Permukaan & teks.
const Color kAppBackground = Color(0xFFF5F7FB);
const Color kSurface = Colors.white;
const Color kTextPrimary = Color(0xFF17233B);
const Color kTextSecondary = Color(0xFF64748B);
const Color kDivider = Color(0xFFE6EBF2);

/// Status.
const Color kSuccess = Color(0xFF16A34A);
const Color kWarning = Color(0xFFF59E0B);
const Color kDanger = Color(0xFFE53935);

/// Bayangan kartu yang lembut.
const List<BoxShadow> kCardShadows = [
  BoxShadow(
    color: Color(0x141B2A4A),
    blurRadius: 14,
    offset: Offset(0, 5),
  ),
];

/// Radius konsisten.
const double kRadiusCard = 16;
const double kRadiusChip = 12;

/// Jarak bawah untuk konten karena bubble tab bar mengambang.
const double kBubbleNavSpace = 108;
