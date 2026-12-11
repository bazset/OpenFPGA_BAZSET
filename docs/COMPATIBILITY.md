<div align="center">
<img src="assets/bazset-logo-transparent.png" alt="BAZSET" width="180">

# Core compatibility dashboard

[← Arcade catalogue](../README.md) · [ROM Builder guide](ROM_BUILDER_GUIDE.md)
</div>

---

A snapshot of the **published packages**, not private builds. Updated December 11, 2026.

| Core | Status | Published version | Original display | Multiplayer notes | Download |
| --- | --- | --- | --- | --- | --- |
| [Chack'n Pop](../Chack_n_Pop/) | 🟢 Released | B01 | Horizontal | Not verified on Pocket | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Chack_n_Pop/ChacknPop_Pocket.zip) |
| [Turtle Ship](../Turtle_Ship/) | 🟢 Released | B01 | Horizontal | Not verified on Pocket | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Turtle_Ship/TurtleShip_Pocket.zip) |
| [Pack 'n Bang Bang](../Pack_n_Bang_Bang/) | 🟢 Released | B02 (1.0.1) | Vertical (original ROT90) | Original arcade supports 2; Pocket not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Pack_n_Bang_Bang/PackNBangBang_Pocket.zip) |
| [B.Rap Boys](../B_Rap_Boys/) | 🟢 Released | M15 (0.1.0-m15) | Horizontal | Three-player mapping documented; external controllers not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/B_Rap_Boys/BRapBoys_Pocket.zip) |
| [Blood Warrior](../Blood_Warrior/) | 🟢 Released | R16 (0.1.0) | Horizontal | Not verified on Pocket | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Blood_Warrior/BloodWarrior_Pocket.zip) |
| [Toki](../Toki/) | 🟢 Released | P024 (0.24.4) | Horizontal | Owner-tested baseline; multiplayer not qualified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Toki/Toki_Pocket.zip) |
| [Capcom CPS III](../CPS3/) | 🟠 Experimental | P066 historical preview | Horizontal | Title-specific; unverified | [Historical ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/CPS3/CPS3_Pocket.zip) |
| [Gorf](../Gorf/) | 🟠 Awaiting licence clarification | No release | Vertical | Not verified on Pocket | None |
| [Mug Smashers](../Mug_Smashers/) | Released | 1.0.0 (P012) | Horizontal | Owner-tested; multiplayer not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Mug_Smashers/MugSmashers_Pocket.zip) |
| [The Berlin Wall](../The_Berlin_Wall/) | 🟠 In development | No release | Not verified | Not verified on Pocket | None |
| [Space Gun](../Space_Gun/) | 🟠 In development | No release | Not verified | Not verified on Pocket | None |
| [Dragon Gun](../Dragon_Gun/) | 🟠 In development | No release | Not verified | Not verified on Pocket | None |
| [Bonze Adventure](../Bonze_Adventure/) | Released | 1.0.0 (P011) | Horizontal | Owner-tested; multiplayer not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Bonze_Adventure/BonzeAdventure_Pocket.zip) |
| [Gals Panic II](../Gals_Panic_II/) | In development — P029 experimental preview; known percentage/background issues; timing not closed | P029 (0.29.0-experimental) | Vertical | Not fully qualified | [Experimental ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Gals_Panic_II/GalsPanicII_Pocket.zip) |
| [Asuka & Asuka](../Asuka_and_Asuka/) | Released | 1.0.0 (P011) | Vertical | Owner-tested; multiplayer not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Asuka_and_Asuka/Asuka_Pocket.zip) |
| [Sega System 1 / 2](../Sega_System_1_2/) | In development | No release | Varies by title | Not verified on Pocket | None |

> **Released** means a public installable package, not a promise that every feature or configuration is fully qualified. B.Rap Boys M15 retains the documented timing qualification caveat; CPS III P066 is a historical, non-timing-closed experimental preview. Original arcade orientation and multiplayer do not automatically imply equivalent Pocket options.

## ROM Builder and feature notes

| Core | Input archive | Control reference | ROM Builder |
| --- | --- | --- | --- |
| Chack'n Pop | `chaknpop.zip` | [Guide](../Chack_n_Pop/README.md) | Included; [setup](ROM_BUILDER_GUIDE.md) |
| Turtle Ship | `turtship.zip (regional variants available)` | [Guide](../Turtle_Ship/README.md) | Included; [setup](ROM_BUILDER_GUIDE.md) |
| Pack 'n Bang Bang | `packbang.zip` | [Guide](../Pack_n_Bang_Bang/README.md) | Included; [setup](ROM_BUILDER_GUIDE.md) |
| B.Rap Boys | `brapboys.zip (World)` | [Guide](../B_Rap_Boys/README.md) | Included; [setup](ROM_BUILDER_GUIDE.md) |
| Blood Warrior | `bloodwar.zip` | [Guide](../Blood_Warrior/README.md) | Included; [setup](ROM_BUILDER_GUIDE.md) |
| Toki | `toki.zip` / `juju.zip` (parent if needed) | [Guide](../Toki/README.md) | Included; [setup](ROM_BUILDER_GUIDE.md) |
| Capcom CPS III | `Package-specific` | [Guide](../CPS3/README.md) | Historical package-specific builder |
| Gorf | Not finalized | [Development page](../Gorf/README.md) | Not released |
| Mug Smashers | mugsmash.zip | [Guide](../Mug_Smashers/README.md) | Included; [setup](ROM_BUILDER_GUIDE.md) |
| The Berlin Wall | Not finalized | [Development page](../The_Berlin_Wall/README.md) | Not released |
| Space Gun | Not finalized | [Development page](../Space_Gun/README.md) | Not released |
| Dragon Gun | Not finalized | [Development page](../Dragon_Gun/README.md) | Not released |
| Bonze Adventure | `bonzeadv.zip` and `cchip.zip` | [Guide](../Bonze_Adventure/README.md) | Included; [setup](ROM_BUILDER_GUIDE.md) |
| Gals Panic II | Parent / regional MAME archives | [Guide](../Gals_Panic_II/) | Included; manual copy to Assets/gp2_bazset/common/ |
| Asuka & Asuka | `asuka.zip` (World) | [Guide](../Asuka_and_Asuka/README.md) | Included; [setup](ROM_BUILDER_GUIDE.md) |
| Sega System 1 / 2 | [30 staged MAME game/version profiles](../Sega_System_1_2/#planned-game-and-mame-rom-catalogue) | [Development page](../Sega_System_1_2/) | Batch builder in development; not released |

High-score saving, link play, save states, filters and controller compatibility are **not assumed**. Check the individual game notes for confirmed features.
