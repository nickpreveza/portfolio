import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class EntrySurface extends StatefulWidget {
  const EntrySurface({super.key, required this.onTap, required this.builder});

  final VoidCallback onTap;
  final Widget Function(BuildContext context, bool hovered) builder;

  @override
  State<EntrySurface> createState() => _EntrySurfaceState();
}

class _EntrySurfaceState extends State<EntrySurface> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    const shape = RoundedRectangleBorder(borderRadius: cardRadius);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 260);
    return AnimatedContainer(
      duration: duration,
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        borderRadius: cardRadius,
        boxShadow: [
          BoxShadow(
            color: plum.withAlpha(_hovered ? 38 : 12),
            blurRadius: _hovered ? 24 : 7,
            offset: Offset(0, _hovered ? 10 : 2),
          ),
        ],
      ),
      child: Material(
        shape: shape,
        clipBehavior: Clip.antiAlias,
        color: _hovered ? const Color(0xFFFFFBFE) : glass,
        animationDuration: duration,
        child: AnimatedContainer(
          duration: duration,
          foregroundDecoration: BoxDecoration(
            borderRadius: cardRadius,
            border: Border.all(
              color: _focused
                  ? violet
                  : _hovered
                  ? violet.withAlpha(135)
                  : hairline,
              width: _focused ? 2 : 1,
            ),
          ),
          child: InkWell(
            customBorder: shape,
            mouseCursor: SystemMouseCursors.click,
            hoverColor: Colors.transparent,
            focusColor: Colors.transparent,
            onTap: widget.onTap,
            onHover: (value) => setState(() => _hovered = value),
            onFocusChange: (value) => setState(() => _focused = value),
            child: widget.builder(context, _hovered),
          ),
        ),
      ),
    );
  }
}
