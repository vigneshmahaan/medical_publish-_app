import 'dart:async';
import 'dart:io' show Platform, Process;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/models/research_models.dart';
import '../../core/services/neondb_service.dart';
import '../../core/state/project_state.dart';
import '../../core/theme/app_theme.dart';
import '../home/home_screen.dart';

enum _AuthScreenMode { onboarding, login, signup }

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with TickerProviderStateMixin {
  _AuthScreenMode _mode = _AuthScreenMode.onboarding;
  UserRole _selectedRole = UserRole.researcher;
  int _onboardingSlide = 0;

  late final PageController _slidePageController;
  late final AnimationController _floatController;
  late final Animation<double> _floatOffset;
  Timer? _slideAutoTimer;

  // Sign In controllers
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Create Account controllers
  final TextEditingController _regNameController = TextEditingController();
  final TextEditingController _regTitleController = TextEditingController();
  final TextEditingController _regInstitutionController = TextEditingController();
  final TextEditingController _regDeptController = TextEditingController();
  final TextEditingController _regEmailController = TextEditingController();
  final TextEditingController _regPassController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureRegPassword = true;
  bool _rememberMe = true;
  bool _agreedToTerms = true;
  bool _showAcademicDetails = false;
  bool _isLoading = false;
  bool _isGoogleLoading = false;
  Timer? _googlePollTimer;

  // Design palette inspired by clean alabaster + glossy obsidian + clinical violet
  static const Color _bgTop = Color(0xFFF6F6FA);
  static const Color _bgBottom = Color(0xFFEEEEF6);
  static const Color _accentViolet = Color(0xFF7C3AED);
  static const Color _inkPrimary = Color(0xFF141418);
  static const Color _inkMuted = Color(0xFF71717A);
  static const Color _borderLight = Color(0xFFE4E4EC);

  @override
  void initState() {
    super.initState();
    _slidePageController = PageController();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);
    _floatOffset = Tween<double>(begin: -6.0, end: 6.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOutSine),
    );

    _slideAutoTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || _mode != _AuthScreenMode.onboarding) return;
      if (_slidePageController.hasClients) {
        final next = (_onboardingSlide + 1) % 3;
        _slidePageController.animateToPage(
          next,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _slideAutoTimer?.cancel();
    _googlePollTimer?.cancel();
    _slidePageController.dispose();
    _floatController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _regNameController.dispose();
    _regTitleController.dispose();
    _regInstitutionController.dispose();
    _regDeptController.dispose();
    _regEmailController.dispose();
    _regPassController.dispose();
    super.dispose();
  }

  void _switchMode(_AuthScreenMode next) {
    setState(() {
      _mode = next;
    });
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppTheme.errorRed : AppTheme.accentTeal,
        behavior: SnackBarBehavior.fixed,
      ),
    );
  }

  void _navigateToHome(String userName) {
    if (!mounted) return;
    _showMessage('Welcome, $userName!');
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

  Future<void> _performLogin() async {
    final identifier = _emailController.text.trim();
    final password = _passwordController.text;

    if (identifier.isEmpty) {
      _showMessage('Enter your email address or username.', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final success = await ref.read(appStateProvider.notifier).loginWithCredentials(
            email: identifier,
            password: password,
            role: _selectedRole,
          );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (success) {
        final currentUser = ref.read(appStateProvider).currentUser;
        _navigateToHome(currentUser.name);
      } else {
        _showMessage('Invalid email or password. Please verify and try again.', isError: true);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showMessage('Sign-in error: $e', isError: true);
      }
    }
  }

  Future<void> _performRegistration() async {
    final name = _regNameController.text.trim();
    final title = _regTitleController.text.trim();
    final email = _regEmailController.text.trim();
    final password = _regPassController.text.trim();
    final inst = _regInstitutionController.text.trim();
    final dept = _regDeptController.text.trim();

    if (!_agreedToTerms) {
      _showMessage('Please agree to the Terms and Conditions.', isError: true);
      return;
    }
    if (name.isEmpty) {
      _showMessage('Enter your full name.', isError: true);
      return;
    }
    if (email.isEmpty || !email.contains('@')) {
      _showMessage('Enter a valid email address.', isError: true);
      return;
    }
    if (password.length < 6) {
      _showMessage('Password must be at least 6 characters.', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = await ref.read(appStateProvider.notifier).registerNewUser(
            name: name,
            title: title.isNotEmpty
                ? title
                : (_selectedRole == UserRole.specialist ? 'Consultant' : 'Clinical Fellow'),
            email: email,
            password: password,
            institution: inst.isNotEmpty ? inst : 'Academic Medical Center',
            department: dept.isNotEmpty ? dept : 'Internal Medicine',
            specialty: dept.isNotEmpty ? dept : 'Clinical Research',
            role: _selectedRole,
          );

      if (!mounted) return;
      setState(() => _isLoading = false);
      _navigateToHome(user.name);
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showMessage('Registration error: $e', isError: true);
      }
    }
  }

  Future<void> _performGoogleLogin() async {
    if (_isGoogleLoading || _isLoading) return;
    setState(() => _isGoogleLoading = true);

    try {
      final initData = await NeonDbService.initGoogleAuth(_selectedRole);
      if (initData == null) {
        setState(() => _isGoogleLoading = false);
        _showMessage(
          'Could not connect to auth server. Restart backend (npm start) and try again.',
          isError: true,
        );
        return;
      }

      final attemptId = initData['attemptId']!;
      final authUrl = Uri.parse(initData['authStartUrl']!);

      bool launched = false;
      try {
        launched = await launchUrl(
          authUrl,
          mode: kIsWeb ? LaunchMode.platformDefault : LaunchMode.externalApplication,
          webOnlyWindowName: '_blank',
        );
      } on MissingPluginException {
        if (!kIsWeb && Platform.isWindows) {
          await Process.start('cmd', ['/c', 'start', '', authUrl.toString()], runInShell: true);
          launched = true;
        } else if (!kIsWeb && Platform.isMacOS) {
          await Process.start('open', [authUrl.toString()]);
          launched = true;
        } else if (!kIsWeb && Platform.isLinux) {
          await Process.start('xdg-open', [authUrl.toString()]);
          launched = true;
        } else {
          if (mounted) {
            setState(() => _isGoogleLoading = false);
            _showMessage(
              'Please stop and re-run the app (flutter run) to activate the browser plugin.',
              isError: true,
            );
          }
          return;
        }
      }

      if (!launched) {
        setState(() => _isGoogleLoading = false);
        _showMessage('Could not open browser for Google sign-in.', isError: true);
        return;
      }

      int ticks = 0;
      _googlePollTimer?.cancel();
      _googlePollTimer = Timer.periodic(const Duration(milliseconds: 1200), (timer) async {
        ticks++;
        if (!mounted || !_isGoogleLoading) {
          timer.cancel();
          return;
        }
        if (ticks > 100) {
          timer.cancel();
          setState(() => _isGoogleLoading = false);
          _showMessage('Google sign-in timed out. Please try again.', isError: true);
          return;
        }

        final statusRes = await NeonDbService.pollGoogleAuthStatus(attemptId);
        final status = statusRes['status'] as String? ?? 'pending';

        if (status == 'completed' && statusRes['user'] is UserProfile) {
          timer.cancel();
          final user = statusRes['user'] as UserProfile;
          ref.read(appStateProvider.notifier).completeExternalLogin(user);
          unawaited(ref.read(appStateProvider.notifier).refreshFromNeonDb());
          if (!mounted) return;
          setState(() => _isGoogleLoading = false);
          _navigateToHome(user.name);
        } else if (status == 'error' || status == 'expired') {
          timer.cancel();
          if (!mounted) return;
          setState(() => _isGoogleLoading = false);
          _showMessage(
            (statusRes['error'] as String?) ?? 'Google sign-in was cancelled.',
            isError: true,
          );
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isGoogleLoading = false);
        _showMessage('Google sign-in error: $e', isError: true);
      }
    }
  }

  void _cancelGoogleLogin() {
    _googlePollTimer?.cancel();
    setState(() => _isGoogleLoading = false);
  }

  void _showForgotPasswordDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Reset Password',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        content: Text(
          'If you registered with Google, simply tap "Continue with Google" to sign in immediately.\n\nFor institutional email accounts, contact your department coordinator or register a fresh Better Auth session.',
          style: GoogleFonts.inter(fontSize: 13, color: _inkMuted, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showTermsDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Terms & Clinical Privacy',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        content: Text(
          '1. Zero-PHI Rule: Do not upload identifiable patient names, MRNs, or personal records.\n\n'
          '2. Research Planning Aid: ClinResearch assists with PICO framing, protocol drafting, and peer mentorship — final ethics & clinical sign-off rests with investigators and IEC.',
          style: GoogleFonts.inter(fontSize: 13, color: _inkMuted, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgTop,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_bgTop, _bgBottom],
          ),
        ),
        child: Stack(
          children: [
            // Soft ambient glow orbs
            Positioned(
              top: -70,
              right: -60,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      _accentViolet.withValues(alpha: 0.12),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -80,
              left: -60,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppTheme.accentCyan.withValues(alpha: 0.10),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // Foreground Content
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, anim) {
                      return FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.04, 0),
                            end: Offset.zero,
                          ).animate(anim),
                          child: child,
                        ),
                      );
                    },
                    child: _buildCurrentView(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentView() {
    switch (_mode) {
      case _AuthScreenMode.onboarding:
        return _buildOnboardingScreen();
      case _AuthScreenMode.login:
        return _buildLoginScreen();
      case _AuthScreenMode.signup:
        return _buildSignUpScreen();
    }
  }

  // ===========================================================================
  // SCREEN 1: GET STARTED (ONBOARDING)
  // ===========================================================================
  Widget _buildOnboardingScreen() {
    final slides = [
      const _OnboardingSlideData(
        badge: 'AI PROTOCOL LAB',
        title: 'Protocol Studio',
        metric: '8 Stages',
        subtitle: 'Turn bedside ideas into\nethics-ready research.',
        accent: _accentViolet,
        icon: Icons.auto_awesome_rounded,
      ),
      const _OnboardingSlideData(
        badge: 'VERIFIED FACULTY',
        title: 'Mentor Pairing',
        metric: 'Co-Author',
        subtitle: 'Collaborate directly with\nsenior clinical specialists.',
        accent: AppTheme.doctorColor,
        icon: Icons.handshake_rounded,
      ),
      const _OnboardingSlideData(
        badge: 'IEC & PHI SAFE',
        title: 'Ethics Dossier',
        metric: '100% PHI-Free',
        subtitle: 'Structured checklists and\nmanuscript-ready exports.',
        accent: AppTheme.accentCyan,
        icon: Icons.verified_user_rounded,
      ),
    ];

    return Padding(
      key: const ValueKey('onboarding_view'),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
      child: Column(
        children: [
          const SizedBox(height: 10),
          // Editorial Brand Identity (no capsule pill)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(11),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0F172A), Color(0xFF4F46E5), Color(0xFF0F766E)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4F46E5).withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.monitor_heart_rounded,
                  color: Colors.white,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  RichText(
                    text: TextSpan(
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                      children: const [
                        TextSpan(text: 'Clin', style: TextStyle(color: _inkPrimary)),
                        TextSpan(text: 'Research', style: TextStyle(color: _accentViolet)),
                      ],
                    ),
                  ),
                  Text(
                    'CLINICAL PROTOCOL LAB',
                    style: GoogleFonts.inter(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.7,
                      color: _inkMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 22),

          Text(
            'Get Started!',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: _inkPrimary,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 44,
            child: Text(
              slides[_onboardingSlide].subtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: _inkMuted,
                height: 1.4,
              ),
            ),
          ),

          // Creative 3D-Style Floating Clinical Research Visual Carousel
          Expanded(
            child: PageView.builder(
              controller: _slidePageController,
              itemCount: slides.length,
              onPageChanged: (idx) => setState(() => _onboardingSlide = idx),
              itemBuilder: (context, index) {
                return AnimatedBuilder(
                  animation: _floatOffset,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, _floatOffset.value),
                      child: child,
                    );
                  },
                  child: _buildHeroIllustration(slides[index]),
                );
              },
            ),
          ),

          // Carousel Indicators (Signature Elongated Violet Pill)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(slides.length, (idx) {
              final active = idx == _onboardingSlide;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                height: 7,
                width: active ? 24 : 7,
                decoration: BoxDecoration(
                  color: active ? _accentViolet : const Color(0xFFD4D4DD),
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            }),
          ),
          const SizedBox(height: 24),

          // Primary Hero CTA: Glossy Obsidian Pill with Circular Arrow Badge
          _buildHeroPrimaryCta(
            label: 'Sign Up',
            onPressed: () => _switchMode(_AuthScreenMode.signup),
          ),
          const SizedBox(height: 12),

          // Secondary Split Action Row: Log In + 1-Tap Google
          Row(
            children: [
              Expanded(
                flex: 3,
                child: _buildWhiteOutlinePillButton(
                  label: 'Log In',
                  icon: Icons.login_rounded,
                  onPressed: () => _switchMode(_AuthScreenMode.login),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: _buildCompactGooglePill(),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.verified_user_outlined, size: 12, color: AppTheme.doctorColor),
              const SizedBox(width: 5),
              Text(
                'PHI-Free • Institutional Research Ready',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: _inkMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeroIllustration(_OnboardingSlideData data) {
    return Center(
      child: SizedBox(
        width: 280,
        height: 245,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // Soft ambient halo
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    data.accent.withValues(alpha: 0.20),
                    data.accent.withValues(alpha: 0.04),
                    Colors.transparent,
                  ],
                ),
              ),
            ),

            // Back angled 3D Research Card
            Transform.translate(
              offset: const Offset(16, -34),
              child: Transform.rotate(
                angle: -0.14,
                child: Container(
                  width: 175,
                  height: 108,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [data.accent, data.accent.withValues(alpha: 0.78)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: data.accent.withValues(alpha: 0.35),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            data.badge,
                            style: GoogleFonts.inter(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.7,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                          Icon(data.icon, size: 16, color: Colors.white),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        data.metric,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Front Frosted Clinical Dossier Card
            Transform.translate(
              offset: const Offset(-6, 22),
              child: Container(
                width: 210,
                height: 126,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1E1B4B).withValues(alpha: 0.12),
                      blurRadius: 28,
                      offset: const Offset(0, 14),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: data.accent.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Lottie.asset(
                            'assets/animations/Perulogy.json',
                            fit: BoxFit.contain,
                            repeat: true,
                            errorBuilder: (_, _, _) => Icon(
                              data.icon,
                              color: data.accent,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data.title,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: _inkPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                'ClinResearch AI',
                                style: GoogleFonts.inter(
                                  fontSize: 10.5,
                                  color: _inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        _buildMiniPill('PICO', data.accent),
                        const SizedBox(width: 6),
                        _buildMiniPill('IEC', AppTheme.doctorColor),
                        const Spacer(),
                        const Icon(Icons.check_circle_rounded, size: 18, color: AppTheme.doctorColor),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Floating Coin / Pulse Badge (Bottom-Right 3D pop)
            Positioned(
              right: 14,
              bottom: 16,
              child: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF34D399), Color(0xFF059669)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF059669).withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 22),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniPill(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  // ===========================================================================
  // SCREEN 2: WELCOME BACK! (LOG IN)
  // ===========================================================================
  Widget _buildLoginScreen() {
    return SingleChildScrollView(
      key: const ValueKey('login_view'),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Circular Back Button
          Align(
            alignment: Alignment.centerLeft,
            child: _buildCircleBackButton(() => _switchMode(_AuthScreenMode.onboarding)),
          ),
          const SizedBox(height: 16),

          Text(
            'Welcome Back!',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: _inkPrimary,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Best Way to Collaborate on\nClinical Research.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(fontSize: 13, color: _inkMuted, height: 1.4),
          ),
          const SizedBox(height: 22),

          // Compact Role Selector
          _buildRoleSelector(),
          const SizedBox(height: 20),

          Text(
            'Email Address',
            style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w600, color: _inkPrimary),
          ),
          const SizedBox(height: 8),
          _buildPillInput(
            controller: _emailController,
            hint: 'Enter Your Email',
            icon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),

          Text(
            'Password',
            style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w600, color: _inkPrimary),
          ),
          const SizedBox(height: 8),
          _buildPillInput(
            controller: _passwordController,
            hint: 'Enter Your Password',
            icon: Icons.lock_outline_rounded,
            obscureText: _obscurePassword,
            onSubmitted: (_) => _performLogin(),
            suffix: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                size: 18,
                color: _inkMuted,
              ),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
          const SizedBox(height: 14),

          // Remember me + Forget Password?
          Row(
            children: [
              InkWell(
                onTap: () => setState(() => _rememberMe = !_rememberMe),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildRadioDot(_rememberMe),
                      const SizedBox(width: 8),
                      Text(
                        'Remember me',
                        style: GoogleFonts.inter(fontSize: 12, color: _inkMuted),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: _showForgotPasswordDialog,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Forgot Password?',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _accentViolet,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildGlossyBlackPillButton(
            label: 'Log In',
            isLoading: _isLoading,
            onPressed: _performLogin,
          ),
          const SizedBox(height: 22),

          _buildOrDivider(),
          const SizedBox(height: 18),

          _buildGooglePillButton(),
          const SizedBox(height: 26),

          // Bottom Sign Up Prompt
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Don't have an account? ",
                style: GoogleFonts.inter(fontSize: 12.5, color: _inkMuted),
              ),
              GestureDetector(
                onTap: () => _switchMode(_AuthScreenMode.signup),
                child: Text(
                  'Sign up',
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: _accentViolet,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // SCREEN 3: CREATE YOUR ACCOUNT (SIGN UP)
  // ===========================================================================
  Widget _buildSignUpScreen() {
    return SingleChildScrollView(
      key: const ValueKey('signup_view'),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Circular Back Button
          Align(
            alignment: Alignment.centerLeft,
            child: _buildCircleBackButton(() => _switchMode(_AuthScreenMode.onboarding)),
          ),
          const SizedBox(height: 14),

          Text(
            'Create Your Account',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 27,
              fontWeight: FontWeight.w800,
              color: _inkPrimary,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Start collaborating with verified\nresearchers and specialists.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(fontSize: 13, color: _inkMuted, height: 1.4),
          ),
          const SizedBox(height: 18),

          // Compact Role Selector
          _buildRoleSelector(),
          const SizedBox(height: 18),

          Text(
            'Full Name*',
            style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w600, color: _inkPrimary),
          ),
          const SizedBox(height: 7),
          _buildPillInput(
            controller: _regNameController,
            hint: 'Enter Full Name',
            icon: Icons.person_outline_rounded,
          ),
          const SizedBox(height: 13),

          Text(
            'Email Address*',
            style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w600, color: _inkPrimary),
          ),
          const SizedBox(height: 7),
          _buildPillInput(
            controller: _regEmailController,
            hint: 'Enter Your Email',
            icon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 13),

          Text(
            'Password*',
            style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w600, color: _inkPrimary),
          ),
          const SizedBox(height: 7),
          _buildPillInput(
            controller: _regPassController,
            hint: 'Enter Your Password',
            icon: Icons.lock_outline_rounded,
            obscureText: _obscureRegPassword,
            suffix: IconButton(
              icon: Icon(
                _obscureRegPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                size: 18,
                color: _inkMuted,
              ),
              onPressed: () => setState(() => _obscureRegPassword = !_obscureRegPassword),
            ),
          ),
          const SizedBox(height: 10),

          // Optional Academic Details Expander (keeps Sign Up clean & airy)
          InkWell(
            onTap: () => setState(() => _showAcademicDetails = !_showAcademicDetails),
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _showAcademicDetails ? Icons.expand_less_rounded : Icons.add_circle_outline_rounded,
                    size: 16,
                    color: _accentViolet,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _showAcademicDetails ? 'Hide institution & specialty' : 'Add institution & specialty (optional)',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _accentViolet,
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (_showAcademicDetails) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildPillInput(
                    controller: _regTitleController,
                    hint: 'Title (e.g. MD)',
                    icon: Icons.work_outline_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildPillInput(
                    controller: _regDeptController,
                    hint: 'Specialty',
                    icon: Icons.local_hospital_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _buildPillInput(
              controller: _regInstitutionController,
              hint: 'Institution / Medical Center',
              icon: Icons.account_balance_outlined,
            ),
          ],
          const SizedBox(height: 12),

          // Terms and Conditions row
          Row(
            children: [
              GestureDetector(
                onTap: () => setState(() => _agreedToTerms = !_agreedToTerms),
                child: _buildRadioDot(_agreedToTerms),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () => setState(() => _agreedToTerms = !_agreedToTerms),
                      child: Text(
                        'I agree with the ',
                        style: GoogleFonts.inter(fontSize: 12, color: _inkMuted),
                      ),
                    ),
                    GestureDetector(
                      onTap: _showTermsDialog,
                      child: Text(
                        'Terms and Conditions',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _accentViolet,
                          decoration: TextDecoration.underline,
                          decorationColor: _accentViolet,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          _buildGlossyBlackPillButton(
            label: 'Sign Up',
            isLoading: _isLoading,
            onPressed: _performRegistration,
          ),
          const SizedBox(height: 20),

          _buildOrDivider(),
          const SizedBox(height: 16),

          _buildGooglePillButton(),
          const SizedBox(height: 22),

          // Bottom Log In Prompt
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Have an account? ',
                style: GoogleFonts.inter(fontSize: 12.5, color: _inkMuted),
              ),
              GestureDetector(
                onTap: () => _switchMode(_AuthScreenMode.login),
                child: Text(
                  'Log in',
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: _accentViolet,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // SHARED PREMIUM WIDGETS
  // ===========================================================================
  Widget _buildCircleBackButton(VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: _borderLight),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: const Icon(Icons.arrow_back_rounded, size: 19, color: _inkPrimary),
      ),
    );
  }

  Widget _buildRoleSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: _borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildRoleTab(
            role: UserRole.researcher,
            label: 'Researcher',
            icon: Icons.school_rounded,
          ),
          _buildRoleTab(
            role: UserRole.specialist,
            label: 'Doctor / Specialist',
            icon: Icons.medical_services_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildRoleTab({
    required UserRole role,
    required String label,
    required IconData icon,
  }) {
    final active = _selectedRole == role;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedRole = role),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: active ? _inkPrimary : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: active ? Colors.white : _inkMuted),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: active ? Colors.white : _inkMuted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPillInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    ValueChanged<String>? onSubmitted,
    Widget? suffix,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        onSubmitted: onSubmitted,
        style: GoogleFonts.inter(fontSize: 13.5, color: _inkPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.inter(fontSize: 13, color: const Color(0xFFA1A1AA)),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 16, right: 10),
            child: Icon(icon, size: 18, color: const Color(0xFF9CA3AF)),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 42),
          suffixIcon: suffix != null
              ? Padding(padding: const EdgeInsets.only(right: 6), child: suffix)
              : null,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28),
            borderSide: const BorderSide(color: _borderLight),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28),
            borderSide: const BorderSide(color: _borderLight),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28),
            borderSide: const BorderSide(color: _accentViolet, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _buildRadioDot(bool checked) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      width: 17,
      height: 17,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: checked ? _accentViolet : Colors.white,
        border: Border.all(
          color: checked ? _accentViolet : const Color(0xFFB4B4C2),
          width: 1.5,
        ),
      ),
      child: checked
          ? const Icon(Icons.check_rounded, size: 11, color: Colors.white)
          : null,
    );
  }

  Widget _buildGlossyBlackPillButton({
    required String label,
    required VoidCallback onPressed,
    bool isLoading = false,
  }) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF3F3F46),
            Color(0xFF18181B),
            Color(0xFF09090B),
          ],
          stops: [0.0, 0.48, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: isLoading ? null : onPressed,
          child: Center(
            child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : Text(
                    label,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroPrimaryCta({
    required String label,
    required VoidCallback onPressed,
  }) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF27272A),
            Color(0xFF141418),
            Color(0xFF1E1B4B),
          ],
          stops: [0.0, 0.55, 1.0],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E1B4B).withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.1,
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                        width: 0.8,
                      ),
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompactGooglePill() {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFDCDCE6), width: 1.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: _isGoogleLoading ? null : _performGoogleLogin,
          child: Center(
            child: _isGoogleLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: _accentViolet),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CustomPaint(painter: _GoogleLogoPainter()),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        'Google',
                        style: GoogleFonts.inter(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: _inkPrimary,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildWhiteOutlinePillButton({
    required String label,
    required VoidCallback onPressed,
    IconData? icon,
  }) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFDCDCE6), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: onPressed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 17, color: _accentViolet),
                const SizedBox(width: 7),
              ],
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: _inkPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrDivider() {
    return Row(
      children: [
        const Expanded(child: Divider(color: Color(0xFFE0E0EA))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            'Or Continue With',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: _inkMuted,
            ),
          ),
        ),
        const Expanded(child: Divider(color: Color(0xFFE0E0EA))),
      ],
    );
  }

  Widget _buildGooglePillButton() {
    if (_isGoogleLoading) {
      return Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: _borderLight),
        ),
        child: Row(
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: _accentViolet),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Complete Google sign-in in browser...',
                style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w600, color: _inkPrimary),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            TextButton(
              onPressed: _cancelGoogleLogin,
              child: Text('Cancel', style: GoogleFonts.inter(fontSize: 12, color: _accentViolet)),
            ),
          ],
        ),
      );
    }

    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: _borderLight, width: 1.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: _isLoading ? null : _performGoogleLogin,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(
                width: 20,
                height: 20,
                child: CustomPaint(painter: _GoogleLogoPainter()),
              ),
              const SizedBox(width: 10),
              Text(
                'Continue with Google',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: _inkPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlideData {
  final String badge;
  final String title;
  final String metric;
  final String subtitle;
  final Color accent;
  final IconData icon;

  const _OnboardingSlideData({
    required this.badge,
    required this.title,
    required this.metric,
    required this.subtitle,
    required this.accent,
    required this.icon,
  });
}

/// Crisp vector Google "G" mark without external asset dependencies
class _GoogleLogoPainter extends CustomPainter {
  const _GoogleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.44;
    final strokeWidth = size.width * 0.19;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, -2.55, 1.85, false, paint);

    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, 2.55, 1.20, false, paint);

    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 0.72, 1.85, false, paint);

    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -0.15, 0.90, false, paint);

    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;
    canvas.drawLine(
      Offset(center.dx, center.dy),
      Offset(size.width * 0.95, center.dy),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
