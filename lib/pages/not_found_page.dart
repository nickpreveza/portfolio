import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';
import '../widgets/shell.dart';

class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) => Shell(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Project not found', style: display(40)),
          TextButton(
              onPressed: () => context.go('/'),
              child: const Text('Back to all projects', style: TextStyle(color: violet))),
        ]),
      );
}
