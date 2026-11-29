import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/profile.dart';
import '../theme.dart';

class Header extends StatelessWidget {
  const Header({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 12,
        children: [
          InkWell(
            onTap: () => context.go('/'),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              ClipOval(child: Image.asset('assets/logo.png', width: 40, height: 40)),
              const SizedBox(width: 12),
              Text(name, style: display(24)),
            ]),
          ),
          Row(mainAxisSize: MainAxisSize.min, children: [
            TextButton(
                onPressed: () => context.go('/about'),
                child: const Text('About', style: TextStyle(color: plum, fontWeight: FontWeight.w700))),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: () => launchUrl(Uri.base.resolve('cv.pdf')),
              style: OutlinedButton.styleFrom(
                  foregroundColor: plum, backgroundColor: glass, side: const BorderSide(color: hairline)),
              child: const Text('CV', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: () => launchUrl(Uri.parse('mailto:$email')),
              style: FilledButton.styleFrom(backgroundColor: plum, foregroundColor: Colors.white),
              child: const Text('Contact', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ]),
        ],
      ),
      const SizedBox(height: 16),
      const Divider(height: 1, color: plum),
    ]);
  }
}
