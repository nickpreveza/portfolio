import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

import '../theme.dart';
import 'project_action.dart';

class ProjectPresentation extends StatelessWidget {
  const ProjectPresentation({
    super.key,
    required this.title,
    required this.embedUrl,
  });

  final String title, embedUrl;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 880),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 20,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              header: true,
              child: Text('Presentation', style: display(24)),
            ),
            ProjectAction('Open in Canva', embedUrl.split('?').first),
          ],
        ),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: cardRadius,
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: HtmlElementView.fromTagName(
              key: ValueKey(embedUrl),
              tagName: 'iframe',
              onElementCreated: (element) {
                final frame = element as web.HTMLIFrameElement;
                frame
                  ..title = '$title presentation'
                  ..loading = 'lazy'
                  ..allow = 'fullscreen'
                  ..allowFullscreen = true;
                frame.style
                  ..border = '0'
                  ..display = 'block'
                  ..width = '100%'
                  ..height = '100%';
                frame.src = embedUrl;
              },
            ),
          ),
        ),
      ],
    ),
  );
}
