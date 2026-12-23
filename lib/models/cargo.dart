import 'cargo_status.dart';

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
