class Appointment {
  const Appointment({
    this.id,
    required this.doctorId,
    required this.doctorName,
    required this.patientName,
    required this.phone,
    required this.date,
    required this.time,
    required this.userEmail,
  });

  final int? id;
  final int doctorId;
  final String doctorName;
  final String patientName;
  final String phone;
  final String date;
  final String time;
  final String userEmail;

  Map<String, Object?> toMap() => {
    'id': id,
    'doctorId': doctorId,
    'doctorName': doctorName,
    'patientName': patientName,
    'phone': phone,
    'date': date,
    'time': time,
    'userEmail': userEmail,
  };
  factory Appointment.fromMap(Map<String, Object?> map) => Appointment(
    id: (map['id'] as num?)?.toInt(),
    doctorId: (map['doctorId'] as num).toInt(),
    doctorName: (map['doctorName'] ?? '').toString(),
    patientName: (map['patientName'] ?? '').toString(),
    phone: (map['phone'] ?? '').toString(),
    date: (map['date'] ?? '').toString(),
    time: (map['time'] ?? '').toString(),
    userEmail: (map['userEmail'] ?? '').toString(),
  );
}
