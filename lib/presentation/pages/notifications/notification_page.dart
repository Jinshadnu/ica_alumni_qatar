import 'package:flutter/material.dart';

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    const darkGreen = Color(0xFF0D3B36);

    return Scaffold(
      backgroundColor: darkGreen,
      appBar: AppBar(
        backgroundColor: darkGreen,
        elevation: 0,
        leading: const SizedBox(), // No back button shown in design but usually needed. 
        // Design shows standard header controls, so we'll add standard back button behavior logic or none if it's a root.
        automaticallyImplyLeading: false, 
        title: const Text(
          'Notification',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        actions: [
           // Fake status bar elements or just standard actions? Design shows battery/wifi which is system status bar.
           // But it also shows "Log in or create account" bar in Figma which is Figma UI.
           // Inside the phone frame: Top left is time, top right battery.
           // Below that is "Notification" title.
           // No menu or back button visible in the "Notification" header part explicitly in the focused view?
           // Actually, let's look closer.
           // The header just says "Notification".
           // I will add a back button for usability since it's a detail screen usually.
        ],
      ),
      body: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 10),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
             // Drag handle indicator
            Container(
               width: 40,
               height: 4,
               decoration: BoxDecoration(
                 color: Colors.grey[300],
                 borderRadius: BorderRadius.circular(2),
               ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                children: [
                   _buildSectionTitle('Today'),
                   _buildNotificationItem(
                     icon: Icons.notifications_none,
                     title: 'Reminder!',
                     description: 'Upcoming event - Football Feista',
                     time: '17:00 - Jan 26',
                     isStar: false,
                   ),
                   const Divider(),
                   _buildNotificationItem(
                     icon: Icons.star_border,
                     title: 'New Message',
                     description: 'New message - Batch chat',
                     time: '17:00 - Jan 26',
                     isStar: true,
                   ),
                   const Divider(),
                   
                   const SizedBox(height: 20),
                   _buildSectionTitle('Yesterday'),
                   _buildNotificationItem(
                     icon: Icons.notifications_none,
                     title: 'New Update',
                     description: 'New message - Batch chat',
                     time: '17:00 - Jan 26',
                     isStar: false,
                   ),
                   const Divider(),
                   _buildNotificationItem(
                     icon: Icons.star_border,
                     title: 'Reminder!',
                     description: 'Upcoming event - Football Feista',
                     time: '17:00 - Jan 26',
                     isStar: true,
                   ),
                   const Divider(),

                    const SizedBox(height: 20),
                   _buildSectionTitle('This Weekend'),
                   _buildNotificationItem(
                     icon: Icons.notifications_none,
                     title: 'New Update',
                     description: 'Upcoming event - Football Feista',
                     time: '17:00 - Jan 26',
                     isStar: false,
                   ),
                   const Divider(),
                   _buildNotificationItem(
                     icon: Icons.star_border,
                     title: 'New Update',
                     description: 'New message - Batch chat',
                     time: '17:00 - Jan 26',
                     isStar: true,
                   ),
                   const Divider(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.grey,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildNotificationItem({
    required IconData icon,
    required String title,
    required String description,
    required String time,
    required bool isStar,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF0D3B36),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    time,
                    style: const TextStyle(
                      color: Colors.blue,
                      fontSize: 12,
                    ),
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
