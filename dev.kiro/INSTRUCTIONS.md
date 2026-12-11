# Flutter Development

Conventions and tooling for building Flutter applications.

## What it covers

- Steering
  - `flutter-coding-style`: platform baseline, MVC with Route/Controller/View, `setState` state management, strong typing, widget composition, localization, JSON handling, file organization, and testing.
  - `flutter-official-tooling`: how the official Flutter skills and the Dart MCP server fit under the coding style, and which upstream skills are left out.
  - `flutter-hot-reload`: triggers hot reload after edits under `lib/`.
- Skills from the Flutter team: widget tests, integration tests, widget previews, responsive layouts, layout error fixes, manual JSON serialization, and the `http` package.
- Skill `flutter-splendid-cli`: creates apps and screens, generates test templates, formats comments, and sorts ARB and enum files with `splendid_cli`. It lists the placeholder content that generated code contains and that must be replaced.
- Skill `flutter-sandbox-setup`: installs the Flutter SDK, Dart SDK, and `splendid_cli` in a cloud sandbox so the agent can run `flutter analyze`, `flutter test`, and `flutter gen-l10n`.
- MCP server `dart` (`dart mcp-server`): analyzer diagnostics, symbol lookup, test runner, formatter, pub.dev search, and tools for running apps. It requires `dart` on the PATH.

## Precedence

`flutter-coding-style` overrides code samples in the official skills.
