---
name: flutter-sandbox-setup
description: Checks for and installs the Flutter SDK, Dart SDK, and splendid_cli in a cloud sandbox session (Kiro Web) so the agent can run flutter analyze, flutter test, and flutter gen-l10n. Use at the start of any cloud session, or whenever flutter, dart, or splendid_cli is not found.
compatibility: Linux or macOS sandbox with bash, git, curl, unzip, xz, and network access to github.com, storage.googleapis.com, and pub.dev.
---
## When to use

- At the start of a cloud session, before editing Dart code.
- Any time `flutter`, `dart`, or `splendid_cli` fails with "command not found".
- Not needed on the developer's own machine, where the toolchain is already installed.

## Procedure

1. Run the setup script, which is in this skill's `scripts/` directory, with the project repository as the current directory:

   ```
   bash <path to this skill>/scripts/ensure_flutter.sh
   ```

   Use `--check-only` to report status without installing anything.

2. The script is idempotent. It:
   - checks for `git`, `curl`, `unzip`, and `xz`;
   - probes github.com, storage.googleapis.com, and pub.dev only when a download is needed;
   - shallow-clones Flutter at the tag in `flutter-version` (next to this file) into `$FLUTTER_HOME`
     (default `$HOME/flutter-sdk`);
   - runs `flutter precache --universal`, which fetches the Dart SDK and what `analyze` and `test` need;
   - runs `dart pub global activate splendid_cli` (the executable is named `splendid_cli`);
   - appends the PATH export to `~/.bashrc`;
   - runs `flutter pub get` in every directory with a `pubspec.yaml` within three levels of the repository root.

3. Each shell tool call may start a fresh shell. If `flutter` is not found afterward, prefix commands with:

   ```
   export PATH="$HOME/flutter-sdk/bin:$HOME/.pub-cache/bin:$PATH"
   ```

4. Read the final status lines. `READY` means all three tools are present.

## After a successful setup

Run these from the package directory (the one containing `pubspec.yaml`), in order, and report real results in chat:

```
flutter gen-l10n
dart format .
flutter analyze
flutter test
```

Generated l10n files should come from `flutter gen-l10n`, not hand edits. Check `git status` afterward, because `dart format` and `gen-l10n` can touch files you did not intend to change. Do not commit formatting churn in unrelated files.

## If setup fails

- Do not retry in a loop or try workarounds such as alternate mirrors.
- Report in chat exactly which step failed (missing system tool, unreachable host, clone, precache, or pub get) with the script's message.
- Say in the handoff that nothing was analyzed or tested, and follow the project's own rules for unverified work, if it has any. Do not claim anything was analyzed or tested.
- Blocked network access is the most likely cause. The developer may need to allow github.com, storage.googleapis.com, and pub.dev for the sandbox.

## Changing the Flutter version

Edit `flutter-version` to a tag from https://github.com/flutter/flutter/tags, or set the `FLUTTER_VERSION` environment variable for one run. The version should satisfy the `flutter` and `sdk` constraints in the project's `pubspec.yaml`. An existing install at `$FLUTTER_HOME` is reused as is. Delete that directory to force a reinstall at the new version.

## Notes

- Only analyze and test tooling is installed. Android, iOS, and web build toolchains are not.
- `flutter test` runs headless and needs no display. Visual checks of the running application are still not possible in the sandbox.
- Plugins that need native code (audio, camera, and similar) can fail under `flutter test`. Follow the project's own test conventions for faking them.
