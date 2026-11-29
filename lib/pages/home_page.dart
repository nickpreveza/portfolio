import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/cv.dart';
import '../data/items.dart';
import '../data/profile.dart';
import '../theme.dart';
import '../widgets/item_avatar.dart';
import '../widgets/item_grid.dart';
import '../widgets/pill.dart';
import '../widgets/shell.dart';
import '../widgets/skills_section.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final sections = {
    'Skills': GlobalKey(),
    'Experience': GlobalKey(),
    'Selected work': GlobalKey(),
    'Education': GlobalKey(),
  };

  @override
  Widget build(BuildContext context) {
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
          _SectionTitle('Skills', key: sections['Skills']),
          const SizedBox(height: 16),
          const SkillsSection(),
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
              ),
            ),
          const SizedBox(height: 44),
          _SectionTitle('Selected work', key: sections['Selected work']),
          const SizedBox(height: 16),
          ItemGrid(
            maxColumns: 2,
            items: [itemsBySlug['museum-exe']!, itemsBySlug['project-4x']!],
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
                    const Text(
                      intro,
                      style: TextStyle(
                        color: Color(0xFFF6E8F3),
                        fontSize: 16,
                        height: 1.55,
                      ),
                    ),
                    const SizedBox(height: 21),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: () =>
                              launchUrl(Uri.base.resolve('cv.pdf')),
                          icon: const Icon(
                            Icons.file_download_outlined,
                            size: 19,
                          ),
                          label: const Text('Download CV (PDF)'),
                          style: FilledButton.styleFrom(
                            backgroundColor: yellow,
                            foregroundColor: plum,
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => launchUrl(Uri.parse(linkedInUrl)),
                          icon: const Icon(Icons.open_in_new, size: 18),
                          label: const Text('LinkedIn'),
                          style: secondaryButtonStyle,
                        ),
                        OutlinedButton.icon(
                          onPressed: () =>
                              launchUrl(Uri(scheme: 'mailto', path: email)),
                          icon: const Icon(Icons.mail_outline, size: 18),
                          label: const Text('Contact'),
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
  });

  final String title, subtitle, period, description;
  final List<String> projectSlugs;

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
              Text(title, style: display(23)),
              Pill(period),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(color: plum, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 9),
          Text(
            description,
            style: const TextStyle(color: muted, fontSize: 15, height: 1.5),
          ),
          if (projectSlugs.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final item in projectSlugs.map(
                  (slug) => itemsBySlug[slug]!,
                ))
                  TextButton.icon(
                    onPressed: () => context.go(item.path),
                    icon: ItemAvatar(item, size: 24),
                    label: Text(item.title),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
