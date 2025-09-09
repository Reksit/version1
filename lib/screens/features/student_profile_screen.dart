import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/toast_provider.dart';
import '../../services/api_service.dart';
import '../../widgets/common/glass_card.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/custom_button.dart';
import 'activity_heatmap_screen.dart';

class StudentProfileScreen extends StatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  final ApiService _apiService = ApiService();
  final _formKey = GlobalKey<FormState>();
  
  final _bioController = TextEditingController();
  final _phoneController = TextEditingController();
  final _locationController = TextEditingController();
  final _linkedinController = TextEditingController();
  final _githubController = TextEditingController();
  final _portfolioController = TextEditingController();
  
  List<String> _skills = [];
  bool _loading = true;
  bool _saving = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _bioController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _linkedinController.dispose();
    _githubController.dispose();
    _portfolioController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await _apiService.getMyProfile();
      
      setState(() {
        _bioController.text = profile['bio'] ?? '';
        _phoneController.text = profile['phone'] ?? profile['phoneNumber'] ?? '';
        _locationController.text = profile['location'] ?? '';
        _linkedinController.text = profile['linkedinUrl'] ?? '';
        _githubController.text = profile['githubUrl'] ?? '';
        _portfolioController.text = profile['portfolioUrl'] ?? '';
        _skills = List<String>.from(profile['skills'] ?? []);
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
      Provider.of<ToastProvider>(context, listen: false)
          .showError('Failed to load profile');
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
    });

    try {
      final profileData = {
        'bio': _bioController.text,
        'phone': _phoneController.text,
        'location': _locationController.text,
        'linkedinUrl': _linkedinController.text,
        'githubUrl': _githubController.text,
        'portfolioUrl': _portfolioController.text,
        'skills': _skills,
      };

      await _apiService.updateMyProfile(profileData);
      
      setState(() {
        _isEditing = false;
      });
      
      Provider.of<ToastProvider>(context, listen: false)
          .showSuccess('Profile updated successfully!');
    } catch (e) {
      Provider.of<ToastProvider>(context, listen: false)
          .showError('Failed to update profile');
    } finally {
      setState(() {
        _saving = false;
      });
    }
  }

  void _addSkill(String skill) {
    if (skill.trim().isNotEmpty && !_skills.contains(skill.trim())) {
      setState(() {
        _skills.add(skill.trim());
      });
    }
  }

  void _removeSkill(String skill) {
    setState(() {
      _skills.remove(skill);
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;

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
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF3B82F6), Color(0xFFA855F7)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.name ?? 'Student',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            user?.email ?? '',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '${user?.department ?? ''} • Class ${user?.className ?? ''}',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    CustomButton(
                      text: _isEditing ? 'Save' : 'Edit',
                      onPressed: _isEditing ? _saveProfile : () {
                        setState(() {
                          _isEditing = true;
                        });
                      },
                      loading: _saving,
                      icon: _isEditing ? Icons.save : Icons.edit,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Profile Form
          if (_isEditing)
            Form(
              key: _formKey,
              child: Column(
                children: [
                  // About Me
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'About Me',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        CustomTextField(
                          label: 'Bio',
                          hint: 'Tell us about yourself...',
                          controller: _bioController,
                          prefixIcon: Icons.info,
                          maxLines: 4,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Contact Information
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Contact Information',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        CustomTextField(
                          label: 'Phone Number',
                          hint: 'Enter phone number',
                          controller: _phoneController,
                          prefixIcon: Icons.phone,
                          keyboardType: TextInputType.phone,
                        ),
                        
                        const SizedBox(height: 16),
                        
                        CustomTextField(
                          label: 'Location',
                          hint: 'Enter your location',
                          controller: _locationController,
                          prefixIcon: Icons.location_on,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Social Links
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Social Links',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        CustomTextField(
                          label: 'LinkedIn URL',
                          hint: 'https://linkedin.com/in/yourprofile',
                          controller: _linkedinController,
                          prefixIcon: Icons.link,
                        ),
                        
                        const SizedBox(height: 16),
                        
                        CustomTextField(
                          label: 'GitHub URL',
                          hint: 'https://github.com/yourusername',
                          controller: _githubController,
                          prefixIcon: Icons.code,
                        ),
                        
                        const SizedBox(height: 16),
                        
                        CustomTextField(
                          label: 'Portfolio URL',
                          hint: 'https://yourportfolio.com',
                          controller: _portfolioController,
                          prefixIcon: Icons.web,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Skills Section
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Skills',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Skills display
                        if (_skills.isNotEmpty)
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _skills.map((skill) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF3B82F6).withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: const Color(0xFF3B82F6).withOpacity(0.3)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      skill,
                                      style: const TextStyle(
                                        color: Color(0xFF3B82F6),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    GestureDetector(
                                      onTap: () => _removeSkill(skill),
                                      child: const Icon(
                                        Icons.close,
                                        color: Color(0xFF3B82F6),
                                        size: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        
                        const SizedBox(height: 16),
                        
                        // Add skill input
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                style: const TextStyle(color: Colors.white),
                                decoration: InputDecoration(
                                  hintText: 'Add a skill',
                                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.1),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
                                  ),
                                ),
                                onSubmitted: (value) {
                                  _addSkill(value);
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: () {
                                // Add skill from text field
                              },
                              icon: const Icon(
                                Icons.add,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: 'Cancel',
                          onPressed: () {
                            setState(() {
                              _isEditing = false;
                            });
                            _loadProfile();
                          },
                          variant: ButtonVariant.secondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomButton(
                          text: 'Save Profile',
                          onPressed: _saveProfile,
                          loading: _saving,
                          icon: Icons.save,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else
            Column(
              children: [
                // Profile Display
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'About Me',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      Text(
                        _bioController.text.isEmpty ? 'No bio added yet.' : _bioController.text,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Contact Information Display
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Contact Information',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      if (_phoneController.text.isNotEmpty)
                        _buildContactRow(Icons.phone, _phoneController.text),
                      if (_locationController.text.isNotEmpty)
                        _buildContactRow(Icons.location_on, _locationController.text),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Social Links Display
                if (_linkedinController.text.isNotEmpty || 
                    _githubController.text.isNotEmpty || 
                    _portfolioController.text.isNotEmpty)
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Social Links',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        if (_linkedinController.text.isNotEmpty)
                          _buildContactRow(Icons.link, _linkedinController.text),
                        if (_githubController.text.isNotEmpty)
                          _buildContactRow(Icons.code, _githubController.text),
                        if (_portfolioController.text.isNotEmpty)
                          _buildContactRow(Icons.web, _portfolioController.text),
                      ],
                    ),
                  ),

                if (_linkedinController.text.isNotEmpty || 
                    _githubController.text.isNotEmpty || 
                    _portfolioController.text.isNotEmpty)
                  const SizedBox(height: 24),

                // Skills Display
                if (_skills.isNotEmpty)
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Skills',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _skills.map((skill) {
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF3B82F6).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: const Color(0xFF3B82F6).withOpacity(0.3)),
                              ),
                              child: Text(
                                skill,
                                style: const TextStyle(
                                  color: Color(0xFF3B82F6),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                if (_skills.isNotEmpty) const SizedBox(height: 24),

                // Activity Heatmap
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'My Activity Overview',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ActivityHeatmapScreen(
                        userId: user?.id,
                        userName: user?.name,
                        showTitle: false,
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildContactRow(IconData icon, String text) {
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
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}