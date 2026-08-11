import 'package:flutter/material.dart';

import 'home_screen.dart';

class SearchScreen extends StatefulWidget {
  final List<Map<String, String>> tasks;

  const SearchScreen({super.key, required this.tasks});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String searchText = "";

  @override
  Widget build(BuildContext context) {
    final searchResults = widget.tasks.where((task) {
      return (task["title"] ?? "").toLowerCase().contains(
        searchText.toLowerCase(),
      );
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Search Tasks"),

        // ================= HOME ARROW =================
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),

          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const HomeScreen()),
            );
          },
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            TextField(
              autofocus: true,

              decoration: InputDecoration(
                hintText: "Search task...",

                prefixIcon: const Icon(Icons.search),

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),

                filled: true,
                fillColor: Colors.grey.shade100,
              ),

              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
            ),

            const SizedBox(height: 20),

            Expanded(
              child: searchText.isEmpty
                  ? const Center(
                      child: Text(
                        "Search for a task",
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                    )
                  : searchResults.isEmpty
                  ? const Center(
                      child: Text(
                        "No task found",
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: searchResults.length,

                      itemBuilder: (context, index) {
                        final task = searchResults[index];

                        return Card(
                          elevation: 4,

                          margin: const EdgeInsets.only(bottom: 12),

                          child: ListTile(
                            leading: Checkbox(
                              value: task["done"] == "true",
                              onChanged: null,
                            ),

                            title: Text(
                              task["title"] ?? "",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),

                            subtitle: Text(task["description"] ?? ""),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
