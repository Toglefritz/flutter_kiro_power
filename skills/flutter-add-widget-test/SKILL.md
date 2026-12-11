---
name: flutter-add-widget-test
description: Implement a component-level test using `WidgetTester` to verify UI rendering and user interactions (tapping, scrolling, entering text). Use when validating that a specific widget displays correct data and responds to events as expected.
---
# Writing Flutter Widget Tests

## Contents
- [Setup & Configuration](#setup--configuration)
- [Core Components](#core-components)
- [Workflow: Implementing a Widget Test](#workflow-implementing-a-widget-test)
- [Interaction & State Management](#interaction--state-management)
- [Examples](#examples)

## Setup & Configuration

Ensure the testing environment is properly configured before authoring widget tests.

1. Add the `flutter_test` dependency to the `dev_dependencies` section of `pubspec.yaml`.
2. Place all test files in the `test/` directory at the root of the project.
3. Suffix all test file names with `_test.dart` (e.g., `widget_test.dart`).

## Core Components

Utilize the following `flutter_test` components to interact with and validate the widget tree:

*   **`WidgetTester`**: The primary interface for building and interacting with widgets in the test environment. Provided automatically by the `testWidgets()` function.
*   **`Finder`**: Locates widgets in the test environment (e.g., `find.text('Submit')`, `find.byType(TextField)`, `find.byKey(Key('submit_btn'))`).
*   **`Matcher`**: Verifies the presence or state of widgets located by a `Finder` (e.g., `findsOneWidget`, `findsNothing`, `findsNWidgets(2)`, `matchesGoldenFile`).

## Workflow: Implementing a Widget Test

Copy the following checklist to track progress when implementing a new widget test.

### Task Progress
- [ ] **Step 1: Define the test.** Use `testWidgets('description', (WidgetTester tester) async { ... })`.
- [ ] **Step 2: Build the widget.** Call `await tester.pumpWidget(...)` to render the UI. Wrap the widget in a `MaterialApp` if it requires inherited theme, directionality, or navigation data. Pass the app's `localizationsDelegates` and `supportedLocales` to that `MaterialApp` if the widget reads localized strings.
- [ ] **Step 3: Locate elements.** Store each `Finder` in a variable declared as `Finder`.
- [ ] **Step 4: Verify initial state.** Use `expect(finder, matcher)` to validate the initial render.
- [ ] **Step 5: Simulate interactions.** Execute gestures or inputs (e.g., `await tester.tap(buttonFinder)`).
- [ ] **Step 6: Rebuild the tree.** Call `await tester.pump()` or `await tester.pumpAndSettle()` to process state changes.
- [ ] **Step 7: Verify updated state.** Use `expect()` to validate the UI after the interaction.
- [ ] **Step 8: Document and run.** Give `main()` a Dartdoc comment, then execute the command it contains.
- [ ] **Step 9: Feedback Loop.** Review test output -> identify failing matchers -> adjust widget logic or test assertions -> re-run until passing.

## Test Code Conventions

- Add a Dartdoc comment (`///`) to `main()` in every test file. It contains a short description of what the tests verify and the exact `flutter test` command that runs that file, in a fenced `bash` block that can be pasted into a terminal.
- Declare an explicit type for every variable, including variables local to a function or closure body (`final Finder textField = ...`). Do not use `var` or rely on inference. Closure parameters, such as `tester` in `testWidgets`, omit their types.
- Mirror the structure of `lib/` under `test/`, so `lib/screens/todo_list/todo_list_route.dart` is tested by `test/screens/todo_list/todo_list_route_test.dart`.

## Interaction & State Management

Apply the following conditional logic based on the type of interaction or state change being tested:

*   **If testing static rendering:** Call `await tester.pumpWidget()` once, then immediately run `expect()` assertions.
*   **If testing standard state changes (e.g., button taps):** 
    1. Call `await tester.tap(finder)`.
    2. Call `await tester.pump()` to trigger a single frame rebuild.
*   **If testing animations, transitions, or asynchronous UI updates:** 
    1. Trigger the action (e.g., `await tester.drag(finder, Offset(500, 0))`).
    2. Call `await tester.pumpAndSettle()` to repeatedly pump frames until no more frames are scheduled (animation completes).
*   **If testing text input:** Call `await tester.enterText(textFieldFinder, 'Input string')`.
*   **If testing items in a dynamic or long list:** Call `await tester.scrollUntilVisible(itemFinder, 500.0, scrollable: listFinder)` to ensure the target widget is rendered before interacting with it.

## Examples

The widget under test follows the Route, Controller, View pattern. Each class is in its own file, and every declaration has a Dartdoc comment. The view reads its tooltip from `context.l10n`, so the test supplies the localization delegates.

**Localized string (`lib/l10n/app_en.arb`):**

```json
{
  "todoListAddTooltip": "Add item",
  "@todoListAddTooltip": {
    "description": "Tooltip for the button that adds an item to the to-do list"
  }
}
```

**Route (`lib/screens/todo_list/todo_list_route.dart`):**

```dart
import 'package:flutter/widgets.dart';

import 'todo_list_controller.dart';

/// Entry point for the to-do list screen.
class TodoListRoute extends StatefulWidget {
  /// Creates the to-do list route.
  const new({super.key});

  @override
  State<TodoListRoute> createState() => TodoListController();
}
```

**Controller (`lib/screens/todo_list/todo_list_controller.dart`):**

```dart
import 'package:flutter/widgets.dart';

import 'todo_list_route.dart';
import 'todo_list_view.dart';

/// Holds the to-do items and handles user actions for [TodoListRoute].
class TodoListController extends State<TodoListRoute> {
  /// Controls the text field in which the user types the next item.
  final TextEditingController textController = TextEditingController();

  /// The to-do items, in the order they were added.
  final List<String> todos = <String>[];

  /// Adds the text in the text field as a new item, then clears the field.
  void onAddPressed() {
    setState(() {
      todos.add(textController.text);
      textController.clear();
    });
  }

  /// Removes the item at [index] after the user dismisses it.
  void onTodoDismissed(int index) {
    setState(() {
      todos.removeAt(index);
    });
  }

  @override
  void dispose() {
    textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TodoListView(this);
}
```

**View (`lib/screens/todo_list/todo_list_view.dart`):**

```dart
import 'package:material_ui/material_ui.dart';

import '../../l10n/context_l10n_extension.dart';
import 'todo_list_controller.dart';

/// Shows the to-do items, a text field for a new item, and a button that adds it.
class TodoListView extends StatelessWidget {
  /// Creates the view for the given [state].
  const new(this.state, {super.key});

  /// The controller that owns the items and handles user actions.
  final TodoListController state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: <Widget>[
          TextField(controller: state.textController),
          Expanded(
            child: ListView.builder(
              itemCount: state.todos.length,
              itemBuilder: (context, index) {
                final String todo = state.todos[index];

                return Dismissible(
                  key: Key('$todo$index'),
                  onDismissed: (_) => state.onTodoDismissed(index),
                  child: ListTile(title: Text(todo)),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: state.onAddPressed,
        tooltip: context.l10n.todoListAddTooltip,
        child: const Icon(Icons.add),
      ),
    );
  }
}
```

**Test (`test/screens/todo_list/todo_list_route_test.dart`):**

````dart
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_app/l10n/app_localizations.dart';
import 'package:my_app/screens/todo_list/todo_list_route.dart';

/// Widget tests for [TodoListRoute].
///
/// Adds an item by typing it and tapping the add button, then swipes the item
/// away and verifies that it is removed.
///
/// Run with:
///
/// ```bash
/// flutter test test/screens/todo_list/todo_list_route_test.dart
/// ```
void main() {
  testWidgets('Add and remove a todo item', (tester) async {
    // 1. Build the widget inside an app that provides localizations.
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: TodoListRoute(),
      ),
    );

    final Finder textField = find.byType(TextField);
    final Finder addButton = find.byType(FloatingActionButton);
    final Finder todoTile = find.byType(ListTile);
    final Finder dismissible = find.byType(Dismissible);
    const Offset swipeRight = Offset(500, 0);

    // 2. Verify initial state.
    expect(todoTile, findsNothing);

    // 3. Enter text into the TextField.
    await tester.enterText(textField, 'Buy groceries');

    // 4. Tap the add button.
    await tester.tap(addButton);

    // 5. Rebuild the widget to reflect the new state.
    await tester.pump();

    // 6. Verify the item was added.
    expect(find.text('Buy groceries'), findsOneWidget);

    // 7. Swipe the item to dismiss it.
    await tester.drag(dismissible, swipeRight);

    // 8. Build the widget until the dismiss animation ends.
    await tester.pumpAndSettle();

    // 9. Verify the item was removed.
    expect(find.text('Buy groceries'), findsNothing);
  });
}
````
