---
name: flutter-official-tooling
description: How to use the official Flutter team skills and the Dart MCP server bundled with this power, and how they rank against this project's conventions. Use when choosing between a bundled skill or Dart MCP tool and the project's own standards, or when running analysis, tests, or formatting through the Dart MCP server.
inclusion: auto
---

# Using the Official Flutter Skills and Dart MCP Server

This power bundles skills and an MCP server from the Flutter team (see `THIRD_PARTY_NOTICES.md`). They are general-purpose and do not know this project's conventions. The Flutter coding standards always win: `flutter-coding-style.md` and its topic documents (`flutter-mvc-architecture.md`, `flutter-widget-composition.md`, `flutter-localization.md`, and `flutter-json-serialization.md`).

## Precedence

- The bundled skills teach their procedure (what to test, which tools to call, how to diagnose). Their code samples have been rewritten to follow the Flutter coding standards. If a sample still differs from the steering document, for example after an upstream skill is added or updated, follow the steering document. Typical differences:
  - `package:flutter/material.dart` imports. Use `package:material_ui/material_ui.dart`.
  - `ClassName(...)` constructors. Use `new(...)` primary constructors.
  - Untyped locals, `final x = ...`. Declare local variable types.
  - Missing Dartdoc comments. Document every declaration.
  - Hard-coded `Text('...')` strings. Use `context.l10n`.
  - `SizedBox` for spacing. Use `Padding`. `SizedBox` is still correct for fixing a layout constraint, as in `flutter-fix-layout-issues`.
  - Helper methods that return widgets. Extract widget classes.
  - Several classes in one file. Use one class per file.
- The upstream skills for layered architecture (MVVM, `provider`, `freezed`), declarative routing (`go_router`), and localization (`AppLocalizations.of(context)!`) are not bundled, because they prescribe patterns the steering forbids. Use MVC with `setState`, direct `MaterialPageRoute` navigation, and `context.l10n` instead.
- If a skill asks for a package the steering rules out (state management packages, JSON code generation), do not add it. Tell the user about the conflict.

## Dart MCP server

The server is configured in `mcp.json` as `dart`, with `dart_format` and `run_tests` enabled in addition to its defaults.

- Prefer `analyze_files` over shell `dart analyze`, and `run_tests` over shell `flutter test`, when the server is connected. Both must still be clean before a change is reported complete.
- Use `dart_format` for formatting. It follows the project's `analysis_options.yaml` (120 columns, preserved trailing commas).
- Use `pub` and `pub_dev_search` to research packages, but the steering decides whether to add one. Do not add a third-party dependency for something a few lines of Dart can do.
- `create_project`, `dart_fix`, and the `flutter_app_lifecycle` tools (`launch_app`, `stop_app`, and others) are off. Ask before enabling them. Template output from `create_project` would not follow the steering.
- `flutter_driver_command` needs `enableFlutterDriverExtension()` in the app. Call it only behind a compile-time define such as `--dart-define=ENABLE_FLUTTER_DRIVER=true`, so release builds never include it. Ask before adding it to a project.
