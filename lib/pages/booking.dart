import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:movieapp/services/database.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shimmer/shimmer.dart';
import '../services/shared_pref.dart';

class Booking extends StatefulWidget {
  const Booking({super.key});

  @override
  State<Booking> createState() => _BookingState();
}

class _BookingState extends State<Booking> {
  String? id, name;
  Stream? bookingStream;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // 1. CLEANED UP STATE MANAGEMENT
  Future<void> _loadData() async {
    id = await SharedPreferenceHelper().getUserId();
    name = await SharedPreferenceHelper().getUserName();
    if (id != null) {
      // This assumes your DatabaseMethods().getbookings(id!) function is working correctly.
      // NEW CODE (Correct)
      bookingStream = await DatabaseMethods().getbookings(id!);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        margin: EdgeInsets.only(top: 50.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Text(
                "My Bookings",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 20.0),
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 20.0, horizontal: 20.0),
                decoration: BoxDecoration(
                  color: Color(0xff1e232c),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                // 2. ROBUST STREAMBUILDER: Handles all states (loading, error, empty, data)
                child: StreamBuilder(
                  stream: bookingStream,
                  builder: (context, AsyncSnapshot snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return _buildShimmerEffect(); // Show loading animation
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          "An error occurred.",
                          style: TextStyle(color: Colors.white, fontSize: 18),
                        ),
                      );
                    }
                    if (!snapshot.hasData || snapshot.data.docs.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.movie_filter_outlined, color: Colors.grey, size: 60),
                            SizedBox(height: 20),
                            Text(
                              "No Bookings Found",
                              style: TextStyle(color: Colors.white, fontSize: 20),
                            ),
                            Text(
                              "Your booked tickets will appear here.",
                              style: TextStyle(color: Colors.grey, fontSize: 16),
                            ),
                          ],
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: snapshot.data.docs.length,
                      itemBuilder: (context, index) {
                        DocumentSnapshot ds = snapshot.data.docs[index];
                        // Using our new, clean TicketCard widget
                        return TicketCard(ds: ds);
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 3. SHIMMER LOADING EFFECT WIDGET
  Widget _buildShimmerEffect() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[800]!,
      highlightColor: Colors.grey[700]!,
      child: ListView.builder(
        itemCount: 4,
        itemBuilder: (context, index) => Container(
          height: 150,
          margin: EdgeInsets.only(bottom: 25.0),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    );
  }
}

// 4. REUSABLE TICKET CARD WIDGET
class TicketCard extends StatelessWidget {
  final DocumentSnapshot ds;

  const TicketCard({Key? key, required this.ds}) : super(key: key);

  void _showQrDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        contentPadding: EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              ds["Movie"],
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
            ),
            SizedBox(height: 10),
            Text(
              "${ds["Date"]} - ${ds["Time"]}",
              style: TextStyle(color: Colors.black54, fontSize: 16),
            ),
            SizedBox(height: 20),
            QrImageView(
              data: ds["QrId"],
              version: QrVersions.auto,
              size: 200.0,
            ),
            SizedBox(height: 20),
            Text(
              "Present this QR at the entrance",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showQrDialog(context),
      child: Container(
        margin: EdgeInsets.only(bottom: 25.0),
        child: Material(
          elevation: 5.0,
          shadowColor: Colors.black.withOpacity(0.5),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.asset(ds["MovieImage"], height: 120, width: 90, fit: BoxFit.cover),
                ),
                SizedBox(width: 20.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ds["Movie"],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.black, fontSize: 20.0, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 8.0),
                      Row(
                        children: [
                          Icon(Icons.calendar_today, size: 16, color: Colors.grey.shade700),
                          SizedBox(width: 8.0),
                          Text(ds["Date"], style: TextStyle(color: Colors.black54, fontSize: 16.0)),
                        ],
                      ),
                      SizedBox(height: 5.0),
                      Row(
                        children: [
                          Icon(Icons.access_time_filled, size: 16, color: Colors.grey.shade700),
                          SizedBox(width: 8.0),
                          Text(ds["Time"], style: TextStyle(color: Colors.black54, fontSize: 16.0)),
                        ],
                      ),
                      SizedBox(height: 12.0),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                            color: Color(0xff1e232c),
                            borderRadius: BorderRadius.circular(30)
                        ),
                        child: Text(
                          "View Ticket / QR",
                          style: TextStyle(color: Color(0xffedb41d), fontWeight: FontWeight.bold),
                        ),
                      )
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}