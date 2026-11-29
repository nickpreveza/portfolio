import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../data/items.dart';
import '../data/project_media.dart';
import '../models/item.dart';
import '../theme.dart';
import '../widgets/item_avatar.dart';
import '../widgets/item_tags.dart';
import '../widgets/pill.dart';
import '../widgets/project_action.dart';
import '../widgets/project_gallery.dart';
import '../widgets/project_status_badge.dart';
import '../widgets/project_presentation.dart';
import '../widgets/shell.dart';

class ItemPage extends StatelessWidget {
  final Item item;
  final String? originLabel;
  const ItemPage({super.key, required this.item, this.originLabel});

  @override
  Widget build(BuildContext context) {
    final i = item;
    final media = mediaByProject[i.slug] ?? const <ProjectMedia>[];
    final compact = MediaQuery.sizeOf(context).width < 600;
    final backDestination = context.canPop()
        ? originLabel
        : i.cat.plural.toLowerCase();
    return Shell(
      activePath: i.cat.path,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton.icon(
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(i.cat.path);
              }
            },
            icon: const Icon(Icons.arrow_back, size: 18),
            label: Text(
              backDestination == null ? 'Back' : 'Back to $backDestination',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (i.hasAvatar) ...[
                ItemAvatar(i, size: compact ? 56 : 72),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Wrap(
                  spacing: 14,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(i.title, style: display(compact ? 36 : 48)),
                    ),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        Pill(
                          i.cat.label,
                          bg: i.cat.color.withAlpha(90),
                          fg: plum,
                          border: false,
                        ),
                        if (i.year.isNotEmpty) Pill(i.year),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ItemTags(i.tags),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                i.role,
                style: const TextStyle(
                  color: plum,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (i.status case final status?) ProjectStatusBadge(status),
              if (i.note case final note?) Pill(note),
            ],
          ),
          const SizedBox(height: 18),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: readingWidth),
            child: Text(i.summary, style: bodyCopy),
          ),
          if (i.link != null || i.supportingLinks.isNotEmpty) ...[
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                if (i.link case final link?)
                  ProjectAction(i.linkLabel, link, primary: true),
                for (final link in i.supportingLinks.entries)
                  ProjectAction(link.key, link.value),
              ],
            ),
          ],
          if (i.cover != null || media.isNotEmpty) ...[
            const SizedBox(height: 24),
            ProjectGallery(
              title: i.title,
              cover: i.cover,
              isWordmark: i.cat == Cat.workshop,
              media: media,
            ),
          ],
          if (i.presentationUrl case final url?) ...[
            const SizedBox(height: 32),
            ProjectPresentation(title: i.title, embedUrl: url),
          ],
          for (final e in i.sections.entries)
            Padding(
              padding: const EdgeInsets.only(top: 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(e.key, style: display(24)),
                  ),
                  const SizedBox(height: 10),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: readingWidth),
                    child: Text(e.value, style: bodyCopy),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
