import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../data/project_media.dart';
import '../models/item.dart';
import '../theme.dart';
import '../widgets/item_avatar.dart';
import '../widgets/item_tags.dart';
import '../widgets/link_text.dart';
import '../widgets/pill.dart';
import '../widgets/project_gallery.dart';
import '../widgets/project_presentation.dart';
import '../widgets/shell.dart';

class ItemPage extends StatelessWidget {
  final Item item;
  const ItemPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final i = item;
    final media = mediaByProject[i.slug] ?? const <ProjectMedia>[];
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Shell(
      activePath: i.cat.path,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton.icon(
            onPressed: () => context.go(i.cat.path),
            icon: const Icon(Icons.arrow_back, size: 18),
            label: Text('Back to ${i.cat.plural.toLowerCase()}'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (i.hasAvatar) ...[
                ItemAvatar(i, size: compact ? 56 : 72),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(i.title, style: display(compact ? 36 : 48)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Pill(
                i.cat.label,
                bg: i.cat.color.withAlpha(90),
                fg: plum,
                border: false,
              ),
              if (i.year.isNotEmpty) Pill(i.year),
              Pill(i.role),
              if (i.badge != null)
                Pill(i.badge!, bg: yellow, fg: plum, border: false),
            ],
          ),
          const SizedBox(height: 12),
          ItemTags(i.tags),
          const SizedBox(height: 18),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Text(
              i.summary,
              style: const TextStyle(color: muted, fontSize: 18, height: 1.55),
            ),
          ),
          if (i.link != null || i.supportingLinks.isNotEmpty) ...[
            const SizedBox(height: 20),
            Wrap(
              spacing: 20,
              runSpacing: 12,
              children: [
                if (i.link != null) LinkText(i.linkLabel, i.link!),
                for (final link in i.supportingLinks.entries)
                  LinkText(link.key, link.value),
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
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Text(
                      e.value,
                      style: const TextStyle(fontSize: 18, height: 1.6),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
