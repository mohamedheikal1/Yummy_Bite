import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class LabeledField extends StatelessWidget {
  const LabeledField({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.yummy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: c.textSecondary)),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}