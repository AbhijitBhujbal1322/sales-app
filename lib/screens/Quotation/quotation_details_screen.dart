import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';

class QuotationDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> quotation;

  const QuotationDetailsScreen({
    super.key,
    required this.quotation,
  });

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
    Color bgColor = AppColors.background(context);

    Color cardColor = AppColors.card(context);

    Color textColor = AppColors.text(context);

    Color subTextColor = AppColors.subText(context);

    final statusColor = getStatusColor(
      quotation["status"] ?? "",
    );

    return Scaffold(
      backgroundColor: bgColor,

      body: SafeArea(
        child: SingleChildScrollView(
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
                        color: cardColor,
                        borderRadius:
                        BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        color: textColor,
                        size: 20,
                      ),
                    ),
                  ),

                  Text(
                    "Quotation Details",
                    style: TextStyle(
                      color: textColor,
                      fontSize: 22,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius:
                      BorderRadius.circular(16),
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
                width: double.infinity,
                padding:
                const EdgeInsets.all(24),

                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius:
                  BorderRadius.circular(24),
                ),

                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [

                    Center(
                      child: Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient:
                          LinearGradient(
                            colors: [
                              AppColors.secondary(
                                  context),
                              AppColors.primary(
                                  context),
                            ],
                          ),
                        ),
                        child: const Icon(
                          Icons.receipt_long,
                          color: Colors.white,
                          size: 45,
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    Center(
                      child: Text(
                        quotation["quotation_no"] ??
                            "",
                        style: TextStyle(
                          color: textColor,
                          fontSize: 24,
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    Center(
                      child: Container(
                        padding:
                        const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor
                              .withOpacity(.15),
                          borderRadius:
                          BorderRadius.circular(
                              25),
                        ),
                        child: Text(
                          quotation["status"] ?? "",
                          style: TextStyle(
                            color: statusColor,
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),
                    ...quotation.entries.map((entry) {
                      final key = entry.key;
                      final value = entry.value;

                      if (value == null || value.toString().isEmpty) {
                        return const SizedBox.shrink();
                      }

                      return detailRow(
                        context,
                        key.replaceAll("_", " ").toUpperCase(),
                        value.toString(),
                      );
                    }).toList(),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              Container(
                width: double.infinity,
                padding:
                const EdgeInsets.all(20),

                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius:
                  BorderRadius.circular(24),
                ),

                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [

                    Text(
                      "Summary",
                      style: TextStyle(
                        color: textColor,
                        fontSize: 18,
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Text(
                      "This quotation has been created for the selected project and customer. The quotation amount, validity period and current status are shown above.",
                      style: TextStyle(
                        color: subTextColor,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // SizedBox(
              //   width: double.infinity,
              //   height: 55,
              //
              //   child: ElevatedButton.icon(
              //     onPressed: () {
              //
              //       ScaffoldMessenger.of(
              //           context)
              //           .showSnackBar(
              //         const SnackBar(
              //           content: Text(
              //             "Edit quotation coming soon",
              //           ),
              //         ),
              //       );
              //     },
              //
              //     icon: const Icon(
              //       Icons.edit,
              //     ),
              //
              //     label: const Text(
              //       "Edit Quotation",
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }

  Widget detailRow(
      BuildContext context,
      String title,
      String value,
      ) {
    return Padding(
      padding:
      const EdgeInsets.only(bottom: 18),

      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [

          SizedBox(
            width: 120,
            child: Text(
              title,
              style: TextStyle(
                color:
                AppColors.subText(context),
                fontWeight:
                FontWeight.w600,
              ),
            ),
          ),

          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: AppColors.text(context),
                fontWeight:
                FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}