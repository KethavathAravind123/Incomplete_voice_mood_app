import 'package:flutter/material.dart';
import 'package:voicemood/features/auth/presentations/login_screen.dart';
// Ensure this import matches the path to your auth_service.dart file
import 'package:voicemood/features/auth/data/auth_services.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();

  Map<String, dynamic>? _profileData;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final data = await _authService.fetchUserProfile();

    if (data != null) {
      setState(() {
        _profileData = data;
        _isLoading = false;
      });
    } else {
      setState(() {
        _errorMessage = 'Failed to load profile. Please log in again.';
        _isLoading = false;
      });
    }
  }

  Future<void> _updateProfile(Map<String, dynamic> updatedFields) async {
    final success = await _authService.updateUserProfile(updatedFields);
    
    if (success) {
      _fetchProfile();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully!')),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Update failed. Please try again.')),
        );
      }
    }
  }

  Future<void> _deleteAccount() async {
    final success = await _authService.deleteAccount();
    
    if (success) {
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete account.')),
        );
      }
    }
  }

  void _showEditDialog(bool isDarkMode) {
    final firstNameController = TextEditingController(text: _profileData?['first_name'] ?? '');
    final phoneController = TextEditingController(text: _profileData?['phone_number'] ?? '');
    final ageController = TextEditingController(text: _profileData?['age']?.toString() ?? '');
    final bioController = TextEditingController(text: _profileData?['bio'] ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDarkMode ? const Color(0xFF1E2130) : Colors.white,
        title: Text(
          'Edit Profile',
          style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDialogField(firstNameController, 'First Name', isDarkMode),
              const SizedBox(height: 12),
              _buildDialogField(phoneController, 'Phone Number', isDarkMode, keyboardType: TextInputType.phone),
              const SizedBox(height: 12),
              _buildDialogField(ageController, 'Age', isDarkMode, keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              _buildDialogField(bioController, 'Bio', isDarkMode, maxLines: 2),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6C63FF)),
            onPressed: () {
              Navigator.pop(context);
              _updateProfile({
                'first_name': firstNameController.text.trim(),
                'phone_number': phoneController.text.trim(),
                'age': int.tryParse(ageController.text.trim()),
                'bio': bioController.text.trim(),
              });
            },
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(bool isDarkMode) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDarkMode ? const Color(0xFF1E2130) : Colors.white,
        title: const Text('Delete Account', style: TextStyle(color: Colors.redAccent)),
        content: Text(
          'Are you sure you want to permanently delete your account? This cannot be undone.',
          style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black87),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              Navigator.pop(context);
              _deleteAccount();
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: isDarkMode ? const Color(0xFF0B0D17) : const Color(0xFFF8F9FA),
        body: const Center(child: CircularProgressIndicator(color: Color(0xFF6C63FF))),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: isDarkMode ? const Color(0xFF0B0D17) : const Color(0xFFF8F9FA),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new_rounded, color: isDarkMode ? Colors.white : Colors.black87),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_errorMessage!, style: const TextStyle(color: Colors.redAccent)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchProfile,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6C63FF)),
                child: const Text('Retry', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    final String name = _profileData?['first_name'] ?? 'User';
    final String email = _profileData?['email'] ?? '';
    final String phone = _profileData?['phone_number'] ?? '';
    final String age = _profileData?['age']?.toString() ?? '';
    final String gender = _profileData?['gender'] ?? '';
    final String bio = _profileData?['bio'] ?? '';

    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF0B0D17) : const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'My Profile',
          style: TextStyle(
            color: isDarkMode ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded, color: Color(0xFF6C63FF)),
            onPressed: () => _showEditDialog(isDarkMode),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          Center(
            child: Container(
              width: 100,
              height: 100,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFFE94057)],
                ),
              ),
              child: Center(
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'U',
                  style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),

          _buildInfoTile(Icons.person_outline, 'First Name', name, isDarkMode),
          _buildInfoTile(Icons.email_outlined, 'Email', email, isDarkMode),
          _buildInfoTile(Icons.phone_outlined, 'Phone', phone.isEmpty ? 'Not provided' : phone, isDarkMode),
          _buildInfoTile(Icons.cake_outlined, 'Age', age.isEmpty ? 'Not provided' : age, isDarkMode),
          _buildInfoTile(Icons.wc_outlined, 'Gender', gender.isEmpty ? 'Not provided' : gender, isDarkMode),
          _buildInfoTile(Icons.info_outline, 'Bio', bio.isEmpty ? 'Not provided' : bio, isDarkMode),

          const SizedBox(height: 32),

          Center(
            child: TextButton.icon(
              onPressed: () => _showDeleteConfirmation(isDarkMode),
              icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
              label: const Text(
                'Delete Account',
                style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          
          const SizedBox(height: 8),

          Center(
            child: TextButton.icon(
              onPressed: () async {
                await _authService.logout();
                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                    (route) => false,
                  );
                }
              },
              icon: const Icon(Icons.logout_rounded, color: Colors.grey),
              label: const Text(
                'Log Out',
                style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value, bool isDarkMode) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDarkMode ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF6C63FF), size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: isDarkMode ? Colors.white.withOpacity(0.5) : Colors.black54,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    color: isDarkMode ? Colors.white : Colors.black87,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogField(TextEditingController controller, String label, bool isDarkMode, {TextInputType keyboardType = TextInputType.text, int maxLines = 1}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: isDarkMode ? Colors.white60 : Colors.black54),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: isDarkMode ? Colors.white24 : Colors.black26),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF6C63FF)),
        ),
      ),
    );
  }
}