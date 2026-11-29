import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

// ---------- Palette: pulled from the avatar (plum, cream, glasses yellow, lavender) ----------
const ink = Color(0xFF2B1220);
const chalk = Color(0xFFFBEFE4);
const marker = Color(0xFFFFE873);
const mist = Color(0xFFC9A6D9);
const grid = Color(0xFF38192B);

// ---------- YOUR CONTENT: edit this section ----------
const name = 'Nick A. Spyrakos';
const tagline = 'Technical game designer. I design the systems, build the tools and prototype them in Unity.';
const email = 'nickpreveza@gmail.com'; // TODO: your real email
const links = {
  'itch.io': 'https://nickpreveza.itch.io/', // TODO: your itch.io page
  'LinkedIn': 'https://linkedin.com/nickpreveza', // TODO: your LinkedIn
  'GitHub': 'https://github.com/nickpreveza',
};
const aboutText =
    'I am a multidisciplinary game designer and programmer with over three years '
    'of experience in Unity, C#, UI and UX, and prototyping. I studied Games '
    'Programming at Middlesex University and Game Design & Graphics at Uppsala '
    'University, including an Erasmus exchange at HKU.\n\n'
    'I like designing systems and the tools around them: procedural content, '
    'AI behaviour, level editors and onboarding. I am now looking to branch out '
    'into narrative, quest design and interactive storytelling.\n\n'
    'Outside of work I analyse board game mechanics, experiment with pixel art '
    'and test VR interaction models. I co-founded Guten Code, a beginner Python '
    'workshop for university students, and I volunteer with the Greek Game '
    'Developers Association.';
const toolsText =
    'Unity & C#, Git & Plastic, Jira & Confluence, Excel, Miro, Figma, '
    'Affinity Suite, Procreate, Blender';

class Project {
  final String slug, title, genre, summary, role, team, problem, process, outcome;
  final String? link;
  const Project({
    required this.slug,
    required this.title,
    required this.genre,
    required this.summary,
    required this.role,
    required this.team,
    required this.problem,
    required this.process,
    required this.outcome,
    this.link,
  });
}

// The facts come from your CV. Replace the [Add: ...] parts with your own detail.
const projects = [
  Project(
    slug: 'museum-exe',
    title: 'Museum.exe',
    genre: 'Thesis project',
    summary: 'Game, level, puzzle and UX design. Awarded at GGC 2024 and featured in Fullbright\'s newsletter.',
    role: 'Designer and developer',
    team: 'Thesis project, 2024',
    problem: '[Add: the design goal of Museum.exe and what made it hard.]',
    process: 'I was responsible for the design and implementation of all game systems and features, '
        'from game, level and puzzle design to UX. [Add: puzzle iterations, blockouts, playtest changes.]',
    outcome: 'Awarded at the Gotland Game Conference 2024 and featured in Fullbright\'s newsletter.',
  ),
  Project(
    slug: 'project-4x',
    title: 'Project 4X',
    genre: 'Turn-based strategy, vertical slice',
    summary: 'A solo-built minimal strategy game with procedural generation and AI.',
    role: 'Solo designer and programmer',
    team: 'Solo, 2023',
    problem: '[Add: what you wanted to explore with a minimal 4X.]',
    process: 'I designed and developed the whole game, focusing on procedural generation, '
        'AI behaviour and cross-platform UX. [Add: how the map generator and AI evolved.]',
    outcome: 'Awarded at the Gotland Game Conference 2023.',
  ),
  Project(
    slug: 'project-geco',
    title: 'Project GECO',
    genre: 'Educational game for Gotland Energi',
    summary: 'A gamified simulation that explains local green energy benefits to rural communities.',
    role: 'Technical game designer',
    team: 'Commissioned by Uppsala University, 2024',
    problem: 'Explain intricate local renewable energy benefits to a non-technical audience.',
    process: 'I designed gamified simulation systems and coded the gameplay systems in Unity '
        'under strict academic deadlines. [Add: how you tested comprehension with players.]',
    outcome: 'Delivered ahead of schedule for Gotland Energi to educate local rural communities.',
  ),
  Project(
    slug: 'life-origins-peekablock',
    title: 'Life Origins and Peekablock',
    genre: 'Multiplayer, Goose Gang Games',
    summary: 'Core systems, content tools and onboarding for two multiplayer titles.',
    role: 'Intermediate technical game designer',
    team: 'Goose Gang Games, 2025 to 2026',
    problem: '[Add: the player or production problem these systems solved.]',
    process: 'I designed procedural content generation tools, progressive AI behaviours, '
        'player progression paths and onboarding flows, plus user-generated content tools '
        'such as level editors. I also built UI from Figma into Unity. [Add: one system in depth.]',
    outcome: '[Add: shipped result, metrics or player feedback you are allowed to share.]',
  ),
];

// ---------- Routing (hash URLs work on GitHub Pages without extra setup) ----------
final router = GoRouter(routes: [
  GoRoute(path: '/', builder: (_, __) => const HomePage()),
  GoRoute(path: '/about', builder: (_, __) => const AboutPage()),
  GoRoute(
    path: '/project/:slug',
    builder: (_, state) {
      final slug = state.pathParameters['slug'];
      final matched = projects.where((project) => project.slug == slug);
      return matched.isEmpty ? const NotFoundPage() : ProjectPage(project: matched.first);
    },
  ),
]);

void main() => runApp(const PortfolioApp());

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData(brightness: Brightness.dark, scaffoldBackgroundColor: ink);
    return MaterialApp.router(
      title: '$name - Game Designer',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: base.copyWith(
        colorScheme: const ColorScheme.dark(primary: marker, surface: ink),
        textTheme: base.textTheme.apply(
  fontFamily: GoogleFonts.literata().fontFamily,
  bodyColor: chalk,
  displayColor: chalk,
),      ),
    );  
  }
}

TextStyle display(double size) => GoogleFonts.bricolageGrotesque(
    fontSize: size, fontWeight: FontWeight.w800, height: 1.02, color: chalk);

// ---------- Shared page shell ----------
class Shell extends StatelessWidget {
  final Widget child;
  const Shell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomPaint(
        painter: GridPainter(),
        child: SelectionArea(
          child: SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const NavBar(),
                    const SizedBox(height: 56),
                    child,
                    const SizedBox(height: 80),
                    const Footer(),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = grid..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 32) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += 32) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

class NavBar extends StatelessWidget {
  const NavBar({super.key});

  @override
  Widget build(BuildContext context) {
    Widget item(String label, String path) => TextButton(
        onPressed: () => context.go(path),
        child: Text(label, style: const TextStyle(color: chalk, fontSize: 16)));
    return Row(children: [
      InkWell(
        onTap: () => context.go('/'),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          ClipOval(child: Image.asset('assets/logo.png', width: 36, height: 36)),
          const SizedBox(width: 12),
          Text(name, style: display(20)),
        ]),
      ),
      const Spacer(),
      item('Projects', '/'),
      item('About', '/about'),
    ]);
  }
}

class Footer extends StatelessWidget {
  const Footer({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 24, runSpacing: 8, children: [
      for (final e in links.entries) LinkText(e.key, e.value),
      LinkText(email, 'mailto:$email'),
      LinkText('Download CV', Uri.base.resolve('cv.pdf').toString()),
    ]);
  }
}

class LinkText extends StatelessWidget {
  final String label, url;
  const LinkText(this.label, this.url, {super.key});

  Future<void> _launch() async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: _launch,
        child: Text(label,
            style: const TextStyle(
                color: marker, decoration: TextDecoration.underline, fontSize: 16)),
      );
}

// ---------- Pages ----------
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Shell(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        LayoutBuilder(builder: (context, c) {
          final wide = c.maxWidth > 700;
          final avatar = ClipOval(
              child: Image.asset('assets/logo.png', width: wide ? 220 : 120));
          final text = Text(tagline, style: display(wide ? 46 : 32));
          return wide
              ? Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                  Expanded(child: text),
                  const SizedBox(width: 48),
                  avatar,
                ])
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  avatar,
                  const SizedBox(height: 24),
                  text,
                ]);
        }),
        const SizedBox(height: 64),
        LayoutBuilder(builder: (context, c) {
          final cols = c.maxWidth > 700 ? 2 : 1;
          final w = (c.maxWidth - (cols - 1) * 24) / cols;
          return Wrap(spacing: 24, runSpacing: 24, children: [
            for (final p in projects) SizedBox(width: w, child: ProjectCard(project: p)),
          ]);
        }),
      ]),
    );
  }
}

class ProjectCard extends StatefulWidget {
  final Project project;
  const ProjectCard({super.key, required this.project});

  @override
  State<ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<ProjectCard> {
  bool hover = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.project;
    return MouseRegion(
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: InkWell(
        onTap: () => context.go('/project/${p.slug}'),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: ink,
            border: Border.all(color: hover ? marker : mist.withOpacity(0.4), width: 1.5),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.genre, style: const TextStyle(color: mist, fontSize: 14)),
            const SizedBox(height: 8),
            Text(p.title, style: display(30)),
            const SizedBox(height: 12),
            Text(p.summary, style: const TextStyle(fontSize: 16, height: 1.5)),
          ]),
        ),
      ),
    );
  }
}

class ProjectPage extends StatelessWidget {
  final Project project;
  const ProjectPage({super.key, required this.project});

  Widget section(String title, String body) => Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: display(24)),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Text(body, style: const TextStyle(fontSize: 18, height: 1.65)),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final p = project;
    return Shell(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TextButton(
            onPressed: () => context.go('/'),
            child: const Text('Back to projects', style: TextStyle(color: marker))),
        const SizedBox(height: 16),
        Text(p.title, style: display(56)),
        const SizedBox(height: 16),
        Text('${p.role}. ${p.team}.', style: const TextStyle(color: mist, fontSize: 18)),
        // TODO: add a gameplay video or screenshots here.
        section('The problem', p.problem),
        section('Process', p.process),
        section('Outcome', p.outcome),
        if (p.link != null) ...[
          const SizedBox(height: 40),
          LinkText('Play or view the project', p.link!),
        ],
      ]),
    );
  }
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) => Shell(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('About', style: display(56)),
          const SizedBox(height: 24),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: const Text(aboutText, style: TextStyle(fontSize: 18, height: 1.65)),
          ),
          const SizedBox(height: 32),
          Text('Tools', style: display(24)),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: const Text(toolsText, style: TextStyle(fontSize: 18, height: 1.65)),
          ),
        ]),
      );
}

class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) => Shell(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Project not found', style: display(40)),
          const SizedBox(height: 16),
          TextButton(
              onPressed: () => context.go('/'),
              child: const Text('Back to projects', style: TextStyle(color: marker))),
        ]),
      );
}
