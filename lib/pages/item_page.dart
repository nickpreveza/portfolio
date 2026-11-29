import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../models/item.dart';
import '../theme.dart';
import '../widgets/cover.dart';
import '../widgets/link_text.dart';
import '../widgets/pill.dart';
import '../widgets/shell.dart';

class ItemPage extends StatelessWidget {
  final Item item;
  const ItemPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final i = item;
    return Shell(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TextButton(
            onPressed: () => context.go('/'),
            child: const Text('Back to all projects', style: TextStyle(color: violet, fontWeight: FontWeight.w700))),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: i.cover == null
              ? Cover(i, height: 240)
              : Image.asset(
                  i.cover!,
                  width: double.infinity,
                  semanticLabel: '${i.title} gameplay screenshot',
                ),
        ),
        const SizedBox(height: 28),
        Text(i.title, style: display(48)),
        const SizedBox(height: 14),
        Wrap(spacing: 8, runSpacing: 8, children: [
          Pill(i.cat.label, bg: i.cat.color.withAlpha(90), fg: plum, border: false),
          if (i.year.isNotEmpty) Pill(i.year),
          Pill(i.role),
          if (i.badge != null) Pill(i.badge!, bg: yellow, fg: plum, border: false),
        ]),
        if (i.link != null || i.supportingLinks.isNotEmpty) ...[
          const SizedBox(height: 20),
          Wrap(spacing: 20, runSpacing: 12, children: [
            if (i.link != null) LinkText(i.linkLabel, i.link!),
            for (final link in i.supportingLinks.entries) LinkText(link.key, link.value),
          ]),
        ],
        if (i.sections.isEmpty) ...[
          const SizedBox(height: 24),
          Text(i.summary, style: const TextStyle(fontSize: 18, height: 1.6)),
        ],
        for (final e in i.sections.entries)
          Padding(
            padding: const EdgeInsets.only(top: 36),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(e.key, style: display(24)),
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Text(e.value, style: const TextStyle(fontSize: 18, height: 1.6)),
              ),
            ]),
          ),
        const SizedBox(height: 32),
        Wrap(spacing: 6, runSpacing: 6, children: [for (final t in i.tags) Pill(t)]),
      ]),
    );
  }
}
