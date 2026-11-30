import 'package:flutter/material.dart';

import '../../core/app_config.dart';
import '../../utils/app_colors.dart';

class CustomerDetailsScreen extends StatefulWidget {

  final Map customer;
  final String customerName;

  const CustomerDetailsScreen({
    super.key,
    required this.customer,
    required this.customerName,
  });

  @override
  State<CustomerDetailsScreen> createState() =>
      _CustomerDetailsScreenState();
}

class _CustomerDetailsScreenState
    extends State<CustomerDetailsScreen> {

  bool loading = false;

  Map customerData = {};

  // =========================================================
  // INIT
  // =========================================================

  @override
  @override
  void initState() {
    super.initState();
    customerData = widget.customer;
    customerData = widget.customer;
  }

  @override
  Widget build(BuildContext context) {

    Color bgColor = AppColors.background(context);

    Color cardColor = AppColors.card(context);

    Color textColor = AppColors.text(context);

    Color subTextColor = AppColors.subText(context);

    Color borderColor = AppColors.border(context);

    return Scaffold(

      // UPDATED

      backgroundColor: bgColor,

      body: SafeArea(

        child: loading

            ? const Center(
          child: CircularProgressIndicator(),
        )

            : SingleChildScrollView(

          padding: const EdgeInsets.all(20),

          child: Column(

            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [

              // =====================================================
              // TOP BAR
              // =====================================================

              Row(

                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,

                children: [

                  IconButton(

                    onPressed: () {
                      Navigator.pop(context);
                    },

                    icon: Icon(

                      Icons.arrow_back_ios_new,

                      // UPDATED

                      color: textColor,
                    ),
                  ),

                  Text(

                    "Customer Details",

                    style: TextStyle(

                      // UPDATED

                      color: textColor,

                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  Icon(

                    Icons.sync,

                    // UPDATED

                    color: AppColors.primary(context),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // =====================================================
              // ACTION BUTTONS
              // =====================================================

              Row(

                mainAxisAlignment:
                MainAxisAlignment.spaceAround,

                children: [

                  actionIcon(Icons.call, "Call"),

                  actionIcon(Icons.message, "WhatsApp"),

                  actionIcon(Icons.email, "Email"),

                  actionIcon(Icons.location_on, "Location"),
                ],
              ),

              const SizedBox(height: 25),

              // =====================================================
              // PROFILE CARD
              // =====================================================

              SizedBox(
                width: double.infinity,
                height: 190,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [

                      Image.network(
                        "${AppConfig.imageBaseUrl}${customerData["logo_url"]}",
                        fit: BoxFit.contain, // Full image without cropping
                        errorBuilder: (context, error, stackTrace) {
                          return const Center(
                            child: Icon(
                              Icons.image_not_supported,
                              size: 60,
                            ),
                          );
                        },
                      ),

                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withOpacity(.5),
                              Colors.black.withOpacity(.2),
                            ],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Row(
                              children: [

                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Center(
                                    child: Text(
                                      "AACE",
                                      style: TextStyle(
                                        color: Colors.red,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 12),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [

                                      Text(
                                        customerData["company_name"] ?? "",
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      const SizedBox(height: 4),

                                      Text(
                                        "${customerData["city"] ?? ""}, ${customerData["state"] ?? ""}",
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    customerData["status"] ?? "",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),
              infoCard(
                title: "Customer Information",
                children: [
                  infoTile(
                    Icons.person_outline,
                    "Customer Name",
                    customerData["contact_name"] ?? "",
                  ),
                  infoTile(
                    Icons.email_outlined,
                    "Email",
                    customerData["email"],
                  ),
                  infoTile(
                    Icons.call_outlined,
                    "Phone",
                    customerData["phone"],
                  ),
                  infoTile(
                    Icons.location_on_outlined,
                    "Location",
                    "${customerData["city"] ?? ""}, ${customerData["state"] ?? ""}",
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius:
                  BorderRadius.circular(24),
                  border: Border.all(
                    // UPDATED

                    color: borderColor,
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // INFO CARD
  // =========================================================

  Widget infoCard({
    required String title,
    required List<Widget> children,
  }) {

    Color cardColor = AppColors.card(context);

    Color textColor = AppColors.text(context);

    Color borderColor = AppColors.border(context);

    return Container(

      width: double.infinity,

      padding: const EdgeInsets.all(22),

      decoration: BoxDecoration(

        // UPDATED

        color: cardColor,

        borderRadius: BorderRadius.circular(24),

        border: Border.all(

          // UPDATED

          color: borderColor,
        ),
      ),

      child: Column(

        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [

          Text(

            title,

            style: TextStyle(

              // UPDATED

              color: textColor,

              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          ...children,
        ],
      ),
    );
  }

  // =========================================================
  // INFO TILE
  // =========================================================

  Widget infoTile(
      IconData icon,
      String title,
      String? value,
      ) {

    Color textColor = AppColors.text(context);

    Color subTextColor = AppColors.subText(context);

    return Padding(

      padding: const EdgeInsets.only(bottom: 20),

      child: Row(

        children: [

          Container(

            width: 52,
            height: 52,

            decoration: BoxDecoration(

              borderRadius:
              BorderRadius.circular(16),

              gradient: LinearGradient(
                colors: [

                  AppColors.secondary(context),

                  AppColors.primary(context),
                ],
              ),
            ),

            child: Icon(
              icon,
              color: Colors.white,
            ),
          ),

          const SizedBox(width: 16),

          Expanded(

            child: Column(

              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [

                Text(

                  title,

                  style: TextStyle(

                    // UPDATED

                    color: subTextColor,

                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 4),

                Text(

                  value!,

                  style: TextStyle(

                    // UPDATED

                    color: textColor,

                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // ACTION ICON
  // =========================================================

  Widget actionIcon(
      IconData icon,
      String title,
      ) {

    Color cardColor = AppColors.card(context);

    Color textColor = AppColors.text(context);

    return Column(

      children: [

        Container(

          width: 55,
          height: 55,

          decoration: BoxDecoration(

            // UPDATED

            color: cardColor,

            shape: BoxShape.circle,

            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(.2),
                blurRadius: 8,
              ),
            ],
          ),

          child: Icon(

            icon,

            // UPDATED

            color: AppColors.primary(context),
          ),
        ),

        const SizedBox(height: 8),

        Text(

          title,

          style: TextStyle(

            fontSize: 12,

            // UPDATED

            color: textColor,
          ),
        ),
      ],
    );
  }
}