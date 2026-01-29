import 'package:flutter/material.dart';
import '../screen/change_password_screen.dart';

class SecurityVaultTab extends StatelessWidget {
  const SecurityVaultTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildSecurityItem(
          context: context,
          icon: Icons.lock_outline,
          title: 'Update Password',
          subtitle: 'Change your authentication credentials',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ChangePasswordScreen(),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        _buildSecurityItem(
          context: context,
          icon: Icons.fingerprint,
          title: 'Biometric Authentication',
          subtitle: 'Enable fingerprint or face recognition',
          isSwitch: true,
          switchValue: true,
          onChanged: (value) {
            // Handle biometric toggle
          },
        ),
        const SizedBox(height: 16),
        _buildSecurityItem(
          context: context,
          icon: Icons.security_outlined,
          title: 'Two-Factor Authentication',
          subtitle: 'Add an extra layer of security',
          isSwitch: true,
          switchValue: false,
          onChanged: (value) {
            // Handle 2FA toggle
          },
        ),
        const SizedBox(height: 16),
        _buildSecurityItem(
          context: context,
          icon: Icons.history,
          title: 'Login History',
          subtitle: 'Check your recent active sessions',
          onTap: () {
            // Handle login history
          },
        ),
      ],
    );
  }

  Widget _buildSecurityItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    bool isSwitch = false,
    bool switchValue = false,
    ValueChanged<bool>? onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.red[50],
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.red[600]),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
          ),
        ),
        trailing: isSwitch
            ? Switch(
                value: switchValue,
                onChanged: onChanged,
                activeThumbColor: Colors.red[600],
              )
            : const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}