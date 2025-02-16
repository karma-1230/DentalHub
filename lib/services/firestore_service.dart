import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:clinic_app1/models/user.dart';
import 'package:clinic_app1/models/patient.dart'; // Import PatientModel
import 'package:clinic_app1/models/doctor.dart'; // Import DoctorModel
import 'package:clinic_app1/models/appointment.dart';
import 'package:clinic_app1/models/health_metric.dart';
import 'package:clinic_app1/models/message.dart';
import 'package:clinic_app1/models/patient_record.dart';
import 'package:clinic_app1/models/report.dart';
import 'package:clinic_app1/models/service.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> addUser(UserModel user) async {
    if (user.isDoctor) {
      // If user is a doctor, add to the 'doctors' collection
      final doctor = DoctorModel(
        id: user.id,
        fName: user.fName,
        lName: user.lName,
        email: user.email,
        gender: user.gender,
        isDoctor: user.isDoctor,
        isAdmin: user.isAdmin,
        createdAt: user.createdAt,
        updatedAt: user.updatedAt,
        address: user.address,
        phoneNumber: user.phoneNumber,
        services: [], // Initially, no services
      );
      await _db.collection('doctors').doc(user.id).set(doctor.toJson());
    } else {
      // If user is not a doctor, add to the 'patients' collection
      final patient = PatientModel(
        id: user.id,
        fName: user.fName,
        lName: user.lName,
        email: user.email,
        gender: user.gender,
        isDoctor: user.isDoctor,
        isAdmin: user.isAdmin,
        createdAt: user.createdAt,
        updatedAt: user.updatedAt,
        address: user.address,
        phoneNumber: user.phoneNumber,
        assignedDoctorId: '', // Initially no assigned doctor
      );
      await _db.collection('patients').doc(user.id).set(patient.toJson());
    }
  }

  // Add Appointment
  Future<void> addAppointment(Appointment appointment) async {
    await _db
        .collection('appointments')
        .doc(appointment.id)
        .set(appointment.toJson());
  }

  // Add Health Metric
  Future<void> addHealthMetric(HealthMetric metric) async {
    await _db.collection('health_metrics').add(metric.toJson());
  }

  // Add Message
  Future<void> addMessage(Message message) async {
    await _db.collection('messages').doc(message.id).set(message.toJson());
  }

  // Add Patient Record
  Future<void> addPatientRecord(PatientRecord record) async {
    await _db.collection('patient_records').add(record.toJson());
  }

  // Add Report
  Future<void> addReport(Report report) async {
    await _db.collection('reports').doc(report.id).set(report.toJson());
  }

  // Add Service
  Future<void> addService(ServiceModel service) async {
    await _db.collection('services').doc(service.id).set(service.toJson());
  }

  // Add Dental Services
  Future<void> addDentalService() async {
    // Fetch the first doctor from the users collection
    final doctorSnapshot = await _db
        .collection('users')
        .where('isDoctor', isEqualTo: true)
        .limit(1)
        .get();
    if (doctorSnapshot.docs.isEmpty) {
      log('No doctor found.');
      return;
    }
  }

  // Fetch User by UID
  Future<UserModel?> getUserByUID(String uid) async {
    final snapshot =
        await _db.collection('users').where('id', isEqualTo: uid).get();
    if (snapshot.docs.isNotEmpty) {
      return UserModel.fromJson(snapshot.docs.first.data());
    }
    return null;
  }
}
