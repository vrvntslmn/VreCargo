import 'package:flutter/material.dart';

import '../core/pricing.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});
  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String input = '';
  @override
  Widget build(BuildContext context) {
    final kg = double.tryParse(input.replaceAll(',', '.')) ?? 0;
    final valid = kg > 0 && kg <= 1000;
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Үнийн тооцоолуур', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 12),
        Text('1 кг • ${money(rate)}\nДоод үнэ • ${money(minimumPrice)}'),
        const SizedBox(height: 20),
        TextField(
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Ачааны жин',
            suffixText: 'кг',
            hintText: '2.5',
            errorText: input.isEmpty || valid
                ? null
                : '0-ээс их, 1000 кг хүртэл жин оруулна уу',
          ),
          onChanged: (s) => setState(() => input = s.trim()),
        ),
        const SizedBox(height: 24),
        const Text('Урьдчилсан төлбөр'),
        Text(
          valid ? money(cargoPrice(kg)) : '—',
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: 12),
        const Text('Эцсийн төлбөрийг агуулахад жинлэсний дараа бодно.'),
      ],
    );
  }
}
