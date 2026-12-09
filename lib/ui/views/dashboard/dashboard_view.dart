import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:stacked/stacked.dart';

import '../../../app/app.locator.dart';
import '../../../data/local/database/local_database.dart';
import '../../../data/repositories/subject_repository.dart';
import '../../../data/repositories/timetable_repository.dart';
import '../../../data/repositories/study_session_repository.dart';
import '../../../data/repositories/task_repository.dart';
import '../../../data/repositories/exam_repository.dart';
import '../../../data/repositories/note_repository.dart';
import '../../../data/repositories/reminder_repository.dart';
import '../../../data/repositories/study_progress_repository.dart';
import '../../../services/local_notification_service.dart';

import '../../common/app_colors.dart';
import '../../common/app_bottom_sheet.dart';
import '../../widgets/common/glass_surface.dart';
import '../../widgets/timetable_section.dart';
import '../../widgets/study_sessions_section.dart';
import '../../widgets/task_management_section.dart';
import '../../widgets/exam_calendar_sections.dart';
import '../../widgets/notes_management_section.dart';
import '../../widgets/reminder_management_section.dart';
import '../../widgets/study_progress_section.dart';
import 'dashboard_viewmodel.dart';

class DashboardView extends StackedView<DashboardViewModel> {
  const DashboardView({super.key});

  @override
  Widget builder(
    BuildContext context,
    DashboardViewModel viewModel,
    Widget? child,
  ) {
    return _DashboardShell(viewModel: viewModel);
  }

  @override
  DashboardViewModel viewModelBuilder(BuildContext context) =>
      DashboardViewModel(
        locator<SubjectRepository>(),
        locator<TimetableRepository>(),
        locator<StudySessionRepository>(),
        locator<TaskRepository>(),
        locator<ExamRepository>(),
        locator<NoteRepository>(),
        locator<ReminderRepository>(),
        locator<LocalNotificationService>(),
        locator<StudyProgressRepository>(),
      );
}

class _DashboardShell extends StatefulWidget {
  const _DashboardShell({required this.viewModel});

  final DashboardViewModel viewModel;

  @override
  State<_DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<_DashboardShell> {
  static const _destinations = [
    _DashboardDestination(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    _DashboardDestination(
      label: 'Schedule',
      icon: Icons.calendar_month_outlined,
      selectedIcon: Icons.calendar_month_rounded,
    ),
    _DashboardDestination(
      label: 'Tasks',
      icon: Icons.task_alt_outlined,
      selectedIcon: Icons.task_alt_rounded,
    ),
    _DashboardDestination(
      label: 'Library',
      icon: Icons.auto_stories_outlined,
      selectedIcon: Icons.auto_stories_rounded,
    ),
  ];

  int _selectedIndex = 0;

  void _selectDestination(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    return Scaffold(
      body: Stack(
        children: [
          const _PastelBackdrop(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final horizontalPadding = constraints.maxWidth >= 900
                    ? 36.0
                    : constraints.maxWidth >= 600
                        ? 28.0
                        : 18.0;
                return Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        18,
                        horizontalPadding,
                        12,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 980),
                          child: const _DashboardHeader(),
                        ),
                      ),
                    ),
                    Expanded(
                      child: isWide
                          ? Row(
                              children: [
                                NavigationRail(
                                  selectedIndex: _selectedIndex,
                                  onDestinationSelected: _selectDestination,
                                  labelType: NavigationRailLabelType.all,
                                  backgroundColor: Colors.transparent,
                                  destinations: [
                                    for (final destination in _destinations)
                                      NavigationRailDestination(
                                        icon: Icon(destination.icon),
                                        selectedIcon:
                                            Icon(destination.selectedIcon),
                                        label: Text(destination.label),
                                      ),
                                  ],
                                ),
                                Expanded(
                                  child: _buildPages(horizontalPadding),
                                ),
                              ],
                            )
                          : _buildPages(horizontalPadding),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: isWide
          ? null
          : Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.96),
                border: const Border(
                  top: BorderSide(color: kcBorder),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  child: GNav(
                    selectedIndex: _selectedIndex,
                    onTabChange: _selectDestination,
                    color: kcMuted,
                    activeColor: kcPrimaryDark,
                    tabBackgroundColor: kcLavender,
                    // tabBorderRadius: 16,
                    gap: 6,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    duration: const Duration(milliseconds: 250),
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    tabs: [
                      for (final destination in _destinations)
                        GButton(
                          key: ValueKey(
                            'dashboard-destination-${destination.label}',
                          ),
                          icon: destination.icon,
                          text: destination.label,
                          semanticLabel: destination.label,
                        ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildPages(double horizontalPadding) {
    final viewModel = widget.viewModel;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 980),
        child: IndexedStack(
          index: _selectedIndex,
          children: [
            _DashboardPage(
              padding: horizontalPadding,
              children: [
                Text(
                  'Study Planner',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 7),
                Text(
                  viewModel.greeting,
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(color: kcMuted),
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
                          'Your subjects, timetable, tasks and progress come together here.',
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
                const SizedBox(height: 22),
                StudyProgressSection(viewModel: viewModel),
                const SizedBox(height: 18),
                const _FoundationNote(),
              ],
            ),
            _DashboardPage(
              padding: horizontalPadding,
              title: 'Your schedule',
              children: [
                TimetableSection(viewModel: viewModel),
                const SizedBox(height: 22),
                StudySessionsSection(viewModel: viewModel),
                const SizedBox(height: 22),
                StudyCalendarSection(viewModel: viewModel),
              ],
            ),
            _DashboardPage(
              padding: horizontalPadding,
              title: 'Tasks & deadlines',
              children: [
                TaskManagementSection(viewModel: viewModel),
                const SizedBox(height: 22),
                ExamManagementSection(viewModel: viewModel),
                const SizedBox(height: 22),
                ReminderManagementSection(viewModel: viewModel),
              ],
            ),
            _DashboardPage(
              padding: horizontalPadding,
              title: 'Your study library',
              children: [
                _SubjectsSection(viewModel: viewModel),
                const SizedBox(height: 22),
                NotesManagementSection(viewModel: viewModel),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardPage extends StatelessWidget {
  const _DashboardPage({
    required this.padding,
    required this.children,
    this.title,
  });

  final double padding;
  final List<Widget> children;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(padding, 12, padding, 28),
      children: [
        if (title != null) ...[
          Text(title!, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 22),
        ],
        ...children,
      ],
    );
  }
}

class _DashboardDestination {
  const _DashboardDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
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
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Study Planner home',
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.82),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white),
            ),
            child: const Icon(Icons.auto_stories_rounded,
                color: kcPrimaryDark, semanticLabel: 'Study Planner'),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text('STUDY PLANNER',
                style: TextStyle(
                  color: kcInk,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                )),
          ),
          Semantics(
            container: true,
            excludeSemantics: true,
            label: 'Works offline',
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.82),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white),
              ),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.cloud_done_rounded, color: kcPrimaryDark, size: 17),
                SizedBox(width: 6),
                Text('OFFLINE',
                    style: TextStyle(
                        color: kcInk,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7)),
              ]),
            ),
          ),
        ],
      ),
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
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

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

class _SubjectsSection extends StatelessWidget {
  const _SubjectsSection({required this.viewModel});

  final DashboardViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'My subjects',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            FilledButton.icon(
              onPressed: () => _showSubjectDialog(context, viewModel),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add subject'),
              style: FilledButton.styleFrom(
                backgroundColor: kcPrimaryDark,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        StreamBuilder<List<Subject>>(
          stream: viewModel.subjects,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return GlassSurface(
                child: Text(
                  'Could not load subjects. Please try again.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              );
            }
            if (!snapshot.hasData) {
              return const GlassSurface(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: CircularProgressIndicator(),
                  ),
                ),
              );
            }
            final subjects = snapshot.data!;
            if (subjects.isEmpty) {
              return const GlassSurface(
                child: Row(
                  children: [
                    Icon(Icons.menu_book_rounded,
                        color: kcPrimaryDark, size: 25),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'No subjects yet. Add your first subject to start organizing your study plan.',
                        style: TextStyle(color: kcInk, height: 1.4),
                      ),
                    ),
                  ],
                ),
              );
            }
            return Column(
              children: [
                for (final subject in subjects) ...[
                  GlassSurface(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Color(subject.colorValue)
                                .withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.menu_book_rounded,
                            color: Color(subject.colorValue),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                subject.name,
                                style: const TextStyle(
                                  color: kcInk,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              if ((subject.description ?? '').trim().isNotEmpty)
                                Text(
                                  subject.description!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      color: kcMuted, fontSize: 12),
                                ),
                            ],
                          ),
                        ),
                        PopupMenuButton<String>(
                          tooltip: 'Subject actions',
                          onSelected: (action) async {
                            if (action == 'edit') {
                              await _showSubjectDialog(context, viewModel,
                                  subject: subject);
                            } else if (action == 'archive') {
                              await viewModel.archiveSubject(subject.id);
                            }
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(value: 'edit', child: Text('Edit')),
                            PopupMenuItem(
                                value: 'archive', child: Text('Archive')),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

Future<void> _showSubjectDialog(
  BuildContext context,
  DashboardViewModel viewModel, {
  Subject? subject,
}) async {
  final controller = TextEditingController(text: subject?.name ?? '');
  final descriptionController =
      TextEditingController(text: subject?.description ?? '');
  final formKey = GlobalKey<FormState>();
  try {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => AppBottomSheet(
        title: Text(subject == null ? 'Add subject' : 'Edit subject'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: controller,
                autofocus: true,
                maxLength: 120,
                decoration: const InputDecoration(
                  labelText: 'Subject name',
                  hintText: 'e.g. Mathematics',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a subject name';
                  }
                  return null;
                },
              ),
              TextField(
                controller: descriptionController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(sheetContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(sheetContext, true);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result == true) {
      final name = controller.text.trim();
      final description = descriptionController.text.trim();
      if (subject == null) {
        await viewModel.addSubject(
          name,
          description: description.isEmpty ? null : description,
        );
      } else {
        await viewModel.updateSubject(
          subject,
          name,
          description: description.isEmpty ? null : description,
        );
      }
    }
  } finally {
    controller.dispose();
    descriptionController.dispose();
  }
}
