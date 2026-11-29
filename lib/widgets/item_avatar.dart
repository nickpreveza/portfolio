import 'package:material_ui/material_ui.dart';

import '../models/item.dart';
import '../theme.dart';

class ItemAvatar extends StatelessWidget {
  const ItemAvatar(this.item, {super.key, this.size = 52});

  final Item item;
  final double size;

  @override
  Widget build(BuildContext context) {
    final avatar = item.avatar;
    final fallback = Icon(
      item.avatarIcon ?? item.cat.icon,
      size: size * .55,
      color: plum,
    );
    final radius = BorderRadius.circular(size * .22);
    return SizedBox(
      width: size,
      height: size,
      child: ClipRRect(
        borderRadius: radius,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: const Color(0x88654861),
              width: size < 30 ? 1 : 1.5,
            ),
          ),
          child: ColoredBox(
            color:
                item.avatarBackground ??
                Color.lerp(item.cat.color, Colors.white, .48)!,
            child: avatar == null
                ? fallback
                : Image.asset(
                    avatar,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => fallback,
                  ),
          ),
        ),
      ),
    );
  }
}
