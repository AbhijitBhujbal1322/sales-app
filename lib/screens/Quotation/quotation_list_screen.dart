import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:project_tracker/core/app_config.dart';
import 'package:project_tracker/screens/Quotation/add_quotation_dialog.dart';
import 'package:project_tracker/screens/Quotation/quotation_details_screen.dart';

import '../../utils/app_colors.dart';

class QuotationListScreen extends StatefulWidget {
  const QuotationListScreen({super.key});

  @override
  State<QuotationListScreen> createState() =>
      _QuotationListScreenState();
}

class _QuotationListScreenState
    extends State<QuotationListScreen> {

  bool loading = false;

  List<Map<String, dynamic>> quotations = [];

  List<Map<String, dynamic>> filteredQuotations = [];

  @override
  void initState() {
    super.initState();
    getQuotations();
  }

  Future<void> getQuotations() async {

    if (mounted) {
      setState(() {
        loading = true;
      });
    }

    try {

      final response = await http.get(
        Uri.parse(AppConfig.getQuotations),
        headers: {
          "Accept": "application/json",
          "X-Requested-With": "XMLHttpRequest",
        },
      );

      print("Status Code : ${response.statusCode}");
      print("Response : ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        print("Data Type : ${data["data"].runtimeType}");

        setState(() {
          quotations = List<Map<String, dynamic>>.from(
            data["data"] ?? [],
          );

          filteredQuotations = List<Map<String, dynamic>>.from(
            quotations,
          );
        });

        print("Total Quotations : ${quotations.length}");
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

  void searchQuotation(String value) {

    setState(() {

      filteredQuotations =
          quotations.where((item) {

            return (item["quotation_no"] ?? "")
                .toString()
                .toLowerCase()
                .contains(
              value.toLowerCase(),
            ) ||

                (item["template_name"] ?? "")
                    .toString()
                    .toLowerCase()
                    .contains(
                  value.toLowerCase(),
                );

          }).toList();
    });
  }

  Color getStatusColor(String status) {

    switch (status.toLowerCase()) {

      case "approved":
        return Colors.green;

      case "rejected":
        return Colors.red;

      case "draft":
        return Colors.orange;

      default:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {

    Color bgColor =
    AppColors.background(context);

    Color cardColor =
    AppColors.card(context);

    Color textColor =
    AppColors.text(context);

    Color subTextColor =
    AppColors.subText(context);

    Color borderColor =
    AppColors.border(context);

    return Scaffold(

      backgroundColor: bgColor,

      // floatingActionButton: Container(
      //   width: 65,
      //   height: 65,
      //
      //   decoration: BoxDecoration(
      //     shape: BoxShape.circle,
      //
      //     gradient: LinearGradient(
      //       colors: [
      //         AppColors.secondary(context),
      //         AppColors.primary(context),
      //       ],
      //     ),
      //
      //     boxShadow: [
      //       BoxShadow(
      //         color: Colors.purple.withOpacity(.4),
      //         blurRadius: 20,
      //       ),
      //     ],
      //   ),
      //
      //   child: FloatingActionButton(
      //     backgroundColor: Colors.transparent,
      //     elevation: 0,
      //
      //     onPressed: () async {
      //
      //       await Navigator.push(
      //         context,
      //         MaterialPageRoute(
      //           builder: (_) =>
      //           const AddQuotationScreen(),
      //         ),
      //       );
      //
      //       getQuotations();
      //     },
      //
      //     child: const Icon(
      //       Icons.add,
      //       color: Colors.white,
      //       size: 30,
      //     ),
      //   ),
      // ),

      body: SafeArea(

        child: loading

            ? const Center(
          child: CircularProgressIndicator(),
        )

            : Padding(

          padding:
          const EdgeInsets.all(20),

          child: Column(

            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [

              Row(

                mainAxisAlignment:
                MainAxisAlignment
                    .spaceBetween,

                children: [

                  GestureDetector(

                    onTap: () {
                      Navigator.pop(context);
                    },

                    child: Container(

                      width: 50,
                      height: 50,

                      decoration:
                      BoxDecoration(

                        color: cardColor,

                        borderRadius:
                        BorderRadius
                            .circular(
                            16),
                      ),

                      child: Icon(
                        Icons.arrow_back_ios_new,
                        color: textColor,
                        size: 20,
                      ),
                    ),
                  ),

                  Text(
                    "Quotations",

                    style: TextStyle(
                      color: textColor,
                      fontSize: 24,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  Container(
                    width: 50,
                    height: 50,

                    decoration:
                    BoxDecoration(
                      color: cardColor,
                      borderRadius:
                      BorderRadius
                          .circular(
                          16),
                    ),

                    child: Icon(
                      Icons.receipt_long,
                      color: textColor,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              Container(

                height: 60,

                decoration: BoxDecoration(

                  color: cardColor,

                  borderRadius:
                  BorderRadius.circular(
                    20,
                  ),

                  border: Border.all(
                    color: borderColor,
                  ),
                ),

                child: TextField(

                  onChanged:
                  searchQuotation,

                  style: TextStyle(
                    color: textColor,
                  ),

                  decoration:
                  InputDecoration(
                    border:
                    InputBorder.none,

                    hintText:
                    "Search quotations",

                    hintStyle:
                    TextStyle(
                      color:
                      subTextColor,
                    ),

                    prefixIcon: Icon(
                      Icons.search,
                      color:
                      subTextColor,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              Expanded(

                child: RefreshIndicator(

                  onRefresh:
                  getQuotations,

                  child:
                  filteredQuotations
                      .isEmpty

                      ? ListView(

                    children: [

                      SizedBox(
                        height:
                        MediaQuery.of(
                            context)
                            .size
                            .height *
                            .5,
                      ),

                      Column(

                        children: [

                          Icon(
                            Icons
                                .receipt_long_outlined,
                            size: 80,
                            color:
                            subTextColor,
                          ),

                          const SizedBox(
                            height: 20,
                          ),

                          Text(
                            "No Quotations Found",
                            style:
                            TextStyle(
                              color:
                              textColor,
                              fontSize:
                              22,
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),

                          const SizedBox(
                            height: 10,
                          ),

                          Text(
                            "Create your first quotation",
                            style:
                            TextStyle(
                              color:
                              subTextColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  )

                      : ListView.builder(

                    itemCount:
                    filteredQuotations
                        .length,

                    itemBuilder:
                        (context,
                        index) {

                      final item =
                      filteredQuotations[
                      index];

                      return quotationCard(
                          item);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget quotationCard(
      Map<String, dynamic> item) {

    Color cardColor =
    AppColors.card(context);

    Color textColor =
    AppColors.text(context);

    Color subTextColor =
    AppColors.subText(context);

    final statusColor =
    getStatusColor(
      item["status"] ?? "",
    );

    return GestureDetector(

        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => QuotationDetailsScreen(
                quotation: item,
              ),
            ),
          );
        },

        child: Container(
          margin: const EdgeInsets.only(
            bottom: 18,
          ),

          padding: const EdgeInsets.all(18),

          decoration: BoxDecoration(
            color: cardColor,

            borderRadius: BorderRadius.circular(
              24,
            ),

            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),

      child: Column(

        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [

          Row(

            mainAxisAlignment:
            MainAxisAlignment
                .spaceBetween,

            children: [

              Expanded(

                child: Text(
                  item["quotation_no"]
                      ?.toString() ??
                      "",

                  style: TextStyle(
                    color: textColor,
                    fontSize: 18,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),
              ),

              Container(

                padding:
                const EdgeInsets
                    .symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),

                decoration:
                BoxDecoration(
                  color: statusColor
                      .withOpacity(
                      .15),
                  borderRadius:
                  BorderRadius
                      .circular(
                      20),
                ),

                child: Text(

                  item["status"]
                      ?.toString() ??
                      "",

                  style: TextStyle(
                    color:
                    statusColor,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            item["template_name"]
                ?.toString() ??
                "",

            style: TextStyle(
              color: textColor,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [

              Icon(
                Icons.currency_rupee,
                size: 18,
                color: subTextColor,
              ),

              Text(
                item["total_amount"]
                    ?.toString() ??
                    "0",

                style: TextStyle(
                  color: textColor,
                  fontWeight:
                  FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            "Quotation Date : ${item["quotation_date"] ?? ""}",

            style: TextStyle(
              color: subTextColor,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            "Valid Until : ${item["valid_until"] ?? ""}",

            style: TextStyle(
              color: subTextColor,
            ),
          ),
        ],
      ),
    ),
    );
  }
}