import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/toast_provider.dart';
import '../../services/api_service.dart';
import '../../widgets/common/glass_card.dart';

class AttendanceManagementScreen extends StatefulWidget {
  const AttendanceManagementScreen({super.key});

  @override
  State<AttendanceManagementScreen> createState() =>
      _AttendanceManagementScreenState();
}

class _AttendanceManagementScreenState
    extends State<AttendanceManagementScreen> {
  final ApiService _apiService = ApiService();

  List<Map<String, dynamic>> _students = [];
  List<Map<String, dynamic>> _attendanceRecords = [];
  bool _loading = true;
  String _selectedClass = 'All';
  String _selectedDate = '';

  final Map<String, bool> _attendanceStatus = {};

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now().toString().split(' ')[0]; // Today's date
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
    });

    try {
      // Load students and attendance records
      final studentsResponse = await _apiService.getStudentsForAttendance(
        'Computer Science',
        _selectedClass,
      );
      final recordsResponse = await _apiService.getAttendanceRecords(
        _selectedClass == 'All' ? null : _selectedClass,
      );

      setState(() {
        _students = studentsResponse;
        _attendanceRecords = recordsResponse;
        _loading = false;
      });

      // Initialize attendance status
      for (var student in _students) {
        _attendanceStatus[student['id']] = false;
      }
    } catch (e) {
      setState(() {
        _loading = false;
      });
      if (mounted) {
        Provider.of<ToastProvider>(
          context,
          listen: false,
        ).showError('Failed to load attendance data');
      }
    }
  }

  Future<void> _submitAttendance() async {
    try {
      final attendanceData = {
        'className': _selectedClass,
        'date': _selectedDate,
        'attendance': _attendanceStatus.entries
            .map((entry) => {'studentId': entry.key, 'present': entry.value})
            .toList(),
      };

      await _apiService.submitAttendance(attendanceData);

      if (mounted) {
        Provider.of<ToastProvider>(
          context,
          listen: false,
        ).showSuccess('Attendance submitted successfully');

        // Reload records
        _loadData();
      }
    } catch (e) {
      if (mounted) {
        Provider.of<ToastProvider>(
          context,
          listen: false,
        ).showError('Failed to submit attendance');
      }
    }
  }

  Widget _buildAttendanceRecord(Map<String, dynamic> record) {
    final date = record['date'] ?? '';
    final attendanceList = List<Map<String, dynamic>>.from(
      record['attendance'] ?? [],
    );
    final presentCount = attendanceList
        .where((a) => a['present'] == true)
        .length;
    final totalCount = attendanceList.length;
    final percentage = totalCount > 0
        ? (presentCount / totalCount * 100).round()
        : 0;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Date: $date',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: percentage >= 75
                      ? const Color(0xFF10B981).withOpacity(0.2)
                      : percentage >= 50
                      ? const Color(0xFFF59E0B).withOpacity(0.2)
                      : const Color(0xFFEF4444).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$percentage%',
                  style: TextStyle(
                    color: percentage >= 75
                        ? const Color(0xFF10B981)
                        : percentage >= 50
                        ? const Color(0xFFF59E0B)
                        : const Color(0xFFEF4444),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Present: $presentCount/$totalCount students',
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 14,
            ),
          ),
          if (record['className'] != null) ...[
            const SizedBox(height: 4),
            Text(
              'Class: ${record['className']}',
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          // Header
          const Text(
            'Attendance Management',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),

          // Tab Bar
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const TabBar(
              indicator: BoxDecoration(
                color: Color(0xFF10B981),
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white60,
              tabs: [
                Tab(text: 'Take Attendance'),
                Tab(text: 'View Records'),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Tab Views
          Expanded(
            child: TabBarView(
              children: [
                // Take Attendance Tab
                Column(
                  children: [
                    // Controls
                    GlassCard(
                      child: Column(
                        children: [
                          // Date picker
                          Row(
                            children: [
                              const Icon(
                                Icons.calendar_today,
                                color: Colors.white70,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Date: $_selectedDate',
                                style: const TextStyle(color: Colors.white),
                              ),
                              const Spacer(),
                              TextButton(
                                onPressed: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.parse(_selectedDate),
                                    firstDate: DateTime.now().subtract(
                                      const Duration(days: 30),
                                    ),
                                    lastDate: DateTime.now(),
                                  );
                                  if (date != null) {
                                    setState(() {
                                      _selectedDate = date.toString().split(
                                        ' ',
                                      )[0];
                                    });
                                  }
                                },
                                child: const Text('Change Date'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Class filter
                          Row(
                            children: [
                              const Icon(Icons.class_, color: Colors.white70),
                              const SizedBox(width: 12),
                              const Text(
                                'Class:',
                                style: TextStyle(color: Colors.white),
                              ),
                              const SizedBox(width: 12),
                              DropdownButton<String>(
                                value: _selectedClass,
                                style: const TextStyle(color: Colors.white),
                                dropdownColor: Colors.grey[800],
                                items:
                                    [
                                      'All',
                                      'CS101',
                                      'CS102',
                                      'CS201',
                                      'CS202',
                                    ].map((String value) {
                                      return DropdownMenuItem<String>(
                                        value: value,
                                        child: Text(value),
                                      );
                                    }).toList(),
                                onChanged: (String? newValue) {
                                  if (newValue != null) {
                                    setState(() {
                                      _selectedClass = newValue;
                                    });
                                    _loadData();
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Students list
                    Expanded(
                      child: _students.isEmpty
                          ? GlassCard(
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.people_outline,
                                      size: 64,
                                      color: Colors.white.withOpacity(0.6),
                                    ),
                                    const SizedBox(height: 16),
                                    const Text(
                                      'No Students Found',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      'No students available for the selected class',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.7),
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : Column(
                              children: [
                                // Header with select all
                                GlassCard(
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '${_students.length} Students',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          TextButton(
                                            onPressed: () {
                                              setState(() {
                                                for (var student in _students) {
                                                  _attendanceStatus[student['id']] =
                                                      true;
                                                }
                                              });
                                            },
                                            child: const Text('Select All'),
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              setState(() {
                                                for (var student in _students) {
                                                  _attendanceStatus[student['id']] =
                                                      false;
                                                }
                                              });
                                            },
                                            child: const Text('Clear All'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),

                                // Students attendance list
                                Expanded(
                                  child: ListView.builder(
                                    itemCount: _students.length,
                                    itemBuilder: (context, index) {
                                      final student = _students[index];
                                      final studentId = student['id'];
                                      final isPresent =
                                          _attendanceStatus[studentId] ?? false;

                                      return Container(
                                        margin: const EdgeInsets.only(
                                          bottom: 8,
                                        ),
                                        child: GlassCard(
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 40,
                                                height: 40,
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    colors: isPresent
                                                        ? [
                                                            const Color(
                                                              0xFF10B981,
                                                            ),
                                                            const Color(
                                                              0xFF3B82F6,
                                                            ),
                                                          ]
                                                        : [
                                                            const Color(
                                                              0xFF6B7280,
                                                            ),
                                                            const Color(
                                                              0xFF4B5563,
                                                            ),
                                                          ],
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                                child: const Icon(
                                                  Icons.person,
                                                  color: Colors.white,
                                                  size: 20,
                                                ),
                                              ),
                                              const SizedBox(width: 16),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      student['name'] ??
                                                          'Unknown',
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                    Text(
                                                      student['studentId'] ??
                                                          student['email'] ??
                                                          '',
                                                      style: TextStyle(
                                                        color: Colors.white
                                                            .withOpacity(0.7),
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Switch(
                                                value: isPresent,
                                                onChanged: (bool value) {
                                                  setState(() {
                                                    _attendanceStatus[studentId] =
                                                        value;
                                                  });
                                                },
                                                activeColor: const Color(
                                                  0xFF10B981,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                    ),

                    // Submit button
                    if (_students.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _submitAttendance,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Submit Attendance',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),

                // View Records Tab
                Column(
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Attendance Records',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF3B82F6).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${_attendanceRecords.length} records',
                            style: const TextStyle(
                              color: Color(0xFF3B82F6),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Records list
                    Expanded(
                      child: _attendanceRecords.isEmpty
                          ? GlassCard(
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.assignment_outlined,
                                      size: 64,
                                      color: Colors.white.withOpacity(0.6),
                                    ),
                                    const SizedBox(height: 16),
                                    const Text(
                                      'No Records Found',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      'No attendance records available',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.7),
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : ListView.builder(
                              itemCount: _attendanceRecords.length,
                              itemBuilder: (context, index) {
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  child: _buildAttendanceRecord(
                                    _attendanceRecords[index],
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
