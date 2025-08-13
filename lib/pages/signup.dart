import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:movieapp/pages/bottomnav.dart';
import 'package:movieapp/pages/login.dart';
import 'package:movieapp/services/database.dart';
import 'package:random_string/random_string.dart';
import 'package:movieapp/services/shared_pref.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {

  String email="", password="", name="", confirmPassword="";
  TextEditingController mailcontroller = new TextEditingController();
  TextEditingController passwordcontroller = new TextEditingController();
  TextEditingController namecontroller = new TextEditingController();


  registration() async{
    if(password!="" && namecontroller.text != "" && mailcontroller.text != ""){
      try{
        UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: password);

        String id= randomAlphaNumeric(10);

        Map<String,dynamic>userInfoMap={
          "Name": namecontroller.text,
          "Email" : mailcontroller.text,
        "username": mailcontroller.text.replaceAll("@gmail.com", ""),
          "Id" : id,
        "Image": "https://www.google.com/url?sa=i&url=https%3A%2F%2Fpixabay.com%2Fimages%2Fsearch%2Fuser%2520icon%2F&psig=AOvVaw3zLGYsxz1qObgTUSWkJcqr&ust=1749836984930000&source=images&cd=vfe&opi=89978449&ved=0CBEQjRxqFwoTCLC5lfC47I0DFQAAAAAdAAAAABAE",

        };

        await DatabaseMethods().addUserDetails(userInfoMap, id);
        await SharedPreferenceHelper().saveUserDisplayName(namecontroller.text);
        await SharedPreferenceHelper().saveUserEmail(namecontroller.text);
        await SharedPreferenceHelper().saveUserId(namecontroller.text);
        await SharedPreferenceHelper().saveUserImage("https://www.google.com/url?sa=i&url=https%3A%2F%2Fpixabay.com%2Fimages%2Fsearch%2Fuser%2520icon%2F&psig=AOvVaw3zLGYsxz1qObgTUSWkJcqr&ust=1749836984930000&source=images&cd=vfe&opi=89978449&ved=0CBEQjRxqFwoTCLC5lfC47I0DFQAAAAAdAAAAABAE");

        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            backgroundColor: Colors.green,
            content: Text("Registered Successfully",
        style: TextStyle( fontSize: 20.0),)));
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=> Bottomnav()));
      } on FirebaseAuthException catch(e) {
        if (e.code == 'weak-password') {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              backgroundColor: Colors.orangeAccent,
              content: Text("Password Provided is too weak",
                style: TextStyle(color: Colors.white, fontSize: 20.0),)));
        } else if (e.code == 'email-already-in-use') {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              backgroundColor: Colors.orangeAccent,
              content: Text("Account Already Exists",
                style: TextStyle(fontSize: 18.0),)));
        }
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

                Text("Sign Up", style: TextStyle(color: Colors.white, fontSize: 45.0, fontWeight: FontWeight.bold),),
                SizedBox(height: 50.0,),

                Text("Name", style: TextStyle(color: Color.fromARGB(157, 255, 255, 255), fontSize: 20.0, fontWeight: FontWeight.w500),),
                TextFormField(
                  controller: namecontroller,
                  decoration: InputDecoration(hintText: "Enter Name", hintStyle: TextStyle(color: Color.fromARGB(200, 255, 255, 255),),
                      suffixIcon: Icon(Icons.person, color: Colors.white,) ),
                  style: TextStyle(color: Colors.white),
                  cursorColor: Colors.white,
                ),
                SizedBox(height: 30.0,),
                Text("Email", style: TextStyle(color: Color.fromARGB(157, 255, 255, 255), fontSize: 20.0, fontWeight: FontWeight.w500),),
                TextFormField(
                  controller: mailcontroller,
                  decoration: InputDecoration(hintText: "Enter Email", hintStyle: TextStyle(color: Color.fromARGB(200, 255, 255, 255),),
                      suffixIcon: Icon(Icons.email, color: Colors.white,) ),
                  style: TextStyle(color: Colors.white),
                  cursorColor: Colors.white,
                ),
                SizedBox(height: 30.0,),
                Text("Password", style: TextStyle(color: Color.fromARGB(157, 255, 255, 255), fontSize: 20.0, fontWeight: FontWeight.w500),),
                TextFormField(
                  controller: passwordcontroller,
                  obscureText: true,
                  decoration: InputDecoration(hintText: "Enter Password", hintStyle: TextStyle(color: Color.fromARGB(200, 255, 255, 255),),
                      suffixIcon: Icon(Icons.password, color: Colors.white,) ),
                  style: TextStyle(color: Colors.white),
                  cursorColor: Colors.white,
                ),


                SizedBox(height: 40.0,),

                Row(    //for the signup button
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () {
                        if(namecontroller.text!="" && mailcontroller.text!="" && passwordcontroller.text!="" ){
                          setState(() {
                            email= mailcontroller.text;
                            name= namecontroller.text;
                            password=passwordcontroller.text;
                          });
                          registration();
                        }
                        },
                      child: Container(
                        width: 170,
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
                        child: Center(
                          child: Text(
                            "Sign Up", style: TextStyle(color: Colors.black, fontSize: 25.0, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 20.0,),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Already have an account ? ", style: TextStyle(color: Color.fromARGB(157, 255, 255, 255), fontSize: 20.0, fontWeight: FontWeight.w500),),
                    GestureDetector(
                        onTap:() {
                          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LogIn()));
                        },
                        child: Text("Login", style: TextStyle(color: Colors.white, fontSize: 20.0, fontWeight: FontWeight.bold),),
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
