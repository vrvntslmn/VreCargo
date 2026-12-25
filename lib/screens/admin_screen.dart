import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/pricing.dart';
import '../models/cargo_status.dart';
import '../providers/admin_provider.dart';
import 'admin_detail.dart';
import 'cargo_progress.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  CargoStatus? filter;
  String query = '';

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AdminProvider>();
    if (data.loading) return const Center(child: CircularProgressIndicator());
    if (data.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(data.error!),
            TextButton(
              onPressed: data.load,
              child: const Text('Дахин оролдох'),
            ),
          ],
        ),
      );
    }
    final theme = Theme.of(context);
    final items = data.search(query, filter);
    return SafeArea(
      child: ListView.builder(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        itemCount: items.isEmpty ? 2 : items.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Хяналтын самбар', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (_, constraints) => Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final status in <CargoStatus?>[
                        null,
                        ...CargoStatus.values,
                      ])
                        SizedBox(
                          width: (constraints.maxWidth - 10) / 2,
                          child: Card.filled(
                            margin: EdgeInsets.zero,
                            clipBehavior: Clip.antiAlias,
                            color: filter == status
                                ? theme.colorScheme.primaryContainer
                                : theme.colorScheme.surfaceContainer,
                            child: InkWell(
                              onTap: () => setState(
                                () => filter = filter == status ? null : status,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          status == null
                                              ? Icons.dashboard_outlined
                                              : statusIcon(status),
                                          color: theme.colorScheme.primary,
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          '${data.count(status)}',
                                          style: theme.textTheme.titleLarge,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      status?.label ?? 'Нийт ачаа',
                                      style: theme.textTheme.labelLarge,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Трак код эсвэл утас',
                  ),
                  onChanged: (s) => setState(() => query = s),
                ),
                const SizedBox(height: 16),
                Text(
                  '${filter?.label ?? "Бүх ачаа"} · ${items.length}',
                  style: theme.textTheme.titleMedium,
                ),
              ],
            );
          }
          if (items.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Text(
                  data.count(null) == 0
                      ? 'Ачаа бүртгэгдээгүй'
                      : 'Тохирох ачаа олдсонгүй',
                ),
              ),
            );
          }
          final c = items[index - 1];
          return Card(
            margin: const EdgeInsets.only(top: 10),
            child: ListTile(
              titleAlignment: ListTileTitleAlignment.center,
              title: Text(c.code),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data.ownerLabel(c)),
                  const SizedBox(height: 6),
                  Text(
                    [
                      c.status.label,
                      if (c.price != null) money(c.price!),
                    ].join(' · '),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                FocusScope.of(context).unfocus();
                showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  showDragHandle: true,
                  builder: (_) => AdminDetail(data: data, id: c.id),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
