# Playing in a browser

This fork's browser build runs GT4 Revisited in Chrome or Edge on a computer, from a web page.

## What you need

- Chrome or Edge on a computer, with WebGL2.
- A disc image (`.iso` or `.chd`) that you made from your own copy of the game.

## Starting

1. Open <https://takamorita.github.io/GT4-revisited-plus/>. The first visit reloads the page once.
2. Choose your disc image (**Choose a disc image…**), or drop it on the page: the game starts.

The image is read in the browser, where it is: it is not uploaded anywhere. The page remembers the file for the
next visit, where **Start** opens it again; the browser may ask you to allow it again.

### On your own computer

1. Unzip `gt4r-web.zip` from this fork's [Releases](https://github.com/takamorita/GT4-revisited-plus/releases)
   into a folder of your choice.
2. Start the server for your computer in that folder: `serve-windows-x64.exe`, `serve-macos-arm64`,
   `serve-macos-x64`, `serve-linux-x64` or `serve-linux-arm64`. It opens the browser at
   `http://localhost:8080/` (or the next free port); only this computer can connect. Close its window, or press
   Ctrl+C in it, to stop it.

## Saves and settings

Saves and settings are kept in the browser's storage for the page's site: the GitHub Pages page and your own
`http://localhost:8080/` each have their own. Clearing that site's data deletes them. **Data** on the start page
lists the files the game keeps: **Download** takes a file out, **Upload** puts files into the folder shown.

In the game's menus, a row that reads a file opens the browser's file chooser, and an export is downloaded.
Choosing a folder on the computer (the save folder, a PCSX2 texture pack) is not offered.

## Not tested

- Importing and exporting files from the game's menus, and installing mods.
- Racing wheels and force feedback.
- Online races.

## Speed

Keep the window in front: browsers slow a tab in the background down to a few frames a second.
