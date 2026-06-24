import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_card.dart';
import '../../domain/entities/child.dart';

class ChildCard extends StatelessWidget {
  final Child child;
  final String daycareName;
  final bool isActive;
  final VoidCallback? onTap;
  final VoidCallback? onSelectActive;

  const ChildCard({
    super.key,
    required this.child,
    required this.daycareName,
    this.isActive = false,
    this.onTap,
    this.onSelectActive,
  });

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      onTap: onTap,
      borderSide: isActive 
          ? const BorderSide(color: AppColors.primary, width: 2) 
          : const BorderSide(color: AppColors.border, width: 1),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: isActive 
                  ? AppColors.primary.withOpacity(0.12) 
                  : AppColors.textSecondary.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.face_rounded,
              color: isActive ? AppColors.primary : AppColors.textSecondary,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        child.fullName,
                        style: AppTextStyles.titleMedium.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (isActive)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.success.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Activo',
                          style: TextStyle(
                            color: AppColors.success,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Código: ${child.code}  •  Edad: ${child.age} años',
                  style: AppTextStyles.bodyMedium,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.home_work_rounded, size: 14, color: AppColors.textLight),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        daycareName,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (!isActive && onSelectActive != null) ...[
            const SizedBox(width: 12),
            IconButton(
              icon: const Icon(Icons.play_circle_outline_rounded, color: AppColors.primary, size: 28),
              tooltip: 'Monitorear este niño',
              onPressed: onSelectActive,
            ),
          ],
        ],
      ),
    );
  }
}
