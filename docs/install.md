# Install the plugin

For drivers. You need SimHub (tested with 9.13.3) and a league that uses PaceLaps.

## 1. Copy the plugin

1. Right-click `PaceLaps-SimHub-<version>.zip`, choose **Properties**, tick **Unblock** and press **OK**. Windows
   marks downloaded files, and SimHub may not load a marked plugin.
2. Unzip it.
3. Close SimHub.
4. Copy `PaceLaps.SimHub.dll` and `PaceLaps.SimHub.Core.dll` into SimHub's folder, usually
   `C:\Program Files (x86)\SimHub`.
5. Start SimHub. It asks about the new plugin: enable it. **PaceLaps** shows up in the left menu.

## 2. Connect it to your car

1. Join your league on the PaceLaps driver page as usual.
2. Copy one of your **overlay URLs** there.
3. In SimHub, open **PaceLaps**, paste it into **Overlay URL** and press **Connect**.

The plugin now gets the same calls as your driver page. **New overlay URLs** or **Turn off** on the driver page
disconnect it; paste a new URL to connect again.

## 3. Show the calls

1. In SimHub's Dash Studio, import one of the overlays from the ZIP's `Overlays` folder: **PaceLaps Card** (the
   default), **Solid** or **Strip**.
2. Turn the overlay on over iRacing.
3. On the PaceLaps page, press **Safety car** or **My penalty** to see a test call for 8 seconds, and **Test sound**
   to check the volume.

After an update, import the overlays again: Dash Studio keeps its own copy. **League branding** on the PaceLaps page
shows your league's name and colour in the Card overlay; turn it off for PaceLaps' own look.

Building your own overlay or LED effect: the properties are under `PaceLapsPlugin` (`properties.md`).

## If something is wrong

| You see | What to do |
| --- | --- |
| "PaceLaps offline" on the overlay | The connection dropped and calls may be missing. The plugin reconnects by itself. |
| Status `signed_out` | The overlay URL was renewed or turned off. Copy a new one from the driver page. |
| No sound | Check the volume on the PaceLaps page and Windows' default output device. |
| PaceLaps missing in the menu | Both DLLs must be in SimHub's folder, unblocked (step 1). Restart SimHub. |
