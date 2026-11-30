import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:stacked/stacked.dart';

import '../../common/app_colors.dart';
import '../../widgets/common/glass_surface.dart';
import 'dashboard_viewmodel.dart';

class DashboardView extends StackedView<DashboardViewModel> {
  const DashboardView({super.key});

  @override
  Widget builder(
    BuildContext context,
    DashboardViewModel viewModel,
    Widget? child,
  ) {
    return Scaffold(
      body: Stack(
        children: [
          const _PastelBackdrop(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _DashboardHeader(),
                  const SizedBox(height: 30),
                  Text(
                    'Study Planner',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 7),
                  Text(
                    viewModel.greeting,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: kcMuted,
                        ),
                  ),
                  const SizedBox(height: 24),
                  const _WelcomeCard(),
                  const SizedBox(height: 22),
                  Text(
                    'Your study space',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  const GlassSurface(
                    child: Row(
                      children: [
                        Icon(Icons.auto_awesome_rounded,
                            color: kcPrimaryDark, size: 22),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Your subjects, timetable, tasks and progress will come together here.',
                            style: TextStyle(
                              color: kcInk,
                              height: 1.45,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const _FoundationNote(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  DashboardViewModel viewModelBuilder(BuildContext context) =>
      DashboardViewModel();
}

class _PastelBackdrop extends StatelessWidget {
  const _PastelBackdrop();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE5F5FC), Color(0xFFF6F0FF), Color(0xFFE9F8F0)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -90,
              right: -65,
              child: _GlowOrb(color: kcSkyBlue.withValues(alpha: 0.65)),
            ),
            Positioned(
              top: 330,
              left: -110,
              child: _GlowOrb(color: kcLavender.withValues(alpha: 0.9)),
            ),
            Positioned(
              bottom: -100,
              right: -70,
              child: _GlowOrb(color: kcMint.withValues(alpha: 0.85)),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      height: 250,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white),
          ),
          child: const Icon(Icons.menu_rounded, color: kcInk),
        ),
        const Spacer(),
        const Text(
          'STUDY SPACE',
          style: TextStyle(
            color: kcInk,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.7,
          ),
        ),
        const Spacer(),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.75),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white),
          ),
          child: const Icon(Icons.person_outline_rounded, color: kcInk),
        ),
      ],
    );
  }
}

class _WelcomeCard extends StatefulWidget {
  const _WelcomeCard();

  @override
  State<_WelcomeCard> createState() => _WelcomeCardState();
}

class _WelcomeCardState extends State<_WelcomeCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      padding: const EdgeInsets.fromLTRB(20, 20, 12, 18),
      borderRadius: 30,
      color: const Color(0xFFFDFBFF),
      child: Row(
        children: [
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'A little progress\nevery day adds up.',
                  style: TextStyle(
                    color: kcInk,
                    fontSize: 21,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Plan your time. Find your rhythm.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                  decoration: BoxDecoration(
                    color: kcLavender,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text(
                    'YOUR JOURNEY STARTS HERE',
                    style: TextStyle(
                      color: kcPrimaryDark,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, -5 * _controller.value),
                  child: Transform.rotate(
                    angle: -0.06 + (0.04 * _controller.value),
                    child: child,
                  ),
                );
              },
              child: SvgPicture.asset(
                'assets/icons/study_books.svg',
                height: 132,
                fit: BoxFit.contain,
                semanticsLabel: 'Illustration of a stack of study books',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FoundationNote extends StatelessWidget {
  const _FoundationNote();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'OFFLINE-FIRST  •  YOUR STUDY DATA STAYS ON YOUR DEVICE',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: kcMuted,
          fontSize: 9,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
