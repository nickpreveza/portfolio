import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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
    GoRoute(
      path: '/',
      pageBuilder: (_, state) => _page(state, const HomePage()),
    ),
    GoRoute(path: '/about', redirect: (_, _) => '/'),
    GoRoute(
      path: '/search',
      pageBuilder: (_, state) => _page(state, const SearchPage()),
    ),
    for (final category in Cat.values)
      GoRoute(
        path: category.path,
        pageBuilder: (_, state) =>
            _page(state, CollectionPage(category: category)),
      ),
    GoRoute(
      path: '/project/:slug',
      redirect: (_, state) =>
          state.pathParameters['slug'] == 'life-origins-peekablock'
          ? Cat.game.path
          : null,
      pageBuilder: (_, state) {
        final item = itemsBySlug[state.pathParameters['slug']];
        return _page(
          state,
          item == null
              ? const NotFoundPage()
              : ItemPage(
                  item: item,
                  originLabel: switch (state.extra) {
                    final String label => label,
                    _ => null,
                  },
                ),
        );
      },
    ),
  ],
  errorPageBuilder: (_, state) => _page(state, const NotFoundPage()),
);

// Shell animates the content so the header and background stay in place.
NoTransitionPage<void> _page(GoRouterState state, Widget child) =>
    NoTransitionPage<void>(key: state.pageKey, child: child);
