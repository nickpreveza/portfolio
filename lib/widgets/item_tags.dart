import 'package:material_ui/material_ui.dart';

import 'pill.dart';

class ItemTags extends StatelessWidget {
  const ItemTags(this.tags, {super.key});

  final Iterable<String> tags;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [for (final tag in tags) Pill(tag)],
  );
}
