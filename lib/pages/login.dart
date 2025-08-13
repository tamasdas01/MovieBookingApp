import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:movieapp/pages/bottomnav.dart';
import 'package:movieapp/pages/home.dart';
import 'package:movieapp/pages/signup.dart';
import 'package:movieapp/services/database.dart';
import 'package:movieapp/services/shared_pref.dart';

class LogIn extends StatefulWidget {
  const LogIn({super.key});

  @override
  State<LogIn> createState() => _LogInState();
}

class _LogInState extends State<LogIn> {
  String email= "", password = "", myname= "", myid="", myimage= "";
  TextEditingController passwordcontroller= new TextEditingController();
  TextEditingController mailcontroller= new TextEditingController();

  userLogin() async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: email!, password: password!);
      QuerySnapshot querySnapshot = await DatabaseMethods().getUserbyemail(email);
      myname="${querySnapshot.docs[0]["Name"]}";
      myid="${querySnapshot.docs[0]["Id"]}";
      myimage="${querySnapshot.docs[0]["Image"]}";

      await SharedPreferenceHelper().saveUserImage(myimage);
      await SharedPreferenceHelper().saveUserId(myid);
      await SharedPreferenceHelper().saveUserEmail(email);
      await SharedPreferenceHelper().saveUserDisplayName(myname);
      Navigator.push(context, MaterialPageRoute(builder: (context) => Bottomnav() ));

    } on FirebaseAuthException catch(e) {
      if (e.code == 'user-not-found') {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            backgroundColor: Colors.orangeAccent,
            content: Text("No user found for that email",
              style: TextStyle(color: Colors.white, fontSize: 20.0),)));
      } else if (e.code == 'wrong-password') {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            backgroundColor: Colors.white,
            content: Text("wrong password provided by user",
              style: TextStyle(fontSize: 18.0,  color: Colors.black),)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xff14141d),
      body: Container(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        Image.asset("images/login.jpg"),
        Padding(
          padding: const EdgeInsets.only(left: 30.0, right: 30.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Welcome to SnapMovies!", style: TextStyle(color: Color.fromARGB(157, 255, 255, 255), fontSize: 31.0, fontWeight: FontWeight.w500),),
              Text("Login", style: TextStyle(color: Colors.white, fontSize: 44.0, fontWeight: FontWeight.bold),),
              SizedBox(height: 80.0,),
              Text("Email", style: TextStyle(color: Color.fromARGB(157, 255, 255, 255), fontSize: 20.0, fontWeight: FontWeight.w500),),
              TextField(
                controller: mailcontroller,
                decoration: InputDecoration(hintText: "Enter Email", hintStyle: TextStyle(color: Color.fromARGB(200, 255, 255, 255),), 
                    suffixIcon: Icon(Icons.email, color: Colors.white,) ),
                style: TextStyle(color: Colors.white),
                cursorColor: Colors.white,
              ),
              SizedBox(height: 40.0,),
              Text("Password", style: TextStyle(color: Color.fromARGB(157, 255, 255, 255), fontSize: 20.0, fontWeight: FontWeight.w500),),
              TextField(
                controller: passwordcontroller,
                obscureText: true,
                decoration: InputDecoration(hintText: "Enter Password", hintStyle: TextStyle(color: Color.fromARGB(200, 255, 255, 255),),
                    suffixIcon: Icon(Icons.password, color: Colors.white,) ),
                style: TextStyle(color: Colors.white),
                cursorColor: Colors.white,
              ),

              SizedBox(height: 20.0,),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                Text("Forgot Password?", style: TextStyle(color: Color.fromARGB(157, 255, 255, 255), fontSize: 18.0, fontWeight: FontWeight.w500),),
                ],),

              SizedBox(height: 60.0,),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap:() {
                      Navigator.push(context, MaterialPageRoute(builder: (context)=> SignUp()));
                    },
                    child: Container(
                      width: 170,
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30)),
                      child: Center(
                        child: Text(
                          "Sign Up", style: TextStyle(color: Colors.black, fontSize: 25.0, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap:() {
                      if(mailcontroller.text!="" && passwordcontroller.text!="") {
                        setState(() {
                          email=mailcontroller.text;
                          password=passwordcontroller.text;
                        });
                      }
                      userLogin();
                    },
                    child: Container(
                      width: 170,
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30)),
                      child: Center(
                        child: Text(
                          "Login", style: TextStyle(color: Colors.black, fontSize: 25.0, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),


                ],
              )



               ],
          ),
        )

      ],),),
    );
  }
}
