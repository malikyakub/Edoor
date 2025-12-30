import 'package:flutter/material.dart';

class PopoverMenu extends StatelessWidget {
  final List<PopupMenuEntry> items;
  final Widget child;
  final Function(dynamic) onSelected;

  const PopoverMenu({
    super.key,
    required this.items,
    required this.child,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return PopupMenuButton(
      offset: const Offset(0, 40),
      itemBuilder: (context) => items,
      onSelected: onSelected,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      constraints: BoxConstraints(minWidth: screenWidth / 4),
      child: child,
    );
  }
}
