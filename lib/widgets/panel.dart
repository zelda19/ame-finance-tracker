import 'package:material_ui/material_ui.dart';

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.radius = 24,
    this.padding = 16,
  });

  final Widget child;
  final Color color;
  final double radius;
  final double padding;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    child: Padding(padding: EdgeInsets.all(padding), child: child),
  );
}
