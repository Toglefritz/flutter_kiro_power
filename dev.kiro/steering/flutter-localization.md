---
name: flutter-localization
description: Localization standards for Flutter apps. Use when adding or changing user-facing text, editing .arb files (lib/l10n/app_en.arb), adding placeholders or plurals, running flutter gen-l10n, or reading strings through context.l10n. User-facing strings are never hard-coded in widgets.
inclusion: auto
---

# Flutter Localization Standards

These standards cover how user-facing text is stored and read. The core Flutter standards are in `flutter-coding-style.md`.


## Use Localizable Strings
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

## ARB File Requirements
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

## Advanced Localization Features

### Placeholders for Variables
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

### Pluralization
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

## Localization Workflow
1. Add new strings to `lib/l10n/app_en.arb`
2. Run `flutter gen-l10n` to generate the localization classes
3. Import the project's `context_l10n_extension.dart` in your widget files
4. Use `context.l10n.stringKey` to access strings. The extension already unwraps the nullable value, so call sites need no `!`

## Best Practices
- Group related strings with consistent prefixes (e.g., `error*`, `button*`, `title*`)
- Keep descriptions clear and include context about usage
- Use meaningful key names that describe the string's purpose
- Test localization by switching device language settings
- Consider text expansion when designing UI layouts for different languages
