import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../data/profile.dart';
import '../models/item.dart';
import '../theme.dart';

class Header extends StatelessWidget {
  const Header({super.key, required this.activePath});

  final String activePath;

  @override
  Widget build(BuildContext context) {
    final destinations = {
      '/': 'CV',
      for (final category in Cat.values) category.path: category.plural,
    };

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide =
            constraints.maxWidth >= 850 &&
            MediaQuery.textScalerOf(context).scale(14) <= 16;
        return Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  style: TextButton.styleFrom(
                    shape: const RoundedRectangleBorder(
                      borderRadius: controlRadius,
                    ),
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
                          width: 32,
                          height: 32,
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
                  label: entry.value,
                  path: entry.key,
                  selected: activePath == entry.key,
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
                style: IconButton.styleFrom(
                  shape: const RoundedRectangleBorder(
                    borderRadius: controlRadius,
                  ),
                ),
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
                tooltip: 'Open navigation',
                icon: const Icon(Icons.menu, color: plum),
                initialValue: activePath,
                onSelected: (path) => context.go(path),
                itemBuilder: (context) => [
                  for (final entry in destinations.entries)
                    PopupMenuItem(
                      value: entry.key,
                      textStyle: GoogleFonts.nunito(
                        fontWeight: FontWeight.w700,
                        color: plum,
                      ),
                      child: Text(entry.value),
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
    this.icon,
  });

  final String label, path;
  final bool selected;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: TextButton(
      onPressed: () => context.go(path),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 11),
        foregroundColor: selected ? plum : muted,
        backgroundColor: selected ? violet.withAlpha(28) : null,
        shape: const RoundedRectangleBorder(borderRadius: controlRadius),
        textStyle: GoogleFonts.nunito(
          fontSize: 14,
          fontWeight: FontWeight.w800,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 5)],
          Text(label),
        ],
      ),
    ),
  );
}
