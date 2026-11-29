import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/items.dart';
import '../models/item.dart';
import '../theme.dart';
import '../widgets/entry_surface.dart';
import '../widgets/item_avatar.dart';
import '../widgets/item_grid.dart';
import '../widgets/item_tags.dart';
import '../widgets/pill.dart';
import '../widgets/project_status_badge.dart';
import '../widgets/shell.dart';

class CollectionPage extends StatelessWidget {
  const CollectionPage({super.key, required this.category});

  final Cat category;

  @override
  Widget build(BuildContext context) {
    final collection = chronologicalItems.where((item) => item.cat == category);
    final description = switch (category) {
      Cat.game => 'Studio titles, university projects, and independent games.',
      Cat.jam =>
        'Game jam entries, early experiments, and gameplay prototypes.',
      Cat.art => 'Pixel art sketches and visual studies.',
      Cat.side =>
        'Web tools and independent projects outside game development.',
      Cat.workshop => 'Programming and game development workshops.',
    };

    return Shell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(category.collectionTitle, style: display(48)),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: const TextStyle(color: muted, fontSize: 17, height: 1.5),
          ),
          const SizedBox(height: 26),
          if (category == Cat.game ||
              category == Cat.jam ||
              category == Cat.art)
            ItemGrid(items: collection, originLabel: category.plural)
          else
            for (final item in collection)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _CollectionEntry(item: item),
              ),
        ],
      ),
    );
  }
}

class _CollectionEntry extends StatelessWidget {
  const _CollectionEntry({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context) => EntrySurface(
    onTap: () => context.push(item.path, extra: item.cat.plural),
    builder: (context, hovered) => ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      leading: ItemAvatar(item, size: 44),
      title: Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(item.title, style: display(23)),
          if (item.year.isNotEmpty) Pill(item.year),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 6),
          Text(item.summary, style: const TextStyle(color: muted, height: 1.4)),
          if (item.status != null || item.note != null) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (item.status case final status?) ProjectStatusBadge(status),
                if (item.note case final note?) Pill(note),
              ],
            ),
          ],
          const SizedBox(height: 9),
          ItemTags(item.tags),
        ],
      ),
      trailing: Icon(
        Icons.arrow_forward,
        color: hovered ? violet : muted,
        size: 22,
      ),
    ),
  );
}
