import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'header.dart';
import 'site_footer.dart';

class Shell extends StatelessWidget {
  const Shell({
    super.key,
    required this.child,
    this.buildSlivers,
    this.activePath,
  });

  final Widget child;
  final List<Widget> Function(double contentWidth)? buildSlivers;
  final String? activePath;

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = MediaQuery.sizeOf(context).width < 600
        ? 16.0
        : 24.0;
    final location = activePath ?? GoRouterState.of(context).uri.path;

    return Scaffold(
      body: DecoratedBox(
        decoration: pageBackground,
        child: Column(
          children: [
            Material(
              type: MaterialType.transparency,
              child: SafeArea(
                bottom: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                        vertical: 8,
                      ),
                      child: Header(activePath: location),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: _ContentFade(
                child: SelectionArea(
                  child: switch (buildSlivers) {
                    final builder? => _sliverScroll(horizontalPadding, builder),
                    null => _standardScroll(horizontalPadding),
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _standardScroll(double horizontalPadding) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    30,
                    horizontalPadding,
                    64,
                  ),
                  child: SizedBox(width: double.infinity, child: child),
                ),
              ),
            ),
            _footer(horizontalPadding, constraints.maxWidth),
          ],
        ),
      ),
    ),
  );

  Widget _sliverScroll(
    double horizontalPadding,
    List<Widget> Function(double contentWidth) builder,
  ) => LayoutBuilder(
    builder: (context, constraints) {
      final contentWidth =
          (constraints.maxWidth.clamp(0.0, 1120.0) - 2 * horizontalPadding)
              .clamp(0.0, double.infinity);
      final inset = (constraints.maxWidth - contentWidth) / 2;
      return CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(inset, 30, inset, 64),
            sliver: SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(child: child),
                ...builder(contentWidth),
              ],
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: _footer(horizontalPadding, constraints.maxWidth),
            ),
          ),
        ],
      );
    },
  );

  Widget _footer(double horizontalPadding, double width) => SiteFooter(
    horizontalPadding: horizontalPadding,
    wide: width - 2 * horizontalPadding >= 720,
  );
}

class _ContentFade extends StatefulWidget {
  const _ContentFade({required this.child});

  final Widget child;

  @override
  State<_ContentFade> createState() => _ContentFadeState();
}

class _ContentFadeState extends State<_ContentFade>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
    value: 1,
  );
  late final _opacity = _controller
      .drive(CurveTween(curve: Curves.easeOutCubic))
      .drive(Tween<double>(begin: 0.62, end: 1));
  bool _wasCurrent = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isCurrent = ModalRoute.isCurrentOf(context) ?? true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (isCurrent && !_wasCurrent) {
      _controller.forward(from: 0);
    }
    _wasCurrent = isCurrent;
  }

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _opacity, child: widget.child);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
