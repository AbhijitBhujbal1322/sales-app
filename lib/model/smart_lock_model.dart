class SmartLockModel {

  final String name;
  final String brand;
  final String category;
  final String specification;
  final double price;
  String imageUrl;
  int quantity;

  bool selected; // ADD THIS

  SmartLockModel({
    required this.name,
    required this.brand,
    required this.category,
    required this.specification,
    required this.price,
    this.quantity = 1,
    required this.imageUrl,
    this.selected = false, // ADD THIS
  });

  double get total => quantity * price;
}