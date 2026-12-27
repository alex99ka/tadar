# תדר

A study app for one exam, passed between friends as an APK: digital signal processing (MTA,
14221501), mid-February 2027. The whole course in 67 ten-minute lessons, with
crops from the student's own notebook, plots computed from the data, hands-on
graphs, spaced review and the past papers. Hebrew, works offline. Android and
Windows.

Built from the `app-shell` starter. Private: it contains the notebook and the
past papers.

## Install

[Releases](https://github.com/alex99ka/tadar/releases) → the newest APK, from the
phone's browser while signed in to GitHub. Every build is signed with the same
key, so a new one installs over the old and progress stays. Friends get the file from
Settings → share. Progress stays on each device.

On a PC: `tadar-setup-X.Y.Z.exe` from the same page. It needs no administrator and
isn't signed, so Windows warns first: "More info" → "Run anyway".

## Work on it

```sh
flutter pub get
flutter analyze
flutter test          # also draws every screen into build/shots/
python -X utf8 tool/build_shots.py "<course folder>"   # notebook crops
flutter build apk --release --target-platform android-arm64,android-x64
bash tool/build_windows.sh   # the Windows installer, into dist/
```

- `lib/study/content/`: the lessons, one file per chapter. `const` data, LaTeX in raw strings.
- `lib/study/dsp.dart`: the maths behind every plot and every checked answer.
- `lib/study/ask_claude.dart`: the text a question is sent to Claude with. No API.
- `lib/ui/study/notebook.dart`: the squared page and everything drawn on it.
- `lib/core/`: the starter's core. Runs without Firebase until
  `lib/firebase_options.dart` is filled in (`AppConfig.connected`).

The release key is `~/.keystores/tadar.p12`; `android/key.properties` (gitignored) points at it.
