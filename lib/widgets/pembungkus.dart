import 'package:flutter/material.dart';

class Pembungkus extends StatelessWidget {
  final Widget child;

  const Pembungkus({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: child,
      ),
    );
  }
}
