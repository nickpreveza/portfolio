import 'package:material_ui/material_ui.dart';

import '../models/item.dart';
import 'item_card.dart';

class ItemGrid extends StatelessWidget {
  const ItemGrid({super.key, required this.items, this.maxColumns = 3});

  final Iterable<Item> items;
  final int maxColumns;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 20.0;
        final width = constraints.maxWidth;
        final columns =
            (width >= 860
                    ? 3
                    : width >= 550
                    ? 2
                    : 1)
                .clamp(1, maxColumns);
        final cardWidth = (width - (columns - 1) * spacing) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in items)
              SizedBox(
                width: cardWidth,
                child: ItemCard(item: item),
              ),
          ],
        );
      },
    );
  }
}
