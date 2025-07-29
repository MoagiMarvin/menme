import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CategoryButton extends StatefulWidget {
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  const CategoryButton({
    super.key,
    required this.label,
    this.isSelected = false,
    this.onTap,
  });

  @override
  State<CategoryButton> createState() => _CategoryButtonState();
}

class _CategoryButtonState extends State<CategoryButton> {
  
  // Get icon for each category
  IconData _getIconForCategory(String label) {
    switch (label.toLowerCase()) {
      case 'bachelor':
        return Icons.home_rounded;
      case 'single':
        return Icons.bed_rounded;
      case 'house':
        return Icons.house_rounded;
      case 'apartment':
        return Icons.apartment_rounded;
      case 'lodge':
        return Icons.cabin_rounded;
      case 'guest house':
        return Icons.villa_rounded;
      case 'flat':
        return Icons.business_rounded;
      case 'holiday home':
        return Icons.holiday_village_rounded;
      default:
        return Icons.home_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          width: 90,
          height: 80,
          decoration: BoxDecoration(
            color: widget.isSelected ? AppTheme.primaryColor : AppTheme.cardBackground,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: widget.isSelected ? AppTheme.primaryColor : Colors.grey[300]!,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _getIconForCategory(widget.label),
                color: widget.isSelected 
                  ? Colors.white 
                  : AppTheme.iconColor,
                size: 28,
              ),
              const SizedBox(height: 6),
              Text(
                widget.label,
                style: TextStyle(
                  color: widget.isSelected ? Colors.white : AppTheme.textSecondary,
                  fontWeight: widget.isSelected ? FontWeight.w600 : FontWeight.w500,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}