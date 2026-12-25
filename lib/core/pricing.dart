const rate = 2600;
const minimumPrice = 3000;

int cargoPrice(double kg) {
  if (!kg.isFinite || kg <= 0 || kg > 1000) throw ArgumentError.value(kg);
  final amount = (kg * rate).round();
  return amount < minimumPrice ? minimumPrice : amount;
}

String money(int amount) {
  final digits = amount.toString().replaceAllMapped(
    RegExp(r'\d(?=(\d{3})+$)'),
    (m) => '${m[0]},',
  );
  return '$digits ₮';
}
