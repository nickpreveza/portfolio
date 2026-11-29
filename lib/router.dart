import 'package:go_router/go_router.dart';
import 'data/items.dart';
import 'pages/about_page.dart';
import 'pages/home_page.dart';
import 'pages/item_page.dart';
import 'pages/not_found_page.dart';

// ---------- Routing (hash URLs work on GitHub Pages) ----------
final router = GoRouter(routes: [
  GoRoute(path: '/', builder: (_, _) => const HomePage()),
  GoRoute(path: '/about', builder: (_, _) => const AboutPage()),
  GoRoute(
    path: '/project/:slug',
    builder: (_, state) {
      final m = items.where((i) => i.slug == state.pathParameters['slug']);
      return m.isEmpty ? const NotFoundPage() : ItemPage(item: m.first);
    },
  ),
]);
