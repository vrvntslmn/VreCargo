enum CargoStatus {
  registered('Бүртгүүлсэн'),
  warehouse('Агуулахад ирсэн'),
  shipping('Тээвэрлэж байна'),
  arrived('УБ-д ирсэн'),
  delivered('Олгосон');

  const CargoStatus(this.label);
  final String label;

  CargoStatus? get next => switch (this) {
    CargoStatus.registered => CargoStatus.warehouse,
    CargoStatus.warehouse => CargoStatus.shipping,
    CargoStatus.shipping => CargoStatus.arrived,
    CargoStatus.arrived => CargoStatus.delivered,
    CargoStatus.delivered => null,
  };
}
