import "package:flutter/material.dart";

class Setting {
  final String title;
  final String description;
  final Widget Function(String title, String description) builder;

  Setting({
    required this.title,
    required this.description,
    required this.builder,
  });
}
