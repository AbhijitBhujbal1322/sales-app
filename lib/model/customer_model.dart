class CustomerModel {
  final int id;
  final String companyName;
  final String email;
  final String phone;
  final String address;
  final String city;
  final String state;
  final String status;
  final String contactName;
  final String logo;

  CustomerModel({
    required this.id,
    required this.companyName,
    required this.email,
    required this.phone,
    required this.address,
    required this.city,
    required this.state,
    required this.status,
    required this.contactName,
    required this.logo,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json["id"] ?? 0,
      companyName: json["company_name"] ?? "",
      email: json["email"] ?? "",
      phone: json["phone"] ?? "",
      address: json["address"] ?? "",
      city: json["city"] ?? "",
      state: json["state"] ?? "",
      status: json["status"] ?? "",
      contactName: json["contact_name"] ?? "",
      logo: json['logo'] ??"",
    );
  }
}