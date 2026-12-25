import 'cargo_progress.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/pricing.dart';
import '../models/cargo.dart';
import '../models/cargo_status.dart';
import '../providers/auth_provider.dart';
import '../providers/cargo_provider.dart';
import '../providers/settings_provider.dart';
import 'calculator_screen.dart';
import 'cargo_detail.dart';
import 'cargo_form.dart';

class CargosScreen extends StatefulWidget {
  const CargosScreen({super.key});
  @override
  State<CargosScreen> createState() => _CargosScreenState();
}

class _CargosScreenState extends State<CargosScreen> {
  int index = 0;
  void select(int i) {
    FocusScope.of(context).unfocus();
    setState(() => index = i);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: IndexedStack(
        index: index,
        children: [
          CargoList(onViewAll: () => select(1)),
          const CargoList(),
          const CalculatorScreen(),
          const ProfileScreen(),
        ],
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: index,
      onDestinationSelected: select,
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Нүүр'),
        NavigationDestination(
          icon: Icon(Icons.inventory_2_outlined),
          label: 'Ачаа',
        ),
        NavigationDestination(
          icon: Icon(Icons.calculate_outlined),
          label: 'Тооцоолуур',
        ),
        NavigationDestination(icon: Icon(Icons.person_outline), label: 'Би'),
      ],
    ),
  );
}

class CargoList extends StatefulWidget {
  const CargoList({super.key, this.onViewAll});
  final VoidCallback? onViewAll;
  @override
  State<CargoList> createState() => _CargoListState();
}

class _CargoListState extends State<CargoList> {
  String query = '';
  CargoStatus? filter;
  @override
  Widget build(BuildContext context) {
    final data = context.watch<CargoProvider>();
    final home = widget.onViewAll != null;
    final theme = Theme.of(context);
    final all = data.items;
    final items = home
        ? all.take(3)
        : all.where(
            (c) =>
                c.code.contains(query) &&
                (filter == null || filter == c.status),
          );
    if (data.isLoading) return const Center(child: CircularProgressIndicator());
    return ListView(
      key: PageStorageKey(home),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        if (home) ...[
          Text(
            'Сайн байна уу, ${data.name}',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          CargoSummary(items: all, total: data.total),
        ] else ...[
          Text('Миний ачаа', style: theme.textTheme.titleLarge),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: theme.colorScheme.surfaceContainerLow,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Трак кодоор хайх',
                  ),
                  onChanged: (s) =>
                      setState(() => query = s.trim().toUpperCase()),
                ),
              ),
              const SizedBox(width: 10),
              PopupMenuButton<int>(
                tooltip: 'Төлвөөр шүүх',
                initialValue: filter?.index ?? -1,
                position: PopupMenuPosition.under,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                onSelected: (i) => setState(
                  () => filter = i < 0 ? null : CargoStatus.values[i],
                ),
                itemBuilder: (_) => [
                  for (final s in <CargoStatus?>[null, ...CargoStatus.values])
                    PopupMenuItem(
                      value: s?.index ?? -1,
                      child: Row(
                        children: [
                          Icon(
                            s == null ? Icons.apps : statusIcon(s),
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Text(s?.label ?? 'Бүх төлөв')),
                          if (filter == s)
                            Icon(Icons.check, color: theme.colorScheme.primary),
                        ],
                      ),
                    ),
                ],
                child: Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: filter == null
                        ? theme.colorScheme.primaryContainer
                        : theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.tune,
                    color: filter == null
                        ? theme.colorScheme.onPrimaryContainer
                        : theme.colorScheme.onPrimary,
                  ),
                ),
              ),
            ],
          ),
          if (filter != null)
            Align(
              alignment: Alignment.centerLeft,
              child: InputChip(
                avatar: Icon(statusIcon(filter!), size: 18),
                label: Text(filter!.label),
                onDeleted: () => setState(() => filter = null),
              ),
            ),
          const SizedBox(height: 12),
        ],
        FilledButton.icon(
          icon: const Icon(Icons.add),
          label: const Text('Ачаа бүртгүүлэх'),
          onPressed: () => showCargoForm(context, data),
        ),
        const SizedBox(height: 12),
        if (home)
          Row(
            children: [
              Expanded(
                child: Text(
                  'Сүүлийн ачаанууд',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              TextButton(
                onPressed: widget.onViewAll,
                child: const Text('Бүгдийг харах'),
              ),
            ],
          ),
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
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 36),
            child: Center(
              child: Text(
                all.isEmpty
                    ? 'Одоогоор ачаа байхгүй'
                    : 'Тохирох ачаа олдсонгүй',
              ),
            ),
          ),
        for (final cargo in items) CargoCard(cargo: cargo),
      ],
    );
  }
}

class CargoSummary extends StatelessWidget {
  const CargoSummary({super.key, required this.items, required this.total});
  final List<Cargo> items;
  final int total;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = items.where((c) => c.status != CargoStatus.delivered);
    final shipping = active
        .where((c) => c.status == CargoStatus.shipping)
        .length;
    final arrived = active.where((c) => c.status == CargoStatus.arrived).length;
    Widget stat(String label, int count, {int flex = 1}) => Expanded(
      flex: flex,
      child: Column(
        children: [
          Text(label, textAlign: TextAlign.center),
          Text('$count', style: theme.textTheme.titleLarge),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card.filled(
          margin: EdgeInsets.zero,
          color: theme.colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Нийт төлбөр'),
                Text(
                  money(total),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              stat('Бүртгэсэн', active.length - shipping - arrived),
              stat('Тээвэрлэгдэж буй', shipping, flex: 2),
              stat('Буусан', arrived),
            ],
          ),
        ),
      ],
    );
  }
}

class CargoCard extends StatelessWidget {
  const CargoCard({super.key, required this.cargo});
  final Cargo cargo;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(top: 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            showCargoDetail(context, context.read<CargoProvider>(), cargo.id),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(cargo.code, style: theme.textTheme.titleMedium),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 12),
              CargoProgress(cargo.status),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    Text(
                      cargo.status.label,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.primary,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          cargo.price == null
                              ? Icons.scale_outlined
                              : Icons.payments_outlined,
                          size: 17,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            cargo.price == null
                                ? 'Хүлээгдэж буй'
                                : money(cargo.price!),
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final user = context.watch<CargoProvider>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Миний мэдээлэл', style: Theme.of(context).textTheme.titleLarge),
        ListTile(
          leading: const Icon(Icons.person_outline),
          title: Text(user.name),
          subtitle: Text(user.phone),
        ),
        SwitchListTile(
          title: const Text('Бараан горим'),
          value: settings.isDark,
          onChanged: settings.setDarkMode,
        ),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Гарах'),
          onTap: context.read<AuthProvider>().logout,
        ),
      ],
    );
  }
}
