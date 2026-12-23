String? validateName(String? value) {
  if (value == null || value.trim().isEmpty) return 'Нэрээ оруулна уу';
  return null;
}

String? validatePhone(String? value) =>
    RegExp(r'^[6-9][0-9]{7}$').hasMatch(value ?? '')
    ? null
    : '6–9-өөр эхэлсэн 8 оронтой дугаар оруулна уу';

String? validatePassword(String? value) =>
    (value?.length ?? 0) >= 6 ? null : 'Дор хаяж 6 тэмдэгт оруулна уу';
