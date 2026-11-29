import 'package:material_ui/material_ui.dart';

import '../models/item.dart';
import 'item_card.dart';

const _spacing = 20.0;

int _columnsFor(double width) => width >= 860
    ? 3
    : width >= 550
    ? 2
    : 1;

double _cardWidth(double width, int columns) =>
    (width - (columns - 1) * _spacing) / columns;

class ItemGrid extends StatelessWidget {
  const ItemGrid({
    super.key,
    required this.items,
    required this.originLabel,
    this.maxColumns = 3,
  });

  final Iterable<Item> items;
  final String originLabel;
  final int maxColumns;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = _columnsFor(width).clamp(1, maxColumns);
        final cardWidth = _cardWidth(width, columns);
        return Wrap(
          spacing: _spacing,
          runSpacing: _spacing,
          children: [
            for (final item in items)
              SizedBox(
                width: cardWidth,
                child: ItemCard(item: item, originLabel: originLabel),
              ),
          ],
        );
      },
    );
  }
}

class SliverItemGrid extends StatelessWidget {
  const SliverItemGrid({
    super.key,
    required this.items,
    required this.originLabel,
    required this.width,
  });

  final List<Item> items;
  final String originLabel;
  final double width;

  @override
  Widget build(BuildContext context) {
    final columns = _columnsFor(width);
    final cardWidth = _cardWidth(width, columns);

    return SliverList.separated(
      itemCount: (items.length + columns - 1) ~/ columns,
      separatorBuilder: (_, _) => const SizedBox(height: _spacing),
      itemBuilder: (context, row) {
        final start = row * columns;
        final end = (start + columns).clamp(start, items.length);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: _spacing,
          children: [
            for (var index = start; index < end; index++)
              SizedBox(
                key: ValueKey(items[index].slug),
                width: cardWidth,
                child: ItemCard(item: items[index], originLabel: originLabel),
              ),
          ],
        );
      },
    );
  }
}
