import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme.dart';

class LinkText extends StatelessWidget {
  final String label, url;
  const LinkText(this.label, this.url, {super.key});

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: controlRadius,
    onTap: () => launchUrl(Uri.base.resolve(url)),
    child: Text(
      label,
      style: const TextStyle(
        color: violet,
        fontWeight: FontWeight.w700,
        decoration: TextDecoration.underline,
      ),
    ),
  );
}
