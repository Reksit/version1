import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../providers/auth_provider.dart';
import '../../providers/toast_provider.dart';
import '../../services/api_service.dart';
import '../../models/event_model.dart';
import '../../widgets/common/glass_card.dart';
import '../../widgets/common/custom_button.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final ApiService _apiService = ApiService();
  List<Event> _events = [];
  bool _loading = true;
  Event? _selectedEvent;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    try {
      final events = await _apiService.getApprovedEvents();
      setState(() {
        _events = events.map((event) => Event.fromJson(event)).toList();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
      // Don't show error for no events available
      if (!e.toString().contains('404')) {
        Provider.of<ToastProvider>(context, listen: false)
            .showError('Failed to load events');
      }
      setState(() {
        _events = [];
      });
    }
  }

  Future<void> _updateAttendance(String eventId) async {
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    if (user == null) return;

    try {
      final event = _events.firstWhere((e) => e.id == eventId);
      final isAttending = event.attendees.contains(user.id);
      
      await _apiService.updateEventAttendance(eventId, !isAttending);
      
      Provider.of<ToastProvider>(context, listen: false)
          .showSuccess(isAttending ? 'Attendance cancelled' : 'Attendance confirmed');
      
      _loadEvents(); // Refresh events
    } catch (e) {
      Provider.of<ToastProvider>(context, listen: false)
          .showError('Failed to update attendance');
    }
  }

  Color _getEventTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'workshop':
        return const Color(0xFF3B82F6);
      case 'seminar':
        return const Color(0xFF10B981);
      case 'networking':
        return const Color(0xFFA855F7);
      case 'career':
        return const Color(0xFFF59E0B);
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

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(16),
          child: GlassCard(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.event,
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
                        'Events',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Connect with ${_events.length} events',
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
        
        // Events List
        Expanded(
          child: _events.isEmpty
              ? Center(
                  child: GlassCard(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF59E0B).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.event,
                            color: Color(0xFFF59E0B),
                            size: 40,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No Events Available',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No events are currently scheduled',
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
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _events.length,
                  itemBuilder: (context, index) {
                    final event = _events[index];
                    final user = Provider.of<AuthProvider>(context).user;
                    final isAttending = user != null && event.attendees.contains(user.id);
                    
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: GlassCard(
                        onTap: () => _showEventDetails(event),
                        interactive: true,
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
                                                fontSize: 10,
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
                                                fontSize: 10,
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
                                    DateTime.parse(event.startDateTime).toString().split(' ')[0],
                                  ),
                                ),
                                Expanded(
                                  child: _buildEventDetail(
                                    Icons.access_time,
                                    TimeOfDay.fromDateTime(DateTime.parse(event.startDateTime)).format(context),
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
                            
                            const SizedBox(height: 16),
                            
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
                                  '${event.attendees.length}/${event.maxAttendees ?? 'Unlimited'}',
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
                                Expanded(
                                  child: CustomButton(
                                    text: 'View Details',
                                    onPressed: () => _showEventDetails(event),
                                    variant: ButtonVariant.secondary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                if (event.isUpcoming)
                                  Expanded(
                                    child: CustomButton(
                                      text: isAttending ? 'Attending' : 'Join Event',
                                      onPressed: () => _updateAttendance(event.id),
                                      variant: isAttending 
                                          ? ButtonVariant.success 
                                          : ButtonVariant.primary,
                                      icon: isAttending ? Icons.check : Icons.add,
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
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                          _buildDetailRow(Icons.calendar_today, 'Date', 
                              DateTime.parse(event.startDateTime).toString().split(' ')[0]),
                          _buildDetailRow(Icons.access_time, 'Time', 
                              TimeOfDay.fromDateTime(DateTime.parse(event.startDateTime)).format(context)),
                          _buildDetailRow(Icons.location_on, 'Location', event.location),
                          _buildDetailRow(Icons.person, 'Organizer', event.organizerName),
                          _buildDetailRow(Icons.people, 'Attendees', 
                              '${event.attendees.length}/${event.maxAttendees ?? 'Unlimited'}'),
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
                    
                    const SizedBox(height: 24),
                    
                    // Action Buttons
                    if (event.isUpcoming) ...[
                      Consumer<AuthProvider>(
                        builder: (context, authProvider, child) {
                          final user = authProvider.user;
                          final isAttending = user != null && event.attendees.contains(user.id);
                          
                          return Column(
                            children: [
                              CustomButton(
                                text: isAttending ? 'Cancel Attendance' : 'Join Event',
                                onPressed: () => _updateAttendance(event.id),
                                fullWidth: true,
                                variant: isAttending 
                                    ? ButtonVariant.danger 
                                    : ButtonVariant.success,
                                icon: isAttending ? Icons.cancel : Icons.check,
                              ),
                              if (event.organizerEmail != null) ...[
                                const SizedBox(height: 12),
                                CustomButton(
                                  text: 'Contact Organizer',
                                  onPressed: () => _launchEmail(event.organizerEmail!),
                                  fullWidth: true,
                                  variant: ButtonVariant.secondary,
                                  icon: Icons.email,
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                    ] else ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          event.isCompleted ? 'Event Completed' : 'Registration Closed',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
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

  Future<void> _launchEmail(String email) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      query: 'subject=Event Inquiry',
    );
    
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    }
  }
}