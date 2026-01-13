import 'package:flutter/material.dart';
import '../models/tenant.dart';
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

  final Tenant _landlordTenant = Tenant(
    fullName: 'Rajiv Shrestha',
    phone: '98400744502',
    rentAmount: 0.0,
    depositAmount: 0.0,
    startDate: '2082 Poush 08',
    propertyId: 1, // Placeholder
  );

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
      body: SingleChildScrollView(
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
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                      children: [
                        const TextSpan(text: 'Settings '),
                        TextSpan(
                          text: 'Vault',
                          style: TextStyle(color: Colors.red[600]),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Manage your personal metadata and security architecture.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Profile Card
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: ProfileCard(),
            ),

            const SizedBox(height: 24),

            // Tab Buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  TabButton(
                    icon: Icons.person_outline,
                    label: 'Legal Profile',
                    isSelected: _selectedTab == 0,
                    onTap: () => setState(() => _selectedTab = 0),
                  ),
                  const SizedBox(width: 8),
                  TabButton(
                    icon: Icons.lock_outline,
                    label: 'Security Vault',
                    isSelected: _selectedTab == 1,
                    onTap: () => setState(() => _selectedTab = 1),
                  ),
                  const SizedBox(width: 8),
                  TabButton(
                    icon: Icons.account_circle_outlined,
                    label: 'Account',
                    isSelected: _selectedTab == 2,
                    onTap: () => setState(() => _selectedTab = 2),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: const Color(0xFFE91E63),
        child: const Icon(Icons.add),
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
      // Legal Profile Tab
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: IdentityDetailsCard(tenant: _landlordTenant),
        );
      case 1:
      // Security Vault Tab
        return const Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: SecurityVaultTab(),
        );
      case 2:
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