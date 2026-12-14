import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/models/research_models.dart';
import '../../core/theme/app_theme.dart';

class StageStepperBar extends ConsumerWidget {
  final ProjectStage activeStage;
  final String projectId;
  final ProjectStage? projectCurrentStage;
  final ValueChanged<ProjectStage> onStageSelected;

  const StageStepperBar({
    super.key,
    required this.activeStage,
    required this.projectId,
    this.projectCurrentStage,
    required this.onStageSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stages = ProjectStage.values;

    return Container(
      color: AppTheme.bgSurface,
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF2FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'STAGE 0${activeStage.stepNumber} / 08',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF4F46E5),
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    activeStage.subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: stages.map((stage) {
                final currentReached = projectCurrentStage ?? activeStage;
                final isCurrent = stage == activeStage;
                final isCompleted = stage.stepNumber < currentReached.stepNumber;
                final isLocked = stage.stepNumber > currentReached.stepNumber;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        if (isLocked) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Stage 0${stage.stepNumber} (${stage.title}) unlocks after Stage 0${currentReached.stepNumber}.',
                              ),
                              behavior: SnackBarBehavior.fixed,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                          return;
                        }
                        onStageSelected(stage);
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                        decoration: BoxDecoration(
                          color: isCurrent
                              ? const Color(0xFF0F172A)
                              : (isCompleted
                                  ? const Color(0xFFECFDF5)
                                  : Colors.white),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isCurrent
                                ? const Color(0xFF0F172A)
                                : (isCompleted
                                    ? const Color(0xFFA7F3D0)
                                    : const Color(0xFFE2E8F0)),
                            width: 1,
                          ),
                          boxShadow: isCurrent
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF0F172A).withValues(alpha: 0.14),
                                    blurRadius: 10,
                                    offset: const Offset(0, 3),
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 19,
                              height: 19,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: isCurrent
                                    ? const LinearGradient(
                                        colors: [Color(0xFF38BDF8), Color(0xFF818CF8)],
                                      )
                                    : null,
                                color: isCurrent
                                    ? null
                                    : (isCompleted
                                        ? AppTheme.doctorColor
                                        : const Color(0xFFF1F5F9)),
                              ),
                              child: Center(
                                child: isCompleted
                                    ? const Icon(
                                        Icons.check_rounded,
                                        size: 12,
                                        color: Colors.white,
                                      )
                                    : Text(
                                        '${stage.stepNumber}',
                                        style: GoogleFonts.plusJakartaSans(
                                          color: isCurrent ? Colors.white : const Color(0xFF64748B),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(width: 7),
                            Text(
                              stage.title,
                              style: GoogleFonts.inter(
                                fontSize: 11.5,
                                fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w600,
                                color: isCurrent
                                    ? Colors.white
                                    : (isCompleted ? AppTheme.primaryNavy : const Color(0xFF64748B)),
                              ),
                            ),
                            if (isLocked) ...[
                              const SizedBox(width: 5),
                              const Icon(
                                Icons.lock_outline_rounded,
                                size: 12,
                                color: Color(0xFF94A3B8),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
