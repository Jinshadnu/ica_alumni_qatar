import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';

import '../../routes/app_routes.dart';
import '../../providers/auth_provider.dart';
import '../tabs/batches_tab_page.dart';
import '../tabs/card_tab_page.dart';
import '../tabs/chat_tab_page.dart';
import '../tabs/events_tab_page.dart';
import '../tabs/home_tab_page.dart';
import '../tabs/profile_tab_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _currentIndex = 2; // Home (index 2) is default

  static final Uri _aboutIcaAlumniUri = Uri.parse(
    'https://drive.google.com/file/d/1V500j16Bbl0C963-Rx64evNplz2CRoEU/view',
  );

  final List<Widget> _pages = [
    const BatchesTabPage(),
    const EventsTabPage(),
    const HomeTabPage(),
    const CardTabPage(),
    const ChatTabPage(),
    const ProfileTabPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar removed to allow each tab to have its own header/style
      drawer: _buildDrawer(context),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.only(left: 16, right: 16, bottom: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            elevation: 0,
            selectedItemColor: const Color(0xFF0D3B36),
            unselectedItemColor: Colors.grey,
            showUnselectedLabels: true,
            selectedLabelStyle:
                const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            unselectedLabelStyle:
                const TextStyle(fontWeight: FontWeight.w500, fontSize: 10),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.grid_view),
                label: 'Batch',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.event),
                label: 'Event',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.card_membership),
                label: 'Card',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.chat),
                label: 'Chat',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    const darkGreen = Color(0xFF0D3B36);

    return Drawer(
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(topRight: Radius.circular(40)),
      ),
      child: Column(
        children: [
          // Custom Header
          Container(
            padding:
                const EdgeInsets.only(top: 50, bottom: 20, left: 24, right: 24),
            decoration: const BoxDecoration(
              color: darkGreen,
              borderRadius: BorderRadius.only(topRight: Radius.circular(40)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const CircleAvatar(
                    radius: 24,
                    backgroundImage:
                        AssetImage('assets/images/ica_logo.jpg'), // Placeholder
                    backgroundColor: Colors.grey,
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Menu',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Abdul Lathief',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16),
                    ),
                  ],
                )
              ],
            ),
          ),

          // Menu Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildDrawerItem(Icons.person_outline, 'Profile', () {
                  Navigator.of(context).pushNamed(AppRoutes.profile);
                }),
                _buildDrawerItem(Icons.perm_media_outlined, 'Media', () {
                  Navigator.of(context).pushNamed(AppRoutes.media);
                }),
                _buildDrawerItem(Icons.work_outline, 'Career', () {
                  Navigator.of(context).pushNamed(AppRoutes.career);
                }),
                _buildDrawerItem(Icons.storefront_outlined, 'Souq', () {
                  Navigator.of(context).pushNamed(AppRoutes.souq);
                }),
                _buildDrawerItem(Icons.design_services_outlined, 'Services',
                    () {
                  Navigator.of(context).pushNamed(AppRoutes.services);
                }),
                _buildDrawerItem(Icons.description_outlined, 'Forms', () {
                  Navigator.of(context).pushNamed(AppRoutes.forms);
                }),
                _buildDrawerItem(Icons.groups_outlined, 'Excom', () {
                  Navigator.of(context).pushNamed(AppRoutes.excom);
                }),
                _buildDrawerItem(Icons.chat_bubble_outline, 'Batch Chat', () {
                  Navigator.of(context).pushNamed(AppRoutes.batchChat);
                }),
                _buildDrawerItem(Icons.notifications_none, 'Notifications', () {
                  Navigator.of(context).pushNamed(AppRoutes.notifications);
                }),
                _buildDrawerItem(Icons.settings_outlined, 'Settings', () {
                  Navigator.of(context).pushNamed(AppRoutes.settings);
                }),
                _buildDrawerItem(Icons.help_outline, 'Help & Support', () {
                  Navigator.of(context).pushNamed(AppRoutes.help);
                }),
                _buildDrawerItem(Icons.info_outline, 'About ICA Alumni', () {
                  launchUrl(
                    _aboutIcaAlumniUri,
                    mode: LaunchMode.externalApplication,
                  );
                }),
              ],
            ),
          ),

          // Logout Button
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 30),
            child: InkWell(
              onTap: () async {
                try {
                  await context.read<AuthProvider>().signOut();
                } catch (_) {
                  // If signOut fails, still continue navigation.
                }
                if (!context.mounted) return;
                Navigator.of(context).pushReplacementNamed(AppRoutes.login);
              },
              child: Container(
                height: 48,
                decoration: const BoxDecoration(
                  color: darkGreen,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                    topRight: Radius.circular(4),
                    bottomLeft: Radius.circular(4),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.logout, color: Colors.orangeAccent, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Logout',
                      style: TextStyle(
                          color: Colors.orangeAccent,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey[600], size: 22),
      title: Text(
        title,
        style: TextStyle(
            color: Colors.grey[800], fontSize: 14, fontWeight: FontWeight.w500),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
      dense: true,
      onTap: onTap,
    );
  }
}
