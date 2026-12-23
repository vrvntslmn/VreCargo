import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/validators.dart';
import '../providers/auth_provider.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(),
      phone = TextEditingController(),
      password = TextEditingController();
  bool register = false;
  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final title = register ? 'Бүртгүүлэх' : 'Нэвтрэх';
    return Form(
      key: form,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 24),
          if (register) ...[
            TextFormField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Нэр'),
              validator: (v) => v!.trim().isEmpty ? 'Нэрээ оруулна уу' : null,
            ),
            const SizedBox(height: 16),
          ],
          TextFormField(
            controller: phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Утасны дугаар'),
            validator: validatePhone,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: password,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Нууц үг'),
            validator: validatePassword,
          ),
          const SizedBox(height: 16),
          if (auth.error != null)
            Text(
              auth.error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          FilledButton(
            onPressed: auth.busy
                ? null
                : () {
                    if (form.currentState!.validate()) {
                      auth.submit(
                        phone.text,
                        password.text,
                        name: register ? name.text.trim() : null,
                      );
                    }
                  },
            child: Text(auth.busy ? 'Түр хүлээнэ үү' : title),
          ),
          TextButton(
            onPressed: auth.busy
                ? null
                : () {
                    form.currentState!.reset();
                    auth.error = null;
                    setState(() => register = !register);
                  },
            child: Text(register ? 'Нэвтрэх' : 'Бүртгүүлэх'),
          ),
        ],
      ),
    );
  }
}
