import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/item.dart';
import '../theme.dart';
import 'cover.dart';
import 'entry_surface.dart';
import 'item_avatar.dart';
import 'item_tags.dart';
import 'pill.dart';

class ItemCard extends StatelessWidget {
  const ItemCard({super.key, required this.item});

  final Item item;

  @override
  Widget build(BuildContext context) {
    final avatarOnCover = item.cover == null && item.hasAvatar;
    return EntrySurface(
      onTap: () => context.go(item.path),
      builder: (context, hovered) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Cover(
                item,
                hovered: hovered,
                child: avatarOnCover
                    ? Center(child: ItemAvatar(item, size: 96))
                    : null,
              ),
              if (!avatarOnCover)
                Positioned(left: 20, bottom: -26, child: ItemAvatar(item)),
            ],
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, avatarOnCover ? 18 : 38, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Pill(
                      item.cat.label,
                      bg: item.cat.color.withAlpha(105),
                      fg: plum,
                      border: false,
                    ),
                    if (item.year.isNotEmpty)
                      Text(
                        item.year,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: muted,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(item.title, style: display(22)),
                const SizedBox(height: 8),
                Text(
                  item.summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.45,
                    color: muted,
                  ),
                ),
                const SizedBox(height: 14),
                ItemTags(item.tags.take(4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
