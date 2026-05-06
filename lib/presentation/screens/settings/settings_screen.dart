// lib/presentation/screens/settings/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_router.dart';
import '../../providers/app_providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _name = '';
  String _email = '';
  String _org = '';
  bool _autoSync = true;
  String? _lastSync;
  bool _syncing = false;
  bool? _isOnline;

  @override
  void initState() {
    super.initState();
    _load();
    _checkConnectivity();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _name = prefs.getString(AppConstants.keyUserName) ?? '';
      _email = prefs.getString(AppConstants.keyUserEmail) ?? '';
      _org = prefs.getString(AppConstants.keyOrgName) ?? '';
      _autoSync = prefs.getBool(AppConstants.keyAutoSync) ?? true;
      _lastSync = prefs.getString(AppConstants.keyLastSync);
    });
  }

  Future<void> _checkConnectivity() async {
    final results = await Connectivity().checkConnectivity();
    setState(() {
      _isOnline =
          !results.contains(ConnectivityResult.none) && results.isNotEmpty;
    });
  }

  Future<void> _syncNow() async {
    setState(() => _syncing = true);
    // Simulate sync
    await Future.delayed(const Duration(seconds: 2));
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().toIso8601String();
    await prefs.setString(AppConstants.keyLastSync, now);
    setState(() {
      _syncing = false;
      _lastSync = now;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Data synced successfully!')),
      );
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Sign Out',
          style: TextStyle(fontFamily: 'Poppins', color: AppColors.textPrimary),
        ),
        content: const Text(
          'Are you sure you want to sign out?',
          style: TextStyle(
            fontFamily: 'Poppins',
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyIsLoggedIn, false);
    if (!mounted) return;
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profile Card
          _ProfileCard(
            name: _name,
            email: _email,
            org: _org,
          ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0),

          const SizedBox(height: 20),
          _sectionLabel('Connectivity'),

          // Online status
          _SettingsTile(
            icon: _isOnline == true
                ? Icons.wifi_rounded
                : Icons.wifi_off_rounded,
            iconColor: _isOnline == true ? AppColors.success : AppColors.error,
            title: _isOnline == true ? 'Online' : 'Offline',
            subtitle: _isOnline == true
                ? 'Connected to internet'
                : 'Working in offline mode',
            trailing: _isOnline == null
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    _isOnline! ? Icons.circle : Icons.circle,
                    color: _isOnline! ? AppColors.success : AppColors.error,
                    size: 10,
                  ),
          ).animate(delay: 100.ms).fadeIn(),

          // Sync now
          _SettingsTile(
            icon: Icons.sync_rounded,
            iconColor: AppColors.primary,
            title: 'Sync Data Now',
            subtitle: _lastSync != null
                ? 'Last synced: ${_formatSync(_lastSync!)}'
                : 'Never synced',
            trailing: _syncing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textHint,
                  ),
            onTap: _isOnline == true ? _syncNow : null,
          ).animate(delay: 150.ms).fadeIn(),

          // Auto sync toggle
          _SettingsTile(
            icon: Icons.auto_mode_rounded,
            iconColor: AppColors.accent,
            title: 'Auto Sync',
            subtitle: 'Sync automatically when online',
            trailing: Switch(
              value: _autoSync,
              activeThumbColor: AppColors.primary,
              onChanged: (v) async {
                setState(() => _autoSync = v);
                final prefs = await SharedPreferences.getInstance();
                prefs.setBool(AppConstants.keyAutoSync, v);
              },
            ),
          ).animate(delay: 200.ms).fadeIn(),

          const SizedBox(height: 20),
          _sectionLabel('About'),

          _SettingsTile(
            icon: Icons.info_outline_rounded,
            iconColor: AppColors.info,
            title: 'App Version',
            subtitle: '${AppConstants.appName} v${AppConstants.appVersion}',
          ).animate(delay: 250.ms).fadeIn(),

          _SettingsTile(
            icon: Icons.storage_rounded,
            iconColor: AppColors.primary,
            title: 'Local Storage',
            subtitle: 'Data stored securely on device with Hive',
          ).animate(delay: 300.ms).fadeIn(),

          _SettingsTile(
            icon: Icons.security_rounded,
            iconColor: AppColors.success,
            title: 'Offline First',
            subtitle: 'Full functionality without internet',
          ).animate(delay: 350.ms).fadeIn(),

          const SizedBox(height: 20),
          _sectionLabel('Account'),

          _SettingsTile(
            icon: Icons.logout_rounded,
            iconColor: AppColors.error,
            title: 'Sign Out',
            subtitle: 'Your data will remain on device',
            onTap: _logout,
          ).animate(delay: 400.ms).fadeIn(),

          const SizedBox(height: 30),

          Center(
            child: Text(
              '${AppConstants.appName} • Built with Flutter & Hive\nOffline-first Event Management',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                color: AppColors.textHint,
                height: 1.6,
              ),
            ),
          ).animate(delay: 450.ms).fadeIn(),
        ],
      ),
    );
  }

  String _formatSync(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      return '${dt.day}/${dt.month} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return iso;
    }
  }

  Widget _sectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final String name;
  final String email;
  final String org;
  const _ProfileCard({
    required this.name,
    required this.email,
    required this.org,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E1040), Color(0xFF1A2040)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.primary.withOpacity(0.2),
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                fontSize: 24,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  email,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  org,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: AppColors.textHint,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.glassBorder, width: 0.5),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 18),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 11,
            color: AppColors.textHint,
          ),
        ),
        trailing:
            trailing ??
            (onTap != null
                ? const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textHint,
                  )
                : null),
      ),
    );
  }
}
