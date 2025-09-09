import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../providers/notification_provider.dart';
import '../../widgets/common/glass_card.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/loading_widget.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadNotifications();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadNotifications() {
    // Load mock notifications for demonstration
    final mockNotifications = [
      {
        'id': '1',
        'title': 'New Connection Request',
        'message': 'John Doe wants to connect with you',
        'type': 'CONNECTION',
        'read': false,
        'createdAt': DateTime.now().subtract(const Duration(minutes: 30)).toIso8601String(),
      },
      {
        'id': '2',
        'title': 'Event Reminder',
        'message': 'Tech Workshop starts in 1 hour',
        'type': 'EVENT',
        'read': false,
        'createdAt': DateTime.now().subtract(const Duration(hours: 1)).toIso8601String(),
      },
      {
        'id': '3',
        'title': 'Assessment Available',
        'message': 'New assessment: Data Structures Quiz',
        'type': 'ASSESSMENT',
        'read': true,
        'createdAt': DateTime.now().subtract(const Duration(hours: 3)).toIso8601String(),
      },
      {
        'id': '4',
        'title': 'New Message',
        'message': 'You have a new message from Prof. Smith',
        'type': 'MESSAGE',
        'read': true,
        'createdAt': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
      },
      {
        'id': '5',
        'title': 'System Update',
        'message': 'Campus Connect has been updated with new features',
        'type': 'SYSTEM',
        'read': false,
        'createdAt': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
      },
    ];

    ref.read(notificationProvider.notifier).loadNotifications(mockNotifications);
  }

  @override
  Widget build(BuildContext context) {
    final notificationState = ref.watch(notificationProvider);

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
                            child: Stack(
                              children: [
                                const Icon(
                                  Icons.notifications,
                                  color: Color(0xFF3B82F6),
                                  size: 28,
                                ),
                                if (notificationState.unreadCount > 0)
                                  Positioned(
                                    right: 0,
                                    top: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFEF4444),
                                        shape: BoxShape.circle,
                                      ),
                                      constraints: const BoxConstraints(
                                        minWidth: 16,
                                        minHeight: 16,
                                      ),
                                      child: Text(
                                        notificationState.unreadCount > 9
                                            ? '9+'
                                            : notificationState.unreadCount.toString(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Notifications',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '${notificationState.unreadCount} unread notifications',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (notificationState.unreadCount > 0)
                            CustomButton(
                              text: 'Mark All Read',
                              onPressed: () => ref.read(notificationProvider.notifier).markAllAsRead(),
                              icon: Icons.done_all,
                            ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Stats Row
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              notificationState.notifications.length.toString(),
                              'Total',
                              Icons.notifications,
                              const Color(0xFF3B82F6),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              notificationState.unreadCount.toString(),
                              'Unread',
                              Icons.mark_email_unread,
                              const Color(0xFFEF4444),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              _getNotificationsByType('CONNECTION').length.toString(),
                              'Connections',
                              Icons.people,
                              const Color(0xFF10B981),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              _getNotificationsByType('EVENT').length.toString(),
                              'Events',
                              Icons.event,
                              const Color(0xFFA855F7),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Tab Bar
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    color: const Color(0xFF3B82F6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white60,
                  labelStyle: const TextStyle(fontWeight: FontWeight.w600),
                  tabs: const [
                    Tab(text: 'All'),
                    Tab(text: 'Connections'),
                    Tab(text: 'Events'),
                    Tab(text: 'System'),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Notifications List
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildNotificationsList('all'),
                      _buildNotificationsList('CONNECTION'),
                      _buildNotificationsList('EVENT'),
                      _buildNotificationsList('SYSTEM'),
                    ],
                  ),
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

  Widget _buildNotificationsList(String filter) {
    final notificationState = ref.watch(notificationProvider);
    
    List<AppNotification> notifications;
    if (filter == 'all') {
      notifications = notificationState.notifications;
    } else {
      notifications = notificationState.notifications
          .where((n) => n.type == filter)
          .toList();
    }

    if (notifications.isEmpty) {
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
                  Icons.notifications_none,
                  color: Color(0xFF3B82F6),
                  size: 40,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'No Notifications',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                filter == 'all' 
                    ? 'You\'re all caught up!'
                    : 'No $filter notifications',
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
      itemCount: notifications.length,
      itemBuilder: (context, index) {
        final notification = notifications[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          child: _buildNotificationCard(notification),
        );
      },
    );
  }

  Widget _buildNotificationCard(AppNotification notification) {
    return GlassCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _getNotificationColor(notification.type).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _getNotificationIcon(notification.type),
              color: _getNotificationColor(notification.type),
              size: 24,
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
                        notification.title,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: notification.read 
                              ? FontWeight.w500 
                              : FontWeight.bold,
                        ),
                      ),
                    ),
                    if (!notification.read)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFF3B82F6),
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  notification.message,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  _formatTime(notification.createdAt),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            children: [
              if (!notification.read)
                CustomButton(
                  text: 'Mark Read',
                  onPressed: () => ref.read(notificationProvider.notifier)
                      .markAsRead(notification.id),
                  variant: ButtonVariant.secondary,
                ),
              const SizedBox(height: 8),
              _buildNotificationAction(notification),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationAction(AppNotification notification) {
    switch (notification.type) {
      case 'CONNECTION':
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomButton(
              text: 'Accept',
              onPressed: () => _handleConnectionRequest(notification.id, true),
              variant: ButtonVariant.success,
            ),
            const SizedBox(width: 8),
            CustomButton(
              text: 'Decline',
              onPressed: () => _handleConnectionRequest(notification.id, false),
              variant: ButtonVariant.danger,
            ),
          ],
        );
      case 'EVENT':
        return CustomButton(
          text: 'View Event',
          onPressed: () => _viewEvent(notification.id),
          variant: ButtonVariant.primary,
        );
      case 'ASSESSMENT':
        return CustomButton(
          text: 'Take Assessment',
          onPressed: () => _takeAssessment(notification.id),
          variant: ButtonVariant.success,
        );
      case 'MESSAGE':
        return CustomButton(
          text: 'Reply',
          onPressed: () => _replyToMessage(notification.id),
          variant: ButtonVariant.primary,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  List<AppNotification> _getNotificationsByType(String type) {
    final notificationState = ref.read(notificationProvider);
    return notificationState.notifications
        .where((n) => n.type == type)
        .toList();
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'CONNECTION':
        return const Color(0xFF10B981);
      case 'EVENT':
        return const Color(0xFF3B82F6);
      case 'ASSESSMENT':
        return const Color(0xFFA855F7);
      case 'MESSAGE':
        return const Color(0xFFF59E0B);
      case 'SYSTEM':
        return const Color(0xFF6B7280);
      default:
        return const Color(0xFF6B7280);
    }
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'CONNECTION':
        return Icons.people;
      case 'EVENT':
        return Icons.event;
      case 'ASSESSMENT':
        return Icons.quiz;
      case 'MESSAGE':
        return Icons.message;
      case 'SYSTEM':
        return Icons.info;
      default:
        return Icons.notifications;
    }
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return DateFormat('MMM dd').format(dateTime);
    }
  }

  void _handleConnectionRequest(String notificationId, bool accept) {
    // TODO: Handle connection request
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(accept ? 'Connection accepted' : 'Connection declined'),
      ),
    );
    ref.read(notificationProvider.notifier).markAsRead(notificationId);
  }

  void _viewEvent(String notificationId) {
    // TODO: Navigate to event details
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Navigating to event...')),
    );
    ref.read(notificationProvider.notifier).markAsRead(notificationId);
  }

  void _takeAssessment(String notificationId) {
    // TODO: Navigate to assessment
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Opening assessment...')),
    );
    ref.read(notificationProvider.notifier).markAsRead(notificationId);
  }

  void _replyToMessage(String notificationId) {
    // TODO: Navigate to chat
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Opening chat...')),
    );
    ref.read(notificationProvider.notifier).markAsRead(notificationId);
  }
}