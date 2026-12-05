# 51. Installing and Removing Software

amadeOS is built on Debian, and Debian offers tens of thousands of programs, all free software, all checked and built by the Debian project. **Software** finds, installs and removes them. Open it from the Tools drawer (*amadeOS Software*) or with `amadeos-software` in a terminal.

![Software, with the programs of amadeOS found by the search](images/51/software.jpg)

## Finding software

The window has four tabs, each for one kind of software:

| Tab | What it lists |
|---|---|
| **Applications** | Programs with a window, sorted into groups on the left: Audio & Video, Development, Education, Games, Graphics, Internet, Office, Science, System, Utilities and Other. |
| **Command line** | Programs for the terminal, such as `htop` or `ffmpeg`. |
| **Other** | Everything else: fonts, documentation, drivers, data. |
| **Libraries** | Code that programs use. Shown only with *Show libraries*; libraries come and go with the programs that need them, so you rarely install one yourself. |

The **Search** field searches all tabs at once, by name and description; the tabs show how many packages each holds. The list next to it chooses between **All software** and **Installed only**. The number after each group says how many of its programs match.

Click a program to see its description on the right: its name and summary, whether it is installed and in which version, how much it downloads and how much room it takes, a link to its home page and, for many applications, a screenshot.

## Installing and removing

1. Choose the program in the list.
2. Click **Install** (or **Remove** for an installed program).
3. If the program brings other packages, the ones it needs and the ones it recommends, Software lists them and asks; the same when removing it would remove others that need it.
4. Type your password in the *Authentication Required* window (chapter 50).

A progress bar shows the download and the installation. **Details** at the bottom shows what the package system is doing, line by line. A new application appears in its Front Panel drawer by itself (chapter 22).

If another program is installing software at the same time, Software says *Another program is installing software right now* and does nothing; try again a moment later.

## Several changes at once

Every list in Software has a check box in front of each package, and the ticks count across all tabs. Tick a few applications, a command-line tool in the next tab and the updates you want, then install everything in one go, with one password:

1. Tick the packages. The tick means what fits the package: a program that is not installed is marked *To be installed*, one with a waiting update *To be updated*, an installed one *To be removed*. The *Status* column says it, a removal in red.
2. For another choice, right-click the package: **Mark for installation**, **Mark for update**, **Mark for removal** or **Unmark**. The space bar ticks or unticks the chosen package.
3. A bar above the progress bar counts what is marked, for example *4 packages are marked: 2 to install, 1 to update, 1 to remove*. **Clear marks** starts again.
4. Press **Apply changes** (or **Software → Apply changes**, Ctrl+Enter). Software lists what it will install, update and remove, and what else comes with it, such as packages a program needs. Press **OK** and type your password once.

All of it runs as one installation, so the package system works out the dependencies of everything together. The ticks of the *Updates* tab (chapter 52) are the same marks: waiting updates are ticked from the start, and an update you untick in the *Updates* tab is unticked in the catalog too.

## Recommended packages

Many packages *recommend* others: packages that most people want with them, though the program also starts without them, such as plug-ins, documentation or spelling dictionaries. Some packages consist only of recommendations: `amadeos-games` holds no game itself but recommends every game of amadeOS (chapter 49).

**Software → Settings…** has the switch **Install recommended packages**. It is on from the start, so installing a program also installs what it recommends, and installing `amadeos-games` brings all the games. Software lists these packages before it installs anything, as *Installing X also installs …*. Turn the switch off to get only the program and what it strictly needs; the setting is yours alone and is kept in `~/.config/amadeos/software.conf`.

!!! note
    The amadeOS image itself is built without recommended packages, to stay small. Once installed, amadeOS installs them like Debian does, in Software and with apt in a terminal (`/etc/apt/apt.conf.d/01amadeos-recommends`, chapter 52). The switch in Software decides for what you install there, whatever apt's setting says; in a terminal, `sudo apt install --no-install-recommends PACKAGE` leaves them out.

!!! tip
    Removing a program keeps its settings files in the system and your own files in your home folder. Installing it again brings it back as you left it.

!!! switching "Coming from Windows or macOS"
    Software is the App Store of amadeOS, but without an account, without payments and without tracking. You do not download installers from web sites: everything comes from the Debian archive, signed by Debian, and is updated with the rest of the system (chapter 52).

!!! sovereignty "Your data"
    Software reads the list of packages from the Debian mirror and the amadeOS package repository, as `apt` does. Screenshots of applications are loaded from Debian's screenshot server only when you look at a program, and kept in `~/.cache/amadeos-software`. Nothing is sent about you or what you install.

## Software from elsewhere

Software installs packages from the Debian archive and from the amadeOS package repository, nothing else. A `.deb` file you downloaded can be installed in a terminal:

```sh
sudo apt install ./program.deb
```

Install such files only from a source you trust: a package runs its installation scripts with administrator rights.

## The amadeOS package repository

The amade applications and games, and the desktop itself, come from the **amadeOS package repository** at `apt.amadeos.eu`, next to Debian. Software lists them with their descriptions, icons and screenshots like any Debian program, and you can install the optional games (the image brings only Mines and Solitaire, chapter 49) or remove a program you do not use. Their source says *amadeOS*.

The repository is signed with the amadeOS key; the package `amadeos-archive-keyring` holds that key and the entry for apt, in `/etc/apt/sources.list.d/amadeos.sources`. A system installed from amadeOS 1.0.0 does not have it yet: chapter 52 says how to add it.

## In the terminal

Everything Software does, `apt` does in a terminal:

| Command | What it does |
|---|---|
| `apt search WORD` | Searches for packages. |
| `apt show PACKAGE` | Describes a package. |
| `sudo apt install PACKAGE` | Installs it. |
| `sudo apt install --install-recommends PACKAGE` | Installs it with the packages it recommends. |
| `sudo apt remove PACKAGE` | Removes it. |
| `apt list --installed` | Lists what is installed. |

??? hood "Under the hood"
    Software reads the package lists with apt as you, without rights, and sorts the packages with the AppStream data of the Debian archive (package `appstream`); the amade applications bring their own descriptions in `/usr/share/metainfo/`. To install, update or remove, it runs the helper `/usr/libexec/amadeos-packages` through `pkexec`, the only part that runs as root. **Apply changes** is one call of `amadeos-packages apply --recommends --install … --upgrade … --remove …`, which runs a single `apt-get install` (removals as `PACKAGE-`); `--recommends` or `--no-recommends`, from the switch *Install recommended packages*, becomes `-o APT::Install-Recommends=true` or `false` for that run, and Software's simulation beforehand uses the same option; updated packages that were installed only as dependencies stay marked so, so that `apt autoremove` still knows them. The helper writes what apt and dpkg said to `/var/log/amadeos-packages.log`.
