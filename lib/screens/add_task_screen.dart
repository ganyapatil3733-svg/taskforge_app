import 'package:flutter/material.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}


class _AddTaskScreenState extends State<AddTaskScreen> {

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  String selectedPriority = "Medium";
  String selectedDate = "Select Date";
  String selectedTime = "Select Time";
  String selectedCategory = "Study";


  Future<void> pickDate() async {

    DateTime? date = await showDatePicker(

      context: context,

      initialDate: DateTime.now(),

      firstDate: DateTime(2025),

      lastDate: DateTime(2030),

    );


    if (date != null) {

      setState(() {

        selectedDate =
        "${date.day}/${date.month}/${date.year}";

      });

    }

  }
  Future<void> pickTime() async {

    TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time != null) {

      setState(() {

        selectedTime = time.format(context);

      });

    }

  }



  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: const Text("Add Task"),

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



            const SizedBox(height: 20),



            DropdownButtonFormField<String>(

              value: selectedPriority,


              decoration: InputDecoration(

                labelText: "Priority",

                border: OutlineInputBorder(

                  borderRadius: BorderRadius.circular(10),

                ),

              ),



              items: const [

                DropdownMenuItem(

                  value: "High",

                  child: Text("High"),

                ),


                DropdownMenuItem(

                  value: "Medium",

                  child: Text("Medium"),

                ),


                DropdownMenuItem(

                  value: "Low",

                  child: Text("Low"),

                ),

              ],



              onChanged: (value) {

                setState(() {

                  selectedPriority = value!;

                });

              },

            ),
            const SizedBox(height: 20),

            DropdownButtonFormField<String>(
              value: selectedCategory,

              decoration: InputDecoration(
                labelText: "Category",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              items: const [
                DropdownMenuItem(
                  value: "Study",
                  child: Text("📚 Study"),
                ),

                DropdownMenuItem(
                  value: "Work",
                  child: Text("💼 Work"),
                ),

                DropdownMenuItem(
                  value: "Personal",
                  child: Text("🏠 Personal"),
                ),

                DropdownMenuItem(
                  value: "Shopping",
                  child: Text("🛒 Shopping"),
                ),
              ],

              onChanged: (value) {
                setState(() {
                  selectedCategory = value!;
                });
              },
            ),



            const SizedBox(height: 20),



            SizedBox(

              width: double.infinity,


              child: OutlinedButton.icon(

                onPressed: pickDate,


                icon: const Icon(Icons.calendar_today),


                label: Text(selectedDate),

              ),

            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,

              child: OutlinedButton.icon(
                onPressed: pickTime,
                icon: const Icon(Icons.access_time),
                label: Text(selectedTime),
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

                      "done": "false",

                      "priority": selectedPriority,

                      "category": selectedCategory,

                      "date": selectedDate,

                      "time": selectedTime,

                    },

                  );


                },



                child: const Text(

                  "Save Task",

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