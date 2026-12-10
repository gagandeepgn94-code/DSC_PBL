// lib/widgets/base64_image_viewer.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class Base64ImageViewer extends StatelessWidget {
  final String base64String;
  final String title;
  final double? height;

  const Base64ImageViewer({
    super.key,
    required this.base64String,
    required this.title,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    if (base64String.isEmpty) {
      return Container(
        height: height ?? 250,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.borderColor),
        ),
        child: const Text(
          "Plot awaiting generation",
          style: TextStyle(color: AppTheme.textMuted),
        ),
      );
    }

    final imageBytes = base64Decode(base64String);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: AppTheme.surfaceAlt,
              border: Border(bottom: BorderSide(color: AppTheme.borderColor)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.fullscreen, color: AppTheme.primary, size: 20),
                  tooltip: 'View Fullscreen',
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => Dialog(
                        backgroundColor: AppTheme.surface,
                        child: InteractiveViewer(
                          child: Image.memory(imageBytes, fit: BoxFit.contain),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          InteractiveViewer(
            panEnabled: true,
            scaleEnabled: true,
            minScale: 0.8,
            maxScale: 4.0,
            child: Container(
              height: height ?? 320,
              color: AppTheme.surface,
              child: Image.memory(
                imageBytes,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
