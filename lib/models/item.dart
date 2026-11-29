import 'package:material_ui/material_ui.dart';

enum Cat { game, art, side, workshop }

extension CatX on Cat {
  String get label => const {
        Cat.game: 'Game', Cat.art: 'Art', Cat.side: 'Side project', Cat.workshop: 'Workshop'
      }[this]!;
  String get plural => const {
        Cat.game: 'Games', Cat.art: 'Art', Cat.side: 'Side projects', Cat.workshop: 'Workshops'
      }[this]!;
  Color get color => const {
        Cat.game: Color(0xFFF4A77C), Cat.art: Color(0xFFB794DB),
        Cat.side: Color(0xFF8FA9E8), Cat.workshop: Color(0xFFF2CF5C)
      }[this]!;
  IconData get icon => const {
        Cat.game: Icons.sports_esports, Cat.art: Icons.brush,
        Cat.side: Icons.code, Cat.workshop: Icons.school
      }[this]!;
}

class Item {
  final String slug, title, year, summary, role;
  final Cat cat;
  final List<String> tags;
  final Map<String, String> sections;
  final String? badge, link, cover; // cover: asset path such as assets/covers/museum.png
  final String linkLabel;
  final Map<String, String> supportingLinks;
  const Item({
    required this.slug, required this.title, required this.cat, required this.summary,
    required this.role, required this.sections, this.year = '',
    this.tags = const [], this.badge, this.link, this.cover,
    this.linkLabel = 'Open the project', this.supportingLinks = const {},
  });
}
