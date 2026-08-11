import 'package:flutter/material.dart';

class EditTaskScreen extends StatefulWidget {

  final String title;
  final String description;

  const EditTaskScreen({
    super.key,
    required this.title,
    required this.description,
  });


  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();

}


class _EditTaskScreenState extends State<EditTaskScreen> {

  late TextEditingController titleController;
  late TextEditingController descriptionController;


  @override
  void initState() {
    super.initState();

    titleController =
        TextEditingController(text: widget.title);

    descriptionController =
        TextEditingController(text: widget.description);
  }


  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Edit Task"),
      ),


      body: Padding(

        padding: const EdgeInsets.all(20.0),

        child: Column(

          children: [

            TextField(

              controller: titleController,

              decoration: InputDecoration(

                labelText: "Task Title",

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),

              ),

            ),


            const SizedBox(height: 20),


            TextField(

              controller: descriptionController,

              maxLines: 4,

              decoration: InputDecoration(

                labelText: "Task Description",

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),

              ),

            ),


            const SizedBox(height: 30),


            SizedBox(

              width: double.infinity,

              height: 50,


              child: ElevatedButton(

                onPressed: () {

                  Navigator.pop(

                    context,

                    {

                      "title": titleController.text,

                      "description":
                      descriptionController.text,

                    },

                  );

                },


                child: const Text(
                  "Update Task",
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