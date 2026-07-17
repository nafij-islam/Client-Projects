import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../auth/auth_provider.dart';
import '../medicines/add_edit_medicine_screen.dart';
import '../stock_in/stock_in_screen.dart';
import '../stock_out/stock_out_screen.dart';
import '../current_stock/current_stock_screen.dart';
import '../suppliers/suppliers_screen.dart';
import '../expiry_alert/expiry_alert_screen.dart';
import '../reports/reports_screen.dart';
import '../settings/settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentTabIndex =
      0; // 0: Home, 1: Medicines, 2: Stock, 3: Reports, 4: Settings

  // Handles page switching
  Widget _buildBody(bool isDesktop, bool isTablet) {
    switch (_currentTabIndex) {
      case 0:
        return _buildHomeTab(isDesktop, isTablet);
      case 1:
        return const AddEditMedicineScreen();
      case 2:
        return const CurrentStockScreen();
      case 3:
        return const ReportsScreen();
      case 4:
        return const SettingsScreen();
      default:
        return _buildHomeTab(isDesktop, isTablet);
    }
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text(
            'Are you sure you want to log out from the application?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Provider.of<AuthProvider>(context, listen: false).logout();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab(bool isDesktop, bool isTablet) {
    final gridCount = isDesktop ? 4 : (isTablet ? 3 : 2);
    final cardHeight = isDesktop ? 180.0 : (isTablet ? 160.0 : 130.0);
    final double childAspectRatio = isDesktop ? 1.3 : (isTablet ? 1.2 : 1.1);

    // Default password warning banner
    final authProvider = Provider.of<AuthProvider>(context);
    final showPasswordWarning = authProvider.isUsingDefaultPassword();

    final menuCards = [
      _MenuCardItem(
        title: 'Add Medicine',
        icon: Icons.add_box_outlined,
        color: AppTheme.primaryGreen,
        onTap: () {
          // Switch to Medicines tab, or open AddEditMedicineScreen directly
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditMedicineScreen()),
          );
        },
      ),
      _MenuCardItem(
        title: 'Stock In',
        icon: Icons.file_upload_outlined,
        color: const Color(0xff2d9cdb),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const StockInScreen()),
          );
        },
      ),
      _MenuCardItem(
        title: 'Stock Out / Sales',
        icon: Icons.file_download_outlined,
        color: const Color(0xfff2994a),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const StockOutScreen()),
          );
        },
      ),
      _MenuCardItem(
        title: 'Current Stock',
        icon: Icons.inventory_2_outlined,
        color: const Color(0xff139a8c),
        onTap: () {
          setState(() {
            _currentTabIndex = 2; // Stock tab
          });
        },
      ),
      _MenuCardItem(
        title: 'Suppliers',
        icon: Icons.business_outlined,
        color: const Color(0xff9b51e0),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SuppliersScreen()),
          );
        },
      ),
      _MenuCardItem(
        title: 'Expiry Alert',
        icon: Icons.warning_amber_outlined,
        color: const Color(0xfff2c94c),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ExpiryAlertScreen()),
          );
        },
      ),
      _MenuCardItem(
        title: 'Reports',
        icon: Icons.analytics_outlined,
        color: const Color(0xffeb5757),
        onTap: () {
          setState(() {
            _currentTabIndex = 3; // Reports tab
          });
        },
      ),
      _MenuCardItem(
        title: 'Settings',
        icon: Icons.settings_outlined,
        color: const Color(0xff4f5d75),
        onTap: () {
          setState(() {
            _currentTabIndex = 4; // Settings tab
          });
        },
      ),
    ];

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1200),
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Default Password Warning
              if (showPasswordWarning)
                Card(
                  color: AppTheme.warning.withOpacity(0.15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: AppTheme.warning, width: 1),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 12.0),
                    child: Row(
                      children: [
                        const Icon(Icons.warning, color: AppTheme.warning),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Warning: You are using the default password. Please change it from Settings to secure your data.',
                            style: TextStyle(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _currentTabIndex = 4; // Settings tab
                            });
                          },
                          child: const Text('Change Now',
                              style: TextStyle(color: AppTheme.primaryGreen)),
                        ),
                      ],
                    ),
                  ),
                ),
              if (showPasswordWarning) const SizedBox(height: 12),

              // Header Row
              Row(
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGreen.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.pets,
                        size: 36, color: AppTheme.primaryGreen),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Animal Care Stock',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryGreen,
                          ),
                        ),
                        Text(
                          'Manage Your Veterinary Medicine Stock Easily & Efficiently',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 36),

              // Cards Grid
              Expanded(
                child: GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: gridCount,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: childAspectRatio,
                  ),
                  itemCount: menuCards.length,
                  itemBuilder: (context, index) {
                    final item = menuCards[index];
                    return InkWell(
                      onTap: item.onTap,
                      borderRadius: BorderRadius.circular(20),
                      child: Ink(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              item.color,
                              item.color.withOpacity(0.85),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: item.color.withOpacity(0.25),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                          border: Border.all(
                            color: Colors.white.withOpacity(0.18),
                            width: 1.2,
                          ),
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              right: -10,
                              bottom: -10,
                              child: Icon(
                                item.icon,
                                size: cardHeight * 0.6,
                                color: Colors.white.withOpacity(0.12),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Icon(
                                    item.icon,
                                    size: isDesktop ? 40 : 32,
                                    color: Colors.white,
                                  ),
                                  Text(
                                    item.title,
                                    style: TextStyle(
                                      fontSize: isDesktop ? 18 : 15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 1024;
    final isTablet = size.width >= 600 && size.width <= 1024;

    if (isDesktop || isTablet) {
      // Wide layouts: NavigationRail / Sidebar
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              extended: isDesktop, // Extended to full sidebar on Desktop
              minWidth: 72,
              minExtendedWidth: 200,
              backgroundColor: AppTheme.surface,
              selectedIndex: _currentTabIndex,
              onDestinationSelected: (index) {
                if (index == 5) {
                  _showLogoutDialog();
                } else {
                  setState(() {
                    _currentTabIndex = index;
                  });
                }
              },
              leading: Container(
                margin: const EdgeInsets.only(top: 24, bottom: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.pets,
                        color: AppTheme.primaryGreen, size: 28),
                    if (isDesktop) ...[
                      const SizedBox(width: 8),
                      const Text(
                        'Animal Care',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryGreen,
                          fontSize: 16,
                        ),
                      ),
                    ]
                  ],
                ),
              ),
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: Text('Home'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.medication_outlined),
                  selectedIcon: Icon(Icons.medication),
                  label: Text('Medicines'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.inventory_2_outlined),
                  selectedIcon: Icon(Icons.inventory_2),
                  label: Text('Stock'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.bar_chart_outlined),
                  selectedIcon: Icon(Icons.bar_chart),
                  label: Text('Reports'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings),
                  label: Text('Settings'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.logout, color: AppTheme.danger),
                  label:
                      Text('Logout', style: TextStyle(color: AppTheme.danger)),
                ),
              ],
            ),
            const VerticalDivider(
                thickness: 1, width: 1, color: Colors.black12),
            Expanded(child: _buildBody(isDesktop, isTablet)),
          ],
        ),
      );
    } else {
      // Mobile layout: BottomNavigationBar
      return Scaffold(
        body: SafeArea(child: _buildBody(false, false)),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentTabIndex,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppTheme.primaryGreen,
          unselectedItemColor: AppTheme.textSecondary,
          backgroundColor: AppTheme.surface,
          onTap: (index) {
            if (index == 5) {
              _showLogoutDialog();
            } else {
              setState(() {
                _currentTabIndex = index;
              });
            }
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.medication_outlined),
              activeIcon: Icon(Icons.medication),
              label: 'Medicines',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.inventory_2_outlined),
              activeIcon: Icon(Icons.inventory_2),
              label: 'Stock',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart_outlined),
              activeIcon: Icon(Icons.bar_chart),
              label: 'Reports',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined),
              activeIcon: Icon(Icons.settings),
              label: 'Settings',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.logout, color: AppTheme.danger),
              label: 'Logout',
            ),
          ],
        ),
      );
    }
  }
}

class _MenuCardItem {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  _MenuCardItem({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}
