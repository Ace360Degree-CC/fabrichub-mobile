class FabricProduct {
  final int id;
  final String name, description, category, material, price, unit, imageUrl, status, manufacturerName;
  const FabricProduct({required this.id, required this.name, required this.description,
    required this.category, required this.material, required this.price, required this.unit,
    required this.imageUrl, required this.status, required this.manufacturerName});

  factory FabricProduct.fromJson(Map<String,dynamic> j) {
    final maker = j['manufacturer'];
    return FabricProduct(
      id: int.tryParse('${j['id']}') ?? 0,
      name: '${j['name'] ?? ''}', description: '${j['description'] ?? ''}',
      category: '${j['category'] ?? ''}', material: '${j['material'] ?? ''}',
      price: '${j['price'] ?? '0'}', unit: '${j['unit'] ?? 'meter'}',
      imageUrl: '${j['image_url'] ?? ''}', status: '${j['status'] ?? 'pending'}',
      manufacturerName: maker is Map ? '${maker['name'] ?? 'FabricHub seller'}' : 'FabricHub seller',
    );
  }
}
