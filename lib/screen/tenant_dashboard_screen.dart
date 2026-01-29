import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/tenant.dart';
import 'package:intl/intl.dart';
import 'tenant_ledger_screen.dart';
import 'contract_viewer_screen.dart';
import 'maintenance_requests_screen.dart';

class TenantDashboardScreen extends StatefulWidget {
  const TenantDashboardScreen({super.key});

  @override
  State<TenantDashboardScreen> createState() => _TenantDashboardScreenState();
}

class _TenantDashboardScreenState extends State<TenantDashboardScreen> {
  Tenant? _tenantProfile;
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final profile = await ApiService().getTenantProfile();
      if (mounted) {
        setState(() {
          _tenantProfile = profile;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load profile: $e';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'My Profile',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_error),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadProfile,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadProfile,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Profile Header
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF7C4DFF), Color(0xFF536DFE)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              children: [
                                CircleAvatar(
                                  radius: 40,
                                  backgroundImage: _tenantProfile?.profilePhoto != null
                                      ? NetworkImage(ApiService.getImageUrl(_tenantProfile!.profilePhoto))
                                      : null,
                                  backgroundColor: Colors.white.withOpacity(0.3),
                                  child: _tenantProfile?.profilePhoto == null
                                      ? const Icon(Icons.person, size: 40, color: Colors.white)
                                      : null,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  _tenantProfile?.fullName ?? '',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _tenantProfile?.phone ?? '',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                                if (_tenantProfile?.email != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    _tenantProfile!.email!,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Property Information
                          _buildSectionTitle('Property Details'),
                          const SizedBox(height: 12),
                          _buildInfoCard(
                            icon: Icons.home,
                            iconColor: const Color(0xFF2196F3),
                            title: 'Property',
                            value: _tenantProfile?.propertyName ?? 'N/A',
                          ),
                          const SizedBox(height: 12),
                          if (_tenantProfile?.unitNumber != null)
                            _buildInfoCard(
                              icon: Icons.door_front_door,
                              iconColor: const Color(0xFF9C27B0),
                              title: 'Unit Number',
                              value: _tenantProfile!.unitNumber!,
                            ),
                          const SizedBox(height: 12),
                          if (_tenantProfile?.address != null)
                            _buildInfoCard(
                              icon: Icons.location_on,
                              iconColor: const Color(0xFFFF9800),
                              title: 'Address',
                              value: _tenantProfile!.address!,
                            ),

                          const SizedBox(height: 24),

                          // Financial Information
                          _buildSectionTitle('Financial Details'),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _buildStatCard(
                                  title: 'MONTHLY RENT',
                                  value: 'Rs. ${NumberFormat("#,##,###").format(_tenantProfile?.rentAmount ?? 0)}',
                                  icon: Icons.account_balance_wallet,
                                  color: const Color(0xFF4CAF50),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildStatCard(
                                  title: 'SECURITY DEPOSIT',
                                  value: 'Rs. ${NumberFormat("#,##,###").format(_tenantProfile?.depositAmount ?? 0)}',
                                  icon: Icons.security,
                                  color: const Color(0xFF2196F3),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (_tenantProfile?.depositCompleted != null)
                            _buildInfoCard(
                              icon: _tenantProfile!.depositCompleted! 
                                  ? Icons.check_circle 
                                  : Icons.pending,
                              iconColor: _tenantProfile!.depositCompleted! 
                                  ? const Color(0xFF4CAF50) 
                                  : const Color(0xFFFF9800),
                              title: 'Deposit Status',
                              value: _tenantProfile!.depositCompleted! 
                                  ? 'Completed' 
                                  : 'Pending',
                            ),

                          const SizedBox(height: 24),

                          // Lease Information
                          _buildSectionTitle('Lease Information'),
                          const SizedBox(height: 12),
                          _buildInfoCard(
                            icon: Icons.calendar_today,
                            iconColor: const Color(0xFF9C27B0),
                            title: 'Start Date',
                            value: _formatDate(_tenantProfile?.startDate),
                          ),
                          const SizedBox(height: 12),
                          if (_tenantProfile?.leaseEnd != null)
                            _buildInfoCard(
                              icon: Icons.event,
                              iconColor: const Color(0xFFE91E63),
                              title: 'Lease End',
                              value: _formatDate(_tenantProfile!.leaseEnd),
                            ),
                          const SizedBox(height: 12),
                          if (_tenantProfile?.nextRentDue != null)
                            _buildInfoCard(
                              icon: Icons.payment,
                              iconColor: const Color(0xFFFF5722),
                              title: 'Next Rent Due',
                              value: _formatDate(_tenantProfile!.nextRentDue),
                            ),

                          const SizedBox(height: 24),

                          // Quick Actions
                          _buildSectionTitle('Quick Actions'),
                          const SizedBox(height: 12),
                          _buildActionButton(
                            icon: Icons.receipt_long,
                            title: 'View Ledger',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const TenantLedgerScreen(),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 12),
                          _buildActionButton(
                            icon: Icons.description,
                            title: 'View Contract',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const ContractViewerScreen(),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 12),
                          _buildActionButton(
                            icon: Icons.build,
                            title: 'Maintenance Requests',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const MaintenanceRequestsScreen(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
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
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFE91E63)),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MMM dd, yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }
}
