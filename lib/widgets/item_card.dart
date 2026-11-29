import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/item.dart';
import '../theme.dart';
import 'cover.dart';
import 'entry_surface.dart';
import 'item_avatar.dart';
import 'item_tags.dart';
import 'pill.dart';
import 'project_status_badge.dart';

class ItemCard extends StatelessWidget {
  const ItemCard({super.key, required this.item, required this.originLabel});

  final Item item;
  final String originLabel;

  @override
  Widget build(BuildContext context) {
    const summarySize = 15.0;
    final avatarOnCover = item.cover == null && item.hasAvatar;
    final textScale = MediaQuery.textScalerOf(context);
    final copyHeight =
        (2 * textScale.scale(22) * 1.2).ceilToDouble() +
        (2 * textScale.scale(summarySize) * 1.45).ceilToDouble() +
        12;
    return EntrySurface(
      onTap: () => context.push(item.path, extra: originLabel),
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
              if (item.status case final status?)
                Positioned(
                  top: 12,
                  right: 12,
                  left: 12,
                  child: Align(
                    alignment: Alignment.topRight,
                    child: ProjectStatusBadge(status),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 38, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Pill(
                        item.cat.label,
                        bg: item.cat.color.withAlpha(105),
                        fg: plum,
                        border: false,
                        singleLine: true,
                      ),
                    ),
                    if (item.year.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          item.year,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: labelSize,
                            height: 1.25,
                            fontWeight: FontWeight.w700,
                            color: muted,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: copyHeight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: display(22).copyWith(height: 1.2),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.summary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: summarySize,
                          height: 1.45,
                          color: muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ItemTags(item.tags.take(4), reserveTwoLines: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
