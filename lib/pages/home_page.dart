import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/cv.dart';
import '../data/items.dart';
import '../data/profile.dart';
import '../theme.dart';
import '../widgets/entry_surface.dart';
import '../widgets/item_avatar.dart';
import '../widgets/item_grid.dart';
import '../widgets/pill.dart';
import '../widgets/project_action.dart';
import '../widgets/project_status_badge.dart';
import '../widgets/shell.dart';
import '../widgets/skills_section.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final sections = {
    if (skillGroups.isNotEmpty) 'Skills': GlobalKey(),
    'Active project': GlobalKey(),
    'Experience': GlobalKey(),
    'Selected work': GlobalKey(),
    'Education': GlobalKey(),
  };

  @override
  Widget build(BuildContext context) {
    final active = itemsBySlug[activeProjectSlug]!;
    return Shell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Introduction(),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final section in sections.entries)
                TextButton.icon(
                  onPressed: () {
                    final target = section.value.currentContext;
                    if (target != null) {
                      Scrollable.ensureVisible(
                        target,
                        alignment: .02,
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 280),
                        curve: Curves.easeOut,
                      );
                    }
                  },
                  icon: const Icon(Icons.arrow_downward, size: 16),
                  label: Text(section.key),
                ),
            ],
          ),
          const SizedBox(height: 34),
          if (skillGroups.isNotEmpty) ...[
            _SectionTitle('Skills', key: sections['Skills']),
            const SizedBox(height: 16),
            const SkillsSection(),
            const SizedBox(height: 44),
          ],
          _SectionTitle('Active project', key: sections['Active project']),
          const SizedBox(height: 16),
          EntrySurface(
            onTap: () => context.push(active.path, extra: 'Active project'),
            builder: (context, hovered) => ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 12,
              ),
              leading: ItemAvatar(active, size: 48),
              title: Text(active.title, style: display(23)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: readingWidth),
                      child: Text(active.summary, style: bodyCopy),
                    ),
                    if (active.status != null || active.note != null)
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (active.status case final status?)
                            ProjectStatusBadge(status),
                          if (active.note case final note?) Pill(note),
                        ],
                      ),
                  ],
                ),
              ),
              trailing: Icon(
                Icons.arrow_forward,
                color: hovered ? violet : muted,
              ),
            ),
          ),
          const SizedBox(height: 44),
          _SectionTitle('Experience', key: sections['Experience']),
          const SizedBox(height: 16),
          for (final job in experience)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _CvEntry(
                title: job.organization,
                subtitle: job.role,
                period: job.period,
                description: job.summary,
                projectSlugs: job.projects,
                originLabel: 'Experience',
              ),
            ),
          const SizedBox(height: 44),
          _SectionTitle('Selected work', key: sections['Selected work']),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: readingWidth),
            child: const Text(
              'Project 4X and Museum.exe earned Jury Spotlight recognition at the Gotland Game Conference. For Homeseek, I prototyped early gameplay mechanics.',
              style: bodyCopy,
            ),
          ),
          const SizedBox(height: 16),
          ItemGrid(
            originLabel: 'Selected work',
            items: newestFirst([
              itemsBySlug['museum-exe']!,
              itemsBySlug['project-4x']!,
              itemsBySlug['homeseek']!,
            ]),
          ),
          const SizedBox(height: 14),
          TextButton.icon(
            onPressed: () => context.go('/games'),
            icon: const Icon(Icons.arrow_forward, size: 18),
            label: const Text('Browse all games'),
          ),
          const SizedBox(height: 44),
          _SectionTitle('Education', key: sections['Education']),
          const SizedBox(height: 16),
          for (final study in education)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _CvEntry(
                title: study.institution,
                subtitle: study.degree,
                period: study.period,
                description: study.detail,
                originLabel: 'Education',
                projectSlugs: study.projects,
              ),
            ),
        ],
      ),
    );
  }
}

class _Introduction extends StatelessWidget {
  const _Introduction();

  @override
  Widget build(BuildContext context) {
    final secondaryButtonStyle = OutlinedButton.styleFrom(
      foregroundColor: Colors.white,
      side: const BorderSide(color: Color(0x80FFFFFF)),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 720;
        final portrait = ClipRRect(
          borderRadius: BorderRadius.circular(wide ? 32 : 20),
          child: Image.asset(
            'assets/logo.png',
            width: wide ? 174 : 72,
            height: wide ? 174 : 72,
            fit: BoxFit.cover,
          ),
        );
        return Container(
          padding: EdgeInsets.all(wide ? 38 : 22),
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [plum, Color(0xFF5F355F)],
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!wide) ...[portrait, const SizedBox(height: 16)],
                    Semantics(
                      header: true,
                      child: Text(
                        name,
                        style: display(wide ? 56 : 37)
                            .copyWith(color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      professionalTitle,
                      style: TextStyle(
                        color: yellow,
                        fontSize: wide ? 23 : 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: readingWidth),
                      child: Text(
                        intro,
                        style: bodyCopy.copyWith(
                          color: const Color(0xFFF6E8F3),
                        ),
                      ),
                    ),
                    const SizedBox(height: 21),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        ProjectAction(
                          'Download CV (PDF)',
                          'cv.pdf',
                          primary: true,
                          style: FilledButton.styleFrom(
                            backgroundColor: yellow,
                            foregroundColor: plum,
                          ),
                        ),
                        ProjectAction(
                          'LinkedIn',
                          linkedInUrl,
                          style: secondaryButtonStyle,
                        ),
                        ProjectAction(
                          'Contact',
                          'mailto:$email',
                          style: secondaryButtonStyle,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (wide) ...[const SizedBox(width: 44), portrait],
            ],
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) =>
      Semantics(header: true, child: Text(title, style: display(33)));
}

class _CvEntry extends StatelessWidget {
  const _CvEntry({
    required this.title,
    required this.subtitle,
    required this.period,
    required this.description,
    this.projectSlugs = const [],
    required this.originLabel,
  });

  final String title, subtitle, period, description;
  final List<String> projectSlugs;
  final String originLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: glass,
        border: Border.all(color: Colors.white),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 6,
            children: [
              Text(title, style: display(24)),
              Pill(period),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(
              color: plum,
              fontSize: 17,
              height: 1.35,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 9),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: readingWidth),
            child: Text(description, style: bodyCopy),
          ),
          if (projectSlugs.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final item in newestFirst(
                  projectSlugs.map((slug) => itemsBySlug[slug]!),
                ))
                  TextButton.icon(
                    onPressed: () =>
                        context.push(item.path, extra: originLabel),
                    icon: ItemAvatar(item, size: 24),
                    label: Text(
                      item.title,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
