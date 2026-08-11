import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EditProfileScreen extends StatefulWidget {

  final String name;
  final String email;

  const EditProfileScreen({
    super.key,
    required this.name,
    required this.email,
  });


  @override
  State<EditProfileScreen> createState() =>
      _EditProfileScreenState();

}


class _EditProfileScreenState extends State<EditProfileScreen> {


  late TextEditingController nameController;
  late TextEditingController emailController;


  @override
  void initState() {

    super.initState();

    nameController =
        TextEditingController(text: widget.name);

    emailController =
        TextEditingController(text: widget.email);

  }



  Future<void> updateProfile() async {

    final prefs =
    await SharedPreferences.getInstance();


    await prefs.setString(
      "name",
      nameController.text,
    );


    await prefs.setString(
      "email",
      emailController.text,
    );


    Navigator.pop(context);

  }



  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Edit Profile"),
        centerTitle: true,
      ),


      body: Padding(

        padding: const EdgeInsets.all(20),

        child: Column(

          children: [


            TextField(

              controller: nameController,

              decoration: InputDecoration(

                labelText: "Full Name",

                prefixIcon:
                const Icon(Icons.person),

                border: OutlineInputBorder(

                  borderRadius:
                  BorderRadius.circular(12),

                ),

              ),

            ),



            const SizedBox(height: 20),



            TextField(

              controller: emailController,

              keyboardType:
              TextInputType.emailAddress,

              decoration: InputDecoration(

                labelText: "Email",

                prefixIcon:
                const Icon(Icons.email),

                border: OutlineInputBorder(

                  borderRadius:
                  BorderRadius.circular(12),

                ),

              ),

            ),



            const SizedBox(height: 30),



            SizedBox(

              width: double.infinity,

              height: 50,

              child: ElevatedButton(

                onPressed: updateProfile,

                child: const Text(

                  "Save Changes",

                  style: TextStyle(
                    fontSize: 18,
                  ),

                ),

              ),

            ),


          ],

        ),

      ),

    );

  }

}