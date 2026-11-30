import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/vehicle.dart';
import '../models/maintenance_event.dart';
import '../models/trip.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Authentication methods
  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential?> signInAnonymously() async {
    try {
      final result = await _auth.signInAnonymously();
      return result;
    } catch (e) {
      // Let the caller show the real reason instead of failing silently.
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Vehicle methods
  Future<String> addVehicle(Vehicle vehicle) async {
    try {
      final docRef = await _firestore
          .collection('vehicles')
          .add(vehicle.toMap());
      return docRef.id;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateVehicle(Vehicle vehicle) async {
    try {
      await _firestore
          .collection('vehicles')
          .doc(vehicle.id)
          .update(vehicle.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteVehicle(String vehicleId) async {
    try {
      // Remove the vehicle's trips and maintenance events too, so no
      // orphaned documents are left behind.
      for (final name in ['trips', 'maintenance_events']) {
        final snap = await _firestore
            .collection(name)
            .where('vehicleId', isEqualTo: vehicleId)
            .get();
        if (snap.docs.isEmpty) continue;
        final batch = _firestore.batch();
        for (final d in snap.docs) {
          batch.delete(d.reference);
        }
        await batch.commit();
      }
      await _firestore.collection('vehicles').doc(vehicleId).delete();
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<Vehicle>> getVehicles(String userId) {
    return _firestore
        .collection('vehicles')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => Vehicle.fromMap(doc.data(), doc.id))
              .toList();
        });
  }

  Future<Vehicle?> getVehicle(String vehicleId) async {
    try {
      final doc = await _firestore.collection('vehicles').doc(vehicleId).get();
      if (doc.exists) {
        return Vehicle.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Trip methods
  Future<String> addTrip(Trip trip) async {
    try {
      final docRef = await _firestore.collection('trips').add(trip.toMap());
      return docRef.id;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateTrip(Trip trip) async {
    try {
      await _firestore
          .collection('trips')
          .doc(trip.id)
          .update(trip.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteTrip(String tripId) async {
    try {
      await _firestore.collection('trips').doc(tripId).delete();
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<Trip>> getTrips(String userId) {
    return _firestore
        .collection('trips')
        .where('userId', isEqualTo: userId)
        .orderBy('startTime', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => Trip.tryFromMap(doc.data(), doc.id))
              .whereType<Trip>()
              .toList();
        });
  }

  Stream<List<Trip>> getTripsForVehicle(String vehicleId) {
    return _firestore
        .collection('trips')
        .where('vehicleId', isEqualTo: vehicleId)
        .orderBy('startTime', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => Trip.tryFromMap(doc.data(), doc.id))
              .whereType<Trip>()
              .toList();
        });
  }

  Future<Trip?> getActiveTrip(String vehicleId) async {
    try {
      final querySnapshot = await _firestore
          .collection('trips')
          .where('vehicleId', isEqualTo: vehicleId)
          .where('isActive', isEqualTo: true)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final doc = querySnapshot.docs.first;
        return Trip.tryFromMap(doc.data(), doc.id);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Maintenance Event methods
  Future<String> addMaintenanceEvent(MaintenanceEvent event) async {
    try {
      final docRef = await _firestore
          .collection('maintenance_events')
          .add(event.toMap());
      return docRef.id;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateMaintenanceEvent(MaintenanceEvent event) async {
    try {
      await _firestore
          .collection('maintenance_events')
          .doc(event.id)
          .update(event.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteMaintenanceEvent(String eventId) async {
    try {
      await _firestore.collection('maintenance_events').doc(eventId).delete();
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<MaintenanceEvent>> getMaintenanceEvents(String userId) {
    return _firestore
        .collection('maintenance_events')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => MaintenanceEvent.fromMap(doc.data(), doc.id))
              .toList()
            ..sort((a, b) => b.serviceDate.compareTo(a.serviceDate));
        });
  }

  Stream<List<MaintenanceEvent>> getMaintenanceEventsForVehicle(String vehicleId) {
    return _firestore
        .collection('maintenance_events')
        .where('vehicleId', isEqualTo: vehicleId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => MaintenanceEvent.fromMap(doc.data(), doc.id))
              .toList()
            ..sort((a, b) => b.serviceDate.compareTo(a.serviceDate));
        });
  }

  // Vehicle kilometers update
  Future<void> updateVehicleKilometers(String vehicleId, double newKilometers) async {
    try {
      await _firestore
          .collection('vehicles')
          .doc(vehicleId)
          .update({'currentKilometers': newKilometers});
    } catch (e) {
      rethrow;
    }
  }

  // Get upcoming maintenance events
  Stream<List<MaintenanceEvent>> getUpcomingMaintenance(String vehicleId) {
    final now = DateTime.now();
    return _firestore
        .collection('maintenance_events')
        .where('vehicleId', isEqualTo: vehicleId)
        .where('serviceDate', isGreaterThan: now)
        .orderBy('serviceDate')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => MaintenanceEvent.fromMap(doc.data(), doc.id))
              .toList()
            ..sort((a, b) => b.serviceDate.compareTo(a.serviceDate));
        });
  }
}
