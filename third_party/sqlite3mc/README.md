# SQLite3 Multiple Ciphers, stored

SQLite with whole-file encryption, as built by the `sqlite3` package of Dart. Decision 0006 keeps the libraries here,
because the package would otherwise download them from GitHub during a build, and the product must build without any
foreign service.

- One folder per version of the `sqlite3` package. The version in use is the one in `pubspec.lock`.
- Files: Windows x64; Android arm, arm64 and x64 (the emulator); Linux x64 (the server).
- Origin: the release of that package version at <https://github.com/simolus3/sqlite3.dart/releases>.
- Hashes: `SHA256SUMS`. They are the ones the package itself carries in `lib/src/hook/asset_hashes.dart`, and its build hook refuses
  a file that does not match them.
- Licences: SQLite is in the public domain; SQLite3 Multiple Ciphers (Ulrich Telle) and the Dart package (Simon
  Binder) are under the MIT licence.

`node scripts/setup.mjs` puts them where the build looks for them. `pubspec.yaml` points the download address of the
package at nothing, so a missing file stops the build.

## Updating

1. Raise `sqlite3` with `dart pub upgrade sqlite3`.
2. Download the five files of the new release into a new folder here and write its `SHA256SUMS`, in the form of the
   existing one. Take the hashes from the package and not from the files.
3. Run `node scripts/setup.mjs`, then the tests. Delete the old folder in the same commit.
