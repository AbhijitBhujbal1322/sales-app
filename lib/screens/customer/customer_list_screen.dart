import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:project_tracker/core/app_config.dart';

import '../../utils/app_colors.dart';
import 'add_customer_screen.dart';
import 'customer_detail_screen.dart';

class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({super.key});

  @override
  State<CustomerListScreen> createState() =>
      _CustomerListScreenState();
}

class _CustomerListScreenState
    extends State<CustomerListScreen> {

  bool loading = false;
  String selectedFilter = "All";

  List<Map<String, dynamic>> customers = [];
  List<Map<String, dynamic>> filteredCustomers = [];
  @override
  void initState() {
    super.initState();
    apiCustomers();
  }
  Future<void> apiCustomers() async {
    if (mounted) {
      setState(() {
        loading = true;
      });
    }

    try {
      final response = await http.get(
          Uri.parse(AppConfig.getCustomers)
      );
      print("Customer detail list :${response.body}");
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        print(responseData);
        if (responseData["success"] == true) {
          final List<dynamic> customerList = responseData["data"]["customers"] ?? [];

          List<Map<String, dynamic>> tempList =
          customerList.map((e) => Map<String, dynamic>.from(e)).toList();
          // sort latest first
          tempList.sort((a, b) {
            DateTime dateA = DateTime.parse(a["created_at"]);
            DateTime dateB = DateTime.parse(b["created_at"]);
            return dateB.compareTo(dateA);
          });

          if (mounted) {
            setState(() {
              customers = tempList;
              filteredCustomers = tempList;
            });
          }
        }
      }else {
        debugPrint(
          "API Error : ${response.statusCode}",
        );
      }
    } catch (e) {
      debugPrint(e.toString());
    }

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  void searchCustomer(String value) {
    setState(() {
      filteredCustomers = customers.where((customer) {
        return (customer["company_name"] ?? "")
            .toString()
            .toLowerCase()
            .contains(value.toLowerCase());
      }).toList();
    });
  }

  void filterCustomers(String status) {
    print("Clicked: $status");
    setState(() {
      selectedFilter = status;

      if (status == "All") {
        filteredCustomers = List<Map<String, dynamic>>.from(customers);
      } else {
        filteredCustomers = customers.where((customer) {
          return (customer["status"] ?? "")
              .toString()
              .toLowerCase() ==
              status.toLowerCase();
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    Color bgColor = AppColors.background(context);

    Color cardColor = AppColors.card(context);

    Color textColor = AppColors.text(context);

    Color subTextColor = AppColors.subText(context);

    Color borderColor = AppColors.border(context);

    return Scaffold(
      backgroundColor: bgColor,

      floatingActionButton: Container(
        width: 65,
        height: 65,

        decoration: BoxDecoration(
          shape: BoxShape.circle,

          gradient: LinearGradient(
            colors: [

              // UPDATED

              AppColors.secondary(context),
              AppColors.primary(context),
            ],
          ),

          boxShadow: [
            BoxShadow(
              color: Colors.purple.withOpacity(.4),
              blurRadius: 20,
            ),
          ],
        ),

        child: FloatingActionButton(

          backgroundColor: Colors.transparent,

          elevation: 0,

          onPressed: () async {

            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AddCustomerScreen(),
              ),
            );

            apiCustomers();
          },
          child: const Icon(
            Icons.add,
            color: Colors.white,
            size: 30,
          ),
        ),
      ),

      body: SafeArea(

        child: loading

            ? const Center(
          child: CircularProgressIndicator(),
        )

            : Padding(

          padding: const EdgeInsets.all(20),

          child: Column(

            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [

              Row(

                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,

                children: [

                  GestureDetector(

                    onTap: () {
                      Navigator.pop(context);
                    },

                    child: Container(

                      width: 50,
                      height: 50,

                      decoration: BoxDecoration(

                        // UPDATED

                        color: cardColor,

                        borderRadius:
                        BorderRadius.circular(16),
                      ),

                      child: Icon(

                        Icons.arrow_back_ios_new,

                        // UPDATED

                        color: textColor,

                        size: 20,
                      ),
                    ),
                  ),

                  Text(
                    "Customers",

                    style: TextStyle(

                      // UPDATED

                      color: textColor,

                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Container(

                    width: 50,
                    height: 50,

                    decoration: BoxDecoration(

                      // UPDATED

                      color: cardColor,

                      borderRadius:
                      BorderRadius.circular(16),
                    ),

                    child: Icon(

                      Icons.more_vert,

                      // UPDATED

                      color: textColor,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              Container(

                height: 60,

                decoration: BoxDecoration(

                  // UPDATED

                  color: cardColor,

                  borderRadius:
                  BorderRadius.circular(20),

                  border: Border.all(

                    // UPDATED

                    color: borderColor,
                  ),
                ),

                child: TextField(
                  onChanged: searchCustomer,
                  style: TextStyle(
                    color: textColor,
                  ),

                  decoration: InputDecoration(

                    border: InputBorder.none,

                    hintText: "Search customers...",

                    hintStyle: TextStyle(

                      // UPDATED

                      color: subTextColor,
                    ),

                    prefixIcon: Icon(

                      Icons.search,

                      // UPDATED

                      color: subTextColor,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                height: 45,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [

                    filterButton("All", selectedFilter == "All"),

                    filterButton("Active", selectedFilter == "Active"),

                    filterButton("Pending", selectedFilter == "Pending"),

                    filterButton("Completed", selectedFilter == "Completed"),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              Expanded(

                child: filteredCustomers.isEmpty
                    ? Center(

                  child: Column(

                    mainAxisAlignment:
                    MainAxisAlignment.center,

                    children: [

                      Icon(

                        Icons.people_outline,

                        size: 80,

                        // UPDATED

                        color: subTextColor,
                      ),

                      const SizedBox(height: 20),

                      Text(

                        "No Customers Found",

                        style: TextStyle(

                          // UPDATED

                          color: textColor,

                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height:10),

                      Text(

                        "Add your first customer",

                        style: TextStyle(

                          // UPDATED

                          color: subTextColor,

                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                )

                    : ListView.builder(

                  itemCount: filteredCustomers.length,
                  itemBuilder: (context, index) {

                    final item = filteredCustomers[index];

                    return customerCard(item);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget customerCard(Map<String, dynamic> item) {
    final logoUrl = "${AppConfig.imageBaseUrl}${item["logo_url"]}";
    String status = (item["status"] ?? "").toString().toLowerCase();

    Color statusColor = Colors.green;

    if (status == "pending") {
      statusColor = Colors.orange;
    } else if (status == "completed") {
      statusColor = Colors.blue;
    } else if (status == "inactive") {
      statusColor = Colors.red;
    }

    Color cardColor = AppColors.card(context);
    Color textColor = AppColors.text(context);
    Color subTextColor = AppColors.subText(context);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CustomerDetailsScreen(
              customer: item,
              customerName: item["company_name"] ?? "",
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 18),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                ClipOval(
                  child: Image.network(
                    logoUrl,
                    width: 70,
                    height: 70,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              AppColors.secondary(context),
                              AppColors.primary(context),
                            ],
                          ),
                        ),
                        child: const Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 35,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item["company_name"] ?? "",
                        style: TextStyle(
                          color: textColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (item["contact_name"] != null &&
                          item["contact_name"].toString().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            item["contact_name"],
                            style: TextStyle(
                              color: subTextColor,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      const SizedBox(height: 6),
                      Text(
                        item["email"] ?? "",
                        style: TextStyle(
                          color: subTextColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item["phone"] ?? "",
                        style: TextStyle(
                          color: subTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    (item["status"] ?? "").toString().toUpperCase(),
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              height: 1,
              color: Colors.grey.withOpacity(.2),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  color: subTextColor,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    [
                      item["city"],
                      item["state"]
                    ]
                        .where((e) => e != null && e.toString().isNotEmpty)
                        .join(", "),
                    style: TextStyle(
                      color: subTextColor,
                    ),
                  ),
                ),
                actionButton(Icons.call),
                const SizedBox(width: 10),
                actionButton(Icons.message_outlined),
              ],
            ),
          ],
        ),
      ),
    );
  }
  Widget actionButton(IconData icon) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        // UPDATED
        color: AppColors.textField(context),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        icon,

        // UPDATED

        color: AppColors.secondary(context),

        size: 20,
      ),
    );
  }

  Widget filterButton(String title, bool active) {
    return GestureDetector(
      onTap: () {
        print("Clicked: $title");
        filterCustomers(title);
      },
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: active
              ? LinearGradient(
            colors: [
              AppColors.secondary(context),
              AppColors.primary(context),
            ],
          )
              : null,
          color: active ? null : AppColors.card(context),
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: TextStyle(
            color: active
                ? Colors.white
                : AppColors.subText(context),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}