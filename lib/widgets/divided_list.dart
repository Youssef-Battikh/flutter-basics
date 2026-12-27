import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Scrollable list of rows separated by thin lines (a `ListView`). It scrolls
/// when the card is too short to show every row (small phones). Used by the
/// Servers and Alerts cards, live or with the local data.
class DividedList extends StatelessWidget {
  const DividedList({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final line = snapToPixels(context, 1);

    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: children.length,
      itemBuilder: (context, index) => children[index],
      separatorBuilder: (context, index) =>
          Container(height: line, color: context.colors.border),
    );
  }
}