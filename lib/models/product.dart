class FabricProduct {
  final int id;
  final String name;
  final String description;
  final String category;
  final String material;
  final String price;
  final String unit;
  final String imageUrl;
  final String status;
  final String manufacturerName;

  const FabricProduct({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.material,
    required this.price,
    required this.unit,
    required this.imageUrl,
    required this.status,
    required this.manufacturerName,
  });

  FabricProduct copyWith({
    int? id,
    String? name,
    String? description,
    String? category,
    String? material,
    String? price,
    String? unit,
    String? imageUrl,
    String? status,
    String? manufacturerName,
  }) =>
      FabricProduct(
        id: id ?? this.id,
        name: name ?? this.name,
        description: description ?? this.description,
        category: category ?? this.category,
        material: material ?? this.material,
        price: price ?? this.price,
        unit: unit ?? this.unit,
        imageUrl: imageUrl ?? this.imageUrl,
        status: status ?? this.status,
        manufacturerName: manufacturerName ?? this.manufacturerName,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'category': category,
        'material': material,
        'price': price,
        'unit': unit,
        'image_url': imageUrl,
        'status': status,
        'manufacturer_name': manufacturerName,
      };

  factory FabricProduct.fromJson(Map<String, dynamic> json) {
    final maker = json['manufacturer'];
    final makerName = json['manufacturer_name'] ??
        (maker is Map ? maker['name'] : null) ??
        'FabricHub Partner';
    return FabricProduct(
      id: int.tryParse('${json['id']}') ?? 0,
      name: '${json['name'] ?? ''}',
      description: '${json['description'] ?? ''}',
      category: '${json['category'] ?? ''}',
      material: '${json['material'] ?? ''}',
      price: '${json['price'] ?? '0'}',
      unit: '${json['unit'] ?? 'meter'}',
      imageUrl: '${json['image_url'] ?? ''}',
      status: '${json['status'] ?? 'pending'}',
      manufacturerName: '$makerName',
    );
  }
}
