import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

// ---------- Palette: avatar + CV (peach, pink, lavender, plum, glasses yellow) ----------
const plum = Color(0xFF3B1D33);
const muted = Color(0xFF7A6674);
const violet = Color(0xFF7C4DBA);
const yellow = Color(0xFFFFE873);
const glass = Color(0xB3FFFFFF);
const hairline = Color(0x293B1D33);
const cardRadius = BorderRadius.all(Radius.circular(24));
const controlRadius = BorderRadius.all(Radius.circular(12));
const pageBackground = BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFF4EF), Color(0xFFF6EAF8)],
  ),
);

TextStyle display(double size) => GoogleFonts.bricolageGrotesque(
  fontSize: size,
  fontWeight: FontWeight.w800,
  height: 1.05,
  color: plum,
);
