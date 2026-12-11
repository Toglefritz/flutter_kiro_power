---
name: flutter-build-responsive-layout
description: Use `LayoutBuilder`, `MediaQuery`, or `Expanded/Flexible` to create a layout that adapts to different screen sizes. Use when you need the UI to look good on both mobile and tablet/desktop form factors.
---
# Implementing Adaptive Layouts

## Contents
- [Space Measurement Guidelines](#space-measurement-guidelines)
- [Widget Sizing and Constraints](#widget-sizing-and-constraints)
- [Device and Orientation Behaviors](#device-and-orientation-behaviors)
- [Workflow: Constructing an Adaptive Layout](#workflow-constructing-an-adaptive-layout)
- [Workflow: Optimizing for Large Screens](#workflow-optimizing-for-large-screens)
- [Examples](#examples)

## Space Measurement Guidelines
Determine the available space accurately to ensure layouts adapt to the app window, not just the physical device.

*   **Use `MediaQuery.sizeOf(context)`** to get the size of the entire app window.
*   **Use `LayoutBuilder`** to make layout decisions based on the parent widget's allocated space. Evaluate `constraints.maxWidth` to determine the appropriate widget tree to return.
*   **Do not use `MediaQuery.orientationOf` or `OrientationBuilder`** near the top of the widget tree to switch layouts. Device orientation does not accurately reflect the available app window space.
*   **Do not check for hardware types** (e.g., "phone" vs. "tablet"). Flutter apps run in resizable windows, multi-window modes, and picture-in-picture. Base all layout decisions strictly on available window space.

## Widget Sizing and Constraints
Understand and apply Flutter's core layout rule: **Constraints go down. Sizes go up. Parent sets position.**

*   **Distribute Space:** Use `Expanded` and `Flexible` within `Row`, `Column`, or `Flex` widgets.
    *   Use `Expanded` to force a child to fill all remaining available space (equivalent to `Flexible` with `fit: FlexFit.tight` and a `flex` factor of 1.0).
    *   Use `Flexible` to allow a child to size itself up to a specific limit while still expanding/contracting. Use the `flex` factor to define the ratio of space consumption among siblings.
*   **Constrain Width:** Prevent widgets from consuming all horizontal space on large screens. Wrap widgets like `GridView` or `ListView` in a `ConstrainedBox` or `Container` and define a `maxWidth` in the `BoxConstraints`.
*   **Lazy Rendering:** Always use `ListView.builder` or `GridView.builder` when rendering lists with an unknown or large number of items.

## Device and Orientation Behaviors
Ensure the app behaves correctly across all device form factors and input methods.

*   **Do not lock screen orientation.** Locking orientation causes severe layout issues on foldable devices, often resulting in letterboxing (the app centered with black borders). Android large format tiers require both portrait and landscape support.
*   **Fallback for Locked Orientation:** If business requirements strictly mandate a locked orientation, use the `Display API` to retrieve physical screen dimensions instead of `MediaQuery`. `MediaQuery` fails to receive the larger window size in compatibility modes.
*   **Support Multiple Inputs:** Implement support for basic mice, trackpads, and keyboard shortcuts. Ensure touch targets are appropriately sized and keyboard navigation is accessible.

## Workflow: Constructing an Adaptive Layout

Follow this workflow to implement a layout that adapts to the available `BoxConstraints`.

**Task Progress:**
- [ ] Identify the target widget that requires adaptive behavior.
- [ ] Wrap the widget tree in a `LayoutBuilder`.
- [ ] Build each layout as its own widget class. Do not use private helper methods that return widgets.
- [ ] Extract the `constraints.maxWidth` from the builder callback.
- [ ] Define an adaptive breakpoint as a named, documented constant (e.g., `largeScreenMinWidth = 600`). Do not use unnamed number literals for breakpoints or sizes.
- [ ] **If `maxWidth > largeScreenMinWidth`:** Return a large-screen layout (e.g., a `Row` placing a navigation sidebar and content area side-by-side).
- [ ] **If `maxWidth <= largeScreenMinWidth`:** Return a small-screen layout (e.g., a `Column` or standard navigation-style approach).
- [ ] Run validator -> resize the application window -> review layout transitions -> fix overflow errors.

## Workflow: Optimizing for Large Screens

Follow this workflow to prevent UI elements from stretching unnaturally on large displays.

**Task Progress:**
- [ ] Identify full-width components (e.g., `ListView`, text blocks, forms).
- [ ] **If optimizing a list:** Convert `ListView.builder` to `GridView.builder` using `SliverGridDelegateWithMaxCrossAxisExtent` to automatically adjust column counts based on window size.
- [ ] **If optimizing a form or text block:** Wrap the component in a `ConstrainedBox`.
- [ ] Apply `BoxConstraints(maxWidth: [optimal_width])` to the `ConstrainedBox`.
- [ ] Wrap the `ConstrainedBox` in a `Center` widget to keep the constrained content centered on large screens.
- [ ] Run validator -> test on desktop/tablet target -> review horizontal stretching -> adjust `maxWidth` or grid extents.

## Examples

Each class is in its own file, and every declaration has a Dartdoc comment. Breakpoints and sizes are named constants. Text comes from the app's localized strings.

### Localized string (`lib/l10n/app_en.arb`)

```json
{
  "itemLabel": "Item {index}",
  "@itemLabel": {
    "description": "Label for an item in the constrained list, numbered from zero",
    "placeholders": {
      "index": {
        "type": "int",
        "description": "The position of the item in the list"
      }
    }
  }
}
```

### Adaptive Layout using LayoutBuilder

Demonstrates switching between a mobile and desktop layout based on available width.

**`lib/components/adaptive_layout.dart`**

```dart
import 'package:flutter/widgets.dart';

import 'large_screen_layout.dart';
import 'small_screen_layout.dart';

/// Shows [LargeScreenLayout] when the available width exceeds [largeScreenMinWidth], and [SmallScreenLayout] otherwise.
class AdaptiveLayout extends StatelessWidget {
  /// Creates an adaptive layout.
  const new({super.key});

  /// The width, in logical pixels, above which the large screen layout is used.
  static const double largeScreenMinWidth = 600;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth > largeScreenMinWidth) {
          return const LargeScreenLayout();
        }

        return const SmallScreenLayout();
      },
    );
  }
}
```

**`lib/components/large_screen_layout.dart`**

```dart
import 'package:material_ui/material_ui.dart';

/// A navigation sidebar beside a content area, for wide windows.
class LargeScreenLayout extends StatelessWidget {
  /// Creates the large screen layout.
  const new({super.key});

  /// The width, in logical pixels, of the navigation sidebar.
  static const double sidebarWidth = 250;

  /// The width, in logical pixels, of the divider between the sidebar and the content.
  static const double dividerWidth = 1;

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: <Widget>[
        SizedBox(width: sidebarWidth, child: Placeholder()),
        VerticalDivider(width: dividerWidth),
        Expanded(child: Placeholder()),
      ],
    );
  }
}
```

**`lib/components/small_screen_layout.dart`**

```dart
import 'package:flutter/widgets.dart';

/// A single content area, for narrow windows.
class SmallScreenLayout extends StatelessWidget {
  /// Creates the small screen layout.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}
```

### Constraining Width on Large Screens

Demonstrates preventing a widget from consuming all horizontal space.

**`lib/components/constrained_content.dart`**

```dart
import 'package:material_ui/material_ui.dart';

import '../l10n/context_l10n_extension.dart';

/// A scrolling list centered in the window and limited to [maxContentWidth] for readability.
class ConstrainedContent extends StatelessWidget {
  /// Creates the constrained list.
  const new({super.key});

  /// The maximum width, in logical pixels, of the list.
  static const double maxContentWidth = 800;

  /// The number of items in the list.
  static const int itemCount = 50;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxContentWidth),
          child: ListView.builder(
            itemCount: itemCount,
            itemBuilder: (context, index) {
              return ListTile(
                title: Text(context.l10n.itemLabel(index)),
              );
            },
          ),
        ),
      ),
    );
  }
}
```
