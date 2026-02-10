import 'package:firebase_database/firebase_database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/call_model.dart';

import 'package:flutter/foundation.dart'; // yuqorida qo'shing

class FirebaseService {
  final DatabaseReference _callsRef = FirebaseDatabase.instance.ref(
    'active_calls',
  );
  final CollectionReference _statsRef = FirebaseFirestore.instance.collection(
    'call_stats',
  );

  /// Yangi chaqiruv yaratish
  Future<void> createCall(CallModel call) async {
    await _callsRef.child(call.id).set(call.toMap());
    // Statistikaga ham saqlaymiz
    await _statsRef.doc(call.id).set(call.toMap());
  }

  /// Chaqiruv statusini yangilash
  Future<void> updateCall(
    String callId,
    String newStatus, {
    String? doctorId,
  }) async {
    final Map<String, dynamic> updates = {'status': newStatus};
    if (doctorId != null) {
      updates['doctorId'] = doctorId;
    }
    await _callsRef.child(callId).update(updates);
    await _statsRef.doc(callId).update(updates);
  }

  /// Real-time faol chaqiruvlarni olish (stream)
  Stream<List<CallModel>> getActiveCalls() {
    return _callsRef.onValue.map((DatabaseEvent event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;

      if (data == null) {
        return <CallModel>[];
      }

      return data.entries
          .map((entry) {
            final key = entry.key as String;
            final value = entry.value as Map<dynamic, dynamic>;
            return CallModel.fromMap(key, value);
          })
          .where((call) => call.status != 'completed')
          .toList();
    });
  }

  /// Admin uchun statistika (oxirgi 50 ta chaqiruv)
  Future<List<CallModel>> getStats() async {
    try {
      final QuerySnapshot snapshot =
          await _statsRef
              .orderBy('createdAt', descending: true)
              .limit(50)
              .get();

      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>?;

        // Agar data null bo'lsa, bo'sh map bilan davom ettiramiz (crashdan saqlaydi)
        return CallModel.fromMap(doc.id, data ?? {});
      }).toList();
    } catch (e) {
      debugPrint('Statistika olishda xato: $e');
      return []; // xato bo'lsa bo'sh ro'yxat qaytaramiz
    }
  }
}
