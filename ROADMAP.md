# amadeOS roadmap

What is open and planned comes first, then a timeline of what has been achieved, newest first. A feature counts as verified only with evidence from the QEMU live image or real hardware; merged work without that evidence is listed under *Waiting for a test*. The detailed notes of each milestone up to 2026-10-24 are in the git history (ROADMAP.md at commit `b58c372`).

Status date: 2026-12-05

## Project direction

amadeOS is a free, European, Java-centred desktop system based on a minimal Debian x86-64 live image, with its own Java window manager, two desktop looks (Horizon with top bar and dock, the default since 1.1.0, and Classic with the CDE-style Front Panel), display manager and applications. Current release: **1.4.3** (2026-12-05). The architectural decisions and rejected alternatives are in [`CONCEPT.md`](CONCEPT.md).

```mermaid
flowchart TD
    subgraph System ["System Layer (systemd / root)"]
        DM["amadeOS Display Manager (Java + PAM)<br>amadeos-dm.service"]
        Xorg["Xorg Server (:0)"]
    end

    subgraph UserSession ["User Session Layer (user: amadeos)"]
        Session["amadeos-session (Supervisor)"]
        WM["amadeOS Window Manager (Java / JNA)<br>Reparenting, Decorations, Moving, Resizing"]
        Panel["amadeOS Desktop Panel (Java Swing)<br>Taskbar, App Menu, Clock, Tray"]
        Apps["Client Applications<br>Swing Apps, xterm, Editors"]
        PowerDlg["Session & Power Dialog<br>Suspend, Hibernate, Logout, Shell, Reboot, Poweroff"]
    end

    DM -->|Starts| Xorg
    DM -->|Authenticates & Spawns| Session
    Session -->|Supervises| WM
    Session -->|Launches| Panel
    Session -->|Launches| Apps
    Panel -->|Triggers| PowerDlg
    Panel -->|Manages via EWMH| WM
    WM -->|Frames & Decorates| Apps
```
## Milestones

| Milestone | Status |
|---|---|
| M0 Reproducible build | Done 2026-10-09 |
| M1 Boot (BIOS and UEFI) · M2 Session launcher · M3 Native X11 · M4 Floating WM · M5 Integrated session · M6 Power and lifecycle · M7 Reparenting and decorations · M8 Front Panel and themes · M9 Java display manager · M10 XDG discovery and .deb apps | Done 2026-10-10 |
| M11 Virtual workspaces and root menu | Done 2026-10-11 |
| M12 Releases and versions | Done 2026-10-25 (1.0.0; 1.1.0 on 2026-11-04; 1.2.0 on 2026-11-07; 1.3.0 on 2026-11-13; 1.4.0 on 2026-11-15; 1.4.1 on 2026-11-29; 1.4.3 on 2026-12-05) |
| M12 Compatibility and security hardening | In progress |
| M13 Application suite | Done 2026-11-05; the rest is under *Later* |
| M14 Installation to disk | In progress: BIOS install verified in QEMU; UEFI and hardware open |
| M15 Updates and software management | Built (with the meta package `amadeos-desktop`), waiting for the QEMU test |
| M16 amadeOS package repository | stable suite online at apt.amadeos.eu, waiting for the QEMU test |

## Open and planned

### Waiting for a test

Merged and installed by `buildDistribution.sh`, but so far only checked under Xvfb or in containers:

- Settings with all its pages (Display, Font, Window, Workspaces, Front Panel, Passwords, Updates, Language, Startup), per-workspace names and backdrops, the seasonal themes.
- Front Panel status slot: network, sound (`pactl`, not yet against PipeWire), battery (not yet on a laptop), Bluetooth (not yet against BlueZ and a real adapter), updates, the second slot; the busy light above EXIT.
- Settings pages Network connections, Sound, Bluetooth and Printers: so far only with fake services under Xvfb; pairing, the sound card profiles and adding a printer need real devices.
- File Manager: USB sticks, memory cards and discs (mount, unmount, Safely Remove through `udisks2`) so far only with a fake drive list under Xvfb; needs a real stick in QEMU (`-device usb-storage`) or on hardware, also with the polkit rules of udisks for the active session. Extract and Compress are tested by unit tests.
- Power (Settings > Power, Suspend/Hibernate in EXIT, lid and power button): only unit tests and pictures under Xvfb; needs logind on a real laptop (lid, battery, suspend and resume, hibernate with swap).
- Horizon look: the choice of look in the login screen's session field, Horizon as the default for new accounts, switching Classic and Horizon in a real session (the panel hand-over through `amadeos-session`), the rounded frames and the shaped dock on real graphics, the top bar's status cells on hardware, Super+Space and the search window's keyboard focus, Super+D and the desktop widgets staying below the windows; the flat programs and the Horizon icons in the dock, menus and File Manager.
- Keyboard Shortcuts and Accessibility: the keys were tested with `xdotool` against the window manager under Xvfb; the pointer sizes, sticky and slow keys and mouse keys need a real keyboard and screen.
- Settings pages Users and Groups, Default Applications and Date and Time (`useradd`/`chpasswd` through polkit, `timedatectl`), Notifications with real programs (Firefox, `notify-send`), the Task Manager on a loaded system.
- Disks: formatting, LUKS encryption and SMART self-tests on a real stick and disk; File Manager network drives against a real NAS (SMB, NFS, WebDAV).
- Terminal with full-screen programs (htop, vim, mc) in the live image; Webcam with a real camera; the Video Player's DVD menu with a real drive.
- The new logo (2026-11-05) in the boot menu, screen saver and Horizon top bar.
- Alt+Tab switcher, clipboard manager, bell through the sound card (Xvfb ignores `xset b`), gnome-keyring unlocked at login.
- Software (M15): the end-to-end test in QEMU — first start loads the package lists, the polkit password window appears, a package gets installed, an update goes through the panel cell.
- Installer (M14): the UEFI path (`run-qemu.sh --uefi`) and installing next to Windows, then the Zephyrus laptop (UEFI, NVMe, Secure Boot with the signed shim).
- Real hardware: an ASUS ROG laptop with two graphics chips (NVIDIA with nouveau) boots the 1.4.3 image into the desktop (2026-12-05). Not tested at all yet: other hardware, graphics acceleration, firmware, WLAN, audio, suspend/resume, several monitors, USB boot.

### Missing for daily use

Gap analysis of 2026-10-31: what a typical desktop has and amadeOS does not yet, in order of priority. Already under way at that date: Users and Groups in Settings, the image editor (merged), Backup & Sync step 2, a webcam application.

1. ~~USB sticks and external disks in the File Manager: `udisks2`, mount, Safely Remove.~~ Built 2026-10-31 (amade-files, see the timeline).
2. ~~Archives: open and create zip and tar files.~~ Built 2026-10-31 in the File Manager (Extract Here, Extract To…, Compress…; also reads 7z).
3. ~~Power: Suspend and Hibernate in the EXIT dialog, an action for the closed lid, a Settings page *Power* (screen off after, suspend after, on battery).~~ Built 2026-10-31 (amadeos-system: EXIT dialog, Settings > Power, lid and power button through logind; test on a real laptop open).
4. ~~Notifications: a daemon for `org.freedesktop.Notifications`, so Firefox, updates, Mailer and Calendar reminders can show pop-ups.~~ Built 2026-10-31 (pop-ups, history, bell, Do not disturb; see the timeline). Calendar, Mailer, Backup, TV and Webcam send through it (calendar #17, mail #15, backup #6, tv #10, webcam #2).
5. ~~Default applications: a Settings page for the program that opens web links, mail, PDFs, pictures, music and videos (`xdg-mime`).~~ Built 2026-10-31 (Settings > Default Applications, `~/.config/mimeapps.list`).
6. ~~Date and time: date and number formats (marked *Planned* on the Language page), network time on or off, setting the time by hand.~~ Built 2026-10-31 (Settings > Date and Time with the time zone, network time, the clock by hand and formats of a region of their own).
7. ~~Task manager / system monitor: processes, CPU and memory graphs, ending a program that hangs (System Information shows only a report).~~ Built 2026-10-31 (amadeos-system #61: `amadeos-taskmanager`, Ctrl+Shift+Esc and Ctrl+Alt+Del, the window manager marks windows that do not respond).
8. ~~Terminal: an own terminal or the decision to keep xterm (see *Later*).~~ Built 2026-11-01: `amade-terminal`, an own terminal with its own emulator (amade-terminal #1); xterm stays in the image for one release.
9. ~~Disk tool: formatting a USB stick, partitions, disk health (SMART).~~ Built 2026-11-01 (amadeos-system #68: `amadeos-disks` with format by use, partitions, check, health with self-tests, write and save disk images; User's Handbook chapter 59).
10. ~~Settings pages *Keyboard shortcuts* and *Accessibility* (larger mouse pointer, high-contrast theme, sticky keys).~~ Built 2026-11-03 (Settings > Keyboard Shortcuts with own commands, the window manager follows `shortcuts.conf`; Settings > Accessibility with two high contrast palettes, white and black pointers in three sizes, sticky, slow, bounce and mouse keys; User's Handbook chapter 33).
11. Firewall: a simple on/off switch with nftables.
12. More network settings: VPN, fixed addresses, hotspot (see *Later*).
13. A fully customizable Front Panel: add, remove and order its cells and controls in Settings > Front Panel (today the cells can only be switched on and off), with optional extra cells such as a CPU and memory graph that opens the Task Manager.

Nice to have: sticky notes, weather, ~~a font viewer~~ (built 2026-11-06, `amade-fontviewer`), maps. ~~A character map~~: built 2026-11-02 as the Special Characters window in the amade programs (Ctrl+Shift+U); a stand-alone one for other programs is still open.

### M12 — Compatibility, security and release hardening

**Releases and versions: done.** Semantic Versioning from Conventional Commits in every repository since 2026-10-25, branches develop/release/main moved by the Promote workflow of [amadeos-ci](https://github.com/amadeos-eu/amadeos-ci) (`check-release-setup.sh` checks them, `check-builds.sh` shows the builds after a Promote); amadeOS 1.0.0, 1.1.0, 1.2.0, 1.3.0 and 1.4.x are released; amade-commons and amade-game-engine also go to Maven Central as `eu.amadeos`.

**Hardening: open.**

- A documented release process: the ISO on the GitHub Release with a `.sha256` file (today uploaded by hand), release manifest (image version, package inputs, checksum, test results), reproducible-build checks, image signing, artifact provenance, rollback and recovery.
- Pin and document the supported Java baseline.
- Test fonts, HiDPI scaling, keyboard layouts, focus and modality, and representative Swing/AWT applications.
- An own Secret Service daemon in Java (D-Bus `org.freedesktop.secrets`, unlocked by the login password, Motif prompt) to replace gnome-keyring and its GTK prompter.
- The WLAN password is passed to `nmcli` as an argument and briefly visible in the process list; a D-Bus client would avoid that.
- Decide whether JNA/libX11 stays or FFM or JNI/XCB is justified; reassess Wayland only after that.
- Display: maximizing per monitor and the panel on the primary monitor (several monitors are one large desktop today).

**Exit criteria:** a documented release process exists, supported hardware and software boundaries are explicit, and another contributor can rebuild and evaluate the image.

### M13 — Application suite (done 2026-11-05)

Every Front Panel slot and the Horizon dock open amadeOS programs, all of them follow the Settings theme, and the gaps of the 2026-10-31 analysis up to item 10 are built. What is left goes on under *Later*.

### Later

Work that is wanted but belongs to no open milestone:

- Network settings: fixed addresses, VPN and a hotspot on the Settings Network page; connections, hidden WLANs and the proxy are there already, the rest is still `nmtui`. A firewall switch (nftables).
- amade-mail: test Gmail OAuth2 and decide whether to ship a datazuul OAuth client; IMAP IDLE with new-mail state in the in-tray; autoconfig (Thunderbird ISPDB, DNS SRV).
- amade-contacts: meeting attendees in the Calendar, CardDAV.
- amade-call: a blurred background in video calls (asked for on 2026-11-07; person segmentation with a small ONNX model, switched on in the settings); calls over the internet (call server and TURN relay on api.amadeos.eu, addresses `name@call.amadeos.eu`).
- amade-imageviewer: map tiles not yet tried against the live tile server.
- amade-writepad: save as HTML (asked for on 2026-11-02): headings, bold and italic, lists, tables and pictures as a web page; written by WritePad itself, or through LibreOffice like DOC.
- A fully customizable Front Panel (item 13 of *Missing for daily use*).

### M14 — Installation to disk

- Shrinking a Windows partition from the installer, the hardware clock in local time next to Windows, disk encryption (LUKS), a separate home partition.
- The login greeter proposes the last user (or the first regular user) instead of `amadeos` on an installed system.
- Language, keyboard and time zone code shared by the installer and the greeter moves to amade-commons.
- Boot menu entry "Install" (`config/bootloaders/isolinux/install.cfg` is still a placeholder).

**Exit criteria:** an installation from the live image boots on a BIOS and a UEFI machine (QEMU and hardware) into the desktop with the chosen language, keyboard, time zone and user, without the live-only parts.

### M15 — Updates and software management

Built: the privileged helper `/usr/libexec/amadeos-packages` (apt through `pkexec`, polkit action `eu.amadeos.packages.manage`), the library module `packages`, the updates cell in the Front Panel, the program **Software** (Updates, Applications, Command line, Libraries; AppStream data; several packages marked in all tabs and applied in one run) and an own Motif polkit agent. Open:

- The QEMU end-to-end test (see *Waiting for a test*).
- ~~An `amadeos-desktop` meta package~~: built 2026-11-04 (#151, system #86); it recommends every package of `repositories.list`, so installed systems get new programs with their next update.
- Offering `dpkg --configure -a` after an interrupted run; no snapshots or rollback yet. Flatpak and Snap are out of scope.

**Exit criteria:** on an installed system a pending Debian security update shows in the Front Panel and can be installed with a progress display, and a GUI and a command-line program can be found, installed and removed in Software; verified in QEMU.

### M16 — amadeOS package repository

**Goal:** amadeOS and the amade applications arrive as updates, not only inside the ISO. All packages are `Architecture: all`; versions and GitHub Releases come from the release branches (see M12). The suites follow the branches: `stable` from main, `testing` from release, `dev` from develop.

- **Online since 2026-10-27:** [apt.amadeos.eu](https://apt.amadeos.eu/), suite `stable` with the last three releases of every repository in `repositories.list`. A workflow in [`amadeos.eu`](https://github.com/amadeos-eu/amadeos.eu) collects the `.deb` files of the GitHub releases every 30 minutes, builds the indexes with `apt-ftparchive` and the AppStream data (DEP-11) with `appstreamcli compose`, signs with an ed25519 subkey (the primary key stays offline) and uploads by rsync to the server.
- The package `amadeos-archive-keyring` (key in `/usr/share/keyrings`, source in `/etc/apt/sources.list.d/amadeos.sources`) is in the image; `build-image.sh` downloads it from the repository. Systems installed from 1.0.0 install it once by hand (User's Handbook, chapter 52).
- Planned: smaller updates through shared library packages ([#176](https://github.com/amadeos-eu/amadeos/issues/176)). Every package ships a fat jar with amade-commons and its other libraries, so one amadeos-system release is 15 packages of about 79 MB together. Library packages `amade-commons` and `amadeos-base` (Debian's own packages where they exist, such as JNA) would leave the program packages with only their own code.
- Open: the suites `testing` (from release) and `dev` (from develop); `postinst` scripts for what image hooks set up today; `build-image.sh` taking the packages of a main build from the repository instead of `config/packages.chroot/`.

**Exit criteria:** publishing a tag of an amade application makes the update appear on an installed system within the check interval.

## Timeline

Newest first. Numbers without a repository name are pull requests in this repository; amadeos-system is abbreviated *system*, amade-commons *commons*.

### 2026-12-11

- Reef, the 22nd game ([`amade-reef-game`](https://github.com/amadeos-eu/amade-reef-game), game engine chapter 80 opening Part VIII *More Action* and `tile.Chain`, system Horizon icon): an underwater arcade shooter, a sea serpent of segments that splits where it is hit, crab, jellyfish, ray and pearl clam, three difficulties, keys, gamepad or mouse; optional like the other games. User's Handbook chapter 49.
- Mahjong, the 21st game ([`amade-mahjong-game`](https://github.com/amadeos-eu/amade-mahjong-game), game engine chapter 12, system Horizon icon): tile solitaire with six own layouts, deals that can always be cleared (built backwards), hints, a shuffle that stays solvable, game numbers and best times per layout; optional like the other games. User's Handbook chapter 49.

### 2026-12-05

- **amadeOS 1.4.3 released** (tag `v1.4.3`, ISO of 2.0 GB, close to GitHub's 2 GiB limit per file; amadeos.eu website PR) with amadeos-system 1.8.1: the first boot on real hardware, an ASUS ROG laptop with an NVIDIA chip, looped in the display manager because Xorg needed more than six seconds. `amadeos-dm` now waits up to 30 s for an answer from Xorg, falls back to modesetting on the boot GPU alone and then to the firmware framebuffer, keeps a log per attempt and stops with a clear message instead of restarting forever (system #135). The image brings the graphics firmware for AMD, Intel and NVIDIA chips (#218). `buildDistribution.sh` also clones the optional games, which the Game Developer's Handbook quotes (#219).

### 2026-11-15

- Music Studio gets six more styles (amade-musicstudio #6): **Heavy Metal**, **Rock**, **Pop**, **Lounge**, **Jazz** and **Reggae**, with five more instruments (distorted guitar, electric guitar, vibraphone, saxophone, upright bass), a rock and a brush drum kit, and swing in eighths for Jazz and Reggae. User's Handbook chapter 46.
- Music Studio grows (amade-musicstudio #3, #4): nine **sung voices** without words (man, woman, child and a choir, *ooh*, *aah* and humming) as instruments; two more parts, **Pad** and **Arpeggio**, that can be switched off; a **filter sweep** and a **tremolo** in time with the piece for every instrument, in waves or once over the whole piece (#5); the sliders **Variety** (parts rest and come back, the drums answer with rolls, fills and crashes) and **Harmony** (suspended, seventh, sixth, ninth, dominant, augmented and diminished chords, the third in the bass); Euclidean rhythms for an extra drum and the arpeggio. Modules have twelve channels when pad or arpeggio play. User's Handbook chapter 46.

### 2026-11-14

- New application [`amade-musicstudio`](https://github.com/amadeos-eu/amade-musicstudio) (#1): **Music Studio** makes music from a style, sliders and chance, without internet and without recordings: eight styles, four parts (melody, chords, bass, drums) with sixteen synthesized instruments and five drum kits, mute, solo and *Keep* per part, beat and sound sliders, variations to listen to and a history; exports WAV, FLAC, OGG, MOD and MIDI with the recipe inside, so every file opens again. Not in the image: installed from Software or with `sudo apt install amade-musicstudio` (`# optional` in repositories.list), then in the Sound & Video drawer; User's Handbook chapter 46.
- New application [`amade-artstudio`](https://github.com/amadeos-eu/amade-artstudio) (#1, #2, system #126): **Art Studio** makes pictures from a style, colours and chance, without internet: 27 styles in four groups (lines, areas, nature, 3D), six palettes or the desktop colours, four sliders, variations and a history; a short recipe gives the same picture at any size, saved as PNG with the recipe inside, exported up to 12 000 pixels a side for posters, or set as the backdrop of the current workspace at once. Not in the image: installed from Software or with `sudo apt install amade-artstudio` (`# optional` in repositories.list), then in the Graphics drawer; User's Handbook chapter 47, Horizon icon (system #129).

### 2026-11-13

- **amadeOS 1.3.0 released** (tag `v1.3.0`, ISO of 1.8 GB, `amadeos-desktop` and `amadeos-games` debs on the GitHub Release; amadeos.eu website PR): Family Tree and Label Printer, the Horizon palettes, a smaller image with only Mines and Solitaire on board (the other 18 games, now with Cruise and Pinball, install from Software or with `amadeos-games`), the shared Java options in `amadeos-java-options` (less memory, programs keep working during a Java update), the daily update check and the fixed Log Out. With it amadeos-system 1.5.0, amade-commons 1.3.0 and amade-game-engine 1.2.0 (also on Maven Central), the first releases 1.0.0 of amade-familytree, amade-labelprinter, amade-cruise-game and amade-pinball-game, amade-audio and amade-pad 1.2.0, and patch releases of the other programs and games.
- After the release: the image build lists `trixie-updates` only once (#200), so apt no longer warns about targets configured twice.

### 2026-11-12

- The image brings only two games, Mines and Solitaire: a smaller ISO that suits an office computer as well. The other eighteen are marked `# optional` in `repositories.list`, are released to apt.amadeos.eu as before and are installed from Software, one by one or all with the new meta package `amadeos-games`; `amadeos-desktop` only suggests them, `buildDistribution.sh --all-games` still builds a full image. User's Handbook chapter 49 and the website's games page say which games come with the image.

### 2026-11-10

- New application [`amade-labelprinter`](https://github.com/amadeos-eu/amade-labelprinter) (#1, commons #108): **Label Printer** prints address labels, shipping labels, name badges and business cards on sheets of many labels, from a catalogue of about seventy sheet sizes or a sheet measured by hand; mail merge from CSV, spreadsheets, vCard files, the Contacts app or a typed list, with filter, sort, copies and a counter; texts, pictures, shapes, barcodes and QR codes with colours; two-sided business cards with crop marks; printing from the first free label of a used sheet, a printer adjustment and a test page, PDF export. In the Text & Office drawer, opens `.label` files, Ghostscript in the image for PDF; User's Handbook chapter 43.
- New application [`amade-familytree`](https://github.com/amadeos-eu/amade-familytree) (#1): **Family Tree** shows and records family trees with hourglass, ancestor, descendant and fan charts, a family sheet and a timeline; it imports and exports GEDCOM 5.5.1, 7.0 and GEDZIP with photos, keeps what it does not know, names relationships in five languages and leaves living and private people out of exports on request. In the Text & Office drawer, opens `.ged` and `.gdz` files; User's Handbook chapter 45, Horizon icon (system PR).

### 2026-11-08

- Cruise, the 20th game ([`amade-cruise-game`](https://github.com/amadeos-eu/amade-cruise-game) #1, game engine #51, system #116): a relaxing pseudo-3D drive through endless landscapes made on the way, with traffic, time of day, weather and life at the roadside; a race against the computer or a second player on a split screen; a garage of three cars; a playlist of the player's own music and tracker modules; the engine's new `drive` package; chapter 61 of the Game Developer's Handbook.
- Pinball, the 19th game ([`amade-pinball-game`](https://github.com/amadeos-eu/amade-pinball-game) #1, game engine #50, system #115): three original tables in perspective with real ball physics, ramps, upper playfields, multiball and modes; the engine's new `pinball` package; Part VII of the Game Developer's Handbook.
- The Audio Station plays tracker modules (MOD, XM, S3M, IT and older formats) through libopenmpt, with title, length and seeking (amade-audio #21, commons #106); `libopenmpt0t64` in the image.

### 2026-11-07

- **amadeOS 1.2.0 released** (tag `v1.2.0`, ISO and `amadeos-desktop_1.2.0_all.deb` on the GitHub Release; amadeos.eu #22): Calls, the Font Viewer, the new logo, login and lock screens in the Horizon look, the Lava Lamp screen saver, and the meta package `amadeos-desktop`, which brings new programs with updates. With it amadeos-system 1.2.0, amade-contacts 1.2.0 (call buttons), amade-bookeditor 1.1.0 (icon toolbar), amade-call and amade-fontviewer 1.0.0, amade-commons and amade-game-engine 1.1.1 (also on Maven Central), and patch releases with the Horizon README pictures for the other programs and games.
- Calls: text chat with kept, encrypted chats, pictures and files in the chat, call links, and Video/Audio/Chat buttons on Contacts cards (amade-call #4, #5, amade-contacts #10, #11, #169, #171, commons #102).
- Handbook pictures open at full size with a click (#170, commons #101, engine #48); Horizon Dark pictures in all handbooks and on the website.

### 2026-11-06

- New application [`amade-call`](https://github.com/amadeos-eu/amade-call) (#1): **Calls**, video and audio calls between amadeOS computers in the local network, straight from computer to computer and end-to-end encrypted (GStreamer WebRTC, TLS 1.3 between the computers' own keys); computers find each other through Avahi, others are called by address; screen sharing and chat in the call, a safety code to compare, a ringing window and missed-call notifications, waiting for calls after login. Horizon icon (system). User's Handbook chapter 44. Calls over the internet (call server and relay on api.amadeos.eu) come later.
- New application [`amade-fontviewer`](https://github.com/amadeos-eu/amade-fontviewer) (#1): the **Font Viewer** lists every font in itself, shows a sample text from 12 to 64 pt, all characters by Unicode block with a search by name or code, the details from the font file (designer, licence, languages) and compares up to six fonts; a double click on a `.ttf`/`.otf` file in the File Manager opens it with **Install** and **Install for All Users** (pkexec helper); default program for font files. Settings > Font gets *Manage Fonts…*, Software a `--search=` option for *Get More Fonts…* (system #92). Free office-compatible fonts in the image: `fonts-liberation`, `fonts-crosextra-carlito`, `fonts-crosextra-caladea`, `fonts-noto-core`. User's Handbook chapter 35.

### 2026-11-05

- **New logo** (#153, system #88, amadeos.eu #14): four flat workspace tiles, "One" in teal, in the boot menu, the default wallpaper, the Floating Logo screen saver, the Horizon top bar's system button (in the accent colour) and on the website.
- **Website in the Horizon look** with a switch to Classic, amadeOS 1.1.0 for download, all applications and the 18 games (amadeos.eu #14).

### 2026-11-04

- **amadeOS 1.1.0 released** (tag `v1.1.0`, ISO on the GitHub Release): the Horizon look, Image Editor, Book Editor, Terminal, Webcam, Task Manager, Disks, Rivet and the new Settings pages since 1.0.0.
- **Horizon is the default look** for accounts that never chose one, and the login screen's session field offers *Classic (CDE)* and *Horizon* (system #74, #82, #142, #148); a power button with Lock screen and the busy light at the right of the top bar (system #72, #138); tooltips in the top bar and dock, the Workspace Menu in the desktop language with *Add Widgets…* (system #76, #79, #83).
- **Meta package `amadeos-desktop`** (#151, system #86) and Software marks several packages and applies them in one run (system #87, #152); the package list loads without a stall (system #81).
- Dark palettes: switched-off buttons, combo boxes and toolbars stay readable in every amade program (commons #87 and one fix per program).
- Audio CDs play smoothly with a safe Stop (amade-audio #18); the Video Player explains libdvdcss for encrypted DVDs (amade-video #18, #149); xdg-user-dirs in the image (#147); the image builds in `/var/tmp` (#141).
- amade-commons 1.1.0 and amade-game-engine on Maven Central as `eu.amadeos` (commons #58, engine #44, #47).

### 2026-11-03

- Video Player: a **DVD menu** with the disc's titles, and the main film starts on insert (amade-video #15, #136).
- Sliders and progress bars in the theme's colours (commons #84).
- Settings **Keyboard Shortcuts** and **Accessibility** (system, commons): the desktop's keys in one list (lock, terminal, File Manager, Settings, Task Manager, search, clipboard history, screenshots, close/maximize/minimize, show desktop, workspaces 1 to 4 and left/right) and own commands; new keys are pressed in a dialog, keys another shortcut has are taken after asking; the window manager grabs the keys from `~/.config/amadeos/shortcuts.conf` and follows a change at once (Ctrl+Alt+V moved there from the clipboard manager). Accessibility: high contrast (white on black, black on white), a white or black pointer in 24, 32 or 48 pixels, sticky, slow and bounce keys, the Shift gestures and mouse keys; the image adds `xkbset` and `dmz-cursor-theme`. User's Handbook chapter 33 and appendix A, developer's handbook chapter 62.

### 2026-11-02

- New application [`amade-bookeditor`](https://github.com/amadeos-eu/amade-bookeditor) (#1, #2): **Book Editor** writes books in a word-processor window and saves valid EPUB 3; it takes over copies of other EPUBs and starts books from ODT and DOCX (#134, #135). The Books typesetter moved into amade-commons (commons #81).
- WritePad: **pictures** with text flow and **tables** (amade-writepad #28, #29; #130, #131).
- Ten **Horizon wallpapers** (system #69, #133).
- WritePad **paragraph styles and headings** (amade-writepad, commons): Normal, Title, Subtitle, Heading 1 to 6, Quote and Code in a style box of the format bar and in *Format → Paragraph Style* (Ctrl+0 to Ctrl+6); Enter after a heading goes on in Normal; *Format → Styles…* (F11) changes a style in the whole document; *Clear Direct Formatting* (Ctrl+M). ODT, DOCX and RTF keep the styles under LibreOffice's and Word's names. User's Handbook chapter 43, developer's handbook chapter 23.
- **Special Characters** (commons, amade-writepad, amade-pad, amade-mail): one window in all amade programs for characters the keyboard lacks: accented letters, quotes and dashes, currency, maths, arrows, Greek, symbols and all of Unicode, with a search by name, by the usual word in the user's language or by code (`U+20AC`); a double click or Enter inserts at the cursor and the window stays open; *Recently used* is shared by all programs. Ctrl+Shift+U in WritePad (*Insert*), the Text Editor (*Edit*) and the Mailer's message window (*Format*); *Smileys and Emoji…* (Ctrl+.) opens it on the emoji, drawn in black and white with `fonts-symbola`, new in the image. User's Handbook chapter 40, developer's handbook chapter 49.

### 2026-11-01

- Settings **Default Applications** and **Date and Time** (system #60, #120, commons #69): the program for web links, mail, PDFs, pictures, music and videos; time zone, network time, the clock by hand and the formats of a region.
- **Disks** (`amadeos-disks`, system #68): the drives with a partition map; formats a USB stick or a card by what it is used with (FAT32, exFAT, ext4, NTFS, or encrypted with a password), creates, deletes, renames, grows and shrinks partitions, checks and repairs, shows the health of NVMe and SATA disks with self-tests, writes `.iso`/`.img`/`.img.xz` images to a stick with checksum and read-back compare and saves a stick as an image. All through udisks and the polkit password dialog; the running system is locked. The File Manager's drive menu has *Format…*; the image adds exfatprogs, ntfs-3g and cryptsetup. User's Handbook chapter 59.
- Horizon look, step 5 (commons, system): the amadeOS programs are **flat in Horizon** (rounded buttons, the default button in the accent colour, fields with an accent ring, slim scroll bars, underlined tabs, plain fonts; `HorizonUI` in amade-commons, switched live with the look, Classic unchanged) and Horizon has its own **icon set** `amadeos-horizon` (new package `amadeos-icons-horizon`: programs, games, groups, places, devices and file types, PNG from 16 to 256 pixels, NsCDE as fallback); each look keeps its own icon theme. User's Handbook chapters 29 and 31, developer's handbook chapter 42. The programs get the flat look with their next amade-commons pin.
- Horizon look, step 4 (system, commons, amade-calendar): **show desktop** with Super+D, the screen button in the top bar, the dock's new right-click menu or Workspace Menu > Window Management (EWMH `_NET_SHOWING_DESKTOP`; windows are hidden, not minimised); **desktop widgets**: the new package `amadeos-widgets` with a gallery, drag and resize, settings per widget; clock, photo frame and to-do note built in, a month widget from the Calendar; applications add widgets through `eu.amadeos.commons.widget`. User's Handbook chapter 29, developer's handbook chapter 70.
- Horizon look, step 3 (system #65): the **search**, opened with Super+Space or the magnifier in the top bar, finds programs, pages of Settings and files in the home folder and works out sums (the result goes to the clipboard). User's Handbook chapter 29 and appendices A, B and E.
- Horizon look, step 2 (system #64, commons #73): the **dock** at the bottom with the favourite and running programs (dot for running, ring for minimised; Keep in dock, Remove from dock, New window, Close), the program drawers, Downloads and Documents with their newest files, and the Trash; minimised windows go into the dock instead of onto the desktop; Settings > Desktop look sets the icon size and the dock's parts. User's Handbook chapter 29.
- Second desktop look **Horizon**, step 1 (system #63, commons #72): Settings > Desktop look switches Classic and Horizon live; Horizon has a top bar (`amadeos-panel-horizon`: system menu with all programs, program name, workspace dots, the Front Panel's status cells, clock), flat window frames with rounded corners and an accent line, Dark and Light schemes with six accent colours and two background pictures. The session swaps the panels without logging out. User's Handbook chapter 29. Planned next: dock with drawers, search, desktop widgets, flat applications, icon set, choice at the login screen.
- New application [`amade-terminal`](https://github.com/amadeos-eu/amade-terminal) (#1): the amadeOS terminal with its own xterm compatible emulator on a pseudo terminal (Java FFM, no native library); tabs, copy and paste (selection and middle click, Ctrl+Shift+C/V), a warning before pasting several lines, find in the scrollback, links, colour schemes. Registered as `x-terminal-emulator`; the Tools drawer, the desktop menu, `Terminal=true` programs and the new Ctrl+Alt+T start it (system #62); `bash-completion` in the image; User's Handbook chapter 42.

### 2026-10-31

- Settings **Users and Groups** (system #55, #110): accounts, passwords, administrators and groups through polkit.
- Image Editor step 2: **painting, text and layers**, saved as OpenRaster (amade-imageeditor #3, #113).
- Task Manager (`amadeos-taskmanager`, system #61): the program windows with their load, Switch To and End Program; all processes as a tree with end, force end, pause, continue and priority; the last minute of processor, memory, network and disk as graphs. Ctrl+Shift+Esc and Ctrl+Alt+Del open it. The window manager pings windows (`_NET_WM_PING`); one that does not answer for 5 seconds gets *(Not Responding)* in its title and a dialog to wait or end it; User's Handbook chapter 59.
- Notifications (system #58, commons #66): `amadeos-session notifications` owns `org.freedesktop.Notifications`, so Firefox, `notify-send` and the amade programs show pop-ups in a corner above the Front Panel; a history of 7 days, a bell with the count of new ones in the status slot, Do not disturb (for a while, on a schedule, while a window is full screen) and Settings → Notifications with a choice per program; the Front Panel announces new updates. amade-commons has the `Notifications` API for the programs; `libnotify-bin` (`notify-send`) in the image; User's Handbook chapter 28.
- File Manager: network drives under *Network* in the folder tree: servers found through Avahi and WS-Discovery, Windows shares (SMB) with workgroup, user and password, NFS, WebDAV, SFTP and FTP through GVfs; the password can stay in the login keyring and shares can connect again at login; *File → Connect to Server…* (amade-files #14); `gvfs-backends` and `gvfs-fuse` in the image (no `wsdd`: not in trixie); User's Handbook chapter 41.
- Power: Suspend and Hibernate in the EXIT window (Hibernate greyed out where logind cannot), Settings page *Power* (screen off and suspend after, on battery and plugged in; lid, power button, low battery warning and action; lock before sleeping), carried out by the session's screen daemon and the window manager through systemd-logind (system #57); User's Handbook chapters 26 and 34.
- New application [`amade-webcam`](https://github.com/amadeos-eu/amade-webcam) (#1): photos with self-timer and bursts, videos with sound (MP4, or WebM), time lapse, five looks, QR codes, the camera's picture controls; a camera light in the Front Panel's status slot while any program uses a camera (system #56); `v4l-utils` in the image; User's Handbook chapters 22 and 46.
- File Manager: USB sticks, memory cards, external disks and discs in the folder tree, mounted when plugged in or chosen, with Unmount and Safely Remove (Eject for discs) through `udisksctl`; archives open by extracting, with Extract Here, Extract To… and Compress… (zip, tar.gz, tar.xz; also reads 7z, tar.bz2, gz, bz2, xz) (amade-files #13); `udisks2` in the image; User's Handbook chapter 41.
- New application [`amade-imageeditor`](https://github.com/amadeos-eu/amade-imageeditor) (#1): crop with aspect ratios, straighten, turn, colours, resize, unlimited undo; saves JPEG, PNG, WebP, TIFF and BMP and keeps or drops camera data and location. The Image Viewer opens the shown picture in it (amade-imageviewer #9); `webp` in the image for WebP saving; User's Handbook chapter 47.

### 2026-10-30

- **The repositories moved to the GitHub organization [amadeos-eu](https://github.com/amadeos-eu)** (#105 to #107 and one PR per repository); the handbooks are online at [docs.amadeos.eu](https://docs.amadeos.eu/); servers are deployed from [`amadeos-devops`](https://github.com/amadeos-eu/amadeos-devops).

### 2026-10-29

- Rivet, the 18th game ([`amade-rivet-game`](https://github.com/amadeos-eu/amade-rivet-game) #1, game engine #40): a first-person shooter in 3D on the engine's new raycaster, with machines rendered from 3D models; Part VI of the Game Developer's Handbook.

### 2026-10-28

- TV searches the ARD media library through the own API [`amadeos-tv-api`](https://github.com/amadeos-eu/amadeos-tv-api) at api.amadeos.eu (amade-tv #7; API 1.0.0 live).

### 2026-10-27

- **amadeOS package repository [apt.amadeos.eu](https://apt.amadeos.eu/)** (M16, amadeos.eu #4 and #5): signed suite `stable` with all 43 packages of 1.0.0 and AppStream data for Software, published every 30 minutes from the GitHub releases; the image brings `amadeos-archive-keyring`, so installed systems get the amade packages as updates.
- Settings: the Network page gets a *Connections* tab (wired, WLAN, hidden networks, details) next to the proxy, and new pages Sound (output, input, test tone, level meter, card profiles), Bluetooth (pairing with an own BlueZ agent) and Printers (driverless printers, default, paper size, two-sided) in a new group *Network and Devices*; a Bluetooth cell in the Front Panel, whose status slot opens a second slot for more than four cells; `bluez` and `libspa-0.2-bluetooth` in the image.

### 2026-10-26

- New applications [`amade-backup`](https://github.com/amadeos-eu/amade-backup) (**Backup & Sync**: encrypted versioned backups with restic, restore, folder sync, a helper that runs them by schedule; #90, #94) and [`amade-news`](https://github.com/amadeos-eu/amade-news) (**News**, a feed reader with a catalogue of European news; #96).
- [`amade-templar-game`](https://github.com/amadeos-eu/amade-templar-game): **The Seal of the Templars**, a point-and-click adventure in three acts (#91; game engine #35 to #37).
- TV records programs from the live stream and has channel groups; `yt-dlp` in the image (amade-tv #3 to #5, #89, #92).
- **One proxy for the desktop** on Settings > Network, followed by Audio, Mail, Image Viewer, TV and News (system #48, commons #49, #93).
- Artillery, the 17th game ([`amade-artillery-game`](https://github.com/amadeos-eu/amade-artillery-game) #1, game engine #38): tanks take turns on breakable ground, with wind and computer players at three levels.

### 2026-10-25

- **amadeOS 1.0.0 released**, with version 1.0.0 of every repository (deb, msi and zip on the GitHub Releases); the ISO followed on 2026-10-27 (#86, #87, #99, amadeos.eu #3).
- New application [`amade-tv`](https://github.com/amadeos-eu/amade-tv): **TV** with live channels and a programme guide (amade-tv #1, #88).

### 2026-10-24

- **Versions and releases:** Semantic Versioning with Conventional Commits, release branches develop/release/main and the Promote workflow (new repository amadeos-ci); amade-calculator is the pilot.
- **Website [www.amadeos.eu](https://www.amadeos.eu/) online:** static pages from [`amadeos.eu`](https://github.com/amadeos-eu/amadeos.eu), deployed to an own server by an Ansible playbook (nginx, Let's Encrypt).
- **Front Panel sound cell** (system #46, #78): volume, mute, output and input device through `pactl`, mouse wheel and middle click.
- **Front Panel battery cell** (system #44, #76): only with a battery; fill colour, bolt on mains, percentage and remaining time.
- **Alt+Tab switcher** (system #45, #77): current workspace, most recently used first, small window previews without a compositor.
- **Halloween and Christmas themes** (system #42, #43, #73, #74): palettes with drawn backdrops.
- Pictures open in the Image Viewer by default (#75).
- Games no longer turn black in fullscreen (game engine #30, all games re-pinned); Blast ignores phantom gamepads (engine #28).

### 2026-10-23

- **Settings replaces the Style Manager** (system #37, #38, commons #21, #54): sidebar, search, compact CDE row; new pages Font, Window, Workspaces, Front Panel, Passwords, Updates, Language, Startup.
- **Display page** (system #39, #62): resolution, refresh rate, rotation, monitor arrangement through `xrandr`, with a 15-second "keep?" countdown; reapplied at login.
- **Workspace names and per-workspace backdrops** (system #36, #53).
- **Busy light above EXIT** (system #41, #70): program start, package installation, disk and network activity.
- **New applications:** [`amade-calculator`](https://github.com/amadeos-eu/amade-calculator) (Basic, Scientific, Programmer; #57), [`amade-imageviewer`](https://github.com/amadeos-eu/amade-imageviewer) (#59), [`amade-pdfviewer`](https://github.com/amadeos-eu/amade-pdfviewer), default for PDF (#61), [`amade-contacts`](https://github.com/amadeos-eu/amade-contacts) with address completion in the Mailer and birthdays in the Calendar (#63, #65), [`amade-books`](https://github.com/amadeos-eu/amade-books), an EPUB and CBZ reader (#64) with 15 public-domain books from [`amadeos-sample-books`](https://github.com/amadeos-eu/amadeos-sample-books) (#71, #72).
- File Manager tree view as the default (amade-files #7, #60).
- Hover Cab, the 15th game (#58).
- LibreOffice Calc, Impress, Draw and Math next to Writer (#69).
- **The User's Handbook is complete** (Parts VI and VII, appendices A to F; #49 to #52, #68).

### 2026-10-22

- **Clipboard manager** (system #34): history in memory only, Ctrl+Alt+V, Tools drawer.
- [`amade-screenshot`](https://github.com/amadeos-eu/amade-screenshot) (#48).
- Application Developer's Handbook in amade-commons: chapters on every application, the commons library and the desktop modules; AppStream metainfo and screenshots for every amade application and game.

### 2026-10-21

- **M15 built:** helper and library (system #18), updates cell (system #19), Software with Updates and catalog tabs and AppStream (system #21 to #23), package lists at first start (system #24), own Motif polkit agent (system #26).
- **Games drawer** with all games installed by default (system #20, #41).
- **User's Handbook** Parts I to V (#42, #45, #46), offline package `amadeos-handbook`, opened from the Help slot.
- gnome-keyring as the Secret Service, unlocked at login (system #28); LibreOffice Writer in the image (#43).

### 2026-10-18 to 2026-10-20

- **Installation to disk (M14):** [`amadeos-installer`](https://github.com/amadeos-eu/amadeos-installer) with a five-language assistant and the `amadeos-install` script; a whole-disk BIOS installation in QEMU boots into the desktop and the new user logs in (#36).
- Java package root `eu.amadeos`, system packages renamed `amadeos-*`, AGENTS.md, plan for M15 and M16 (#37 to #39).
- Game Developer's Handbook and games on [`amade-game-engine`](https://github.com/amadeos-eu/amade-game-engine), from Paddle to Town and the adventure The Seal of the Templars, with Part IV "The Engine Manual".

### 2026-10-16 to 2026-10-17

- The desktop moves to [`amadeos-system`](https://github.com/amadeos-eu/amadeos-system) as one Gradle multi-project with one Debian package per module (#31 to #34), with Print Manager, System Information and Session Diagnostics & Logs; amade-calendar joins the family (#35).
- Network: NetworkManager, WLAN firmware and the network cell in the Front Panel's new status slot; the bell plays through the sound card.

### 2026-10-13 to 2026-10-14

- **Shared library [`amade-commons`](https://github.com/amadeos-eu/amade-commons)** (#13): themes, Motif look-and-feel, XDG directories, keyring and start-up for the desktop and all applications.
- **Style Manager and screen saver** (#14): Color, Backdrop (the 26 original CDE backdrops as package `amadeos-backdrops-cde`), Screen, Keyboard, Mouse, Beep; screen saver daemon with lock.
- NsCDE as the default icon theme (#15); amade-pad and amade-mail in the image; the live image boots and works (boot-tested 2026-10-13).
- README "Digital Sovereignty starts on your desktop" (#16).

### 2026-10-12

- **Security and session hardening (M12, #1 to #12):** PAM-only login, X server with an MIT cookie, no world-writable input devices, console-only Xorg, Debian security archives; a root session worker owning the PAM session; screen lock as its own process with grabs; all Xlib calls on one thread; Gradle tests in CI; licensed under EUPL-1.2. Verified in the QEMU live ISO.

### 2026-10-11

- **M11:** four EWMH virtual workspaces switched from the Front Panel, the Motif root menu on the desktop, window stacking (Shuffle Up/Down).

### 2026-10-10

- **M1 to M10 in one day:** BIOS and UEFI boot verified in QEMU; session launcher with diagnostics; native X11 through JNA claiming the root window; floating WM with click-to-focus, ICCCM and EWMH; integrated session with watchdog; Session & Power dialog; reparenting WM with Motif decorations, move and 8-way resize; CDE Front Panel, desktop icon tiles, theme engine, NsCDE icon packaging, wallpaper on the X root window; Java display manager with PAM greeter (`amadeos-dm.service`); XDG application discovery filling the drawers, `.deb` drop-ins and amade-pad as the first independent application.

### 2026-10-09

- **M0:** a clean checkout builds a Debian 13 (Trixie) live ISO whose SHA-256 checksum verifies.

## Deferred by design

The following are intentionally outside the scope of current milestones:

- replacing the Linux kernel or Debian low-level userland
- a Wayland compositor (reassessed post-M12)
- compositing effects and 3D visual effects (drop shadows, blur, transparency)
- persistence of the live system (installation to disk is M14)
- Secure Boot signing of the live image (an installed system boots with Secure Boot through Debian's signed shim, see M14)
- broad hardware certification
- fully automatic package updates without the user's knowledge (checking and notifying, and installing security updates on request, are M15; the user stays in control)

*(Note: Server-side window decorations, reparenting WM, desktop panel/taskbar, display manager, XDG discovery, and virtual workspaces were originally deferred, but were implemented in milestones M6 through M11).*

## Working agreement for status updates

- A source file or build script is not evidence that its runtime behavior works.
- A successful ISO build is not evidence of BIOS, UEFI, hardware, or Swing compatibility.
- Every completed milestone should record the command, environment, artifact, and observed result.
- When a test is blocked, record the exact error and the next diagnostic action instead of marking the milestone complete.

## Related documentation

- [`README.md`](README.md) — project overview, components and how to build and run them
- [`CONCEPT.md`](CONCEPT.md) — architecture, decisions, alternatives, and risks
- [`CONTRIBUTING.md`](CONTRIBUTING.md) — development environment, build commands, and validation procedure
- [amadeOS User's Handbook](https://docs.amadeos.eu/amadeos/) — the system from the user's side
- [www.amadeos.eu](https://www.amadeos.eu/) — project website
