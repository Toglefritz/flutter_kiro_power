---
name: flutter-mvc-architecture
description: MVC architecture, state management, and navigation standards for Flutter screens. Use when creating or changing a screen, route, controller, or view; when adding state or calling setState; or when navigating between screens with Navigator and MaterialPageRoute. Covers *_route.dart, *_controller.dart, and *_view.dart files.
inclusion: auto
---

# Flutter MVC Architecture Standards

These standards cover how screens are structured, how state is managed, and how navigation works. The core Flutter standards are in `flutter-coding-style.md`.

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
