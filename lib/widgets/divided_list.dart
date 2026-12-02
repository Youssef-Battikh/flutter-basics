import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Column of rows separated by thin lines. Scrolls when the card is too
/// short to show every row (small phones). Used by the Servers and Alerts cards.
class DividedList extends StatelessWidget {
  const DividedList({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final line = snapToPixels(context, 1);

    return SingleChildScrollView(
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Container(height: line, color: AppColors.border),
            children[i],
          ],
        ],
      ),
    );
  }
}