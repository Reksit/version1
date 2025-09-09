import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

import '../../providers/toast_provider.dart';
import '../../services/api_service.dart';
import '../../widgets/common/glass_card.dart';
import '../../widgets/common/custom_button.dart';

class ResumeManagerScreen extends StatefulWidget {
  const ResumeManagerScreen({super.key});

  @override
  State<ResumeManagerScreen> createState() => _ResumeManagerScreenState();
}

class _ResumeManagerScreenState extends State<ResumeManagerScreen> {
  final ApiService _apiService = ApiService();

  List<Map<String, dynamic>> _resumes = [];
  Map<String, dynamic>? _currentResume;
  bool _loading = true;
  bool _uploading = false;
  String? _renamingResumeId;
  String _newFileName = '';
  String _activeTab = 'manage';
  Map<String, dynamic>? _selectedResumeForATS;
  bool _atsAnalyzing = false;
  bool _showATSResults = false;

  @override
  void initState() {
    super.initState();
    _loadResumes();
    _loadCurrentResume();
  }

  Future<void> _loadResumes() async {
    try {
      final resumes = await _apiService.getMyResumes();
      setState(() {
        _resumes = resumes;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
      Provider.of<ToastProvider>(
        context,
        listen: false,
      ).showError('Failed to load resumes');
    }
  }

  Future<void> _loadCurrentResume() async {
    try {
      final currentResume = await _apiService.getCurrentResume();
      setState(() {
        _currentResume = currentResume;
      });
    } catch (e) {
      // No current resume is fine
    }
  }

  Future<void> _uploadResume() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx'],
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _uploading = true;
        });

        File file = File(result.files.single.path!);

        // Check file size (10MB limit)
        if (await file.length() > 10 * 1024 * 1024) {
          Provider.of<ToastProvider>(
            context,
            listen: false,
          ).showError('File size must be less than 10MB');
          return;
        }

        await _apiService.uploadResume(file);

        Provider.of<ToastProvider>(
          context,
          listen: false,
        ).showSuccess('Resume uploaded successfully!');

        _loadResumes();
        _loadCurrentResume();

        // Log activity
        try {
          await _apiService.logActivity('RESUME_UPLOAD', 'Uploaded new resume');
        } catch (activityError) {
          print('Failed to log resume upload activity: $activityError');
        }
      }
    } catch (e) {
      Provider.of<ToastProvider>(
        context,
        listen: false,
      ).showError('Failed to upload resume');
    } finally {
      setState(() {
        _uploading = false;
      });
    }
  }

  Future<void> _activateResume(String resumeId) async {
    try {
      await _apiService.activateResume(resumeId);
      Provider.of<ToastProvider>(
        context,
        listen: false,
      ).showSuccess('Resume activated successfully!');
      _loadResumes();
      _loadCurrentResume();
    } catch (e) {
      Provider.of<ToastProvider>(
        context,
        listen: false,
      ).showError('Failed to activate resume');
    }
  }

  Future<void> _deleteResume(String resumeId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Resume'),
        content: const Text('Are you sure you want to delete this resume?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _apiService.deleteResume(resumeId);
        Provider.of<ToastProvider>(
          context,
          listen: false,
        ).showSuccess('Resume deleted successfully!');
        _loadResumes();
        _loadCurrentResume();
      } catch (e) {
        Provider.of<ToastProvider>(
          context,
          listen: false,
        ).showError('Failed to delete resume');
      }
    }
  }

  Future<void> _renameResume(String resumeId, String newName) async {
    try {
      await _apiService.renameResume(resumeId, newName);
      Provider.of<ToastProvider>(
        context,
        listen: false,
      ).showSuccess('Resume renamed successfully!');
      setState(() {
        _renamingResumeId = null;
        _newFileName = '';
      });
      _loadResumes();
      _loadCurrentResume();
    } catch (e) {
      Provider.of<ToastProvider>(
        context,
        listen: false,
      ).showError('Failed to rename resume');
    }
  }

  Future<void> _analyzeResumeWithATS(Map<String, dynamic> resume) async {
    setState(() {
      _selectedResumeForATS = resume;
      _atsAnalyzing = true;
    });

    try {
      final updatedResume = await _apiService.analyzeResumeATS(resume['id']);
      setState(() {
        _selectedResumeForATS = updatedResume;
        _showATSResults = true;
      });

      Provider.of<ToastProvider>(
        context,
        listen: false,
      ).showSuccess('ATS analysis completed!');
      _loadResumes();
    } catch (e) {
      Provider.of<ToastProvider>(
        context,
        listen: false,
      ).showError('Failed to analyze resume');
    } finally {
      setState(() {
        _atsAnalyzing = false;
      });
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes == 0) return '0 Bytes';
    const k = 1024;
    final sizes = ['Bytes', 'KB', 'MB', 'GB'];
    final i = (bytes.bitLength - 1) ~/ 10;
    return '${(bytes / (1 << (i * 10))).toStringAsFixed(2)} ${sizes[i]}';
  }

  Color _getATSScoreColor(int score) {
    if (score >= 80) return const Color(0xFF10B981);
    if (score >= 60) return const Color(0xFFF59E0B);
    return const Color(0xFFEF4444);
  }

  Color _getATSScoreBg(int score) {
    if (score >= 80) return const Color(0xFF10B981).withOpacity(0.1);
    if (score >= 60) return const Color(0xFFF59E0B).withOpacity(0.1);
    return const Color(0xFFEF4444).withOpacity(0.1);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    return Column(
      children: [
        // Header with Tabs
        Container(
          padding: const EdgeInsets.all(16),
          child: GlassCard(
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.description,
                        color: Color(0xFFF59E0B),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Resume Manager',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Manage your resumes and get ATS analysis',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_activeTab == 'manage')
                      CustomButton(
                        text: 'Upload',
                        onPressed: _uploadResume,
                        loading: _uploading,
                        icon: Icons.upload,
                      ),
                  ],
                ),

                const SizedBox(height: 16),

                // Tab Navigation
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _activeTab = 'manage'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _activeTab == 'manage'
                                ? const Color(0xFFF59E0B).withOpacity(0.2)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _activeTab == 'manage'
                                  ? const Color(0xFFF59E0B)
                                  : Colors.white.withOpacity(0.2),
                            ),
                          ),
                          child: const Text(
                            'Manage Resumes',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _activeTab = 'ats'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _activeTab == 'ats'
                                ? const Color(0xFF3B82F6).withOpacity(0.2)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _activeTab == 'ats'
                                  ? const Color(0xFF3B82F6)
                                  : Colors.white.withOpacity(0.2),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.psychology,
                                color: Colors.white,
                                size: 16,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'ATS Checker',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // Content
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            child: _activeTab == 'manage' ? _buildManageTab() : _buildATSTab(),
          ),
        ),
      ],
    );
  }

  Widget _buildManageTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Current Resume
          if (_currentResume != null) ...[
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Active Resume',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFF10B981).withOpacity(0.3),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star,
                              color: Color(0xFF10B981),
                              size: 16,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Active',
                              style: TextStyle(
                                color: Color(0xFF10B981),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_currentResume!['atsScore'] != null)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getATSScoreBg(_currentResume!['atsScore']),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _getATSScoreColor(
                                _currentResume!['atsScore'],
                              ).withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            'ATS: ${_currentResume!['atsScore']}%',
                            style: TextStyle(
                              color: _getATSScoreColor(
                                _currentResume!['atsScore'],
                              ),
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      const Icon(
                        Icons.description,
                        color: Color(0xFFF59E0B),
                        size: 32,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _currentResume!['fileName'] ?? 'Unknown File',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Uploaded ${DateTime.parse(_currentResume!['uploadedAt']).toLocal().toString().split(' ')[0]}',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 12,
                              ),
                            ),
                            if (_currentResume!['fileSize'] != null)
                              Text(
                                _formatFileSize(_currentResume!['fileSize']),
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
                ],
              ),
            ),

            const SizedBox(height: 16),
          ],

          // All Resumes
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'All Resumes (${_resumes.length})',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                if (_resumes.isEmpty)
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF59E0B).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.description,
                            color: Color(0xFFF59E0B),
                            size: 40,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No Resumes Uploaded',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Upload your first resume to get started!',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    children: _resumes.map((resume) {
                      final isActive = resume['isActive'] ?? false;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isActive
                              ? const Color(0xFF10B981).withOpacity(0.1)
                              : Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isActive
                                ? const Color(0xFF10B981).withOpacity(0.3)
                                : Colors.white.withOpacity(0.2),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.description,
                              color: Color(0xFFF59E0B),
                              size: 24,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (_renamingResumeId == resume['id'])
                                    Row(
                                      children: [
                                        Expanded(
                                          child: TextField(
                                            controller: TextEditingController(
                                              text: _newFileName,
                                            ),
                                            onChanged: (value) =>
                                                _newFileName = value,
                                            style: const TextStyle(
                                              color: Colors.white,
                                            ),
                                            decoration: InputDecoration(
                                              hintText: 'Enter new name',
                                              hintStyle: TextStyle(
                                                color: Colors.white.withOpacity(
                                                  0.6,
                                                ),
                                              ),
                                              filled: true,
                                              fillColor: Colors.white
                                                  .withOpacity(0.1),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                borderSide: BorderSide(
                                                  color: Colors.white
                                                      .withOpacity(0.3),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        IconButton(
                                          onPressed: () => _renameResume(
                                            resume['id'],
                                            _newFileName,
                                          ),
                                          icon: const Icon(
                                            Icons.check,
                                            color: Color(0xFF10B981),
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () => setState(() {
                                            _renamingResumeId = null;
                                            _newFileName = '';
                                          }),
                                          icon: const Icon(
                                            Icons.close,
                                            color: Color(0xFFEF4444),
                                          ),
                                        ),
                                      ],
                                    )
                                  else
                                    Text(
                                      resume['fileName'] ?? 'Unknown File',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),

                                  const SizedBox(height: 4),

                                  Flexible(
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            'Uploaded ${DateTime.parse(resume['uploadedAt']).toLocal().toString().split(' ')[0]}',
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(
                                                0.7,
                                              ),
                                              fontSize: 12,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        if (resume['fileSize'] != null) ...[
                                          Text(
                                            ' • ${_formatFileSize(resume['fileSize'])}',
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(
                                                0.7,
                                              ),
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Status and Actions
                            Column(
                              children: [
                                if (isActive)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFF10B981,
                                      ).withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: const Color(
                                          0xFF10B981,
                                        ).withOpacity(0.3),
                                      ),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.star,
                                          color: Color(0xFF10B981),
                                          size: 12,
                                        ),
                                        SizedBox(width: 4),
                                        Text(
                                          'Active',
                                          style: TextStyle(
                                            color: Color(0xFF10B981),
                                            fontSize: 10,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                if (resume['atsScore'] != null)
                                  Container(
                                    margin: const EdgeInsets.only(top: 4),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getATSScoreBg(resume['atsScore']),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: _getATSScoreColor(
                                          resume['atsScore'],
                                        ).withOpacity(0.3),
                                      ),
                                    ),
                                    child: Text(
                                      'ATS: ${resume['atsScore']}%',
                                      style: TextStyle(
                                        color: _getATSScoreColor(
                                          resume['atsScore'],
                                        ),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),

                                const SizedBox(height: 8),

                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (!isActive)
                                      IconButton(
                                        onPressed: () =>
                                            _activateResume(resume['id']),
                                        icon: const Icon(
                                          Icons.star_border,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                        tooltip: 'Set as Active',
                                      ),
                                    IconButton(
                                      onPressed: () => setState(() {
                                        _renamingResumeId = resume['id'];
                                        _newFileName = resume['fileName'] ?? '';
                                      }),
                                      icon: const Icon(
                                        Icons.edit,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                      tooltip: 'Rename',
                                    ),
                                    IconButton(
                                      onPressed: () =>
                                          _deleteResume(resume['id']),
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Color(0xFFEF4444),
                                        size: 20,
                                      ),
                                      tooltip: 'Delete',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildATSTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // ATS Header
          GlassCard(
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3B82F6).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.psychology,
                        color: Color(0xFF3B82F6),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AI-Powered ATS Score Checker',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Get detailed feedback on your resume\'s ATS compatibility',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Features
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            color: Color(0xFF3B82F6),
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Comprehensive Analysis',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.psychology,
                            color: Color(0xFF3B82F6),
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'AI Recommendations',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Resume Selection for ATS
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Select Resume for ATS Analysis',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                if (_resumes.isEmpty)
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: const Color(0xFF3B82F6).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.description,
                            color: Color(0xFF3B82F6),
                            size: 40,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No Resumes Available',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Upload a resume first to analyze its ATS score.',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    children: _resumes.map((resume) {
                      final isSelected =
                          _selectedResumeForATS?['id'] == resume['id'];

                      return GestureDetector(
                        onTap: () =>
                            setState(() => _selectedResumeForATS = resume),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF3B82F6).withOpacity(0.2)
                                : Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFF3B82F6)
                                  : Colors.white.withOpacity(0.2),
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.description,
                                color: Color(0xFFF59E0B),
                                size: 24,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            resume['fileName'] ??
                                                'Unknown File',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        if (resume['isActive'] == true)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(
                                                0xFF10B981,
                                              ).withOpacity(0.2),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: const Color(
                                                  0xFF10B981,
                                                ).withOpacity(0.3),
                                              ),
                                            ),
                                            child: const Text(
                                              'Active',
                                              style: TextStyle(
                                                color: Color(0xFF10B981),
                                                fontSize: 10,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),

                                    const SizedBox(height: 4),

                                    Row(
                                      children: [
                                        Text(
                                          DateTime.parse(
                                            resume['uploadedAt'],
                                          ).toLocal().toString().split(' ')[0],
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(
                                              0.7,
                                            ),
                                            fontSize: 12,
                                          ),
                                        ),
                                        if (resume['atsScore'] != null) ...[
                                          const SizedBox(width: 16),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: _getATSScoreBg(
                                                resume['atsScore'],
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: _getATSScoreColor(
                                                  resume['atsScore'],
                                                ).withOpacity(0.3),
                                              ),
                                            ),
                                            child: Text(
                                              'ATS: ${resume['atsScore']}%',
                                              style: TextStyle(
                                                color: _getATSScoreColor(
                                                  resume['atsScore'],
                                                ),
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                if (_selectedResumeForATS != null) ...[
                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: _atsAnalyzing
                              ? 'Analyzing...'
                              : 'Analyze with AI',
                          onPressed: _atsAnalyzing
                              ? null
                              : () => _analyzeResumeWithATS(
                                  _selectedResumeForATS!,
                                ),
                          loading: _atsAnalyzing,
                          icon: Icons.psychology,
                        ),
                      ),

                      if (_selectedResumeForATS!['atsAnalysis'] != null) ...[
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomButton(
                            text: 'View Results',
                            onPressed: () =>
                                setState(() => _showATSResults = true),
                            variant: ButtonVariant.secondary,
                            icon: Icons.visibility,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
