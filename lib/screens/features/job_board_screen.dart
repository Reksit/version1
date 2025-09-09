import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../providers/auth_provider.dart';
import '../../providers/toast_provider.dart';
import '../../services/api_service.dart';
import '../../widgets/common/glass_card.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';

class JobBoardScreen extends StatefulWidget {
  const JobBoardScreen({super.key});

  @override
  State<JobBoardScreen> createState() => _JobBoardScreenState();
}

class _JobBoardScreenState extends State<JobBoardScreen> {
  final ApiService _apiService = ApiService();
  List<Map<String, dynamic>> _jobs = [];
  bool _loading = true;
  bool _showCreateForm = false;
  
  // Form controllers
  final _titleController = TextEditingController();
  final _companyController = TextEditingController();
  final _locationController = TextEditingController();
  final _salaryController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _applicationUrlController = TextEditingController();
  final _contactEmailController = TextEditingController();
  
  String _selectedType = 'FULL_TIME';
  List<String> _requirements = [''];

  @override
  void initState() {
    super.initState();
    _loadJobs();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _companyController.dispose();
    _locationController.dispose();
    _salaryController.dispose();
    _descriptionController.dispose();
    _applicationUrlController.dispose();
    _contactEmailController.dispose();
    super.dispose();
  }

  Future<void> _loadJobs() async {
    try {
      final jobs = await _apiService.getJobs();
      setState(() {
        _jobs = jobs;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
      // Don't show error for no jobs available
      if (!e.toString().contains('404')) {
        Provider.of<ToastProvider>(context, listen: false)
            .showError('Failed to load jobs');
      }
      setState(() {
        _jobs = [];
      });
    }
  }

  Future<void> _postJob() async {
    if (_titleController.text.isEmpty ||
        _companyController.text.isEmpty ||
        _locationController.text.isEmpty ||
        _descriptionController.text.isEmpty ||
        _contactEmailController.text.isEmpty) {
      Provider.of<ToastProvider>(context, listen: false)
          .showError('Please fill all required fields');
      return;
    }

    try {
      final jobData = {
        'title': _titleController.text,
        'company': _companyController.text,
        'location': _locationController.text,
        'type': _selectedType,
        'salary': _salaryController.text.isEmpty ? null : _salaryController.text,
        'description': _descriptionController.text,
        'requirements': _requirements.where((req) => req.trim().isNotEmpty).toList(),
        'applicationUrl': _applicationUrlController.text.isEmpty ? null : _applicationUrlController.text,
        'contactEmail': _contactEmailController.text,
      };

      await _apiService.postJob(jobData);
      
      Provider.of<ToastProvider>(context, listen: false)
          .showSuccess('Job posted successfully!');
      
      _clearForm();
      setState(() {
        _showCreateForm = false;
      });
      
      _loadJobs(); // Refresh jobs list
    } catch (e) {
      Provider.of<ToastProvider>(context, listen: false)
          .showError('Failed to post job');
    }
  }

  void _clearForm() {
    _titleController.clear();
    _companyController.clear();
    _locationController.clear();
    _salaryController.clear();
    _descriptionController.clear();
    _applicationUrlController.clear();
    _contactEmailController.clear();
    _selectedType = 'FULL_TIME';
    _requirements = [''];
  }

  void _addRequirement() {
    setState(() {
      _requirements.add('');
    });
  }

  void _removeRequirement(int index) {
    if (_requirements.length > 1) {
      setState(() {
        _requirements.removeAt(index);
      });
    }
  }

  void _updateRequirement(int index, String value) {
    setState(() {
      _requirements[index] = value;
    });
  }

  Color _getJobTypeColor(String type) {
    switch (type) {
      case 'FULL_TIME':
        return const Color(0xFF10B981);
      case 'PART_TIME':
        return const Color(0xFFF59E0B);
      case 'INTERNSHIP':
        return const Color(0xFF3B82F6);
      case 'CONTRACT':
        return const Color(0xFFA855F7);
      default:
        return const Color(0xFF6B7280);
    }
  }

  String _getJobTypeLabel(String type) {
    switch (type) {
      case 'FULL_TIME':
        return 'Full-time';
      case 'PART_TIME':
        return 'Part-time';
      case 'INTERNSHIP':
        return 'Internship';
      case 'CONTRACT':
        return 'Contract';
      default:
        return type;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;
    final isAlumni = user?.role == 'ALUMNI';

    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Header
          GlassCard(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.work,
                    color: Color(0xFFF59E0B),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Job Opportunities',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Discover career opportunities',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isAlumni)
                  CustomButton(
                    text: 'Post Job',
                    onPressed: () {
                      setState(() {
                        _showCreateForm = true;
                      });
                    },
                    icon: Icons.add,
                  ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          
          // Create Job Form
          if (_showCreateForm && isAlumni)
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Post New Job',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _showCreateForm = false;
                          });
                          _clearForm();
                        },
                        icon: const Icon(Icons.close, color: Colors.white),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  CustomTextField(
                    label: 'Job Title',
                    hint: 'e.g. Senior Software Engineer',
                    controller: _titleController,
                  ),
                  
                  const SizedBox(height: 16),
                  
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Company',
                          hint: 'Company name',
                          controller: _companyController,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          label: 'Location',
                          hint: 'e.g. Bangalore, India',
                          controller: _locationController,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Job Type',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white.withOpacity(0.3)),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _selectedType,
                                  isExpanded: true,
                                  dropdownColor: const Color(0xFF1E293B),
                                  style: const TextStyle(color: Colors.white),
                                  items: [
                                    'FULL_TIME',
                                    'PART_TIME',
                                    'INTERNSHIP',
                                    'CONTRACT'
                                  ].map((type) {
                                    return DropdownMenuItem(
                                      value: type,
                                      child: Text(_getJobTypeLabel(type)),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedType = value ?? 'FULL_TIME';
                                    });
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          label: 'Salary (Optional)',
                          hint: 'e.g. ₹15-25 LPA',
                          controller: _salaryController,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  CustomTextField(
                    label: 'Job Description',
                    hint: 'Describe the role and responsibilities...',
                    controller: _descriptionController,
                    maxLines: 4,
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Requirements
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Requirements',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          TextButton(
                            onPressed: _addRequirement,
                            child: const Text(
                              '+ Add Requirement',
                              style: TextStyle(color: Color(0xFF3B82F6)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ..._requirements.asMap().entries.map((entry) {
                        final index = entry.key;
                        final requirement = entry.value;
                        
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  onChanged: (value) => _updateRequirement(index, value),
                                  style: const TextStyle(color: Colors.white),
                                  decoration: InputDecoration(
                                    hintText: 'e.g. 3+ years experience in React',
                                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                                    filled: true,
                                    fillColor: Colors.white.withOpacity(0.1),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                                    ),
                                  ),
                                ),
                              ),
                              if (_requirements.length > 1)
                                IconButton(
                                  onPressed: () => _removeRequirement(index),
                                  icon: const Icon(Icons.remove_circle, color: Colors.red),
                                ),
                            ],
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Application URL (Optional)',
                          hint: 'https://company.com/careers/job-id',
                          controller: _applicationUrlController,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          label: 'Contact Email',
                          hint: 'hr@company.com',
                          controller: _contactEmailController,
                          keyboardType: TextInputType.emailAddress,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: 'Post Job',
                          onPressed: _postJob,
                          fullWidth: true,
                          icon: Icons.publish,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomButton(
                          text: 'Cancel',
                          onPressed: () {
                            setState(() {
                              _showCreateForm = false;
                            });
                            _clearForm();
                          },
                          fullWidth: true,
                          variant: ButtonVariant.secondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          const SizedBox(height: 24),
        
          // Jobs List
          if (_jobs.isEmpty)
            GlassCard(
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
                      Icons.work,
                      color: Color(0xFFF59E0B),
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No Jobs Available',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isAlumni 
                        ? 'Be the first to share an opportunity!'
                        : 'No job opportunities posted yet',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            )
          else
            ...(_jobs.map((job) {
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                child: GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Job Header
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  _getJobTypeColor(job['type']),
                                  _getJobTypeColor(job['type']).withOpacity(0.8),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.work,
                              color: Colors.white,
                              size: 20,
                            ),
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
                                        job['title'],
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _getJobTypeColor(job['type']).withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: _getJobTypeColor(job['type']).withOpacity(0.3),
                                        ),
                                      ),
                                      child: Text(
                                        _getJobTypeLabel(job['type']),
                                        style: TextStyle(
                                          color: _getJobTypeColor(job['type']),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  job['company'],
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Job Details
                      Row(
                        children: [
                          Expanded(
                            child: _buildJobDetail(Icons.location_on, job['location']),
                          ),
                          Expanded(
                            child: _buildJobDetail(Icons.calendar_today, 
                                DateTime.parse(job['postedAt']).toLocal().toString().split(' ')[0]),
                          ),
                          if (job['salary'] != null)
                            Expanded(
                              child: _buildJobDetail(Icons.attach_money, job['salary']),
                            ),
                        ],
                      ),
                      
                      const SizedBox(height: 12),
                      
                      Row(
                        children: [
                          Icon(
                            Icons.person,
                            color: Colors.white.withOpacity(0.6),
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Posted by ${job['postedByName']}',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Description
                      Text(
                        job['description'],
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                          height: 1.4,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      
                      // Requirements Preview
                      if (job['requirements'] != null && (job['requirements'] as List).isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: (job['requirements'] as List).take(3).map((req) {
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.2),
                                ),
                              ),
                              child: Text(
                                req,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 10,
                                ),
                              ),
                            );
                          }).toList()
                            ..addAll((job['requirements'] as List).length > 3
                                ? [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        '+${(job['requirements'] as List).length - 3} more',
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.6),
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                  ]
                                : []),
                        ),
                      ],
                      
                      const SizedBox(height: 16),
                      
                      // Action Buttons
                      Row(
                        children: [
                          if (job['applicationUrl'] != null)
                            Expanded(
                              child: CustomButton(
                                text: 'Apply Now',
                                onPressed: () => _launchUrl(job['applicationUrl']),
                                icon: Icons.open_in_new,
                              ),
                            )
                          else
                            Expanded(
                              child: CustomButton(
                                text: 'Apply Now',
                                onPressed: () => _launchEmail(
                                  job['contactEmail'] ?? job['postedByEmail'],
                                  job['title'],
                                  job['company'],
                                ),
                                icon: Icons.email,
                              ),
                            ),
                          const SizedBox(width: 12),
                          CustomButton(
                            text: 'Details',
                            onPressed: () => _showJobDetails(job),
                            variant: ButtonVariant.secondary,
                            icon: Icons.info,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }).toList()),
        ],
      ),
    );
  }

  Widget _buildJobDetail(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          color: Colors.white.withOpacity(0.6),
          size: 16,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 12,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  void _showJobDetails(Map<String, dynamic> job) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF1E293B).withOpacity(0.95),
              const Color(0xFF0F172A).withOpacity(0.95),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            
            // Header
            Container(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job['title'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          job['company'],
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getJobTypeColor(job['type']).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _getJobTypeColor(job['type']).withOpacity(0.3),
                                ),
                              ),
                              child: Text(
                                _getJobTypeLabel(job['type']),
                                style: TextStyle(
                                  color: _getJobTypeColor(job['type']),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Job Info
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Job Information',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildDetailRow(Icons.location_on, 'Location', job['location']),
                          if (job['salary'] != null)
                            _buildDetailRow(Icons.attach_money, 'Salary', job['salary']),
                          _buildDetailRow(Icons.person, 'Posted by', job['postedByName']),
                          _buildDetailRow(Icons.calendar_today, 'Posted on', 
                              DateTime.parse(job['postedAt']).toLocal().toString().split(' ')[0]),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Description
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Job Description',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            job['description'],
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 16,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Requirements
                    if (job['requirements'] != null && (job['requirements'] as List).isNotEmpty) ...[
                      const SizedBox(height: 16),
                      GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Requirements',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ...(job['requirements'] as List).map((req) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      margin: const EdgeInsets.only(top: 6),
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF3B82F6),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        req,
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.8),
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ],
                        ),
                      ),
                    ],
                    
                    const SizedBox(height: 24),
                    
                    // Action Buttons
                    Column(
                      children: [
                        if (job['applicationUrl'] != null)
                          CustomButton(
                            text: 'Apply on Company Website',
                            onPressed: () => _launchUrl(job['applicationUrl']),
                            fullWidth: true,
                            icon: Icons.open_in_new,
                          )
                        else
                          CustomButton(
                            text: 'Apply via Email',
                            onPressed: () => _launchEmail(
                              job['contactEmail'] ?? job['postedByEmail'],
                              job['title'],
                              job['company'],
                            ),
                            fullWidth: true,
                            icon: Icons.email,
                          ),
                        const SizedBox(height: 12),
                        CustomButton(
                          text: 'Contact Recruiter',
                          onPressed: () => _launchEmail(
                            job['contactEmail'] ?? job['postedByEmail'],
                            'Inquiry about ${job['title']}',
                            job['company'],
                          ),
                          fullWidth: true,
                          variant: ButtonVariant.secondary,
                          icon: Icons.contact_mail,
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(
            icon,
            color: Colors.white.withOpacity(0.6),
            size: 20,
          ),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _launchEmail(String email, String jobTitle, String company) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      query: 'subject=Application for $jobTitle at $company&body=Dear Hiring Manager,%0D%0A%0D%0AI am interested in applying for the $jobTitle position at $company.%0D%0A%0D%0APlease find my resume attached.%0D%0A%0D%0AThank you for your consideration.%0D%0A%0D%0ABest regards',
    );
    
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    }
  }
}