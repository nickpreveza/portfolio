import 'package:material_ui/material_ui.dart';

import '../models/item.dart';

class Cover extends StatelessWidget {
  final Item item;
  final double height;
  final Widget? child;
  final bool hovered;
  const Cover(
    this.item, {
    super.key,
    this.height = 136,
    this.child,
    this.hovered = false,
  });

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    width: double.infinity,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          item.cat.color,
          Color.lerp(item.cat.color, Colors.white, 0.65)!,
        ],
      ),
    ),
    child:
        child ??
        (item.cover != null
            ? ClipRect(
                child: AnimatedScale(
                  scale: hovered ? 1.075 : 1,
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 460),
                  curve: Curves.easeOutCubic,
                  child: Image.asset(
                    item.cover!,
                    fit: item.cat == Cat.workshop
                        ? BoxFit.contain
                        : BoxFit.cover,
                    excludeFromSemantics: true,
                  ),
                ),
              )
            : Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 20),
                  child: Icon(
                    item.cat.icon,
                    size: height * 0.7,
                    color: const Color(0x66FFFFFF),
                  ),
                ),
              )),
  );
}
