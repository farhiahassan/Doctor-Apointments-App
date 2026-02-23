import 'user.dart';
import 'doctor.dart';

class Appointment {
  final String id;
  final User? patient;
  final Doctor? doctor;
  final String? patientId;
  final String? doctorId;
  final DateTime appointmentDate;
  final String timeSlot;
  final String status;
  final String reasonForVisit;
  final String? notes;
  final String? prescription;

  Appointment({
    required this.id,
    this.patient,
    this.doctor,
    this.patientId,
    this.doctorId,
    required this.appointmentDate,
    required this.timeSlot,
    required this.status,
    required this.reasonForVisit,
    this.notes,
    this.prescription,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    final patientValue = json['patient'] ?? json['patientId'];
    final doctorValue = json['doctor'] ?? json['doctorId'];

    final String? patientId =
        patientValue is String ? patientValue : patientValue?['_id'];
    final String? doctorId =
        doctorValue is String ? doctorValue : doctorValue?['_id'];

    final String? dateString =
        json['date'] ?? json['appointmentDate'] ?? json['appointment_date'];
    DateTime parsedDate;
    try {
      parsedDate = DateTime.parse(dateString ?? '');
    } catch (_) {
      parsedDate = DateTime.now();
    }

    return Appointment(
      id: json['_id'] ?? '',
      patient:
          patientValue is Map<String, dynamic> ? User.fromJson(patientValue) : null,
      doctor:
          doctorValue is Map<String, dynamic> ? Doctor.fromJson(doctorValue) : null,
      patientId: patientId,
      doctorId: doctorId,
      appointmentDate: parsedDate,
      timeSlot: json['time'] ?? json['timeSlot'] ?? '',
      status: (json['status'] ?? 'pending').toString(),
      reasonForVisit: json['reason'] ?? json['reasonForVisit'] ?? '',
      notes: json['notes'],
      prescription: json['prescription'],
    );
  }
}
