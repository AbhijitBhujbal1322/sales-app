import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:project_tracker/core/app_config.dart';
import 'package:project_tracker/screens/%20project/project_list_screen.dart';
import 'package:project_tracker/screens/Quotation/quotation_list_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/app_colors.dart';
import '../customer/customer_list_screen.dart';
import '../profile/profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {

  bool loading = false;
  List dashboardCards = [];
  List recentProjects = [];

  @override
  void initState() {
    super.initState();
    checkStoredData();
    apiDashboardData();
    apiRecentProjects();
  }
  Future<void> checkStoredData() async {
    final prefs = await SharedPreferences.getInstance();

    print("User ID: ${prefs.getInt("user_id")}");
    print("Dashboard Session ID: ${prefs.getString("session_id")}");
  }
  Future<void> apiDashboardData() async {

    setState(() {
      loading = true;
    });

    try {

      final response = await http.get(
        Uri.parse(
         AppConfig.dashboardApi
        ),
        headers: {
          "X-Requested-With": "XMLHttpRequest",
        },
      );
      print("Status Code: ${response.statusCode}");
      print("Response Body: ${response.body}");
      if (response.statusCode == 200) {

        final jsonData = jsonDecode(response.body);

        if (jsonData["success"] == true) {

          final data = jsonData["data"];

          dashboardCards = [

            {
              "title": "Projects",
              "value": data["total_projects"].toString(),
              "icon": Icons.work,
              "color": Colors.green,
            },

            {
              "title": "Active Quotes",
              "value": data["active_quotes"].toString(),
              "icon": Icons.description,
              "color": Colors.orange,
            },

            {
              "title": "Won Deals",
              "value": data["won_deals"].toString(),
              "icon": Icons.emoji_events,
              "color": Colors.blue,
            },

            {
              "title": "Revenue",
              "value": "₹${data["total_revenue"]}",
              "icon": Icons.currency_rupee,
              "color": Colors.red,
            },
          ];
        }
      }
    } catch (e) {

      debugPrint("Dashboard API Error: $e");
    }

    setState(() {
      loading = false;
    });
  }

  Future<void> apiRecentProjects() async {
    try {
      final response = await http.get(
        Uri.parse(AppConfig.getProjects),
        headers: {
          "Accept": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        if (jsonData["success"] == true) {
          List<Map<String, dynamic>> allProjects = [];

          final data = jsonData["data"];

          data.forEach((key, value) {
            if (value["projects"] != null) {
              allProjects.addAll(
                List<Map<String, dynamic>>.from(value["projects"]),
              );
            }
          });

          // TODO: Sort by created_date here if the API doesn't already return them sorted.

          setState(() {
            recentProjects = allProjects.take(5).toList();
          });
        }
      }
    } catch (e) {
      debugPrint("Recent Projects Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background(context),
      bottomNavigationBar: Container(
        height: 80,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.card(context),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            bottomItem(
              Icons.home,
              "Dashboard",
              true,
            ),
            bottomItem(
              Icons.people,
              "Customers",
              false,
                  () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CustomerListScreen(),
                  ),
                );
              },
            ),
            bottomItem(
              Icons.work_outline,
              "Projects",
              false,
                  () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ProjectListScreen(),
                  ),
                );
              },
            ),
            bottomItem(
              Icons.person_outline,
              "Quotations",
              false,
                  () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const QuotationListScreen(),
                  ),
                );
              },
            ),
            bottomItem(
              Icons.person_outline,
              "Profile",
              false,
                  () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ProfileScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: loading
            ? const Center(
          child: CircularProgressIndicator(),
        )
            : SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppColors.card(context),
                      borderRadius:
                      BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.menu,
                      color: AppColors.text(context),
                    ),
                  ),
                  Text(
                    "Dashboard",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text(context),
                    ),
                  ),
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppColors.card(context),
                      borderRadius:
                      BorderRadius.circular(16),
                    ),
                    child: Stack(
                      children: [
                        Center(
                          child: Icon(
                            Icons.notifications_none,
                            color: AppColors.text(context),
                          ),
                        ),
                        Positioned(
                          right: 14,
                          top: 14,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Overview",
                    style: TextStyle(
                      color: AppColors.text(context),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.card(context),
                      borderRadius:
                      BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Text(
                          "This Month",
                          style: TextStyle(
                            color:
                            AppColors.subText(context),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          Icons.keyboard_arrow_down,
                          color:
                          AppColors.subText(context),
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              GridView.builder(
                shrinkWrap: true,
                physics:
                const NeverScrollableScrollPhysics(),
                itemCount: dashboardCards.length,
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 15,
                  crossAxisSpacing: 15,
                  childAspectRatio: 0.8,
                ),
                itemBuilder: (context, index) {
                  final item = dashboardCards[index];
                  return Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.card(context),
                      borderRadius:
                      BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color:
                          Colors.black.withOpacity(.03),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item["title"] ?? "",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.subText(context),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color:
                                item["color"]
                                    .withOpacity(.15),
                              ),
                              child: Icon(
                                item["icon"],
                                color: item["color"],
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              item["value"],
                              style: TextStyle(
                                color:
                                AppColors.text(
                                    context),
                                fontSize: 16,
                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 4),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 30),
              Row(

                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,

                children: [

                  Text(
                    "My Recent Projects",
                    style: TextStyle(
                      color: AppColors.text(context),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "View All",
                    style: TextStyle(
                      color: Colors.blue.shade400,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              ListView.builder(
                shrinkWrap: true,
                physics:
                const NeverScrollableScrollPhysics(),

                itemCount: recentProjects.length,

                itemBuilder: (context, index) {

                  final item = recentProjects[index];

                  return Container(

                    margin:
                    const EdgeInsets.only(bottom: 15),

                    padding: const EdgeInsets.all(16),

                    decoration: BoxDecoration(

                      color: AppColors.card(context),

                      borderRadius:
                      BorderRadius.circular(20),

                      boxShadow: [

                        BoxShadow(
                          color:
                          Colors.black.withOpacity(.03),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),

                    child: Row(

                      children: [

                        Container(

                          width: 55,
                          height: 55,

                          decoration: BoxDecoration(

                            borderRadius:
                            BorderRadius.circular(16),

                            color:
                            Colors.deepPurple
                                .withOpacity(.1),
                          ),

                          child: const Icon(
                            Icons.apartment,
                            color: Colors.deepPurple,
                          ),
                        ),

                        const SizedBox(width: 15),

                        Expanded(

                          child: Column(

                            crossAxisAlignment:
                            CrossAxisAlignment.start,

                            children: [

                              Text(
                                item["name"] ?? "",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.subText(context),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),

                              const SizedBox(height: 6),
                              Text(
                                item["customer"]?["name"] ?? "No Customer",
                                style: TextStyle(
                                  color:
                                  AppColors.subText(
                                      context),
                                ),
                              ),
                            ],
                          ),
                        ),

                        Container(

                          padding:
                          const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),

                          decoration: BoxDecoration(
                            color:
                            Colors.orange
                                .withOpacity(.12),

                            borderRadius:
                            BorderRadius.circular(20),
                          ),

                          child: Text(
                            item["status"] ?? "",
                            style: const TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget bottomItem(
      IconData icon,
      String title,
      bool active, [
        VoidCallback? onTap,
      ]) {

    return GestureDetector(

      onTap: onTap,

      child: Column(

        mainAxisAlignment:
        MainAxisAlignment.center,

        children: [

          Icon(

            icon,

            color: active
                ? AppColors.secondary(context)
                : AppColors.subText(context),
          ),

          const SizedBox(height: 4),

          Text(

            title,

            style: TextStyle(

              fontSize: 12,

              fontWeight:
              active
                  ? FontWeight.bold
                  : FontWeight.normal,

              color: active
                  ? AppColors.secondary(context)
                  : AppColors.subText(context),
            ),
          ),
        ],
      ),
    );
  }
}