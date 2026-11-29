import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../data/items.dart';
import '../data/profile.dart';
import '../theme.dart';
import 'cover.dart';
import 'pill.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    final featured = items.first;
    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth > 760;
      final text = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(headline, style: display(wide ? 52 : 36)),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Text(intro, style: const TextStyle(fontSize: 17, height: 1.5, color: muted)),
        ),
      ]);
      final card = InkWell(
        onTap: () => context.go('/project/${featured.slug}'),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(children: [
            Cover(featured, height: 220),
            if (featured.cover != null)
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.center,
                      colors: [Colors.black87, Colors.transparent],
                    ),
                  ),
                ),
              ),
            Positioned(left: 16, top: 16, child: const Pill('Featured', bg: yellow, fg: plum, border: false)),
            Positioned(
              left: 20,
              bottom: 18,
              child: Text(
                featured.title,
                style: display(30).copyWith(
                  color: featured.cover == null ? plum : Colors.white,
                ),
              ),
            ),
          ]),
        ),
      );
      return wide
          ? Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Expanded(flex: 5, child: text),
              const SizedBox(width: 40),
              Expanded(flex: 4, child: card),
            ])
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [text, const SizedBox(height: 24), card]);
    });
  }
}
