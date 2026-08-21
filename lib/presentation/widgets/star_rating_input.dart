import 'package:flutter/material.dart';

import '../../core/constants/app_criteria.dart';

class StarRatingInput extends StatelessWidget {
  const StarRatingInput({super.key, required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.outline;
    return Row(
      children: List.generate(AppCriteria.maxStars, (index) {
        final starValue = index + 1;
        final filled = starValue <= value;
        return IconButton(
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          icon: Icon(
            filled ? Icons.star_rounded : Icons.star_border_rounded,
            color: filled ? Colors.amber : outline,
            size: 28,
          ),
          onPressed: () => onChanged(starValue),
          tooltip: '$starValue estrela${starValue > 1 ? 's' : ''}',
        );
      }),
    );
  }
}
