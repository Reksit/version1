import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/toast_provider.dart';
import '../../services/api_service.dart';
import '../../widgets/common/glass_card.dart';

class ActivityHeatmapScreen extends StatefulWidget {
  final String? userId;
  final String? userName;
  final bool showTitle;

  const ActivityHeatmapScreen({
    super.key,
    this.userId,
    this.userName,
    this.showTitle = true,
  });

  @override
  State<ActivityHeatmapScreen> createState() => _ActivityHeatmapScreenState();
}

class _ActivityHeatmapScreenState extends State<ActivityHeatmapScreen> {
  final ApiService _apiService = ApiService();

  Map<String, dynamic>? _heatmapData;
  bool _loading = true;
  String? _hoveredDate;

  @override
  void initState() {
    super.initState();
    if (widget.userId != null) {
      _loadHeatmapData();
    }
  }

  Future<void> _loadHeatmapData() async {
    try {
      final data = await _apiService.getHeatmapData(widget.userId!);
      setState(() {
        _heatmapData = data;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
      // Don't show error for no activity data
      if (!e.toString().contains('404')) {
        Provider.of<ToastProvider>(
          context,
          listen: false,
        ).showError('Failed to load activity data');
      }
      setState(() {
        _heatmapData = null;
      });
    }
  }

  List<List<String?>> _generateCalendarGrid() {
    final weeks = <List<String?>>[];
    final today = DateTime.now();
    final startDate = DateTime(
      today.year,
      today.month,
      today.day,
    ).subtract(const Duration(days: 364));

    // Start from Sunday of the week containing startDate
    final startDay = startDate.weekday % 7;
    final adjustedStartDate = startDate.subtract(Duration(days: startDay));

    for (int week = 0; week < 53; week++) {
      final weekDays = <String?>[];
      for (int day = 0; day < 7; day++) {
        final currentDate = adjustedStartDate.add(
          Duration(days: (week * 7) + day),
        );

        if (currentDate.isBefore(today.add(const Duration(days: 1)))) {
          weekDays.add(currentDate.toIso8601String().split('T')[0]);
        } else {
          weekDays.add(null);
        }
      }
      weeks.add(weekDays);
    }

    return weeks;
  }

  Color _getIntensityColor(int count) {
    if (count == 0) return Colors.grey.shade200;
    if (count <= 2) return const Color(0xFF10B981).withOpacity(0.3);
    if (count <= 4) return const Color(0xFF10B981).withOpacity(0.6);
    if (count <= 6) return const Color(0xFF10B981).withOpacity(0.8);
    return const Color(0xFF10B981);
  }

  Map<String, dynamic>? _getActivityBreakdown(String date) {
    if (_heatmapData == null || _heatmapData!['heatmap'][date] == null)
      return null;

    final activities = _heatmapData!['heatmap'][date] as Map<String, dynamic>;
    final total = _heatmapData!['dailyTotals'][date] ?? 0;

    return {
      'total': total,
      'breakdown': activities.entries
          .map(
            (entry) => {
              'name': entry.key
                  .replaceAll('_', ' ')
                  .toLowerCase()
                  .split(' ')
                  .map(
                    (word) => word.isEmpty
                        ? word
                        : word[0].toUpperCase() + word.substring(1),
                  )
                  .join(' '),
              'count': entry.value,
            },
          )
          .toList(),
    };
  }

  String _getActivityIcon(String activityName) {
    final name = activityName.toLowerCase();
    if (name.contains('assessment')) return '📝';
    if (name.contains('chat')) return '💬';
    if (name.contains('task')) return '✅';
    if (name.contains('login')) return '🔐';
    if (name.contains('event')) return '📅';
    return '📊';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (_heatmapData == null) {
      return GlassCard(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.analytics,
                  color: Color(0xFF10B981),
                  size: 40,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'No Activity Data',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'No activity data available',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final totalActivities =
        (_heatmapData!['dailyTotals'] as Map<String, dynamic>).values.fold<int>(
          0,
          (sum, value) => sum + (value as int),
        );
    final activeDays = (_heatmapData!['dailyTotals'] as Map<String, dynamic>)
        .entries
        .where((entry) => entry.value > 0)
        .length;
    final maxDaily = (_heatmapData!['dailyTotals'] as Map<String, dynamic>)
        .values
        .fold<int>(0, (max, value) => value > max ? value : max);
    final avgDaily = totalActivities / 365;

    return SingleChildScrollView(
      child: Column(
        children: [
          if (widget.showTitle)
            Container(
              padding: const EdgeInsets.all(16),
              child: GlassCard(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.analytics,
                        color: Color(0xFF10B981),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Activity Heatmap${widget.userName != null ? ' - ${widget.userName}' : ''}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Daily activity over the past year',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Statistics
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    totalActivities.toString(),
                    'Total Activities',
                    const Color(0xFF3B82F6),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatCard(
                    activeDays.toString(),
                    'Active Days',
                    const Color(0xFF10B981),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatCard(
                    maxDaily.toString(),
                    'Max Daily',
                    const Color(0xFFA855F7),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatCard(
                    avgDaily.toStringAsFixed(1),
                    'Daily Average',
                    const Color(0xFFF59E0B),
                  ),
                ),
              ],
            ),
          ),

          // Heatmap
          Container(
            padding: const EdgeInsets.all(16),
            child: GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          '$totalActivities activities in the last year',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Less',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Row(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const SizedBox(width: 2),
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFF10B981,
                                    ).withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const SizedBox(width: 2),
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFF10B981,
                                    ).withOpacity(0.6),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const SizedBox(width: 2),
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFF10B981,
                                    ).withOpacity(0.8),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const SizedBox(width: 2),
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF10B981),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'More',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Calendar Grid
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Column(
                      children: [
                        // Month labels
                        Row(
                          children: _generateCalendarGrid().map((week) {
                            final firstDay = week.firstWhere(
                              (day) => day != null,
                              orElse: () => null,
                            );
                            if (firstDay == null)
                              return const SizedBox(width: 14);

                            final date = DateTime.parse(firstDay);
                            final isFirstWeekOfMonth = date.day <= 7;

                            return Container(
                              width: 14,
                              child: isFirstWeekOfMonth
                                  ? Text(
                                      [
                                        'Jan',
                                        'Feb',
                                        'Mar',
                                        'Apr',
                                        'May',
                                        'Jun',
                                        'Jul',
                                        'Aug',
                                        'Sep',
                                        'Oct',
                                        'Nov',
                                        'Dec',
                                      ][date.month - 1],
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.7),
                                        fontSize: 10,
                                      ),
                                    )
                                  : null,
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 8),

                        // Heatmap grid
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Day labels
                            Column(
                              children: [
                                const SizedBox(height: 24),
                                ...['Mon', 'Wed', 'Fri'].map(
                                  (day) => Container(
                                    height: 12,
                                    margin: const EdgeInsets.only(bottom: 2),
                                    child: Text(
                                      day,
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.7),
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(width: 8),

                            // Calendar grid
                            Row(
                              children: _generateCalendarGrid().map((week) {
                                return Container(
                                  margin: const EdgeInsets.only(right: 2),
                                  child: Column(
                                    children: week.map((date) {
                                      if (date == null) {
                                        return const SizedBox(
                                          width: 12,
                                          height: 12,
                                        );
                                      }

                                      final count =
                                          _heatmapData!['dailyTotals'][date] ??
                                          0;

                                      return GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            _hoveredDate = _hoveredDate == date
                                                ? null
                                                : date;
                                          });
                                        },
                                        child: Container(
                                          width: 12,
                                          height: 12,
                                          margin: const EdgeInsets.only(
                                            bottom: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _getIntensityColor(count),
                                            borderRadius: BorderRadius.circular(
                                              2,
                                            ),
                                            border: Border.all(
                                              color: Colors.white.withOpacity(
                                                0.2,
                                              ),
                                              width: 0.5,
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Tooltip
                  if (_hoveredDate != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            DateTime.parse(
                              _hoveredDate!,
                            ).toLocal().toString().split(' ')[0],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Builder(
                            builder: (context) {
                              final breakdown = _getActivityBreakdown(
                                _hoveredDate!,
                              );
                              if (breakdown == null ||
                                  breakdown['total'] == 0) {
                                return const Text(
                                  'No activities',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                );
                              }

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${breakdown['total']} ${breakdown['total'] == 1 ? 'activity' : 'activities'}',
                                    style: const TextStyle(
                                      color: Color(0xFF10B981),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  ...((breakdown['breakdown'] as List).map((
                                    activity,
                                  ) {
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 4),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            _getActivityIcon(activity['name']),
                                            style: const TextStyle(
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            activity['name'],
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(
                                                0.8,
                                              ),
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            '${activity['count']}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList()),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 10,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
