import 'package:flutter/material.dart';

import '../core/pricing.dart';
import '../models/cargo.dart';
import '../models/cargo_status.dart';
import '../providers/admin_provider.dart';
import 'cargo_progress.dart';
import 'cargo_detail.dart' show formatDate;

class AdminDetail extends StatefulWidget {
  const AdminDetail({super.key, required this.data, required this.id});
  final AdminProvider data;
  final String id;
  @override
  State<AdminDetail> createState() => _AdminDetailState();
}

class _AdminDetailState extends State<AdminDetail> {
  String input = '';
  String? error;
  bool busy = false;

  Future<void> _submit(Cargo cargo, {double? kg}) async {
    FocusScope.of(context).unfocus();
    if (kg == null) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(cargo.code),
          content: Text(
            '«${cargo.status.next!.label}» төлөвт шилжүүлэх үү? Буцаах боломжгүй.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Болих'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Батлах'),
            ),
          ],
        ),
      );
      if (!mounted || ok != true) return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (kg == null) {
        await widget.data.advance(cargo);
      } else {
        await widget.data.weigh(cargo, kg);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          busy = false;
          error = e is FormatException
              ? e.message
              : 'Хадгалж чадсангүй. Холболтоо шалгаад дахин оролдоно уу.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.data,
    builder: (context, _) {
      final c = widget.data.find(widget.id);
      if (c == null) return const ListTile(title: Text('Ачаа олдсонгүй'));
      final theme = Theme.of(context);
      final kg = double.tryParse(input.trim().replaceAll(',', '.')) ?? 0;
      final valid = kg > 0 && kg <= 1000;
      final warehouse = c.status == CargoStatus.warehouse;
      final needsWeight = warehouse && c.weight == null;
      return SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            20 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          children: [
            Text(c.code, style: theme.textTheme.titleLarge),
            Text(c.description),
            const SizedBox(height: 8),
            Text(widget.data.ownerLabel(c), style: theme.textTheme.titleMedium),
            const Divider(height: 28),
            CargoProgress(c.status),
            const SizedBox(height: 12),
            for (final s in CargoStatus.values)
              if (c.history.containsKey(s))
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    children: [
                      Text(s.label),
                      Text(
                        formatDate(c.history[s]!),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
            const SizedBox(height: 12),
            if (c.price != null)
              Text(
                '${c.weight} кг  ·  ${money(c.price!)}',
                style: theme.textTheme.titleLarge,
              ),
            if (warehouse) ...[
              const SizedBox(height: 12),
              TextField(
                enabled: !busy,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: needsWeight ? 'Ачааны жин' : 'Жин засах',
                  suffixText: 'кг',
                  errorText: input.isNotEmpty && !valid
                      ? '0-ээс их, 1000 кг хүртэл жин оруулна уу'
                      : null,
                  helperText: valid
                      ? 'Төлбөр: ${money(cargoPrice(kg))}'
                      : '1 кг • ${money(rate)}    Доод үнэ • ${money(minimumPrice)}',
                ),
                onChanged: (s) => setState(() => input = s),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: busy || !valid ? null : () => _submit(c, kg: kg),
                child: const Text('Жин хадгалах'),
              ),
              if (needsWeight) const Text('Тээвэрлэхээс өмнө жин хадгална уу.'),
            ],
            const SizedBox(height: 12),
            if (error != null)
              Text(error!, style: TextStyle(color: theme.colorScheme.error)),
            if (busy)
              const LinearProgressIndicator()
            else if (c.status.next != null)
              FilledButton.icon(
                onPressed: needsWeight || (warehouse && input.isNotEmpty)
                    ? null
                    : () => _submit(c),
                icon: const Icon(Icons.arrow_forward),
                label: Text(c.status.next!.label),
              )
            else
              const Center(child: Text('Ачааг олгосон')),
          ],
        ),
      );
    },
  );
}
