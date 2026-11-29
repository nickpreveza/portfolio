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

const skillGroups = {
  'Game Engines': [
    Skill(
      'Unity',
      'unity',
      'Unity is my primary engine for taking a game from its first playable prototype into production. Across independent projects and commercial multiplayer titles, I’ve built gameplay and AI systems, procedural generation, level editors, and player-facing features including progression and onboarding. I also build the tools designers need to test and iterate on those systems.',
      projects: [
        'peekablock',
        'life-origins',
        'project-geco',
        'museum-exe',
        'self',
        'project-4x',
        'homeseek',
      ],
    ),
    Skill(
      'Godot',
      'godot',
      'I’m developing a beginner workshop around Godot 4 and GDScript. Students build a small 2D game from its first playable mechanic through to an itch.io playtest.',
      projects: ['game-dev-workshop'],
    ),
    Skill(
      'Unreal Engine 5',
      'unreal',
      'I’ve built gameplay prototypes in Unreal Engine 5 and passed technical assessments as part of hiring processes. I draw on my background in object-oriented programming, state machines, and C++ as I build my experience with Blueprints and Unreal C++.',
    ),
  ],
  'Programming & Development Tools': [
    Skill(
      'C#',
      'csharp',
      'I use C# for gameplay prototypes and tools in Unity. At Traptics I prototyped early mechanics for Homeseek and maintained a shared Unity SDK across seven live mobile games.',
      projects: ['museum-exe', 'project-4x', 'project-lighthouse', 'homeseek'],
    ),
    Skill(
      'Git & Plastic',
      'git',
      'Version control is part of my development workflow. This portfolio is a public example of my Git workflow, with source on GitHub and deployment through GitHub Actions.',
      projects: ['portfolio-site'],
    ),
    Skill(
      'VS Code',
      'vscode',
      'I use VS Code for day-to-day coding and prototyping, including editing source files, running builds and tests, and reviewing changes.',
      projects: ['portfolio-site'],
    ),
  ],
  'AI Tools': [
    Skill(
      'Codex',
      'codex',
      'I use Codex to work through implementation options, prototype changes, and review code. This portfolio is one example of that workflow, with changes checked in the browser and against the build.',
      projects: ['portfolio-site'],
      alsoExperiencedWith: [
        (label: 'Claude Code', image: 'claude-code'),
        (label: 'Antigravity', image: 'antigravity'),
      ],
    ),
    Skill(
      'Claude Code',
      'claude-code',
      'I use Claude Code to explore a codebase, break down implementation work, and iterate on prototypes. I review the resulting changes against the intended behaviour before integrating them.',
    ),
    Skill(
      'Antigravity',
      'antigravity',
      'I use Antigravity to explore agent-assisted prototyping and review the resulting changes before bringing them into a project.',
    ),
  ],
  'Production & Documentation': [
    Skill(
      'Jira',
      'jira',
      'Jira is part of my production toolkit for tracking tasks and making the status of work visible to a team.',
      alsoExperiencedWith: [(label: 'Trello', image: 'trello')],
    ),
    Skill(
      'Confluence',
      'confluence',
      'Confluence is part of my toolkit for sharing design documentation and keeping decisions easy for a team to find.',
      alsoExperiencedWith: [(label: 'Notion', image: 'notion')],
    ),
    Skill(
      'Excel',
      'excel',
      'Excel is part of my toolkit for organising structured information, comparing values, and working with spreadsheets.',
    ),
    Skill(
      'Miro',
      'miro',
      'Miro is part of my design toolkit for mapping ideas and visualising how parts of a design fit together.',
    ),
  ],
  'Graphics, Design & UX': [
    Skill(
      'Figma',
      'figma',
      'At Goose Gang Games I implemented UI designs from Figma in Unity as part of my work across Life Origins and Peekablock.',
      projects: ['peekablock', 'life-origins'],
    ),
    Skill(
      'Affinity Suite',
      'affinity',
      'I use Affinity for pixel art, illustration, and print layout. My work includes visual studies and the illustrated menu for Botilia Sto Pelago Art Cafe.',
      projects: ['botilia-sto-pelago-menu', 'pixel-art'],
    ),
    Skill(
      'Procreate',
      'procreate',
      'I use Procreate for pixel art sketches and studies, with a focus on silhouette, colour, and contrast.',
      projects: ['pixel-art'],
    ),
    Skill(
      'Blender',
      'blender',
      'I use Blender as part of my 3D asset workflow for games. Project 4X and Museum.exe show how that work fits into my broader design and development practice.',
      projects: ['museum-exe', 'project-4x'],
    ),
  ],
};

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
