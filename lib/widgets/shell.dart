import 'package:material_ui/material_ui.dart';
import '../data/profile.dart';
import '../theme.dart';
import 'header.dart';
import 'link_text.dart';

class Shell extends StatelessWidget {
  final Widget child;
  const Shell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFBD3C0), Color(0xFFFCDDE6), Color(0xFFE3D7F5)],
          ),
        ),
        child: SelectionArea(
          child: SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1040),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Header(),
                    const SizedBox(height: 48),
                    child,
                    const SizedBox(height: 72),
                    const Divider(color: hairline),
                    const SizedBox(height: 16),
                    Wrap(spacing: 24, runSpacing: 8, children: [
                      for (final e in links.entries) LinkText(e.key, e.value),
                      LinkText(email, 'mailto:$email'),
                    ]),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
