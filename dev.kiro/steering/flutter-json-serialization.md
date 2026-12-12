---
name: flutter-json-serialization
description: JSON serialization standards for Flutter and Dart model classes. Use when writing or changing a model that is parsed from or converted to JSON: fromJson factory constructors, toJson methods, explicit type casts, and parsing errors. Code generation such as json_serializable is not used.
inclusion: auto
---

# Flutter JSON Serialization Standards

These standards cover how models are converted to and from JSON. The core Flutter standards are in `flutter-coding-style.md`.


## Avoid Code Generation
- Avoid packages like `json_serializable` that generate opaque classes
- Prefer explicit, readable code over generated code
- Keep JSON parsing logic transparent and maintainable

## Use fromJson Factory Constructors
**✅ Preferred pattern:**
```dart
class BrineDevice {
  const new({
    required this.id,
    required this.name,
    required this.saltLevel,
    required this.batteryLevel,
  });

  final String id;
  final String name;
  final double saltLevel;
  final double batteryLevel;

  factory fromJson(Map<String, dynamic> json) {
    return BrineDevice(
      id: json['id'] as String,
      name: json['name'] as String,
      saltLevel: (json['saltLevel'] as num).toDouble(),
      batteryLevel: (json['batteryLevel'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'saltLevel': saltLevel,
      'batteryLevel': batteryLevel,
    };
  }
}
```

## JSON Best Practices
- Always use explicit type casting with `as` operator
- Handle nullable fields appropriately
- Use `toDouble()` for numeric values that should be doubles
- Include both `fromJson` and `toJson` methods for complete serialization
- Validate required fields and throw meaningful errors for missing data
- Document expected JSON structure in class documentation

## Error Handling in JSON Parsing
```dart
factory fromJson(Map<String, dynamic> json) {
  try {
    return BrineDevice(
      id: json['id'] as String? ?? 
          throw ArgumentError('Missing required field: id'),
      name: json['name'] as String? ?? 
          throw ArgumentError('Missing required field: name'),
      saltLevel: (json['saltLevel'] as num?)?.toDouble() ?? 0.0,
      batteryLevel: (json['batteryLevel'] as num?)?.toDouble() ?? 0.0,
    );
  } catch (e) {
    throw FormatException('Failed to parse BrineDevice from JSON: $e');
  }
}
```
