import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'pill.dart';

class ItemTags extends StatelessWidget {
  const ItemTags(this.tags, {super.key, this.reserveTwoLines = false});

  final Iterable<String> tags;
  final bool reserveTwoLines;

  @override
  Widget build(BuildContext context) {
    const spacing = 6.0;
    if (!reserveTwoLines) {
      return Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: [for (final tag in tags) Pill(tag)],
      );
    }

    final rowHeight =
        (MediaQuery.textScalerOf(context).scale(labelSize) * 1.25)
            .ceilToDouble() +
        11;
    return ClipRect(
      child: SizedBox(
        height: 2 * rowHeight + spacing,
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minHeight: 0,
          maxHeight: double.infinity,
          child: Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: [
              for (final tag in tags)
                SizedBox(height: rowHeight, child: Pill(tag, singleLine: true)),
            ],
          ),
        ),
      ),
    );
  }
}
