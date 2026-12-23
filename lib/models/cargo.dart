enum CargoStatus {
  registered('Бүртгүүлсэн'),
  warehouse('Агуулахад ирсэн'),
  shipping('Тээвэрлэж байна'),
  arrived('УБ-д ирсэн'),
  delivered('Олгосон');

  const CargoStatus(this.label);
  final String label;
}

class Cargo {
  const Cargo({
    required this.id,
    required this.ownerId,
    required this.code,
    required this.description,
    this.status = CargoStatus.registered,
    this.weight,
  });
  final String id, ownerId, code, description;
  final CargoStatus status;
  final double? weight;
}
