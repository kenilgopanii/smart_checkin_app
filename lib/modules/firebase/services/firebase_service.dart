// lib/modules/firebase/services/firebase_service.dart
//
// Firebase Backend Integration
// Handles Authentication and Firestore CRUD operations for Cloud Sync.

import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── Initialization ──────────────────────────────────────────
  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
      // Enable offline persistence for Firestore
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
    } catch (e) {
      debugPrint('Firebase initialization failed (might already be initialized): $e');
    }
  }

  // ─── Authentication ──────────────────────────────────────────
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserCredential?> signIn(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  String _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found': return 'No user found for that email.';
      case 'wrong-password': return 'Wrong password provided.';
      case 'invalid-email':  return 'The email address is badly formatted.';
      case 'user-disabled':  return 'This user account has been disabled.';
      default:               return e.message ?? 'Authentication failed.';
    }
  }

  // ─── Sync / CRUD Operations (Firestore) ──────────────────────
  // The entities sync to collections matching their names.
  //   Events -> 'events'
  //   Participants -> 'participants'
  //   Check-in Logs -> 'checkinLogs'

  String _getCollectionName(String entityType) {
    switch (entityType) {
      case 'event':        return 'events';
      case 'participant':  return 'participants';
      case 'checkinLog':   return 'checkinLogs';
      default:             return entityType; // fallback
    }
  }

  /// Processes a single sync queue item containing the payload
  Future<void> processSyncItem(Map<String, dynamic> item) async {
    if (currentUser == null) {
      throw Exception('User is not authenticated. Cannot sync to cloud.');
    }

    final entityType = item['entityType'] as String;
    final entityId   = item['entityId'] as String;
    final action     = item['action'] as String;
    final collection = _getCollectionName(entityType);

    final docRef = _db.collection(collection).doc(entityId);

    try {
      switch (action) {
        case 'create':
        case 'update':
          final payloadStr = item['payload'] as String;
          final payload = jsonDecode(payloadStr) as Map<String, dynamic>;
          
          // Inject user ID for security rules / multi-tenant separation
          payload['userId'] = currentUser!.uid;
          
          await docRef.set(payload, SetOptions(merge: true));
          break;
          
        case 'delete':
          await docRef.delete();
          break;
          
        default:
          throw Exception('Unknown sync action: $action');
      }
    } on FirebaseException catch (e) {
      throw Exception('Firestore Error [${e.code}]: ${e.message}');
    } catch (e) {
      throw Exception('Failed to process sync item: $e');
    }
  }

  // ─── Downward Sync (Cloud -> Local) ─────────────────────────
  // Optional capability to pull data from cloud to local Hive DB
  // Useful when logging in on a new device.
  Future<List<Map<String, dynamic>>> fetchCollection(String collection) async {
    if (currentUser == null) return [];
    
    try {
      final snapshot = await _db
          .collection(collection)
          .where('userId', isEqualTo: currentUser!.uid)
          .get();
          
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id; // ensure ID matches doc
        return data;
      }).toList();
    } catch (e) {
      debugPrint('Error fetching collection $collection: $e');
      return [];
    }
  }
}
