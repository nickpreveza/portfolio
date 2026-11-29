import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class Pill extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;
  final bool border;
  final bool singleLine;
  const Pill(
    this.text, {
    super.key,
    this.bg = glass,
    this.fg = muted,
    this.border = true,
    this.singleLine = false,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(8),
      border: border ? Border.all(color: hairline) : null,
    ),
    child: Text(
      text,
      maxLines: singleLine ? 1 : null,
      overflow: singleLine ? TextOverflow.ellipsis : null,
      style: TextStyle(
        fontSize: labelSize,
        height: singleLine ? 1.25 : null,
        fontWeight: FontWeight.w700,
        color: fg,
      ),
    ),
  );
}
