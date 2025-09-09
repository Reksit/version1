import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../providers/auth_provider.dart';
import '../../widgets/common/glass_card.dart';
import '../../widgets/common/custom_button.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  // Notification Settings
  bool _pushNotifications = true;
  bool _emailNotifications = true;
  bool _eventReminders = true;
  bool _connectionRequests = true;
  bool _assessmentNotifications = true;
  bool _chatMessages = true;
  
  // Privacy Settings
  bool _profileVisibility = true;
  bool _showEmail = false;
  bool _showPhone = false;
  bool _allowDirectMessages = true;
  bool _showOnlineStatus = true;
  
  // App Settings
  bool _darkMode = true;
  String _language = 'English';
  bool _autoSync = true;
  bool _offlineMode = false;
  
  // Security Settings
  bool _twoFactorAuth = false;
  bool _biometricLogin = false;
  bool _sessionTimeout = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      setState(() {
        // Notification Settings
        _pushNotifications = prefs.getBool('push_notifications') ?? true;
        _emailNotifications = prefs.getBool('email_notifications') ?? true;
        _eventReminders = prefs.getBool('event_reminders') ?? true;
        _connectionRequests = prefs.getBool('connection_requests') ?? true;
        _assessmentNotifications = prefs.getBool('assessment_notifications') ?? true;
        _chatMessages = prefs.getBool('chat_messages') ?? true;
        
        // Privacy Settings
        _profileVisibility = prefs.getBool('profile_visibility') ?? true;
        _showEmail = prefs.getBool('show_email') ?? false;
        _showPhone = prefs.getBool('show_phone') ?? false;
        _allowDirectMessages = prefs.getBool('allow_direct_messages') ?? true;
        _showOnlineStatus = prefs.getBool('show_online_status') ?? true;
        
        // App Settings
        _darkMode = prefs.getBool('dark_mode') ?? true;
        _language = prefs.getString('language') ?? 'English';
        _autoSync = prefs.getBool('auto_sync') ?? true;
        _offlineMode = prefs.getBool('offline_mode') ?? false;
        
        // Security Settings
        _twoFactorAuth = prefs.getBool('two_factor_auth') ?? false;
        _biometricLogin = prefs.getBool('biometric_login') ?? false;
        _sessionTimeout = prefs.getBool('session_timeout') ?? true;
      });
    } catch (e) {
      print('Failed to load settings: $e');
    }
  }

  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Notification Settings
      await prefs.setBool('push_notifications', _pushNotifications);
      await prefs.setBool('email_notifications', _emailNotifications);
      await prefs.setBool('event_reminders', _eventReminders);
      await prefs.setBool('connection_requests', _connectionRequests);
      await prefs.setBool('assessment_notifications', _assessmentNotifications);
      await prefs.setBool('chat_messages', _chatMessages);
      
      // Privacy Settings
      await prefs.setBool('profile_visibility', _profileVisibility);
      await prefs.setBool('show_email', _showEmail);
      await prefs.setBool('show_phone', _showPhone);
      await prefs.setBool('allow_direct_messages', _allowDirectMessages);
      await prefs.setBool('show_online_status', _showOnlineStatus);
      
      // App Settings
      await prefs.setBool('dark_mode', _darkMode);
      await prefs.setString('language', _language);
      await prefs.setBool('auto_sync', _autoSync);
      await prefs.setBool('offline_mode', _offlineMode);
      
      // Security Settings
      await prefs.setBool('two_factor_auth', _twoFactorAuth);
      await prefs.setBool('biometric_login', _biometricLogin);
      await prefs.setBool('session_timeout', _sessionTimeout);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settings saved successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to save settings')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;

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
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6B7280).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.settings,
                          color: Color(0xFF6B7280),
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Settings',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Customize your Campus Connect experience',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                      CustomButton(
                        text: 'Save',
                        onPressed: _saveSettings,
                        icon: Icons.save,
                      ),
                    ],
                  ),
                ),
              ),

              // Settings Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      // Account Information
                      if (user != null)
                        GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Account Information',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              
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
                                          user.name,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          user.email,
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(0.8),
                                            fontSize: 14,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _getRoleColor(user.role).withOpacity(0.2),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(
                                              color: _getRoleColor(user.role).withOpacity(0.3),
                                            ),
                                          ),
                                          child: Text(
                                            user.role.toUpperCase(),
                                            style: TextStyle(
                                              color: _getRoleColor(user.role),
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                            ),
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

                      // Notification Settings
                      _buildSettingsSection(
                        'Notification Preferences',
                        Icons.notifications,
                        const Color(0xFF3B82F6),
                        [
                          _buildSwitchTile(
                            'Push Notifications',
                            'Receive push notifications on your device',
                            _pushNotifications,
                            (value) => setState(() => _pushNotifications = value),
                          ),
                          _buildSwitchTile(
                            'Email Notifications',
                            'Receive notifications via email',
                            _emailNotifications,
                            (value) => setState(() => _emailNotifications = value),
                          ),
                          _buildSwitchTile(
                            'Event Reminders',
                            'Get reminded about upcoming events',
                            _eventReminders,
                            (value) => setState(() => _eventReminders = value),
                          ),
                          _buildSwitchTile(
                            'Connection Requests',
                            'Notifications for new connection requests',
                            _connectionRequests,
                            (value) => setState(() => _connectionRequests = value),
                          ),
                          _buildSwitchTile(
                            'Assessment Notifications',
                            'Notifications for new assessments',
                            _assessmentNotifications,
                            (value) => setState(() => _assessmentNotifications = value),
                          ),
                          _buildSwitchTile(
                            'Chat Messages',
                            'Notifications for new messages',
                            _chatMessages,
                            (value) => setState(() => _chatMessages = value),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Privacy Settings
                      _buildSettingsSection(
                        'Privacy & Visibility',
                        Icons.privacy_tip,
                        const Color(0xFF10B981),
                        [
                          _buildSwitchTile(
                            'Profile Visibility',
                            'Make your profile visible to others',
                            _profileVisibility,
                            (value) => setState(() => _profileVisibility = value),
                          ),
                          _buildSwitchTile(
                            'Show Email Address',
                            'Display email in your public profile',
                            _showEmail,
                            (value) => setState(() => _showEmail = value),
                          ),
                          _buildSwitchTile(
                            'Show Phone Number',
                            'Display phone number in your profile',
                            _showPhone,
                            (value) => setState(() => _showPhone = value),
                          ),
                          _buildSwitchTile(
                            'Allow Direct Messages',
                            'Let others send you direct messages',
                            _allowDirectMessages,
                            (value) => setState(() => _allowDirectMessages = value),
                          ),
                          _buildSwitchTile(
                            'Show Online Status',
                            'Display when you\'re online',
                            _showOnlineStatus,
                            (value) => setState(() => _showOnlineStatus = value),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // App Settings
                      _buildSettingsSection(
                        'App Preferences',
                        Icons.phone_android,
                        const Color(0xFFA855F7),
                        [
                          _buildSwitchTile(
                            'Dark Mode',
                            'Use dark theme throughout the app',
                            _darkMode,
                            (value) => setState(() => _darkMode = value),
                          ),
                          _buildDropdownTile(
                            'Language',
                            'Choose your preferred language',
                            _language,
                            ['English', 'Tamil', 'Hindi'],
                            (value) => setState(() => _language = value!),
                          ),
                          _buildSwitchTile(
                            'Auto Sync',
                            'Automatically sync data when online',
                            _autoSync,
                            (value) => setState(() => _autoSync = value),
                          ),
                          _buildSwitchTile(
                            'Offline Mode',
                            'Enable offline functionality',
                            _offlineMode,
                            (value) => setState(() => _offlineMode = value),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Security Settings
                      _buildSettingsSection(
                        'Security & Authentication',
                        Icons.security,
                        const Color(0xFFEF4444),
                        [
                          _buildSwitchTile(
                            'Two-Factor Authentication',
                            'Add an extra layer of security',
                            _twoFactorAuth,
                            (value) => setState(() => _twoFactorAuth = value),
                          ),
                          _buildSwitchTile(
                            'Biometric Login',
                            'Use fingerprint or face unlock',
                            _biometricLogin,
                            (value) => setState(() => _biometricLogin = value),
                          ),
                          _buildSwitchTile(
                            'Auto Session Timeout',
                            'Automatically log out after inactivity',
                            _sessionTimeout,
                            (value) => setState(() => _sessionTimeout = value),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Action Buttons
                      GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Account Actions',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 20),
                            
                            CustomButton(
                              text: 'Change Password',
                              onPressed: _changePassword,
                              fullWidth: true,
                              icon: Icons.lock,
                              variant: ButtonVariant.secondary,
                            ),
                            
                            const SizedBox(height: 12),
                            
                            CustomButton(
                              text: 'Export Data',
                              onPressed: _exportData,
                              fullWidth: true,
                              icon: Icons.download,
                              variant: ButtonVariant.secondary,
                            ),
                            
                            const SizedBox(height: 12),
                            
                            CustomButton(
                              text: 'Delete Account',
                              onPressed: _deleteAccount,
                              fullWidth: true,
                              icon: Icons.delete_forever,
                              variant: ButtonVariant.danger,
                            ),
                            
                            const SizedBox(height: 20),
                            
                            CustomButton(
                              text: 'Sign Out',
                              onPressed: _signOut,
                              fullWidth: true,
                              icon: Icons.logout,
                              variant: ButtonVariant.warning,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),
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

  Widget _buildSettingsSection(
    String title,
    IconData icon,
    Color color,
    List<Widget> children,
  ) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    void Function(bool) onChanged,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF3B82F6),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownTile(
    String title,
    String subtitle,
    String value,
    List<String> options,
    void Function(String?) onChanged,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white.withOpacity(0.3)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                dropdownColor: const Color(0xFF1E293B),
                style: const TextStyle(color: Colors.white),
                items: options.map((option) {
                  return DropdownMenuItem(
                    value: option,
                    child: Text(option),
                  );
                }).toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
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

  void _changePassword() {
    // TODO: Navigate to change password screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Change password feature coming soon')),
    );
  }

  void _exportData() {
    // TODO: Implement data export
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Data export feature coming soon')),
    );
  }

  void _deleteAccount() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text(
          'Delete Account',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to delete your account? This action cannot be undone.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Implement account deletion
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Account deletion feature coming soon')),
              );
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _signOut() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text(
          'Sign Out',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to sign out?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(authProvider.notifier).logout();
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}