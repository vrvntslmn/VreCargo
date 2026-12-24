import 'cargo_status.dart';

class Cargo {
  const Cargo({
    required this.id,
    required this.ownerId,
    required this.code,
    required this.description,
    required this.history,
    this.status = CargoStatus.registered,
    this.weight,
    this.price,
  });
  final String id, ownerId, code, description;
  final CargoStatus status;
  final double? weight;
  final int? price;
  final Map<CargoStatus, DateTime> history;

  bool get canEdit => status == CargoStatus.registered;
  int get payable => status == CargoStatus.delivered ? 0 : price ?? 0;

  Map<String, Object?> toMap() => {
    'id': id,
    'ownerId': ownerId,
    'code': code,
    'description': description,
    'status': status.name,
    'weight': weight,
    'price': price,
  };

  factory Cargo.fromMap(
    Map<String, dynamic> row,
    Map<CargoStatus, DateTime> history,
  ) => Cargo(
    id: row['id'],
    ownerId: row['ownerId'],
    code: row['code'],
    description: row['description'],
    status: CargoStatus.values.byName(row['status']),
    weight: (row['weight'] as num?)?.toDouble(),
    price: row['price'],
    history: history,
  );
}
