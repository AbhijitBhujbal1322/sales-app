class ProfileModel {
  final String name;
  final String role;
  final String email;
  final String mobile;
  final String profileImage;
  final String avatar_url;
  final String designation;

  ProfileModel({
    required this.name,
    required this.role,
    required this.email,
    required this.mobile,
    required this.profileImage,
    required this.designation,
    required this.avatar_url,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    final data = json["data"];

    return ProfileModel(
      name: data["name"] ?? "",
      role: data["role_id"]?.toString() ?? "",
      email: data["email"] ?? "",
      mobile: data["phone"] ?? "",
      profileImage: data["avatar"] ?? "",
      designation: data["designation"] ?? "",
      avatar_url: data["avatar_url"],
    );
  }
}