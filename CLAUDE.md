# tadar: context

Study app for Alex's DSP exam (default date 14.2.2027). Hebrew RTL. Approved plan:
67 lessons in 11 chapters, spaced review 1/3/7/14 days, 5 past papers, "ask
Claude" export without an API. Built in stages, see TASKS.md.

- **Design: an invested squared notebook** (the user's words), not app cards. The page
  is squares of 28 px: a line of text is one square high (`noteText`), samples sit
  on crossings, `Snap` puts everything back on the lines. The margin holds
  numbers and answer letters. No boxes with rounded corners, no shadows except
  under things stuck on the page. Printed type only: the only handwriting is
  in the notebook crops.
- **Colours are fixed in every lesson**: blue = input, orange = system, plum =
  output. Only `lib/ui/theme.dart` writes colours (a test checks).
- **Course notation wins** over textbook notation: arrow under n=0, F_x[k]
  unnormalised, H_S(f), Arg in (-pi, pi]. The list is in `ask_claude.dart`.
- **Every answer is checked** in `test/answers_test.dart`: right by an independent
  computation, every other option wrong, and every printed equation evaluated
  (`test/tex_value.dart`). A new question without an entry there fails the test.
  In content the right answer is always option 0; the player shuffles.
- **Before writing a lesson, open `docs/material.md`**: it maps every lecture page,
  exercise and exam question to lessons and lists every mistake in the sources with
  the right version. `test/coverage_test.dart` keeps the map and the lesson labels
  whole; `tool/check_material.py` recomputes every number in the material.
- **Inline formulas in Hebrew lines**: Flutter orders them backwards. `Rich` fixes it
  (`test/rich_test.dart`). Always write text with `$...$` through `Rich`.
- A concept in `terms.dart` links itself wherever it appears. Its `example` is required:
  a drawing if it can be drawn, otherwise a small worked example. A graph a lesson
  already has is a shared const (`leakGraph`), not a copy.
- Never call a line "light" or "dark" in the text: dark mode swaps them. "הדהוי / המלא".
- Notebook mistakes are taught right and marked `Mark.fix`.
- `papers.dart` holds the past papers with full solutions; `exam_player.dart` runs the
  three hour clock (`Progress.sitting`, survives a restart) and the self-marking. A new
  solution needs its check in `answers_test.dart` ("the past papers").
- **The repo is public** (asked for 27.12.2026; friends install from it), with the notebook
  crops and the past papers in it: nothing private goes into a commit, a file or
  release notes. The app has no internet permission, so it can't update itself:
  Settings opens the releases page. README links straight to the newest files:
  update both links with every release. Any student may be reading.
- `lib/study/transfer.dart` + `Progress.toFile/parse/merge` move the progress between
  devices by a file. Merging never loses anything; the reminder and a running exam
  clock stay where they are.
- Dr. Boaz Cohen is credited at the end of the home screen and in the README (asked for 27.12.2026). Keep it.
- **Progress leaves the device only in a file the user saves** (decided 27.12.2026): no sign-in, no sync, no
  internet permission, `allowBackup=false`. Trial builds are tagged
  `trial-*`, which doesn't start the release workflow. Never 1.0.0 without "שחרר".
- `lib/study/review.dart` + `progress.dart` hold the spaced review; `reminder.dart`
  books a notification a day until the exam (60 at most) on the device.
- `lib/study/pace.dart` says how the work stands against the plan (all lessons until ten
  days before the exam, then the papers), counted from `Progress.start`, the first day
  the app was opened. Behind means missing this morning, not tonight.
- Windows (`windows/runner/main.cpp`, `installer/app.iss`): one copy at a time;
  Impeller is off because it held the window up for five seconds on every start;
  Windows drops scheduled notifications until the app has shown one by itself
  (`_introduce` in `reminder.dart`). Don't start `tadar.exe` or the installer from
  Claude's own shell: it runs inside Claude's package, so the app gets a private
  registry, private data and Claude's notification identity. Use a Terminal tab.
- No homelab server: reminders are local, `server/` was dropped from the starter.
