import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/profile.dart';
import '../theme.dart';
import 'header.dart';
import 'link_text.dart';

class Shell extends StatelessWidget {
  const Shell({super.key, required this.child, this.activePath});

  final Widget child;
  final String? activePath;

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = MediaQuery.sizeOf(context).width < 600
        ? 16.0
        : 24.0;
    final location = activePath ?? GoRouterState.of(context).uri.path;

    return Scaffold(
      body: DecoratedBox(
        decoration: pageBackground,
        child: Column(
          children: [
            Material(
              type: MaterialType.transparency,
              child: SafeArea(
                bottom: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                        vertical: 8,
                      ),
                      child: Header(activePath: location),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: SelectionArea(
                child: SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1120),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          horizontalPadding,
                          30,
                          horizontalPadding,
                          26,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            child,
                            const SizedBox(height: 64),
                            const Divider(color: hairline),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 24,
                              runSpacing: 10,
                              children: [
                                for (final link in links.entries)
                                  LinkText(link.key, link.value),
                                LinkText(email, 'mailto:$email'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
