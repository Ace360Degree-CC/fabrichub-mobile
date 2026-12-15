import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class FabricArtwork extends StatelessWidget {
  final String category;
  final double size;
  final BorderRadius? borderRadius;

  const FabricArtwork({
    super.key,
    required this.category,
    this.size = 76,
    this.borderRadius,
  });

  static String assetForCategory(String category) {
    switch (category.trim().toLowerCase()) {
      case 'cotton':
        return 'assets/svg/fabric_cotton.svg';
      case 'silk':
        return 'assets/svg/fabric_silk.svg';
      case 'linen':
        return 'assets/svg/fabric_linen.svg';
      case 'rayon':
        return 'assets/svg/fabric_rayon.svg';
      case 'denim':
        return 'assets/svg/fabric_denim.svg';
      default:
        return 'assets/svg/fabric_default.svg';
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.circular(14),
      child: SvgPicture.asset(
        assetForCategory(category),
        width: size,
        height: size,
        fit: BoxFit.cover,
      ),
    );
  }
}
