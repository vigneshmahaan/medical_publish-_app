import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/models/research_models.dart';
import '../../core/state/project_state.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/innovative_nav_bar.dart';
import '../../shared/widgets/role_header_bar.dart';
import '../auth/login_screen.dart';
import '../project_detail/project_workspace_screen.dart';
import '../../shared/widgets/shimmer_loading.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedTab = 0;
  String _doctorExploreFilter = 'All'; // 'All', 'Open', 'MyCollabs'
  String _doctorSearchQuery = '';

  void _openProject(String projectId) {
    ref.read(appStateProvider.notifier).setActiveProject(projectId);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const ProjectWorkspaceScreen()),
    );
  }

  InputDecoration _newStudyFieldDecoration({
    required String hint,
    required IconData icon,
    String? errorText,
  }) {
    const borderColor = Color(0xFFE2E8F0);
    const focusColor = Color(0xFF4F46E5);
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.inter(
        fontSize: 13,
        color: const Color(0xFF94A3B8),
      ),
      errorText: errorText,
      prefixIcon: Icon(icon, size: 18, color: const Color(0xFF64748B)),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: focusColor, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppTheme.errorRed),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppTheme.errorRed, width: 1.4),
      ),
    );
  }

  void _showNewProjectDialog() {
    final titleController = TextEditingController();
    final areaController = TextEditingController();
    final observationController = TextEditingController();
    const quickSpecialties = [
      'Cardiology',
      'Pulmonology',
      'Neurology',
      'Oncology',
      'Endocrinology',
      'General Medicine',
    ];
    String? titleError;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final selectedArea = areaController.text.trim();
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x220F172A),
                    blurRadius: 28,
                    offset: Offset(0, -6),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(
                    left: 20,
                    right: 20,
                    top: 12,
                    bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Drag handle
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE2E8F0),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Header Row
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(13),
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF0F172A),
                                  Color(0xFF4F46E5),
                                  Color(0xFF0D9488),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFF4F46E5,
                                  ).withValues(alpha: 0.24),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.science_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 13),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'STAGE 01 · IDEA FRAMING',
                                  style: GoogleFonts.inter(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF4F46E5),
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'New Clinical Study',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 18.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.primaryNavy,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Material(
                            color: const Color(0xFFF1F5F9),
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => Navigator.pop(sheetCtx),
                              child: const SizedBox(
                                width: 34,
                                height: 34,
                                child: Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(height: 1, color: Color(0xFFF1F5F9)),
                      const SizedBox(height: 16),

                      // Study Title
                      Text(
                        'Study Title',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryNavy,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: titleController,
                        onChanged: (_) {
                          if (titleError != null) {
                            setSheetState(() => titleError = null);
                          }
                        },
                        style: GoogleFonts.inter(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.primaryNavy,
                        ),
                        decoration: _newStudyFieldDecoration(
                          hint: 'e.g. Troponin in Acute Pulmonary Embolism',
                          icon: Icons.edit_note_rounded,
                          errorText: titleError,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Specialty + Quick Suggestions
                      Text(
                        'Clinical Specialty',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryNavy,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: areaController,
                        onChanged: (_) => setSheetState(() {}),
                        style: GoogleFonts.inter(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.primaryNavy,
                        ),
                        decoration: _newStudyFieldDecoration(
                          hint: 'Type or pick a department below',
                          icon: Icons.local_hospital_outlined,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 30,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: quickSpecialties.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 6),
                          itemBuilder: (_, idx) {
                            final spec = quickSpecialties[idx];
                            final isSelected =
                                selectedArea.toLowerCase() ==
                                spec.toLowerCase();
                            return GestureDetector(
                              onTap: () {
                                setSheetState(() {
                                  areaController.text = spec;
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(
                                          0xFF4F46E5,
                                        ).withValues(alpha: 0.10)
                                      : const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isSelected
                                        ? const Color(0xFF4F46E5)
                                        : const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: Text(
                                  spec,
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? const Color(0xFF4F46E5)
                                        : AppTheme.textSecondary,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Clinical Observation
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Clinical Observation',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primaryNavy,
                            ),
                          ),
                          Text(
                            'Optional',
                            style: GoogleFonts.inter(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: observationController,
                        maxLines: 3,
                        style: GoogleFonts.inter(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.primaryNavy,
                        ),
                        decoration: _newStudyFieldDecoration(
                          hint:
                              'Patient cohort, care setting, and key clinical pattern observed...',
                          icon: Icons.notes_rounded,
                        ),
                      ),
                      const SizedBox(height: 22),

                      // Glossy Obsidian CTA
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            final title = titleController.text.trim();
                            if (title.isEmpty) {
                              setSheetState(() {
                                titleError = 'Enter a study title to continue.';
                              });
                              return;
                            }
                            final area = areaController.text.trim().isNotEmpty
                                ? areaController.text.trim()
                                : 'General Medicine';
                            final obs = observationController.text.trim();

                            final newId = ref
                                .read(appStateProvider.notifier)
                                .createNewProject(
                                  title: title,
                                  clinicalArea: area,
                                  observationText: obs,
                                );

                            Navigator.pop(sheetCtx);
                            _openProject(newId);
                          },
                          child: Ink(
                            height: 52,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: const LinearGradient(
                                colors: [Color(0xFF1E293B), Color(0xFF090D16)],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.14),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFF0F172A,
                                  ).withValues(alpha: 0.22),
                                  blurRadius: 14,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Start Study',
                                    style: GoogleFonts.plusJakartaSans(
                                      color: Colors.white,
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.1,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Container(
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white.withValues(
                                        alpha: 0.14,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showDoctorProposalDetailsModal(ResearchProject p) {
    final state = ref.read(appStateProvider);
    final user = state.currentUser;
    final isAssigned = p.assignedSpecialist != null;
    final isMyCollab = p.assignedSpecialist?.id == user.id;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.88,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  // Drag Handle
                  Container(
                    margin: const EdgeInsets.only(top: 10, bottom: 6),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),

                  // Header Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isAssigned
                                  ? AppTheme.primaryNavy
                                  : AppTheme.doctorColor,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              isAssigned
                                  ? (isMyCollab
                                        ? 'YOUR CO-AUTHORED STUDY'
                                        : 'MENTORED STUDY')
                                  : 'STUDY LAUNCH PROPOSAL',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.bgSurface,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppTheme.borderSubtle),
                            ),
                            child: Text(
                              p.clinicalArea.isNotEmpty
                                  ? p.clinicalArea
                                  : 'Cardiology',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primaryNavy,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, size: 20),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),

                  // Scrollable Content
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.all(18),
                      children: [
                        // Study Title
                        Text(
                          p.title,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primaryNavy,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Principal Investigator Dossier Card
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: AppTheme.primaryNavy
                                    .withValues(alpha: 0.1),
                                child: Text(
                                  p.ownerName.isNotEmpty
                                      ? p.ownerName
                                            .split(' ')
                                            .where((s) => s.isNotEmpty)
                                            .take(2)
                                            .map((s) => s[0])
                                            .join()
                                            .toUpperCase()
                                      : 'PI',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                    color: AppTheme.primaryNavy,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Principal Investigator: ${p.ownerName}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.primaryNavy,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    const Text(
                                      'Lead Clinical Fellow / Researcher • Department of Medicine',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Section 1: Clinical Observation & Background Puzzle
                        const Row(
                          children: [
                            Icon(
                              Icons.lightbulb_outline_rounded,
                              size: 16,
                              color: AppTheme.accentTeal,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Clinical Observation & Background Puzzle',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.bgSurface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppTheme.borderSubtle),
                          ),
                          child: Text(
                            p.observationText.isNotEmpty
                                ? p.observationText
                                : 'No specific observation text provided. Study is in initial protocol design.',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppTheme.textPrimary,
                              height: 1.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Section 2: AI Clarified Question & Evidence Score
                        Row(
                          children: [
                            const Icon(
                              Icons.auto_awesome_rounded,
                              size: 16,
                              color: AppTheme.doctorColor,
                            ),
                            const SizedBox(width: 6),
                            const Expanded(
                              child: Text(
                                'AI-Clarified Research Question',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECFDF5),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: const Color(0xFF6EE7B7),
                                ),
                              ),
                              child: Text(
                                '${p.clarityScore.toInt()}% Clarity Rating',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.doctorColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFFECFDF5,
                            ).withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF6EE7B7)),
                          ),
                          child: Text(
                            p.aiClarifiedQuestion.isNotEmpty
                                ? p.aiClarifiedQuestion
                                : p.title,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryNavy,
                              height: 1.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Section 3: Comprehensive 6-Pillar PICO Clinical Framework
                        Row(
                          children: [
                            const Icon(
                              Icons.view_module_rounded,
                              size: 16,
                              color: AppTheme.primaryNavy,
                            ),
                            const SizedBox(width: 6),
                            const Expanded(
                              child: Text(
                                'PICO Clinical Framework Parameters',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: p.pico.isConfirmed
                                    ? const Color(0xFFECFDF5)
                                    : const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                p.pico.isConfirmed
                                    ? 'Structured & Validated'
                                    : 'Pre-Structured',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: p.pico.isConfirmed
                                      ? AppTheme.doctorColor
                                      : AppTheme.researcherColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        _buildPicoModalTile(
                          letter: 'P',
                          title: 'Target Population / Patient Cohort',
                          content: p.pico.population.isNotEmpty
                              ? p.pico.population
                              : 'Patients meeting clinical inclusion criteria for ${p.clinicalArea}',
                          color: const Color(0xFF0284C7),
                          icon: Icons.people_alt_outlined,
                        ),
                        const SizedBox(height: 6),
                        _buildPicoModalTile(
                          letter: 'I',
                          title: 'Intervention / Clinical Protocol',
                          content: p.pico.intervention.isNotEmpty
                              ? p.pico.intervention
                              : 'Investigational therapy / protocolized intervention under evaluation',
                          color: const Color(0xFF0F766E),
                          icon: Icons.medication_outlined,
                        ),
                        const SizedBox(height: 6),
                        _buildPicoModalTile(
                          letter: 'C',
                          title: 'Comparison / Control Group',
                          content: p.pico.comparison.isNotEmpty
                              ? p.pico.comparison
                              : 'Standard guideline-directed medical therapy or matched controls',
                          color: const Color(0xFFD97706),
                          icon: Icons.compare_arrows_rounded,
                        ),
                        const SizedBox(height: 6),
                        _buildPicoModalTile(
                          letter: 'O',
                          title: 'Primary & Secondary Outcomes',
                          content: p.pico.outcome.isNotEmpty
                              ? p.pico.outcome
                              : 'Primary clinical efficacy endpoints and biomarker changes',
                          color: const Color(0xFF10B981),
                          icon: Icons.flag_outlined,
                        ),
                        const SizedBox(height: 6),
                        _buildPicoModalTile(
                          letter: 'T',
                          title: 'Study Timeframe & Duration',
                          content: p.pico.timeframe.isNotEmpty
                              ? p.pico.timeframe
                              : '12 - 24 months clinical prospective follow-up',
                          color: const Color(0xFF8B5CF6),
                          icon: Icons.timer_outlined,
                        ),
                        const SizedBox(height: 6),
                        _buildPicoModalTile(
                          letter: 'S',
                          title: 'Clinical Setting & Site Access',
                          content: p.pico.setting.isNotEmpty
                              ? p.pico.setting
                              : 'Tertiary Academic Health Sciences Center & Specialist OPD',
                          color: const Color(0xFF64748B),
                          icon: Icons.local_hospital_outlined,
                        ),
                        const SizedBox(height: 16),

                        // Section 4: MeSH Medical Subject Keywords
                        if (p.meshKeywords.isNotEmpty) ...[
                          const Row(
                            children: [
                              Icon(
                                Icons.tag_rounded,
                                size: 15,
                                color: AppTheme.textSecondary,
                              ),
                              SizedBox(width: 5),
                              Text(
                                'MeSH Medical Subject Headings',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: p.meshKeywords.map((kw) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.bgSurface,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: AppTheme.borderSubtle,
                                  ),
                                ),
                                child: Text(
                                  kw,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 18),
                        ],

                        // Mentorship Notice
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFBFDBFE)),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.verified_user_outlined,
                                size: 18,
                                color: AppTheme.researcherColor,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Accepting unlocks Stage 04 Joint Discussion & co-author workspace.',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: Color(0xFF1E3A8A),
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),

                  // Bottom Action Bar
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        top: BorderSide(color: Colors.grey.shade200),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _openProject(p.id);
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Open Workspace',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                        ),
                        if (!isAssigned) ...[
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                ref
                                    .read(appStateProvider.notifier)
                                    .acceptMentorship(p.id);
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Accepted mentorship for "${p.title}"!',
                                    ),
                                    behavior: SnackBarBehavior.fixed,
                                  ),
                                );
                                _openProject(p.id);
                              },
                              icon: const Icon(
                                Icons.handshake_rounded,
                                size: 16,
                              ),
                              label: const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Accept & Join',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.doctorColor,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPicoModalTile({
    required String letter,
    required String title,
    required String content,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.bgSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            alignment: Alignment.center,
            child: Text(
              letter,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 12, color: color),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  content,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textPrimary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final user = state.currentUser;
    final role = state.activeRole;
    final projects = state.projects;

    final unreadCount = role == UserRole.specialist
        ? state.projects.where((p) => p.assignedSpecialist == null).length
        : state.projects
              .where(
                (p) =>
                    p.specialistRequest?.status == RequestStatus.pending ||
                    p.assignedSpecialist != null,
              )
              .length;

    return Scaffold(
      extendBody: true,
      backgroundColor: AppTheme.bgSurface,
      body: _buildCurrentTabContent(_selectedTab, user, role, state, projects),
      bottomNavigationBar: InnovativeNavBar(
        currentIndex: _selectedTab,
        onTabSelected: (index) {
          setState(() {
            _selectedTab = index;
          });
        },
        onNewStudyPressed: _showNewProjectDialog,
        unreadCount: unreadCount,
        role: role,
        userInitials: user.avatarInitials,
      ),
    );
  }

  Widget _buildFlowingTopCanvas({
    required UserProfile user,
    required UserRole role,
    required AppState state,
    required Widget child,
    double bottomPadding = 24,
  }) {
    final unreadCount = role == UserRole.specialist
        ? state.projects.where((p) => p.assignedSpecialist == null).length
        : state.projects
              .where(
                (p) =>
                    p.specialistRequest?.status == RequestStatus.pending ||
                    p.assignedSpecialist != null,
              )
              .length;
    final roleColor = role == UserRole.specialist
        ? AppTheme.doctorColor
        : AppTheme.researcherColor;
    final gradientColors = role == UserRole.specialist
        ? const [Color(0xFF071917), Color(0xFF0C2E28), Color(0xFF065F46)]
        : const [Color(0xFF091122), Color(0xFF132245), Color(0xFF1E3A8A)];

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.16),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Subtle ambient clinical glow accents
          Positioned(
            top: -50,
            right: -35,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    (role == UserRole.specialist
                            ? const Color(0xFF34D399)
                            : const Color(0xFF60A5FA))
                        .withValues(alpha: 0.16),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            left: -40,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF8B5CF6).withValues(alpha: 0.12),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(18, 12, 18, bottomPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Integrated top utility row — flows directly inside the hero canvas
                  Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: RoleHeaderBar.buildBrandRow(
                              darkSurface: true,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Mentors / Explore shortcut moved cleanly from navbar into top header
                      Material(
                        color: _selectedTab == 1
                            ? Colors.white.withValues(alpha: 0.24)
                            : Colors.white.withValues(alpha: 0.11),
                        borderRadius: BorderRadius.circular(20),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            setState(() {
                              _selectedTab = _selectedTab == 1 ? 0 : 1;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _selectedTab == 1
                                    ? Colors.cyanAccent.withValues(alpha: 0.7)
                                    : Colors.white.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  role == UserRole.specialist
                                      ? Icons.explore_outlined
                                      : Icons.diversity_3_rounded,
                                  size: 15,
                                  color: _selectedTab == 1
                                      ? Colors.cyanAccent
                                      : Colors.white,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  role == UserRole.specialist
                                      ? 'Explore'
                                      : 'Mentors',
                                  style: GoogleFonts.inter(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                if (unreadCount > 0) ...[
                                  const SizedBox(width: 5),
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF34D399),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      RoleHeaderBar.buildNotificationButton(
                        context: context,
                        ref: ref,
                        state: state,
                        unreadCount: unreadCount,
                        darkSurface: true,
                      ),
                      const SizedBox(width: 8),
                      RoleHeaderBar.buildAccountMenuButton(
                        context: context,
                        ref: ref,
                        currentUser: user,
                        roleColor: roleColor,
                        darkSurface: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  child,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentTabContent(
    int tabIndex,
    UserProfile user,
    UserRole role,
    AppState state,
    List<ResearchProject> projects,
  ) {
    switch (tabIndex) {
      case 1:
        return _buildMentorshipInboxTab(state, role);
      case 2:
        return _buildProfileTab(user, role, state);
      case 0:
      default:
        return _buildStudiesHub(user, role, state, projects);
    }
  }

  Widget _buildStudiesHub(
    UserProfile user,
    UserRole role,
    AppState state,
    List<ResearchProject> projects,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 108),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Unified Flowing Header Canvas (includes integrated Glass Metric Dock)
          _buildHeroBanner(user, role, state),
          const SizedBox(height: 20),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Priority Action Card (Specialist triage only)
                if (role == UserRole.specialist) ...[
                  _buildSpecialistPriorityAction(state),
                  const SizedBox(height: 18),
                ],

                // Clean Editorial Studies Header
                Row(
                  children: [
                    Text(
                      'Studies',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF2FF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${projects.length}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF4F46E5),
                        ),
                      ),
                    ),
                    const Spacer(),
                    Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {
                          ref
                              .read(appStateProvider.notifier)
                              .refreshFromNeonDb();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Clinical workspace synchronized.'),
                              duration: Duration(seconds: 2),
                              behavior: SnackBarBehavior.fixed,
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.sync_rounded,
                                size: 14,
                                color: AppTheme.accentCyan,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'Sync',
                                style: GoogleFonts.inter(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryNavy,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Projects List or Modern Pipeline Showcase Empty State
                if (projects.isEmpty)
                  _buildEmptyStudiesShowcase()
                else
                  ...projects.map(
                    (project) => _buildProjectCard(project, role),
                  ),
                const SizedBox(height: 20),

                // Clinical Research Toolkit
                _buildClinicalToolkit(),
                const SizedBox(height: 36),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMentorshipInboxTab(AppState state, UserRole role) {
    final user = state.currentUser;
    final allProjects = state.projects;
    final unassigned = allProjects
        .where((p) => p.assignedSpecialist == null)
        .toList();
    final myPaired = allProjects
        .where((p) => p.assignedSpecialist?.id == user.id)
        .toList();
    final paired = allProjects
        .where((p) => p.assignedSpecialist != null)
        .toList();

    // Filter projects for the specialist explore view
    final filteredProjects = allProjects.where((p) {
      final matchesSearch =
          _doctorSearchQuery.isEmpty ||
          p.title.toLowerCase().contains(_doctorSearchQuery.toLowerCase()) ||
          p.clinicalArea.toLowerCase().contains(
            _doctorSearchQuery.toLowerCase(),
          ) ||
          p.ownerName.toLowerCase().contains(_doctorSearchQuery.toLowerCase());
      if (!matchesSearch) return false;

      if (_doctorExploreFilter == 'Open') {
        return p.assignedSpecialist == null;
      } else if (_doctorExploreFilter == 'MyCollabs') {
        return p.assignedSpecialist?.id == user.id;
      } else if (_doctorExploreFilter == 'Paired') {
        return p.assignedSpecialist != null;
      }
      return true; // 'All'
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 108),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildFlowingTopCanvas(
            user: user,
            role: role,
            state: state,
            bottomPadding: 22,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                  child: const Icon(
                    Icons.explore_rounded,
                    color: Colors.cyanAccent,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        role == UserRole.specialist
                            ? 'Explore Studies'
                            : 'Specialist Mentors',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        role == UserRole.specialist
                            ? '${allProjects.length} active · ${unassigned.length} open for mentorship'
                            : 'Verified department faculty & mentors',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 850),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Search & Filter Explorer Bar (for Doctor / Specialist explore)
                    if (role == UserRole.specialist) ...[
                      // Search Input
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: TextField(
                          onChanged: (val) {
                            setState(() {
                              _doctorSearchQuery = val.trim();
                            });
                          },
                          decoration: InputDecoration(
                            hintText:
                                'Search live studies by keyword, discipline, or PI...',
                            hintStyle: const TextStyle(
                              fontSize: 12.5,
                              color: AppTheme.textMuted,
                            ),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              size: 20,
                              color: AppTheme.primaryNavy,
                            ),
                            suffixIcon: _doctorSearchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(
                                      Icons.clear_rounded,
                                      size: 18,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _doctorSearchQuery = '';
                                      });
                                    },
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Category Filter Chips
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildExploreChip(
                              'All',
                              'All (${allProjects.length})',
                            ),
                            const SizedBox(width: 8),
                            _buildExploreChip(
                              'Open',
                              'Open (${unassigned.length})',
                            ),
                            const SizedBox(width: 8),
                            _buildExploreChip(
                              'MyCollabs',
                              'My Collabs (${myPaired.length})',
                            ),
                            const SizedBox(width: 8),
                            _buildExploreChip(
                              'Paired',
                              'Paired (${paired.length})',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Section Title
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            role == UserRole.specialist
                                ? 'Researcher Study Launches (${filteredProjects.length})'
                                : 'Active Collaborative Studies (${allProjects.length})',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.doctorColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: AppTheme.doctorColor.withValues(
                                alpha: 0.3,
                              ),
                              width: 0.8,
                            ),
                          ),
                          child: const Text(
                            'Live Cloud',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.doctorColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    if (state.isSyncing && filteredProjects.isEmpty)
                      const ShimmerProjectList(itemCount: 3)
                    else if (filteredProjects.isEmpty)
                      Card(
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(28),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(
                                  Icons.folder_open_rounded,
                                  color: Colors.grey.shade400,
                                  size: 36,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  _doctorSearchQuery.isNotEmpty
                                      ? 'No Studies Matching "$_doctorSearchQuery"'
                                      : 'No Studies in this Category',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _doctorSearchQuery.isNotEmpty
                                      ? 'Try searching by clinical area or clear the search query.'
                                      : 'When researchers formulate new clinical studies, they will appear here.',
                                  style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 12,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                if (_doctorSearchQuery.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  TextButton.icon(
                                    onPressed: () =>
                                        setState(() => _doctorSearchQuery = ''),
                                    icon: const Icon(
                                      Icons.refresh_rounded,
                                      size: 16,
                                    ),
                                    label: const Text('Reset Search'),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      ...filteredProjects.map((p) {
                        final isUnassigned = p.assignedSpecialist == null;
                        final isMyCollab = p.assignedSpecialist?.id == user.id;
                        final hasPendingInvite =
                            p.specialistRequest != null &&
                            p.specialistRequest!.status ==
                                RequestStatus.pending;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: isUnassigned
                                  ? (hasPendingInvite
                                        ? const Color(0xFF93C5FD)
                                        : const Color(0xFF6EE7B7))
                                  : (isMyCollab
                                        ? const Color(0xFF93C5FD)
                                        : Colors.grey.shade200),
                              width: 1.2,
                            ),
                          ),
                          color: isUnassigned
                              ? (hasPendingInvite
                                    ? const Color(0xFFF0FDF4)
                                    : const Color(0xFFF0FDF4))
                              : (isMyCollab
                                    ? const Color(0xFFF8FAFC)
                                    : Colors.white),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Top Meta Row (Area + Lead PI)
                                Row(
                                  children: [
                                    Flexible(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isUnassigned
                                              ? AppTheme.doctorColor
                                              : AppTheme.primaryNavy,
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          p.clinicalArea.isNotEmpty
                                              ? p.clinicalArea
                                              : 'General Medicine',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppTheme.bgSurface,
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                          border: Border.all(
                                            color: AppTheme.borderSubtle,
                                          ),
                                        ),
                                        child: Text(
                                          'Stage 0${p.currentStage.stepNumber} · ${p.currentStage.title}',
                                          style: const TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.primaryNavy,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    Flexible(
                                      child: Text(
                                        p.ownerName,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.textSecondary,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),

                                // Title
                                Text(
                                  p.title,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.primaryNavy,
                                  ),
                                ),
                                const SizedBox(height: 8),

                                // Status Pill - Tailored strictly by role!
                                Row(
                                  children: [
                                    Icon(
                                      role == UserRole.specialist
                                          ? (isUnassigned
                                                ? (hasPendingInvite
                                                      ? Icons
                                                            .mark_email_unread_rounded
                                                      : Icons
                                                            .fiber_manual_record_rounded)
                                                : (isMyCollab
                                                      ? Icons.handshake_rounded
                                                      : Icons.verified_rounded))
                                          : (p.assignedSpecialist != null
                                                ? Icons.verified_rounded
                                                : (hasPendingInvite
                                                      ? Icons
                                                            .hourglass_top_rounded
                                                      : Icons
                                                            .person_search_rounded)),
                                      size: 13,
                                      color: role == UserRole.specialist
                                          ? (isUnassigned
                                                ? AppTheme.doctorColor
                                                : (isMyCollab
                                                      ? AppTheme.researcherColor
                                                      : AppTheme.textMuted))
                                          : (p.assignedSpecialist != null
                                                ? AppTheme.doctorColor
                                                : (hasPendingInvite
                                                      ? AppTheme.accentTeal
                                                      : Colors.amber.shade800)),
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        role == UserRole.specialist
                                            ? (isUnassigned
                                                  ? (hasPendingInvite &&
                                                            p
                                                                    .specialistRequest
                                                                    ?.specialistId ==
                                                                user.id
                                                        ? 'Direct invite from ${p.ownerName}'
                                                        : 'Open for mentorship')
                                                  : (isMyCollab
                                                        ? 'Your co-authored study'
                                                        : 'Mentor: ${p.assignedSpecialist!.name}'))
                                            : (p.assignedSpecialist != null
                                                  ? 'Mentor: ${p.assignedSpecialist!.name}'
                                                  : (hasPendingInvite
                                                        ? 'Invited ${p.specialistRequest!.specialistName}'
                                                        : 'Awaiting specialist')),
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: role == UserRole.specialist
                                              ? (isUnassigned
                                                    ? AppTheme.doctorColor
                                                    : (isMyCollab
                                                          ? AppTheme
                                                                .researcherColor
                                                          : AppTheme
                                                                .textSecondary))
                                              : (p.assignedSpecialist != null
                                                    ? AppTheme.doctorColor
                                                    : (hasPendingInvite
                                                          ? AppTheme.accentTeal
                                                          : Colors
                                                                .amber
                                                                .shade900)),
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),

                                // Action Buttons (Wrap prevents overflow on all display sizes!)
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    if (role == UserRole.specialist)
                                      ElevatedButton.icon(
                                        onPressed: () =>
                                            _showDoctorProposalDetailsModal(p),
                                        icon: const Icon(
                                          Icons.visibility_rounded,
                                          size: 14,
                                        ),
                                        label: const Text(
                                          'Details',
                                          style: TextStyle(fontSize: 11),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: isUnassigned
                                              ? AppTheme.primaryNavy
                                              : AppTheme.bgSurface,
                                          foregroundColor: isUnassigned
                                              ? Colors.white
                                              : AppTheme.primaryNavy,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                          elevation: isUnassigned ? 1 : 0,
                                          side: isUnassigned
                                              ? null
                                              : const BorderSide(
                                                  color: AppTheme.borderSubtle,
                                                ),
                                        ),
                                      ),

                                    if (isUnassigned &&
                                        role == UserRole.specialist)
                                      ElevatedButton.icon(
                                        onPressed: () {
                                          ref
                                              .read(appStateProvider.notifier)
                                              .acceptMentorship(p.id);
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Accepted mentorship for "${p.title}"!',
                                              ),
                                            ),
                                          );
                                          _openProject(p.id);
                                        },
                                        icon: const Icon(
                                          Icons.handshake_rounded,
                                          size: 15,
                                        ),
                                        label: const Text(
                                          'Accept',
                                          style: TextStyle(fontSize: 11),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppTheme.doctorColor,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                        ),
                                      ),

                                    if (isMyCollab ||
                                        (role == UserRole.researcher &&
                                            p.assignedSpecialist != null))
                                      ElevatedButton.icon(
                                        onPressed: () => _openProject(p.id),
                                        icon: const Icon(
                                          Icons.forum_rounded,
                                          size: 15,
                                        ),
                                        label: const Text(
                                          'Open Chat',
                                          style: TextStyle(fontSize: 11),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              role == UserRole.specialist
                                              ? AppTheme.doctorColor
                                              : AppTheme.primaryNavy,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                        ),
                                      ),

                                    if (role == UserRole.researcher &&
                                        p.assignedSpecialist == null)
                                      ElevatedButton.icon(
                                        onPressed: () => _openProject(p.id),
                                        icon: Icon(
                                          hasPendingInvite
                                              ? Icons.schedule_rounded
                                              : Icons.person_search_rounded,
                                          size: 15,
                                        ),
                                        label: Text(
                                          hasPendingInvite
                                              ? 'View Status'
                                              : 'Find Mentor',
                                          style: const TextStyle(fontSize: 11),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppTheme.primaryNavy,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExploreChip(String key, String label) {
    final isSelected = _doctorExploreFilter == key;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) {
        setState(() {
          _doctorExploreFilter = key;
        });
      },
      selectedColor: AppTheme.doctorColor,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        fontSize: 11.5,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        color: isSelected ? Colors.white : AppTheme.textPrimary,
      ),
      side: BorderSide(
        color: isSelected ? AppTheme.doctorColor : Colors.grey.shade300,
      ),
    );
  }

  Widget _buildProfileTab(UserProfile user, UserRole role, AppState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 108),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildFlowingTopCanvas(
            user: user,
            role: role,
            state: state,
            bottomPadding: 26,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.24),
                        (role == UserRole.specialist
                                ? AppTheme.doctorColor
                                : AppTheme.researcherColor)
                            .withValues(alpha: 0.85),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.4),
                      width: 2,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    user.avatarInitials,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user.name,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  '${user.title} · ${user.institution}',
                  style: const TextStyle(fontSize: 12.5, color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.cyanAccent.withValues(alpha: 0.45),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_rounded,
                        size: 14,
                        color: Colors.cyanAccent,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Verified Medical Practitioner',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Clinical Specialty & Keywords
                    Text(
                      'Clinical Research Focus',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: user.researchKeywords
                          .map(
                            (kw) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFFF1F5F9,
                                ), // Slate 100 - crisp, non-transparent fill
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(
                                    0xFF94A3B8,
                                  ), // Slate 400 - high-contrast visible border on physical screens
                                  width: 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.04),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1.5),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: const BoxDecoration(
                                      color: AppTheme.accentCyan,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    kw,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(
                                        0xFF0F172A,
                                      ), // Slate 900 - dark, crisp, clear text
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 20),

                    // GCP Certification
                    Card(
                      color: const Color(0xFFF8FAFC),
                      child: ListTile(
                        leading: const Icon(
                          Icons.workspace_premium_rounded,
                          color: AppTheme.accentCyan,
                          size: 28,
                        ),
                        title: const Text(
                          'ICH-GCP E6 (R2) Certified',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        subtitle: const Text(
                          'Good Clinical Practice accreditation current for 2026.',
                          style: TextStyle(fontSize: 11.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Actions: Sync & Sign Out
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          ref
                              .read(appStateProvider.notifier)
                              .refreshFromNeonDb();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Synchronized with live cloud database.',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.cloud_sync_rounded, size: 18),
                        label: const Text('Sync Data'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryNavy,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (context) => const LoginScreen(),
                            ),
                            (route) => false,
                          );
                        },
                        icon: const Icon(
                          Icons.logout_rounded,
                          size: 18,
                          color: Colors.redAccent,
                        ),
                        label: const Text(
                          'Sign Out',
                          style: TextStyle(color: Colors.redAccent),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.redAccent),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroBanner(UserProfile user, UserRole role, AppState state) {
    final badgeColor = role == UserRole.specialist
        ? AppTheme.doctorColor
        : const Color(0xFF60A5FA);
    final badgeText = role == UserRole.specialist
        ? 'SPECIALIST PORTAL'
        : 'RESEARCHER PORTAL';

    return _buildFlowingTopCanvas(
      user: user,
      role: role,
      state: state,
      bottomPadding: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 3.5,
                      height: 14,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        gradient: LinearGradient(
                          colors: role == UserRole.specialist
                              ? const [Color(0xFF34D399), Color(0xFF2DD4BF)]
                              : const [Color(0xFF38BDF8), Color(0xFF818CF8)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: badgeColor.withValues(alpha: 0.55),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 9),
                    Flexible(
                      child: Text(
                        badgeText,
                        style: GoogleFonts.inter(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: role == UserRole.specialist
                              ? const Color(0xFFA7F3D0)
                              : const Color(0xFFBAE6FD),
                          letterSpacing: 1.6,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              if (user.isVerified) ...[
                const SizedBox(width: 12),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.verified_rounded,
                      size: 13.5,
                      color: Color(0xFF38BDF8),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Verified',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFBAE6FD),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Welcome, ${user.name}',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 23.5,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            '${user.title} · ${user.institution}',
            style: GoogleFonts.inter(
              fontSize: 12.5,
              color: Colors.white.withValues(alpha: 0.72),
              fontWeight: FontWeight.w500,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 18),
          _buildGlassMetricDock(role, state),
        ],
      ),
    );
  }

  Widget _buildGlassMetricDock(UserRole role, AppState state) {
    final List<({String label, String value, String unit, Color dot})> metrics;
    if (role == UserRole.researcher) {
      final activeCount = state.projects.length;
      final picoCount = state.projects
          .where((p) => p.pico.isComplete || p.pico.isConfirmed)
          .length;
      final picoPercent = state.projects.isEmpty
          ? 0
          : ((picoCount / state.projects.length) * 100).toInt();
      final pairedCount = state.projects
          .where((p) => p.assignedSpecialist != null)
          .length;
      metrics = [
        (
          label: 'DRAFT',
          value: '$activeCount',
          unit: 'active',
          dot: const Color(0xFF60A5FA),
        ),
        (
          label: 'PICO',
          value: '$picoPercent%',
          unit: 'ready',
          dot: const Color(0xFF2DD4BF),
        ),
        (
          label: 'MENTOR',
          value: '$pairedCount',
          unit: 'paired',
          dot: const Color(0xFF34D399),
        ),
      ];
    } else {
      final pendingCount = state.projects
          .where(
            (p) =>
                p.assignedSpecialist == null ||
                p.specialistRequest?.status == RequestStatus.pending,
          )
          .length;
      final inReviewCount = state.projects
          .where(
            (p) =>
                p.currentStage == ProjectStage.protocolReview ||
                p.protocolVersions.any(
                  (v) => v.status == ProtocolStatus.inReview,
                ),
          )
          .length;
      final mentorshipsCount = state.projects
          .where((p) => p.assignedSpecialist != null)
          .length;
      metrics = [
        (
          label: 'REQUESTS',
          value: '$pendingCount',
          unit: 'pending',
          dot: const Color(0xFFFBBF24),
        ),
        (
          label: 'PROTOCOLS',
          value: '$inReviewCount',
          unit: 'review',
          dot: const Color(0xFF34D399),
        ),
        (
          label: 'COHORTS',
          value: '$mentorshipsCount',
          unit: 'active',
          dot: const Color(0xFF38BDF8),
        ),
      ];
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          for (int i = 0; i < metrics.length; i++) ...[
            if (i > 0)
              Container(
                width: 1,
                height: 30,
                color: Colors.white.withValues(alpha: 0.12),
              ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: metrics[i].dot,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            metrics[i].label,
                            style: GoogleFonts.inter(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.7,
                              color: Colors.white.withValues(alpha: 0.65),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            metrics[i].value,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            metrics[i].unit,
                            style: GoogleFonts.inter(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withValues(alpha: 0.60),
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
        ],
      ),
    );
  }

  Widget _buildEmptyStudiesShowcase() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.white, Color(0xFFF6F7FF)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE4E8F4), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Visual 3-node Clinical Pipeline Preview
          Row(
            children: [
              _buildPipelineStageNode(
                step: '01',
                label: 'Idea',
                icon: Icons.lightbulb_outline_rounded,
                accent: const Color(0xFF4F46E5),
                highlighted: true,
              ),
              Expanded(
                child: Container(
                  height: 2,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF4F46E5).withValues(alpha: 0.5),
                        const Color(0xFF0F766E).withValues(alpha: 0.4),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              _buildPipelineStageNode(
                step: '02',
                label: 'PICO',
                icon: Icons.schema_outlined,
                accent: const Color(0xFF0F766E),
              ),
              Expanded(
                child: Container(
                  height: 2,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF0F766E).withValues(alpha: 0.4),
                        const Color(0xFF059669).withValues(alpha: 0.4),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              _buildPipelineStageNode(
                step: '08',
                label: 'Paper',
                icon: Icons.article_outlined,
                accent: const Color(0xFF059669),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            'Start Your First Study',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryNavy,
              letterSpacing: -0.3,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Frame a clinical observation and move cleanly from PICO to manuscript.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 12.2,
              color: AppTheme.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A).withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Color(0xFF2563EB), Color(0xFF0D9488)],
                    ),
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    size: 13,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Tap + below to begin Stage 01',
                    style: GoogleFonts.inter(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryNavy,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPipelineStageNode({
    required String step,
    required String label,
    required IconData icon,
    required Color accent,
    bool highlighted = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: highlighted ? accent.withValues(alpha: 0.10) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlighted
              ? accent.withValues(alpha: 0.45)
              : const Color(0xFFE2E8F0),
          width: highlighted ? 1.3 : 1,
        ),
        boxShadow: highlighted
            ? [
                BoxShadow(
                  color: accent.withValues(alpha: 0.12),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: accent),
          const SizedBox(height: 4),
          Text(
            '$step · $label',
            style: GoogleFonts.inter(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.primaryNavy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecialistPriorityAction(AppState state) {
    if (state.projects.isEmpty) {
      return Card(
        color: const Color(0xFFF8FAFC),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.doctorColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.mark_email_read_rounded,
                  color: AppTheme.doctorColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Doctor Collaboration Inbox Clean',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'No pending mentorship proposals at this time.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Find projects awaiting specialist mentorship or pending request
    final pendingProjects = state.projects
        .where(
          (p) =>
              p.assignedSpecialist == null ||
              p.specialistRequest?.status == RequestStatus.pending,
        )
        .toList();

    final activeStudy = pendingProjects.isNotEmpty
        ? pendingProjects.first
        : state.projects.first;
    final isUnassigned = activeStudy.assignedSpecialist == null;

    return Card(
      color: const Color(0xFFECFDF5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFF6EE7B7)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.notifications_active_rounded,
                  color: AppTheme.doctorColor,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    isUnassigned
                        ? 'NEW RESEARCH PROPOSAL • DOCTOR INBOX'
                        : 'PRIORITY ACTION: COLLABORATION INBOX',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.doctorColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (pendingProjects.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.doctorColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${pendingProjects.length} Pending',
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Text(
              isUnassigned
                  ? '${activeStudy.ownerName} posted: "${activeStudy.title}"'
                  : '${activeStudy.ownerName} requested your mentorship for: "${activeStudy.title}"',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              activeStudy.observationText.isNotEmpty
                  ? 'Clinical Puzzle: ${activeStudy.observationText}'
                  : 'PICO question pre-assembled in ${activeStudy.clinicalArea} for specialist review.',
              style: const TextStyle(
                fontSize: 11.5,
                color: AppTheme.textSecondary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                // 1. Primary Full Dossier Inspection
                ElevatedButton.icon(
                  onPressed: () => _showDoctorProposalDetailsModal(activeStudy),
                  icon: const Icon(Icons.visibility_rounded, size: 14),
                  label: const Text(
                    'Details',
                    style: TextStyle(fontSize: 11.5),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryNavy,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                  ),
                ),

                // 2. Direct Accept
                if (isUnassigned)
                  ElevatedButton.icon(
                    onPressed: () {
                      ref
                          .read(appStateProvider.notifier)
                          .acceptMentorship(activeStudy.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Accepted mentorship for "${activeStudy.title}".',
                          ),
                          behavior: SnackBarBehavior.fixed,
                        ),
                      );
                      _openProject(activeStudy.id);
                    },
                    icon: const Icon(Icons.handshake_rounded, size: 15),
                    label: const Text(
                      'Accept & Join',
                      style: TextStyle(fontSize: 11.5),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.doctorColor,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectCard(ResearchProject project, UserRole role) {
    final currentStep = project.currentStage.stepNumber;
    final stagePercent = ((currentStep / 8.0) * 100).toInt();
    final hasMentor = project.assignedSpecialist != null;
    final hasPendingInvite =
        project.specialistRequest?.status == RequestStatus.pending;

    final Color statusColor = hasMentor
        ? AppTheme.doctorColor
        : (hasPendingInvite ? AppTheme.accentTeal : const Color(0xFFD97706));
    final String statusText = hasMentor
        ? 'Mentor: ${project.assignedSpecialist!.name}'
        : (hasPendingInvite
              ? 'Invite Pending · ${project.specialistRequest!.specialistName}'
              : 'Awaiting Specialist Guide');

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.045),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: () => _openProject(project.id),
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Meta Row: Compact Stage Pill + Specialty + Date
                Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEF2FF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 5.5,
                              height: 5.5,
                              decoration: const BoxDecoration(
                                color: Color(0xFF4F46E5),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'STAGE 0$currentStep · ${project.currentStage.title.toUpperCase()}',
                                style: GoogleFonts.inter(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF4F46E5),
                                  letterSpacing: 0.5,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          size: 12,
                          color: Color(0xFF94A3B8),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat('dd MMM').format(project.lastUpdated),
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Study Title
                Text(
                  project.title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryNavy,
                    letterSpacing: -0.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),

                // Clinical Specialty Tag
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.local_hospital_outlined,
                      size: 13.5,
                      color: Color(0xFF0D9488),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        project.clinicalArea,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: const Color(0xFF0D9488),
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // 8-Segment Clinical Pipeline Progress
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: List.generate(8, (idx) {
                          final isCompleted = idx < currentStep;
                          final isCurrent = idx == currentStep - 1;
                          return Expanded(
                            child: Container(
                              height: 5.5,
                              margin: EdgeInsets.only(right: idx == 7 ? 0 : 4),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(3),
                                gradient: isCompleted
                                    ? LinearGradient(
                                        colors: isCurrent
                                            ? const [
                                                Color(0xFF0D9488),
                                                Color(0xFF4F46E5),
                                              ]
                                            : const [
                                                Color(0xFF0D9488),
                                                Color(0xFF14B8A6),
                                              ],
                                      )
                                    : null,
                                color: isCompleted
                                    ? null
                                    : const Color(0xFFEEF2F6),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '$stagePercent%',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 12),

                // Footer Row: Mentor Status + Action CTA
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            alignment: Alignment.center,
                            child: hasMentor
                                ? Text(
                                    project
                                            .assignedSpecialist
                                            ?.avatarInitials ??
                                        'MD',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      color: statusColor,
                                    ),
                                  )
                                : Icon(
                                    hasPendingInvite
                                        ? Icons.hourglass_top_rounded
                                        : Icons.person_search_rounded,
                                    size: 14,
                                    color: statusColor,
                                  ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              statusText,
                              style: GoogleFonts.inter(
                                fontSize: 11.5,
                                fontWeight: hasMentor
                                    ? FontWeight.w600
                                    : FontWeight.w700,
                                color: hasMentor
                                    ? AppTheme.textSecondary
                                    : statusColor,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (role == UserRole.specialist && !hasMentor) ...[
                      TextButton(
                        onPressed: () =>
                            _showDoctorProposalDetailsModal(project),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          foregroundColor: AppTheme.doctorColor,
                        ),
                        child: Text(
                          'Details',
                          style: GoogleFonts.inter(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Open',
                            style: GoogleFonts.inter(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 13,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildClinicalToolkit() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.medical_information_outlined,
              size: 18,
              color: AppTheme.primaryNavy,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'Clinical Research Toolkit',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 340;
            if (isNarrow) {
              return Column(
                children: [
                  _buildToolkitCard(
                    title: 'PubMed RAG API',
                    subtitle: 'Europe PMC / MeSH Search',
                    icon: Icons.menu_book_rounded,
                    color: Colors.blue.shade700,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'PubMed integration active. Available in Stage 02 PICO workspace.',
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  _buildToolkitCard(
                    title: 'Power & Sample Size',
                    subtitle: 'Deterministic Formulas',
                    icon: Icons.calculate_outlined,
                    color: Colors.teal.shade700,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Statistical calculator active. Available in Stage 05 Study Plan.',
                          ),
                        ),
                      );
                    },
                  ),
                ],
              );
            }
            return Row(
              children: [
                Expanded(
                  child: _buildToolkitCard(
                    title: 'PubMed RAG API',
                    subtitle: 'Europe PMC / MeSH Search',
                    icon: Icons.menu_book_rounded,
                    color: Colors.blue.shade700,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'PubMed integration active. Available in Stage 02 PICO workspace.',
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildToolkitCard(
                    title: 'Power & Sample Size',
                    subtitle: 'Deterministic Formulas',
                    icon: Icons.calculate_outlined,
                    color: Colors.teal.shade700,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Statistical calculator active. Available in Stage 05 Study Plan.',
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildToolkitCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
