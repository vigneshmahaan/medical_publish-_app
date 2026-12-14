import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/models/research_models.dart';
import '../../core/state/project_state.dart';
import '../../core/theme/app_theme.dart';
import '../../features/auth/login_screen.dart';
import '../../features/project_detail/project_workspace_screen.dart';

class RoleHeaderBar extends ConsumerWidget {
  final bool isInsideWorkspace;

  const RoleHeaderBar({
    super.key,
    this.isInsideWorkspace = true,
  });

  static void showNotificationsSheet(
    BuildContext context,
    WidgetRef ref,
    AppState state, {
    bool isInsideWorkspace = false,
  }) {
    final role = state.activeRole;
    final projects = state.projects;

    // Generate context-aware clinical notifications
    final List<Map<String, dynamic>> notifications = [];

    if (role == UserRole.specialist) {
      final unassigned = projects.where((p) => p.assignedSpecialist == null).toList();
      for (final p in unassigned) {
        notifications.add({
          'id': 'notif_${p.id}',
          'projectId': p.id,
          'title': 'New Research Mentorship Proposal',
          'body': '${p.ownerName} requested clinical guidance for "${p.title}" in ${p.clinicalArea}.',
          'time': 'Just now',
          'icon': Icons.school_rounded,
          'color': AppTheme.doctorColor,
          'actionLabel': 'Review & Accept',
          'isUnassigned': true,
        });
      }

      if (projects.isNotEmpty) {
        notifications.add({
          'id': 'notif_collab_update',
          'projectId': projects.first.id,
          'title': 'Protocol Revision Ready for Guide Review',
          'body': 'Stage 06 protocol draft updated with statistical endpoints for SGLT2i HFpEF study.',
          'time': '25m ago',
          'icon': Icons.assignment_turned_in_rounded,
          'color': AppTheme.accentCyan,
          'actionLabel': 'Open Workspace',
          'isUnassigned': false,
        });
      }
    } else {
      // Researcher Notifications - Track sent invites and assigned mentors
      final pendingInvites = projects.where((p) => p.specialistRequest?.status == RequestStatus.pending).toList();
      for (final p in pendingInvites) {
        notifications.add({
          'id': 'notif_invite_${p.id}',
          'projectId': p.id,
          'title': 'Specialist Invite Pending',
          'body': 'Invitation sent to ${p.specialistRequest!.specialistName} for "${p.title}". Awaiting doctor review.',
          'time': 'Pending',
          'icon': Icons.hourglass_top_rounded,
          'color': AppTheme.accentTeal,
          'actionLabel': 'View Proposal',
          'isUnassigned': false,
        });
      }

      final pairedStudies = projects.where((p) => p.assignedSpecialist != null).toList();
      for (final p in pairedStudies) {
        notifications.add({
          'id': 'notif_paired_${p.id}',
          'projectId': p.id,
          'title': 'Faculty Mentor Assigned',
          'body': '${p.assignedSpecialist!.name} is active co-investigator on "${p.title}".',
          'time': 'Active',
          'icon': Icons.handshake_rounded,
          'color': AppTheme.doctorColor,
          'actionLabel': 'Open Workspace',
          'isUnassigned': false,
        });
      }

      notifications.add({
        'id': 'notif_sentinel_scan',
        'projectId': projects.isNotEmpty ? projects.first.id : '',
        'title': 'NeonDB & Sentinel AI Privacy Live',
        'body': 'Cloud database and Zero PHI / PII privacy filters operational.',
        'time': 'Just now',
        'icon': Icons.shield_rounded,
        'color': AppTheme.accentTeal,
        'actionLabel': projects.isNotEmpty ? 'Inspect Audit' : 'Cloud Operational',
        'isUnassigned': false,
      });
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Modal Drag Handle
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Sheet Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryNavy.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.notifications_active_rounded, color: AppTheme.primaryNavy, size: 18),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Clinical Notifications',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.primaryNavy,
                              ),
                            ),
                            Text(
                              '${notifications.length} unread updates for ${role == UserRole.specialist ? "Doctor / Specialist" : "Researcher"}',
                              style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('All notifications marked as read.'),
                            duration: Duration(seconds: 1),
                             behavior: SnackBarBehavior.fixed,
                          ),
                        );
                      },
                      child: const Text('Clear', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
                const Divider(height: 24),

                // Notifications List
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.55,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: notifications.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 10),
                    itemBuilder: (ctx, i) {
                      final item = notifications[i];
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 13,
                                  backgroundColor: (item['color'] as Color).withValues(alpha: 0.15),
                                  child: Icon(item['icon'] as IconData, size: 14, color: item['color'] as Color),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    item['title'] as String,
                                    style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w700),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  item['time'] as String,
                                  style: const TextStyle(fontSize: 10.5, color: AppTheme.textMuted),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              item['body'] as String,
                              style: const TextStyle(fontSize: 11.5, color: AppTheme.textSecondary, height: 1.35),
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  final projectId = (item['projectId'] as String?) ?? '';
                                  if (projectId.isNotEmpty) {
                                    if (item['isUnassigned'] == true && role == UserRole.specialist) {
                                      ref.read(appStateProvider.notifier).acceptMentorship(projectId);
                                    } else {
                                      ref.read(appStateProvider.notifier).setActiveProject(projectId);
                                    }
                                    if (!isInsideWorkspace) {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) => const ProjectWorkspaceScreen(),
                                        ),
                                      );
                                    }
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: item['color'] as Color,
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  minimumSize: const Size(0, 30),
                                ),
                                child: Text(
                                  item['actionLabel'] as String,
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Editorial ClinResearch mark + wordmark shared across dark hero & light bars.
  static Widget buildBrandRow({bool darkSurface = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: darkSurface
                ? LinearGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.22),
                      Colors.white.withValues(alpha: 0.08),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : const LinearGradient(
                    colors: [Color(0xFF0F172A), Color(0xFF4F46E5), Color(0xFF0F766E)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
            border: darkSurface
                ? Border.all(color: Colors.white.withValues(alpha: 0.22), width: 1)
                : null,
            boxShadow: darkSurface
                ? null
                : [
                    BoxShadow(
                      color: const Color(0xFF4F46E5).withValues(alpha: 0.22),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
          ),
          child: const Icon(
            Icons.monitor_heart_rounded,
            color: Colors.white,
            size: 18,
          ),
        ),
        const SizedBox(width: 10),
        RichText(
          text: TextSpan(
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
            children: [
              TextSpan(
                text: 'Clin',
                style: TextStyle(
                  color: darkSurface ? Colors.white : AppTheme.primaryNavy,
                ),
              ),
              TextSpan(
                text: 'Research',
                style: TextStyle(
                  color: darkSurface ? const Color(0xFFA5B4FC) : const Color(0xFF7C3AED),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Frosted or light notification circle button with unread badge.
  static Widget buildNotificationButton({
    required BuildContext context,
    required WidgetRef ref,
    required AppState state,
    required int unreadCount,
    bool darkSurface = false,
    bool isInsideWorkspace = false,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: darkSurface
              ? Colors.white.withValues(alpha: 0.12)
              : const Color(0xFFF8FAFC),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => showNotificationsSheet(
              context,
              ref,
              state,
              isInsideWorkspace: isInsideWorkspace,
            ),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: darkSurface
                      ? Colors.white.withValues(alpha: 0.20)
                      : const Color(0xFFE2E8F0),
                ),
              ),
              child: Icon(
                Icons.notifications_none_rounded,
                color: darkSurface ? Colors.white : AppTheme.primaryNavy,
                size: 19,
              ),
            ),
          ),
        ),
        if (unreadCount > 0)
          Positioned(
            right: -1,
            top: -1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1.5),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: darkSurface ? const Color(0xFF0F172A) : Colors.white,
                  width: 1.5,
                ),
              ),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              child: Text(
                '$unreadCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 8.5,
                  fontWeight: FontWeight.w800,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }

  /// User avatar dropdown menu for Cloud Sync and Sign Out.
  static Widget buildAccountMenuButton({
    required BuildContext context,
    required WidgetRef ref,
    required UserProfile currentUser,
    required Color roleColor,
    bool darkSurface = false,
  }) {
    return PopupMenuButton<String>(
      tooltip: 'Account Menu',
      offset: const Offset(0, 46),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      color: Colors.white,
      elevation: 8,
      onSelected: (value) {
        if (value == 'sync') {
          ref.read(appStateProvider.notifier).refreshFromNeonDb();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Synchronized with cloud database.'),
              duration: Duration(seconds: 2),
              behavior: SnackBarBehavior.fixed,
            ),
          );
        } else if (value == 'logout') {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const LoginScreen()),
            (route) => false,
          );
        }
      },
      itemBuilder: (ctx) => [
        PopupMenuItem<String>(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                currentUser.name,
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: AppTheme.primaryNavy,
                ),
              ),
              Text(
                currentUser.email,
                style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textSecondary),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'sync',
          child: Row(
            children: [
              Icon(Icons.cloud_sync_rounded, size: 17, color: AppTheme.accentCyan),
              SizedBox(width: 10),
              Text('Sync Data', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout_rounded, size: 17, color: AppTheme.errorRed),
              SizedBox(width: 10),
              Text('Sign Out', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.errorRed)),
            ],
          ),
        ),
      ],
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: darkSurface
                    ? [Colors.white.withValues(alpha: 0.25), roleColor.withValues(alpha: 0.85)]
                    : [AppTheme.primaryNavy, roleColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: darkSurface
                    ? Colors.white.withValues(alpha: 0.35)
                    : const Color(0xFFE2E8F0),
                width: 1.5,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              currentUser.avatarInitials,
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (currentUser.isVerified)
            Positioned(
              right: -1,
              bottom: -1,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: AppTheme.doctorColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: darkSurface ? const Color(0xFF0F172A) : Colors.white,
                    width: 1.8,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final currentRole = state.activeRole;
    final currentUser = state.currentUser;

    final Color roleColor = currentRole == UserRole.specialist
        ? AppTheme.doctorColor
        : AppTheme.researcherColor;
    final Color roleBg = currentRole == UserRole.specialist
        ? const Color(0xFFECFDF5)
        : const Color(0xFFEFF6FF);
    final String roleLabel = currentRole == UserRole.specialist
        ? 'Specialist'
        : 'Researcher';

    final unreadCount = currentRole == UserRole.specialist
        ? state.projects.where((p) => p.assignedSpecialist == null).length
        : state.projects
            .where((p) =>
                p.specialistRequest?.status == RequestStatus.pending ||
                p.assignedSpecialist != null)
            .length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            // Leading Back Button (Workspace) or Editorial Brand Squircle
            if (isInsideWorkspace) ...[
              Material(
                color: const Color(0xFFF1F5F9),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      color: AppTheme.primaryNavy,
                      size: 19,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],

            // Brand + Role Chip + User Subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              buildBrandRow(),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                                decoration: BoxDecoration(
                                  color: roleBg,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: roleColor.withValues(alpha: 0.28),
                                    width: 0.9,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 5.5,
                                      height: 5.5,
                                      decoration: BoxDecoration(
                                        color: roleColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      roleLabel,
                                      style: GoogleFonts.inter(
                                        color: roleColor,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${currentUser.name} · ${currentUser.institution}',
                    style: GoogleFonts.inter(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            buildNotificationButton(
              context: context,
              ref: ref,
              state: state,
              unreadCount: unreadCount,
              isInsideWorkspace: isInsideWorkspace,
            ),
            const SizedBox(width: 8),

            buildAccountMenuButton(
              context: context,
              ref: ref,
              currentUser: currentUser,
              roleColor: roleColor,
            ),
          ],
        ),
      ),
    );
  }
}
