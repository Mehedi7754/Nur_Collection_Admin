import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/admin_firestore_service.dart';
import '../../utils/constants.dart';
import 'user_details_screen.dart';

/// Users list screen
class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final _adminService = AdminFirestoreService();
  List<UserModel> _users = [];
  List<UserModel> _filteredUsers = [];
  bool _isLoading = true;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    try {
      final users = await _adminService.getAllUsers();
      setState(() {
        _users = users;
        _filteredUsers = users;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load users: $e'),
            backgroundColor: AdminColors.error,
          ),
        );
      }
    }
  }

  void _filterUsers(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredUsers = _users;
      } else {
        _filteredUsers = _users.where((user) {
          final lowerQuery = query.toLowerCase();
          return (user.name?.toLowerCase().contains(lowerQuery) ?? false) ||
              user.email.toLowerCase().contains(lowerQuery);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.background,
      appBar: AppBar(
        title: const Text(
          'Users',
          style: TextStyle(color: AdminColors.text),
        ),
        backgroundColor: AdminColors.surface,
        iconTheme: const IconThemeData(color: AdminColors.text),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadUsers,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AdminColors.accent),
              ),
            )
          : Column(
              children: [
                _buildSearchBar(),
                Expanded(child: _buildUsersList()),
              ],
            ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      color: AdminColors.surface,
      padding: const EdgeInsets.all(16.0),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: AdminColors.text),
        decoration: InputDecoration(
          hintText: 'Search users...',
          hintStyle: const TextStyle(color: AdminColors.textSecondary),
          prefixIcon: const Icon(Icons.search, color: AdminColors.accent),
          filled: true,
          fillColor: AdminColors.surfaceLight,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: _filterUsers,
      ),
    );
  }

  Widget _buildUsersList() {
    if (_filteredUsers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline,
              size: 80,
              color: AdminColors.textSecondary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            const Text(
              'No users found',
              style: TextStyle(
                color: AdminColors.textSecondary,
                fontSize: 18,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: _filteredUsers.length,
      itemBuilder: (context, index) {
        final user = _filteredUsers[index];
        return Card(
          color: AdminColors.surface,
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AdminColors.accent.withOpacity(0.2),
              child: Text(
                (user.name?.isNotEmpty ?? false)
                    ? user.name![0].toUpperCase()
                    : user.email[0].toUpperCase(),
                style: const TextStyle(
                  color: AdminColors.accent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              user.name ?? 'No Name',
              style: const TextStyle(
                color: AdminColors.text,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        user.email,
                        style: const TextStyle(
                          color: AdminColors.textSecondary,
                          fontSize: 13,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (user.role != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: user.role == 'admin' 
                              ? Colors.red.withOpacity(0.1) 
                              : AdminColors.accent.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: user.role == 'admin' 
                                ? Colors.red.withOpacity(0.5) 
                                : AdminColors.accent.withOpacity(0.5),
                            width: 0.5,
                          ),
                        ),
                        child: Text(
                          user.role!.toUpperCase(),
                          style: TextStyle(
                            color: user.role == 'admin' ? Colors.red : AdminColors.accent,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (user.address != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    user.address!,
                    style: const TextStyle(
                      color: AdminColors.textSecondary,
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
            trailing: const Icon(Icons.chevron_right, color: AdminColors.textSecondary),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => UserDetailsScreen(user: user),
                ),
              ).then((_) => _loadUsers());
            },
          ),
        );
      },
    );
  }
}
