class FabricEnquiry {
  final int id;
  final int productId;
  final String productName;
  final String category;
  final String customerName;
  final String manufacturerName;
  final double quantity;
  final String unit;
  final String message;
  final String status;

  const FabricEnquiry({
    required this.id,
    required this.productId,
    required this.productName,
    required this.category,
    required this.customerName,
    required this.manufacturerName,
    required this.quantity,
    required this.unit,
    required this.message,
    required this.status,
  });

  FabricEnquiry copyWith({String? status}) => FabricEnquiry(
        id: id,
        productId: productId,
        productName: productName,
        category: category,
        customerName: customerName,
        manufacturerName: manufacturerName,
        quantity: quantity,
        unit: unit,
        message: message,
        status: status ?? this.status,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'productId': productId,
        'productName': productName,
        'category': category,
        'customer': customerName,
        'manufacturer': manufacturerName,
        'quantity': quantity,
        'unit': unit,
        'message': message,
        'status': status,
      };

  factory FabricEnquiry.fromJson(Map<String, dynamic> json) => FabricEnquiry(
        id: int.tryParse('${json['id']}') ?? 0,
        productId: int.tryParse('${json['productId']}') ?? 0,
        productName: '${json['productName'] ?? ''}',
        category: '${json['category'] ?? 'Cotton'}',
        customerName: '${json['customer'] ?? ''}',
        manufacturerName: '${json['manufacturer'] ?? ''}',
        quantity: double.tryParse('${json['quantity']}') ?? 1,
        unit: '${json['unit'] ?? 'meter'}',
        message: '${json['message'] ?? ''}',
        status: '${json['status'] ?? 'new'}',
      );
}
