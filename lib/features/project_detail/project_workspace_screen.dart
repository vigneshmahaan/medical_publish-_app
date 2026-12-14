import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/models/research_models.dart';
import '../../core/state/project_state.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/role_header_bar.dart';
import '../../shared/widgets/stage_stepper_bar.dart';
import '../stage1_idea/stage1_idea_view.dart';
import '../stage2_pico/stage2_pico_view.dart';
import '../stage3_matching/stage3_matching_view.dart';
import '../stage4_discussion/stage4_discussion_view.dart';
import '../stage5_study_plan/stage5_study_plan_view.dart';
import '../stage6_protocol/stage6_protocol_view.dart';
import '../stage7_iec/stage7_iec_view.dart';
import '../stage8_manuscript/stage8_manuscript_view.dart';

class ProjectWorkspaceScreen extends ConsumerStatefulWidget {
  const ProjectWorkspaceScreen({super.key});

  @override
  ConsumerState<ProjectWorkspaceScreen> createState() => _ProjectWorkspaceScreenState();
}

class _ProjectWorkspaceScreenState extends ConsumerState<ProjectWorkspaceScreen> {
  ProjectStage? _viewingStageOverride;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final project = state.activeProject;
    final currentStage = _viewingStageOverride ?? project.currentStage;

    Widget stageContent;
    switch (currentStage) {
      case ProjectStage.idea:
        stageContent = Stage1IdeaView(project: project);
        break;
      case ProjectStage.pico:
        stageContent = Stage2PicoView(project: project);
        break;
      case ProjectStage.connectSpecialist:
        stageContent = Stage3MatchingView(project: project);
        break;
      case ProjectStage.jointDiscussion:
        stageContent = Stage4DiscussionView(project: project);
        break;
      case ProjectStage.studyPlan:
        stageContent = Stage5StudyPlanView(project: project);
        break;
      case ProjectStage.protocolReview:
        stageContent = Stage6ProtocolView(project: project);
        break;
      case ProjectStage.iecReadiness:
        stageContent = Stage7IecView(project: project);
        break;
      case ProjectStage.manuscript:
        stageContent = Stage8ManuscriptView(project: project);
        break;
    }

    final role = state.activeRole;
    final currentUser = state.currentUser;
    final roleColor =
        role == UserRole.specialist ? AppTheme.doctorColor : AppTheme.researcherColor;
    final unreadCount = role == UserRole.specialist
        ? state.projects.where((p) => p.assignedSpecialist == null).length
        : state.projects
            .where((p) =>
                p.specialistRequest?.status == RequestStatus.pending ||
                p.assignedSpecialist != null)
            .length;
    final headerGradient = role == UserRole.specialist
        ? const [Color(0xFF071917), Color(0xFF0C2E28), Color(0xFF065F46)]
        : const [Color(0xFF091122), Color(0xFF132245), Color(0xFF1E3A8A)];

    return Scaffold(
      backgroundColor: AppTheme.bgSurface,
      body: Column(
        children: [
          // Unified Flowing Workspace Header
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: headerGradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.14),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Back + Brand + Actions Row
                    Row(
                      children: [
                        Material(
                          color: Colors.white.withValues(alpha: 0.12),
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                              ),
                              child: const Icon(
                                Icons.arrow_back_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        RoleHeaderBar.buildBrandRow(darkSurface: true),
                        const Spacer(),
                        RoleHeaderBar.buildNotificationButton(
                          context: context,
                          ref: ref,
                          state: state,
                          unreadCount: unreadCount,
                          darkSurface: true,
                          isInsideWorkspace: true,
                        ),
                        const SizedBox(width: 8),
                        RoleHeaderBar.buildAccountMenuButton(
                          context: context,
                          ref: ref,
                          currentUser: currentUser,
                          roleColor: roleColor,
                          darkSurface: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Study Metadata Eyebrow + Optional Return-to-Stage Pill
                    Row(
                      children: [
                        Container(
                          width: 3,
                          height: 12,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            gradient: const LinearGradient(
                              colors: [Color(0xFF38BDF8), Color(0xFF818CF8)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${project.clinicalArea}  ·  Mentor: ${project.assignedSpecialist?.name ?? "Unassigned"}',
                            style: GoogleFonts.inter(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFFBAE6FD),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (_viewingStageOverride != null &&
                            _viewingStageOverride != project.currentStage) ...[
                          const SizedBox(width: 8),
                          Material(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () => setState(() => _viewingStageOverride = null),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.my_location_rounded, size: 12, color: Colors.cyanAccent),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Stage ${project.currentStage.stepNumber}',
                                      style: GoogleFonts.inter(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Study Title
                    Text(
                      project.title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Interactive 8-Stage Progress Stepper
          StageStepperBar(
            activeStage: currentStage,
            projectId: project.id,
            projectCurrentStage: project.currentStage,
            onStageSelected: (stage) {
              setState(() {
                _viewingStageOverride = stage;
              });
            },
          ),

          // Main Stage Workspace Body
          Expanded(child: stageContent),
        ],
      ),
    );
  }
}
