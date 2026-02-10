class CallModel {
  final String id;
  final String patientId;
  final double lat;
  final double lng;
  final String status; // "new", "accepted", "in_progress", "completed"
  final DateTime createdAt;
  final String? doctorId;

  CallModel({
    required this.id,
    required this.patientId,
    required this.lat,
    required this.lng,
    required this.status,
    required this.createdAt,
    this.doctorId,
  });

  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'lat': lat,
      'lng': lng,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'doctorId': doctorId,
    };
  }

  factory CallModel.fromMap(String id, Map<dynamic, dynamic> map) {
    return CallModel(
      id: id,
      patientId: map['patientId'] as String,
      lat: (map['lat'] as num).toDouble(),
      lng: (map['lng'] as num).toDouble(),
      status: map['status'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      doctorId: map['doctorId'] as String?,
    );
  }
}
