import 'package:flutter/material.dart';
import '../models/tenant.dart';
import '../screen/edit_profile_screen.dart';

class IdentityDetailsCard extends StatelessWidget {
  final Tenant tenant;
  final VoidCallback? onProfileUpdated;

  const IdentityDetailsCard({
    super.key,
    required this.tenant,
    this.onProfileUpdated,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;

        return Container(
          padding: EdgeInsets.all(isMobile ? 16 : 32),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with icon and modify button
              if (isMobile) ...[
                Row(
                  children: [
                    _buildIcon(),
                    const SizedBox(width: 16),
                    Expanded(child: _buildTitleText()),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: _buildModifyButton(context),
                ),
              ] else ...[
                Row(
                  children: [
                    _buildIcon(),
                    const SizedBox(width: 16),
                    Expanded(child: _buildTitleText()),
                    _buildModifyButton(context),
                  ],
                ),
              ],

              const SizedBox(height: 32),

              // Information Grid
              if (isMobile) ...[
                Column(
                  children: [
                    _buildLeftColumnInfo(),
                    const SizedBox(height: 24),
                    _buildRightColumnInfo(),
                  ],
                ),
              ] else ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildLeftColumnInfo()),
                    const SizedBox(width: 32),
                    Expanded(child: _buildRightColumnInfo()),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildIcon() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        Icons.person_outline,
        color: Colors.red[600],
        size: 28,
      ),
    );
  }

  Widget _buildTitleText() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Detailed Identity',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'Personal and contact information',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildModifyButton(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const EditProfileScreen(),
          ),
        );
        if (result == true && onProfileUpdated != null) {
          onProfileUpdated!();
        }
      },
      icon: const Icon(Icons.edit_outlined, size: 16),
      label: const Text('Modify'),
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.grey[700],
        side: BorderSide(color: Colors.grey[300]!),
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  Widget _buildLeftColumnInfo() {
    return Column(
      children: [
        _buildInfoField(
          label: 'FULL LEGAL NAME',
          value: tenant.fullName,
        ),
        const SizedBox(height: 24),
        _buildInfoField(
          label: 'REGISTERED PHONE',
          value: tenant.phone,
        ),
      ],
    );
  }

  Widget _buildRightColumnInfo() {
    return Column(
      children: [
        _buildInfoField(
          label: 'EMAIL ADDRESS',
          value: tenant.email ?? 'N/A',
        ),
        const SizedBox(height: 24),
        _buildInfoField(
          label: 'ADDRESS',
          value: tenant.address ?? 'N/A',
        ),
      ],
    );
  }

  Widget _buildInfoField({
    required String label,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
        ),
      ],
    );
  }
}
