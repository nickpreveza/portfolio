import '../models/item.dart';

const items = [
  Item(
    slug: 'museum-exe', title: 'Museum.exe', cat: Cat.game, year: '2024',
    summary: 'A first-person museum where visitors discover indie games through interactive exhibits and puzzles.',
    role: 'Game, puzzle and level designer · Programmer',
    badge: 'Jury Spotlight · GGC 2024',
    cover: 'assets/museum-exe.jpg',
    link: 'https://nickpreveza.itch.io/museum',
    linkLabel: 'Download on itch.io',
    supportingLinks: {
      'Watch the trailer': 'https://www.youtube.com/watch?v=wVaaA8Y5S-w',
      'Read the thesis': 'https://uu.diva-portal.org/smash/record.jsf?pid=diva2%3A1871939',
    },
    tags: ['Game design', 'Puzzle design', 'Level design', 'UX', 'Unity'],
    sections: {
      'Overview': 'Our Uppsala University thesis project explored how a virtual museum could let visitors experience the ideas behind indie games. I worked on game, puzzle and level design, programming, and 3D assets.',
      'Design iteration': 'Early playtesters asked for more ways to interact with the exhibits. In the next iteration, we added a puzzle that spanned the entire puzzle gallery, giving visitors a reason to explore each exhibit more closely. The finished museum used optional puzzles and hidden rooms so visitors could explore at their own pace.',
      'Outcome': 'The project received a Jury Spotlight award at the 2024 Gotland Game Conference and shipped for Windows and macOS.',
    },
  ),
  Item(
    slug: 'project-4x', title: 'Project 4X', cat: Cat.game, year: '2023',
    summary: 'A compact turn-based strategy prototype with procedurally generated worlds and one-touch controls.',
    role: 'Lead designer and programmer',
    badge: 'Jury Spotlight · GGC 2023',
    cover: 'assets/project-4x.png',
    link: 'https://nickpreveza.itch.io/project-4x',
    linkLabel: 'Download on itch.io',
    supportingLinks: {
      'Read the prototype devlog': 'https://nickpreveza.itch.io/project-4x/devlog/536456/project-4x-prototype-release-v01',
    },
    tags: ['Strategy', 'Procedural generation', 'AI', 'Cross-platform UX'],
    sections: {
      'Overview': 'I built the Unity prototype in five weeks for Uppsala University. The design challenge was to make classic 4X systems work with touch input. I developed a tile-based world with procedurally generated biomes, a fixed isometric view, and support for hot-seat multiplayer.',
      'Design iteration': 'In the prototype update, I made the camera recenter on the active civilization’s capital at each turn change. That gave players sharing a screen a consistent point of reference. I also surfaced the ship upgrade cost on its button and clarified several action labels.',
      'Outcome': 'The prototype received a Jury Spotlight award at the 2023 Gotland Game Conference and is available for Windows and macOS.',
    },
  ),
  Item(
    slug: 'project-geco', title: 'Project GECO', cat: Cat.game, year: '2024',
    summary: 'A gamified simulation explaining local green energy to rural communities.',
    role: 'Technical game designer',
    tags: ['Educational', 'Simulation', 'Unity', 'Gotland Energi'],
    sections: {
      'Overview': 'Commissioned by Uppsala University for Gotland Energi. I designed gamified simulation systems that explain intricate renewable energy benefits to a non-technical audience.',
      'Outcome': 'Delivered ahead of schedule to educate local rural communities.',
    },
  ),
  Item(
    slug: 'life-origins-peekablock', title: 'Life Origins and Peekablock', cat: Cat.game, year: '2025',
    summary: 'Core systems, content tools and onboarding for two multiplayer titles.',
    role: 'Intermediate technical game designer, Goose Gang Games',
    tags: ['Multiplayer', 'PCG tools', 'AI behaviour', 'Level editor', 'UI'],
    sections: {
      'Overview': 'I designed procedural content generation tools, progressive AI behaviours, player progression paths, onboarding flows and level editors, and built UI from Figma into Unity.',
    },
  ),
  Item(
    slug: 'pixel-art', title: 'Pixel art experiments', cat: Cat.art, year: 'Ongoing',
    summary: 'Sketches and studies made in Procreate and Affinity.',
    role: 'Artist',
    tags: ['Pixel art', 'Procreate', 'Affinity'],
    sections: {},
  ),
  Item(
    slug: 'portfolio-site', title: 'This website', cat: Cat.side, year: '2026',
    summary: 'My portfolio, built in Flutter and hosted on GitHub Pages.',
    role: 'Designer and developer',
    link: 'https://github.com/nickpreveza/portfolio',
    tags: ['Flutter', 'Dart', 'GitHub Pages'],
    sections: {'Overview': 'I built this site in Flutter to showcase my games, artwork and workshops in one place. Project pages are driven by a shared catalog, and GitHub Actions builds the site for GitHub Pages.'},
  ),
  Item(
    slug: 'guten-code', title: 'Guten Code', cat: Cat.workshop,
    summary: 'A beginner-friendly Python workshop for university students.',
    role: 'Co-founder and teacher',
    tags: ['Python', 'Teaching', 'Beginners'],
    sections: {
      'Overview': 'I co-founded and ran Guten Code to teach fundamental programming skills to university students across campus.',
    },
  ),
];
