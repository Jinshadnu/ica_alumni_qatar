import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../providers/alumni_provider.dart';
import '../../routes/app_routes.dart';
import '../../widgets/app_drawer.dart';
import '../batch_analytics_page.dart';
import '../batches/add_batch_page.dart';

class BatchesTabPage extends StatefulWidget {
  const BatchesTabPage({super.key});

  @override
  State<BatchesTabPage> createState() => _BatchesTabPageState();
}

class _BatchesTabPageState extends State<BatchesTabPage> {
  int _selectedTabIndex = 0;

  int _toInt(dynamic value, {int defaultValue = 0}) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim()) ?? defaultValue;
    return defaultValue;
  }

  bool _toBool(dynamic value, {bool defaultValue = true}) {
    if (value == null) return defaultValue;
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final v = value.trim().toLowerCase();
      if (v == 'true' || v == '1' || v == 'yes') return true;
      if (v == 'false' || v == '0' || v == 'no') return false;
    }
    return defaultValue;
  }

  DateTime? _toDateTime(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is num) {
      // allow millisecondsSinceEpoch
      return DateTime.fromMillisecondsSinceEpoch(value.toInt());
    }
    if (value is String) return DateTime.tryParse(value.trim());
    return null;
  }

  @override
  Widget build(BuildContext context) {
    const headerGreen = Color(0xFF00332C);
    const headerGreenAlt = Color(0xFF004D40);

    final batchesStream =
        FirebaseFirestore.instance.collection('batches').snapshots();

    final uid = FirebaseAuth.instance.currentUser?.uid;
    final userDocStream = uid == null
        ? null
        : FirebaseFirestore.instance.collection('users').doc(uid).snapshots();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      drawer: const AppDrawer(),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(130),
        child: Container(
          decoration: const BoxDecoration(
            color: headerGreen,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(24),
              bottomRight: Radius.circular(24),
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/images/ica_logo.jpg',
                            height: 32,
                            width: 32,
                            errorBuilder: (c, o, s) {
                              return const Icon(
                                Icons.spa,
                                color: Colors.white,
                                size: 28,
                              );
                            },
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.3)),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const BatchAnalyticsPage(),
                                  ),
                                );
                              },
                              child: const Icon(
                                Icons.bar_chart,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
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
                            StreamBuilder<
                                DocumentSnapshot<Map<String, dynamic>>>(
                              stream: userDocStream,
                              builder: (context, userSnap) {
                                final userData = userSnap.data?.data() ??
                                    const <String, dynamic>{};
                                final userBatchName =
                                    (userData['batchName'] as String?)?.trim();
                                if (userBatchName == null ||
                                    userBatchName.isEmpty) {
                                  return const SizedBox.shrink();
                                }

                                return StreamBuilder<
                                    QuerySnapshot<Map<String, dynamic>>>(
                                  stream: batchesStream,
                                  builder: (context, snapshot) {
                                    final batches =
                                        _batchesFromSnapshot(snapshot);
                                    final sortedBatches = batches
                                      ..sort(
                                          (a, b) => a.year.compareTo(b.year));

                                    final matching = _filterBatchesByName(
                                        sortedBatches, userBatchName);

                                    final subtitle = matching.isNotEmpty
                                        ? _subtitleForBatch(matching.first)
                                        : '';

                                    return Text(
                                      subtitle,
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.8),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.menu, color: Colors.white),
                            onPressed: () {
                              Scaffold.of(context).openDrawer();
                            },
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
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  height: 48,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: headerGreenAlt,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(22),
                          onTap: () {
                            setState(() => _selectedTabIndex = 0);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: _selectedTabIndex == 0
                                  ? Colors.white
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Center(
                              child: Text(
                                'Batch',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: _selectedTabIndex == 0
                                      ? headerGreen
                                      : Colors.white.withOpacity(0.7),
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(22),
                          onTap: () {
                            setState(() => _selectedTabIndex = 1);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: _selectedTabIndex == 1
                                  ? Colors.white
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Center(
                              child: StreamBuilder<
                                  DocumentSnapshot<Map<String, dynamic>>>(
                                stream: userDocStream,
                                builder: (context, userSnap) {
                                  final userData = userSnap.data?.data() ??
                                      const <String, dynamic>{};
                                  final userBatchName = (userData['batchName']
                                                  as String?)
                                              ?.trim()
                                              .isNotEmpty ==
                                          true
                                      ? (userData['batchName'] as String).trim()
                                      : 'My Batch';

                                  return Text(
                                    userBatchName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: _selectedTabIndex == 1
                                          ? headerGreen
                                          : Colors.white.withOpacity(0.7),
                                      fontSize: 15,
                                    ),
                                  );
                                },
                              ),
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
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: userDocStream,
        builder: (context, userSnap) {
          final userData = userSnap.data?.data() ?? const <String, dynamic>{};
          final userBatchName =
              (userData['batchName'] as String?)?.trim() ?? '';

          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: batchesStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(
                  child: Text('Failed to load batches'),
                );
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF00332C),
                  ),
                );
              }

              final allBatches = _batchesFromSnapshot(snapshot)
                ..sort((a, b) => a.year.compareTo(b.year));

              final visibleBatches = _selectedTabIndex == 0
                  ? allBatches
                  : _filterBatchesByName(allBatches, userBatchName);

              if (visibleBatches.isEmpty) {
                return const Center(
                  child: Text('No batches found'),
                );
              }

              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.70,
                ),
                itemCount: visibleBatches.length,
                itemBuilder: (context, index) {
                  final batch = visibleBatches[index];
                  return _BatchCard(batch: batch);
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const AddBatchPage(),
            ),
          );
        },
        backgroundColor: headerGreen,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  List<AlumniBatch> _batchesFromSnapshot(
    AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot,
  ) {
    final docs = snapshot.data?.docs ?? const [];
    return docs.map((doc) {
      final data = doc.data();
      return AlumniBatch(
        id: (data['id'] as String?) ?? doc.id,
        year: _toInt(data['year']),
        name: (data['name'] as String?) ?? '',
        logoAssetPath: (data['logoUrl'] as String?)?.trim().isEmpty == true
            ? null
            : (data['logoUrl'] as String?),
        educationType: data['educationType'] as String?,
        selectedYear: data['selectedYear'] == null
            ? null
            : _toInt(data['selectedYear'], defaultValue: 0),
        description: data['description'] as String?,
        createdBy: data['createdBy'] as String?,
        createdAt: _toDateTime(data['createdAt']),
        updatedAt: _toDateTime(data['updatedAt']),
        memberCount: _toInt(data['memberCount']),
        isActive: _toBool(data['isActive'], defaultValue: true),
      );
    }).toList(growable: false);
  }

  String _subtitleForBatch(AlumniBatch batch) {
    final count = batch.memberCount;
    final parts = batch.name.split(' ');
    final display = parts.length > 1 ? parts.sublist(1).join(' ') : batch.name;
    return '$display $count';
  }

  List<AlumniBatch> _filterBatchesByName(
    List<AlumniBatch> batches,
    String userBatchName,
  ) {
    final q = userBatchName.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return batches
        .where((b) => b.name.toLowerCase().contains(q))
        .toList(growable: false);
  }
}

class _BatchCard extends StatelessWidget {
  final AlumniBatch batch;

  const _BatchCard({
    required this.batch,
  });

  String _mainBatchKey() {
    final type = (batch.educationType ?? '').trim();
    if (type.isEmpty) return '';
    return '${type}_${batch.year}';
  }

  Future<int> _registeredCount() async {
    final key = _mainBatchKey();
    if (key.isEmpty) return batch.memberCount;

    final q = FirebaseFirestore.instance
        .collection('users')
        .where('mainBatchKey', isEqualTo: key);

    try {
      final agg = await q.count().get();
      return agg.count ?? 0;
    } catch (_) {
      final snap = await q.get();
      return snap.size;
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).pushNamed(
          AppRoutes.batchMembers,
          arguments: {
            'batchId': batch.id,
            'batchName': batch.name,
            'mainBatchKey': _mainBatchKey(),
          },
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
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
            Padding(
              padding: const EdgeInsets.all(4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 12),
                  Expanded(
                    child: Center(child: _buildVisual()),
                  ),
                  const SizedBox(height: 4),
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
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: const BoxDecoration(
                  color: Color(0xFF1B5E20),
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(10),
                    bottomLeft: Radius.circular(8),
                  ),
                ),
                child: FutureBuilder<int>(
                  future: _registeredCount(),
                  builder: (context, snap) {
                    final c = snap.data ?? batch.memberCount;
                    return Text(
                      c.toString().padLeft(2, '0'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                ),
              ),
            ),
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
                      color: Colors.grey.withOpacity(0.2),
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
    final parts = fullName.split(' ');
    if (parts.length > 1) {
      if (int.tryParse(parts[0]) != null) {
        return parts.sublist(1).join(' ').toUpperCase();
      }
    }
    return fullName.toUpperCase();
  }

  Widget _buildVisual() {
    // Check if logo is a network URL (Firebase Storage)
    if (batch.logoAssetPath != null &&
        batch.logoAssetPath!.startsWith('http')) {
      return Image.network(
        batch.logoAssetPath!,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return _buildFallbackVisual();
        },
      );
    }
    // Check if logo is a local asset path
    if (batch.logoAssetPath != null && !batch.logoAssetPath!.startsWith('/')) {
      return Image.asset(
        batch.logoAssetPath!,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return _buildFallbackVisual();
        },
      );
    }
    return _buildFallbackVisual();
  }

  Widget _buildFallbackVisual() {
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
