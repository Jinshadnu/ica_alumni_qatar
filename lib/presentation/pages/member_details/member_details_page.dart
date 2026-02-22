import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MemberDetailsPage extends StatelessWidget {
  final String memberId;

  const MemberDetailsPage({super.key, required this.memberId});

  String _stringField(Map<String, dynamic> data, String key) {
    final v = data[key];
    if (v is String) return v.trim();
    return '';
  }

  int _intField(Map<String, dynamic> data, String key, {int fallback = 0}) {
    final v = data[key];
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v.trim()) ?? fallback;
    return fallback;
  }

  DateTime? _dateField(Map<String, dynamic> data, String key) {
    final v = data[key];
    if (v is Timestamp) return v.toDate();
    if (v is DateTime) return v;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    const darkGreen = Color(0xFF0D3B36);

    final theme = Theme.of(context);

    final userDocStream = FirebaseFirestore.instance
        .collection('users')
        .doc(memberId)
        .snapshots();

    return Scaffold(
      backgroundColor: darkGreen,
      appBar: AppBar(
        backgroundColor: darkGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Member Details',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: userDocStream,
        builder: (context, snap) {
          if (snap.hasError) {
            return const Center(
              child: Text('Failed to load member details.'),
            );
          }

          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          final data = snap.data?.data();
          if (data == null) {
            return const Center(child: Text('Member not found.'));
          }

          final name = _stringField(data, 'name');
          final email = _stringField(data, 'email');
          final mobile = _stringField(data, 'mobile');
          final batchName = _stringField(data, 'batchName');
          final mainBatchKey = _stringField(data, 'mainBatchKey');
          final educationLevel = _stringField(data, 'educationLevel');

          final sslcYear = _intField(data, 'sslcYear', fallback: 0);
          final plusTwoYear = _intField(data, 'plusTwoYear', fallback: 0);
          final collegeYear = _intField(data, 'collegeYear', fallback: 0);
          final createdAt = _dateField(data, 'createdAt');
          final createdAtText = createdAt == null
              ? '—'
              : DateFormat('dd MMM yyyy').format(createdAt);

          return SafeArea(
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 16),
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
              child: ListView(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          width: 88,
                          height: 88,
                          color: theme.colorScheme.surfaceContainerHighest,
                          child: Icon(
                            Icons.person,
                            size: 44,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name.isEmpty ? 'Member' : name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w900,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              mobile.isEmpty ? '—' : mobile,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                if (batchName.isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: darkGreen.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: darkGreen.withOpacity(0.18),
                                      ),
                                    ),
                                    child: Text(
                                      'Batch: $batchName',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: darkGreen,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                if (mainBatchKey.isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: darkGreen.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: darkGreen.withOpacity(0.18),
                                      ),
                                    ),
                                    child: Text(
                                      mainBatchKey,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: darkGreen,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Profile Information',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _RowItem(
                            label: 'Email',
                            value: email.isEmpty ? '—' : email,
                          ),
                          const Divider(height: 22),
                          _RowItem(
                            label: 'Education',
                            value:
                                educationLevel.isEmpty ? '—' : educationLevel,
                          ),
                          const Divider(height: 22),
                          _RowItem(
                            label: 'SSLC Year',
                            value: sslcYear == 0 ? '—' : sslcYear.toString(),
                          ),
                          const Divider(height: 22),
                          _RowItem(
                            label: 'Plus Two Year',
                            value:
                                plusTwoYear == 0 ? '—' : plusTwoYear.toString(),
                          ),
                          const Divider(height: 22),
                          _RowItem(
                            label: 'College Year',
                            value:
                                collegeYear == 0 ? '—' : collegeYear.toString(),
                          ),
                          const Divider(height: 22),
                          _RowItem(
                            label: 'Joined',
                            value: createdAtText,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RowItem extends StatelessWidget {
  final String label;
  final String value;

  const _RowItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
