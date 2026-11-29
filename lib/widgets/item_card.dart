import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../models/item.dart';
import '../theme.dart';
import 'cover.dart';
import 'pill.dart';

class ItemCard extends StatefulWidget {
  final Item item;
  const ItemCard({super.key, required this.item});

  @override
  State<ItemCard> createState() => _ItemCardState();
}

class _ItemCardState extends State<ItemCard> {
  bool hover = false;

  @override
  Widget build(BuildContext context) {
    final i = widget.item;
    return MouseRegion(
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => context.go('/project/${i.slug}'),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: glass,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: hover ? violet : Colors.white, width: 2),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Stack(clipBehavior: Clip.none, children: [
              Cover(i),
              Positioned(
                left: 20,
                bottom: -26,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: Icon(i.cat.icon, color: plum),
                ),
              ),
            ]),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 38, 20, 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Pill(i.cat.label, bg: i.cat.color.withAlpha(90), fg: plum, border: false),
                  const Spacer(),
                  if (i.year.isNotEmpty)
                    Text(i.year, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: muted)),
                ]),
                const SizedBox(height: 12),
                Text(i.title, style: display(22)),
                const SizedBox(height: 8),
                Text(i.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, height: 1.45, color: muted)),
                const SizedBox(height: 14),
                Wrap(spacing: 6, runSpacing: 6, children: [for (final t in i.tags.take(4)) Pill(t)]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
