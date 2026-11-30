import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:project_tracker/core/app_config.dart';
import 'package:project_tracker/widgets/project/custom_project_wizard_screen.dart';
import 'package:project_tracker/widgets/project/smart_villa_wizard_screen.dart';

import '../../widgets/project/smart_apartment_wizard_screen.dart';
import '../../widgets/project/smart_campus_wizard_screen.dart';
import '../../widgets/project/smart_lock_wizard_screen.dart';

class ProjectTypeScreen extends StatefulWidget {
    const ProjectTypeScreen({super.key});

  @override
  State<ProjectTypeScreen> createState()=>_ProjectTypeScreenState();

}

class _ProjectTypeScreenState extends State<ProjectTypeScreen> {
    List<dynamic> projectTypes=[];
    bool isLoading=true;
    int? selectProjectTypeId;


    @override
    void initState(){
      super.initState();
      fetchProjectTypes();
    }

    Future<void> fetchProjectTypes() async {
      try {
        final response=await http.get
          (Uri.parse(AppConfig.projectType),
          headers:{
            'Accept':'application/json',
            'X-Requested-With':'XMLHttpRequested'
          },
        );
        if(response.statusCode==200){
          final jsonData=jsonDecode(response.body);
          setState(() {
            projectTypes = jsonData['data'];
            isLoading = false;
          });
          debugPrint("Project Types :$projectTypes");
        }else{
          setState(() {
            isLoading=false;
          });
        }
      }catch(e){
        debugPrint("Error :$e");
        setState(() {
          isLoading=false;
        });
      }
    }
    IconData getprojectIcon(String name){
      switch (name.toLowerCase()){
        case 'smart apartment':
          return Icons.apartment;
        case 'smart villa':
          return Icons.home;
        case 'smart campus':
          return Icons.school;
        case 'smart lock / home':
          return Icons.lock;
        case 'custom  project':
          return Icons.settings;
        default:
          return Icons.folder;
      }
    }

    @override
    Widget build(BuildContext context) {

      return Scaffold(
         appBar:  AppBar(
            title:  const Text("Project Type"),
         ),
        body: isLoading
            ?const Center(
              child: CircularProgressIndicator(),
            )
            :Padding(
              padding: const EdgeInsetsGeometry.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Select project Type",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                      child: GridView.builder(
                          itemCount: projectTypes.length,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            childAspectRatio: 1.2,
                          ),
                          itemBuilder: (context,index){
                            final item=projectTypes[index];
                            final bool isSelected=selectProjectTypeId==item['id'];
                            return GestureDetector(
                              onTap: (){
                                setState(() {
                                  selectProjectTypeId = item['id'];
                                });
                              },
                              child: Container(
                                padding:  const EdgeInsetsGeometry.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isSelected
                                        ?Colors.green
                                        :Colors.grey.shade300,
                                    width: isSelected?2:1,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment:MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      getprojectIcon(item['name']),
                                      size: 45,
                                      color: Colors.green,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      item['name'],
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                      ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: selectProjectTypeId == null
                          ? null
                          : () async {

                        final selectedProject = projectTypes.firstWhere(
                              (e) => e['id'] == selectProjectTypeId,
                        );
                        print(
                          "Selected Project Name = '${selectedProject['name']}'",
                        );
                        if (selectedProject['name']
                            .toString()
                            .toLowerCase() ==
                            'smart apartment') {

                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SmartApartmentWizardScreen(
                                projectTypeId: selectProjectTypeId!,
                              ),
                            ),
                          );

                          if (result == true) {
                            Navigator.pop(context, true); // Back to ProjectListScreen
                          }

                        } else if (selectedProject['name']
                            .toString()
                            .toLowerCase() ==
                            'smart campus') {

                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SmartCampusWizardScreen(
                                projectTypeId: selectProjectTypeId!,
                              ),
                            ),
                          );

                          if (result == true) {
                            Navigator.pop(context, true); // Back to ProjectListScreen
                          }

                        } else if (selectedProject['name']
                            .toString()
                            .toLowerCase() ==
                            'smart lock / home'){
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SmartLockWizardScreen(
                                projectTypeId: selectProjectTypeId!,
                              ),
                            ),
                          );

                          if (result == true) {
                            Navigator.pop(context, true); // Back to ProjectListScreen
                          }
                        }else if (selectedProject['name']
                            .toString()
                            .toLowerCase() ==
                            'smart villa'){
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SmartVillaWizardScreen(
                                projectTypeId: selectProjectTypeId!,
                              ),
                            ),
                          );

                          if (result == true) {
                            Navigator.pop(context, true); // Back to ProjectListScreen
                          }
                        }else if (selectedProject['name']
                            .toString()
                            .trim()
                            .toLowerCase() ==
                            'custom project') {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CustomProjectWizardScreen(
                                projectTypeId: selectProjectTypeId!,
                              ),
                            ),
                          );

                          if (result == true) {
                            Navigator.pop(context, true); // Back to ProjectListScreen
                          }
                        }
                      },

                      child: const Text("Next"),
                    ),
                  )
                ],
              ),
            )
            ,
      );
    }
}