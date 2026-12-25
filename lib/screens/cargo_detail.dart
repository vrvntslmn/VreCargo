import 'cargo_progress.dart';
import '../core/pricing.dart';

import 'package:flutter/material.dart';

import '../models/cargo.dart';
import '../models/cargo_status.dart';
import '../providers/cargo_provider.dart';
import 'cargo_form.dart';

String formatDate(DateTime date) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${date.year}.${two(date.month)}.${two(date.day)}  ${two(date.hour)}:${two(date.minute)}';
}

Future<void> showCargoDetail(
  BuildContext context,
  CargoProvider data,
  String id,
) async {
  final action = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheet) => ListenableBuilder(
      listenable: data,
      builder: (_, _) {
        final cargo = data.items.where((c) => c.id == id).firstOrNull;
        if (cargo == null) return const ListTile(title: Text('Ачаа олдсонгүй'));
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              Text(cargo.code, style: Theme.of(sheet).textTheme.titleLarge),
              Text(cargo.description),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.scale_outlined),
                      title: const Text('Жин'),
                      subtitle: Text(
                        cargo.weight == null
                            ? 'Хүлээгдэж буй'
                            : '${cargo.weight} кг',
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.payments_outlined),
                      title: const Text('Үнэ'),
                      subtitle: Text(
                        cargo.price == null ? 'Тооцоогүй' : money(cargo.price!),
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 28),
              Text('Ачааны явц', style: Theme.of(sheet).textTheme.titleMedium),
              const SizedBox(height: 16),
              CargoProgress(cargo.status),
              const SizedBox(height: 12),
              for (final status in CargoStatus.values.reversed)
                if (cargo.history.containsKey(status))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            status.label,
                            style: TextStyle(
                              color: status == cargo.status
                                  ? Theme.of(sheet).colorScheme.primary
                                  : null,
                            ),
                          ),
                        ),
                        Text(
                          formatDate(cargo.history[status]!),
                          style: Theme.of(sheet).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
              const SizedBox(height: 12),
              if (cargo.canEdit)
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Мэдээлэл засах'),
                      onPressed: () => Navigator.pop(sheet, 'edit'),
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Устгах'),
                      onPressed: () => Navigator.pop(sheet, 'delete'),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    ),
  );
  if (!context.mounted || action == null) return;
  final cargo = data.items.where((c) => c.id == id).firstOrNull;
  if (cargo == null || !cargo.canEdit) return;
  if (action == 'edit') {
    await showCargoForm(context, data, cargo: cargo);
  } else {
    await confirmDelete(context, data, cargo);
  }
}

Future<void> confirmDelete(
  BuildContext context,
  CargoProvider data,
  Cargo cargo,
) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: const Text('Ачаа устгах уу?'),
      content: Text('${cargo.code} дугаартай ачаа устах болно.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: const Text('Болих'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialog, true),
          child: const Text('Устгах'),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  try {
    await data.remove(cargo);
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e is FormatException
                ? e.message
                : 'Устгаж чадсангүй. Дахин оролдоно уу.',
          ),
        ),
      );
    }
  }
}
