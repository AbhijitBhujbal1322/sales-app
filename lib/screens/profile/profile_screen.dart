import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:project_tracker/main.dart';
import '../../model/profile_model.dart';
import '../../services/profile_service.dart';
import 'edit_profile_screen.dart';
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  bool loading = true;
  ProfileModel? profile;
  File? selectedImage;
  final ImagePicker picker = ImagePicker();
  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    setState(() {
      loading = true;
    });

    profile = await ProfileService.getProfile();

    print("Profile Image = ${profile?.profileImage}");
    setState(() {
      loading = false;
    });
  }
  Future<void> pickImage() async {
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile != null) {
      File image = File(pickedFile.path);

      setState(() {
        selectedImage = image;
      });

      bool success = await ProfileService.updateProfile(
        name: profile?.name ?? "",
        phone: profile?.mobile ?? "",
        imageFile: image,
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Profile image updated"),
          ),
        );

        loadProfile(); // Refresh profile
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Image upload failed"),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    bool darkMode =
        Theme.of(context).brightness ==
            Brightness.dark;
    Color bgColor =
    darkMode
        ? const Color(0xff121212)
        : const Color(0xffF5F7FB);
    Color cardColor =
    darkMode
        ? const Color(0xff1E1E1E)
        : Colors.white;
    Color textColor =
    darkMode
        ? Colors.white
        : Colors.black;
    Color subTextColor =
    darkMode
        ? Colors.white70
        : Colors.grey;
    return Scaffold(
      backgroundColor: bgColor,
      body: loading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : profile == null
          ? const Center(
        child: Text("Failed to load profile"),
      )
          : SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(
                  top: 20,
                  left: 20,
                  right: 20,
                  bottom: 30,
                ),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xff4338CA),
                      Color(0xff7C3AED),
                    ],
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(35),
                    bottomRight: Radius.circular(35),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          icon: const Icon(
                            Icons.arrow_back_ios,
                            color: Colors.white,
                          ),
                        ),
                        const Text(
                          "My Profile",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EditProfileScreen(
                                  profile: profile!,
                                  selectedImage: selectedImage,
                                ),
                              ),
                            );

                            if (result == true) {
                              loadProfile();
                            }
                          },
                          icon: const Icon(
                            Icons.edit,
                            color: Colors.white,
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 25),
                    Stack(
                      children: [
                        GestureDetector(
                          onTap: pickImage,
                          child: CircleAvatar(
                            radius: 55,
                            backgroundColor: Colors.white,
                            child: CircleAvatar(
                              radius: 52,
                              backgroundImage: selectedImage != null
                                  ? FileImage(selectedImage!)
                                  : (profile?.profileImage.isNotEmpty ?? false)
                                  ? NetworkImage(
                                profile!.avatar_url,
                              )
                                  : const NetworkImage(
                                "https://i.pravatar.cc/300",
                              ),
                            ),
                          ),
                        ),

                        Positioned(
                          bottom: 5,
                          right: 5,
                          child: Container(
                            height: 22,
                            width: 22,
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white,
                                width: 3,
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              size: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      profile?.name ?? "",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      profile?.role ?? "",
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _sectionTitle(
                      "Personal Information",
                      textColor,
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius:
                        BorderRadius.circular(24),
                      ),
                      child: Column(
                        children: [
                          _infoRow(
                            Icons.email,
                            "Email",
                            profile?.email ?? "",
                            textColor,
                            subTextColor,
                          ),
                          _divider(),
                          _infoRow(
                            Icons.phone,
                            "Mobile",
                            profile?.mobile ?? "",
                            textColor,
                            subTextColor,
                          ),
                          _divider(),
                          _infoRow(
                            Icons.badge,
                            "Designation",
                            profile?.designation ?? "",
                            textColor,
                            subTextColor,
                          ),
                          _divider(),
                          _infoRow(
                            Icons.person,
                            "Role",
                            profile?.role ?? "",
                            textColor,
                            subTextColor,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    _sectionTitle(
                      "Settings",
                      textColor,
                    ),
                    const SizedBox(height: 14),
                    Container(
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius:
                        BorderRadius.circular(24),
                      ),
                      child: Column(
                        children: [
                          _settingsTile(
                            Icons.person,
                            "Edit Profile",
                            textColor,
                          ),
                          _divider(),
                          _settingsTile(
                            Icons.lock,
                            "Change Password",
                            textColor,
                          ),
                          _divider(),
                          SwitchListTile(
                            value: darkMode,
                            onChanged: (value) {
                              MyApp.of(context).toggleTheme(value);
                            },
                            secondary: Icon(
                              darkMode
                                  ? Icons.dark_mode
                                  : Icons.light_mode,
                              color:
                              const Color(0xff7C3AED),
                            ),
                            title: Text(
                              "Dark Mode",
                              style: TextStyle(
                                color: textColor,
                                fontWeight:
                                FontWeight.w600,
                              ),
                            ),
                          ),
                          _divider(),
                          _settingsTile(
                            Icons.notifications,
                            "Notifications",
                            textColor,
                          ),
                          _divider(),
                          _settingsTile(
                            Icons.language,
                            "Language",
                            textColor,
                          ),
                          _divider(),
                          _settingsTile(
                            Icons.help,
                            "Help & Support",
                            textColor,
                          ),
                          _divider(),
                          _settingsTile(
                            Icons.privacy_tip,
                            "Privacy Policy",
                            textColor,
                          ),
                          _divider(),
                          ListTile(
                            leading: Container(
                              padding:
                              const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.red
                                    .withOpacity(0.12),
                                borderRadius:
                                BorderRadius.circular(
                                    14),
                              ),
                              child: const Icon(
                                Icons.logout,
                                color: Colors.red,
                              ),
                            ),
                            title: const Text(
                              "Logout",
                              style: TextStyle(
                                color: Colors.red,
                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: Colors.red,
                            ),
                            onTap: () {},
                          )
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(
      String title,
      Color color,
      ) {
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _infoRow(
      IconData icon,
      String title,
      String value,
      Color textColor,
      Color subTextColor,
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 10,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color:
              const Color(0xff7C3AED)
                  .withOpacity(0.12),
              borderRadius:
              BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: const Color(0xff7C3AED),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: subTextColor,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _settingsTile(
      IconData icon,
      String title,
      Color textColor,
      ) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color:
          const Color(0xff7C3AED)
              .withOpacity(0.12),
          borderRadius:
          BorderRadius.circular(14),
        ),
        child: Icon(
          icon,
          color: const Color(0xff7C3AED),
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: textColor,
      ),
      onTap: () {},
    );
  }

  Widget _divider() {
    return Divider(
      height: 1,
      color: Colors.grey.shade200,
    );
  }
}