# 52. Keeping amadeOS Up to Date

Debian publishes updates for the software it ships: **security updates** that close holes as soon as they are known, and **stable updates** that fix serious bugs. New versions of the desktop, the amade applications and the games come from the **amadeOS package repository** (chapter 51). amadeOS shows all of them to you and installs them when you say so. It never upgrades to a new Debian release by itself.

## The updates cell

When updates are waiting, the **updates cell** appears in the status slot of the Front Panel: an arrow into a tray with the number of updates. The cell is **red** when security updates are among them. Its tooltip says how many updates wait, for example *5 updates, 2 security*.

Click it for its menu:

| Entry | What it does |
|---|---|
| The first updates | Package, installed version → new version. |
| **Show updates…** | Opens the *Updates* tab of Software. |
| **Install all updates** | Installs everything that waits. |
| **Install security updates only** | Installs the security updates and leaves the rest. |
| **Check now** | Asks the Debian mirror and the amadeOS repository for new updates now; needs no password. |
| **Settings…** | The setting for automatic security updates (below) and whether recommended packages are installed too (chapter 51). |

Installing asks for your password (chapter 50). Then a small window shows what is being installed, with a progress bar; **Details** shows the messages of apt, the program that does the work. **Hide** puts the window away while the installation goes on; *Show progress…* in the cell's menu brings it back. When it is done, the window says *The updates are installed*, and the cell disappears until the next updates arrive.

amadeOS looks for updates once a day by itself, when the computer is on and has a network. The cell needs no network to show them: it reads what that check found, every half hour and whenever something changes.

## The Updates tab

**Show updates…**, or the *Updates* tab in Software (chapter 51), lists every waiting update with the installed and the new version and its source; security updates come first and say *Security update*. Choose one to see what it is.

- Tick the updates you want and press **Install selected**; *Select all* and *Select none* help.
- The ticks are shared with the other tabs of Software: to install updates together with new programs or removals, mark those in their tabs and press **Apply changes** below (chapter 51, *Several changes at once*).
- **Security updates only** installs just those.
- **Software → Check for updates** asks the mirror again.

If nothing waits, the tab says *Your software is up to date* and when it last checked.

## Updates that are held back for a few days

Some distributions, Ubuntu among them, hand out an update to a growing share of computers over a few days instead of to all at once, so that a faulty update reaches only a few before it is stopped. Until it is your computer's turn, such an update is **held back**: apt does not install it, and amadeOS does not count it in the updates cell. `sudo apt update` counts it all the same (*12 packages can be upgraded*), so the terminal can name more updates than the Front Panel.

The *Updates* tab then adds a grey line, for example *12 more updates are held back for now …*; rest the pointer on it to see their names. You need not do anything: when your computer's turn comes, they become ordinary updates and appear in the cell. Debian itself holds nothing back this way.

## Restarting after an update

Most updates take effect when you next start the program. An update of the Linux kernel or of a basic library takes effect only after a restart. Software then shows a bar *Restart the computer to finish the updates* with **Restart now**; the updates cell says so as well. Save your work first; you may also restart later, at a moment that suits you.

An update of Java is different: the desktop and almost all amadeOS programs are written in Java and keep running on the old version, which is still in memory, until they are started again. They keep working, but only a new login brings all of them onto the new version. Software then shows a bar *Java was updated. Log out and back in so that the desktop and its programs use the new version.* Do it when it suits you: *Log Out* (chapter 26), then log in again. Programs you open in the meantime already use the new version.

## Automatic security updates

**Software → Settings…** (or *Settings…* in the updates cell, or the *Updates* page of Settings, chapter 38) has the switch **Install security updates automatically**. Turned on, amadeOS installs security updates once a day in the background, without asking. Other updates still wait for you.

It is off at first, because amadeOS changes nothing without you. Turn it on for a computer that others use, or one you do not look after every week.

!!! switching "Coming from Windows or macOS"
    There are no forced restarts and no updates that install themselves during shutdown. Updates within a Debian release fix problems; they do not change how the desktop looks or works.

!!! sovereignty "Your data"
    Checking for updates downloads the package lists from the Debian mirror and from apt.amadeos.eu, like any other download. It sends no information about your computer beyond what every web request carries, the address of your connection.

## A new Debian release

About every two years Debian publishes a new release; amadeOS is based on Debian 13 *trixie*. Moving to the next release is a bigger step than an update and is not done from the desktop.

!!! planned "Planned"
    How amadeOS moves to the next Debian release will be described here (ROADMAP milestone M16).

## Systems installed from amadeOS 1.0.0

The image of amadeOS 1.0.0 came out before the amadeOS package repository went online, so a system installed from it receives Debian's updates but not amadeOS's. Add the repository once:

1. Open `https://apt.amadeos.eu/amadeos-archive-keyring.deb` in Firefox; it saves the file in your *Downloads* folder.
2. In a terminal:
   ```sh
   sudo apt install ~/Downloads/amadeos-archive-keyring.deb
   sudo apt update
   ```

From then on the updates cell shows amadeOS updates as well. Images after 1.0.0 have the repository from the start.

## New programs arrive with updates

An update brings new versions of the programs you have, and also the programs that a later amadeOS release adds. The package `amadeos-desktop` takes care of that: it holds no program itself, but *recommends* every program, game and system package of amadeOS. When a new release recommends a new program, the next update installs it. The optional games are not among them: they come only when you install them, or all of them with `amadeos-games`, which recommends every game in the same way (chapter 49).

A program you removed stays removed: updates only add what is new in a release, not what you chose to take away. To get a removed program back, install it again in Software.

Systems installed before `amadeos-desktop` existed (amadeOS 1.0.0 and 1.1.0) get it through an update of the desktop session, and with it the programs that came since. Only if you removed the session's recommendations by hand, install it yourself: `sudo apt install amadeos-desktop`.

## In the terminal

```sh
sudo apt update          # fetch the package lists
apt list --upgradable    # what would be updated
sudo apt upgrade         # install the updates
```

`apt list --upgradable` also lists the held-back updates; `sudo apt upgrade` names them under *deferred due to phasing* and leaves them out.

??? hood "Under the hood"
    The daily check is Debian's `apt-daily.timer`, switched on by `/etc/apt/apt.conf.d/10amadeos-periodic` from the package `amadeos-packages` (`APT::Periodic::Update-Package-Lists "1"`; Debian leaves it off). When the lists are missing, as on a new installation, or older than 26 hours, the updates cell fetches them itself with `/usr/libexec/amadeos-packages refresh`, which needs no password, and tries again at most every 6 hours. The updates cell and Software read the result with apt as you; installing runs `/usr/libexec/amadeos-packages upgrade` (or `upgrade --security-only`) through `pkexec`. Security updates are those from `trixie-security`. Both read what `apt-get -s --with-new-pkgs upgrade` would do; the names under *deferred due to phasing* (Ubuntu's phased updates, `Phased-Update-Percentage`) are only shown in Software's note. The automatic setting writes `/etc/apt/apt.conf.d/50amadeos-unattended` and installs `unattended-upgrades` when it is first turned on. An update that needs a restart leaves `/run/reboot-required`. The amadeOS programs start child processes with `-Djdk.lang.Process.launchMechanism=FORK` (in `/etc/amadeos/java/app.options` and `game.options`): Java's own helper for this, `jspawnhelper`, is replaced by a Java update, and a program still running on the old version would then refuse to start any process (*Spawn helper ran into version mismatch*). Software compares the runtime's `lib/modules` before and after an installation to notice a Java update. What was installed is logged in `/var/log/amadeos-packages.log` and `/var/log/apt/history.log`. New programs come as new recommendations of `amadeos-desktop`, which apt installs on an upgrade (`apt-get upgrade --with-new-pkgs`) because they were not recommended before; a recommendation that was already there and is not installed is left alone. This needs `APT::Install-Recommends "true"`, apt's default. The image build switches it off (live-build leaves `/etc/apt/apt.conf.d/00recommends` with `"false"` behind), so the package `amadeos-packages` brings `/etc/apt/apt.conf.d/01amadeos-recommends`, which is read after it and switches it back on. A system installed from an older image gets the file with its next update; that update itself is still worked out with the old setting, and recommendations that `amadeos-desktop` already had before then stay uninstalled. Install such a program by name, for example `sudo apt install git`.
