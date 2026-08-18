import 'package:flutter/material.dart';

/// Project-scoped colored label (P4-3, D32). Task payloads embed the compact
/// shape (id/name/color, no projectId), so [projectId] may be empty there.
class Tag {
  final String id;
  final String projectId;
  final String name;
  final String color; // '#RRGGBB'

  Tag({
    required this.id,
    this.projectId = '',
    required this.name,
    required this.color,
  });

  factory Tag.fromJson(Map<String, dynamic> json) {
    return Tag(
      id: json['id'] ?? '',
      projectId: json['projectId'] ?? '',
      name: json['name'] ?? '',
      color: json['color'] ?? '',
    );
  }

  /// '#RRGGBB' → [Color]; falls back to the brand indigo on malformed input
  /// so a bad payload never throws in a build method.
  Color toColor() {
    final hex = color.startsWith('#') ? color.substring(1) : color;
    final value = hex.length == 6 ? int.tryParse(hex, radix: 16) : null;
    return value == null ? const Color(0xFF556AB0) : Color(0xFF000000 | value);
  }
}
