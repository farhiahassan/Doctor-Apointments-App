import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../core/constants.dart';
import '../models/appointment.dart';

class AppointmentProvider extends ChangeNotifier {
  List<Appointment> _appointments = [];
  bool _isLoading = false;

  List<Appointment> get appointments => _appointments;
  bool get isLoading => _isLoading;

  Future<void> fetchMyAppointments(String token) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/api/appointments/my'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['appointments'] is List) {
        _appointments = (data['appointments'] as List)
            .map((item) => Appointment.fromJson(item))
            .toList();
      }
    } catch (e) {
      debugPrint('Error fetching appointments: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> bookAppointment(
    String token,
    String doctorId,
    DateTime date,
    String timeSlot,
    String reason,
  ) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/api/appointments'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'doctorId': doctorId,
          'date': DateFormat('yyyy-MM-dd').format(date),
          'time': timeSlot,
          'reason': reason,
        }),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 201 || response.statusCode == 200) {
        return null; // Success
      } else {
        return data['message'] ?? 'Booking failed';
      }
    } catch (e) {
      return 'Something went wrong. Try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchDoctorAppointments(String token, String doctorId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/api/appointments/doctor/$doctorId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['appointments'] is List) {
        _appointments = (data['appointments'] as List)
            .map((item) => Appointment.fromJson(item))
            .toList();
      }
    } catch (e) {
      debugPrint('Error fetching doctor appointments: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAllAppointments(String token) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/api/appointments'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['appointments'] is List) {
        _appointments = (data['appointments'] as List)
            .map((item) => Appointment.fromJson(item))
            .toList();
      }
    } catch (e) {
      debugPrint('Error fetching all appointments: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateStatus(String token, String appointmentId, String status) async {
    try {
      final response = await http.put(
        Uri.parse('${AppConstants.baseUrl}/api/appointments/$appointmentId/status'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'status': status}),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        // Find and update in local list
        final index = _appointments.indexWhere((a) => a.id == appointmentId);
        if (index != -1) {
          _appointments[index] = Appointment(
            id: _appointments[index].id,
            patient: _appointments[index].patient,
            doctor: _appointments[index].doctor,
            patientId: _appointments[index].patientId,
            doctorId: _appointments[index].doctorId,
            appointmentDate: _appointments[index].appointmentDate,
            timeSlot: _appointments[index].timeSlot,
            status: status,
            reasonForVisit: _appointments[index].reasonForVisit,
          );
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('Error updating status: $e');
    }
  }
}
