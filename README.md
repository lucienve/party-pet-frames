# Simple Party Pet Frames

![Simple Party Pet Frames logo](./assets/logo.png)

Your party's furry, scaly, leafy, and demonic companions pull their weight
too—they deserve a spot on your screen. **Simple Party Pet Frames** adds
compact, clickable frames for your party members' pets while leaving Blizzard's
default UI untouched.

## Features

- **Compact pet frames:** Shows a circular portrait, pet name, green health bar,
  and resource bar (blue for mana, orange for focus or other resources) for each
  summoned party pet. If a health value is temporarily unavailable, the bar
  displays `?`.
- **Click-to-target in combat:** Left-click any displayed pet frame to target
  that pet, even mid-combat. It never casts spells on its own and leaves your
  focus target and macros untouched.
- **At-a-glance border cues:** Highlights your currently targeted party pet with
  a bright yellow border, and flags pets that are in combat with a bright red
  border. Red takes visual priority over yellow so you can spot aggro right
  away.
- **Smart automatic placement:** Tucks the pet frame underneath your teammate in
  a 2-player party, moves it to the right of each teammate's frame in 3–5 player
  parties so it stays clear of the next player, and falls back to a movable
  stack on the left if your party frames aren't found. Frames automatically hide
  in raids and when no party pet is summoned.
- **Saved per character:** Drag frames wherever you like—your custom layout is
  remembered automatically for each character.

## Installation

### CurseForge

Search for **Simple Party Pet Frames** in the CurseForge app and click
**Install**.

### Manual install

1. Exit World of Warcraft.
2. Extract the addon archive and place the `simple-party-pet-frames` folder into
   `World of Warcraft/_forever_/Interface/AddOns/` (or your client's
   `Interface/AddOns/` folder).
3. Make sure the addon's files sit directly inside
   `Interface/AddOns/simple-party-pet-frames`, not inside an extra nested
   subfolder.
4. Launch World of Warcraft and enable **Simple Party Pet Frames** on the
   character selection screen.

## Slash commands

Type these commands in game chat:

| Command       | What it does                                              |
| ------------- | --------------------------------------------------------- |
| `/sppf move`  | Show four gold-bordered previews to drag (out of combat). |
| `/sppf lock`  | Lock positions, hide previews, and click pets to target.  |
| `/sppf reset` | Clear custom positions and restore automatic placement.   |
| `/sppf`       | Print the list of available commands in chat.             |

Moving and resetting frames require being out of combat. If combat starts while
frames are unlocked, move mode locks automatically so you can jump straight into
the fight.

## Good to know

- **No raids:** Raid groups are intentionally not supported; frames stay hidden
  while you are in a raid.
- **Hands-off UI:** This addon never replaces Blizzard frames or changes your
  game settings.
- **Overlapping pet frames:** If you have Blizzard's built-in party pet frames
  turned on, they may share the same spot beneath a teammate's portrait. Use
  `/sppf move` to slide these frames somewhere roomy.
- **Healing tip:** Left-click a pet frame to target it, then cast a
  party-compatible healing spell. A Hunter's _Mend Pet_ only heals your own pet,
  so teammate pets will need a heal that works on party targets.
