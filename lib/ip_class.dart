import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class IpController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 🚄 DEFAULT = Railway (safe fallback)
  var ipAddress = 'https://cryptology-production.up.railway.app'.obs;

  // Firestore config
  final String _collection = 'config';
  final String _doc = 'server';
  final String _field = 'ip';

  @override
  void onInit() {
    super.onInit();
    // 🔥 Try Firestore, fallback is Railway
    fetchIPFromFirestore();
  }

  Future<void> fetchIPFromFirestore() async {
    try {
      final doc = await _firestore.collection(_collection).doc(_doc).get();

      if (doc.exists) {
        final value = doc.data()?[_field];

        if (value is String && value.isNotEmpty) {
          ipAddress.value = value;
        }
      }
    } catch (e) {
      // ❌ Firestore fails → Railway remains
      print('Firestore fetch failed, using Railway: $e');
    }
  }

  Future<void> updateIP(String newIp) async {
    try {
      ipAddress.value = newIp;

      await _firestore.collection(_collection).doc(_doc).set({
        _field: newIp,
      }, SetOptions(merge: true));
    } catch (e) {
      print('Firestore update failed: $e');
    }
  }
}

// // With Local Host
// import 'dart:convert';
// import 'package:get/get.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:http/http.dart' as http;

// class IpController extends GetxController {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   // Priority URLs
//   final String _localUrl = 'http://192.168.0.3:5000';
//   final String _railwayUrl = 'https://cryptology-production.up.railway.app';

//   // Active base URL
//   var ipAddress = ''.obs;

//   // Firestore config
//   final String _collection = 'config';
//   final String _doc = 'server';
//   final String _field = 'ip';

//   @override
//   void onInit() {
//     super.onInit();
//     _resolveIp();
//   }

//   /// Resolve in order: LOCAL → RAILWAY → FIRESTORE
//   Future<void> _resolveIp() async {
//     if (await _isApiAlive(_localUrl)) {
//       ipAddress.value = _localUrl;
//       print('🟢 Using LOCAL: ${ipAddress.value}');
//       return;
//     }

//     if (await _isApiAlive(_railwayUrl)) {
//       ipAddress.value = _railwayUrl;
//       print('🚄 Using RAILWAY: ${ipAddress.value}');
//       return;
//     }

//     await fetchIPFromFirestore();
//     if (ipAddress.value.isEmpty) {
//       ipAddress.value = _railwayUrl; // absolute last resort
//     }
//     print('🔥 Using FIRESTORE fallback: ${ipAddress.value}');
//   }

//   /// Checks if /encode endpoint is reachable (Postman-like)
//   Future<bool> _isApiAlive(String baseUrl) async {
//     try {
//       final uri = Uri.parse('$baseUrl/encode');

//       // This payload may need to match what your backend expects.
//       // If your backend requires specific keys, adjust below.
//       final payload = jsonEncode({"text": "ping"});

//       final res = await http
//           .post(
//             uri,
//             headers: {'Content-Type': 'application/json'},
//             body: payload,
//           )
//           .timeout(const Duration(seconds: 2));

//       // Many APIs return 200/201 on success.
//       // Some return 400/422 if payload doesn't match but endpoint exists.
//       // Treat 2xx AND common validation errors as "alive".
//       if (res.statusCode >= 200 && res.statusCode < 300) return true;
//       if (res.statusCode == 400 || res.statusCode == 422) return true;

//       return false;
//     } catch (_) {
//       return false;
//     }
//   }

//   /// Firestore fallback
//   Future<void> fetchIPFromFirestore() async {
//     try {
//       final doc = await _firestore.collection(_collection).doc(_doc).get();
//       if (doc.exists) {
//         final value = doc.data()?[_field];
//         if (value is String && value.isNotEmpty) {
//           ipAddress.value = value;
//         }
//       }
//     } catch (e) {
//       print('Firestore fetch failed: $e');
//     }
//   }

//   /// Manual update (Drawer UI)
//   Future<void> updateIP(String newIp) async {
//     ipAddress.value = newIp;
//     try {
//       await _firestore.collection(_collection).doc(_doc).set({
//         _field: newIp,
//       }, SetOptions(merge: true));
//     } catch (e) {
//       print('Firestore update failed: $e');
//     }
//   }
// }
