import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/models/research_models.dart';
import '../../core/services/groq_ai_service.dart';
import '../../core/state/project_state.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/phi_warning_banner.dart';

class Stage1IdeaView extends ConsumerStatefulWidget {
  final ResearchProject project;

  const Stage1IdeaView({super.key, required this.project});

  @override
  ConsumerState<Stage1IdeaView> createState() => _Stage1IdeaViewState();
}

class _Stage1IdeaViewState extends ConsumerState<Stage1IdeaView> {
  late TextEditingController _titleController;
  late TextEditingController _areaController;
  late TextEditingController _observationController;
  bool _isAnalyzing = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.project.title);
    _areaController = TextEditingController(text: widget.project.clinicalArea);
    _observationController = TextEditingController(text: widget.project.observationText);
  }

  @override
  void didUpdateWidget(covariant Stage1IdeaView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.project.id != widget.project.id) {
      _titleController.text = widget.project.title;
      _areaController.text = widget.project.clinicalArea;
      _observationController.text = widget.project.observationText;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _areaController.dispose();
    _observationController.dispose();
    super.dispose();
  }

  void _runAiClarification() async {
    setState(() => _isAnalyzing = true);

    try {
      final title = _titleController.text.trim().isNotEmpty
          ? _titleController.text.trim()
          : widget.project.title;
      final area = _areaController.text.trim().isNotEmpty
          ? _areaController.text.trim()
          : widget.project.clinicalArea;
      final observation = _observationController.text.trim().isNotEmpty
          ? _observationController.text.trim()
          : widget.project.observationText;

      final aiResult = await GroqAiService.clarifyResearchObservation(
        title: title,
        clinicalArea: area,
        observation: observation,
      );

      final question = aiResult['clarifiedQuestion']?.toString() ??
          'In patients presenting with the clinical condition, does targeted intervention improve clinical outcomes compared to standard management?';
      final double score = (aiResult['clarityScore'] as num?)?.toDouble() ?? 88.0;
      final List<String> mesh = (aiResult['meshKeywords'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          ['Clinical Medicine', 'Research Design'];

      ref.read(appStateProvider.notifier).updateIdeaWithAi(
        projectId: widget.project.id,
        clarifiedQuestion: question,
        clarityScore: score,
        meshKeywords: mesh,
      );

      if (mounted) {
        setState(() => _isAnalyzing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Research question & MeSH keywords ready.'),
            behavior: SnackBarBehavior.fixed,
            backgroundColor: AppTheme.accentTeal,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isAnalyzing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('AI Response Error: $e'),
            behavior: SnackBarBehavior.fixed,
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  InputDecoration _stageFieldDecoration({
    required String hint,
    required IconData icon,
  }) {
    const borderColor = Color(0xFFE2E8F0);
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF94A3B8)),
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
        borderSide: const BorderSide(color: Color(0xFF4F46E5), width: 1.4),
      ),
    );
  }

  Widget _buildFieldLabel(String label, {String? helper}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppTheme.primaryNavy,
            ),
          ),
          if (helper != null)
            Text(
              helper,
              style: GoogleFonts.inter(
                fontSize: 10.5,
                color: const Color(0xFF94A3B8),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(appStateProvider.notifier);
    final hasAiOutput = widget.project.aiClarifiedQuestion.isNotEmpty;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Clinical Framing Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                  blurRadius: 16,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(child: PhiWarningBanner()),
                  ],
                ),
                const SizedBox(height: 16),

                _buildFieldLabel('Study Title'),
                TextField(
                  controller: _titleController,
                  style: GoogleFonts.inter(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryNavy,
                  ),
                  decoration: _stageFieldDecoration(
                    hint: 'e.g., SGLT2i Renal Outcomes in Elderly HFpEF',
                    icon: Icons.edit_note_rounded,
                  ),
                ),
                const SizedBox(height: 14),

                _buildFieldLabel('Clinical Specialty'),
                TextField(
                  controller: _areaController,
                  style: GoogleFonts.inter(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.primaryNavy,
                  ),
                  decoration: _stageFieldDecoration(
                    hint: 'e.g., Cardiology, Nephrology, Oncology',
                    icon: Icons.local_hospital_outlined,
                  ),
                ),
                const SizedBox(height: 14),

                _buildFieldLabel('Clinical Observation', helper: 'Cohort, setting & outcome'),
                TextField(
                  controller: _observationController,
                  maxLines: 4,
                  style: GoogleFonts.inter(
                    fontSize: 13.5,
                    height: 1.45,
                    color: AppTheme.primaryNavy,
                  ),
                  decoration: _stageFieldDecoration(
                    hint: 'Describe patient group, setting, and what you observed...',
                    icon: Icons.notes_rounded,
                  ),
                ),
                const SizedBox(height: 18),

                // Refined Violet-Indigo AI Action Button
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(15),
                    onTap: _isAnalyzing ? null : _runAiClarification,
                    child: Ink(
                      height: 50,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        gradient: LinearGradient(
                          colors: _isAnalyzing
                              ? [const Color(0xFF6366F1), const Color(0xFF8B5CF6)]
                              : [const Color(0xFF4338CA), const Color(0xFF7C3AED)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF6D28D9).withValues(alpha: 0.28),
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_isAnalyzing)
                            const SizedBox(
                              width: 17,
                              height: 17,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          else
                            const Icon(Icons.auto_awesome_rounded, size: 18, color: Color(0xFFFDE68A)),
                          const SizedBox(width: 9),
                          Text(
                            _isAnalyzing ? 'Refining Research Question...' : 'Refine with AI',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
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
            ),
          ),

          if (hasAiOutput) ...[
            const SizedBox(height: 18),
            // Executive AI Analysis Result Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFDDD6FE), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF7C3AED).withValues(alpha: 0.06),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                          ),
                        ),
                        child: const Icon(Icons.psychology_rounded, color: Colors.white, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'AI Research Question',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primaryNavy,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFA7F3D0)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: AppTheme.doctorColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${widget.project.clarityScore.toStringAsFixed(0)}% Clarity',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.doctorColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Quoted Research Question with Left Accent Bar & Quick Copy
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            width: 3,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(2),
                              gradient: const LinearGradient(
                                colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              widget.project.aiClarifiedQuestion,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                height: 1.55,
                                color: AppTheme.primaryNavy,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Copy question',
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.copy_rounded, size: 16, color: Color(0xFF64748B)),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: widget.project.aiClarifiedQuestion));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Research question copied.'),
                                  duration: Duration(seconds: 1),
                                  behavior: SnackBarBehavior.fixed,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    'MeSH Keywords',
                    style: GoogleFonts.inter(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: widget.project.meshKeywords.map((kw) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEF2FF),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFC7D2FE)),
                        ),
                        child: Text(
                          kw,
                          style: GoogleFonts.inter(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF3730A3),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),

                  // Glossy Obsidian Next CTA
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(15),
                      onTap: () => notifier.advanceStage(widget.project.id, ProjectStage.pico),
                      child: Ink(
                        height: 50,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1E293B), Color(0xFF090D16)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0F172A).withValues(alpha: 0.2),
                              blurRadius: 12,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Next: PICO Builder',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.14),
                              ),
                              child: const Icon(Icons.arrow_forward_rounded, size: 14, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
