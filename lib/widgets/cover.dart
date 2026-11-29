import 'package:material_ui/material_ui.dart';
import '../models/item.dart';

class Cover extends StatelessWidget {
  final Item item;
  final double height;
  const Cover(this.item, {super.key, this.height = 120});

  @override
  Widget build(BuildContext context) => Container(
        height: height,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [item.cat.color, Color.lerp(item.cat.color, Colors.white, 0.65)!],
          ),
          image: item.cover == null
              ? null
              : DecorationImage(image: AssetImage(item.cover!), fit: BoxFit.cover),
        ),
        child: item.cover != null
            ? null
            : Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 20),
                  child: Icon(item.cat.icon, size: height * 0.7, color: const Color(0x66FFFFFF)),
                ),
              ),
      );
}
