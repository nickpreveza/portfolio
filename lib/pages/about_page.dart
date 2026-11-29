import 'package:material_ui/material_ui.dart';
import '../data/profile.dart';
import '../theme.dart';
import '../widgets/pill.dart';
import '../widgets/shell.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) => Shell(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipOval(child: Image.asset('assets/logo.png', width: 120)),
          const SizedBox(height: 24),
          Text('About', style: display(48)),
          const SizedBox(height: 20),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: const Text(aboutText, style: TextStyle(fontSize: 18, height: 1.65)),
          ),
          const SizedBox(height: 32),
          Text('Tools', style: display(24)),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [for (final t in tools) Pill(t)]),
        ]),
      );
}
