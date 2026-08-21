import 'package:flutter/material.dart';

class StarRatingDisplay extends StatelessWidget {
  const StarRatingDisplay({super.key, required this.value, this.max = 5});

  final int value;
  final int max;

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.outline;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(max, (index) {
        final filled = index < value;
        return Icon(
          filled ? Icons.star_rounded : Icons.star_border_rounded,
          color: filled ? Colors.amber : outline,
          size: 18,
        );
      }),
    );
  }
}
