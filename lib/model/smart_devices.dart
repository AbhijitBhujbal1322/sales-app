class SmartDevices {
  int id;
  String category;
  String subCategory;
  String brand;
  String name;
  String modelNo;
  double price;
  String unit;
  Map<String, dynamic> specifications;
  String imageUrl;
  bool selected;
  int quantity;

  SmartDevices({
    required this.id,
    required this.category,
    required this.subCategory,
    required this.brand,
    required this.name,
    required this.modelNo,
    required this.price,
    required this.unit,
    required this.specifications,
    this.selected = false,
    required this.imageUrl,
    this.quantity = 1,
  });

  factory SmartDevices.fromJson(Map<String, dynamic> json) {
    return SmartDevices(
      id: json["id"],
      category: json["category"] ?? "",
      subCategory: json["sub_category"] ?? "",
      brand: json["brand"] ?? "",
      name: json["name"] ?? "",
      modelNo: json["model_no"] ?? "",
      price: double.tryParse(json["price"].toString()) ?? 0,
      unit: json["unit"] ?? "",
      specifications: json["specifications"] ?? {},
      imageUrl: json["image_url"] ?? "",
    );
  }

  double get total => price * quantity;
}