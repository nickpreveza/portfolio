import 'package:material_ui/material_ui.dart';
import '../data/items.dart';
import '../models/item.dart';
import '../theme.dart';
import '../widgets/hero_section.dart';
import '../widgets/item_card.dart';
import '../widgets/pill.dart';
import '../widgets/shell.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Cat? filter;
  String query = '';

  @override
  Widget build(BuildContext context) {
    final q = query.toLowerCase();
    final shown = items.where((i) {
      final inCat = filter == null || i.cat == filter;
      final text = '${i.title} ${i.summary} ${i.tags.join(' ')}'.toLowerCase();
      return inCat && (q.isEmpty || text.contains(q));
    }).toList();

    Widget tab(String label, Cat? cat, int count) {
      final on = filter == cat;
      return InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => filter = cat),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: on ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(label, style: TextStyle(fontWeight: FontWeight.w800, color: on ? plum : muted)),
            const SizedBox(width: 8),
            Pill('$count', bg: on ? violet : const Color(0x143B1D33), fg: on ? Colors.white : muted, border: false),
          ]),
        ),
      );
    }

    return Shell(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const HeroSection(),
      const SizedBox(height: 40),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: glass,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Material(
            color: Colors.transparent,
            child: TextField(
              onChanged: (v) => setState(() => query = v),
              decoration: InputDecoration(
                hintText: 'Search projects, tags or tools...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: const Color(0x80FFFFFF),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(spacing: 4, runSpacing: 4, children: [
            tab('All', null, items.length),
            for (final c in Cat.values)
              tab(c.plural, c, items.where((i) => i.cat == c).length),
          ]),
        ]),
      ),
      const SizedBox(height: 24),
      if (shown.isEmpty)
        const Text('Nothing matches yet. Try another word or tab.', style: TextStyle(color: muted))
      else
        LayoutBuilder(builder: (context, c) {
          final cols = c.maxWidth > 860 ? 3 : (c.maxWidth > 560 ? 2 : 1);
          final w = (c.maxWidth - (cols - 1) * 20) / cols;
          return Wrap(spacing: 20, runSpacing: 20, children: [
            for (final i in shown) SizedBox(width: w, child: ItemCard(item: i)),
          ]);
        }),
    ]));
  }
}
