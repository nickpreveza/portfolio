import 'package:material_ui/material_ui.dart';

import '../data/items.dart';
import '../models/item.dart';
import '../theme.dart';
import '../widgets/item_grid.dart';
import '../widgets/shell.dart';

final _spaces = RegExp(r'\s+');
final _searchIndex = [
  for (final item in chronologicalItems)
    (
      item: item,
      text: [
        item.title,
        item.summary,
        item.role,
        item.cat.label,
        if (item.status case final status?) status.label,
        ?item.note,
        ...item.tags,
      ].join(' ').toLowerCase(),
    ),
];

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _query = TextEditingController();
  Cat? _category;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final terms = _query.text.trim().toLowerCase().split(_spaces);
    final matches = [
      for (final entry in _searchIndex)
        if ((_category == null || entry.item.cat == _category) &&
            terms.every(entry.text.contains))
          entry.item,
    ];

    return Shell(
      buildSlivers: (width) => [
        if (matches.isNotEmpty) ...[
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          SliverItemGrid(items: matches, originLabel: 'Search', width: width),
        ],
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text('Search portfolio', style: display(46)),
          ),
          const SizedBox(height: 22),
          TextField(
            controller: _query,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Search by title, role, or skill',
              labelStyle: const TextStyle(color: muted),
              floatingLabelBehavior: FloatingLabelBehavior.never,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: () => setState(_query.clear),
                      icon: const Icon(Icons.close),
                    ),
              filled: true,
              fillColor: Colors.white,
              hoverColor: const Color(0x087C4DBA),
              border: const OutlineInputBorder(borderRadius: controlRadius),
              enabledBorder: const OutlineInputBorder(
                borderRadius: controlRadius,
                borderSide: BorderSide(color: hairline),
              ),
              focusedBorder: const OutlineInputBorder(
                borderRadius: controlRadius,
                borderSide: BorderSide(color: violet, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final category in <Cat?>[null, ...Cat.values])
                ChoiceChip(
                  shape: const RoundedRectangleBorder(
                    borderRadius: controlRadius,
                  ),
                  side: WidgetStateBorderSide.resolveWith(
                    (states) => states.contains(WidgetState.focused)
                        ? const BorderSide(color: violet, width: 2)
                        : const BorderSide(color: hairline),
                  ),
                  label: Text(category?.plural ?? 'All'),
                  selected: _category == category,
                  onSelected: (selected) =>
                      setState(() => _category = selected ? category : null),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Semantics(
            liveRegion: true,
            child: Text(
              matches.isEmpty
                  ? 'No matches. Try another search or category.'
                  : '${matches.length} ${matches.length == 1 ? 'result' : 'results'}',
              style: const TextStyle(color: muted),
            ),
          ),
        ],
      ),
    );
  }
}
