import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../widgets/common/glass_card.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/loading_widget.dart';

class ProfileManagementScreen extends ConsumerStatefulWidget {
  const ProfileManagementScreen({super.key});

  @override
  ConsumerState<ProfileManagementScreen> createState() => _ProfileManagementScreenState();
}

class _ProfileManagementScreenState extends ConsumerState<ProfileManagementScreen> {
  final ApiService _apiService = ApiService();
  final _formKey = GlobalKey<FormState>();
  
  // Controllers for different roles
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _bioController = TextEditingController();
  final _locationController = TextEditingController();
  
  // Student specific
  final _rollNumberController = TextEditingController();
  final _cgpaController = TextEditingController();
  
  // Professor specific
  final _employeeIdController = TextEditingController();
  final _designationController = TextEditingController();
  final _experienceController = TextEditingController();
  
  // Alumni specific
  final _graduationYearController = TextEditingController();
  final _currentCompanyController = TextEditingController();
  final _currentPositionController = TextEditingController();
  final _workExperienceController = TextEditingController();
  
  // Social links
  final _linkedinController = TextEditingController();
  final _githubController = TextEditingController();
  final _portfolioController = TextEditingController();
  final _twitterController = TextEditingController();
  
  List<String> _skills = [];
  List<String> _interests = [];
  List<String> _languages = [];
  List<String> _certifications = [];
  
  File? _profileImage;
  bool _loading = true;
  bool _saving = false;
  bool _isAvailableForMentorship = false;
  String _privacyLevel = 'public';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    _locationController.dispose();
    _rollNumberController.dispose();
    _cgpaController.dispose();
    _employeeIdController.dispose();
    _designationController.dispose();
    _experienceController.dispose();
    _graduationYearController.dispose();
    _currentCompanyController.dispose();
    _currentPositionController.dispose();
    _workExperienceController.dispose();
    _linkedinController.dispose();
    _githubController.dispose();
    _portfolioController.dispose();
    _twitterController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final user = ref.read(authProvider).user;
      if (user == null) return;

      Map<String, dynamic> profile;
      
      switch (user.role.toUpperCase()) {
        case 'STUDENT':
          profile = await _apiService.getMyProfile();
          break;
        case 'PROFESSOR':
          profile = await _apiService.getProfessorMyProfile();
          break;
        case 'ALUMNI':
          profile = await _apiService.getAlumniMyProfile();
          break;
        default:
          profile = {};
      }

      _populateFields(user, profile);
      
      setState(() => _loading = false);
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to load profile')),
      );
    }
  }

  void _populateFields(User user, Map<String, dynamic> profile) {
    _nameController.text = user.name;
    _emailController.text = user.email;
    _phoneController.text = profile['phone'] ?? profile['phoneNumber'] ?? '';
    _bioController.text = profile['bio'] ?? profile['aboutMe'] ?? '';
    _locationController.text = profile['location'] ?? '';
    
    // Role-specific fields
    switch (user.role.toUpperCase()) {
      case 'STUDENT':
        _rollNumberController.text = profile['rollNumber'] ?? '';
        _cgpaController.text = profile['cgpa']?.toString() ?? '';
        break;
      case 'PROFESSOR':
        _employeeIdController.text = profile['employeeId'] ?? '';
        _designationController.text = profile['designation'] ?? '';
        _experienceController.text = profile['experience']?.toString() ?? '';
        break;
      case 'ALUMNI':
        _graduationYearController.text = profile['graduationYear'] ?? '';
        _currentCompanyController.text = profile['currentCompany'] ?? '';
        _currentPositionController.text = profile['currentPosition'] ?? '';
        _workExperienceController.text = profile['workExperience']?.toString() ?? '';
        _isAvailableForMentorship = profile['isAvailableForMentorship'] ?? false;
        break;
    }
    
    // Social links
    _linkedinController.text = profile['linkedinUrl'] ?? '';
    _githubController.text = profile['githubUrl'] ?? '';
    _portfolioController.text = profile['portfolioUrl'] ?? '';
    _twitterController.text = profile['twitterUrl'] ?? '';
    
    // Lists
    _skills = List<String>.from(profile['skills'] ?? []);
    _interests = List<String>.from(profile['interests'] ?? []);
    _languages = List<String>.from(profile['languages'] ?? []);
    _certifications = List<String>.from(profile['certifications'] ?? []);
    
    _privacyLevel = profile['privacyLevel'] ?? 'public';
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      final user = ref.read(authProvider).user;
      if (user == null) return;

      final profileData = {
        'name': _nameController.text,
        'phone': _phoneController.text,
        'bio': _bioController.text,
        'location': _locationController.text,
        'linkedinUrl': _linkedinController.text,
        'githubUrl': _githubController.text,
        'portfolioUrl': _portfolioController.text,
        'twitterUrl': _twitterController.text,
        'skills': _skills,
        'interests': _interests,
        'languages': _languages,
        'certifications': _certifications,
        'privacyLevel': _privacyLevel,
      };

      // Add role-specific fields
      switch (user.role.toUpperCase()) {
        case 'STUDENT':
          profileData.addAll({
            'rollNumber': _rollNumberController.text,
            'cgpa': double.tryParse(_cgpaController.text),
          });
          await _apiService.updateMyProfile(profileData);
          break;
        case 'PROFESSOR':
          profileData.addAll({
            'employeeId': _employeeIdController.text,
            'designation': _designationController.text,
            'experience': int.tryParse(_experienceController.text),
          });
          await _apiService.updateProfessorProfile(profileData);
          break;
        case 'ALUMNI':
          profileData.addAll({
            'graduationYear': _graduationYearController.text,
            'currentCompany': _currentCompanyController.text,
            'currentPosition': _currentPositionController.text,
            'workExperience': int.tryParse(_workExperienceController.text),
            'isAvailableForMentorship': _isAvailableForMentorship,
          });
          await _apiService.updateAlumniMyProfile(profileData);
          break;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to update profile')),
      );
    } finally {
      setState(() => _saving = false);
    }
  }

  Future<void> _pickProfileImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    
    if (pickedFile != null) {
      setState(() => _profileImage = File(pickedFile.path));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    
    if (_loading) {
      return const LoadingWidget(message: 'Loading profile...');
    }

    if (user == null) {
      return const Center(
        child: Text(
          'User not found',
          style: TextStyle(color: Colors.white),
        ),
      );
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF334155)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(24),
                child: GlassCard(
                  child: Row(
                    children: [
                      // Profile Picture
                      GestureDetector(
                        onTap: _pickProfileImage,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF3B82F6), Color(0xFFA855F7)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 2,
                            ),
                          ),
                          child: _profileImage != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(18),
                                  child: Image.file(
                                    _profileImage!,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : const Icon(
                                  Icons.person,
                                  color: Colors.white,
                                  size: 40,
                                ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Profile Management',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Manage your ${user.role.toLowerCase()} profile',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: _getRoleColor(user.role).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: _getRoleColor(user.role).withOpacity(0.3),
                                ),
                              ),
                              child: Text(
                                user.role.toUpperCase(),
                                style: TextStyle(
                                  color: _getRoleColor(user.role),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      CustomButton(
                        text: 'Save Profile',
                        onPressed: _saveProfile,
                        loading: _saving,
                        icon: Icons.save,
                      ),
                    ],
                  ),
                ),
              ),

              // Form Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // Basic Information
                        _buildBasicInfoSection(),
                        const SizedBox(height: 24),
                        
                        // Role-specific sections
                        _buildRoleSpecificSection(user.role),
                        const SizedBox(height: 24),
                        
                        // Social Links
                        _buildSocialLinksSection(),
                        const SizedBox(height: 24),
                        
                        // Skills & Interests
                        _buildSkillsSection(),
                        const SizedBox(height: 24),
                        
                        // Privacy Settings
                        _buildPrivacySection(),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBasicInfoSection() {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Basic Information',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  label: 'Full Name',
                  controller: _nameController,
                  validator: (value) => value?.isEmpty == true ? 'Name is required' : null,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CustomTextField(
                  label: 'Email',
                  controller: _emailController,
                  enabled: false, // Email shouldn't be editable
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  label: 'Phone Number',
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CustomTextField(
                  label: 'Location',
                  controller: _locationController,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          CustomTextField(
            label: 'Bio',
            controller: _bioController,
            maxLines: 3,
            hint: 'Tell us about yourself...',
          ),
        ],
      ),
    );
  }

  Widget _buildRoleSpecificSection(String role) {
    switch (role.toUpperCase()) {
      case 'STUDENT':
        return _buildStudentSection();
      case 'PROFESSOR':
        return _buildProfessorSection();
      case 'ALUMNI':
        return _buildAlumniSection();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildStudentSection() {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Academic Information',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  label: 'Roll Number',
                  controller: _rollNumberController,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CustomTextField(
                  label: 'CGPA',
                  controller: _cgpaController,
                  keyboardType: TextInputType.number,
                  hint: 'e.g., 8.5',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfessorSection() {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Professional Information',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  label: 'Employee ID',
                  controller: _employeeIdController,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CustomTextField(
                  label: 'Designation',
                  controller: _designationController,
                  hint: 'e.g., Assistant Professor',
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          CustomTextField(
            label: 'Years of Experience',
            controller: _experienceController,
            keyboardType: TextInputType.number,
            hint: 'e.g., 5',
          ),
        ],
      ),
    );
  }

  Widget _buildAlumniSection() {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Alumni Information',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  label: 'Graduation Year',
                  controller: _graduationYearController,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CustomTextField(
                  label: 'Work Experience (Years)',
                  controller: _workExperienceController,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  label: 'Current Company',
                  controller: _currentCompanyController,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CustomTextField(
                  label: 'Current Position',
                  controller: _currentPositionController,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Mentorship Availability
          Row(
            children: [
              Checkbox(
                value: _isAvailableForMentorship,
                onChanged: (value) {
                  setState(() => _isAvailableForMentorship = value ?? false);
                },
                activeColor: const Color(0xFF10B981),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Available for mentoring students',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSocialLinksSection() {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Social Links',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  label: 'LinkedIn',
                  controller: _linkedinController,
                  hint: 'https://linkedin.com/in/username',
                  prefixIcon: Icons.link,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CustomTextField(
                  label: 'GitHub',
                  controller: _githubController,
                  hint: 'https://github.com/username',
                  prefixIcon: Icons.code,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  label: 'Portfolio',
                  controller: _portfolioController,
                  hint: 'https://yourportfolio.com',
                  prefixIcon: Icons.web,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CustomTextField(
                  label: 'Twitter',
                  controller: _twitterController,
                  hint: 'https://twitter.com/username',
                  prefixIcon: Icons.alternate_email,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSkillsSection() {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Skills & Interests',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          
          // Skills
          _buildTagSection('Skills', _skills, const Color(0xFF3B82F6)),
          const SizedBox(height: 16),
          
          // Interests
          _buildTagSection('Interests', _interests, const Color(0xFF10B981)),
          const SizedBox(height: 16),
          
          // Languages
          _buildTagSection('Languages', _languages, const Color(0xFFA855F7)),
          const SizedBox(height: 16),
          
          // Certifications
          _buildTagSection('Certifications', _certifications, const Color(0xFFF59E0B)),
        ],
      ),
    );
  }

  Widget _buildTagSection(String title, List<String> items, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            CustomButton(
              text: 'Add',
              onPressed: () => _addTag(title, items),
              icon: Icons.add,
            ),
          ],
        ),
        const SizedBox(height: 12),
        
        if (items.isEmpty)
          Text(
            'No $title added yet',
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 14,
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: items.map((item) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: color.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item,
                      style: TextStyle(
                        color: color,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: () => _removeTag(items, item),
                      child: Icon(
                        Icons.close,
                        color: color,
                        size: 16,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildPrivacySection() {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Privacy Settings',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Profile Visibility',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              
              ...[
                {'value': 'public', 'title': 'Public', 'subtitle': 'Visible to everyone'},
                {'value': 'connections', 'title': 'Connections Only', 'subtitle': 'Visible to your connections'},
                {'value': 'private', 'title': 'Private', 'subtitle': 'Only visible to you'},
              ].map((option) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: RadioListTile<String>(
                    value: option['value']!,
                    groupValue: _privacyLevel,
                    onChanged: (value) {
                      setState(() => _privacyLevel = value!);
                    },
                    activeColor: const Color(0xFF3B82F6),
                    title: Text(
                      option['title']!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      option['subtitle']!,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 12,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ],
          ),
        ],
      ),
    );
  }

  void _addTag(String type, List<String> list) {
    showDialog(
      context: context,
      builder: (context) {
        final controller = TextEditingController();
        return AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          title: Text('Add $type', style: const TextStyle(color: Colors.white)),
          content: TextField(
            controller: controller,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Enter $type',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
              filled: true,
              fillColor: Colors.white.withOpacity(0.1),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (controller.text.isNotEmpty && !list.contains(controller.text)) {
                  setState(() => list.add(controller.text));
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _removeTag(List<String> list, String item) {
    setState(() => list.remove(item));
  }

  Color _getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'student':
        return const Color(0xFF3B82F6);
      case 'professor':
        return const Color(0xFF10B981);
      case 'alumni':
        return const Color(0xFFA855F7);
      case 'management':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF6B7280);
    }
  }
}