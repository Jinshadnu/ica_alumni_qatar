import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/alumni_provider.dart';

class SeedDatabasePage extends StatefulWidget {
  const SeedDatabasePage({super.key});

  @override
  State<SeedDatabasePage> createState() => _SeedDatabasePageState();
}

class _SeedDatabasePageState extends State<SeedDatabasePage> {
  bool _isSeeding = false;
  String? _status;

  Future<void> _seed() async {
    if (_isSeeding) return;

    setState(() {
      _isSeeding = true;
      _status = 'Seeding started...';
    });

    try {
      final firestore = FirebaseFirestore.instance;
      final batchList = context.read<AlumniProvider>().batches;

      final batch = firestore.batch();

      final appConfigRef = firestore.collection('app_config').doc('public');
      batch.set(appConfigRef, {
        'aboutUrl':
            'https://drive.google.com/file/d/1V500j16Bbl0C963-Rx64evNplz2CRoEU/view',
        'privacyPolicyUrl': null,
        'termsUrl': null,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      for (final b in batchList) {
        final ref = firestore.collection('batches').doc(b.id);
        batch.set(ref, {
          'batchId': b.id,
          'name': b.name,
          'year': b.year,
          'logoUrl': null,
          'updatedAt': FieldValue.serverTimestamp(),
          'createdAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      await batch.commit();

      if (!mounted) return;
      setState(() {
        _status =
            'Seed completed. Created/updated app_config/public and ${batchList.length} batch documents.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _status = 'Seed failed: $e';
      });
    } finally {
      if (!mounted) return;
      setState(() {
        _isSeeding = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const darkGreen = Color(0xFF0D3B36);

    return Scaffold(
      backgroundColor: darkGreen,
      appBar: AppBar(
        backgroundColor: darkGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Seed Database',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'This will create initial Firestore documents required by the app.',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              const Text(
                'Run once only. You can remove this screen after seeding.',
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isSeeding ? null : _seed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: darkGreen,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                ),
                child: _isSeeding
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : const Text('Seed Now'),
              ),
              const SizedBox(height: 16),
              if (_status != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Text(_status!),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
