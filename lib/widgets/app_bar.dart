import 'package:flutter/material.dart';

class CustomTopBar extends StatelessWidget {
  final String title;
  final Widget? leading; // Optional leading widget (e.g., icon)
  final List<Widget>? trailing; // Optional trailing widgets (e.g., icons)

  const CustomTopBar({
    Key? key,
    required this.title,
    this.leading,
    this.trailing,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return AppBar(
      title: Text(title),
      centerTitle: true,
      leading: leading,
      automaticallyImplyLeading: leading != null, // Only show back button if leading is not set
      actions: trailing,
      backgroundColor: theme.colorScheme.primaryContainer,
    );
  }
}
