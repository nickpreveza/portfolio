import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../data/profile.dart';
import '../models/item.dart';
import '../theme.dart';

const _buttonShape = RoundedRectangleBorder(borderRadius: controlRadius);

class Header extends StatelessWidget {
  const Header({super.key, required this.activePath});

  final String activePath;

  @override
  Widget build(BuildContext context) {
    final destinations = {
      '/': (label: 'CV', icon: Icons.description_outlined),
      for (final category in Cat.values)
        category.path: (label: category.plural, icon: category.icon),
    };

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide =
            constraints.maxWidth >= 1000 &&
            MediaQuery.textScalerOf(context).scale(16) <= 17;
        final iconButtonStyle = IconButton.styleFrom(
          shape: _buttonShape,
          minimumSize: const Size.square(48),
          visualDensity: VisualDensity.standard,
        );
        return Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  style: TextButton.styleFrom(
                    shape: _buttonShape,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 8,
                    ),
                  ),
                  onPressed: () => context.go('/'),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          'assets/logo.png',
                          width: 36,
                          height: 36,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Flexible(
                        child: Text(
                          name,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.nunito(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: plum,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (wide)
              for (final entry in destinations.entries)
                _NavButton(
                  label: entry.value.label,
                  path: entry.key,
                  selected: activePath == entry.key,
                  icon: entry.value.icon,
                ),
            const SizedBox(width: 8),
            if (wide)
              _NavButton(
                label: 'Search',
                path: '/search',
                selected: activePath == '/search',
                icon: Icons.search,
              )
            else ...[
              IconButton(
                style: iconButtonStyle,
                tooltip: 'Search portfolio',
                onPressed: () => context.go('/search'),
                icon: const Icon(Icons.search),
                color: activePath == '/search' ? violet : plum,
                isSelected: activePath == '/search',
              ),
              PopupMenuButton<String>(
                shape: const RoundedRectangleBorder(
                  borderRadius: controlRadius,
                ),
                clipBehavior: Clip.antiAlias,
                style: iconButtonStyle,
                tooltip: 'Open navigation',
                icon: const Icon(Icons.menu, color: plum),
                initialValue: activePath,
                onSelected: (path) => context.go(path),
                itemBuilder: (context) => [
                  for (final entry in destinations.entries)
                    PopupMenuItem(
                      value: entry.key,
                      textStyle: GoogleFonts.nunito(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: plum,
                      ),
                      child: Row(
                        children: [
                          Icon(entry.value.icon, color: plum, size: 18),
                          const SizedBox(width: 10),
                          Text(entry.value.label),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.label,
    required this.path,
    required this.selected,
    required this.icon,
  });

  final String label, path;
  final bool selected;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: TextButton(
      onPressed: () => context.go(path),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        minimumSize: const Size(0, 48),
        visualDensity: VisualDensity.standard,
        foregroundColor: selected ? plum : muted,
        backgroundColor: selected ? violet.withAlpha(28) : null,
        shape: _buttonShape,
        textStyle: GoogleFonts.nunito(
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [Icon(icon, size: 18), const SizedBox(width: 6), Text(label)],
      ),
    ),
  );
}
