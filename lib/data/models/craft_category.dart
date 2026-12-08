import 'package:flutter/widgets.dart';

class CraftCategory {
  const CraftCategory({
    required this.id,
    required this.name,
    required this.singular,
    required this.icon,
    required this.cover,
    required this.blurb,
    this.isActive = true,
    this.isCustom = false,
  });

  final String id;
  final String name; // plural, e.g. "Cinematographers"
  final String singular; // e.g. "Cinematographer"
  final IconData icon;
  final String cover; // asset path used as tile artwork
  final String blurb;
  final bool isActive;
  final bool isCustom;

  CraftCategory copyWith({String? name, String? singular, bool? isActive}) => CraftCategory(
        id: id,
        name: name ?? this.name,
        singular: singular ?? this.singular,
        icon: icon,
        cover: cover,
        blurb: blurb,
        isActive: isActive ?? this.isActive,
        isCustom: isCustom,
      );
}
