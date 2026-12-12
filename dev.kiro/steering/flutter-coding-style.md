---
name: flutter-coding-style
description: Flutter 3.50 and Dart 3.14 coding standards. Use when writing, editing, or reviewing Flutter or Dart code, including material_ui imports, primary constructors, MVC route/controller/view structure, setState state management, widget composition, navigation, strong typing, one class per file, JSON handling, localization with ARB files, linting, and testing.
inclusion: auto
---

# Flutter and Dart Coding Standards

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

## Architecture Pattern: MVC

This project follows a strict MVC (Model-View-Controller) pattern for all screens:

### Route (Entry Point)
- Each screen has a `*_route.dart` file containing a `StatefulWidget`
- The route's `createState()` method returns the corresponding controller
- Routes are responsible only for defining the screen entry point

```dart
class WelcomeRoute extends StatefulWidget {
  const new({super.key});

  @override
  State<WelcomeRoute> createState() => WelcomeController();
}
```

### Controller (Business Logic)
- Controllers extend `State<RouteWidget>` and handle all business logic
- Controllers manage state and call `setState()` to trigger UI updates
- All event handlers and data manipulation logic belongs in controllers
- Controllers pass themselves to views for access to state and methods

```dart
class WelcomeController extends State<WelcomeRoute> {
  // State variables
  late BrineDevice selectedDevice;

  // Event handlers
  void onDeviceSelected(BrineDevice device) {
    setState(() {
      selectedDevice = device;
    });
  }

  @override
  Widget build(BuildContext context) => WelcomeView(this);
}
```

### View (Presentation)
- Views are `StatelessWidget` classes that handle only UI presentation
- Views receive the controller as a parameter for accessing state and methods
- Views should be "dumb" and purely declarative
- No business logic should exist in view classes

```dart
class WelcomeView extends StatelessWidget {
  const new(this.state, {super.key});

  final WelcomeController state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // UI only - no business logic
    );
  }
}
```

## State Management

### Primary Pattern: setState()
- Use `setState()` as the primary state management mechanism
- Controllers call `setState()` to trigger UI rebuilds
- Avoid complex state management solutions (Provider, Bloc, Riverpod, etc.)
- Keep state management simple and predictable

### State Organization
- Declare state variables as instance variables in controllers
- Initialize state in `initState()` when needed
- Use `late` keyword for variables that will be initialized before first use

## Widget Composition

### Avoid Functions Returning Widgets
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

### Widget Extraction Guidelines
- Extract reusable UI components into separate widget classes
- Place screen-specific widgets in `components/` subdirectories
- Place shared widgets in `lib/components/`
- Prefer composition over inheritance

### Spacing and Layout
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

## Navigation

### Use MaterialApp Navigator
- Use the Navigator provided by MaterialApp
- Avoid named routes in favor of direct route construction
- Use `MaterialPageRoute` for standard transitions

**✅ Preferred navigation pattern:**
```dart
await Navigator.push(
  context,
  MaterialPageRoute<void>(
    builder: (BuildContext context) => const TargetRoute(),
  ),
);
```

**❌ Avoid named routes:**
```dart
// Don't use this pattern
Navigator.pushNamed(context, '/target');
```

### Navigation Best Practices
- Use `pushReplacement` when the current screen should not be accessible via back button
- Pass data through constructor parameters rather than route arguments
- Handle navigation in controllers, not views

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

## JSON Handling

### Avoid Code Generation
- Avoid packages like `json_serializable` that generate opaque classes
- Prefer explicit, readable code over generated code
- Keep JSON parsing logic transparent and maintainable

### Use fromJson Factory Constructors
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

### JSON Best Practices
- Always use explicit type casting with `as` operator
- Handle nullable fields appropriately
- Use `toDouble()` for numeric values that should be doubles
- Include both `fromJson` and `toJson` methods for complete serialization
- Validate required fields and throw meaningful errors for missing data
- Document expected JSON structure in class documentation

### Error Handling in JSON Parsing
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

## Localization and Internationalization

### Use Localizable Strings
- Never hard-code strings directly in widgets
- All user-facing text must come from the generated `AppLocalizations`, read through `context.l10n`
- Add strings to `lib/l10n/app_en.arb`
- Generate localizable strings using `flutter gen-l10n`

**✅ Preferred localization pattern:**
```dart
// In widget
Text(context.l10n.welcomeMessage)

// In app_en.arb
{
  "welcomeMessage": "How can I help you today?",
  "@welcomeMessage": {
    "description": "A message welcoming the user to the app"
  }
}
```

**❌ Never hard-code strings:**
```dart
// Don't do this
Text('How can I help you today?')
```

### ARB File Requirements
- Every string must include a description using the `@` prefix
- Use descriptive key names that indicate the string's purpose
- Include context about where and how the string is used

**✅ Required ARB format:**
```json
{
  "buttonSave": "Save",
  "@buttonSave": {
    "description": "Label for the save button in forms"
  },
  "errorNetworkConnection": "Unable to connect to the server. Please check your internet connection.",
  "@errorNetworkConnection": {
    "description": "Error message shown when network connection fails"
  }
}
```

### Advanced Localization Features

#### Placeholders for Variables
```json
{
  "welcomeUser": "Welcome back, {userName}!",
  "@welcomeUser": {
    "description": "Personalized welcome message for returning users",
    "placeholders": {
      "userName": {
        "type": "String",
        "description": "The user's display name"
      }
    }
  }
}
```

```dart
// Usage in widget
Text(context.l10n.welcomeUser(user.name))
```

#### Pluralization
```json
{
  "itemCount": "{count, plural, =0{No items} =1{1 item} other{{count} items}}",
  "@itemCount": {
    "description": "Shows the number of items in a list",
    "placeholders": {
      "count": {
        "type": "int",
        "description": "The number of items"
      }
    }
  }
}
```

```dart
// Usage in widget
Text(context.l10n.itemCount(items.length))
```

### Localization Workflow
1. Add new strings to `lib/l10n/app_en.arb`
2. Run `flutter gen-l10n` to generate the localization classes
3. Import the project's `context_l10n_extension.dart` in your widget files
4. Use `context.l10n.stringKey` to access strings. The extension already unwraps the nullable value, so call sites need no `!`

### Best Practices
- Group related strings with consistent prefixes (e.g., `error*`, `button*`, `title*`)
- Keep descriptions clear and include context about usage
- Use meaningful key names that describe the string's purpose
- Test localization by switching device language settings
- Consider text expansion when designing UI layouts for different languages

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