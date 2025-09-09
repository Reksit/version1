import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../providers/events_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/event_model.dart';
import '../../widgets/common/glass_card.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/loading_widget.dart';

class EventManagementScreen extends ConsumerStatefulWidget {
  const EventManagementScreen({super.key});

  @override
  ConsumerState<EventManagementScreen> createState() => _EventManagementScreenState();
}

class _EventManagementScreenState extends ConsumerState<EventManagementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _maxAttendeesController = TextEditingController();
  final _requirementsController = TextEditingController();
  
  DateTime? _startDateTime;
  DateTime? _endDateTime;
  String _selectedType = 'Workshop';
  String _selectedAudience = 'All Students';
  bool _showCreateForm = false;
  String _searchQuery = '';
  String _filterType = '';
  String _filterStatus = '';

  final List<String> _eventTypes = [
    'Workshop', 'Seminar', 'Conference', 'Networking', 'Career Fair',
    'Alumni Meet', 'Industry Talk', 'Panel Discussion', 'Hackathon', 'Other'
  ];

  final List<String> _targetAudiences = [
    'All Students', 'Final Year Students', 'Alumni Only', 
    'Faculty & Students', 'Department Specific', 'Public'
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(eventsProvider.notifier).loadEvents();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _maxAttendeesController.dispose();
    _requirementsController.dispose();
    super.dispose();
  }

  Future<void> _selectDateTime(bool isStart) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (time != null) {
        final dateTime = DateTime(
          date.year, date.month, date.day,
          time.hour, time.minute,
        );

        setState(() {
          if (isStart) {
            _startDateTime = dateTime;
          } else {
            _endDateTime = dateTime;
          }
        });
      }
    }
  }

  Future<void> _createEvent() async {
    if (!_formKey.currentState!.validate() || _startDateTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    final eventRequest = EventRequest(
      title: _titleController.text,
      description: _descriptionController.text,
      location: _locationController.text,
      startDateTime: _startDateTime!.toIso8601String(),
      endDateTime: _endDateTime?.toIso8601String(),
      maxAttendees: int.tryParse(_maxAttendeesController.text) ?? 100,
      specialRequirements: _requirementsController.text.isEmpty 
          ? null 
          : _requirementsController.text,
      targetAudience: _selectedAudience,
      eventType: _selectedType,
    );

    await ref.read(eventsProvider.notifier).createEvent(eventRequest);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Event created successfully!')),
      );
      _clearForm();
      setState(() => _showCreateForm = false);
    }
  }

  void _clearForm() {
    _titleController.clear();
    _descriptionController.clear();
    _locationController.clear();
    _maxAttendeesController.clear();
    _requirementsController.clear();
    _startDateTime = null;
    _endDateTime = null;
    _selectedType = 'Workshop';
    _selectedAudience = 'All Students';
  }

  void _filterEvents() {
    ref.read(eventsProvider.notifier).filterEvents(
      _searchQuery, 
      _filterType.isEmpty ? null : _filterType,
      _filterStatus.isEmpty ? null : _filterStatus,
    );
  }

  @override
  Widget build(BuildContext context) {
    final eventsState = ref.watch(eventsProvider);
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final canCreateEvents = user?.role == 'MANAGEMENT' || user?.role == 'PROFESSOR';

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
                              Icons.event,
                              color: Color(0xFF3B82F6),
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Event Management',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Create and manage campus events',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (canCreateEvents)
                            CustomButton(
                              text: 'Create Event',
                              onPressed: () => setState(() => _showCreateForm = true),
                              icon: Icons.add,
                            ),
                        ],
                      ),

                      if (eventsState.events.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                eventsState.events.length.toString(),
                                'Total Events',
                                Icons.event,
                                const Color(0xFF3B82F6),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildStatCard(
                                eventsState.events.where((e) => e.isUpcoming).length.toString(),
                                'Upcoming',
                                Icons.schedule,
                                const Color(0xFF10B981),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildStatCard(
                                eventsState.events.where((e) => e.isOngoing).length.toString(),
                                'Ongoing',
                                Icons.play_circle,
                                const Color(0xFFF59E0B),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildStatCard(
                                eventsState.events.where((e) => e.isCompleted).length.toString(),
                                'Completed',
                                Icons.check_circle,
                                const Color(0xFFA855F7),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Search and Filters
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: GlassCard(
                  child: Column(
                    children: [
                      // Search Bar
                      TextField(
                        onChanged: (value) {
                          setState(() => _searchQuery = value);
                          _filterEvents();
                        },
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Search events...',
                          hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                          prefixIcon: Icon(
                            Icons.search,
                            color: Colors.white.withOpacity(0.6),
                          ),
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.1),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Filter Row
                      Row(
                        children: [
                          Expanded(
                            child: _buildFilterDropdown(
                              'Type',
                              _filterType,
                              ['', ..._eventTypes],
                              (value) {
                                setState(() => _filterType = value ?? '');
                                _filterEvents();
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildFilterDropdown(
                              'Status',
                              _filterStatus,
                              ['', 'upcoming', 'ongoing', 'completed'],
                              (value) {
                                setState(() => _filterStatus = value ?? '');
                                _filterEvents();
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Content
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _showCreateForm ? _buildCreateForm() : _buildEventsList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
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
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown(
    String label,
    String value,
    List<String> items,
    void Function(String?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white.withOpacity(0.3)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value.isEmpty ? null : value,
              hint: Text(
                'All ${label}s',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 14,
                ),
              ),
              isExpanded: true,
              dropdownColor: const Color(0xFF1E293B),
              style: const TextStyle(color: Colors.white, fontSize: 14),
              items: items.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(item.isEmpty ? 'All ${label}s' : item),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCreateForm() {
    return SingleChildScrollView(
      child: GlassCard(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Create New Event',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() => _showCreateForm = false);
                      _clearForm();
                    },
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              CustomTextField(
                label: 'Event Title',
                hint: 'Enter event title',
                controller: _titleController,
                validator: (value) => value?.isEmpty == true ? 'Title is required' : null,
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: _buildDropdownField(
                      'Event Type',
                      _selectedType,
                      _eventTypes,
                      (value) => setState(() => _selectedType = value!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDropdownField(
                      'Target Audience',
                      _selectedAudience,
                      _targetAudiences,
                      (value) => setState(() => _selectedAudience = value!),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              CustomTextField(
                label: 'Description',
                hint: 'Describe the event',
                controller: _descriptionController,
                maxLines: 3,
                validator: (value) => value?.isEmpty == true ? 'Description is required' : null,
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      label: 'Location',
                      hint: 'Event location',
                      controller: _locationController,
                      validator: (value) => value?.isEmpty == true ? 'Location is required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextField(
                      label: 'Max Attendees',
                      hint: 'e.g., 100',
                      controller: _maxAttendeesController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Date Time Selection
              Row(
                children: [
                  Expanded(
                    child: _buildDateTimeField(
                      'Start Date & Time',
                      _startDateTime,
                      () => _selectDateTime(true),
                      true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDateTimeField(
                      'End Date & Time',
                      _endDateTime,
                      () => _selectDateTime(false),
                      false,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              CustomTextField(
                label: 'Special Requirements',
                hint: 'Any special requirements (optional)',
                controller: _requirementsController,
                maxLines: 2,
              ),

              const SizedBox(height: 32),

              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: 'Create Event',
                      onPressed: _createEvent,
                      loading: eventsState.creating,
                      icon: Icons.create,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      text: 'Cancel',
                      onPressed: () {
                        setState(() => _showCreateForm = false);
                        _clearForm();
                      },
                      variant: ButtonVariant.secondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEventsList() {
    final eventsState = ref.watch(eventsProvider);
    
    if (eventsState.loading) {
      return const LoadingWidget(message: 'Loading events...');
    }

    final eventsToShow = _searchQuery.isEmpty && _filterType.isEmpty && _filterStatus.isEmpty
        ? eventsState.events
        : eventsState.filteredEvents;

    if (eventsToShow.isEmpty) {
      return GlassCard(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.event,
                  color: Color(0xFF3B82F6),
                  size: 40,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'No Events Found',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                eventsState.events.isEmpty 
                    ? 'No events have been created yet'
                    : 'No events match your search criteria',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: eventsToShow.length,
      itemBuilder: (context, index) {
        final event = eventsToShow[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          child: _buildEventCard(event),
        );
      },
    );
  }

  Widget _buildEventCard(Event event) {
    final user = ref.read(authProvider).user;
    final isAttending = user != null && event.attendees.contains(user.id);
    final canEdit = user?.role == 'MANAGEMENT' || 
                   (user?.role == 'PROFESSOR' && event.organizer == user.id);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Event Header
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            event.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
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
                            color: _getEventTypeColor(event.type).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _getEventTypeColor(event.type).withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            event.type,
                            style: TextStyle(
                              color: _getEventTypeColor(event.type),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(event).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _getStatusColor(event).withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            _getEventStatus(event),
                            style: TextStyle(
                              color: _getStatusColor(event),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      event.description,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Event Details
          Row(
            children: [
              Expanded(
                child: _buildEventDetail(
                  Icons.calendar_today,
                  DateFormat('MMM dd, yyyy').format(event.startDate),
                ),
              ),
              Expanded(
                child: _buildEventDetail(
                  Icons.access_time,
                  DateFormat('HH:mm').format(event.startDate),
                ),
              ),
              Expanded(
                child: _buildEventDetail(
                  Icons.location_on,
                  event.location,
                ),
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
                'Organized by ${event.organizerName}',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.people,
                color: Colors.white.withOpacity(0.6),
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                '${event.attendees.length}/${event.maxAttendees ?? '∞'} attendees',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 12,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Action Buttons
          Row(
            children: [
              if (event.isUpcoming) ...[
                Expanded(
                  child: CustomButton(
                    text: isAttending ? 'Cancel' : 'Join Event',
                    onPressed: () => ref.read(eventsProvider.notifier)
                        .updateEventAttendance(event.id, !isAttending),
                    variant: isAttending 
                        ? ButtonVariant.danger 
                        : ButtonVariant.success,
                    icon: isAttending ? Icons.cancel : Icons.check,
                  ),
                ),
                if (canEdit) ...[
                  const SizedBox(width: 12),
                  CustomButton(
                    text: 'Edit',
                    onPressed: () => _editEvent(event),
                    variant: ButtonVariant.secondary,
                    icon: Icons.edit,
                  ),
                ],
              ] else ...[
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      event.isCompleted ? 'Event Completed' : 'Event In Progress',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 12),
              CustomButton(
                text: 'Details',
                onPressed: () => _showEventDetails(event),
                variant: ButtonVariant.ghost,
                icon: Icons.info,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEventDetail(IconData icon, String text) {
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

  Widget _buildDropdownField(
    String label,
    String value,
    List<String> items,
    void Function(String?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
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
              value: value,
              isExpanded: true,
              dropdownColor: const Color(0xFF1E293B),
              style: const TextStyle(color: Colors.white),
              items: items.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(item),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateTimeField(
    String label,
    DateTime? dateTime,
    VoidCallback onTap,
    bool required,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label + (required ? ' *' : ''),
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  color: Colors.white.withOpacity(0.6),
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    dateTime != null
                        ? DateFormat('MMM dd, yyyy HH:mm').format(dateTime)
                        : 'Select date & time',
                    style: TextStyle(
                      color: dateTime != null 
                          ? Colors.white 
                          : Colors.white.withOpacity(0.6),
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Color _getEventTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'workshop':
        return const Color(0xFF3B82F6);
      case 'seminar':
        return const Color(0xFF10B981);
      case 'conference':
        return const Color(0xFFA855F7);
      case 'networking':
        return const Color(0xFFF59E0B);
      case 'career fair':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF6B7280);
    }
  }

  String _getEventStatus(Event event) {
    if (event.isCompleted) return 'Completed';
    if (event.isOngoing) return 'In Progress';
    if (event.isUpcoming) return 'Upcoming';
    return 'Scheduled';
  }

  Color _getStatusColor(Event event) {
    if (event.isCompleted) return const Color(0xFF6B7280);
    if (event.isOngoing) return const Color(0xFF10B981);
    if (event.isUpcoming) return const Color(0xFF3B82F6);
    return const Color(0xFFF59E0B);
  }

  void _editEvent(Event event) {
    // TODO: Implement edit functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Edit functionality coming soon')),
    );
  }

  void _showEventDetails(Event event) {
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
                          event.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _getEventTypeColor(event.type).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _getEventTypeColor(event.type).withOpacity(0.3),
                                ),
                              ),
                              child: Text(
                                event.type,
                                style: TextStyle(
                                  color: _getEventTypeColor(event.type),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _getStatusColor(event).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _getStatusColor(event).withOpacity(0.3),
                                ),
                              ),
                              child: Text(
                                _getEventStatus(event),
                                style: TextStyle(
                                  color: _getStatusColor(event),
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
                    // Event Details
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
                          _buildDetailRow(
                            Icons.calendar_today,
                            'Date',
                            DateFormat('EEEE, MMMM dd, yyyy').format(event.startDate),
                          ),
                          _buildDetailRow(
                            Icons.access_time,
                            'Time',
                            '${DateFormat('HH:mm').format(event.startDate)}${event.endDate != null ? ' - ${DateFormat('HH:mm').format(event.endDate!)}' : ''}',
                          ),
                          _buildDetailRow(
                            Icons.location_on,
                            'Location',
                            event.location,
                          ),
                          _buildDetailRow(
                            Icons.person,
                            'Organizer',
                            event.organizerName,
                          ),
                          _buildDetailRow(
                            Icons.people,
                            'Attendees',
                            '${event.attendees.length}/${event.maxAttendees ?? 'Unlimited'}',
                          ),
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
                            'About This Event',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            event.description,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 16,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (event.specialRequirements != null) ...[
                      const SizedBox(height: 16),
                      GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Special Requirements',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              event.specialRequirements!,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 16,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 24),

                    // Action Buttons
                    if (event.isUpcoming) ...[
                      Consumer(
                        builder: (context, ref, child) {
                          final user = ref.read(authProvider).user;
                          final isAttending = user != null && event.attendees.contains(user.id);
                          
                          return CustomButton(
                            text: isAttending ? 'Cancel Attendance' : 'Join Event',
                            onPressed: () {
                              ref.read(eventsProvider.notifier)
                                  .updateEventAttendance(event.id, !isAttending);
                              Navigator.pop(context);
                            },
                            fullWidth: true,
                            variant: isAttending 
                                ? ButtonVariant.danger 
                                : ButtonVariant.success,
                            icon: isAttending ? Icons.cancel : Icons.check,
                          );
                        },
                      ),
                    ],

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
}