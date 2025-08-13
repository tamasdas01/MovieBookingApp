import 'package:flutter/material.dart';

class VerifyQr extends StatefulWidget {
  const VerifyQr({super.key});

  @override
  State<VerifyQr> createState() => _VerifyQrState();
}

class _VerifyQrState extends State<VerifyQr> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        margin: EdgeInsets.only(top: 90.0),
        child: Column(
        children: [
          Center(
              child: Image.asset("images/verifyqr.png", height: 400, width: 400, fit: BoxFit.cover,)),
          SizedBox(height: 70,),
          Material(
            elevation: 5.0,
            borderRadius: BorderRadius.circular(15),
            child: Container(
              width: 250,
              height: 80,
              decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(15)),
              child:
              Center(child: Text("Scan QR Code", style: TextStyle( color: Colors.white, fontSize: 24.0, fontWeight: FontWeight.bold) ,)),
            ),
          )
        ],
      ),),
    );
  }
}
