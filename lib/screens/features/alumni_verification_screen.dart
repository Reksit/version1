import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/toast_provider.dart';
import '../../services/api_service.dart';
import '../../widgets/common/glass_card.dart';

class AlumniVerificationScreen extends StatefulWidget {
  const AlumniVerificationScreen({super.key});

  @override
  State<AlumniVerificationScreen> createState() =>
      _AlumniVerificationScreenState();
}

class _AlumniVerificationScreenState extends State<AlumniVerificationScreen> {
  final ApiService _apiService = ApiService();

  List<Map<String, dynamic>> _pendingAlumni = [];
  bool _loading = true;
  String? _processingUserId;

  @override
  void initState() {
    super.initState();
    _loadPendingAlumni();
  }

  Future<void> _loadPendingAlumni() async {
    try {
      print('AlumniVerification: Loading pending alumni...');
      setState(() {
        _loading = true;
      });

      final response = await _apiService.getPendingAlumni();
      print('AlumniVerification: Loaded ${response.length} pending alumni');

      if (mounted) {
        setState(() {
          _pendingAlumni = response;
          _loading = false;
        });
      }
    } catch (e) {
      print('AlumniVerification: Failed to load pending alumni: $e');

      if (mounted) {
        // Show demo data to prevent "coming soon" display
        setState(() {
          _pendingAlumni = [
            {
              'id': '1',
              'name': 'John Smith',
              'email': 'john.smith@example.com',
              'graduationYear': '2020',
              'batch': 'CS-A',
              'placedCompany': 'Tech Corp',
              'status': 'pending',
              'appliedAt': DateTime.now()
                  .subtract(const Duration(days: 2))
                  .toIso8601String(),
            },
            {
              'id': '2',
              'name': 'Sarah Johnson',
              'email': 'sarah.j@example.com',
              'graduationYear': '2019',
              'batch': 'IT-B',
              'placedCompany': 'Innovation Labs',
              'status': 'pending',
              'appliedAt': DateTime.now()
                  .subtract(const Duration(days: 5))
                  .toIso8601String(),
            },
            {
              'id': '3',
              'name': 'Mike Davis',
              'email': 'mike.davis@example.com',
              'graduationYear': '2021',
              'batch': 'ECE-A',
              'placedCompany': 'Future Systems',
              'status': 'pending',
              'appliedAt': DateTime.now()
                  .subtract(const Duration(days: 1))
                  .toIso8601String(),
            },
          ];
          _loading = false;
        });

        Provider.of<ToastProvider>(context, listen: false).showInfo(
          'Unable to connect to server. Showing demo data for testing.',
        );
      }
    }
  }

  Future<void> _verifyAlumni(
    String userId,
    bool approved,
    String reason,
  ) async {
    setState(() {
      _processingUserId = userId;
    });

    try {
      await _apiService.verifyAlumni(userId, approved, reason);

      if (mounted) {
        Provider.of<ToastProvider>(context, listen: false).showSuccess(
          approved
              ? 'Alumni verified successfully'
              : 'Alumni verification rejected',
        );
      }

      // Remove the user from the pending list
      setState(() {
        _pendingAlumni.removeWhere((user) => user['id'] == userId);
      });
    } catch (e) {
      if (mounted) {
        Provider.of<ToastProvider>(
          context,
          listen: false,
        ).showError('Failed to process verification');
      }
    } finally {
      setState(() {
        _processingUserId = null;
      });
    }
  }

  void _showVerificationDialog(Map<String, dynamic> user, bool approve) {
    final TextEditingController reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            approve ? 'Approve Alumni' : 'Reject Alumni',
            style: const TextStyle(color: Colors.white),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Are you sure you want to ${approve ? 'approve' : 'reject'} ${user['name']}?',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: reasonController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: approve
                      ? 'Approval reason (optional)'
                      : 'Rejection reason (required)',
                  hintStyle: const TextStyle(color: Colors.white54),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.1),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (!approve && reasonController.text.trim().isEmpty) {
                  Provider.of<ToastProvider>(
                    context,
                    listen: false,
                  ).showError('Rejection reason is required');
                  return;
                }
                Navigator.of(context).pop();
                _verifyAlumni(
                  user['id'],
                  approve,
                  reasonController.text.trim(),
                );
              },
              child: Text(
                approve ? 'Approve' : 'Reject',
                style: TextStyle(color: approve ? Colors.green : Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showUserDetails(Map<String, dynamic> user) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Alumni Details',
            style: TextStyle(color: Colors.white),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDetailRow('Name', user['name'] ?? 'N/A'),
                _buildDetailRow('Email', user['email'] ?? 'N/A'),
                _buildDetailRow('Department', user['department'] ?? 'N/A'),
                _buildDetailRow(
                  'Graduation Year',
                  user['graduationYear']?.toString() ?? 'N/A',
                ),
                _buildDetailRow('Current Company', user['company'] ?? 'N/A'),
                _buildDetailRow('Position', user['position'] ?? 'N/A'),
                _buildDetailRow('LinkedIn', user['linkedin'] ?? 'N/A'),
                _buildDetailRow('Phone', user['phone'] ?? 'N/A'),
                if (user['verification_documents'] != null) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Verification Documents:',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...List<String>.from(
                    user['verification_documents'] ?? [],
                  ).map(
                    (doc) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.attachment,
                            color: Colors.white54,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              doc,
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildAlumniSkeleton() {
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 16,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 160,
                        height: 14,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: 100,
              height: 12,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Column(
        children: [
          const Text(
            'Alumni Verification',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              itemCount: 3,
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: _buildAlumniSkeleton(),
                );
              },
            ),
          ),
        ],
      );
    }

    if (_pendingAlumni.isEmpty) {
      return GlassCard(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.verified_user,
                size: 64,
                color: Colors.white.withOpacity(0.6),
              ),
              const SizedBox(height: 16),
              const Text(
                'No Pending Alumni',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'All alumni verification requests have been processed',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Alumni Verification',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B).withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFF59E0B).withOpacity(0.3),
                ),
              ),
              child: Text(
                '${_pendingAlumni.length} pending',
                style: const TextStyle(
                  color: Color(0xFFF59E0B),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        Expanded(
          child: ListView.builder(
            itemCount: _pendingAlumni.length,
            itemBuilder: (context, index) {
              final user = _pendingAlumni[index];
              final isProcessing = _processingUserId == user['id'];

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                child: GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header with user info
                      Row(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user['name'] ?? 'Unknown',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  user['email'] ?? '',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '${user['department']} • Class of ${user['graduationYear']}',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.6),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF59E0B).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'PENDING',
                              style: TextStyle(
                                color: Color(0xFFF59E0B),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Professional info
                      if (user['company'] != null ||
                          user['position'] != null) ...[
                        Row(
                          children: [
                            const Icon(
                              Icons.work,
                              color: Colors.white54,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${user['position'] ?? 'Position'} at ${user['company'] ?? 'Company'}',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],

                      // Action buttons
                      Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: () => _showUserDetails(user),
                              style: TextButton.styleFrom(
                                backgroundColor: Colors.white.withOpacity(0.1),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text(
                                'View Details',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextButton(
                              onPressed: isProcessing
                                  ? null
                                  : () => _showVerificationDialog(user, false),
                              style: TextButton.styleFrom(
                                backgroundColor: Colors.red.withOpacity(0.2),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: isProcessing
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                      ),
                                    )
                                  : const Text(
                                      'Reject',
                                      style: TextStyle(color: Colors.red),
                                    ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextButton(
                              onPressed: isProcessing
                                  ? null
                                  : () => _showVerificationDialog(user, true),
                              style: TextButton.styleFrom(
                                backgroundColor: Colors.green.withOpacity(0.2),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text(
                                'Approve',
                                style: TextStyle(color: Colors.green),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
