import 'package:flutter/foundation.dart';

enum ToolCategory {
  image,
  pdf,
}

enum RecipeAction {
  // Image actions
  compressImage,
  resizeImage,
  convertImage,
  upscaleImage,
  removeBackground,
  
  // PDF actions
  compressPdf,
  protectPdf,
  ocrPdf,
}

class RecipeStep {
  final RecipeAction action;
  final Map<String, dynamic> configuration;
  final String title;

  const RecipeStep({
    required this.action,
    required this.configuration,
    required this.title,
  });

  Map<String, dynamic> toJson() => {
    'action': action.name,
    'configuration': configuration,
    'title': title,
  };

  factory RecipeStep.fromJson(Map<String, dynamic> json) {
    return RecipeStep(
      action: RecipeAction.values.firstWhere((e) => e.name == json['action']),
      configuration: json['configuration'] ?? {},
      title: json['title'] ?? '',
    );
  }
}

class Recipe {
  final String id;
  final String name;
  final String description;
  final List<RecipeStep> steps;
  final bool isBuiltIn;

  const Recipe({
    required this.id,
    required this.name,
    required this.description,
    required this.steps,
    this.isBuiltIn = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'steps': steps.map((s) => s.toJson()).toList(),
    'isBuiltIn': isBuiltIn,
  };

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      steps: (json['steps'] as List).map((s) => RecipeStep.fromJson(s)).toList(),
      isBuiltIn: json['isBuiltIn'] ?? false,
    );
  }

  static List<Recipe> get builtInRecipes => [
    const Recipe(
      id: 'builtin_1',
      name: 'Scan & Secure Document',
      description: 'Applies OCR to a scanned PDF, compresses it, and adds a password.',
      isBuiltIn: true,
      steps: [
        RecipeStep(action: RecipeAction.ocrPdf, configuration: {}, title: 'OCR'),
        RecipeStep(action: RecipeAction.compressPdf, configuration: {'quality': 'recommended'}, title: 'Compress'),
        RecipeStep(action: RecipeAction.protectPdf, configuration: {'password': 'PROMPT_USER'}, title: 'Protect'),
      ],
    ),
    const Recipe(
      id: 'builtin_2',
      name: 'Shrink for Sharing',
      description: 'Resizes image to 1080p and compresses for web sharing.',
      isBuiltIn: true,
      steps: [
        RecipeStep(action: RecipeAction.resizeImage, configuration: {'maxWidth': 1080}, title: 'Resize'),
        RecipeStep(action: RecipeAction.compressImage, configuration: {'quality': 70}, title: 'Compress'),
      ],
    ),
  ];
}
