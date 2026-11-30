import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:project_tracker/core/app_config.dart';
import 'package:project_tracker/screens/%20project/project_type_screen.dart';
import '../../model/project_model.dart';
import 'project_details_screen.dart';

class ProjectListScreen extends StatefulWidget {
  const ProjectListScreen({super.key});

  @override
  State<ProjectListScreen> createState() =>
      _ProjectListScreenState();
}

class _ProjectListScreenState
    extends State<ProjectListScreen> {

  bool isLoading = true;

  List<ProjectModel> projects = [];

  @override
  @override
  void initState() {
    super.initState();
    loadProjects();
  }

  Future<void> loadProjects() async {

    final data = await getProjects();

    setState(() {
      projects = data;
      isLoading = false;
    });
  }

  static Future<List<ProjectModel>> getProjects() async {

    final response = await http.get(
      Uri.parse(
        AppConfig.getProjects
      ),
      headers: {
        "Accept": "application/json",
      },
    );
    print("Status Code: ${response.statusCode}");
    print("Response Body: ${response.body}");
    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);

      final Map<String, dynamic> data = jsonData["data"];

      List<ProjectModel> projects = [];

      data.forEach((key, value) {
        if (value["projects"] != null) {
          projects.addAll(
            (value["projects"] as List)
                .map((e) => ProjectModel.fromJson(e))
                .toList(),
          );
        }
      });

      return projects;
    }

    return [];
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xffF5F6FA),

      appBar: AppBar(
        title: const Text("Projects"),
      ),

      floatingActionButton:
      FloatingActionButton(

        backgroundColor:
        Colors.deepPurple,

        onPressed: () async {

          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const ProjectTypeScreen(),
            ),
          );

          print("Returned Result = $result");

          if (result == true) {

            setState(() {
              isLoading = true;
            });

            await loadProjects();

            print("Projects Refreshed");
          }
        },

        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),

      body: isLoading

          ? const Center(
        child: CircularProgressIndicator(),
      )

          : ListView.builder(

        padding: const EdgeInsets.all(16),

        itemCount: projects.length,

        itemBuilder: (context, index) {

          final project = projects[index];

          return GestureDetector(

            onTap: () {

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      ProjectDetailsScreen(
                        project: project,
                      ),
                ),
              );
            },

            child: Container(

              margin:
              const EdgeInsets.only(
                bottom: 20,
              ),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                BorderRadius.circular(24),
              ),

              child: Column(
                children: [
                  ClipRRect(
                    borderRadius:
                    const BorderRadius.only(
                      topLeft:
                      Radius.circular(24),
                      topRight:
                      Radius.circular(24),
                    ),
                    // child: Image.network(
                    //   project.image,
                    //   height: 190,
                    //   width: double.infinity,
                    //   fit: BoxFit.cover,
                    // ),
                  ),
                  Padding(
                    padding:
                    const EdgeInsets.all(18),

                    child: Column(

                      crossAxisAlignment:
                      CrossAxisAlignment.start,

                      children: [

                        Row(

                          children: [

                            Expanded(

                              child: Text(
                                project.name,
                                style:
                                const TextStyle(
                                  fontSize: 20,
                                  fontWeight:
                                  FontWeight
                                      .bold,
                                ),
                              ),
                            ),

                            Container(

                              padding:
                              const EdgeInsets
                                  .symmetric(
                                horizontal:
                                14,
                                vertical: 7,
                              ),

                              decoration:
                              BoxDecoration(
                                color:
                                Colors
                                    .deepPurple
                                    .withOpacity(
                                  0.1,
                                ),

                                borderRadius:
                                BorderRadius
                                    .circular(
                                  20,
                                ),
                              ),

                              child: Text(
                                project.status,
                                style:
                                const TextStyle(
                                  color: Colors
                                      .deepPurple,
                                  fontWeight:
                                  FontWeight
                                      .bold,
                                ),
                              ),
                            )
                          ],
                        ),

                        const SizedBox(height: 8),

                        Text(
                          project.customer,
                          style: const TextStyle(
                            color: Colors.grey,
                          ),
                        ),

                        const SizedBox(height: 20),

                        LinearProgressIndicator(
                          value: project.progress,
                          minHeight: 10,
                          borderRadius:
                          BorderRadius.circular(
                            20,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Align(
                          alignment:
                          Alignment.centerRight,

                          child: Text(
                            "${(project.progress * 100).toInt()}%",
                            style:
                            const TextStyle(
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),
                        )
                      ],
                    ),
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}