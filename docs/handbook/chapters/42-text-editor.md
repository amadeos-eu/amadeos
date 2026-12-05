# 42. Text Editor and Terminal

The **Text Editor** is for plain text without formatting: notes, shopping lists, a README, the settings files of the system, and program code such as scripts, web pages or configuration in JSON, XML or YAML. For letters with fonts and pages, use WritePad (chapter 43).

Start it with the Text & Office slot of the Front Panel, or with `amade-pad file.txt`.

![The Text Editor](images/42/text-editor.jpg)

## Working with it

- **Several files in tabs.** Each open file has a tab; a `*` in the tab means unsaved changes. Closing a tab or the window asks before throwing changes away.
- **Line numbers** on the left (*View → Line Numbers*) and **word wrap** for long lines (*View → Word Wrap*).
- **The status line** shows the language and indentation of the file, the line and column of the cursor, the encoding, the kind of line ends and the number of characters.
- **Find and replace** in a window that stays open while you work, with *Match case* and *Wrap around*.

| Key | What it does |
|---|---|
| ++ctrl+n++ / ++ctrl+o++ | New file / open a file |
| ++ctrl+s++ / ++ctrl+shift+s++ | Save / save as |
| ++ctrl+w++ | Close the tab |
| ++ctrl+z++ / ++ctrl+y++ | Undo / redo |
| ++ctrl+f++ / ++f3++ | Find / find next |
| ++ctrl+h++ | Replace |
| ++ctrl+shift+f++ | Format the document (JSON and XML) |
| ++tab++ / ++shift+tab++ | Indent / unindent the selected lines |
| ++ctrl+shift+u++ | Special characters ([chapter 40](40-applications.md#special-characters)) |
| ++ctrl+period++ | Smileys and emoji ([chapter 40](40-applications.md#smileys-and-emoji)) |
| ++ctrl+q++ | Exit |

## Program code: colours and indentation

When you open a script, a web page or a settings file, the Text Editor colours it: keywords, text in quotes, numbers and comments each get their own colour, in shades that suit the light or dark colours of your desktop. It recognises about 35 languages, among them shell scripts, Python, Java, C and C++, JavaScript, HTML, CSS, XML, JSON, YAML, Markdown, SQL, Makefiles and Dockerfiles, by the name of the file (`backup.sh`, `Makefile`) or by its first line (`#!/usr/bin/env python3`). The language is shown at the left of the status line. If the guess is wrong, choose the language in *View → Syntax*.

![Indentation settings for a Java file in the Horizon Dark look](images/42/text-editor-syntax.png)

- **Indentation.** When you press ++enter++, the new line starts as far in as the previous one, and one level further after `{` or `:`. ++tab++ and ++shift+tab++ move selected lines in or out, and ++backspace++ at the start of a line goes back a whole level. One level is two spaces unless you choose otherwise in *Options → Indentation*: a width of 2, 4 or 8, and *Use Tabs Instead of Spaces*. Your choice applies to the current file and to every new one. A file that is already indented keeps its own way. Makefiles and Go always use tabs, and YAML never does. The status line shows the indentation, for example *Spaces: 2*.
- **Blocks and brackets.** The small arrows next to the line numbers fold a block, such as a function, so only its first line shows. When the cursor is at a bracket, the matching one is marked. Both can be switched off in the *View* menu.
- **Format Document.** *Edit → Format Document* (++ctrl+shift+f++) indents a whole JSON or XML file neatly, for example a settings file that came as one long line. Values and texts stay exactly as they were. If the file has an error, it is left unchanged, and a message names the line. ++ctrl+z++ undoes the formatting in one step.

![A JSON file after Format Document](images/42/text-editor-format.png)

!!! switching "Coming from Windows or macOS"
    For program code, the Text Editor does what Notepad++ adds to Notepad on Windows: colours and indentation. For larger programming projects, a programming editor such as Geany can be installed from Software.

## Encodings and line ends

The Text Editor recognises how a file is stored, UTF-8, UTF-16, Windows-1252 or ISO-8859-1, and whether its lines end the Linux way (LF), the Windows way (CRLF) or the old Mac way (CR), and saves it back the same way. A file from a Windows computer stays a Windows file. If you type a character the file's encoding cannot hold, such as € in an ISO-8859-1 file, the editor offers to save the file as UTF-8.

!!! switching "Coming from Windows or macOS"
    The Text Editor is what Notepad or TextEdit in plain text mode are.

??? hood "Under the hood"
    Settings files of the system, under `/etc`, belong to the administrator. Open them from the *Root Console* in the Tools drawer, for example with `sudoedit /etc/hosts`, which opens a copy and puts it back with administrator rights (chapter 50).

## Terminal

The **Terminal** is where you type commands: a command from a guide, `apt` for software, `top` to see what the computer is doing, or an editor such as `nano` or `vim`. It runs your *shell*, normally bash, the program that reads the commands.

Start it with **Terminal** in the Tools drawer of the Front Panel, with ++ctrl+alt+t++ anywhere on the desktop, or from the desktop menu (*New Window → Terminal Emulator*). Programs that need a terminal, for example `ncdu` from the Application Manager, open in it too.

![The Terminal with two tabs and the completion of a folder name](images/42/terminal.png)

### Typing less: Tab

Press ++tab++ while typing a command, a file or folder name or an option, and the shell completes it: `cd Doc` ++tab++ becomes `cd Documents/`. If several names fit, press ++tab++ twice to see them. ++up++ and ++down++ bring back earlier commands, ++ctrl+r++ searches in them.

### Copy and paste

In a terminal, ++ctrl+c++ stops the running command, so copy and paste have their own keys:

| Key | What it does |
|---|---|
| ++ctrl+shift+c++ | Copies the selected text |
| ++ctrl+shift+v++ | Pastes |
| Selecting with the mouse, then the middle mouse button | Copies and pastes in one go, the X11 way; also from and into other programs |
| ++shift+insert++ | Pastes the selected text |

A double click selects a word or a file path, a triple click the whole line. Before text with several lines is pasted into a program that would run each line at once, the Terminal shows the lines and asks; *Paste as One Line* joins them. Files dragged from the File Manager onto the Terminal are pasted as their paths.

### Tabs, scrolling and finding

| Key | What it does |
|---|---|
| ++ctrl+shift+t++ / ++ctrl+shift+n++ | New tab (in the folder of the current one) / new window |
| ++ctrl+page-up++ / ++ctrl+page-down++ | Previous / next tab; ++alt+1++ to ++alt+9++ go straight to a tab |
| ++ctrl+shift+w++ / ++ctrl+shift+q++ | Close the tab / the window; asks if a program is still running |
| ++shift+page-up++ / ++shift+page-down++ | Scroll back through earlier output (also with the mouse wheel) |
| ++ctrl+shift+f++ | Find in the output, also with *Match case* and *Regular expression* |
| ++ctrl+shift+k++ | Clear the scrollback |
| ++ctrl+plus++ / ++ctrl+minus++ / ++ctrl+0++ | Larger / smaller / normal text |
| ++f11++ | Full screen |

Web addresses and file paths in the output are underlined when the mouse is on them; ++ctrl++ and a click opens them. *Terminal → Open Folder in Files* opens the folder the shell is in. If a full-screen program left the screen in a mess, *Terminal → Reset* puts it right.

*Edit → Preferences* (++ctrl+shift+comma++) chooses the colours (*Night*, *Paper*, *Desktop theme* that follows the colours of Settings, *Green screen*, *Amber screen*), the font and its size, the cursor, how many lines of output are kept (10,000, or unlimited), a different shell or command, and what a bell does: flash the window, a sound, or a notification when the tab is not in front.

### Other computers and source code: ssh and git

Two command-line tools come with amadeOS for work beyond your own computer. `ssh user@server` logs you in to another computer over the network, `scp letter.pdf user@server:` copies a file there, and `ssh-keygen` makes the key pair that lets you log in without a password (the public half, `~/.ssh/id_ed25519.pub`, goes to the server or to services such as GitHub). `git` fetches and keeps source code: `git clone` and the address of a repository copy a project to your computer.

!!! switching "Coming from Windows or macOS"
    The Terminal is what the Command Prompt or PowerShell are on Windows and Terminal on macOS. The commands are those of Linux: `ls` instead of `dir`, `cp` instead of `copy`.

??? hood "Under the hood"
    The Terminal is `amade-terminal`, written in Java like the rest of the desktop. Its pseudo terminal comes from the C library through Java's Foreign Function and Memory API; it tells programs it is an `xterm-256color` terminal, so colours, mouse and full-screen programs work as in xterm. It is registered as `x-terminal-emulator`, the terminal Debian programs ask for. The old `xterm` is still installed for this release and starts the failsafe session.
