import 'package:material_ui/material_ui.dart';

/// Warna merek NusAR (sama dengan `:root` di globals.css versi web).
class Brand {
  Brand._();

  static const background = Color(0xFFFFFDFA);
  static const foreground = Color(0xFF18333A);
  static const primary = Color(0xFF18A7A2);
  static const muted = Color(0xFF668087);
  static const border = Color(0xFFE6EFEE);
  static const navy = Color(0xFF123D75);
  static const teal = Color(0xFF18A7A2);
  static const ink = Color(0xFF18333A);
  static const cream = Color(0xFFFFFDFA);
  static const tocNavy = Color(0xFF173B63);
  static const tocBlue = Color(0xFF3B91CA);
  static const tocGreen = Color(0xFF7FBE5B);
  static const tocOrange = Color(0xFFF2A329);
}

/// Subset palet Tailwind yang dipakai halaman web, agar warnanya identik.
class Tw {
  Tw._();

  static const slate50 = Color(0xFFF8FAFC);
  static const slate100 = Color(0xFFF1F5F9);
  static const slate200 = Color(0xFFE2E8F0);
  static const slate300 = Color(0xFFCBD5E1);
  static const slate400 = Color(0xFF94A3B8);
  static const slate500 = Color(0xFF64748B);
  static const slate600 = Color(0xFF475569);
  static const slate700 = Color(0xFF334155);
  static const slate800 = Color(0xFF1E293B);

  static const gray50 = Color(0xFFF9FAFB);
  static const gray100 = Color(0xFFF3F4F6);
  static const gray200 = Color(0xFFE5E7EB);
  static const gray300 = Color(0xFFD1D5DB);
  static const gray400 = Color(0xFF9CA3AF);
  static const gray500 = Color(0xFF6B7280);
  static const gray600 = Color(0xFF4B5563);
  static const gray700 = Color(0xFF374151);
  static const gray800 = Color(0xFF1F2937);

  static const teal100 = Color(0xFFCCFBF1);
  static const teal500 = Color(0xFF14B8A6);
  static const teal600 = Color(0xFF0D9488);
  static const teal700 = Color(0xFF0F766E);
  static const teal800 = Color(0xFF115E59);

  static const blue50 = Color(0xFFEFF6FF);
  static const blue100 = Color(0xFFDBEAFE);
  static const blue200 = Color(0xFFBFDBFE);
  static const blue400 = Color(0xFF60A5FA);
  static const blue500 = Color(0xFF3B82F6);
  static const blue600 = Color(0xFF2563EB);
  static const blue900 = Color(0xFF1E3A8A);

  static const red50 = Color(0xFFFEF2F2);
  static const red100 = Color(0xFFFEE2E2);
  static const red400 = Color(0xFFF87171);
  static const red500 = Color(0xFFEF4444);
  static const red600 = Color(0xFFDC2626);
  static const red900 = Color(0xFF7F1D1D);
  static const red950 = Color(0xFF450A0A);

  static const amber50 = Color(0xFFFFFBEB);
  static const amber100 = Color(0xFFFEF3C7);
  static const amber300 = Color(0xFFFCD34D);
  static const amber400 = Color(0xFFFBBF24);
  static const amber500 = Color(0xFFF59E0B);
  static const amber600 = Color(0xFFD97706);
  static const amber700 = Color(0xFFB45309);
  static const amber900 = Color(0xFF78350F);

  static const orange50 = Color(0xFFFFF7ED);
  static const orange400 = Color(0xFFFB923C);
  static const orange500 = Color(0xFFF97316);
  static const orange600 = Color(0xFFEA580C);

  static const green50 = Color(0xFFF0FDF4);
  static const green500 = Color(0xFF22C55E);
  static const green600 = Color(0xFF16A34A);

  static const emerald50 = Color(0xFFECFDF5);
  static const emerald300 = Color(0xFF6EE7B7);
  static const emerald400 = Color(0xFF34D399);
  static const emerald500 = Color(0xFF10B981);
  static const emerald600 = Color(0xFF059669);
  static const emerald900 = Color(0xFF064E3B);
  static const emerald950 = Color(0xFF022C22);

  static const cyan50 = Color(0xFFECFEFF);
  static const cyan400 = Color(0xFF22D3EE);
  static const cyan500 = Color(0xFF06B6D4);
  static const cyan600 = Color(0xFF0891B2);
  static const cyan950 = Color(0xFF083344);

  static const sky100 = Color(0xFFE0F2FE);
  static const sky400 = Color(0xFF38BDF8);
  static const sky500 = Color(0xFF0EA5E9);
  static const sky700 = Color(0xFF0369A1);

  static const stone300 = Color(0xFFD6D3D1);
  static const stone600 = Color(0xFF57534E);
  static const stone700 = Color(0xFF44403C);
  static const stone900 = Color(0xFF1C1917);

  static const indigo500 = Color(0xFF6366F1);
  static const indigo600 = Color(0xFF4F46E5);
  static const purple200 = Color(0xFFE9D5FF);
  static const purple500 = Color(0xFFA855F7);
  static const yellow300 = Color(0xFFFDE047);
  static const yellow400 = Color(0xFFFACC15);
}

/// Bayangan `shadow-sm` Tailwind.
const List<BoxShadow> shadowSm = [BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1))];

/// Bayangan `shadow-md` Tailwind.
const List<BoxShadow> shadowMd = [
  BoxShadow(color: Color(0x1A000000), blurRadius: 6, offset: Offset(0, 4), spreadRadius: -1),
  BoxShadow(color: Color(0x1A000000), blurRadius: 4, offset: Offset(0, 2), spreadRadius: -2),
];

/// Bayangan `shadow-lg` Tailwind.
const List<BoxShadow> shadowLg = [
  BoxShadow(color: Color(0x1A000000), blurRadius: 15, offset: Offset(0, 10), spreadRadius: -3),
  BoxShadow(color: Color(0x1A000000), blurRadius: 6, offset: Offset(0, 4), spreadRadius: -4),
];

/// Bayangan berwarna (mis. `shadow-lg shadow-blue-200`).
List<BoxShadow> coloredShadow(Color color) => [
      BoxShadow(color: color, blurRadius: 15, offset: const Offset(0, 10), spreadRadius: -3),
      BoxShadow(color: color, blurRadius: 6, offset: const Offset(0, 4), spreadRadius: -4),
    ];
