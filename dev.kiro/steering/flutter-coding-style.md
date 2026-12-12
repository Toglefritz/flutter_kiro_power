---
name: flutter-coding-style
description: Core Flutter 3.50 and Dart 3.14 coding standards for any Flutter or Dart code (.dart files, pubspec.yaml, analysis_options.yaml). Use when writing, editing, or reviewing Dart code: material_ui imports, primary constructors, analyzer and formatter settings, theme and context.l10n access, strong typing, linting, file naming, one class per file, directory structure, and testing. Topic documents cover MVC and navigation, widget composition, localization, and JSON.
inclusion: auto
---

# Flutter and Dart Coding Standards
## Related Standards

These documents extend the core standards for specific topics:

- `flutter-mvc-architecture.md`: Route, Controller, and View structure, `setState` state management, and navigation.
- `flutter-widget-composition.md`: widget classes instead of helper methods, extraction, and spacing.
- `flutter-localization.md`: localized strings, ARB files, and `flutter gen-l10n`.
- `flutter-json-serialization.md`: `fromJson` and `toJson` without code generation.

## Platform Baseline

These standards target Flutter 3.50 and Dart 3.14. New projects set the following in `pubspec.yaml`:

```yaml
environment:
  sdk: ^3.14.0
  flutter: ">=3.50.0"
```

### Material Lives in `material_ui`
- Material Design is no longer part of the framework. Import it with `package:material_ui/material_ui.dart`, never with `package:flutter/material.dart`.
- Add `material_ui` to `dependencies`. Add `cupertino_ui` only if the project needs iOS-style widgets.
- Files that need no Material widgets import the narrowest framework library (`package:flutter/widgets.dart`, `package:flutter/foundation.dart`, `package:flutter/services.dart`).
- To migrate old code, run `dart fix --apply`, which includes the data-driven import fix from the `material_ui` package.

### Constructors Use Primary-Constructor Syntax
- Declare constructors as `const new(...)` or `new(...)`, named constructors as `new name(...)`, and factory constructors as `factory name(...)`. Do not write `ClassName(...)` or `ClassName.name(...)` declarations. `very_good_analysis` flags the old form.
- Every constructor example in this document uses the current form.

### Analyzer and Formatter Configuration
- `analysis_options.yaml` includes `package:very_good_analysis/analysis_options.yaml`.
- The formatter page width is 120 characters, with `trailing_commas: preserve`.
- Relative imports are preferred (`prefer_relative_imports`).
- Local variable types stay explicit, so `omit_local_variable_types` is set to `false`.
- Exclude `build/`, platform folders, and `lib/l10n/app_localizations*.dart` from analysis.

### Theme and Localization Access
- Read theme and strings through `BuildContext` extensions, not through `Theme.of(context)` and `AppLocalizations.of(context)!` at each call site:
  - `context.theme` returns the `ThemeData`.
  - `context.colors` returns the project's `ThemeExtension` of app colors (for example `AppColors`).
  - `context.l10n` returns the non-null `AppLocalizations`.
- Spacing values come from an `Insets` class of named constants, not from number literals.
- Use `color.withValues(alpha: ...)` for transparency. `withOpacity` is deprecated.

## Code Style

### Type Safety and Strong Typing
- All variables must be explicitly typed, including local variables within function bodies
- Never rely on type inference with `var` or `dynamic` unless absolutely necessary
- Use specific types rather than generic types when possible
- Prefer nullable types (`String?`) over dynamic when null values are expected

**✅ Preferred strong typing:**
```dart
void processApplications() {
  final List<Application> applications = getApplications();
  final Map<String, int> statusCounts = <String, int>{};
  final String defaultStatus = 'pending';
  
  for (final Application app in applications) {
    final String status = app.status ?? defaultStatus;
    final int currentCount = statusCounts[status] ?? 0;
    statusCounts[status] = currentCount + 1;
  }
}
```

**❌ Avoid type inference and dynamic:**
```dart
void processApplications() {
  var applications = getApplications(); // Type unclear
  var statusCounts = {}; // Dynamic map
  var defaultStatus = 'pending'; // Could be inferred as String, but be explicit
  
  for (var app in applications) { // Type unclear
    var status = app.status ?? defaultStatus;
    var currentCount = statusCounts[status] ?? 0;
    statusCounts[status] = currentCount + 1;
  }
}
```

### Strong Typing Guidelines
- Declare the full type for collections: `List<String>`, `Map<String, int>`, `Set<Application>`
- Use explicit types for function parameters and return values
- Type cast with `as` operator when necessary, but prefer strong typing to avoid casts
- Use `late` keyword with explicit types for variables initialized after declaration
- Document complex generic types with meaningful names

### Linting
- Follow `very_good_analysis` linting rules
- Prefer single quotes for strings
- Always declare return types
- Use relative imports for local files
- Keep lines within the formatter page width of 120 characters
- Omit parameter types on closure parameters (`avoid_types_on_closure_parameters`). This is the one exception to the explicit-typing rule
- Write collection literals with type arguments (`<Widget>[...]`, `<String, int>{...}`)
- Run `dart format .` and `dart analyze` before considering a change complete

### Documentation
- Document all public classes and methods
- Use `///` for documentation comments
- Include parameter descriptions for complex methods
- Document business logic and architectural decisions

### Error Handling
- Use specific exception types when possible
- Log errors with `debugPrint()` in debug mode
- Implement proper error boundaries in UI
- Handle async operations with try-catch blocks

## File Organization

### Naming Conventions
- Use snake_case for file names
- Use PascalCase for class names
- Use camelCase for variable and method names
- Suffix controller files with `_controller.dart`
- Suffix view files with `_view.dart`
- Suffix route files with `_route.dart`

### Directory Structure
- Group related files in feature directories
- Place shared components in `lib/components/`
- Place business logic in `lib/services/`
- Keep models in `lib/models/`
- Organize by feature, not by file type

### One Class Per File
- Each file must contain exactly one class or enum, regardless of relationship
- The file name should match the class or enum name in snake_case
- This architecture makes maintenance, testing, and code navigation easier
- Only use Dart's `library` directive when the file also declares `part` directives that group related files into a single logical unit. Files without `part` directives must not include a `library` directive.

**✅ Preferred structure for related classes:**
```
lib/services/authentication/models/
├── auth_method.dart         # Contains AuthMethod enum
├── auth_credentials.dart    # Contains AuthCredentials class
└── auth_result.dart         # Contains AuthResult class
```

**✅ Using library directive to group related files:**
```dart
// lib/services/authentication/models/auth_method.dart
part of 'auth_result.dart.dart';

enum AuthMethod { basicAuth, google, apple }
```

```dart
// lib/services/authentication/models/auth_credentials.dart
part of 'auth_method.dart';

class AuthCredentials {
  // Implementation
}
```

```dart
// lib/services/authentication/models/auth_result.dart
library;

part 'auth_method.dart';
part 'auth_credentials.dart';

class AuthResult {
  // Implementation
}
```

**✅ Importing a library:**
```dart
// Import individual files as needed
import '../models/auth_method.dart';
import '../models/auth_credentials.dart';
import '../models/auth_result.dart';
```

**❌ Never put multiple classes in one file:**
```dart
// Don't do this - even for related classes
class AuthCredentials { }
class AuthResult { }
enum AuthMethod { basicAuth, google, apple }
```

### File Naming Rules
- Use snake_case for file names
- File name should reflect the primary class/enum it contains
- For related classes, use a descriptive library name
- Avoid generic names like `models.dart` or `utils.dart`

## Testing

### Test Organization
- Mirror the `lib/` structure in `test/`
- Write unit tests for controllers and services
- Write widget tests for complex UI components
- Use mocking for external dependencies

### Testing Best Practices
- Test business logic in controllers
- Mock Firebase services in tests
- Use `fake_http_client` for HTTP mocking
- Test error scenarios and edge cases
