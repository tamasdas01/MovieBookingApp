import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:movieapp/pages/booking.dart';

// In services/database.dart -> inside class DatabaseMethods


class DatabaseMethods{

  Stream<QuerySnapshot> getUserBookings(String userId) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('bookings')
        .orderBy('Date', descending: true) // Show newest bookings first
        .snapshots();
  }
  Future addUserDetails(Map<String, dynamic> userInfoMap, String id)async{
    return await FirebaseFirestore.instance.collection("users").doc(id).set(userInfoMap);
  }

  Future <QuerySnapshot>getUserbyemail(String email) async{
    return await FirebaseFirestore.instance.collection("users").where("Email",isEqualTo: email).get();
  }

  Future addUserBooking(Map<String, dynamic> userInfoMap, String id)async{
  return await FirebaseFirestore.instance.collection("users").doc(id).collection("Booking").add(userInfoMap);
  }

  Future<Stream<QuerySnapshot>>getbookings(String id)async{
    return await FirebaseFirestore.instance.collection("users").doc(id).collection("Booking").snapshots();
  }
}