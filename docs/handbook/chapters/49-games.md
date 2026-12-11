# 49. Games

amadeOS has **twenty-two games**, written for amadeOS with its own game engine. They have no advertising, no accounts and no purchases, and need no network.

The image brings two of them, **Mines** and **Solitaire**; they are in the Games drawer of the Front Panel from the start. The other twenty are **optional**: an office computer does not need them, and the image stays smaller without them. Install the ones you like whenever you want, and they appear in the Games drawer.

## Installing more games

- **One game:** open **Software** (chapter 51), choose *Games* on the left or search for the game's name, and click **Install**. The administrator's password is asked for.
- **All games at once:** the package `amadeos-games` brings every game of amadeOS, as its *recommended packages*. Install it in **Software** (search for `amadeos-games`; *Install recommended packages* in **Software → Settings…** must be on, as it is from the start, chapter 51), or in a terminal:

    ```sh
    sudo apt install --install-recommends amadeos-games
    ```

    `--install-recommends` matters on systems installed from an older image that have not yet had the update bringing the setting `/etc/apt/apt.conf.d/01amadeos-recommends` yet (chapter 52): there apt would install only the empty package `amadeos-games` and list the games under *Recommended packages*.

    Games that a later amadeOS release adds then arrive with the normal updates (chapter 52). A game you remove stays removed.

Removing a game works the same way: *Remove* in Software, or `sudo apt remove amade-<name>-game`. Your best scores and saved games stay in your home folder.

!!! note "Systems installed from an older image"
    Images up to amadeOS 1.2 brought all twenty games. They stay installed with the updates. Only `sudo apt autoremove` would now offer to remove them, because the desktop no longer asks for them; install `amadeos-games` first if you want to keep them all.

| Games | Where they come from | Packages |
|---|---|---|
| Mines, Solitaire | the image | `amade-mines-game`, `amade-solitaire-game` |
| Mahjong | Software or `amadeos-games` | `amade-mahjong-game` |
| Paddle, Bricks, Snake, Rocks, Swarm, Maze, Blast, Jump, Hover Cab, Artillery, Reef | Software or `amadeos-games` | `amade-paddle-game`, `amade-bricks-game`, … |
| Towers, Sands, Colony, Town | Software or `amadeos-games` | `amade-towers-game`, … |
| Rivet, Cruise, Pinball, The Seal of the Templars | Software or `amadeos-games` | `amade-rivet-game`, `amade-cruise-game`, `amade-pinball-game`, `amade-templar-game` |

## What all games share

- **Best scores and times**, ten for each game (*Game → High Scores…* in Mines, Solitaire and Mahjong).
- Every game speaks the five languages of amadeOS.

The eighteen action and strategy games also share:

| Key | What it does |
|---|---|
| ++enter++ or ++space++ | Starts from the title screen |
| ++p++ or ++esc++ | Pause. Leaving the window pauses too. |
| ++f11++ | Full screen and back |
| ++f12++ | Shows how long each frame takes, for the curious |

- **Title screen.** It names the keys, and in the arcade games the computer plays until you start, so you can watch how the game goes.
- ***Game → Graphics*** chooses how the picture reaches the screen: **Direct**, sharp at the full size of the screen, or **Pixels**, at 640 × 400 enlarged with square pixels, as on the home computers of the 1980s. If a game runs jerkily on an old computer, try *Pixels*.
- ***Game → Sound*** switches sound effects and music off.

Mines and Solitaire take the colours of your palette in Settings; ++f2++ starts a new game in Mines.

## Thinking and cards

### Mines

![Mines](images/49/mines.jpg){ align=right width="180" }

Find all mines on the field without stepping on one. **Left click** opens a cell; a number says how many mines touch it. **Right click** sets a flag. **Middle click** on a number opens its neighbours once enough flags surround it. The first click is always safe. Three sizes in the *Game* menu, from *Beginner* (9 × 9, 10 mines) to *Expert* (30 × 16, 99 mines).

### Solitaire

![Solitaire](images/49/solitaire.jpg){ align=right width="240" }

Klondike, the classic patience. Build the four piles at the top right from ace to king in one suit; in the seven columns cards go down in alternating colours. **Click the stock** to turn a card, or three with *Game → Draw Three*. **Drag** cards, **double-click** to send a card home. Undo with ++ctrl+z++ as far back as you like.

<div style="clear: both"></div>

### Mahjong

![Mahjong](images/49/mahjong.jpg){ align=right width="240" }

Optional: install it in Software or with `amadeos-games`.

A patience with 144 tiles stacked in layers. **Click two matching tiles** to take them off, but only **free** tiles: nothing lies on them, and their left or right side is open. Flowers match any flower, seasons any season. Clear the table to win. Every deal can be cleared. Stuck? ++h++ shows a pair (15 seconds added to your time), *Game → Shuffle* lays the tiles left in a new order that can be cleared again (60 seconds), and ++ctrl+z++ takes moves back. *Game → Layout…* (++ctrl+l++) chooses one of six layouts, from the quick *Tea House* with 72 tiles to the hard *Fortress*, and a game number to play a deal again. *View → Highlight Free Tiles* dims the blocked ones; the small numbers in the corners help if you do not read the Chinese characters. Ten best times per layout.

<div style="clear: both"></div>

## Arcade classics

Optional: install them in Software or with `amadeos-games`.

| | Game | What you do |
|---|---|---|
| ![](images/49/paddle.jpg){ width="200" } | **Paddle** | The ball game for two paddles: against the computer with the arrow keys, or two players on one keyboard (W and S against the arrows). The first to 11 wins. |
| ![](images/49/bricks.jpg){ width="200" } | **Bricks** | Break the wall with ball and paddle, by mouse or keys. Silver bricks take two hits, gold ones never break. Five levels. |
| ![](images/49/snake.jpg){ width="200" } | **Snake** | Steer the snake to the apples with the arrow keys; it grows longer and faster. Never bite the wall or yourself. |
| ![](images/49/rocks.jpg){ width="200" } | **Rocks** | Turn, thrust and shoot through waves of rocks that break into smaller ones. ++arrow-down++ jumps into hyperspace. |
| ![](images/49/swarm.jpg){ width="200" } | **Swarm** | Insects fly in, take their places and dive at your fighter. Every third stage is a challenge with a bonus. |
| ![](images/49/maze.jpg){ width="200" } | **Maze** | Eat every dot while four ghosts hunt you, each in its own way. After an energizer, you hunt them. |
| ![](images/49/blast.jpg){ width="200" } | **Blast** | Up to four players lay bombs among crates, on the keyboard and on gamepads; the computer fills the empty seats. The last one standing wins. |
| ![](images/49/jump.jpg){ width="200" } | **Jump** | Run and jump through a meadow, caves and the clouds, take the coins, land on beetles and birds, reach the red flag. Gamepads work too. |
| ![](images/49/hovercab.jpg){ width="200" } | **Hover Cab** | Fly a cab on jets between rooftops: ++arrow-up++ lifts, the side arrows steer, ++space++ moves the gear. Land gently on the passenger's pad, fly them where they ask, and earn the fare and a tip. The passengers call out loud. Twelve shifts, from the city to an orbit station and a storm at sea. |
| ![](images/49/artillery.jpg){ width="200" } | **Artillery** | Two to four tanks take turns on hills of breakable ground, people or the computer at three levels. ++arrow-left++ and ++arrow-right++ turn the barrel, ++arrow-up++ and ++arrow-down++ set the power, ++tab++ picks the weapon, ++space++ fires; or hold the mouse button, point and let go. Mind the wind. The last tank standing wins the round. |
| ![](images/49/reef.jpg){ width="200" } | **Reef** | A sea serpent winds down through a coral reef towards your sub on the sea floor. Shoot it: every segment hit becomes a coral, and the serpent splits in two. Mind the crab on the sea floor, the jellyfish that leaves corals, and the ray that makes them sting. Shoot a pearl clam for a double shot. Arrow keys or a gamepad, or the sub follows the mouse; ++space++ or the left button fires. Easy, Normal and Hard keep their own best scores. |

## Strategy and building

Optional, like all games from here on.

| | Game | What you do |
|---|---|---|
| ![](images/49/towers.jpg){ width="200" } | **Towers** | Orcs, wolves and trolls march on your castle. Build archers, cannons and frost towers beside the road, or on open ground, where your towers make the maze. |
| ![](images/49/sands.jpg){ width="200" } | **Sands** | Real-time strategy on a desert planet: harvest crystals, build a base, wind turbines and factories, and drive out the enemy with trikes, tanks and rocket launchers. Three missions. |
| ![](images/49/colony.jpg){ width="200" } | **Colony** | Lay out houses and roads in a green valley; carriers bring the goods from flag to flag. Woodcutters, a sawmill, farms, a windmill and a bakery, sheep and a weaver make the settlement grow. |
| ![](images/49/town.jpg){ width="200" } | **Town** | A city in isometric view: roads, zones for homes, shops and industry, power and water. The town grows by itself where people want to live and work. |

In the strategy games, ++f5++ saves and ++f9++ loads, and a mission opens when the one before it is won.

## Seen from inside

### Rivet

![Rivet](images/49/rivet.jpg){ width="400" }

A first-person shooter in 3D. An engineer goes down into Kessel Deep, a mine under the ice of a frozen moon, where the control system called the Foreman has turned the machines against the crew. Nine levels in three sections, from the landing pad on the surface to the Foreman's core, with the tools of the trade for weapons.

- ++w++ ++a++ ++s++ ++d++ walk and step sideways, the **mouse** or the arrow keys turn, ++shift++ runs. The mouse is caught by the window while you play and let go in the pause; *Game → Mouse Speed* sets how fast it turns.
- **Click** or ++ctrl++ uses the tool in hand; ++1++ to ++6++, ++q++ or the wheel choose another.
- ++space++ or the right mouse button opens doors and works the lift. A coloured door needs the access chip of its colour. Some walls give way: those are the secrets.
- ++tab++ shows the map of what you have seen. ++p++ or ++esc++ pauses.
- The first start takes a few seconds while the machines are built in 3D; later starts are quick.

## On the road

### Cruise

![Cruise](images/49/cruise.jpg){ width="400" }

A relaxing drive through landscapes that are made as the road goes on: larch valleys, sunflower plains, a coast with lighthouses, a red canyon with tunnels, a mountain pass, a neon city at night, and two dreams, fields of giant mushrooms and a road above the clouds. The sun goes down and comes up again, rain and fog come and go, deer, birds and a train pass by, and there is always a truck to overtake. In the **garage** you choose your car (an open roadster, a sports coupé or a camper van) and its colour; in a **race** you drive against the computer or against a second player at the same keyboard, the screen split in two.

- ++arrow-up++ is the gas, ++arrow-down++ the brake, ++arrow-left++ and ++arrow-right++ steer; the second player drives with ++w++ ++a++ ++s++ ++d++. ++space++ is the horn.
- A region lasts four to six kilometres. The small display under the clock at the top right names it and says how far the next fork is.
- At a fork, the sign names two regions: keep to the left or the right lane to choose.
- ++c++ lets the car drive by itself, ++p++ saves a photo in *Pictures/Cruise*, ++j++ shows the journal with the regions you found.
- ++ctrl+r++ silences the music, ++r++ changes the station (the game's own tunes, your playlist, or only the wind), ++n++ plays the next track.
- *Game → Settings* sets the loudness of music, car and landscape, the playlist (your own MP3, Ogg, FLAC files and tracker modules), the time of day, the weather and how busy the roads are.
- *Game → Graphics* has a third choice here, **Automatic**, and it is the one Cruise starts with: the picture is as sharp as the screen while your computer keeps up, and a little coarser when it does not, so that the drive stays fluid in full screen. The game measures this itself and changes back when the road gets emptier.

## A pinball machine

### Pinball

![Pinball](images/49/pinball.jpg){ width="400" }

Three pinball tables, seen from the player's end of the cabinet: **Lantern Fair** (easy), a fairground at night with a Ferris wheel; **Coral Deep** (medium), a wreck on a reef with a mini playfield in the hold; **Orbit Yard** (hard), a dockyard in orbit with an upper playfield on the Moon Dock. Ramps, pop bumpers, drop targets, a ball lock and multiball, eight modes and a wizard mode on each table. Up to four players take turns.

- On the title, ++arrow-left++ and ++arrow-right++ choose the table, ++arrow-up++, ++arrow-down++ or ++1++ to ++4++ the number of players, ++enter++ starts.
- The **left** and **right** ++shift++ keys work the flippers (or ++z++ and ++minus++). Hold ++space++ to pull the plunger and let go to shoot: the longer, the harder. The right strength scores the skill shot.
- ++x++, ++period++ and ++arrow-up++ nudge the table. Nudge too often and the ball tilts.
- Shoot what blinks: the lamps show what a mode wants, where the jackpots are and what lights the lock.
- Each table has its own list of best scores. Gamepads work too: the shoulder buttons are the flippers, **A** the plunger.

## A story

### The Seal of the Templars

![The Seal of the Templars](images/49/templar.jpg){ width="400" }

A point-and-click adventure in three acts. On the night of 12 October 1307 the squire Aimery has to save the last page of the Temple's accounts before the King's men arrive; today the book restorer Maria Vogt finds that page in the binding of an old psalter, and follows it from Paris to La Rochelle and to the Convent of Christ in Tomar. The history is true, and legends are called legends; an epilogue says which is which.

- **Left click** walks, uses, talks or goes through a door; **right click** looks at something.
- Point at the top of the screen for the inventory. Click an item to take it in hand, then click where to use it, or on another item to put the two together.
- ++n++ opens the notebook with the next goal; ++n++ again gives a hint. ++esc++ or ++period++ skips a line.
- ++f5++ saves, ++f9++ continues; the game also saves itself in every new room. ++f11++, ++f12++ and the *Graphics* and *Sound* menus work as in the other games.

!!! tip "Your own keys"
    Most action games let you change their keys in a small settings file, such as `~/.config/amadeos/snake/snake.properties`. The Game Developer's Handbook in the Help drawer has the details.

## Source code and problem reports

Every game has its source code in a repository of its own on GitHub. If a game misbehaves, or you have an idea for it, open an issue there.

| Game | Source code | Problems and ideas |
|---|---|---|
| Mines | [amade-mines-game](https://github.com/amadeos-eu/amade-mines-game) | [Report a problem](https://github.com/amadeos-eu/amade-mines-game/issues) |
| Solitaire | [amade-solitaire-game](https://github.com/amadeos-eu/amade-solitaire-game) | [Report a problem](https://github.com/amadeos-eu/amade-solitaire-game/issues) |
| Mahjong | [amade-mahjong-game](https://github.com/amadeos-eu/amade-mahjong-game) | [Report a problem](https://github.com/amadeos-eu/amade-mahjong-game/issues) |
| Paddle | [amade-paddle-game](https://github.com/amadeos-eu/amade-paddle-game) | [Report a problem](https://github.com/amadeos-eu/amade-paddle-game/issues) |
| Bricks | [amade-bricks-game](https://github.com/amadeos-eu/amade-bricks-game) | [Report a problem](https://github.com/amadeos-eu/amade-bricks-game/issues) |
| Snake | [amade-snake-game](https://github.com/amadeos-eu/amade-snake-game) | [Report a problem](https://github.com/amadeos-eu/amade-snake-game/issues) |
| Rocks | [amade-rocks-game](https://github.com/amadeos-eu/amade-rocks-game) | [Report a problem](https://github.com/amadeos-eu/amade-rocks-game/issues) |
| Swarm | [amade-swarm-game](https://github.com/amadeos-eu/amade-swarm-game) | [Report a problem](https://github.com/amadeos-eu/amade-swarm-game/issues) |
| Maze | [amade-maze-game](https://github.com/amadeos-eu/amade-maze-game) | [Report a problem](https://github.com/amadeos-eu/amade-maze-game/issues) |
| Blast | [amade-blast-game](https://github.com/amadeos-eu/amade-blast-game) | [Report a problem](https://github.com/amadeos-eu/amade-blast-game/issues) |
| Jump | [amade-jump-game](https://github.com/amadeos-eu/amade-jump-game) | [Report a problem](https://github.com/amadeos-eu/amade-jump-game/issues) |
| Hover Cab | [amade-hover-cab-game](https://github.com/amadeos-eu/amade-hover-cab-game) | [Report a problem](https://github.com/amadeos-eu/amade-hover-cab-game/issues) |
| Artillery | [amade-artillery-game](https://github.com/amadeos-eu/amade-artillery-game) | [Report a problem](https://github.com/amadeos-eu/amade-artillery-game/issues) |
| Rivet | [amade-rivet-game](https://github.com/amadeos-eu/amade-rivet-game) | [Report a problem](https://github.com/amadeos-eu/amade-rivet-game/issues) |
| Cruise | [amade-cruise-game](https://github.com/amadeos-eu/amade-cruise-game) | [Report a problem](https://github.com/amadeos-eu/amade-cruise-game/issues) |
| Pinball | [amade-pinball-game](https://github.com/amadeos-eu/amade-pinball-game) | [Report a problem](https://github.com/amadeos-eu/amade-pinball-game/issues) |
| Reef | [amade-reef-game](https://github.com/amadeos-eu/amade-reef-game) | [Report a problem](https://github.com/amadeos-eu/amade-reef-game/issues) |
| Towers | [amade-towers-game](https://github.com/amadeos-eu/amade-towers-game) | [Report a problem](https://github.com/amadeos-eu/amade-towers-game/issues) |
| Sands | [amade-sands-game](https://github.com/amadeos-eu/amade-sands-game) | [Report a problem](https://github.com/amadeos-eu/amade-sands-game/issues) |
| Colony | [amade-colony-game](https://github.com/amadeos-eu/amade-colony-game) | [Report a problem](https://github.com/amadeos-eu/amade-colony-game/issues) |
| Town | [amade-town-game](https://github.com/amadeos-eu/amade-town-game) | [Report a problem](https://github.com/amadeos-eu/amade-town-game/issues) |
| The Seal of the Templars | [amade-templar-game](https://github.com/amadeos-eu/amade-templar-game) | [Report a problem](https://github.com/amadeos-eu/amade-templar-game/issues) |

The games are in the spirit of the classics of the 1980s and 1990s, drawn anew, and built so that each one can be read and learned from: the **Game Developer's Handbook** in the Help drawer explains them chapter by chapter.

??? hood "Under the hood"
    Every game is a package of its own, such as `amade-mines-game` or `amade-templar-game`, and all are installed by default. They are built on *amade-game-engine*, a 2D game engine in Java. The best scores are in `~/.local/share/amadeos/games/<game>/`, the settings in `~/.config/amadeos/<game>/`.
