import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ThemeSwitcher extends StatefulWidget {
  final Function() onThemeChanged;
  
  const ThemeSwitcher({super.key, required this.onThemeChanged});

  @override
  State<ThemeSwitcher> createState() => _ThemeSwitcherState();
}

class _ThemeSwitcherState extends State<ThemeSwitcher> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Choose Theme',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 20),
          
          // Blue Theme
          _buildThemeOption(
            'Blue Theme',
            'Original energetic vibe',
            AppTheme.blueTheme,
            ThemeType.blue,
            Icons.water_drop,
          ),
          
          const SizedBox(height: 12),
          
          // Olive Theme  
          _buildThemeOption(
            'Olive Green',
            'Sophisticated & natural',
            AppTheme.oliveTheme,
            ThemeType.olive,
            Icons.eco,
          ),
          
          const SizedBox(height: 12),
          
          // Black Theme
          _buildThemeOption(
            'Black Theme',
            'Clean neutral with black accents',
            AppTheme.blackTheme,
            ThemeType.black,
            Icons.dark_mode,
          ),
        ],
      ),
    );
  }
  
  Widget _buildThemeOption(String title, String subtitle, Color color, ThemeType type, IconData icon) {
    bool isSelected = AppTheme.currentTheme == color;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          AppTheme.switchTheme(type);
        });
        widget.onThemeChanged();
        Navigator.pop(context);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: color == AppTheme.blackTheme ? Colors.white : Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: color,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }
}