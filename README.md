# Party Pet Frames

Your party's furry, scaly, leafy, and demonic companions pull their weight
too—they deserve a spot on your screen. **Party Pet Frames** (`v0.9.0`, built
for World of Warcraft: Forever 1.60.1 / Interface `16001`) adds compact,
clickable unit frames for your party members' pets while leaving Blizzard's
default UI untouched.

## Features

- **Compact pet frames:** Shows a circular portrait, pet name, green health bar,
  and power bar (blue for mana, orange for focus or other power) for each
  summoned party pet (`partypet1`–`partypet4`). If a health value is temporarily
  unavailable, the bar displays `?`.
- **Secure click-to-target:** Left-click any displayed pet frame to target that
  pet safely, even in combat. Frames use `SecureUnitButtonTemplate`, never cast
  spells on their own, and leave your focus and macros unchanged.
- **At-a-glance border cues:** Highlights your currently targeted party pet with
  a bright yellow border, and flags pets that are in combat with a bright red
  border. Red takes visual priority over yellow so you can spot aggro right
  away.
- **Smart automatic placement:** Tucks the pet frame underneath your teammate in
  a 2-player party, moves it to the right of each teammate's frame in 3–5 player
  parties so it stays clear of the next player, and falls back to a movable
  stack on the left if Blizzard's party frames cannot be anchored to. Frames
  automatically hide in raids and when no party pet is summoned.
- **Saved per character:** Drag frames wherever you like—custom positions are
  saved per character in `PartyPetFramesDB`.

## Installation

### CurseForge

Search for **Party Pet Frames** in the CurseForge app and click **Install**.

### Manual install

1. Exit World of Warcraft.
2. Extract the addon archive and place the `party-pet-frames` folder into
   `World of Warcraft/_forever_/Interface/AddOns/` (or your client's
   `Interface/AddOns/` folder).
3. Confirm that `party-pet-frames.toc` and `PartyPetFrames.lua` sit directly
   inside `Interface/AddOns/party-pet-frames`, not inside an extra nested
   folder.
4. Launch World of Warcraft and enable **Party Pet Frames** on the character
   selection screen.

## Slash commands

Type these commands in game chat:

| Command      | What it does                                              |
| ------------ | --------------------------------------------------------- |
| `/ppf move`  | Show four gold-bordered previews to drag (out of combat). |
| `/ppf lock`  | Lock positions, hide previews, and click pets to target.  |
| `/ppf reset` | Clear custom positions and restore automatic placement.   |
| `/ppf`       | Print the list of available commands in chat.             |

Moving and resetting frames require being out of combat. If combat starts while
frames are unlocked, move mode locks automatically so you can jump straight into
the fight.

## Good to know

- **No raids:** Raid groups are intentionally not supported; frames stay hidden
  while you are in a raid.
- **Hands-off UI:** This addon never replaces Blizzard frames or changes your
  settings or CVars.
- **Built-in `showPartyPets` CVar:** If Blizzard's built-in `showPartyPets`
  option is enabled, its frame may overlap the default spot beneath a party
  portrait. Use `/ppf move` to slide your frames somewhere roomy.
- **Healing tip:** Left-click a pet frame to target it, then cast a
  party-compatible healing spell. A Hunter's _Mend Pet_ only heals your own pet,
  so teammate pets will need a heal that works on party targets.
