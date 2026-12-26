# Simple Party Pet Frames Release Notes

## v0.9.0

### Features

- **Compact pet frames:** Displays a circular portrait, pet name, green health
  bar, and power bar (blue for mana, orange for focus or other power) for each
  summoned party pet (`partypet1`–`partypet4`). Shows `?` when a health value is
  temporarily unavailable.
- **Secure click-to-target:** Left-click any displayed pet frame to target that
  pet safely, including in combat, using `SecureUnitButtonTemplate` without
  casting spells or modifying focus and macros.
- **Border status cues:** Highlights the currently targeted party pet with a
  bright yellow border and pets in combat with a bright red border, giving red
  visual priority over yellow.
- **Automatic placement and raid hiding:** Places pet frames beneath the
  teammate in 2-player parties, to the right in 3–5 player parties, and falls
  back to a movable stack on the left if Blizzard's party frames cannot be
  anchored to. Automatically hides frames in raids and when no party pet is
  summoned.
- **Per-character saved positions:** Supports dragging frames into custom
  positions saved per character in `SimplePartyPetFramesDB` via `/sppf move`,
  `/sppf lock`, and `/sppf reset`. Move mode locks automatically if combat
  starts.
