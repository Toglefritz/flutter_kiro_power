---
name: flutter-add-widget-preview
description: Adds interactive widget previews to the project using the previews.dart system. Use when creating new UI components or updating existing screens to ensure consistent design and interactive testing.
---
# Previewing Flutter Widgets

## Contents
- [Preview Guidelines](#preview-guidelines)
- [Preview Parameters](#preview-parameters)
- [Handling Limitations](#handling-limitations)
- [Workflows](#workflows)
- [Examples](#examples)

## Preview Guidelines

Use the Flutter Widget Previewer to render widgets in real-time, isolated from the full application context.

- **Target Elements:** Apply the `@Preview` annotation to top-level functions, static methods within a class, or public widget constructors/factories that have no required arguments and return a `Widget` or `WidgetBuilder`.
- **Prefer Constructors:** Annotate the widget's own constructor when it has no required arguments. This avoids a separate function whose only job is to return a widget. Use a top-level function or static method only when the preview needs arguments the constructor does not take.
- **Imports:** Always import `package:flutter/widget_previews.dart` to access the preview annotations.
- **Custom Annotations:** Extend the `Preview` class to create custom annotations that inject common properties (e.g., custom themes, wrappers, sizes) across multiple widgets.
- **Multiple Configurations:** Apply multiple `@Preview` annotations to a single target to generate multiple preview instances. Alternatively, extend `MultiPreview` to encapsulate common multi-preview configurations.
- **Runtime Transformations:** Override the `transform()` method in custom `Preview` or `MultiPreview` classes to modify preview configurations dynamically at runtime (e.g., building names dynamically based on parameters, which is impossible in a `const` constructor).

## Preview Parameters

The `@Preview` annotation supports the following parameters for tailoring preview environments:

- `name`: A descriptive name for the preview instance.
- `group`: A name used to group related previews together in the previewer.
- `size`: Artificial constraints using a `Size` object.
- `textScaleFactor`: Custom font scale factor.
- `wrapper`: A function that wraps the previewed widget in a specific widget tree (e.g., to inject state or inherited widgets).
- `theme`: A function returning a `PreviewThemeData` subclass instance to provide custom theming with support for sequential theme layering.
- `brightness`: The initial theme `Brightness` (`Brightness.light` or `Brightness.dark`).
- `localizations`: A function applying a localization configuration.

## Handling Limitations

Adhere to the following constraints when authoring previewable widgets, as the Widget Previewer runs in a web environment:

- **No Native APIs:** Do not use native plugins or APIs from `dart:io` or `dart:ffi`. Widgets with transitive dependencies on `dart:io` or `dart:ffi` will throw exceptions upon invocation. Use conditional imports or wrappers to mock or bypass these in preview mode.
- **Asset Paths:** Use package-based paths for assets loaded via `dart:ui` `fromAsset` APIs (e.g., `packages/my_package_name/assets/my_image.png` instead of `assets/my_image.png`).
- **Public Callbacks:** Ensure all callback arguments provided to preview annotations are public and constant to satisfy code generation requirements.
- **Localized Widgets:** A widget that reads localized strings needs the `localizations` parameter, which supplies the app's delegates and supported locales. Without it, the preview fails to find `AppLocalizations`.
- **Code Conventions:** Document every class, constructor, field, and method with Dartdoc comments, declare an explicit type for every variable (including locals in `transform()`), and put one class in each file.
- **Constraints:** Apply explicit constraints using the `size` parameter in the `@Preview` annotation if your widget is unconstrained, as unconstrained widgets default to roughly half the viewport.
- **Build Caching:** The previewer caches builds in a `.widget_preview/` folder in the project root.

## Workflows

### Creating a Widget Preview
Copy and track this checklist when implementing a new widget preview:

- [ ] Import `package:flutter/widget_previews.dart`.
- [ ] Identify a valid target (top-level function, static method, or parameter-less public constructor).
- [ ] Apply the `@Preview` annotation to the target.
- [ ] Configure preview parameters (`name`, `group`, `size`, `textScaleFactor`, `wrapper`, `theme`, `brightness`, `localizations`) as needed.
- [ ] If applying the same configuration to multiple widgets, extract the configuration into a custom class extending `Preview` or `MultiPreview`.

### Interacting with Previews
Follow the appropriate conditional workflow to launch and interact with the Widget Previewer:

**If using a supported IDE (Android Studio, IntelliJ, VS Code with Flutter 3.47+):**
1. Launch the IDE. The Widget Previewer starts automatically.
2. Open the "Flutter Widget Preview" tab in the sidebar.
3. Toggle "Filter previews by selected file" at the bottom left if you want to view previews outside the currently active file.

**If using the Command Line:**
1. Navigate to the Flutter project's root directory.
2. Run `flutter widget-preview start`.
3. View the automatically opened Chrome environment.

**Feedback Loop: Preview Iteration**
1. Modify the widget code or preview configuration.
2. Observe the automatic update in the Widget Previewer.
3. If global state (e.g., static initializers) was modified: Click the global hot restart button at the bottom right.
4. If only the local widget state needs resetting: Click the individual hot restart button on the specific preview card.
5. Review errors in the IDE/CLI console -> fix -> repeat.

## Examples

Each class is in its own file, and every declaration has a Dartdoc comment. The previewed widgets read their text from `context.l10n`, so the previews supply the app's localization delegates through a shared static function.

### Localized strings (`lib/l10n/app_en.arb`)

```json
{
  "submitButtonLabel": "Submit",
  "@submitButtonLabel": {
    "description": "Label for the button that submits a form"
  },
  "contentCardBody": "Content",
  "@contentCardBody": {
    "description": "Placeholder body text shown in the content card"
  }
}
```

### Shared Localization Setup

**`lib/previews/app_preview_localizations.dart`**

```dart
import 'package:flutter/widget_previews.dart';

import '../l10n/app_localizations.dart';

/// Provides the localization settings that every widget preview uses.
class AppPreviewLocalizations {
  /// Returns the app's localization delegates and supported locales.
  ///
  /// This is static and public so that it can be passed to the `localizations` parameter of `@Preview`.
  static PreviewLocalizationsData localizations() {
    return const PreviewLocalizationsData(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
```

### Basic Preview

The annotation is on the widget's constructor, so no helper function is needed.

**`lib/components/submit_button.dart`**

```dart
import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/context_l10n_extension.dart';
import '../previews/app_preview_localizations.dart';

/// A disabled button that shows the localized submit label.
class SubmitButton extends StatelessWidget {
  /// Creates a submit button.
  @Preview(
    name: 'Submit Button',
    group: 'Form Controls',
    localizations: AppPreviewLocalizations.localizations,
  )
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: null,
      child: Text(context.l10n.submitButtonLabel),
    );
  }
}
```

### Custom Preview with PreviewThemeData and Transformation

**`lib/previews/themed_preview.dart`**

```dart
import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import 'custom_theme_data.dart';

/// A [Preview] that applies [CustomThemeData] in the chosen brightness and adds the brightness to the preview name.
final class ThemedPreview extends Preview {
  /// Creates a themed preview annotation.
  const new({
    super.name,
    super.group,
    super.brightness,
    super.localizations,
  });

  /// Builds the theme for this preview.
  ///
  /// This is a method rather than a constant because [transform] runs at runtime, where the restrictions on
  /// annotation values do not apply.
  PreviewThemeData _themeBuilder() => CustomThemeData(brightness: brightness);

  @override
  Preview transform() {
    final Preview originalPreview = super.transform();
    final String themeVariant = switch (brightness) {
      null => 'Responsive',
      final Brightness b => b.name,
    };
    final PreviewBuilder builder = originalPreview.toBuilder();
    final String baseName = originalPreview.name ?? 'Preview';

    builder
      ..name = '$baseName [$themeVariant]'
      ..theme = _themeBuilder;

    return builder.build();
  }
}
```

**`lib/previews/custom_theme_data.dart`**

```dart
import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

/// Applies a Material theme seeded from [seedColor] to a previewed widget.
final class CustomThemeData extends PreviewThemeData {
  /// Creates theme data for the given [brightness].
  ///
  /// When [brightness] is null, the platform brightness is used.
  const new({this.brightness});

  /// The seed color from which the color scheme is generated.
  static const Color seedColor = Color(0xFF009688);

  /// The brightness to apply, or null to follow the platform.
  final Brightness? brightness;

  @override
  Widget apply(BuildContext context, Widget child) {
    final Brightness resolvedBrightness =
        brightness ?? MediaQuery.maybePlatformBrightnessOf(context) ?? Brightness.light;

    return Theme(
      data: ThemeData.from(
        colorScheme: ColorScheme.fromSeed(seedColor: seedColor, brightness: resolvedBrightness),
      ),
      child: child,
    );
  }
}
```

To use it, add a second annotation above the constructor of `SubmitButton`:

```dart
  @ThemedPreview(
    name: 'Themed Submit Button',
    brightness: Brightness.dark,
    localizations: AppPreviewLocalizations.localizations,
  )
```

### MultiPreview Implementation

**`lib/previews/multi_brightness_preview.dart`**

```dart
import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import 'app_preview_localizations.dart';

/// Creates a light mode preview and a dark mode preview from a single annotation.
final class MultiBrightnessPreview extends MultiPreview {
  /// Creates the annotation, naming each preview after [name].
  const new({required this.name});

  /// The base name shown for each generated preview.
  final String name;

  @override
  List<Preview> get previews => const <Preview>[
    Preview(brightness: Brightness.light, localizations: AppPreviewLocalizations.localizations),
    Preview(brightness: Brightness.dark, localizations: AppPreviewLocalizations.localizations),
  ];

  @override
  List<Preview> transform() {
    final List<Preview> transformed = super.transform();

    return transformed.map<Preview>((preview) {
      final PreviewBuilder builder = preview.toBuilder()
        ..group = 'Brightness'
        ..name = '$name - ${preview.brightness!.name}';

      return builder.build();
    }).toList();
  }
}
```

**`lib/components/content_card.dart`**

```dart
import 'package:material_ui/material_ui.dart';

import '../constants/insets.dart';
import '../l10n/context_l10n_extension.dart';
import '../previews/multi_brightness_preview.dart';

/// A card that shows the localized content text.
class ContentCard extends StatelessWidget {
  /// Creates a content card.
  @MultiBrightnessPreview(name: 'Content Card')
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Insets.small),
        child: Text(context.l10n.contentCardBody),
      ),
    );
  }
}
```
