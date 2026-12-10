<div align="center">
<img src="assets/bazset-logo-transparent.png" alt="BAZSET" width="180">

# Core compatibility dashboard

[← Arcade catalogue](../README.md) · [ROM Builder guide](ROM_BUILDER_GUIDE.md)
</div>

---

A snapshot of the **published packages**, not private builds. Updated December 10, 2026.

| Core | Status | Published version | Original display | Multiplayer notes | Download |
| --- | --- | --- | --- | --- | --- |
| [Chack'n Pop](../Chack_n_Pop/) | 🟢 Released | B01 | Horizontal | Not verified on Pocket | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Chack_n_Pop/ChacknPop_Pocket.zip) |
| [Turtle Ship](../Turtle_Ship/) | 🟢 Released | B01 | Horizontal | Not verified on Pocket | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Turtle_Ship/TurtleShip_Pocket.zip) |
| [Pack 'n Bang Bang](../Pack_n_Bang_Bang/) | 🟢 Released | B02 (1.0.1) | Vertical (original ROT90) | Original arcade supports 2; Pocket not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Pack_n_Bang_Bang/PackNBangBang_Pocket.zip) |
| [B.Rap Boys](../B_Rap_Boys/) | 🟢 Released | M15 (0.1.0-m15) | Horizontal | Three-player mapping documented; external controllers not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/B_Rap_Boys/BRapBoys_Pocket.zip) |
| [Blood Warrior](../Blood_Warrior/) | 🟢 Released | R16 (0.1.0) | Horizontal | Not verified on Pocket | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Blood_Warrior/BloodWarrior_Pocket.zip) |
| [Toki](../Toki/) | 🔵 Source preview | P024 | Horizontal | Not verified on Pocket | Source only |
| [Capcom CPS III](../CPS3/) | 🟠 Experimental | P066 historical preview | Horizontal | Title-specific; unverified | [Historical ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/CPS3/CPS3_Pocket.zip) |

> **Released** means a public installable package, not a promise that every feature or configuration is fully qualified. B.Rap Boys M15 retains the documented timing qualification caveat; CPS III P066 is a historical, non-timing-closed experimental preview. Original arcade orientation and multiplayer do not automatically imply equivalent Pocket options.

## ROM Builder and feature notes

| Core | Input archive | Control reference | ROM Builder |
| --- | --- | --- | --- |
| Chack'n Pop | `chaknpop.zip` | [Guide](../Chack_n_Pop/README.md) | Included; [setup](ROM_BUILDER_GUIDE.md) |
| Turtle Ship | `turtship.zip (regional variants available)` | [Guide](../Turtle_Ship/README.md) | Included; [setup](ROM_BUILDER_GUIDE.md) |
| Pack 'n Bang Bang | `packbang.zip` | [Guide](../Pack_n_Bang_Bang/README.md) | Included; [setup](ROM_BUILDER_GUIDE.md) |
| B.Rap Boys | `brapboys.zip (World)` | [Guide](../B_Rap_Boys/README.md) | Included; [setup](ROM_BUILDER_GUIDE.md) |
| Blood Warrior | `bloodwar.zip` | [Guide](../Blood_Warrior/README.md) | Included; [setup](ROM_BUILDER_GUIDE.md) |
| Toki | `Package-specific` | [Guide](../Toki/README.md) | Source only |
| Capcom CPS III | `Package-specific` | [Guide](../CPS3/README.md) | Historical package-specific builder |

High-score saving, link play, save states, filters and controller compatibility are **not assumed**. Check the individual game notes for confirmed features.
