import 'package:flutter/material.dart';
import 'family_details_page.dart';
import 'privileges_page.dart';
import 'add_job_vacancy_page.dart';
import 'job_seeker_profile_page.dart';
import 'help_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _muteNotifications = false;
  bool _muteChat = false;
  bool _changeMode = false;

  @override
  Widget build(BuildContext context) {
    const darkGreen = Color(0xFF0D3B36);

    return Scaffold(
      backgroundColor: darkGreen,
      appBar: AppBar(
        backgroundColor: darkGreen,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Settings',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Stack(
        children: [
          // White Body Container
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 100),
            padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
            decoration: const BoxDecoration(
              color: Color(0xFFF9F9F9),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   const Text(
                    'Account Settings',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  _buildSettingItem('Batch Edit', onTap: () {}),
                  _buildSettingItem('Family Details', onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const FamilyDetailsPage(),
                      ),
                    );
                  }),
                  _buildSettingItem('Privileges Activated', onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const PrivilegesPage(),
                      ),
                    );
                  }),
                  _buildSettingItem('Add Dependent / Card', onTap: () {}),
                  _buildSettingItem('Add Job Vacancy', onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const AddJobVacancyPage(),
                      ),
                    );
                  }),
                  _buildSettingItem('Add Job Seeker Profile', onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const JobSeekerProfilePage(),
                      ),
                    );
                  }),
                  
                  const Divider(height: 32, color: Colors.black12),
                  
                  _buildToggleItem(
                    'Mute Notifications',
                    _muteNotifications,
                    (value) => setState(() => _muteNotifications = value),
                  ),
                  _buildToggleItem(
                    'Mute Chat',
                    _muteChat,
                    (value) => setState(() => _muteChat = value),
                  ),
                  _buildToggleItem(
                    'Change Mode',
                    _changeMode,
                    (value) => setState(() => _changeMode = value),
                  ),
                  
                  const SizedBox(height: 40),
                  
                  Center(
                    child: Column(
                      children: [
                        const Icon(Icons.person_off_outlined, color: Colors.red, size: 28),
                        const SizedBox(height: 4),
                        Text(
                          'Delete Account',
                          style: TextStyle(
                            color: Colors.red.shade400,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Profile Info Overlay
          Positioned(
            top: 20,
            left: 24,
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  // Placeholder for image, or just white box as per design? 
                  // Design shows empty white box
                ),
                const SizedBox(width: 16),
                const Text(
                  'Abdul Lathief',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem(String title, {required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8), // Reduced vertical padding inside since InkWell adds height usually
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey.shade400, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToggleItem(String title, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
          Transform.scale(
            scale: 0.8,
            child: Switch(
              value: value,
              onChanged: onChanged,
              activeColor: const Color(0xFF0D3B36),
            ),
          ),
        ],
      ),
    );
  }
}
