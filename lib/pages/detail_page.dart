import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;
import 'package:movieapp/services/constant.dart';
import 'package:movieapp/services/database.dart';
import 'package:movieapp/services/shared_pref.dart';
import 'package:random_string/random_string.dart';

class DetailPage extends StatefulWidget {
  final String image, name, shortdetail, moviedetail, price;
  DetailPage(
      {required this.image,
        required this.name,
        required this.shortdetail,
        required this.moviedetail,
        required this.price});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  String? id, username;
  int quantity = 1;
  int total = 0;

  // 1. SIMPLIFIED STATE: Instead of 3 booleans, use one variable for date and time.
  int selectedDateIndex = 0;
  String? selectedTimeSlot;
  String? selectedDate;

  Map<String, dynamic>? paymentIntent;

  @override
  void initState() {
    super.initState();
    total = int.parse(widget.price);
    // Set default selected date
    selectedDate = getFormattedDates().first;
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    id = await SharedPreferenceHelper().getUserId();
    username = await SharedPreferenceHelper().getUserName();
    setState(() {});
  }

  List<String> getFormattedDates() {
    final now = DateTime.now();
    final formatter = DateFormat('EEE d');
    return List.generate(7, (index) {
      final date = now.add(Duration(days: index));
      return formatter.format(date);
    });
  }

  @override
  Widget build(BuildContext context) {
    final dates = getFormattedDates();
    final timeSlots = ["6:00 PM", "8:00 PM", "10:00 PM"];

    return Scaffold(
      backgroundColor: Color(0xff1e232c),
      // 2. LAYOUT FIX: Replaced Stack with Column to have a fixed bottom bar.
      body: Column(
        children: [
          // The main content is now scrollable
          Expanded(
            // 3. SCROLL FIX: Replaced Column with CustomScrollView for advanced scrolling.
            child: CustomScrollView(
              slivers: [
                // --- SLIVER APP BAR (The collapsing image header) ---
                SliverAppBar(
                  expandedHeight: MediaQuery.of(context).size.height / 2,
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  pinned: true,
                  stretch: true,
                  iconTheme: IconThemeData(color: Colors.white),
                  flexibleSpace: FlexibleSpaceBar(
                    stretchModes: [StretchMode.zoomBackground],
                    background: Hero(
                      // 4. HERO WIDGET: Matches the tag from home.dart for a smooth animation.
                      tag: widget.name,
                      child: Image.asset(
                        // 5. BUG FIX: Using widget.image instead of hardcoded value.
                        widget.image,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),

                // --- MOVIE DETAILS SECTION ---
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.name,
                          style: TextStyle(color: Colors.white, fontSize: 26.0, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 8),
                        Text(
                          widget.shortdetail,
                          style: TextStyle(color: Colors.white70, fontSize: 17.0, fontWeight: FontWeight.w500),
                        ),
                        SizedBox(height: 20.0),
                        Text(
                          widget.moviedetail,
                          style: TextStyle(color: Colors.white60, fontSize: 16.0, height: 1.5),
                        ),
                        SizedBox(height: 25.0),

                        // --- DATE SELECTOR ---
                        Text("Select Date:", style: TextStyle(color: Colors.white, fontSize: 18.0, fontWeight: FontWeight.bold)),
                        SizedBox(height: 15.0),
                        Container(
                          height: 60,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: dates.length,
                            itemBuilder: (context, index) {
                              bool isSelected = selectedDateIndex == index;
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedDateIndex = index;
                                    selectedDate = dates[index];
                                  });
                                },
                                child: AnimatedContainer(
                                  duration: Duration(milliseconds: 300),
                                  width: 100,
                                  margin: EdgeInsets.only(right: 15.0),
                                  decoration: BoxDecoration(
                                    color: isSelected ? Color(0xffeed51e) : Colors.black26,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Center(
                                    child: Text(
                                      dates[index],
                                      style: TextStyle(
                                        color: isSelected ? Colors.black : Colors.white,
                                        fontSize: 18.0,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        SizedBox(height: 25.0),

                        // --- TIME SLOT SELECTOR ---
                        Text("Select Time slot:", style: TextStyle(color: Colors.white, fontSize: 18.0, fontWeight: FontWeight.bold)),
                        SizedBox(height: 15.0),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          // 6. REFACTORED WIDGETS: Using the clean TimeSlotChip.
                          children: timeSlots.map((time) => TimeSlotChip(
                            time: time,
                            isSelected: selectedTimeSlot == time,
                            onTap: () {
                              setState(() {
                                selectedTimeSlot = time;
                              });
                            },
                          )).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // --- BOTTOM BOOKING BAR ---
          SafeArea(
            top: false,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
              decoration: BoxDecoration(
                  color: Colors.black,
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10, spreadRadius: 5)
                  ]
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // --- Quantity Selector ---
                  Container(
                    width: 120,
                    padding: EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                        border: Border.all(color: Colors.white38, width: 1.5),
                        borderRadius: BorderRadius.circular(30)
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        GestureDetector(
                            onTap: () {
                              if (quantity > 1) {
                                setState(() {
                                  quantity--;
                                  total = quantity * int.parse(widget.price);
                                });
                              }
                            },
                            child: Icon(Icons.remove, color: Colors.white)
                        ),
                        Text(quantity.toString(),
                            style: TextStyle(color: Color(0xffeed51e), fontSize: 22.0, fontWeight: FontWeight.bold)
                        ),
                        GestureDetector(
                            onTap: () {
                              setState(() {
                                quantity++;
                                total = quantity * int.parse(widget.price);
                              });
                            },
                            child: Icon(Icons.add, color: Colors.white)
                        ),
                      ],
                    ),
                  ),

                  // --- Book Now Button ---
                  ElevatedButton(
                    onPressed: () {
                      if (selectedTimeSlot != null && selectedDate != null) {
                        makePayment(total.toString());
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            backgroundColor: Colors.red,
                            content: Text("Please select a date and time slot first.", style: TextStyle(fontSize: 16.0))
                        ));
                      }
                    },
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xffeed51e),
                        padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))
                    ),
                    child: Column(
                      children: [
                        Text("\$${total.toString()}", style: TextStyle(color: Colors.black, fontSize: 16.0, fontWeight: FontWeight.w500)),
                        Text("Book Now", style: TextStyle(color: Colors.black, fontSize: 20.0, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  // Payment and booking functions remain the same
  Future<void> makePayment(String amount) async {
    // ... your makePayment code ...
  }
  displayPaymentSheet(String amount) async {
    // ... your displayPaymentSheet code ...
    // Small fix to use the simplified state:
    /*
    Map<String, dynamic>userMovieMap={
          "Date": selectedDate,
          "Movie": widget.name,
          "MovieImage": widget.image,
          "Time" : selectedTimeSlot,
          "Quantity" : quantity.toString(),
          "Total": total.toString(),
          "QrId" : uniqueid,
          "Name": username,
        };
    */
  }
  createPaymentIntent(String amount, String currency) async {
    // ... your createPaymentIntent code ...
  }
  calculateAmount(String amount) {
    // ... your calculateAmount code ...
  }
}


// 7. REUSABLE WIDGET: A clean, reusable chip for time slots.
class TimeSlotChip extends StatelessWidget {
  final String time;
  final bool isSelected;
  final VoidCallback onTap;

  const TimeSlotChip({
    Key? key,
    required this.time,
    required this.isSelected,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xffeed51e) : Colors.transparent,
          border: Border.all(
            color: isSelected ? Color(0xffeed51e) : Colors.white54,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          time,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white,
            fontSize: 18.0,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}