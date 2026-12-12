# Flutter Development

Conventions and tooling for building Flutter applications.

## What it covers

- Steering
  - `flutter-coding-style`: platform baseline, strong typing, linting, file organization, and testing.
  - `flutter-mvc-architecture`: MVC with Route/Controller/View, `setState` state management, and navigation.
  - `flutter-widget-composition`: widget classes instead of helper methods, extraction, and spacing.
  - `flutter-localization`: localized strings, ARB files, and `flutter gen-l10n`.
  - `flutter-json-serialization`: `fromJson` and `toJson` without code generation.
  - `documentation-standards`: general documentation rules, with `documentation-standards-dart`, `-typescript`, and `-sql` for each language.
  - `flutter-official-tooling`: how the official Flutter skills and the Dart MCP server fit under the coding style, and which upstream skills are left out.
  - `flutter-hot-reload`: triggers hot reload after edits under `lib/`.
- Skills from the Flutter team: widget tests, integration tests, widget previews, responsive layouts, layout error fixes, manual JSON serialization, and the `http` package.
- Skill `flutter-splendid-cli`: creates apps and screens, generates test templates, formats comments, and sorts ARB and enum files with `splendid_cli`. It lists the placeholder content that generated code contains and that must be replaced.
- Skill `flutter-sandbox-setup`: installs the Flutter SDK, Dart SDK, and `splendid_cli` in a cloud sandbox so the agent can run `flutter analyze`, `flutter test`, and `flutter gen-l10n`.
- MCP server `dart` (`dart mcp-server`): analyzer diagnostics, symbol lookup, test runner, formatter, pub.dev search, and tools for running apps. It requires `dart` on the PATH.

## Precedence

The `flutter-coding-style` documents (`flutter-coding-style`, `flutter-mvc-architecture`, `flutter-widget-composition`, `flutter-localization`, and `flutter-json-serialization`) override code samples in the official skills.

## Which guide to use

- Creating or changing a screen, route, controller, or view: `flutter-mvc-architecture`, then `flutter-widget-composition`.
- Adding or changing user-facing text: `flutter-localization`.
- Writing a model that is parsed from or sent as JSON: `flutter-json-serialization`.
- Writing or reviewing any Dart code: `flutter-coding-style` and `documentation-standards-dart`.
- Choosing between a bundled official skill or Dart MCP tool and the project's conventions: `flutter-official-tooling`.
- Scaffolding an app or screen, generating tests, or sorting ARB and enum files: skill `flutter-splendid-cli`.
- Working in a cloud session where `flutter` or `dart` is missing: skill `flutter-sandbox-setup`.
