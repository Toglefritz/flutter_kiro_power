---
name: flutter-widget-composition
description: Widget composition and layout standards for Flutter UI code. Use when building or changing widget trees: extracting widget classes instead of methods that return widgets, placing shared and screen-specific components, and spacing between widgets with Padding instead of SizedBox.
inclusion: auto
---

# Flutter Widget Composition Standards

These standards cover how widget trees are broken up and spaced. The core Flutter standards are in `flutter-coding-style.md`.


## Avoid Functions Returning Widgets
**❌ Don't do this:**
```dart
Widget _buildHeader() {
  return Container(
    child: Text('Header'),
  );
}
```

**✅ Do this instead:**
```dart
class HeaderWidget extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Text('Header'),
    );
  }
}
```

## Widget Extraction Guidelines
- Extract reusable UI components into separate widget classes
- Place screen-specific widgets in `components/` subdirectories
- Place shared widgets in `lib/components/`
- Prefer composition over inheritance

## Spacing and Layout
- Use `Padding` widgets for creating space between widgets, not `SizedBox`
- `Padding` provides more semantic meaning and better readability
- Use consistent padding values from the `Insets` class when available

**✅ Preferred spacing pattern:**
```dart
Column(
  children: [
    Text('First item'),
    Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: Text('Second item'),
    ),
    Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Text('Third item'),
    ),
  ],
)
```

**❌ Avoid SizedBox for spacing:**
```dart
Column(
  children: [
    Text('First item'),
    const SizedBox(height: 16.0),
    Text('Second item'),
    const SizedBox(height: 8.0),
    Text('Third item'),
  ],
)
```

**❌ Also Avoid Padding without a child for spacing:**
```dart
Column(
  children: [
    Text('First item'),
    const Padding(padding: EdgeInsets.only(bottom: 16.0)),
    Text('Second item'),
    const Padding(padding: EdgeInsets.only(bottom: 16.0)),
    Text('Third item'),
  ],
)
```
