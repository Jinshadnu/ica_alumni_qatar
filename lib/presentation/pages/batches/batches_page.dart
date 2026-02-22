import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/alumni_provider.dart';
import '../../routes/app_routes.dart';

class BatchesPage extends StatelessWidget {
  const BatchesPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Access providers
    final alumniProvider = context.watch<AlumniProvider>();
    final batches = alumniProvider.batches;
    final registrationCounts = alumniProvider.registrationsByBatch();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA), // Light greyish background
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(
            130), // Increased height for custom layout + tabs
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0xFF00332C), // Deep Dark Green from image
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(24),
              bottomRight: Radius.circular(24),
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Top Row: Logo, Chart | Title | Menu, Bell
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    children: [
                      // Left: Logo + Chart Icon
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Placeholder for App Logo
                          Image.asset(
                            'assets/images/ica_logo.png', // Assuming logo exists, fallbacks handled by Flutter error usually, but better to use icon if unsure.
                            height: 32,
                            width: 32,
                            errorBuilder: (c, o, s) => const Icon(Icons.spa,
                                color: Colors.greenAccent),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.3)),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.bar_chart,
                                color: Colors.white, size: 20),
                          ),
                        ],
                      ),

                      // Center: Title
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Batch',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Panthers 41',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Right: Menu + Notification
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.menu, color: Colors.white),
                            onPressed: () {},
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          const SizedBox(width: 16),
                          IconButton(
                            icon: const Icon(Icons.notifications_outlined,
                                color: Colors.white),
                            onPressed: () {},
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Bottom: Tabs
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  height: 48,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(
                        0xFF004D40), // Slightly lighter green for tab background
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: const Center(
                            child: Text(
                              'Batch',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF00332C), // Deep Green text
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            'Panthers',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4, // 4 columns as per image
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.70, // Slightly taller to accommodate content
        ),
        itemCount: batches.length,
        itemBuilder: (context, index) {
          final batch = batches[index];
          final count = registrationCounts[batch.id] ?? 0;
          return _BatchCard(batch: batch, count: count);
        },
      ),
    );
  }
}

class _BatchCard extends StatelessWidget {
  final AlumniBatch batch;
  final int count;

  const _BatchCard({
    required this.batch,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).pushNamed(
          AppRoutes.batchMembers,
          arguments: {
            'batchId': batch.id,
            'batchName': batch.name,
          },
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10), // Rounded corners
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Main Content
            Padding(
              padding: const EdgeInsets.all(4.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 12), // Space for badge
                  Expanded(
                    child: Center(child: _buildVisual()),
                  ),
                  const SizedBox(height: 4),
                  // Extract simplified name from "2008 Martyrz" -> "MARTYRZ"
                  Text(
                    _getDisplayName(batch.name),
                    style: const TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                      color: Colors.black87,
                      letterSpacing: 0.5,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                ],
              ),
            ),

            // Member Count Badge
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: const BoxDecoration(
                  color: Color(0xFF1B5E20), // Dark green
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(10),
                    bottomLeft: Radius.circular(8),
                  ),
                ),
                child: Text(
                  count.toString().padLeft(2, '0'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // Left Vertical Text (Year) - Stylistic from image
            Positioned(
              left: 4,
              top: 15,
              bottom: 15,
              child: Center(
                child: RotatedBox(
                  quarterTurns: 3,
                  child: Text(
                    batch.year.toString(),
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.withOpacity(0.2), // Very subtle
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getDisplayName(String fullName) {
    // Attempt to extract the name part after the year.
    // E.g. "2008 Martyrz" -> "MARTYRZ"
    // "2002 Boomerangs" -> "BOOMERANGS"
    final parts = fullName.split(' ');
    if (parts.length > 1) {
      // Assuming first part is year, rest is name.
      // But verify if first part is digits.
      if (int.tryParse(parts[0]) != null) {
        return parts.sublist(1).join(' ').toUpperCase();
      }
    }
    return fullName.toUpperCase();
  }

  Widget _buildVisual() {
    if (batch.logoAssetPath != null) {
      return Image.asset(batch.logoAssetPath!, fit: BoxFit.contain);
    }
    // Visual Fallback: Large Split Year like "19 93"
    final y = batch.year.toString();
    if (y.length == 4) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            y.substring(0, 2),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              height: 0.9,
              color: Colors.black87,
            ),
          ),
          Text(
            y.substring(2),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              height: 0.9,
              color: Colors.black87,
            ),
          ),
        ],
      );
    }
    return Text(
      y,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w900,
        color: Colors.black87,
      ),
    );
  }
}
