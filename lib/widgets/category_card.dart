import 'package:flutter/material.dart';

class CategoryCard extends StatelessWidget {
  final String category;
  final int learnedCount;
  final int totalCount;
  final Color color;
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.category,
    required this.learnedCount,
    required this.totalCount,
    required this.color,
    required this.onTap,
  });

  static IconData iconForCategory(String category) {
    switch (category) {
      case 'Greetings':
        return Icons.waving_hand_rounded;
      case 'Daily Life':
        return Icons.wb_sunny_rounded;
      case 'Food':
        return Icons.restaurant_rounded;
      case 'Travel':
        return Icons.flight_takeoff_rounded;
      case 'Education':
        return Icons.menu_book_rounded;
      case 'Family':
        return Icons.family_restroom_rounded;
      case 'Numbers':
        return Icons.pin_rounded;
      case 'Animals':
        return Icons.pets_rounded;
      case 'Colors':
        return Icons.palette_rounded;
      case 'Common Expressions':
        return Icons.chat_bubble_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = totalCount == 0 ? 0.0 : learnedCount / totalCount;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      iconForCategory(category),
                      color: color,
                      size: 22,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '$learnedCount/$totalCount',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                category,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: ratio.clamp(0.0, 1.0)),
                  duration: const Duration(milliseconds: 450),
                  builder: (context, val, _) {
                    return LinearProgressIndicator(
                      value: val,
                      minHeight: 6,
                      backgroundColor: color.withValues(alpha: 0.15),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
