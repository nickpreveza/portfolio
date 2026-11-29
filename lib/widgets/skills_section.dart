import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/cv.dart';
import '../data/items.dart';
import '../theme.dart';
import 'item_avatar.dart';

class SkillsSection extends StatefulWidget {
  const SkillsSection({super.key});

  @override
  State<SkillsSection> createState() => _SkillsSectionState();
}

class _SkillsSectionState extends State<SkillsSection> {
  final _panelKey = GlobalKey();
  final _focusNodes = {
    for (final skill in skillGroups.values.expand((group) => group))
      skill: FocusNode(debugLabel: skill.label),
  };
  Skill? _selected;

  @override
  void dispose() {
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  void _select(Skill skill) {
    if (_selected == skill) {
      setState(() => _selected = null);
      return;
    }
    setState(() => _selected = skill);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final panel = _panelKey.currentContext;
      if (!mounted || _selected != skill || panel == null) return;
      _reveal(panel, ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
    });
  }

  void _closePanel(Skill skill) {
    setState(() => _selected = null);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _selected != null) return;
      final node = _focusNodes[skill]!;
      node.requestFocus();
      if (node.context case final tile?) {
        _reveal(tile, ScrollPositionAlignmentPolicy.keepVisibleAtStart);
      }
    });
  }

  void _reveal(BuildContext target, ScrollPositionAlignmentPolicy policy) {
    Scrollable.ensureVisible(
      target,
      alignmentPolicy: policy,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 180),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      const Text(
        'Select a skill to see how I use it.',
        style: TextStyle(color: muted, fontSize: 16),
      ),
      Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: glass,
          borderRadius: cardRadius,
          border: Border.all(color: hairline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, group) in skillGroups.entries.indexed) ...[
              if (index > 0) const Divider(height: 1, color: hairline),
              _SkillGroup(
                title: group.key,
                buttons: [
                  for (final skill in group.value)
                    _SkillButton(
                      skill: skill,
                      selected: skill == _selected,
                      focusNode: _focusNodes[skill]!,
                      onPressed: () => _select(skill),
                    ),
                ],
                detail: switch (_selected) {
                  final skill? when group.value.contains(skill) =>
                    _SkillDetails(
                      key: _panelKey,
                      skill: skill,
                      onClose: () => _closePanel(skill),
                    ),
                  _ => null,
                },
              ),
            ],
          ],
        ),
      ),
    ],
  );
}

class _SkillGroup extends StatelessWidget {
  const _SkillGroup({required this.title, required this.buttons, this.detail});

  final String title;
  final List<Widget> buttons;
  final Widget? detail;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final heading = Semantics(
              header: true,
              child: Text(title, style: display(20)),
            );
            final tools = Wrap(spacing: 8, runSpacing: 8, children: buttons);
            if (constraints.maxWidth < 760) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [heading, tools],
              );
            }
            return Row(
              spacing: 12,
              children: [
                SizedBox(width: 208, child: heading),
                Expanded(child: tools),
              ],
            );
          },
        ),
        ?detail,
      ],
    ),
  );
}

class _SkillButton extends StatelessWidget {
  const _SkillButton({
    required this.skill,
    required this.selected,
    required this.focusNode,
    required this.onPressed,
  });

  final Skill skill;
  final bool selected;
  final FocusNode focusNode;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    expanded: selected,
    child: TextButton(
      focusNode: focusNode,
      onPressed: onPressed,
      style:
          TextButton.styleFrom(
            shape: const RoundedRectangleBorder(borderRadius: controlRadius),
            minimumSize: const Size(0, 48),
            visualDensity: VisualDensity.standard,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            foregroundColor: plum,
            backgroundColor: selected ? const Color(0xFFEADCF5) : null,
          ).copyWith(
            side: WidgetStateBorderSide.resolveWith((states) {
              if (states.contains(WidgetState.focused)) {
                return const BorderSide(color: violet, width: 2);
              }
              return BorderSide(color: selected ? violet : hairline);
            }),
          ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          _SkillIcon(skill.image, size: 24),
          Flexible(
            child: Text(
              skill.label,
              style: const TextStyle(
                fontSize: 15,
                height: 1.25,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _SkillIcon extends StatelessWidget {
  const _SkillIcon(this.image, {required this.size});

  final String image;
  final double size;

  @override
  Widget build(BuildContext context) => image.isEmpty
      ? Icon(Icons.extension_outlined, size: size, color: plum)
      : Image.asset(
          'assets/skills/$image',
          width: size,
          height: size,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
        );
}

class _SkillDetails extends StatelessWidget {
  const _SkillDetails({super.key, required this.skill, required this.onClose});

  final Skill skill;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(20, 12, 12, 16),
    decoration: BoxDecoration(
      color: const Color(0xFFF9F3FC),
      border: Border.all(color: violet.withAlpha(90)),
      borderRadius: cardRadius,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(skill.label, style: display(24)),
              ),
            ),
            IconButton(
              tooltip: 'Close skill details',
              onPressed: onClose,
              icon: const Icon(Icons.close_rounded, color: plum),
            ),
          ],
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: readingWidth),
          child: Semantics(
            liveRegion: true,
            child: Text(skill.detail, style: bodyCopy),
          ),
        ),
        if (skill.alsoExperiencedWith.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Also Experienced With:',
                style: TextStyle(
                  color: muted,
                  fontSize: labelSize,
                  fontWeight: FontWeight.w700,
                ),
              ),
              for (final tool in skill.alsoExperiencedWith)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: glass,
                    border: Border.all(color: hairline),
                    borderRadius: controlRadius,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      _SkillIcon(tool.image, size: 18),
                      Flexible(
                        child: Text(
                          tool.label,
                          style: const TextStyle(
                            color: plum,
                            fontSize: labelSize,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
        if (skill.projects.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final item in newestFirst(
                skill.projects.map((slug) => itemsBySlug[slug]).nonNulls,
              ))
                TextButton.icon(
                  onPressed: () => context.push(item.path, extra: 'Skills'),
                  icon: ItemAvatar(item, size: 24),
                  label: Text(item.title, style: const TextStyle(fontSize: 16)),
                ),
            ],
          ),
        ],
      ],
    ),
  );
}
