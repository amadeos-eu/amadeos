# 60. How amadeOS Is Built

The last part of the book is for the curious. You do not need it to use amadeOS. It shows what amadeOS is made of, how the pieces talk to each other, how you build the system yourself and how you write a program for it.

## Four layers

amadeOS is a stack of four layers. Each one uses only the layer below it, through documented interfaces.

```mermaid
flowchart TB
    A["Applications and games<br>amade-pad, amade-mail, … · Firefox, LibreOffice · any X11 program"]
    D["The desktop, in Java<br>greeter · window manager · Front Panel · Settings · system tools"]
    S["The system, from Debian<br>Xorg · systemd · NetworkManager · PipeWire · CUPS · polkit · OpenJDK 25"]
    K["Linux<br>the kernel and the drivers"]
    A --> D --> S --> K
```

| Layer | Where it comes from | Who looks after it |
|---|---|---|
| **Linux** | The Linux kernel as Debian builds it | The kernel developers and Debian |
| **The system** | Debian 13 *trixie*, a minimal installation | The Debian project, with its security team |
| **The desktop** | The packages of amadeOS, written in Java | The amadeOS project |
| **Applications** | The amade applications and games, and any Debian program | Their authors |

amadeOS writes only the third layer and its own applications. Everything below is the same Debian that runs on millions of servers and desktops. That keeps amadeOS small enough to understand, and it means that security updates for the base come from Debian, on Debian's schedule (chapter 52).

## Everything is a package

Every part of amadeOS is an ordinary **Debian package**, a `.deb` file. The desktop is a handful of packages, each application is one, each game is one:

| Package | What it is | Chapter |
|---|---|---|
| `amadeos-dm` | The login greeter (display manager) | 20 |
| `amadeos-session` | The session, screen lock and screen saver, the password window, the clipboard manager | 26, 34, 36, 55 |
| `amadeos-wm` | The window manager | 23, 24, 61 |
| `amadeos-panel-cde` | The Front Panel | 22 |
| `amadeos-settings` | Settings | Part IV |
| `amadeos-software`, `amadeos-packages` | Software and its helper | 51, 52 |
| `amadeos-java-options` | The Java options every program and game starts with (`/etc/amadeos/java/`) | 52 |
| `amadeos-print`, `amadeos-logviewer`, `amadeos-sysinfo` | Print Manager, logs, system information | 54, 57 |
| `amadeos-installer` | *Install amadeOS* | 14 |
| `amadeos-handbook` | This book | 48 |
| `amade-pad`, `amade-mail`, … | The applications | Part V |
| `amade-mines-game`, … | The games; the image brings Mines and Solitaire, the others are optional | 49 |

Each Java package puts its program into `/opt/<package>/` and a small start script into `/usr/bin/`. They depend on Debian's Java runtime, `openjdk-25-jre`, like any other program depends on its libraries, and on `amadeos-java-options`, whose files `/etc/amadeos/java/app.options` and `game.options` the start script passes to Java: a memory limit and the other settings all programs share. `dpkg -L amadeos-wm` lists what one package installs.

!!! tip
    Because the desktop is packages, it can be installed on a plain Debian system too, and parts of it can be replaced: chapter 55 shows how another panel takes the Front Panel's place.

## The repositories

The source code lives in public Git repositories at <https://github.com/amadeos-eu>:

| Repository | What is in it |
|---|---|
| `amadeos` | The live image: its package list, its settings, the boot menus, the build scripts, this book |
| `amadeos-system` | The desktop and the system tools, one module per package |
| `amadeos-installer` | The installer |
| `amade-commons` | The library all amade applications share: look, colours, languages, settings |
| `amade-game-engine` | The engine of the games |
| `amade-<name>` | One repository per application, for example `amade-pad` |
| `amade-<name>-game` | One repository per game, for example `amade-mines-game` |

## From packages to a USB stick

The **live image**, the file you write to a USB stick (chapter 12), is built by *live-build*, Debian's tool for live systems. It takes:

1. a list of Debian packages (`config/package-lists/amadeos.list.chroot` in the `amadeos` repository),
2. the amadeOS packages, built from their repositories,
3. a few settings files: the live user, the keyboard, Firefox's privacy settings, the backdrops,

and makes of them a compressed file system (*squashfs*) with a boot loader for BIOS and UEFI computers, packed into one ISO file.

**Installing** (chapter 14) does not build anything anew. The installer copies that same file system onto the disk, removes what only the live system needs and adds the user, the boot loader and the disk settings. So the installed system is exactly the one you tried on the stick, and the installation needs no network.

!!! sovereignty "Your data"
    Every step from the source code to the ISO is public and can be repeated by anyone with a Debian computer (chapter 62). You do not have to trust a download: you can build the same system yourself.

## From a release to your computer

After the image, the amadeOS packages are updated through the **amadeOS package repository** at `apt.amadeos.eu`. When a repository publishes a release on GitHub, a workflow of the `amadeos.eu` repository collects its `.deb` files within half an hour, builds the package lists and the program descriptions for Software, signs them and uploads them. Your computer finds them with its next update check, like Debian's (chapter 52).

The key that signs the repository has two parts: the main key stays offline with the maintainer, and only a signing subkey, which expires after two years and is renewed in time, is used by the workflow. The package `amadeos-archive-keyring` brings the public key to your computer.

Which packages make up amadeOS is written down once, in the package `amadeos-desktop`. It depends on the core of the desktop and recommends the rest: every program and game of `repositories.list` that is not marked *optional*, and the Debian packages of the image's package list, without the parts only the live system and the installer need. The image installs it, the release of the `amadeos` repository carries it to the package repository, and so a program that joins amadeOS reaches installed computers with their next update. A few Debian packages that every installed computer must get, at present `git` and `openssh-client`, are dependencies instead: they also reach computers installed from an older image, whose apt installed no recommendations until the update that brings `/etc/apt/apt.conf.d/01amadeos-recommends` (chapter 52). The optional games, marked `# optional` in `repositories.list`, are only suggested; a second meta package, `amadeos-games`, recommends every game and is not in the image.

!!! planned "Planned"
    Signed images with a release manifest (M12), and the suites `testing` and `dev` of the package repository for those who want to try new versions early.

??? hood "Under the hood"
    The licence of amadeOS is the EUPL-1.2 (chapter 4). The image is an aggregation of packages, and each keeps its own licence: `/usr/share/doc/<package>/copyright` names it. The NsCDE icon theme (GPL-3.0) and the CDE backdrops (LGPL) are packages of their own for that reason. The design decisions behind amadeOS, and the alternatives that were rejected, are in `CONCEPT.md` of the `amadeos` repository; the plan is in `ROADMAP.md`.
