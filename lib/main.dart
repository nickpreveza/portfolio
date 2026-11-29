import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import 'data/cv.dart';
import 'data/items.dart';
import 'data/profile.dart';
import 'router.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([loadProjects(), loadSkills()]);
  // Pushed project pages keep a shareable URL on the web.
  GoRouter.optionURLReflectsImperativeAPIs = true;
  runApp(const PortfolioApp());
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData(brightness: Brightness.light);
    return MaterialApp.router(
      title: '$name | $professionalTitle',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: base.copyWith(
        colorScheme: ColorScheme.fromSeed(seedColor: violet),
        textTheme: base.textTheme.apply(
          fontFamily: GoogleFonts.figtree().fontFamily,
          bodyColor: plum,
          displayColor: plum,
        ),
      ),
    );
  }
}
