enum UserRole {
  customer('customer'),
  mechanic('mechanic'),
  admin('admin');

  const UserRole(this.wireValue);
  final String wireValue;

  static UserRole fromWire(String? value) => UserRole.values.firstWhere(
    (e) => e.wireValue == value,
    orElse: () => UserRole.customer,
  );
}

enum MechanicStatus {
  pending('pending'),
  approved('approved'),
  suspended('suspended'),
  rejected('rejected');

  const MechanicStatus(this.wireValue);
  final String wireValue;

  static MechanicStatus fromWire(String? value) =>
      MechanicStatus.values.firstWhere(
        (e) => e.wireValue == value,
        orElse: () => MechanicStatus.pending,
      );
}

enum VehicleType {
  bike('bike'),
  car('car');

  const VehicleType(this.wireValue);
  final String wireValue;

  static VehicleType fromWire(String? value) => VehicleType.values.firstWhere(
    (e) => e.wireValue == value,
    orElse: () => VehicleType.bike,
  );
}

enum JobStatus {
  requested('requested'),
  accepted('accepted'),
  enRoute('en_route'),
  arrived('arrived'),
  inspecting('inspecting'),
  quoted('quoted'),
  inService('in_service'),
  completed('completed'),
  paid('paid'),
  cancelled('cancelled'),
  expired('expired');

  const JobStatus(this.wireValue);
  final String wireValue;

  static JobStatus fromWire(String? value) => JobStatus.values.firstWhere(
    (e) => e.wireValue == value,
    orElse: () => JobStatus.requested,
  );

  bool get isCustomerActive => switch (this) {
    JobStatus.requested ||
    JobStatus.accepted ||
    JobStatus.enRoute ||
    JobStatus.arrived ||
    JobStatus.inspecting ||
    JobStatus.quoted ||
    JobStatus.inService ||
    JobStatus.completed => true,
    JobStatus.paid || JobStatus.cancelled || JobStatus.expired => false,
  };

  bool get isMechanicActive => switch (this) {
    JobStatus.accepted ||
    JobStatus.enRoute ||
    JobStatus.arrived ||
    JobStatus.inspecting ||
    JobStatus.quoted ||
    JobStatus.inService ||
    JobStatus.completed => true,
    JobStatus.requested ||
    JobStatus.paid ||
    JobStatus.cancelled ||
    JobStatus.expired => false,
  };
}

enum PaymentMethod {
  online('online'),
  cash('cash');

  const PaymentMethod(this.wireValue);
  final String wireValue;

  static PaymentMethod? fromWire(String? value) {
    if (value == null) return null;
    for (final v in PaymentMethod.values) {
      if (v.wireValue == value) return v;
    }
    return null;
  }
}

enum PaymentStatus {
  pending('pending'),
  paid('paid'),
  failed('failed'),
  refunded('refunded');

  const PaymentStatus(this.wireValue);
  final String wireValue;

  static PaymentStatus fromWire(String? value) =>
      PaymentStatus.values.firstWhere(
        (e) => e.wireValue == value,
        orElse: () => PaymentStatus.pending,
      );
}
