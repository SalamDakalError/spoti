import 'package:flutter/material.dart';
import 'package:spoti/theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        children: [
          _buildUserSection(),
          const _SettingsSectionTitle(title: 'Account'),
          _buildSettingsTile(Icons.account_circle_outlined, 'Account', 'Manage your account'),
          _buildSettingsTile(Icons.lock_outline, 'Data & privacy', 'Manage your data'),
          const _SettingsSectionTitle(title: 'Content'),
          _buildSettingsTile(Icons.language_outlined, 'Language', 'Choose your language'),
          _buildSettingsTile(Icons.explicit_outlined, 'Explicit content', 'Allow explicit content'),
          const _SettingsSectionTitle(title: 'Devices'),
          _buildSettingsTile(Icons.devices_outlined, 'Connect to a device', 'Listen on other devices'),
          const _SettingsSectionTitle(title: 'Storage'),
          _buildSettingsTile(Icons.storage_outlined, 'Storage', 'View storage usage'),
          const SizedBox(height: 32),
          Center(
            child: TextButton(
              onPressed: () {},
              child: const Text('LOG OUT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            ),
          ),
          const SizedBox(height: 16),
          const Center(
            child: Text('Version 1.0.0+1', style: TextStyle(color: AppTheme.spotifyGray, fontSize: 12)),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildUserSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundColor: AppTheme.spotifyDimGray,
            child: Text('U', style: TextStyle(color: Colors.white, fontSize: 24)),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('User', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 0),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('View Profile', style: TextStyle(color: AppTheme.spotifyGray, fontSize: 14)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile(IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.spotifyGray),
      title: Text(title, style: const TextStyle(fontSize: 16)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 13, color: AppTheme.spotifyGray)),
      trailing: const Icon(Icons.chevron_right, color: AppTheme.spotifyGray),
      onTap: () {},
    );
  }
}

class _SettingsSectionTitle extends StatelessWidget {
  final String title;
  const _SettingsSectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
      ),
    );
  }
}
