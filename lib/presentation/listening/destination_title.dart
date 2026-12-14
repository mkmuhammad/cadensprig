import 'package:flutter/material.dart';

import '../../localization/ui_strings.dart';

/// Applies a consistent accessible heading to the top-level destinations.
class DestinationTitle extends StatelessWidget {
  const DestinationTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      context.ui(title),
      style: Theme.of(context).textTheme.displayMedium
          ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1.6),
    ),
  );
}
