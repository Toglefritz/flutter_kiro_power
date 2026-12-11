---
name: flutter-splendid-cli
description: Uses the splendid_cli command-line tool to create Flutter apps and screens, generate test templates, format comments and code, sort ARB and enum files, and deep clean projects. Use when the user asks to scaffold an app or screen, generate a test file, wrap or format Dartdoc comments, sort localization keys or enum values, or deep clean a Flutter project.
compatibility: Requires the Dart SDK and Flutter SDK on the PATH. The first create or screen run downloads templates from GitHub and caches them in ~/.splendid_cli/bricks/.
---
# Using Splendid CLI

`splendid_cli` is a command-line tool for Flutter projects that follow an MVC structure (Route, Controller, View per screen). It scaffolds code, formats comments, and sorts files.

## Generated Code Is a Starting Point

`create`, `screen`, and `gen-test` write **placeholder content and placeholder comments**. Never leave them as generated.

| Command | Placeholder content to replace |
| --- | --- |
| `create` | A sample home screen (a lamp that toggles on and off), the ARB strings that support it (`lampOn`, `lampOff`), a generic `description` in `pubspec.yaml`, and an app title derived from the project name. |
| `screen <name>` | A demo "pick the matching icon" game in the controller and view, with Dartdoc that describes the game. |
| `screen <name> --blank` | A title and a "Welcome to ..." text in the view, and Dartdoc that says "Add your business logic here". |
| `gen-test` | Generic assertions marked "Placeholder assertion", example comments, a list of test categories that were not written, and "Add mock dependencies here" notes. |

After generating anything:

1. Delete the demo logic, demo strings, and demo ARB keys that the feature does not need.
2. Rewrite every Dartdoc comment and `//` comment so that it describes what the code actually does. A comment about an icon game on a profile screen is wrong, not harmless.
3. Replace placeholder text with real strings in the ARB file, then run `flutter gen-l10n`.
4. Connect the new screen to navigation. The CLI does not do this.
5. Compare the output with the project's own coding conventions and bring it into line. Generated files can differ from them, for example in import paths, constructor syntax, hard-coded strings, theme access, and spacing values. Check the output of the version you are using instead of assuming.
6. Run `dart analyze` (or `flutter analyze`) and fix what it reports before reporting the work as done.

## Check the Installation

```bash
splendid_cli --version
```

If the command is not found, install it and put the pub cache on the PATH:

```bash
dart pub global activate splendid_cli
export PATH="$PATH:$HOME/.pub-cache/bin"
```

In a cloud sandbox, the `flutter-sandbox-setup` skill installs it.

## Commands

Run `splendid_cli <command> --help` for the options of the installed version.

| Task | Command |
| --- | --- |
| New app | `splendid_cli create <name> [--org com.example] [--platforms android,ios,web,windows,macos,linux] [-o <dir>]` |
| Post-create setup | `splendid_cli setup --no-run` (runs `flutter pub get` and `flutter gen-l10n`) |
| New screen | `splendid_cli screen <name> --blank` |
| Test template | `splendid_cli gen-test <dart_file> [--type auto\|widget\|class] [-o <dir>]` |
| Format everything | `splendid_cli format <target> [--line-length 120] [--dry-run]` |
| Format Dartdoc only | `splendid_cli format-dartdoc <target> [--line-length 120]` |
| Format `//` comments only | `splendid_cli format-comments <target> [--line-length 120]` |
| Sort ARB keys | `splendid_cli sort-l10n <dir or .arb file>` |
| Sort enum values | `splendid_cli sort-enum <dart_file>` |
| Deep clean | `splendid_cli deep_clean [project_path]` (`flutter clean`, `pub get`, `gen-l10n`) |
| Template cache | `splendid_cli cache list`, `cache info`, `cache clear --force` |

## Rules for Each Task

### Creating an app or screen
- Prefer `splendid_cli screen` over writing Route, Controller, and View files by hand. Use `--blank` unless the user asks for the demo content, because the demo has more to delete.
- Pass the screen name in snake_case or PascalCase. The CLI converts it.
- Do not pass `--force` unless the user asks. It overwrites existing files, including edits you made.
- Run `splendid_cli setup --no-run`. Without `--no-run`, setup launches the app on a device and does not return.
- Do not run `splendid_cli gui`. It opens an interactive desktop application.
- Check `git status` after generation and tell the user which files were created.

### Generating tests
- Check that the target file exists and that no test exists at the mirrored path under `test/`. Without `--force` the CLI asks before overwriting, which hangs a non-interactive run.
- Treat the result as a scaffold. Run `flutter analyze` on it. The templates in some versions leave unfilled placeholders such as `{className}` or omit the `flutter_test` import, which stops the file from compiling. If the file needs more repair than rewriting, delete it and write the test by hand.
- If the command reports `Failed to load test brick`, the installed copy cannot find its test templates. Do not retry. Write the test by hand and tell the user about the failure.
- Replace every "placeholder" assertion with a real one, and delete test categories that the file does not test.

### Formatting
- Run with `--dry-run` first on a large target, then without it. Commands that take a directory rewrite every Dart file under it.
- Use the project's formatter page width as `--line-length`. It is 120 unless the project's `analysis_options.yaml` says otherwise.
- `format` wraps Dartdoc comments, wraps `//` comments, and then runs `dart format`. It keeps code blocks, lists, and headings in Dartdoc as they are.
- Review `git diff` afterwards. Formatting can touch files that you did not edit. Do not commit unrelated formatting changes with a feature.

### Sorting
- Run `sort-l10n` after adding or editing ARB files, then `flutter gen-l10n`. The command keeps each `@key` metadata entry with its key.
- Run `sort-enum` after adding or editing enum values. It keeps comments on values and handles enhanced enums.

### Cleaning
- Use `deep_clean` when `flutter clean` alone does not fix build or dependency errors. Quit any running app first, because deleting build output under a running app crashes it.

## Reporting

Say which commands ran, which generated files still contain placeholder content, and what the user needs to do next (navigation, strings, tests). Do not describe a generated screen or test as finished while placeholder content remains.
