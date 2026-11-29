import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/cv.dart';
import '../theme.dart';

class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = 16.0;
      final width = constraints.maxWidth;
      final groupWidth = width >= 960 ? (width - gap) / 2 : width;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final group in skillGroups.entries)
            SizedBox(
              width: groupWidth,
              child: _SkillGroup(title: group.key, skills: group.value),
            ),
        ],
      );
    },
  );
}

class _SkillGroup extends StatelessWidget {
  const _SkillGroup({required this.title, required this.skills});

  final String title;
  final List<(String, String)> skills;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
    decoration: BoxDecoration(
      color: glass,
      borderRadius: cardRadius,
      border: Border.all(color: hairline),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(title, style: display(22))),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 8.0;
            final width = constraints.maxWidth;
            final columns = (width / 81).floor().clamp(1, skills.length);
            final tileWidth = math.min(
              112.0,
              (width - gap * (columns - 1)) / columns,
            );
            return Wrap(
              spacing: gap,
              runSpacing: 12,
              children: [
                for (final (label, image) in skills)
                  SizedBox(
                    width: tileWidth,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          'assets/skills/$image.png',
                          width: 42,
                          height: 42,
                          fit: BoxFit.contain,
                          excludeFromSemantics: true,
                        ),
                        const SizedBox(height: 8),
                        ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 34),
                          child: Text(
                            label,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: plum,
                              height: 1.25,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    ),
  );
}
