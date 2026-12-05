# SimHub plugin backlog

Spec section: "SimHub plugin specification" (the specification is not public).

## Step 6: proof of concept
Exit: one beta driver uses it in a league race, and the VR question is answered.
- [x] SimHub plugin SDK found and the solution set up (2026-11-12: the SDK ships with SimHub in
      `C:\Program Files (x86)\SimHub\PluginSdk`; `docs/simhub-notes.md`)
- [x] Core: realtime connection (Reverb, Pusher protocol), reconnect and resync from the cursor, clock offset,
      `showAt` scheduling, shown reports, a heartbeat ping a minute; unit tests with a fake clock, server and socket
      (2026-11-12)
- [x] SimHub adapter (net48): properties, events, settings page (paste an overlay URL, kept encrypted for the Windows
      user), tones through SimHub's NAudio, test calls for designing (2026-11-12; `docs/properties.md`)
- [ ] Texts of the settings page in a `.resx` (SimHub's translation editor), once they settle
- [x] Against the development server, without iRacing (2026-11-12, SimHub 9.13.3): the plugin loads and connects,
      four calls (safety car, own penalty, wave around, info) reached SimHub's properties with their tones, test calls
      and test sound work; shown 11 to 14 ms after showAt, none late (the browser and the console client: 6 to 13 ms)
- [x] Dash Studio overlays: three designs built (2026-11-12: Card, the default; Solid; Strip; `tools/PaceLaps.Overlays`,
      `Banner.*`/`Notice.*` properties); checked in SimHub by the user (all three liked; two fixes: text fitted to
      its box, flag calls neutral); league colours checked against test.pacelaps.com. Images for the guides
      (2026-12-04): drawn from the overlay files with the plugin's values onto a cockpit shot, on the website
- [ ] A PaceLaps layer for existing dashboards
- [ ] LED effects profile, tested on a real wheel
- [ ] VR: an overlay URL in OpenKneeboard first, then the plugin's overlay, with a VR driver
- [ ] Phone and tablet dashboards: do plugin properties reach them (low priority)

## Step 7: full plugin
- [ ] Test my screen (web service, 2026-12-05): join the screen's own channel `screen.{id}` from the state snapshot's `channels.screen`, show `screen.test` like a one-off info call with its tone at `showAt`, and report `screen_test_shown` (`POST /api/v1/device/screen-test`, the overlay token's view). Sync the contracts first.
- [ ] All properties from the spec (safety car phase, pit status, sorting target, last personal message, audit view):
      all but the audit view are in (`Procedure.*`, `Race.OnPitRoad`, `Sorting.*`, `Personal.Text`); the audit view
      stays on the driver page until a driver asks for it in the sim. League name and accent (`League.*`) since
      2026-11-26.
- [x] Distinct tone per state (one per kind of call: flag, safety car, penalty, wave around, info, system; as the
      web views play them)
- [x] Install guide for drivers (2026-11-26, `docs/install.md`) and a release ZIP (`scripts/package.ps1`); where
      drivers download it: 0.1.0 released 2026-12-04 (GitHub prerelease, downloads.pacelaps.com/simhub/latest.zip;
      the website doesn't link it yet)

## Always
- [ ] Keep a compatibility list of the SimHub versions the plugin was tested on (README; so far 9.13.3).

## Findings and decisions
- 2026-12-04: a **League branding** switch on the plugin's page (on by default; off, the `League` properties stay
  empty). The Card overlay shows the league's name and accent in its header, else PaceLaps' mark and RACE CONTROL;
  Solid and Strip stay in the call's colour. Checked in SimHub against test.pacelaps.com: name and colour show, the
  switch turns them off. An overlay changed in a release must be imported again in Dash Studio (SimHub keeps its own
  copy).
- 2026-11-12: code namespaces are `PaceLaps.Plugin` and `PaceLaps.Plugin.Core` (the DLLs keep their names): inside a
  `PaceLaps.SimHub` namespace, the XAML compiler's references to SimHub's own types (`SimHub.Plugins.Styles`) resolve
  to ours and fail.
- 2026-11-12: property names say Color, as SimHub does.
- 2026-11-12: sign-in by pasting one of the driver's overlay URLs (not a join link or QR code): the device API
  already accepts the overlay token for everything a device does, so the server needs no change. New overlay URLs or
  Turn off on the driver page disconnect the plugin.
- 2026-11-12: shown reports count under the pasted URL's view (banner, target, audit or full): the server takes the
  view from the overlay token. A view of its own (`simhub`) would need a server change; later, if the lateness
  statistics should tell the plugin apart.
- 2026-11-12: the heartbeat is a clock ping a minute (any device request marks the device as seen; race control counts
  devices seen within 2 minutes as connected); a full measurement every 5 minutes as the web views do.
