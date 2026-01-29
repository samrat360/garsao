import 'package:flutter/material.dart';
import '../models/tenant.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import 'package:gharsacho/widget/identity_detail_card.dart';
import 'package:gharsacho/widget/profile_card.dart';
import 'package:gharsacho/widget/tab_button.dart';
import 'package:gharsacho/widget/security_vault_tab.dart';
import 'package:gharsacho/widget/account_tab.dart';
import 'dashboard_screen.dart';
import 'properties_screen.dart';
import 'tenants_screen.dart';
import 'finance_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _selectedTab = 0;
  int _selectedIndex = 4; // Settings is at index 4
  User? _userProfile;
  bool _isLoading = true;
  String _error = '';
  
  Tenant get _landlordTenant => Tenant(
    id: _userProfile?.id ?? 0,
    fullName: _userProfile?.fullName ?? 'N/A',
    phone: _userProfile?.phone ?? 'N/A',
    email: _userProfile?.email ?? 'N/A',
    address: _userProfile?.address ?? 'N/A',
    rentAmount: 0,
    depositAmount: 0,
    startDate: 'N/A',
    propertyId: 0,
  );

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
      final profile = await ApiService().getLandlordProfile();
      if (mounted) {
        setState(() {
          _userProfile = profile;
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
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "TODAY'S DATE",
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Colors.red[600],
                letterSpacing: 0.5,
              ),
            ),
            const Text(
              '2082 Poush 08',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.black),
            onPressed: () {},
          ),
          const Padding(
            padding: EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: Colors.grey,
              child: Text('L', style: TextStyle(color: Colors.white)),
            ),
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
              : SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Keys & Config',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Manage your configuration settings',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Profile Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ProfileCard(user: _userProfile),
            ),

            const SizedBox(height: 24),

            // Tab Buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  TabButton(
                    icon: Icons.edit_outlined,
                    label: 'Modify',
                    isSelected: _selectedTab == 0,
                    onTap: () => setState(() => _selectedTab = 0),
                  ),
                  const SizedBox(width: 8),
                  TabButton(
                    icon: Icons.lock_outline,
                    label: 'Security',
                    isSelected: _selectedTab == 1,
                    onTap: () => setState(() => _selectedTab = 1),
                  ),
                  const SizedBox(width: 8),
                  TabButton(
                    icon: Icons.card_membership_outlined,
                    label: 'Subscription',
                    isSelected: _selectedTab == 2,
                    onTap: () => setState(() => _selectedTab = 2),
                  ),
                  const SizedBox(width: 8),
                  TabButton(
                    icon: Icons.account_circle_outlined,
                    label: 'Account',
                    isSelected: _selectedTab == 3,
                    onTap: () => setState(() => _selectedTab = 3),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Tab Content
            _buildTabContent(),

            const SizedBox(height: 80), // Space for bottom nav bar
          ],
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFFE91E63),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });

          // Navigate to different screens based on index
          switch (index) {
            case 0:
            // Navigate to Dashboard
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const DashboardScreen(),
                ),
              );
              break;
            case 1:
            // Navigate to Properties
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const PropertiesScreen(),
                ),
              );
              break;
            case 2:
            // Navigate to Tenants
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const TenantsScreen(),
                ),
              );
              break;
            case 3:
            // Navigate to Finance
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const FinanceScreen(),
                ),
              );
              break;
            case 4:
            // Settings - stay on current screen
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.home_work),
            label: 'Properties',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Tenants',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: 'Finance',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_selectedTab) {
      case 0:
      // Modify Tab (Personal Details)
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: IdentityDetailsCard(
            tenant: _landlordTenant,
            onProfileUpdated: _loadProfile,
          ),
        );
      case 1:
      // Security Tab
        return const Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: SecurityVaultTab(),
        );
      case 2:
      // Subscription Tab
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Text(
                'Subscription settings coming soon',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
        );
      case 3:
      // Account Tab
        return const AccountTab();
      default:
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: IdentityDetailsCard(tenant: _landlordTenant),
        );
    }
  }
}