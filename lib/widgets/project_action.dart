import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme.dart';

class ProjectAction extends StatelessWidget {
  const ProjectAction(
    this.label,
    this.url, {
    super.key,
    this.primary = false,
    this.style,
  });

  final String label, url;
  final bool primary;
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    final uri = Uri.base.resolve(url);
    final icon = _destinationIcon(uri);
    final overrides = style ?? const ButtonStyle();
    const shape = RoundedRectangleBorder(borderRadius: controlRadius);
    const minimumSize = Size(0, 44);
    void open() => launchUrl(uri);

    return primary
        ? FilledButton.icon(
            onPressed: open,
            icon: icon,
            label: Text(label),
            style: overrides.merge(
              FilledButton.styleFrom(
                shape: shape,
                minimumSize: minimumSize,
                visualDensity: VisualDensity.standard,
                backgroundColor: plum,
                foregroundColor: Colors.white,
              ),
            ),
          )
        : OutlinedButton.icon(
            onPressed: open,
            icon: icon,
            label: Text(label),
            style: overrides.merge(
              OutlinedButton.styleFrom(
                shape: shape,
                minimumSize: minimumSize,
                visualDensity: VisualDensity.standard,
                foregroundColor: plum,
                side: const BorderSide(color: hairline),
              ),
            ),
          );
  }

  Widget _destinationIcon(Uri uri) {
    final brand = switch (uri.host) {
      'store.steampowered.com' ||
      'steamcommunity.com' => FontAwesomeIcons.steam,
      final host when host == 'itch.io' || host.endsWith('.itch.io') =>
        FontAwesomeIcons.itchIo,
      final host
          when host == 'linkedin.com' || host.endsWith('.linkedin.com') =>
        FontAwesomeIcons.linkedin,
      'github.com' => FontAwesomeIcons.github,
      'youtube.com' ||
      'www.youtube.com' ||
      'youtu.be' => FontAwesomeIcons.youtube,
      _ => null,
    };
    if (brand != null) return FaIcon(brand, size: 18);

    return Icon(switch (uri) {
      Uri(scheme: 'mailto') => Icons.mail_outline_rounded,
      Uri(path: final path) when path.endsWith('.pdf') =>
        Icons.picture_as_pdf_outlined,
      Uri(host: 'www.canva.com') => Icons.slideshow_outlined,
      Uri(host: 'uu.diva-portal.org') => Icons.article_outlined,
      _ => Icons.open_in_new_rounded,
    }, size: 18);
  }
}
