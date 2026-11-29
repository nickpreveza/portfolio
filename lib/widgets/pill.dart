import 'package:material_ui/material_ui.dart';
import '../theme.dart';

class Pill extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;
  final bool border;
  const Pill(this.text, {super.key, this.bg = glass, this.fg = muted, this.border = true});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: border ? Border.all(color: hairline) : null,
        ),
        child: Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg)),
      );
}
