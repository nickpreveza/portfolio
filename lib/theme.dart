import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

const plum = Color(0xFF3B1D33);
const muted = Color(0xFF65515F);
const violet = Color(0xFF7C4DBA);
const yellow = Color(0xFFFFE873);
const glass = Color(0xB3FFFFFF);
const hairline = Color(0x293B1D33);
const cardRadius = BorderRadius.all(Radius.circular(24));
const controlRadius = BorderRadius.all(Radius.circular(12));
const readingWidth = 650.0;
const bodyCopy = TextStyle(color: plum, fontSize: 18, height: 1.5);
const labelSize = 14.0;
const pageBackground = BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFF1D6), Color(0xFFF0E4F7), Color(0xFFE2EDFF)],
    stops: [0, 0.56, 1],
  ),
);

TextStyle display(double size) => GoogleFonts.bricolageGrotesque(
  fontSize: size,
  fontWeight: FontWeight.w800,
  height: 1.2,
  color: plum,
);
