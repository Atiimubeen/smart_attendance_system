import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:smart_attendance_system/features/dashboard/admin/create_user_screen.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedRoleFilter = 'all'; // Filter by role
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_searchQuery != _searchController.text) {
      setState(() {
        _searchQuery = _searchController.text.trim();
        _isSearching = _searchQuery.isNotEmpty;
      });
    }
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _isSearching = false;
    });
  }

  // Enhanced filter function that searches multiple fields
  bool _matchesSearchQuery(Map<String, dynamic> userData) {
    if (_searchQuery.isEmpty) return true;

    final searchLower = _searchQuery.toLowerCase();
    final email = (userData['email'] as String? ?? '').toLowerCase();
    final role = (userData['role'] as String? ?? '').toLowerCase();
    final name = (userData['name'] as String? ?? '').toLowerCase();
    final firstName = (userData['firstName'] as String? ?? '').toLowerCase();
    final lastName = (userData['lastName'] as String? ?? '').toLowerCase();
    final displayName = (userData['displayName'] as String? ?? '')
        .toLowerCase();
    final id = (userData['id'] as String? ?? '').toLowerCase();
    final uid = (userData['uid'] as String? ?? '').toLowerCase();

    // Search in all possible name and email fields
    return email.contains(searchLower) ||
        role.contains(searchLower) ||
        name.contains(searchLower) ||
        firstName.contains(searchLower) ||
        lastName.contains(searchLower) ||
        displayName.contains(searchLower) ||
        id.contains(searchLower) ||
        uid.contains(searchLower) ||
        '$firstName $lastName'.toLowerCase().contains(searchLower);
  }

  // Filter by role
  bool _matchesRoleFilter(Map<String, dynamic> userData) {
    if (_selectedRoleFilter == 'all') return true;
    final userRole = userData['role'] as String? ?? 'not set';
    return userRole.toLowerCase() == _selectedRoleFilter.toLowerCase();
  }

  Future<void> _showEditRoleDialog(
    String userId,
    String currentEmail,
    String currentRole,
  ) async {
    String selectedRole = currentRole;

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Edit User Role'),
                  const SizedBox(height: 8),
                  Text(
                    currentEmail,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Select new role:'),
                  const SizedBox(height: 16),
                  RadioListTile<String>(
                    title: const Text('Admin'),
                    subtitle: const Text('Full access to all features'),
                    value: 'admin',
                    groupValue: selectedRole,
                    onChanged: (value) =>
                        setDialogState(() => selectedRole = value!),
                    activeColor: Colors.red,
                  ),
                  RadioListTile<String>(
                    title: const Text('Student'),
                    subtitle: const Text('Standard user access'),
                    value: 'student',
                    groupValue: selectedRole,
                    onChanged: (value) =>
                        setDialogState(() => selectedRole = value!),
                    activeColor: Theme.of(context).primaryColor,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: selectedRole == currentRole
                      ? null
                      : () {
                          _updateUserRole(userId, selectedRole);
                          Navigator.of(context).pop();
                        },
                  child: const Text('Update Role'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _updateUserRole(String userId, String newRole) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(userId).update({
        'role': newRole,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('User role updated to $newRole successfully!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update role: ${e.toString()}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  Widget _buildSearchAndFilterSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Search Bar
          TextField(
            controller: _searchController,
            style: Theme.of(context).textTheme.bodyMedium,
            decoration: InputDecoration(
              hintText: 'Search by email, name, role, or ID...',
              hintStyle: TextStyle(color: Theme.of(context).hintColor),
              prefixIcon: Icon(
                Icons.search,
                color: Theme.of(context).iconTheme.color,
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: Icon(
                        Icons.clear,
                        color: Theme.of(context).iconTheme.color,
                      ),
                      onPressed: _clearSearch,
                      tooltip: 'Clear search',
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Theme.of(context).dividerColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Theme.of(context).dividerColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: Theme.of(context).primaryColor,
                  width: 2,
                ),
              ),
              filled: true,
              fillColor: Theme.of(context).brightness == Brightness.dark
                  ? Theme.of(context).cardColor.withOpacity(0.5)
                  : Colors.grey[50],
            ),
          ),
          const SizedBox(height: 12),
          // Role Filter
          Row(
            children: [
              Icon(
                Icons.filter_list,
                size: 20,
                color: Theme.of(context).iconTheme.color,
              ),
              const SizedBox(width: 8),
              Text(
                'Filter by role:',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('All', 'all'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Admin', 'admin'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Student', 'student'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedRoleFilter == value;
    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected
              ? Theme.of(context).primaryColor
              : Theme.of(context).textTheme.bodyMedium?.color,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedRoleFilter = value;
        });
      },
      selectedColor: Theme.of(context).primaryColor.withOpacity(0.15),
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? Theme.of(context).cardColor.withOpacity(0.3)
          : Colors.grey[100],
      checkmarkColor: Theme.of(context).primaryColor,
      side: BorderSide(
        color: isSelected
            ? Theme.of(context).primaryColor
            : Theme.of(context).dividerColor,
      ),
    );
  }

  Widget _buildUserCard(DocumentSnapshot userDoc, int displayIndex) {
    final userData = userDoc.data() as Map<String, dynamic>;
    final userEmail = userData['email'] as String? ?? 'No Email';

    // Try multiple name fields
    String userName = '';
    if (userData['name'] != null && (userData['name'] as String).isNotEmpty) {
      userName = userData['name'] as String;
    } else if (userData['displayName'] != null &&
        (userData['displayName'] as String).isNotEmpty) {
      userName = userData['displayName'] as String;
    } else if (userData['firstName'] != null || userData['lastName'] != null) {
      final firstName = userData['firstName'] as String? ?? '';
      final lastName = userData['lastName'] as String? ?? '';
      userName = '$firstName $lastName'.trim();
    }

    final userRole = userData['role'] as String? ?? 'not set';
    final roleColor = userRole == 'admin'
        ? Colors.red.shade400
        : Theme.of(context).colorScheme.primary;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: Theme.of(context).brightness == Brightness.dark ? 4 : 2,
      color: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: roleColor,
          radius: 22,
          child: Text(
            userRole == 'admin' ? 'A' : 'S',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          userName.isNotEmpty ? userName : userEmail,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: Theme.of(context).textTheme.titleMedium?.color,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (userName.isNotEmpty)
              Text(
                userEmail,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
              ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: roleColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: roleColor.withOpacity(0.3)),
              ),
              child: Text(
                userRole.toUpperCase(),
                style: TextStyle(
                  color: roleColor,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        trailing: IconButton(
          icon: Icon(
            Icons.edit_outlined,
            color: Theme.of(context).iconTheme.color,
          ),
          onPressed: () => _showEditRoleDialog(userDoc.id, userEmail, userRole),
          tooltip: 'Edit role',
        ),
        onTap: () => _showEditRoleDialog(userDoc.id, userEmail, userRole),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Management'),
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
      ),
      body: Column(
        children: [
          _buildSearchAndFilterSection(),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Loading users...'),
                      ],
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.red[300]
                              : Colors.red[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Error loading users',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).textTheme.headlineSmall?.color,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${snapshot.error}',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).textTheme.bodyMedium?.color,
                              ),
                        ),
                      ],
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 64,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.grey[600]
                              : Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No users found',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w500,
                                color: Theme.of(
                                  context,
                                ).textTheme.titleMedium?.color,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Add your first user to get started',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).textTheme.bodyMedium?.color,
                              ),
                        ),
                      ],
                    ),
                  );
                }

                final allUsers = snapshot.data!.docs;
                final filteredUsers = allUsers.where((doc) {
                  final userData = doc.data() as Map<String, dynamic>;
                  return _matchesSearchQuery(userData) &&
                      _matchesRoleFilter(userData);
                }).toList();

                return Column(
                  children: [
                    // Results Summary
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Theme.of(context).cardColor.withOpacity(0.3)
                          : Colors.grey[50],
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Showing ${filteredUsers.length} of ${allUsers.length} users',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: Theme.of(
                                    context,
                                  ).textTheme.bodyMedium?.color,
                                ),
                          ),
                          if (_isSearching || _selectedRoleFilter != 'all')
                            TextButton.icon(
                              onPressed: () {
                                _clearSearch();
                                setState(() {
                                  _selectedRoleFilter = 'all';
                                });
                              },
                              icon: Icon(
                                Icons.clear_all,
                                size: 16,
                                color: Theme.of(
                                  context,
                                ).textTheme.labelLarge?.color,
                              ),
                              label: Text(
                                'Clear filters',
                                style: TextStyle(
                                  color: Theme.of(
                                    context,
                                  ).textTheme.labelLarge?.color,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // User List
                    Expanded(
                      child: filteredUsers.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.search_off,
                                    size: 64,
                                    color:
                                        Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? Colors.grey[600]
                                        : Colors.grey[400],
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'No users match your search',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w500,
                                          color: Theme.of(
                                            context,
                                          ).textTheme.titleMedium?.color,
                                        ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Try adjusting your search or filters',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: Theme.of(
                                            context,
                                          ).textTheme.bodyMedium?.color,
                                        ),
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      _clearSearch();
                                      setState(() {
                                        _selectedRoleFilter = 'all';
                                      });
                                    },
                                    icon: const Icon(Icons.refresh),
                                    label: const Text('Reset filters'),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.only(
                                top: 8,
                                bottom: 80,
                              ),
                              itemCount: filteredUsers.length,
                              itemBuilder: (context, index) {
                                return _buildUserCard(
                                  filteredUsers[index],
                                  index,
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const CreateUserScreen()),
          );
        },
        icon: const Icon(Icons.person_add),
        label: const Text('Add User'),
      ),
    );
  }
}
