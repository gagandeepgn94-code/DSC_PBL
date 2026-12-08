// lib/widgets/base64_image_viewer.dart

import 'dart:convert';
import 'package:flutter/material.dart';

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
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF334155)),
        ),
        child: const Text(
          "Plot awaiting generation",
          style: TextStyle(color: Color(0xFF94A3B8)),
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
            color: const Color(0xFF0F172A),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.fullscreen, color: Color(0xFF38BDF8), size: 20),
                  tooltip: 'View Fullscreen',
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => Dialog(
                        backgroundColor: const Color(0xFF0F172A),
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
              color: const Color(0xFF0F172A),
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
