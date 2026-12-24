import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/cargo.dart';
import '../providers/cargo_provider.dart';
import 'cargo_detail.dart';
import 'cargo_form.dart';

class CargosScreen extends StatelessWidget {
  const CargosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<CargoProvider>();
    final theme = Theme.of(context);
    final items = data.items;
    if (data.isLoading) return const Center(child: CircularProgressIndicator());
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(
            'Сайн байна уу, ${data.name}',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Card.filled(
            margin: EdgeInsets.zero,
            color: theme.colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Олгогдоогүй ачааны нийт төлбөр'),
                  const SizedBox(height: 6),
                  Text(
                    '${data.total} ₮',
                    style: theme.textTheme.headlineMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Ачаа нэмэх'),
            onPressed: () => showCargoForm(context, data),
          ),
          const SizedBox(height: 20),
          Text('Миний ачаа', style: theme.textTheme.titleLarge),
          if (data.error != null)
            ListTile(
              title: Text(data.error!),
              trailing: TextButton(
                onPressed: data.load,
                child: const Text('Дахин оролдох'),
              ),
            )
          else if (data.cached)
            const Text('Төхөөрөмж дээрх хуулбар • Сервертэй холбогдож байна'),
          if (items.isEmpty && data.error == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: Text('Одоогоор ачаа байхгүй')),
            ),
          for (final cargo in items)
            Card(
              margin: const EdgeInsets.only(top: 10),
              child: ListTile(
                titleAlignment: ListTileTitleAlignment.center,
                leading: const Icon(Icons.inventory_2_outlined),
                title: Text(cargo.code),
                subtitle: Text('${cargo.status.label}\n${priceLabel(cargo)}'),
                isThreeLine: true,
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showCargoDetail(context, data, cargo.id),
              ),
            ),
        ],
      ),
    );
  }
}

String priceLabel(Cargo cargo) =>
    cargo.price == null ? 'Үнэ хүлээгдэж байна' : '${cargo.price} ₮';
