import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/profile.dart';
import '../models/item.dart';
import '../theme.dart';
import 'project_action.dart';

const _foreground = Color(0xFFF9EEF7);
const _border = Color(0x668F798C);
const _buttonShape = RoundedRectangleBorder(borderRadius: controlRadius);
final _outlineStyle = OutlinedButton.styleFrom(
  foregroundColor: _foreground,
  minimumSize: const Size(0, 44),
  visualDensity: VisualDensity.standard,
  side: const BorderSide(color: _border),
  shape: _buttonShape,
);

class SiteFooter extends StatelessWidget {
  const SiteFooter({
    super.key,
    required this.horizontalPadding,
    required this.wide,
  });

  final double horizontalPadding;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final contact = _FooterGroup(
      title: 'Get in touch',
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ProjectAction(
              email,
              'mailto:$email',
              primary: true,
              style: FilledButton.styleFrom(
                foregroundColor: plum,
                backgroundColor: yellow,
              ),
            ),
            IconButton(
              tooltip: 'Copy email address',
              icon: const Icon(Icons.content_copy_rounded, size: 18),
              style: IconButton.styleFrom(
                foregroundColor: _foreground,
                minimumSize: const Size(44, 44),
                shape: _buttonShape,
                side: const BorderSide(color: _border),
              ),
              onPressed: () async {
                await Clipboard.setData(const ClipboardData(text: email));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Email address copied')),
                );
              },
            ),
          ],
        ),
        ProjectAction('LinkedIn', linkedInUrl, style: _outlineStyle),
      ],
    );
    final explore = _FooterGroup(
      title: 'Explore the portfolio',
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _FooterRoute(
              label: 'Explore all games',
              path: Cat.game.path,
              icon: Cat.game.icon,
            ),
            const _FooterRoute(
              label: 'Search portfolio',
              path: '/search',
              icon: Icons.search_rounded,
            ),
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ProjectAction('itch.io', itchProfileUrl, style: _outlineStyle),
            ProjectAction('GitHub', githubProfileUrl, style: _outlineStyle),
          ],
        ),
      ],
    );

    return Semantics(
      container: true,
      role: SemanticsRole.contentInfo,
      child: SizedBox(
        width: double.infinity,
        child: Material(
          color: plum,
          child: SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: wide ? 36 : 28,
                  ),
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 24,
                          children: [
                            Expanded(child: contact),
                            Expanded(child: explore),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            contact,
                            const Divider(height: 36, color: _border),
                            explore,
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FooterGroup extends StatelessWidget {
  const _FooterGroup({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 10,
    children: [
      Semantics(
        header: true,
        child: Text(title, style: display(23).copyWith(color: _foreground)),
      ),
      ...children,
    ],
  );
}

class _FooterRoute extends StatelessWidget {
  const _FooterRoute({
    required this.label,
    required this.path,
    required this.icon,
  });

  final String label, path;
  final IconData icon;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: () => context.go(path),
    icon: Icon(icon, size: 18),
    label: Text(label),
    style: _outlineStyle,
  );
}
