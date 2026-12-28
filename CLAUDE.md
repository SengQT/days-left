# Days Left

Quickshell app: yearly dates with the days left (`DatesPopup.qml`), opened by an invisible button over the clock pill (`ClockButton.qml`).
`ListFile`, `Theme`, `IconButton`, `TextButton`, `Glide`, `Settings` and `motion.mjs` are copies from Pinboard (`~/Projects/pinboard`): a fix in one usually belongs in the other.

- `~/.config/quickshell/days-left` links to `app/`, so a saved edit is live at once.
- The `.mjs` files run in QML and in Node. QML has no object spread and no `matchAll`; `qmllint` does not catch missing methods, so check `qs -c days-left log`.
- A new component goes in its own `.qml` file and in `qmldir`; an inline one breaks the live reload.
- Never open the dates for a test while the user is typing: they take the keyboard. Test a copy with `qs -p <folder>`, `XDG_DATA_HOME` set to a throwaway folder, layer Bottom, no keyboard focus and an empty mask.
- README pictures: an empty workspace and made-up data, never the real lists.
- sakura-dotfiles only has the optional install step, and the line that loads `app/hypr.lua`. Its `sakura-theme` calls the `theme` IPC target, and its `keys` command reads the `-- text` after each bind in `hypr.lua`.
- Memory: drawn by the CPU (`QT_QUICK_BACKEND=software` in `shell.qml`) with one malloc arena (`MALLOC_CONF` in `hypr.lua`). Loading the graphics drivers costs about 100 MB. `MultiEffect` and shaders do not draw in this mode.
- The pop-up moves with `Glide.qml`, at the `fps` in `~/.config/days-left/config.json`. Do not use `NumberAnimation` or `Behavior`: Qt runs those at 62 fps in this mode.
- `ListFile.save` rereads the file before and after writing. Keep both: they protect edits made outside the app and catch a save that failed.
- `test/test-saving` runs the real saving code in Quickshell, offscreen. Node alone misses QML differences, such as its unstable `sort`.
