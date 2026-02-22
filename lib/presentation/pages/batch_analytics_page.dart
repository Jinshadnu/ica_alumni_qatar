import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BatchAnalyticsPage extends StatelessWidget {
  const BatchAnalyticsPage({super.key});

  int _toInt(dynamic value, {int defaultValue = 0}) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim()) ?? defaultValue;
    return defaultValue;
  }

  @override
  Widget build(BuildContext context) {
    const headerGreen = Color(0xFF00332C); // Dark Teal Background

    final batchesStream = FirebaseFirestore.instance
        .collection('batches')
        .orderBy('year')
        .snapshots();

    return Scaffold(
      backgroundColor: headerGreen,
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: batchesStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Failed to load batches.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
              );
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              );
            }

            final docs = snapshot.data?.docs ?? const [];
            final items = docs.map((d) {
              final data = d.data();
              return _BatchAnalyticsItem(
                id: (data['id'] as String?) ??
                    (data['batchId'] as String?) ??
                    d.id,
                year: _toInt(data['year']),
                name: (data['name'] as String?) ?? '',
                memberCount: _toInt(data['memberCount']),
              );
            }).toList()
              ..sort((a, b) => a.year.compareTo(b.year));

            final registrations = <String, int>{
              for (final b in items) b.id: b.memberCount,
            };

            final totalRegistered =
                registrations.values.fold<int>(0, (a, b) => a + b);

            final panthers = items
                .where((b) => b.name.toLowerCase().contains('panthers'))
                .toList();
            final panthersCount =
                panthers.isEmpty ? 0 : (registrations[panthers.first.id] ?? 0);

            // Scale fixed to 50 as per design image
            const maxCount = 50;

            return Column(
              children: [
                // 1. Custom Header
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      // Logo
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                            color: Colors.white, shape: BoxShape.circle),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/ica_logo.jpg',
                            height: 36,
                            width: 36,
                            fit: BoxFit.cover,
                            errorBuilder: (c, o, s) => const Icon(Icons.spa,
                                color: headerGreen, size: 24),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Mock App Grid Icon (Design element next to logo)
                      const Icon(Icons.grid_view_rounded,
                          color: Colors.white, size: 24),

                      const Expanded(
                        child: Center(
                          child: Text(
                            'Batch',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      
                      // Right Icons
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.menu, color: Colors.white),
                            onPressed: () {},
                          ),
                          Stack(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.notifications_outlined,
                                    color: Colors.white),
                                onPressed: () {},
                              ),
                              Positioned(
                                right: 12,
                                top: 12,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // 2. Summary Card
                Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Registered\nMembers',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            totalRegistered.toString(),
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'Panthers',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            panthersCount.toString(),
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // 3. Chart Area
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final availableWidth = constraints.maxWidth - 32;
                      const labelRatio = 0.35; // 35% for labels
                      const chartRatio = 0.65; // 65% for chart
                      
                      final labelWidth = availableWidth * labelRatio;
                      final chartWidth = availableWidth * chartRatio;

                      return Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: Column(
                          children: [
                            Expanded(
                              child: Stack(
                                children: [
                                  // Background Grid
                                  Row(
                                    children: [
                                      SizedBox(width: labelWidth),
                                      Expanded(
                                        child: _DottedVerticalGrid(
                                          divisions: 5,
                                          color: Colors.white.withOpacity(0.2),
                                        ),
                                      ),
                                    ],
                                  ),
                                  // Bars List
                                  ListView.builder(
                                    physics: const BouncingScrollPhysics(),
                                    itemCount: items.length,
                                    itemBuilder: (context, index) {
                                      final batch = items[index];
                                      final count =
                                          registrations[batch.id] ?? 0;
                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 14),
                                        child: _HorizontalBarRow(
                                          labelWidth: labelWidth,
                                          chartWidth: chartWidth,
                                          label: batch.name,
                                          count: count,
                                          maxCount: maxCount,
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            
                            // Bottom Axis Logic
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                SizedBox(
                                  width: labelWidth,
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.only(right: 12.0),
                                      child: Text(
                                        'Count',
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.7),
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                // Use a Row with SpaceBetween for specific labels: 0, 10, 20, 30, 40, 50
                                Expanded(
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: const [
                                      _AxisLabel('0'),
                                      _AxisLabel('10'),
                                      _AxisLabel('20'),
                                      _AxisLabel('30'),
                                      _AxisLabel('40'),
                                      _AxisLabel('50'),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                
                // 4. Fake Bottom Navigation Bar (Visual Only)
                Container(
                  height: 70,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                       _BottomNavItem(icon: Icons.hub_outlined, label: '', isSelected: false), // Tree
                       _BottomNavItem(icon: Icons.event_note_outlined, label: '', isSelected: false), // Event
                       _BottomNavItem(icon: Icons.home_outlined, label: '', isSelected: true), // Home (as per image, middle looks active)
                       _BottomNavItem(icon: Icons.credit_card_outlined, label: '', isSelected: false), // Card
                       _BottomNavItem(icon: Icons.chat_bubble_outline, label: '', isSelected: false), // Chat
                    ],
                  ),
                )
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;

  const _BottomNavItem({
    required this.icon, 
    required this.label, 
    required this.isSelected
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon, 
          color: isSelected ? const Color(0xFF00332C) : Colors.grey,
          size: 28,
        ),
        if (label.isNotEmpty)
          Text(label, style: const TextStyle(fontSize: 10))
      ],
    );
  }
}

class _BatchAnalyticsItem {
  final String id;
  final int year;
  final String name;
  final int memberCount;

  const _BatchAnalyticsItem({
    required this.id,
    required this.year,
    required this.name,
    required this.memberCount,
  });
}

class _HorizontalBarRow extends StatelessWidget {
  final double labelWidth;
  final double chartWidth;
  final String label;
  final int count;
  final int maxCount;

  const _HorizontalBarRow({
    required this.labelWidth,
    required this.chartWidth,
    required this.label,
    required this.count,
    required this.maxCount,
  });

  @override
  Widget build(BuildContext context) {
    
    // Safety check for division by zero
    final safeMax = maxCount > 0 ? maxCount : 1;
    // Calculate width relative to maxCount
    final ratio = (count / safeMax).clamp(0.0, 1.0);
    final barLength = chartWidth * ratio;

    // Clean up label: remove "Batch" prefix if present for cleaner look? 
    // Design shows "Batch 1994", "Veterans" etc. Keep as is.
    // Alignment: Right aligned text.

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: labelWidth,
          child: Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: Text(
              label,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
                fontSize: 11,
              ),
            ),
          ),
        ),
        SizedBox(
          width: chartWidth,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: barLength > 0 ? barLength : 1, // ensure at least 1px if count > 0? No, 0 is 0.
              height: 3, // Very thin bars
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AxisLabel extends StatelessWidget {
  final String text;
  const _AxisLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: Colors.white.withOpacity(0.5),
        fontWeight: FontWeight.w400,
        fontSize: 9, 
      ),
    );
  }
}

class _DottedVerticalGrid extends StatelessWidget {
  final int divisions;
  final Color color;

  const _DottedVerticalGrid({
    required this.divisions,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DottedVerticalGridPainter(divisions: divisions, color: color),
    );
  }
}

class _DottedVerticalGridPainter extends CustomPainter {
  final int divisions;
  final Color color;

  const _DottedVerticalGridPainter({
    required this.divisions,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final step = size.width / divisions;

    // Draw vertical dotted lines
    // i=0 is the start line, i=divisions is the end line
    for (int i = 0; i <= divisions; i++) {
      final x = step * i;
      _drawDashedLine(canvas, paint, Offset(x, 0), Offset(x, size.height));
    }
  }

  void _drawDashedLine(Canvas canvas, Paint paint, Offset start, Offset end) {
    const dashHeight = 2.0;
    const dashSpace = 3.0;
    double startY = start.dy;
    while (startY < end.dy) {
      canvas.drawLine(Offset(start.dx, startY),
          Offset(start.dx, startY + dashHeight), paint);
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
