import 'package:flutter/material.dart';
import '../models/product.dart';

class ProductCard extends StatelessWidget {
  final FabricProduct product;
  final VoidCallback? onTap;
  const ProductCard({super.key, required this.product, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Container(width: 76, height: 76, decoration: BoxDecoration(
              color: const Color(0xFFECE8FF), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.texture, size: 38, color: Color(0xFF6B4EFF))),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 4),
              Text('${product.material} • ${product.category}', style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 6),
              Text('₹${product.price} / ${product.unit}', style: const TextStyle(fontWeight: FontWeight.w700)),
            ])),
            const Icon(Icons.chevron_right),
          ]),
        ),
      ),
    );
  }
}
