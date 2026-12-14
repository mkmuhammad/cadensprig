import 'package:flutter/material.dart';

/// Public display name. Package identifiers and preference keys remain stable.
const appName = 'Cadensprig';

/// App-bar wordmark paired with the launcher artwork.
class AppBrand extends StatelessWidget {
  const AppBrand({super.key});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: Image.asset(
          'assets/brand/cadensprig.png',
          width: 34,
          height: 34,
          excludeFromSemantics: true,
        ),
      ),
      const SizedBox(width: 10),
      const Flexible(
        child: Text(
          appName,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -.4),
        ),
      ),
    ],
  );
}
