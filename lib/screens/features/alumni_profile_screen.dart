import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/toast_provider.dart';
import '../../services/api_service.dart';
import '../../widgets/common/glass_card.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/custom_button.dart';

class AlumniProfileScreen extends StatefulWidget {
  const AlumniProfileScreen({super.key});

  @override
  State<AlumniProfileScreen> createState() => _AlumniProfileScreenState();
}

class _AlumniProfileScreenState extends State<AlumniProfileScreen> {
  final ApiService _apiService = ApiService();
  final _formKey = GlobalKey<FormState>();
  
  final _currentJobController = TextEditingController();
  final _companyController = TextEditingController();
  final _locationController = TextEditingController();
  final _bioController = TextEditingController();
  final _experienceController = TextEditingController();
  final _linkedinController = TextEditingController();
  final _githubController = TextEditingController();
  final _portfolioController = TextEditingController();
  
  bool _isAvailableForMentorship = false;
  List<String> _skills = [];
  List<String> _achievements = [];
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _currentJobController.dispose();
    _companyController.dispose();
    _locationController.dispose();
    _bioController.dispose();
    _experienceController.dispose();
    _linkedinController.dispose();
    _githubController.dispose();
    _portfolioController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await _apiService.getAlumniProfile();
      
      setState(() {
        _currentJobController.text = profile['currentJob'] ?? '';
        _companyController.text = profile['company'] ?? '';
        _locationController.text = profile['location'] ?? '';
        _bioController.text = profile['bio'] ?? '';
        _experienceController.text = profile['experience'] ?? '';
        _linkedinController.text = profile['linkedinUrl'] ?? '';
        _githubController.text = profile['githubUrl'] ?? '';
        _portfolioController.text = profile['portfolioUrl'] ?? '';
        _isAvailableForMentorship = profile['isAvailableForMentorship'] ?? false;
        _skills = List<String>.from(profile['skills'] ?? []);
        _achievements = List<String>.from(profile['achievements'] ?? []);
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
        'currentJob': _currentJobController.text,
        'company': _companyController.text,
        'location': _locationController.text,
        'bio': _bioController.text,
        'experience': _experienceController.text,
        'linkedinUrl': _linkedinController.text,
        'githubUrl': _githubController.text,
        'portfolioUrl': _portfolioController.text,
        'isAvailableForMentorship': _isAvailableForMentorship,
        'skills': _skills,
        'achievements': _achievements,
      };

      await _apiService.updateAlumniProfile(profileData);
      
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

  void _addAchievement(String achievement) {
    if (achievement.trim().isNotEmpty && !_achievements.contains(achievement.trim())) {
      setState(() {
        _achievements.add(achievement.trim());
      });
    }
  }

  void _removeAchievement(String achievement) {
    setState(() {
      _achievements.remove(achievement);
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
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                              user?.name ?? 'Alumni',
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
                              user?.department ?? '',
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

            const SizedBox(height: 24),

            // Professional Information
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Professional Information',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  CustomTextField(
                    label: 'Current Job Title',
                    hint: 'e.g., Software Engineer',
                    controller: _currentJobController,
                    prefixIcon: Icons.work,
                  ),
                  
                  const SizedBox(height: 16),
                  
                  CustomTextField(
                    label: 'Company',
                    hint: 'e.g., Google, Microsoft',
                    controller: _companyController,
                    prefixIcon: Icons.business,
                  ),
                  
                  const SizedBox(height: 16),
                  
                  CustomTextField(
                    label: 'Location',
                    hint: 'e.g., Chennai, India',
                    controller: _locationController,
                    prefixIcon: Icons.location_on,
                  ),
                  
                  const SizedBox(height: 16),
                  
                  CustomTextField(
                    label: 'Experience',
                    hint: 'e.g., 3 years',
                    controller: _experienceController,
                    prefixIcon: Icons.timeline,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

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

            // Mentorship Availability
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Mentorship',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  Row(
                    children: [
                      Checkbox(
                        value: _isAvailableForMentorship,
                        onChanged: (value) {
                          setState(() {
                            _isAvailableForMentorship = value ?? false;
                          });
                        },
                        activeColor: const Color(0xFF10B981),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'I\'m available to mentor students and junior alumni',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Save Button
            CustomButton(
              text: 'Save Profile',
              onPressed: _saveProfile,
              loading: _saving,
              fullWidth: true,
              icon: Icons.save,
            ),
          ],
        ),
      ),
    );
  }
}