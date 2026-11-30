class CustomProjectItem {
  String itemName;
  String category;
  int quantity;
  double unitPrice;

  CustomProjectItem({
    this.itemName = "",
    this.category = "Smart Lock",
    this.quantity = 1,
    this.unitPrice = 0,
  });

  double get total => quantity * unitPrice;
}