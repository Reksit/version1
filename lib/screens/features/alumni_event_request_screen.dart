import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/toast_provider.dart';
import '../../services/api_service.dart';
import '../../widgets/common/glass_card.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/custom_button.dart';

class AlumniEventRequestScreen extends StatefulWidget {
  const AlumniEventRequestScreen({super.key});

  @override
  State<AlumniEventRequestScreen> createState() => _AlumniEventRequestScreenState();
}

class _AlumniEventRequestScreenState extends State<AlumniEventRequestScreen> {
  final ApiService _apiService = ApiService();
  final _formKey = GlobalKey<FormState>();
  
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _startDateTimeController = TextEditingController();
  final _endDateTimeController = TextEditingController();
  final _maxAttendeesController = TextEditingController();
  final _specialRequirementsController = TextEditingController();
  
  String _selectedEventType = 'Workshop';
  String _selectedTargetAudience = 'All Students';
  bool _loading = false;

  final List<String> _eventTypes = [
    'Workshop',
    'Seminar',
    'Networking',
    'Reunion',
    'Career Fair',
    'Industry Talk',
    'Panel Discussion',
    'Alumni Meet',
    'Other'
  ];

  final List<String> _targetAudiences = [
    'All Students',
    'Final Year Students',
    'Alumni Only',
    'Faculty & Students',
    'Department Specific'
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _startDateTimeController.dispose();
    _endDateTimeController.dispose();
    _maxAttendeesController.dispose();
    _specialRequirementsController.dispose();
    super.dispose();
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
    });

    try {
      final requestData = {
        'title': _titleController.text,
        'description': _descriptionController.text,
        'location': _locationController.text,
        'startDateTime': _startDateTimeController.text,
        'endDateTime': _endDateTimeController.text.isEmpty ? null : _endDateTimeController.text,
        'maxAttendees': _maxAttendeesController.text.isEmpty ? null : int.tryParse(_maxAttendeesController.text),
        'specialRequirements': _specialRequirementsController.text.isEmpty ? null : _specialRequirementsController.text,
        'targetAudience': _selectedTargetAudience,
        'eventType': _selectedEventType,
      };

      await _apiService.submitEventRequest(requestData);
      
      Provider.of<ToastProvider>(context, listen: false)
          .showSuccess('Event request submitted successfully!');
      
      // Clear form
      _titleController.clear();
      _descriptionController.clear();
      _locationController.clear();
      _startDateTimeController.clear();
      _endDateTimeController.clear();
      _maxAttendeesController.clear();
      _specialRequirementsController.clear();
      setState(() {
        _selectedEventType = 'Workshop';
        _selectedTargetAudience = 'All Students';
      });
    } catch (e) {
      Provider.of<ToastProvider>(context, listen: false)
          .showError('Failed to submit event request');
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            // Header
            GlassCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF8B5CF6).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.add_circle,
                          color: Color(0xFF8B5CF6),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Request Event',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Submit a request to organize an event',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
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

            // Event Details Form
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Event Details',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  CustomTextField(
                    label: 'Event Title',
                    hint: 'Enter a descriptive title for your event',
                    controller: _titleController,
                    prefixIcon: Icons.title,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Event title is required';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Event Type Dropdown
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Event Type',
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
                            value: _selectedEventType,
                            isExpanded: true,
                            dropdownColor: const Color(0xFF1E293B),
                            style: const TextStyle(color: Colors.white),
                            items: _eventTypes.map((type) {
                              return DropdownMenuItem(
                                value: type,
                                child: Text(type),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedEventType = value ?? 'Workshop';
                              });
                            },
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  CustomTextField(
                    label: 'Event Description',
                    hint: 'Describe the event, its objectives, and benefits',
                    controller: _descriptionController,
                    prefixIcon: Icons.description,
                    maxLines: 4,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Event description is required';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  CustomTextField(
                    label: 'Location',
                    hint: 'e.g., Main Auditorium, Conference Hall',
                    controller: _locationController,
                    prefixIcon: Icons.location_on,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Location is required';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Start Date & Time',
                          hint: 'Select start date and time',
                          controller: _startDateTimeController,
                          prefixIcon: Icons.calendar_today,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Start date and time is required';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          label: 'End Date & Time (Optional)',
                          hint: 'Select end date and time',
                          controller: _endDateTimeController,
                          prefixIcon: Icons.schedule,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Expected Attendees',
                          hint: 'e.g., 50',
                          controller: _maxAttendeesController,
                          prefixIcon: Icons.people,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Target Audience',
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
                                  value: _selectedTargetAudience,
                                  isExpanded: true,
                                  dropdownColor: const Color(0xFF1E293B),
                                  style: const TextStyle(color: Colors.white),
                                  items: _targetAudiences.map((audience) {
                                    return DropdownMenuItem(
                                      value: audience,
                                      child: Text(audience),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedTargetAudience = value ?? 'All Students';
                                    });
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  CustomTextField(
                    label: 'Special Requirements (Optional)',
                    hint: 'Any special equipment, catering, or other requirements',
                    controller: _specialRequirementsController,
                    prefixIcon: Icons.settings,
                    maxLines: 3,
                  ),

                  const SizedBox(height: 32),

                  CustomButton(
                    text: 'Submit Request',
                    onPressed: _submitRequest,
                    loading: _loading,
                    fullWidth: true,
                    icon: Icons.send,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Information Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF3B82F6).withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'What happens after you submit?',
                    style: TextStyle(
                      color: Color(0xFF3B82F6),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '• Management will review your event request within 2-3 business days\n'
                    '• You\'ll receive a notification once your request is approved or requires modifications\n'
                    '• Approved events will be visible to students and professors in their portals\n'
                    '• You\'ll be contacted for any additional coordination required',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}