import 'package:flutter/material.dart';

import '../../data/repositories/study_progress_repository.dart';
import '../common/app_colors.dart';
import 'common/glass_surface.dart';
import '../views/dashboard/dashboard_viewmodel.dart';

class StudyProgressSection extends StatelessWidget {
  const StudyProgressSection({required this.viewModel, super.key});

  final DashboardViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Study progress', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        StreamBuilder<StudyProgressSnapshot>(
          stream: viewModel.studyProgress,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const GlassSurface(
                child: Text('Could not load your study progress.'),
              );
            }
            if (!snapshot.hasData) {
              return const GlassSurface(
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final progress = snapshot.data!;
            return Column(
              children: [
                GlassSurface(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _ProgressMetric(
                              label: 'Today',
                              value: _duration(progress.todayMinutes),
                              detail: '${progress.todaySessions} sessions',
                              icon: Icons.today_rounded,
                            ),
                          ),
                          Expanded(
                            child: _ProgressMetric(
                              label: 'This week',
                              value: _duration(progress.weekMinutes),
                              detail: '${progress.weekSessions} sessions',
                              icon: Icons.date_range_rounded,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: _ProgressMetric(
                              label: 'Current streak',
                              value: '${progress.currentStreak} days',
                              detail: 'Longest ${progress.longestStreak} days',
                              icon: Icons.local_fire_department_rounded,
                            ),
                          ),
                          Expanded(
                            child: _ProgressMetric(
                              label: 'All time',
                              value: _duration(progress.totalMinutes),
                              detail: '${progress.totalSessions} sessions',
                              icon: Icons.auto_graph_rounded,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                GlassSurface(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Weekly activity',
                        style: TextStyle(
                          color: kcInk,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _WeeklyActivityChart(days: progress.weekDays),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ProgressMetric extends StatelessWidget {
  const _ProgressMetric({
    required this.label,
    required this.value,
    required this.detail,
    required this.icon,
  });

  final String label;
  final String value;
  final String detail;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: kcPrimaryDark),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: kcMuted, fontSize: 11)),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  color: kcInk,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              Text(detail, style: const TextStyle(color: kcMuted, fontSize: 10)),
            ],
          ),
        ),
      ],
    );
  }
}

class _WeeklyActivityChart extends StatelessWidget {
  const _WeeklyActivityChart({required this.days});

  final List<DailyStudyProgress> days;

  @override
  Widget build(BuildContext context) {
    final maxMinutes = days.fold<int>(
      0,
      (maximum, day) => day.totalMinutes > maximum ? day.totalMinutes : maximum,
    );
    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return SizedBox(
      height: 112,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var index = 0; index < days.length; index++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      days[index].totalMinutes == 0
                          ? '—'
                          : '${days[index].totalMinutes}m',
                      style: const TextStyle(color: kcMuted, fontSize: 9),
                    ),
                    const SizedBox(height: 5),
                    Semantics(
                      label: '${labels[index]}: ${days[index].totalMinutes} minutes',
                      child: Container(
                      height: maxMinutes == 0
                          ? 6
                          : (days[index].totalMinutes / maxMinutes * 54)
                              .clamp(6, 54)
                              .toDouble(),
                      decoration: BoxDecoration(
                        color: days[index].totalMinutes == 0
                            ? kcLavender
                            : kcPrimary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      labels[index],
                      style: const TextStyle(
                        color: kcMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

String _duration(int minutes) {
  final hours = minutes ~/ 60;
  final remainder = minutes % 60;
  if (hours == 0) return '${remainder}m';
  if (remainder == 0) return '${hours}h';
  return '${hours}h ${remainder}m';
}
