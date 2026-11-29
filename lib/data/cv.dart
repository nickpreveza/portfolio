import 'dart:convert';

import 'package:flutter/services.dart';

typedef SkillTool = ({String label, String image});

class Skill {
  const Skill(
    this.label,
    this.image,
    this.detail, {
    this.projects = const [],
    this.alsoExperiencedWith = const [],
  });

  final String label, image, detail;
  final List<String> projects;
  final List<SkillTool> alsoExperiencedWith;
}

late final Map<String, List<Skill>> skillGroups;

Future<void> loadSkills() async {
  final groups =
      jsonDecode(await rootBundle.loadString('assets/skills.json')) as List;
  skillGroups = {
    for (final group in groups.cast<Map<String, dynamic>>())
      if ((group['skills'] as List).isNotEmpty)
        group['title'] as String: [
          for (final skill
              in (group['skills'] as List).cast<Map<String, dynamic>>())
            Skill(
              skill['label'] as String,
              skill['image'] as String,
              skill['detail'] as String,
              projects: (skill['projects'] as List).cast<String>(),
              alsoExperiencedWith: [
                for (final tool
                    in (skill['alsoExperiencedWith'] as List)
                        .cast<Map<String, dynamic>>())
                  (
                    label: tool['label'] as String,
                    image: tool['image'] as String,
                  ),
              ],
            ),
        ],
  };
}

const experience = [
  (
    organization: 'Goose Gang Games',
    role: 'Intermediate Technical Game Designer',
    period: 'May 2025 – Jul 2026',
    summary: 'Designed systems across two multiplayer titles, including procedural content tools, AI behaviours, progression and onboarding. Built level editing tools and implemented UI designs from Figma in Unity.',
    projects: ['life-origins', 'peekablock'],
  ),
  (
    organization: 'Uppsala University',
    role: 'Technical Game Designer',
    period: 'Feb 2024 – Jul 2024',
    summary: 'Designed and programmed an educational simulation for Gotland Energi to explain the benefits of local renewable energy projects to rural communities.',
    projects: ['project-geco'],
  ),
  (
    organization: 'Traptics',
    role: 'Technical Game Designer',
    period: 'Oct 2020 – Aug 2021',
    summary: 'Prototyped the early mechanics for Homeseek. Maintained a shared Unity SDK across seven live mobile games and integrated analytics and live services.',
    projects: ['homeseek'],
  ),
];

const education = [
  (
    institution: 'Uppsala University',
    degree: 'BA in Game Design & Graphics',
    period: '2021–2024',
    detail: 'Studied game design alongside 2D and 3D graphics. The work ranged from board game design and digital sculpting to rapid prototyping and motion capture.',
    projects: [
      'coda',
      'dog-days',
      'undelivered',
      'newfoundland',
      'project-4x',
      'museum-exe',
    ],
  ),
  (
    institution: 'HKU University of the Arts Utrecht',
    degree: 'Erasmus exchange · Game Design',
    period: '2023',
    detail: 'Explored virtual reality, educational games, game feel, and rapid prototyping during my exchange in the Netherlands.',
    projects: ['self'],
  ),
  (
    institution: 'SAE Athens, Middlesex University',
    degree: 'BSc in Games Programming',
    period: '2016–2019',
    detail: 'Studied game design, Unity, OpenGL, physics, and prototyping. I started with small arcade experiments and went on to build a co-op combat prototype and a thesis project about game production.',
    projects: [
      'project-hexagon',
      'project-rogue',
      'project-link',
      'project-dark',
    ],
  ),
];
