import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../providers/toast_provider.dart';
import '../../services/api_service.dart';
import '../../models/alumni_model.dart';
import '../../widgets/common/glass_card.dart';
import '../../widgets/common/custom_button.dart';

class AlumniDirectoryScreen extends StatefulWidget {
  const AlumniDirectoryScreen({super.key});

  @override
  State<AlumniDirectoryScreen> createState() => _AlumniDirectoryScreenState();
}

class _AlumniDirectoryScreenState extends State<AlumniDirectoryScreen> {
  final ApiService _apiService = ApiService();
  List<AlumniProfile> _alumni = [];
  List<AlumniProfile> _filteredAlumni = [];
  bool _loading = true;

  final TextEditingController _searchController = TextEditingController();
  String _selectedDepartment = '';
  String _selectedYear = '';

  @override
  void initState() {
    super.initState();
    _loadAlumni();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAlumni() async {
    try {
      final alumni = await _apiService.getAllVerifiedAlumni();

      // Transform the response data to AlumniProfile objects
      final List<AlumniProfile> alumniProfiles = alumni.map((alumniData) {
        return AlumniProfile.fromJson(alumniData);
      }).toList();

      setState(() {
        _alumni = alumniProfiles;
        _filteredAlumni = alumniProfiles;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
      // Don't show error for no alumni available
      if (!e.toString().contains('404')) {
        Provider.of<ToastProvider>(
          context,
          listen: false,
        ).showError('Failed to load alumni directory');
      }
      setState(() {
        _alumni = [];
        _filteredAlumni = [];
      });
    }
  }

  void _filterAlumni() {
    setState(() {
      _filteredAlumni = _alumni.where((alumni) {
        final searchTerm = _searchController.text.toLowerCase();
        final matchesSearch =
            searchTerm.isEmpty ||
            alumni.name.toLowerCase().contains(searchTerm) ||
            alumni.email.toLowerCase().contains(searchTerm) ||
            (alumni.currentCompany?.toLowerCase().contains(searchTerm) ??
                false);

        final matchesDepartment =
            _selectedDepartment.isEmpty ||
            alumni.department == _selectedDepartment;

        final matchesYear =
            _selectedYear.isEmpty || alumni.graduationYear == _selectedYear;

        return matchesSearch && matchesDepartment && matchesYear;
      }).toList();
    });
  }

  Future<void> _sendConnectionRequest(
    String alumniId,
    String alumniName,
  ) async {
    try {
      await _apiService.sendConnectionRequest(
        alumniId,
        'Hi $alumniName, I would like to connect with you for mentoring and career guidance. Thank you!',
      );
      Provider.of<ToastProvider>(
        context,
        listen: false,
      ).showSuccess('Connection request sent to $alumniName!');
    } catch (e) {
      Provider.of<ToastProvider>(
        context,
        listen: false,
      ).showError('Failed to send connection request');
    }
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
        // Header with Stats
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
                        color: const Color(0xFFA855F7).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.people,
                        color: Color(0xFFA855F7),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Alumni Network',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Connect with ${_alumni.length} verified alumni',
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

                const SizedBox(height: 16),

                // Stats
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        _alumni
                            .where((a) => a.isAvailableForMentorship == true)
                            .length
                            .toString(),
                        'Mentors',
                        const Color(0xFF10B981),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildStatCard(
                        _alumni
                            .map((a) => a.department)
                            .toSet()
                            .length
                            .toString(),
                        'Departments',
                        const Color(0xFF3B82F6),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildStatCard(
                        _alumni
                            .map((a) => a.currentCompany)
                            .where((c) => c != null)
                            .toSet()
                            .length
                            .toString(),
                        'Companies',
                        const Color(0xFFA855F7),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildStatCard(
                        _alumni
                            .map((a) => a.location)
                            .where((l) => l != null)
                            .toSet()
                            .length
                            .toString(),
                        'Locations',
                        const Color(0xFFF59E0B),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // Search and Filters
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Find Alumni',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                // Search Field
                TextField(
                  controller: _searchController,
                  onChanged: (_) => _filterAlumni(),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search by name, company, position...',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                    prefixIcon: Icon(
                      Icons.search,
                      color: Colors.white.withOpacity(0.6),
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.1),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Colors.white.withOpacity(0.3),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Colors.white.withOpacity(0.3),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFF3B82F6),
                        width: 2,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Filter Row
                Row(
                  children: [
                    Expanded(
                      child: _buildFilterDropdown(
                        'Department',
                        _selectedDepartment,
                        [
                          '',
                          ..._alumni.map((a) => a.department).toSet().toList(),
                        ],
                        (value) {
                          setState(() {
                            _selectedDepartment = value ?? '';
                          });
                          _filterAlumni();
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildFilterDropdown(
                        'Year',
                        _selectedYear,
                        [
                          '',
                          ..._alumni
                              .map((a) => a.graduationYear)
                              .where((y) => y != null)
                              .cast<String>()
                              .toSet()
                              .toList(),
                        ],
                        (value) {
                          setState(() {
                            _selectedYear = value ?? '';
                          });
                          _filterAlumni();
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                Text(
                  'Showing ${_filteredAlumni.length} of ${_alumni.length} alumni',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Alumni List
        Expanded(
          child: _filteredAlumni.isEmpty
              ? Center(
                  child: GlassCard(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: const Color(0xFFA855F7).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.people,
                            color: Color(0xFFA855F7),
                            size: 40,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No Alumni Found',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try adjusting your search criteria',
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
                  padding: const EdgeInsets.all(16),
                  itemCount: _filteredAlumni.length,
                  itemBuilder: (context, index) {
                    final alumni = _filteredAlumni[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: GlassCard(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Alumni Header
                            Row(
                              children: [
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF3B82F6),
                                        Color(0xFFA855F7),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: alumni.profilePicture != null
                                      ? ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          child: Image.network(
                                            alumni.profilePicture!,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                                  return const Icon(
                                                    Icons.person,
                                                    color: Colors.white,
                                                    size: 24,
                                                  );
                                                },
                                          ),
                                        )
                                      : const Icon(
                                          Icons.person,
                                          color: Colors.white,
                                          size: 24,
                                        ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        alumni.name,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      if (alumni.currentPosition != null)
                                        Text(
                                          alumni.currentPosition!,
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(
                                              0.8,
                                            ),
                                            fontSize: 14,
                                          ),
                                        ),
                                      if (alumni.currentCompany != null)
                                        Text(
                                          alumni.currentCompany!,
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(
                                              0.7,
                                            ),
                                            fontSize: 12,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                if (alumni.isAvailableForMentorship == true)
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFF10B981,
                                      ).withOpacity(0.2),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFF10B981),
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.verified_user,
                                      color: Color(0xFF10B981),
                                      size: 16,
                                    ),
                                  ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            // Key Information
                            Row(
                              children: [
                                Expanded(
                                  child: _buildInfoCard(
                                    'Graduation',
                                    alumni.graduationYear ?? 'N/A',
                                    Icons.calendar_today,
                                    const Color(0xFF3B82F6),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _buildInfoCard(
                                    'Department',
                                    alumni.department,
                                    Icons.business,
                                    const Color(0xFF10B981),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            Row(
                              children: [
                                Expanded(
                                  child: _buildInfoCard(
                                    'Location',
                                    alumni.location ?? 'Not specified',
                                    Icons.location_on,
                                    const Color(0xFFA855F7),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _buildInfoCard(
                                    'Experience',
                                    alumni.workExperience != null
                                        ? '${alumni.workExperience}+ years'
                                        : 'Not specified',
                                    Icons.work,
                                    const Color(0xFFF59E0B),
                                  ),
                                ),
                              ],
                            ),

                            // Skills Preview
                            if (alumni.skills != null &&
                                alumni.skills!.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Skills',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.9),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    children:
                                        alumni.skills!.take(3).map((skill) {
                                          return Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(
                                                0xFF3B82F6,
                                              ).withOpacity(0.2),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: const Color(
                                                  0xFF3B82F6,
                                                ).withOpacity(0.3),
                                              ),
                                            ),
                                            child: Text(
                                              skill,
                                              style: const TextStyle(
                                                color: Color(0xFF3B82F6),
                                                fontSize: 10,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          );
                                        }).toList()..addAll(
                                          alumni.skills!.length > 3
                                              ? [
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 8,
                                                          vertical: 4,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: Colors.white
                                                          .withOpacity(0.1),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                      border: Border.all(
                                                        color: Colors.white
                                                            .withOpacity(0.2),
                                                      ),
                                                    ),
                                                    child: Text(
                                                      '+${alumni.skills!.length - 3}',
                                                      style: TextStyle(
                                                        color: Colors.white
                                                            .withOpacity(0.7),
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                  ),
                                                ]
                                              : [],
                                        ),
                                  ),
                                ],
                              ),
                            ],

                            // Mentorship Status
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: (alumni.isAvailableForMentorship == true)
                                    ? const Color(0xFF10B981).withOpacity(0.1)
                                    : Colors.white.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color:
                                      (alumni.isAvailableForMentorship == true)
                                      ? const Color(0xFF10B981).withOpacity(0.3)
                                      : Colors.white.withOpacity(0.2),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    (alumni.isAvailableForMentorship == true)
                                        ? Icons.verified_user
                                        : Icons.person,
                                    color:
                                        (alumni.isAvailableForMentorship ==
                                            true)
                                        ? const Color(0xFF10B981)
                                        : Colors.white.withOpacity(0.6),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          (alumni.isAvailableForMentorship ==
                                                  true)
                                              ? 'Available for Mentoring'
                                              : 'Connect & Network',
                                          style: TextStyle(
                                            color:
                                                (alumni.isAvailableForMentorship ==
                                                    true)
                                                ? const Color(0xFF10B981)
                                                : Colors.white.withOpacity(0.8),
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          (alumni.isAvailableForMentorship ==
                                                  true)
                                              ? 'Ready to guide and support'
                                              : 'Professional networking available',
                                          style: TextStyle(
                                            color:
                                                (alumni.isAvailableForMentorship ==
                                                    true)
                                                ? const Color(
                                                    0xFF10B981,
                                                  ).withOpacity(0.8)
                                                : Colors.white.withOpacity(0.6),
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (alumni.isAvailableForMentorship == true)
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF10B981),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Action Buttons
                            Row(
                              children: [
                                Expanded(
                                  child: CustomButton(
                                    text: 'View Profile',
                                    onPressed: () => _showAlumniProfile(alumni),
                                    variant: ButtonVariant.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: CustomButton(
                                    text: 'Contact',
                                    onPressed: () => _launchEmail(alumni.email),
                                    variant: ButtonVariant.secondary,
                                    icon: Icons.email,
                                  ),
                                ),
                              ],
                            ),

                            if (alumni.isAvailableForMentorship == true) ...[
                              const SizedBox(height: 12),
                              CustomButton(
                                text: 'Request Mentoring',
                                onPressed: () => _sendConnectionRequest(
                                  alumni.id,
                                  alumni.name,
                                ),
                                fullWidth: true,
                                variant: ButtonVariant.success,
                                icon: Icons.connect_without_contact,
                              ),
                            ],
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

  Widget _buildStatCard(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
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
                  fontSize: 12,
                ),
              ),
              isExpanded: true,
              dropdownColor: const Color(0xFF1E293B),
              style: const TextStyle(color: Colors.white, fontSize: 12),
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

  void _showAlumniProfile(AlumniProfile alumni) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.9,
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
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF3B82F6), Color(0xFFA855F7)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: alumni.profilePicture != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.network(
                              alumni.profilePicture!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(
                                  Icons.person,
                                  color: Colors.white,
                                  size: 30,
                                );
                              },
                            ),
                          )
                        : const Icon(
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
                          alumni.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (alumni.currentPosition != null)
                          Text(
                            alumni.currentPosition!,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 16,
                            ),
                          ),
                        if (alumni.currentCompany != null)
                          Text(
                            alumni.currentCompany!,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 14,
                            ),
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
                    // Contact Information
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Contact Information',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildContactRow(Icons.email, alumni.email),
                          if (alumni.phoneNumber != null)
                            _buildContactRow(Icons.phone, alumni.phoneNumber!),
                          if (alumni.location != null)
                            _buildContactRow(
                              Icons.location_on,
                              alumni.location!,
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Professional Info
                    if (alumni.bio != null || alumni.aboutMe != null)
                      GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'About',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              alumni.bio ?? alumni.aboutMe ?? '',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 14,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 24),

                    // Action Buttons
                    Column(
                      children: [
                        CustomButton(
                          text: 'Send Email',
                          onPressed: () => _launchEmail(alumni.email),
                          fullWidth: true,
                          icon: Icons.email,
                        ),
                        if (alumni.isAvailableForMentorship == true) ...[
                          const SizedBox(height: 12),
                          CustomButton(
                            text: 'Request Mentoring',
                            onPressed: () =>
                                _sendConnectionRequest(alumni.id, alumni.name),
                            fullWidth: true,
                            variant: ButtonVariant.success,
                            icon: Icons.connect_without_contact,
                          ),
                        ],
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

  Widget _buildContactRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: Colors.white.withOpacity(0.6), size: 20),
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

  Future<void> _launchEmail(String email) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      query: 'subject=Connection Request',
    );

    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    }
  }
}
