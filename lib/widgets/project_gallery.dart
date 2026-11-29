import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

import '../data/project_media.dart';
import '../theme.dart';

class ProjectGallery extends StatelessWidget {
  const ProjectGallery({
    super.key,
    required this.title,
    required this.media,
    this.cover,
    this.isWordmark = false,
  });

  final String title;
  final List<ProjectMedia> media;
  final String? cover;
  final bool isWordmark;

  @override
  Widget build(BuildContext context) {
    final image = cover;
    final preview = image == null
        ? null
        : Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isWordmark ? 200 : 560,
                maxHeight: isWordmark ? 200 : 320,
              ),
              child: _MediaButton(
                image: image,
                caption: '$title ${isWordmark ? 'wordmark' : 'cover image'}',
                radius: cardRadius,
                child: Stack(
                  children: [
                    Image.asset(
                      image,
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    ),
                    const Positioned(
                      right: 10,
                      bottom: 10,
                      child: _MediaIcon(Icons.open_in_full_rounded),
                    ),
                  ],
                ),
              ),
            ),
          );
    final gallery = media.isEmpty ? null : _MediaGrid(media: media);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (preview != null && gallery != null && constraints.maxWidth >= 820) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 5, child: preview),
              const SizedBox(width: 24),
              Expanded(flex: 4, child: gallery),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ?preview,
            if (preview != null && gallery != null) const SizedBox(height: 20),
            ?gallery,
          ],
        );
      },
    );
  }
}

class _MediaGrid extends StatelessWidget {
  const _MediaGrid({required this.media});

  final List<ProjectMedia> media;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(header: true, child: Text('Media', style: display(24))),
      const SizedBox(height: 14),
      LayoutBuilder(
        builder: (context, constraints) {
          const spacing = 14.0;
          final columns = constraints.maxWidth >= 800 ? 3 : 2;
          final width =
              (constraints.maxWidth - spacing * (columns - 1)) / columns;
          return Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: [
              for (final entry in media)
                SizedBox(
                  width: width,
                  child: _MediaTile(entry: entry),
                ),
            ],
          );
        },
      ),
    ],
  );
}

class _MediaTile extends StatelessWidget {
  const _MediaTile({required this.entry});

  final ProjectMedia entry;

  @override
  Widget build(BuildContext context) => _MediaButton(
    image: entry.image,
    caption: entry.caption,
    video: entry.hasVideo ? entry.video : null,
    radius: controlRadius,
    child: AspectRatio(
      aspectRatio: 16 / 10,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            entry.image,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),
          if (entry.hasVideo)
            const Center(child: _MediaIcon(Icons.play_arrow_rounded)),
        ],
      ),
    ),
  );
}

class _MediaIcon extends StatelessWidget {
  const _MediaIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: Colors.black54,
      shape: BoxShape.circle,
    ),
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: Icon(icon, size: 18, color: Colors.white),
    ),
  );
}

class _MediaButton extends StatelessWidget {
  const _MediaButton({
    required this.image,
    required this.caption,
    required this.radius,
    required this.child,
    this.video,
  });

  final String image, caption;
  final BorderRadius radius;
  final String? video;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    void openViewer() => showDialog<void>(
      context: context,
      builder: (_) =>
          _MediaViewer(image: image, caption: caption, video: video),
    );

    return Semantics(
      label: '${video != null ? 'Play' : 'View'} $caption',
      button: true,
      onTap: openViewer,
      child: Material(
        color: plum,
        shape: RoundedRectangleBorder(borderRadius: radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          mouseCursor: SystemMouseCursors.click,
          excludeFromSemantics: true,
          onTap: openViewer,
          child: child,
        ),
      ),
    );
  }
}

class _MediaViewer extends StatelessWidget {
  const _MediaViewer({required this.image, required this.caption, this.video});

  final String image, caption;
  final String? video;

  @override
  Widget build(BuildContext context) => Dialog(
    insetPadding: const EdgeInsets.all(16),
    constraints: const BoxConstraints(maxWidth: 1120),
    shape: const RoundedRectangleBorder(borderRadius: cardRadius),
    clipBehavior: Clip.antiAlias,
    backgroundColor: const Color(0xFF241923),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16, right: 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  caption,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              IconButton(
                tooltip: 'Close media viewer',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ],
          ),
        ),
        Flexible(
          child: video != null
              ? AspectRatio(
                  aspectRatio: 16 / 9,
                  child: HtmlElementView.fromTagName(
                    tagName: 'video',
                    onElementCreated: (element) {
                      final player = element as web.HTMLVideoElement;
                      player
                        ..src = Uri.base.resolve('assets/$video').toString()
                        ..poster = Uri.base.resolve('assets/$image').toString()
                        ..controls = true
                        ..playsInline = true
                        ..preload = 'metadata';
                      player.setAttribute('aria-label', caption);
                      player.style
                        ..width = '100%'
                        ..height = '100%'
                        ..objectFit = 'contain'
                        ..backgroundColor = '#000';
                    },
                  ),
                )
              : Image.asset(
                  image,
                  width: double.infinity,
                  fit: BoxFit.contain,
                  semanticLabel: caption,
                ),
        ),
      ],
    ),
  );
}
