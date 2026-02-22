import 'package:flutter/material.dart';
import 'add_fingerprint_page.dart';

class FingerprintPage extends StatelessWidget {
  const FingerprintPage({super.key});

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
          'Fingerprint',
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
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 40),
            padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
            decoration: const BoxDecoration(
              color: Color(0xFFF9F9F9),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFingerprintItem(
                  icon: Icons.fingerprint,
                  title: 'Fingerprint 1',
                  onTap: () {},
                  isAdd: false,
                ),
                const SizedBox(height: 20),
                _buildFingerprintItem(
                  icon: Icons.add,
                  title: 'Add A Fingerprint',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const AddFingerprintPage(),
                      ),
                    );
                  },
                  isAdd: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFingerprintItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    required bool isAdd,
  }) {
    // Using a blue color similar to the design
    // The design shows a light blue circle with a darker blue icon for "Fingerprint 1"
    // And a solid blue circle with white icon for "Add A Fingerprint"?
    // Or both solid blue. Let's assume solid blue for uniformity as shown in most designs unless specified.
    // Actually looking at typical design patterns, let's use a nice accent blue.
    const accentBlue = Color(0xFF4285F4); // Google Blue-ish

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: isAdd ? accentBlue : accentBlue.withOpacity(0.15), // Different styles for variety if needed, or keeping same.
                // Let's stick to the prompt image interpretation:
                // Usually "Add" buttons are distinctive.
                // But let's try to match "like this".
                // I'll make them both have blue circles.
                // One might be lighter.
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isAdd ? Colors.white : accentBlue,
                size: 26,
              ),
            ),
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
            Icon(Icons.chevron_right, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}
