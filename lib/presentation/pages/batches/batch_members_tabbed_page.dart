import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../routes/app_routes.dart';

class BatchMembersTabbedPage extends StatefulWidget {
  final String selectedBatchId;
  final String selectedBatchName;
  final String selectedMainBatchKey;

  const BatchMembersTabbedPage({
    super.key,
    required this.selectedBatchId,
    required this.selectedBatchName,
    required this.selectedMainBatchKey,
  });

  @override
  State<BatchMembersTabbedPage> createState() => _BatchMembersTabbedPageState();
}

class _BatchMembersTabbedPageState extends State<BatchMembersTabbedPage> {
  int _selectedTabIndex = 0;

  Stream<QuerySnapshot<Map<String, dynamic>>> _usersStream(
      String mainBatchKey) {
    return FirebaseFirestore.instance
        .collection('users')
        .where('mainBatchKey', isEqualTo: mainBatchKey)
        .snapshots();
  }

  String _stringField(Map<String, dynamic> data, String key) {
    final v = data[key];
    if (v is String) return v.trim();
    return '';
  }

  @override
  Widget build(BuildContext context) {
    const headerGreen = Color(0xFF00332C);

    final tabs = <_BatchTabInfo>[
      _BatchTabInfo(
        id: widget.selectedBatchId,
        name: widget.selectedBatchName,
        mainBatchKey: widget.selectedMainBatchKey,
      ),
    ];

    final activeTab = tabs[_selectedTabIndex];

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Gradient Header Background
          Container(
            height: 220,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF00332C),
                  Color(0xFF00564D),
                ],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                // Header (Back, Title, Actions)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        tooltip: 'Back',
                      ),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Batch Details',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                              stream: _usersStream(activeTab.mainBatchKey),
                              builder: (context, snap) {
                                final count = snap.data?.size ?? 0;
                                return Text(
                                  '${activeTab.name} • $count Members',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.85),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                );
                              },
                            )
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _HeaderActionButton(
                            icon: Icons.search,
                            onTap: () {},
                          ),
                          const SizedBox(width: 8),
                          _HeaderActionButton(
                            icon: Icons.filter_list, // Changed to filter for batch context
                            onTap: () {},
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Tab Bar
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Row(
                    children: List.generate(tabs.length, (index) {
                      final isSelected = _selectedTabIndex == index;
                      return Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(22),
                          onTap: () => setState(() => _selectedTabIndex = index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected ? Colors.white : Colors.transparent,
                              borderRadius: BorderRadius.circular(22),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      )
                                    ]
                                  : null,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              tabs[index].name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? headerGreen
                                    : Colors.white.withOpacity(0.9),
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                const SizedBox(height: 20),

                // Main Content Area
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        
                        // Summary Cards
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                            stream: _usersStream(activeTab.mainBatchKey),
                            builder: (context, snap) {
                              final total = snap.data?.size ?? 0;
                              return Row(
                                children: [
                                  Expanded(
                                    child: _SummaryItem(
                                      label: 'Total Members',
                                      value: total,
                                      icon: Icons.group,
                                      color: Colors.blue.shade50,
                                      iconColor: Colors.blue,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _SummaryItem(
                                      label: 'Registered',
                                      value: total, // Assuming all fetched are registered for now
                                      icon: Icons.verified_user,
                                      color: const Color(0xFFE8F5E9), // Light Green
                                      iconColor: const Color(0xFF2E7D32),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 16),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Member List',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // List View
                        Expanded(
                          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                            stream: _usersStream(activeTab.mainBatchKey),
                            builder: (context, snap) {
                              if (snap.hasError) {
                                return Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.error_outline,
                                          size: 48, color: Colors.redAccent),
                                      const SizedBox(height: 12),
                                      Text('Failed to load members',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyLarge),
                                    ],
                                  ),
                                );
                              }

                              if (snap.connectionState == ConnectionState.waiting) {
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              }

                              final docs = snap.data?.docs ?? const [];
                              final docsSorted = docs.toList(growable: false)
                                ..sort((a, b) {
                                  final an =
                                      _stringField(a.data(), 'name').toLowerCase();
                                  final bn =
                                      _stringField(b.data(), 'name').toLowerCase();
                                  return an.compareTo(bn);
                                });
                              final total = docsSorted.length;

                              if (total == 0) {
                                return Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.people_outline,
                                          size: 64, color: Colors.grey.shade300),
                                      const SizedBox(height: 16),
                                      Text('No members found',
                                          style: TextStyle(
                                              color: Colors.grey.shade500,
                                              fontSize: 16)),
                                    ],
                                  ),
                                );
                              }

                              return ListView.separated(
                                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                                itemCount: total,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final data = docsSorted[index].data();
                                  final name = _stringField(data, 'name');
                                  final mobile = _stringField(data, 'mobile');
                                  final email = _stringField(data, 'email');

                                  return _RegisteredUserRow(
                                    uid: docsSorted[index].id,
                                    name: name,
                                    mobile: mobile,
                                    email: email,
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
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

class _BatchTabInfo {
  final String id;
  final String name;
  final String mainBatchKey;

  const _BatchTabInfo({
    required this.id,
    required this.name,
    required this.mainBatchKey,
  });
}

class _HeaderActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderActionButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 22),
        onPressed: onTap,
        padding: const EdgeInsets.all(8),
        constraints: const BoxConstraints(),
        splashRadius: 24,
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final Color color;
  final Color iconColor;

  const _SummaryItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: iconColor.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: iconColor),
              ),
              Text(
                value.toString().padLeft(2, '0'),
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: Colors.black.withOpacity(0.6),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _RegisteredUserRow extends StatelessWidget {
  final String uid;
  final String name;
  final String mobile;
  final String email;

  const _RegisteredUserRow({
    required this.uid,
    required this.name,
    required this.mobile,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    final pillBg = const Color(0xFF0D3B36).withOpacity(0.08);
    final pillFg = const Color(0xFF0D3B36);

    return InkWell(
      onTap: () {
        Navigator.of(context).pushNamed(
          AppRoutes.memberDetails,
          arguments: {'memberId': uid},
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade100, width: 2),
                color: Colors.grey.shade100,
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/profile_image.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : '?',
                        style: TextStyle(
                          color: pillFg,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 14),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name.isEmpty ? 'Member' : name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: pillBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Registered',
                          style: TextStyle(
                            color: pillFg,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (mobile.isNotEmpty && mobile != '-') ...[
                    Row(
                      children: [
                        Icon(Icons.phone_iphone,
                            size: 12, color: Colors.grey.shade500),
                        const SizedBox(width: 4),
                        Text(
                          mobile,
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (email.isNotEmpty && email != '-') ...[
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.email_outlined,
                            size: 12, color: Colors.grey.shade500),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w500,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

