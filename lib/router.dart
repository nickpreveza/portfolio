import 'package:go_router/go_router.dart';

import 'data/items.dart';
import 'models/item.dart';
import 'pages/collection_page.dart';
import 'pages/home_page.dart';
import 'pages/item_page.dart';
import 'pages/not_found_page.dart';
import 'pages/search_page.dart';

// ---------- Routing (hash URLs work on GitHub Pages) ----------
final router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, _) => const HomePage()),
    GoRoute(path: '/about', redirect: (_, _) => '/'),
    GoRoute(path: '/search', builder: (_, _) => const SearchPage()),
    for (final category in Cat.values)
      GoRoute(
        path: category.path,
        builder: (_, _) => CollectionPage(category: category),
      ),
    GoRoute(
      path: '/project/:slug',
      redirect: (_, state) =>
          state.pathParameters['slug'] == 'life-origins-peekablock'
          ? Cat.game.path
          : null,
      builder: (_, state) {
        final item = itemsBySlug[state.pathParameters['slug']];
        return item == null ? const NotFoundPage() : ItemPage(item: item);
      },
    ),
  ],
  errorBuilder: (_, _) => const NotFoundPage(),
);
