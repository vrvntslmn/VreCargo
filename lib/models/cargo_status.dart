enum CargoStatus {
  registered('Бүртгүүлсэн'),
  warehouse('Агуулахад ирсэн'),
  shipping('Тээвэрлэж байна'),
  arrived('УБ-д ирсэн'),
  delivered('Олгосон');

  const CargoStatus(this.label);
  final String label;
}
