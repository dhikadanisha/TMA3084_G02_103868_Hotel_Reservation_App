import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class ReservationService {
  static Future<void> save({
    required String location,
    required DateTime checkIn,
    required DateTime checkOut,
    required String guestName,
    required String phone,
    required int age,
    required String email,
    required int rooms,
    required int adults,
    required int children,
  }) async {
    if (Firebase.apps.isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;
    await FirebaseFirestore.instance.collection('reservations').add({
      'location': location,
      'checkIn': Timestamp.fromDate(checkIn),
      'checkOut': Timestamp.fromDate(checkOut),
      'guestName': guestName,
      'phone': phone,
      'age': age,
      'email': email,
      'rooms': rooms,
      'adults': adults,
      'children': children,
      'userId': user?.uid,
      'created_at': FieldValue.serverTimestamp(),
    });
  }
}
