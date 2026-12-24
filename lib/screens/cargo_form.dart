import 'package:flutter/material.dart';

import '../core/validators.dart';
import '../models/cargo.dart';
import '../providers/cargo_provider.dart';

Future<void> showCargoForm(
  BuildContext context,
  CargoProvider data, {
  Cargo? cargo,
}) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (_) => CargoForm(data: data, cargo: cargo),
);

class CargoForm extends StatefulWidget {
  const CargoForm({super.key, required this.data, this.cargo});
  final CargoProvider data;
  final Cargo? cargo;

  @override
  State<CargoForm> createState() => _CargoFormState();
}

class _CargoFormState extends State<CargoForm> {
  final _form = GlobalKey<FormState>();
  late final _code = TextEditingController(text: widget.cargo?.code);
  late final _description = TextEditingController(
    text: widget.cargo?.description,
  );
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.data.save(_code.text, _description.text, old: widget.cargo);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e is FormatException
            ? e.message
            : 'Хадгалж чадсангүй. Холболтоо шалгана уу.';
      });
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(widget.cargo == null ? 'Ачаа нэмэх' : 'Ачаа засах'),
    content: Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: _code,
            enabled: !_saving,
            validator: validateCode,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              labelText: 'Трак код',
              hintText: 'SF12345678',
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _description,
            enabled: !_saving,
            validator: validateDescription,
            decoration: const InputDecoration(labelText: 'Барааны тайлбар'),
          ),
          if (_error != null)
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: _saving ? null : () => Navigator.pop(context),
        child: const Text('Болих'),
      ),
      FilledButton(
        onPressed: _saving ? null : _submit,
        child: Text(_saving ? 'Хадгалж байна' : 'Хадгалах'),
      ),
    ],
  );
}
