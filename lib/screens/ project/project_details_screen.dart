import 'package:flutter/material.dart';

import '../../model/project_model.dart';
import '../../utils/app_colors.dart';

class ProjectDetailsScreen extends StatelessWidget {

  final ProjectModel project;

  const ProjectDetailsScreen({
    super.key,
    required this.project,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: AppColors.background(context),

      body: SingleChildScrollView(

        child: Column(

          children: [

            // =====================================================
            // TOP IMAGE SECTION
            // =====================================================

            Stack(

              children: [

                Container(

                  height: 300,
                  width: double.infinity,
                  margin: const EdgeInsets.all(16),

                  decoration: BoxDecoration(

                    borderRadius:
                    BorderRadius.circular(24),

                    // image: DecorationImage(
                    //   image: NetworkImage(project.image),
                    //   fit: BoxFit.cover,
                    // ),
                  ),
                ),

                Positioned(

                  top: 35,
                  left: 30,

                  child: GestureDetector(

                    onTap: () {
                      Navigator.pop(context);
                    },

                    child: Container(

                      width: 42,
                      height: 42,

                      decoration: BoxDecoration(

                        color: AppColors.card(context),

                        borderRadius:
                        BorderRadius.circular(14),
                      ),

                      child: Icon(
                        Icons.arrow_back_ios_new,
                        size: 18,
                        color: AppColors.textPrimary(context),
                      ),
                    ),
                  ),
                ),

                Positioned(

                  top: 35,
                  right: 30,

                  child: Container(

                    width: 42,
                    height: 42,

                    decoration: BoxDecoration(

                      color: AppColors.card(context),

                      borderRadius:
                      BorderRadius.circular(14),
                    ),

                    child: Icon(
                      Icons.refresh,
                      size: 20,
                      color: AppColors.primary(context),
                    ),
                  ),
                ),

                Positioned(

                  bottom: 30,
                  left: 30,
                  right: 30,

                  child: Row(

                    crossAxisAlignment:
                    CrossAxisAlignment.end,

                    children: [

                      Expanded(

                        child: Column(

                          crossAxisAlignment:
                          CrossAxisAlignment.start,

                          children: [

                            Text(
                              project.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 6),

                            Text(
                              project.customer,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Container(

                        padding:
                        const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),

                        decoration: BoxDecoration(

                          color: AppColors.primary(context),

                          borderRadius:
                          BorderRadius.circular(20),
                        ),

                        child: Text(
                          project.status,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // =====================================================
            // TABS
            // =====================================================

            Padding(

              padding: const EdgeInsets.symmetric(
                horizontal: 20,
              ),

              child: Row(

                mainAxisAlignment:
                MainAxisAlignment.spaceAround,

                children: [

                  tabItem(context, "Overview", true),
                  tabItem(context, "Timeline", false),
                  tabItem(context, "Employees", false),
                  tabItem(context, "Notes", false),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // =====================================================
            // PROJECT DETAILS CARD
            // =====================================================

            Padding(

              padding: const EdgeInsets.symmetric(
                horizontal: 20,
              ),

              child: Container(

                padding: const EdgeInsets.all(20),

                decoration: BoxDecoration(

                  color: AppColors.card(context),

                  borderRadius:
                  BorderRadius.circular(24),
                ),

                child: Column(
                  children: [

                    // fixed fields (keep these)
                    detailRow(context, "Project ID", project.id.toString()),
                    const SizedBox(height: 18),

                    detailRow(context, "End Date", project.deadline),
                    const SizedBox(height: 18),

                    detailRow(context, "Status", project.status),
                    const SizedBox(height: 18),

                    // =====================================================
                    // 🔥 ADD THIS (dynamic API fields)
                    // =====================================================

                    ...project.extraData.entries.map((e) {
                      return Column(
                        children: [
                          detailRow(
                            context,
                            e.key.replaceAll("_", " "),
                            e.value.toString(),
                          ),
                          const SizedBox(height: 18),
                        ],
                      );
                    }).toList(),

                    // existing UI (keep same)
                    Row(
                      children: [
                        Text(
                          "Completion",
                          style: TextStyle(
                            color: AppColors.textSecondary(context),
                            fontSize: 14,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          "${(project.progress * 100).toInt()}%",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary(context),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        value: project.progress,
                        minHeight: 10,
                        backgroundColor: AppColors.border(context),
                        valueColor: AlwaysStoppedAnimation(
                          AppColors.primary(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // =====================================================
            // STATS
            // =====================================================

            // Padding(
            //
            //   padding: const EdgeInsets.symmetric(
            //     horizontal: 20,
            //   ),
            //
            //   child: Row(
            //
            //     children: [
            //
            //       Expanded(
            //         child: statCard(
            //           context,
            //           "Towers",
            //           "5",
            //         ),
            //       ),
            //
            //       const SizedBox(width: 12),
            //
            //       Expanded(
            //         child: statCard(
            //           context,
            //           "Floors",
            //           "55",
            //         ),
            //       ),
            //
            //       const SizedBox(width: 12),
            //
            //       Expanded(
            //         child: statCard(
            //           context,
            //           "Apartments",
            //           "230",
            //         ),
            //       ),
            //     ],
            //   ),
            // ),

            const SizedBox(height: 20),

            // =====================================================
            // BUDGET CARD
            // =====================================================

            Padding(

              padding: const EdgeInsets.symmetric(
                horizontal: 20,
              ),

              child: Container(

                width: double.infinity,

                padding: const EdgeInsets.all(20),

                decoration: BoxDecoration(

                  color: AppColors.card(context),

                  borderRadius:
                  BorderRadius.circular(24),
                ),

                child: Column(

                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [

                    Text(
                      "Project Budget",
                      style: TextStyle(
                        color:
                        AppColors.textSecondary(
                          context,
                        ),
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      "₹ ${project.budget}",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color:
                        AppColors.textPrimary(
                          context,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // =====================================================
            // BUTTONS
            // =====================================================

            Padding(

              padding: const EdgeInsets.symmetric(
                horizontal: 20,
              ),

              child: Row(

                children: [

                  Expanded(

                    child: actionButton(
                      context: context,
                      title: "Timeline",
                      icon: Icons.timeline,
                      onTap: () {

                        // Navigator.push(
                        //   context,
                        //   MaterialPageRoute(
                        //     builder: (_) =>
                        //     const ProjectTimelineScreen(),
                        //   ),
                        // );
                      },
                    ),
                  ),

                  const SizedBox(width: 15),

                  Expanded(

                    child: actionButton(
                      context: context,
                      title: "Photos",
                      icon: Icons.photo,
                      onTap: () {

                        // Navigator.push(
                        //   context,
                        //   MaterialPageRoute(
                        //     builder: (_) =>
                        //     const UploadPhotosScreen(),
                        //   ),
                        // );
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // DETAIL ROW
  // =========================================================

  Widget detailRow(
      BuildContext context,
      String title,
      String value,
      ) {

    return Row(
      children: [

        Expanded(
          flex: 2,
          child: Text(
            title,
            style: TextStyle(
              color: AppColors.textSecondary(context),
              fontSize: 14,
            ),
          ),
        ),

        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: AppColors.textPrimary(context),
              fontWeight: FontWeight.w700,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
        ),

      ],
    );
  }

  // =========================================================
  // TAB ITEM
  // =========================================================

  Widget tabItem(
      BuildContext context,
      String title,
      bool active,
      ) {

    return Column(

      children: [

        Text(
          title,
          style: TextStyle(
            color: active
                ? AppColors.primary(context)
                : AppColors.textSecondary(
              context,
            ),
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 10),

        Container(
          width: 50,
          height: 3,
          decoration: BoxDecoration(
            color: active
                ? AppColors.primary(context)
                : Colors.transparent,
            borderRadius:
            BorderRadius.circular(20),
          ),
        ),
      ],
    );
  }

  // =========================================================
  // STAT CARD
  // =========================================================

  Widget statCard(
      BuildContext context,
      String title,
      String value,
      ) {

    return Container(

      padding: const EdgeInsets.symmetric(
        vertical: 20,
      ),

      decoration: BoxDecoration(

        color: AppColors.card(context),

        borderRadius:
        BorderRadius.circular(20),
      ),

      child: Column(

        children: [

          Text(
            title,
            style: TextStyle(
              color:
              AppColors.textSecondary(
                context,
              ),
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color:
              AppColors.textPrimary(
                context,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // ACTION BUTTON
  // =========================================================

  Widget actionButton({
    required BuildContext context,
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {

    return SizedBox(

      height: 58,

      child: ElevatedButton.icon(

        style: ElevatedButton.styleFrom(

          elevation: 0,

          backgroundColor: Colors.transparent,

          shadowColor: Colors.transparent,

          padding: EdgeInsets.zero,

          shape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(18),
          ),
        ),

        onPressed: onTap,

        icon: const SizedBox(),

        label: Ink(

          decoration: BoxDecoration(

            borderRadius:
            BorderRadius.circular(18),

            gradient: LinearGradient(
              colors: [
                AppColors.secondary(context),
                AppColors.primary(context),
              ],
            ),
          ),

          child: Container(

            alignment: Alignment.center,

            child: Row(

              mainAxisAlignment:
              MainAxisAlignment.center,

              children: [

                const SizedBox(width: 5),

                Icon(
                  icon,
                  color: Colors.white,
                  size: 20,
                ),

                const SizedBox(width: 10),

                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}