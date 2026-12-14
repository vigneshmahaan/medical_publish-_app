import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/models/research_models.dart';
import '../../core/theme/app_theme.dart';

class InnovativeNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onNewStudyPressed;
  final int unreadCount;
  final UserRole role;
  final String userInitials;

  const InnovativeNavBar({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
    required this.onNewStudyPressed,
    this.unreadCount = 0,
    required this.role,
    this.userInitials = 'DR',
  });

  @override
  Widget build(BuildContext context) {
    final isStudiesSelected = currentIndex == 0;
    final isProfileSelected = currentIndex == 2;

    return ColoredBox(
      color: Colors.transparent,
      child: SafeArea(
        top: false,
        // Bound the footer height so Scaffold anchors it at the screen bottom
        // and leaves enough vertical room for SnackBars.
        child: SizedBox(
          height: 86,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: SizedBox(
                  width: double.infinity,
                  height: 68,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        height: 68,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(26),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primaryNavy.withValues(
                                alpha: 0.14,
                              ),
                              blurRadius: 24,
                              offset: const Offset(0, 9),
                            ),
                            BoxShadow(
                              color: AppTheme.accentCyan.withValues(
                                alpha: 0.08,
                              ),
                              blurRadius: 18,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(26),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.white.withValues(alpha: 0.80),
                                    AppTheme.bgSurface.withValues(alpha: 0.76),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(26),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.92),
                                  width: 1.2,
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 6,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _buildTab(
                                      selected: isStudiesSelected,
                                      label: 'Studies',
                                      onTap: () => onTabSelected(0),
                                      icon: Icon(
                                        isStudiesSelected
                                            ? Icons.science_rounded
                                            : Icons.science_outlined,
                                        size: 21,
                                        color: isStudiesSelected
                                            ? Colors.white
                                            : AppTheme.textSecondary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 66),
                                  Expanded(
                                    child: _buildTab(
                                      selected: isProfileSelected,
                                      label: 'Profile',
                                      onTap: () => onTabSelected(2),
                                      icon: _buildProfileAvatar(
                                        isProfileSelected,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 6,
                        child: _AnimatedCreateButton(
                          role: role,
                          onPressed: onNewStudyPressed,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTab({
    required bool selected,
    required String label,
    required VoidCallback onTap,
    required Widget icon,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          height: 54,
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppTheme.primaryIndigo, AppTheme.accentTeal],
                  )
                : null,
            borderRadius: BorderRadius.circular(20),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppTheme.accentTeal.withValues(alpha: 0.20),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: selected ? 1.10 : 1,
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutBack,
                child: icon,
              ),
              const SizedBox(height: 2),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                style: GoogleFonts.inter(
                  fontSize: 10.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: selected ? Colors.white : AppTheme.textSecondary,
                  letterSpacing: 0.05,
                ),
                child: Text(label),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileAvatar(bool selected) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      width: 23,
      height: 23,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: selected
              ? const [AppTheme.bgSurface, AppTheme.borderSubtle]
              : const [AppTheme.researcherColor, AppTheme.accentCyan],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: selected ? 0.95 : 0.85),
          width: 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        userInitials,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 8,
          fontWeight: FontWeight.w800,
          color: selected ? AppTheme.accentTeal : Colors.white,
        ),
      ),
    );
  }
}

class _AnimatedCreateButton extends StatefulWidget {
  final UserRole role;
  final VoidCallback onPressed;

  const _AnimatedCreateButton({required this.role, required this.onPressed});

  @override
  State<_AnimatedCreateButton> createState() => _AnimatedCreateButtonState();
}

class _AnimatedCreateButtonState extends State<_AnimatedCreateButton> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (_isPressed != value) {
      setState(() => _isPressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.role == UserRole.specialist
        ? const [AppTheme.doctorColor, AppTheme.accentTeal, AppTheme.accentCyan]
        : const [
            AppTheme.researcherColor,
            AppTheme.primaryIndigo,
            AppTheme.accentTeal,
          ];

    return Tooltip(
      message: 'Create a new study',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: _isPressed ? 0.94 : 1,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: Transform.translate(
            offset: Offset(0, _isPressed ? 3 : 0),
            child: AnimatedRotation(
              turns: _isPressed ? 0.08 : 0,
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutBack,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: colors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: colors.last.withValues(alpha: 0.30),
                      blurRadius: _isPressed ? 8 : 18,
                      offset: Offset(0, _isPressed ? 2 : 7),
                    ),
                    BoxShadow(
                      color: AppTheme.primaryNavy.withValues(alpha: 0.20),
                      blurRadius: _isPressed ? 5 : 10,
                      offset: Offset(0, _isPressed ? 1 : 4),
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.all(3),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.28),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 7,
                      child: Container(
                        width: 21,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.32),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 29,
                      shadows: [
                        Shadow(
                          color: AppTheme.primaryNavy,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
