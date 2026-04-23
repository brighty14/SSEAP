import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/providers/auth_provider.dart';
import 'dart:convert';
import '../providers/profile_provider.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, provider, child) {
        final profile = provider.userProfile;

        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (profile == null) {
          return const Center(child: Text('Profile not found.'));
        }

        Widget avatarWidget;
        if (profile.profilePic != null && profile.profilePic!.isNotEmpty) {
          try {
            avatarWidget = CircleAvatar(
              radius: 50,
              backgroundColor: AppTheme.primary,
              backgroundImage: profile.profilePic!.startsWith('http') ? NetworkImage(profile.profilePic!) as ImageProvider : MemoryImage(base64Decode(profile.profilePic!)),
            );
          } catch (e) {
            avatarWidget = const SizedBox.shrink();
          }
        } else {
          avatarWidget = const SizedBox.shrink();
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (profile.profilePic != null && profile.profilePic!.isNotEmpty) ...[
                avatarWidget,
                const SizedBox(height: 16),
              ],
              Text(
                profile.name ?? 'Guest User',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              Text(
                profile.phone,
                style: const TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              
              _buildSectionTitle('Basic Details'),
              _buildInfoRow('Full Name', profile.name ?? 'N/A'),
              _buildInfoRow('Date of Birth', profile.dob ?? 'N/A'),
              _buildInfoRow('Gender', profile.gender ?? 'N/A'),
              _buildInfoRow('Aadhaar', profile.aadhaar ?? 'N/A'),
              
              const SizedBox(height: 16),
              _buildSectionTitle('Address Details'),
              _buildInfoRow('State', profile.state ?? 'N/A'),
              _buildInfoRow('District', profile.district ?? 'N/A'),
              _buildInfoRow('Pincode', profile.pincode ?? 'N/A'),
              
              const SizedBox(height: 16),
              _buildSectionTitle('Work & Finances'),
              _buildInfoRow('Occupation', profile.occupation ?? 'N/A'),
              _buildInfoRow('Income Level', profile.incomeLevel ?? 'N/A'),

              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () {
                  context.push('/profile_setup');
                },
                icon: const Icon(Icons.edit),
                label: const Text('Update Profile'),
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () async {
                  context.read<AuthProvider>().resetState(); // Clear state
                  if (context.mounted) {
                    context.go('/login');
                  }
                },
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentRed),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primary),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16, color: Colors.black87)),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
