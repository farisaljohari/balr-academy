import 'dart:convert';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class ShimmerImage extends StatelessWidget {
  const ShimmerImage({
    super.key,
    required this.imagePath,
    this.fit = BoxFit.cover,
    this.borderRadius = 12,
    this.height,
    this.width,
  });

  final String imagePath;
  final BoxFit fit;
  final double borderRadius;
  final double? height;
  final double? width;

  bool get _isNetwork =>
      imagePath.startsWith('http://') || imagePath.startsWith('https://');

  bool get _isBase64 => imagePath.startsWith('data:image');

  @override
  Widget build(BuildContext context) {
    final img = _isBase64
        ? _buildBase64Image()
        : _isNetwork
            ? Image.network(
                imagePath,
                fit: fit,
                height: height,
                width: width,
                loadingBuilder: (c, child, progress) {
                  if (progress == null) return child;
                  return Container(
                    color: const Color(0xFF1A1A1A),
                    alignment: Alignment.center,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.goldMiddle),
                    ),
                  );
                },
                errorBuilder: (c, e, s) => Container(
                      color: const Color(0xFF2A2A2A),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.broken_image,
                        color: Colors.white54,
                      ),
                    ),
              )
            : Image.asset(
                imagePath,
                fit: fit,
                height: height,
                width: width,
                errorBuilder: (c, e, s) => Container(
                      color: const Color(0xFF2A2A2A),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.broken_image,
                        color: Colors.white54,
                      ),
                    ),
              );

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: img,
    );
  }

  Widget _buildBase64Image() {
    try {
      // Extract base64 string from data URL
      final base64String = imagePath.split(',')[1];
      final bytes = base64Decode(base64String);
      return Image.memory(
        bytes,
        fit: fit,
        height: height,
        width: width,
        errorBuilder: (c, e, s) => Container(
          color: const Color(0xFF2A2A2A),
          alignment: Alignment.center,
          child: const Icon(
            Icons.broken_image,
            color: Colors.white54,
          ),
        ),
      );
    } catch (e) {
      return Container(
        color: const Color(0xFF2A2A2A),
        alignment: Alignment.center,
        child: const Icon(
          Icons.broken_image,
          color: Colors.white54,
        ),
      );
    }
  }
}
