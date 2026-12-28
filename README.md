# Days Left

Birthdays, anniversaries and other yearly dates, with the days left. It pops up every time you open the laptop, so you don't forget them.
For Hyprland, made with [Quickshell](https://quickshell.org).

![An empty desktop with the list of dates at the bottom right](screenshots/desktop.webp)

| The list | Adding a date |
|---|---|
| ![Four dates, the closest first, with the days left and the full date](screenshots/dates.webp) | ![Typing a name and picking the day in the calendar](screenshots/adding.webp) |

## Use

- It pops up at the bottom right with the first window after login or after opening the lid, soonest first.
- Press `Super + D`, or click the date at the bottom right while a window is open, to open it. `Esc` closes it.
- **Add a date**: type what the day is, pick it in the calendar (or with the arrow keys and `Page Up` / `Page Down`), Enter. It repeats every year.
- The bin deletes a date, with an undo until you close it.

## Settings

The pop-up moves at 60 frames per second. For a faster screen, create `~/.config/days-left/config.json`:

```json
{ "fps": 144 }
```

Any whole number from 30 to 240 works. Your screen and Hyprland can still hold it lower. Restart Days Left or log in again after creating the file. Later changes to it work at once.

## With or without a GPU

One version for both. It draws on the processor, so it needs no graphics card or driver, and uses about 30 to 45 MB of memory.

## Install

Needs `quickshell`, Adwaita Sans and JetBrainsMono Nerd Font.

- With [sakura-dotfiles](https://github.com/SengQT/sakura-dotfiles-rework-by-seng): `./install.sh daysleft` in that repo.
- Without: run `./install.sh` here, then add this to `~/.config/hypr/hyprland.lua` and log in again:

```lua
dofile(os.getenv("HOME") .. "/.config/quickshell/days-left/hypr.lua")
```

The clickable area fits the date pill of sakura-dotfiles. Colours come from the current sakura theme, or Pixel Sakura's if there is none.
Your dates are in `~/.local/share/days-left/dates.txt`.
