import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/alumni_provider.dart';
import '../../routes/app_routes.dart';

class MembersPage extends StatelessWidget {
  final String batchId;
  final String batchName;

  const MembersPage({
    super.key,
    required this.batchId,
    required this.batchName,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final members = context.watch<AlumniProvider>().membersForBatch(batchId);

    final males = members.where((m) => m.gender == Gender.male).toList();
    final females = members.where((m) => m.gender == Gender.female).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(batchName),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Members',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Male: ${males.length}    Female: ${females.length}    Total: ${members.length}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            _Section(
              title: 'Female',
              items: females,
              emptyText: 'No female members found.',
            ),
            const SizedBox(height: 16),
            _Section(
              title: 'Male',
              items: males,
              emptyText: 'No male members found.',
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<AlumniMember> items;
  final String emptyText;

  const _Section({
    required this.title,
    required this.items,
    required this.emptyText,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  emptyText,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final m = items[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: theme.colorScheme.surfaceContainerHighest,
                      child: const Icon(Icons.person),
                    ),
                    title: Text(m.name),
                    subtitle: Text('ID: ${m.registrationNumber}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).pushNamed(
                        AppRoutes.memberDetails,
                        arguments: {'memberId': m.id},
                      );
                    },
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
