import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/neon_glow.dart';

class VolunteersScreen extends StatelessWidget {
  const VolunteersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [AppColors.neonPink, AppColors.neonOrange],
          ).createShader(bounds),
          child: const Text('Volunteers', style: AppTextStyles.headlineSmall),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.neonPink),
      ),
      body: SafeArea(
        child: _buildMemberGrid(context),
      ),
    );
  }

  Widget _buildMemberGrid(BuildContext context) {
    // Placeholder list of volunteers
    final members = List.generate(6, (index) => {
      'name': 'Volunteer ${index + 1}',
      'role': 'Event Staff',
      'image': '', // Will be replaced by firestore cloud bucket URL later
    });

    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: members.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
      ),
      itemBuilder: (context, index) {
        final member = members[index];
        return NeonGlow(
          color: AppColors.neonPink.withValues(alpha: 0.1),
          blurRadius: 10,
          spreadRadius: 0,
          borderRadius: 20,
          animate: false,
          child: GlassCard(
            borderRadius: 20,
            borderColor: AppColors.glassBorder,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      width: double.infinity,
                      child: const Icon(
                        Icons.volunteer_activism_rounded,
                        size: 48,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    member['name'] as String,
                    style: AppTextStyles.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    member['role'] as String,
                    style: AppTextStyles.labelMedium.copyWith(color: AppColors.neonOrange),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
