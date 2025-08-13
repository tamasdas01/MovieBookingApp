import 'package:flutter/material.dart';
import 'package:movieapp/services/auth.dart';
import 'package:movieapp/services/shared_pref.dart';
import 'package:movieapp/pages/login.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  String? profile, name, email, image, id;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    id = await SharedPreferenceHelper().getUserId();
    profile = await SharedPreferenceHelper().getUserProfile();
    name = await SharedPreferenceHelper().getUserName();
    email = await SharedPreferenceHelper().getUserEmail();
    image = await SharedPreferenceHelper().getUserImage();

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        child: Column(
          children: [
            // --- HEADER SECTION ---
            _buildHeader(),
            SizedBox(height: 70.0),

            // --- MENU SECTION ---
            Container(
              margin: EdgeInsets.symmetric(horizontal: 20.0),
              padding: EdgeInsets.symmetric(vertical: 10, horizontal: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    spreadRadius: 1,
                    blurRadius: 10,
                  )
                ],
              ),
              child: Column(
                children: [
                  ProfileMenuTile(
                    icon: Icons.person_outline,
                    title: "Edit Profile",
                    onTap: () {},
                  ),
                  ProfileMenuTile(
                    icon: Icons.settings_outlined,
                    title: "Settings",
                    onTap: () {},
                  ),
                  ProfileMenuTile(
                    icon: Icons.description_outlined,
                    title: "Terms & Conditions",
                    onTap: () {},
                  ),
                  Divider(),
                  ProfileMenuTile(
                    icon: Icons.delete_outline,
                    title: "Delete Account",
                    color: Colors.red,
                    onTap: () => _showConfirmationDialog(
                        "Delete Account",
                        "This action is permanent and cannot be undone.",
                        _deleteUser),
                  ),
                  ProfileMenuTile(
                    icon: Icons.logout,
                    title: "LogOut",
                    color: Colors.red,
                    onTap: () => _showConfirmationDialog(
                        "Log Out",
                        "Are you sure you want to log out?",
                        _signOut),
                  ),
                ],
              ),
            ),
            SizedBox(height: 30.0),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: (MediaQuery.of(context).size.height / 5) + 80,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            height: MediaQuery.of(context).size.height / 5,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.elliptical(MediaQuery.of(context).size.width, 105.0),
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).size.height / 5 - 60,
            child: Column(
              children: [
                Material(
                  elevation: 8.0,
                  shape: CircleBorder(),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(60),
                    child: Image.asset(
                      image ?? "images/boy.jpg",
                      height: 120,
                      width: 120,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  name ?? 'Your Name',
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 22.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  email ?? 'your.email@example.com',
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 16.0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showConfirmationDialog(
      String title, String content, VoidCallback onConfirm) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(
              child: ListBody(children: <Widget>[Text(content)])),
          actions: <Widget>[
            TextButton(
                child: Text('Cancel'),
                onPressed: () => Navigator.of(context).pop()),
            TextButton(
                child: Text('Confirm'),
                onPressed: () {
                  Navigator.of(context).pop();
                  onConfirm();
                }),
          ],
        );
      },
    );
  }

  void _signOut() {
    AuthMethods().SignOut().then((_) {
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => LogIn()),
              (route) => false,
        );
      }
    });
  }

  void _deleteUser() {
    AuthMethods().deleteuser().then((_) {
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => LogIn()),
              (route) => false,
        );
      }
    });
  }
}


class ProfileMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color color;

  const ProfileMenuTile({
    Key? key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.color = Colors.black87,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: color, size: 24),
      title: Text(
        title,
        style: TextStyle(
          color: color,
          fontSize: 18.0,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing:
      Icon(Icons.arrow_forward_ios_rounded, color: color, size: 18),
    );
  }
}