import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../owner/shell/owner_shell_screen.dart';
import '../role_selection/role_selection_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _curtainCtrl;
  late final Animation<Offset> _curtainSlide;
  late final Animation<double> _textFade;
  bool _curtainDone = false;

  @override
  void initState() {
    super.initState();

    _curtainCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _curtainSlide = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0, -1.05),
    ).animate(CurvedAnimation(
      parent: _curtainCtrl,
      curve: Curves.easeInOutCubic,
    ));

    _textFade = Tween<double>(begin: 1.0, end: 0.0).animate(CurvedAnimation(
      parent: _curtainCtrl,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    ));

    _curtainCtrl.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _curtainDone = true);
      }
    });

    Future.delayed(const Duration(milliseconds: 3600), () {
      if (mounted) _curtainCtrl.forward();
    });
  }

  @override
  void dispose() {
    _curtainCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isOwnerLoggedIn = ref.watch(ownerAuthProvider);

    return Stack(
      children: [
        // Entry page (or Owner Dashboard if already logged in) sits underneath
        isOwnerLoggedIn
            ? const OwnerShellScreen()
            : const RoleSelectionScreen(),

        // Scalloped Burgundy Stage Curtain with Gold Trim & Tassels
        if (!_curtainDone)
          SlideTransition(
            position: _curtainSlide,
            child: Stack(
              children: [
                ClipPath(
                  clipper: _ScallopedCurtainClipper(),
                  child: Scaffold(
                    backgroundColor: AppColors.burgundyDark,
                    body: Container(
                      width: double.infinity,
                      height: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.burgundy,
                            AppColors.burgundyDark,
                          ],
                        ),
                      ),
                      child: Center(
                        child: FadeTransition(
                          opacity: _textFade,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'ScanServe',
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge
                                    ?.copyWith(
                                      color: AppColors.ivory,
                                      fontSize: 44,
                                      letterSpacing: -0.5,
                                    ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                width: 64,
                                height: 1.5,
                                color: AppColors.goldLight,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Dine. Scan. Savor.',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      color: AppColors.goldLight,
                                      letterSpacing: 1.4,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                IgnorePointer(
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _CurtainTrimPainter(),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ScallopedCurtainClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const scallopCount = 7;
    final scallopWidth = size.width / scallopCount;
    const scallopHeight = 22.0;

    final path = Path()
      ..lineTo(0, size.height - scallopHeight);

    for (int i = 0; i < scallopCount; i++) {
      final startX = i * scallopWidth;
      final midX = startX + scallopWidth / 2;
      final endX = startX + scallopWidth;
      path.quadraticBezierTo(
        midX,
        size.height + scallopHeight * 0.6,
        endX,
        size.height - scallopHeight,
      );
    }

    path
      ..lineTo(size.width, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _CurtainTrimPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const scallopCount = 7;
    final scallopWidth = size.width / scallopCount;
    const scallopHeight = 22.0;

    final trimPaint = Paint()
      ..color = AppColors.goldLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    final tasselPaint = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.fill;

    final path = Path()..moveTo(0, size.height - scallopHeight);
    for (int i = 0; i < scallopCount; i++) {
      final startX = i * scallopWidth;
      final midX = startX + scallopWidth / 2;
      final endX = startX + scallopWidth;
      path.quadraticBezierTo(
        midX,
        size.height + scallopHeight * 0.6,
        endX,
        size.height - scallopHeight,
      );

      // Gold tassel at each junction
      if (i > 0) {
        final topY = size.height - scallopHeight;
        canvas.drawLine(
          Offset(startX, topY),
          Offset(startX, topY + 12),
          trimPaint..strokeWidth = 1.6,
        );
        canvas.drawCircle(Offset(startX, topY + 14), 3.2, tasselPaint);
      }
    }

    canvas.drawPath(path, trimPaint..strokeWidth = 2.4);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
