import 'package:material_ui/material_ui.dart';

enum Cat { game, jam, art, side, workshop }

enum ProjectStatus {
  released('Released'),
  cancelled('Cancelled'),
  prototype('Prototype'),
  inDevelopment('In Development'),
  comingSoon('Coming Soon'),
  completed('Completed');

  const ProjectStatus(this.label);

  final String label;
}

extension CatX on Cat {
  String get path => switch (this) {
    Cat.game => '/games',
    Cat.jam => '/game-jams',
    Cat.art => '/art',
    Cat.side => '/side-projects',
    Cat.workshop => '/workshops',
  };

  String get label => const {
    Cat.game: 'Game',
    Cat.jam: 'Game jam / prototype',
    Cat.art: 'Art',
    Cat.side: 'Side project',
    Cat.workshop: 'Workshop',
  }[this]!;
  String get plural => const {
    Cat.game: 'Games',
    Cat.jam: 'Game jams',
    Cat.art: 'Art',
    Cat.side: 'Side projects',
    Cat.workshop: 'Workshops',
  }[this]!;
  String get collectionTitle =>
      this == Cat.jam ? 'Game Jams & Prototypes' : plural;
  Color get color => const {
    Cat.game: Color(0xFFF4A77C),
    Cat.jam: Color(0xFFA7C8A6),
    Cat.art: Color(0xFFB794DB),
    Cat.side: Color(0xFF8FA9E8),
    Cat.workshop: Color(0xFFF2CF5C),
  }[this]!;
  IconData get icon => const {
    Cat.game: Icons.sports_esports,
    Cat.jam: Icons.timer_outlined,
    Cat.art: Icons.brush,
    Cat.side: Icons.code,
    Cat.workshop: Icons.school,
  }[this]!;
}

class Item {
  final String slug, title, year, summary, role;
  final Cat cat;
  final List<String> tags;
  final Map<String, String> sections;
  final ProjectStatus? status;
  final String? note, link, cover, avatar;
  final String? presentationUrl;
  final IconData? avatarIcon;
  final Color? avatarBackground;
  final String linkLabel;
  final Map<String, String> supportingLinks;
  final int? sortDate; // YYYYMM, or YYYY00 when only the year is known.
  int get chronologicalOrder => sortDate ?? (int.tryParse(year) ?? 0) * 100;
  bool get hasAvatar => avatar != null || avatarIcon != null;
  String get path => '/project/$slug';
  const Item({
    required this.slug,
    required this.title,
    required this.cat,
    required this.summary,
    required this.role,
    required this.sections,
    this.year = '',
    this.sortDate,
    this.tags = const [],
    this.status,
    this.note,
    this.link,
    this.cover,
    this.avatar,
    this.presentationUrl,
    this.avatarIcon,
    this.avatarBackground,
    this.linkLabel = 'Open the project',
    this.supportingLinks = const {},
  });
}
