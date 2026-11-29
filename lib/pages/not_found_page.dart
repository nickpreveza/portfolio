import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../theme.dart';
import '../widgets/shell.dart';

class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) => Shell(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Page not found', style: display(40)),
        TextButton(
          onPressed: () => context.go('/search'),
          child: const Text(
            'Search the portfolio',
            style: TextStyle(color: violet),
          ),
        ),
      ],
    ),
  );
}
