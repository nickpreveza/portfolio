import 'package:material_ui/material_ui.dart';

import '../models/item.dart';
import 'pill.dart';

class ProjectStatusBadge extends StatelessWidget {
  const ProjectStatusBadge(this.status, {super.key});

  final ProjectStatus status;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (status) {
      ProjectStatus.released || ProjectStatus.completed => (
        const Color(0xFFDCEFE2),
        const Color(0xFF235437),
      ),
      ProjectStatus.inDevelopment || ProjectStatus.comingSoon => (
        const Color(0xFFFFE8AD),
        const Color(0xFF654400),
      ),
      ProjectStatus.prototype => (
        const Color(0xFFEBDDFA),
        const Color(0xFF543477),
      ),
      ProjectStatus.cancelled => (
        const Color(0xFFF6DCE3),
        const Color(0xFF7A3145),
      ),
    };
    return Pill(status.label, bg: background, fg: foreground, border: false);
  }
}
