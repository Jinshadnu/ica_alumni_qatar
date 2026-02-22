import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../widgets/privilege_card_widget.dart';
import '../../widgets/dependent_card_widget.dart';

class CardTabPage extends StatelessWidget {
  const CardTabPage({super.key});

  @override
  Widget build(BuildContext context) {
    const darkGreen = Color(0xFF0D3B36);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title:
            const Text('Privilege Card', style: TextStyle(color: Colors.white)),
        backgroundColor: darkGreen,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Text(
              'Your Digital Membership Card',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Use this card to avail exclusive alumni benefits and discounts.',
              style: TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // The Card
            const PrivilegeCardWidget(),

            const SizedBox(height: 20),

            // Dependent Card
            const DependentCardWidget(),

            const SizedBox(height: 24),
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.download),
                    label: const Text('Download PDF'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: darkGreen,
                      side: const BorderSide(color: darkGreen),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.share, color: Colors.white),
                    label: const Text('Share Card',
                        style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: darkGreen,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Our Partners
            Text(
              'Our Partners',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Partners Grid
            _PartnersGrid(darkGreen: darkGreen),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {},
                child: Text(
                  'More...',
                  style: TextStyle(
                      color: darkGreen,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      fontStyle: FontStyle.italic),
                ),
              ),
            ),

            const SizedBox(height: 40),

            // Benefits Info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: darkGreen),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Show this card at partner locations to receive special offers.',
                      style: TextStyle(
                          color: darkGreen.withOpacity(0.8), fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PartnerItem {
  final String id;
  final String imageUrl;
  final String name;

  const _PartnerItem({
    required this.id,
    required this.imageUrl,
    required this.name,
  });
}

class _PartnersGrid extends StatefulWidget {
  final Color darkGreen;

  const _PartnersGrid({
    required this.darkGreen,
  });

  @override
  State<_PartnersGrid> createState() => _PartnersGridState();
}

class _PartnersGridState extends State<_PartnersGrid> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('privileges')
          .orderBy('createdAt', descending: true)
          .limit(6)
          .snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        final items = docs
            .map<_PartnerItem>((d) {
              final data = d.data();
              final url = (data['logoUrl'] as String?)?.trim() ?? '';
              final name = (data['company'] as String?)?.trim() ?? '';
              return _PartnerItem(id: d.id, imageUrl: url, name: name);
            })
            .where((e) => e.imageUrl.isNotEmpty)
            .toList();

        final tilesCount = 6;
        final children = <Widget>[];

        for (int i = 0; i < tilesCount; i++) {
          if (i < items.length) {
            children.add(_PartnerTile(
              darkGreen: widget.darkGreen,
              imageUrl: items[i].imageUrl,
              name: items[i].name,
            ));
          } else {
            children.add(_EmptyPartnerTile(darkGreen: widget.darkGreen));
          }
        }

        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.0,
          children: children,
        );
      },
    );
  }
}

class _EmptyPartnerTile extends StatelessWidget {
  final Color darkGreen;

  const _EmptyPartnerTile({
    required this.darkGreen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: darkGreen),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

class _PartnerTile extends StatelessWidget {
  final Color darkGreen;
  final String imageUrl;
  final String name;

  const _PartnerTile({
    required this.darkGreen,
    required this.imageUrl,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: darkGreen),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(child: Icon(Icons.image_not_supported));
                },
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            child: Text(
              name.trim().isEmpty ? 'Partner' : name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
