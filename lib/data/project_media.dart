class ProjectMedia {
  const ProjectMedia(this.file, this.caption, {this.hasVideo = false});

  final String file, caption;
  final bool hasVideo;

  String get image => 'assets/media/$file.webp';
  String get video => 'assets/media/$file.webm';
}
