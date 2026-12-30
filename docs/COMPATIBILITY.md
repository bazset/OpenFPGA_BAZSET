<div align="center">
<img src="assets/bazset-logo-transparent.png" alt="BAZSET" width="180">

# Core compatibility dashboard

**Your guide to BAZSET's Analogue Pocket arcade cores**

[🎮 Arcade Collection](https://bazset.github.io/OpenFPGA_BAZSET/) · [GitHub catalogue](../README.md) · [ROM Builder guide](ROM_BUILDER_GUIDE.md) · [MRA coverage](MRA_COVERAGE.md) · [What's new](WHATS_NEW.md)

**77 released · 1 development / experimental · 78 total**

</div>

---

## At a glance

Each [game guide](../README.md) lists the build, original display and testing limits alongside a challenge or a detail to watch for. Qix and Kyugo Arcade Collection are now released with RodimusFVC permission.

This dashboard tracks **public packages**, not private test builds. Released cores are listed first, A–Z, followed by projects still in development or offered as experimental previews.

- 🟢 **Released** — a public installable package is available.
- 🟠 **Development / experimental** — not a fully qualified public release; see the individual notes.

[Released cores](#released-cores) · [Development projects](#development-and-experimental) · [ROM Builder and controls](#rom-builder-and-controls)

## Released cores

<!-- catalogue:status:released -->
| Core | Status | Published version | Original display | Multiplayer notes | Download |
| --- | --- | --- | --- | --- | --- |
| [Asuka Shoot 'em Up Collection](../Asuka_and_Asuka/) | 🟢 Released | 1.0.3 (P011) | Vertical | Four owner-tested game families, five selectable sets; multiplayer not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Asuka_and_Asuka/Asuka_Pocket.zip) |
| [Atari 68K Multicore](../Atari68K/) | Released | 1.0.0 | Horizontal | Owner-tested as an all-games pack; not every set individually verified. Xybots: Twist Left has no Pocket button (L is Pause), so you can only twist right; Vindicators and Vindicators Part II were built for twin sticks; the second tread is only partly controllable; Marble Madness, Road Runner, Road Blasters, Blasteroids and Bad Lands had analog controls; on Pocket they use the D-pad; If a game does not load after you played a different one, power the Pocket off and on; High scores and settings are not saved; DIP switches are fixed at the arcade defaults; Dock and multiplayer not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Atari68K/Atari68K_Pocket.zip) |
| [B.Rap Boys](../B_Rap_Boys/) | 🟢 Released | M15 (0.1.1-m15) | Horizontal | Three-player mapping documented; external controllers not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/B_Rap_Boys/BRapBoys_Pocket.zip) |
| [Bally Midway MCR](../MidwayMCR/) | Released | 1.0.0 | Horizontal and vertical | Owner-tested; timing passes (+0.117 ns worst slack); not every set individually verified; Solar Fox (Cabaret) is not included; 480-line interlaced picture modes show half the vertical detail; no Journey or Two Tigers tape music; high scores and game settings are not saved; no DIP switch menu; Dock and players 2 to 4 not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/MidwayMCR/MidwayMCR_Pocket.zip) |
| [Bally/Sente SAC-1 Multicore](../BallySente/) | Released | 1.0.0 | Horizontal | Owner-played on Analogue Pocket; timing passes; not every set verified on hardware; Shrike Avenger has not been confirmed to boot (it did not in simulation); sound was compared with MAME in simulation for Chicken Shift only; trackball, dial, stick and gun games use the D-pad or a docked controller stick; no save file, so high scores and operator settings are not kept; no mouse, spinner, screen flip or cabinet artwork; no DIP switch menu; players 2-4 not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/BallySente/BallySente_Pocket.zip) |
| [Blood Warrior](../Blood_Warrior/) | 🟢 Released | R16 (0.1.1) | Horizontal | Multiplayer not independently verified on Pocket | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Blood_Warrior/BloodWarrior_Pocket.zip) |
| [Bonk's Adventure](../Bonks_Adventure/) | Released | 1.0.0 (B01/P001) | Horizontal | Owner-tested; multiplayer not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Bonks_Adventure/BonksAdventure_Pocket.zip) |
| [Bonze Adventure](../Bonze_Adventure/) | 🟢 Released | 1.0.1 (P011) | Horizontal | Owner-tested; multiplayer not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Bonze_Adventure/BonzeAdventure_Pocket.zip) |
| [Capcom 6809 Multicore](../Capcom6809/) | Released | 1.0.0 | Horizontal and vertical | Owner-tested; timing passes (+1.849 ns worst setup slack); not every set individually verified; high scores are not saved; games use their default DIP settings; Dock and player 2 not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Capcom6809/Capcom6809_Pocket.zip) |
| [Capcom CPS III](../CPS3/) | 🟢 Released | 1.0.0 (P1285) | Horizontal | All six CPS III games in one core, including Street Fighter III: 3rd Strike, with the full six-button layout. | [Download](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/CPS3/CPS3_Pocket.zip) |
| [Capcom Z80](../CapcomZ80/) | Released | 1.0.0 | Horizontal and vertical | Owner-tested; timing passes (+0.108 ns worst slack); not every set individually verified; high scores are not saved; no DIP switch menu; Dock and players 2 to 4 not verified; Fire Ball sound was very quiet in simulation | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/CapcomZ80/CapcomZ80_Pocket.zip) |
| [Chack'n Pop](../Chack_n_Pop/) | 🟢 Released | B01 | Horizontal | Multiplayer not independently verified on Pocket | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Chack_n_Pop/ChacknPop_Pocket.zip) |
| [Chase H.Q.](../Chase_HQ/) | Released | 1.0.0 | Horizontal | Owner-tested build; 1.0.0 adds only a new button layout; 651 game-clock paths miss the slow corner (worst -3.68 ns); SDRAM pins pass; Dock not supported; high scores not saved | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Chase_HQ/ChaseHQ_Pocket.zip) |
| [Diamond Run](../Diamond_Run/) | Released | 1.0.0 (P001) | Horizontal | Owner-tested; timing passed; Dock and alternate-player operation not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Diamond_Run/Diamond_Run_Pocket.zip) |
| [Diver Boy](../Diver_Boy/) | Released | 1.0.0 (P001) | Horizontal | Owner-tested P001; internal timing passes at four corners, +0.863 ns worst setup slack; memory timing uses assumed board delays; Dock and player 2 not verified; high scores are not saved | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Diver_Boy/DiverBoy_Pocket.zip) |
| [Dooyong Arcade](../Dooyong_Arcade/) | Released | 1.0.1 (P004) | Horizontal and vertical | Owner-tested; formal timing failed (-10.791 ns); Dock/multiplayer not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Dooyong_Arcade/Dooyong_Arcade_Pocket.zip) |
| [Dragon Gun](../Dragon_Gun/) | Released | 1.0.0 (Q205) | Horizontal | Owner-tested; four internal timing corners pass. Detailed board/region checklist not independently recorded. | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Dragon_Gun/Dragon_Gun_Pocket.zip) |
| [Dyger](../Dyger/) | Released | 1.0.0 | Vertical (ROT270) | Owner-tested; substituted PROMs | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Dyger/Dyger_Pocket.zip) |
| [Dynamite Duke Multicore](../DynamiteDuke/) | Released | 1.0.0 | Horizontal | Timing passes; in simulation Dynamite Duke reaches Mission 1 with sprites and sound and The Double Dynamites boots to title; the other sets were not simulated; per-set hardware results are not recorded; no save file, so high scores are not kept; Dock and player 2 not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/DynamiteDuke/DynamiteDuke_Pocket.zip) |
| [EXPRO-02 Arcade Collection](../Fantasia/) | 🟢 Released | 1.0.0 (P037) | Horizontal and vertical | 34 profiles; native builder and real-MAME MRA+EXP2 parity 34/34; 34 offline MRA recipes; no ROMs; owner-tested on Pocket; known issue: Fantasia CONTINUE text upside down | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Fantasia/EXPRO02_Pocket.zip) |
| [Galaxian Hardware](../Galaxian_Hardware/) | Released | 1.0.1 (P117, branding only) | Vertical | Owner-tested; 23/23 exact-ROM simulated startup; Dock not separately verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Galaxian_Hardware/Galaxian_Hardware_Pocket.zip) |
| [Gals Panic II](../Gals_Panic_II/) | Released | 1.0.1 | Vertical | Known issues: percentage can be wrong; some backgrounds fail to load; timing not closed, crashes possible; Dock and player 2 not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Gals_Panic_II/GalsPanicII_Pocket.zip) |
| [Gorf](../Gorf/) | Released | 1.1.0 (B02) | Vertical | Owner-tested with speech; multiplayer not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Gorf/Gorf_Pocket.zip) |
| [Great 1000 Miles Rally 2](../Great_1000_Miles_Rally_2/) | Released | 1.0.1 (B01/P001) | Horizontal | Owner-tested; Dock/multiplayer not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Great_1000_Miles_Rally_2/Great1000MilesRally2_Pocket.zip) |
| [Irem M62](../Irem_M62/) | Released | 1.0.3 (P014) | Horizontal and vertical | Owner-tested; multiplayer and Dock not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Irem_M62/IremM62_Pocket.zip) |
| [Irem M72](../IremM72/) | Released | 1.0.0 | Horizontal and vertical | Owner-tested; timing passes (+1.493 ns worst setup slack); not every set individually verified; high scores are not saved; no DIP switch menu; Dock and player 2 not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/IremM72/IremM72_Pocket.zip) |
| [Irem M75 Multicore](../IremM75/) | Released | 1.0.0 | Horizontal | Owner-tested; timing passes (+1.249 ns worst setup slack); not every set individually verified; high scores are not saved; games use their default DIP settings; Dock and player 2 not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/IremM75/IremM75_Pocket.zip) |
| [Kaneko Pandora Multicore](../KanekoPandora/) | Released | 1.0.0 | Horizontal | Owner-tested; timing passes (+1.967 ns worst setup slack); not every set individually verified; Dock and two players not verified; the Air Buster bootleg image differs from the upstream MRA checksum (all chips match by CRC); high scores are not saved; no DIP switch menu | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/KanekoPandora/KanekoPandora_Pocket.zip) |
| [Konami 82](../Konami82/) | Released | 1.0.0 | Horizontal and vertical | Owner-tested; timing passes (+0.067 ns worst slack); not every set individually verified; Yie Ar Kung-Fu main set (Version J) and Tutankham II are not included yet; high scores are not saved; no DIP switch menu; Dock and players 2 to 4 not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Konami82/Konami82_Pocket.zip) |
| [Konami Scramble](../Konami_Scramble/) | Released | 1.0.0 | Horizontal and vertical | Owner-tested; timing passes (+0.107 ns worst slack); not every set individually verified on hardware; dial games use the D-pad; high scores are not saved; no DIP switch menu; Dock and player 2 not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Konami_Scramble/KonamiScramble_Pocket.zip) |
| [Krull](../Krull/) | Released | 1.0.0 (P020) | Vertical | Owner-tested; Dock and multiplayer not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Krull/Krull_Pocket.zip) |
| [Kyugo Arcade Collection](../Kyugo_Arcade_Collection/) | Released | 1.0.1 (P001) | Mixed | Owner-tested P001; 76/76 timing checks passed, minimum slack +0.118 ns; Dock and multiplayer not independently verified. | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Kyugo_Arcade_Collection/Kyugo_Arcade_Collection_Pocket.zip) |
| [Leland Multicore](../Leland/) | Released | 1.0.0 | Horizontal | All six games owner-tested; timing passes; video is retimed from the arcade 65.95 Hz to 60 Hz; no save file, so settings and high scores are not kept; the operator service menu is not mapped; Dock and player 2 not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Leland/Leland_Pocket.zip) |
| [Locked 'n Loaded](../Locked_n_Loaded/) | Released | 1.0.0 (L002) | Horizontal | Owner accepted L002 for release; four internal timing corners pass. Detailed two-player, Dock and external-interface checks not independently logged. | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Locked_n_Loaded/Locked_n_Loaded_Pocket.zip) |
| [Mach Breakers](../Mach_Breakers/) | Released | 1.0.1 (P002) | Horizontal | Owner-tested P002; internal timing passes at four corners, +0.180 ns worst setup slack; memory timing uses assumed board delays; Dock and extra players not verified; high scores and settings are not saved | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Mach_Breakers/MachBreakers_Pocket.zip) |
| [Meikyū Jima](../Meikyu_Jima/) | Released | 1.0.0 (B01/P004) | Horizontal | Owner-tested P004; timing passed; Dock/alternate-player operation not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Meikyu_Jima/MeikyuJima_Pocket.zip) |
| [Mr. Do!](../Mr_Do/) | Released | 1.0.0 (P014) | Vertical | Owner-tested; formal timing closure outstanding; Dock/multiplayer not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Mr_Do/MrDo_Pocket.zip) |
| [Mug Smashers](../Mug_Smashers/) | 🟢 Released | 1.0.0 (P012) | Horizontal | Owner-tested; multiplayer not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Mug_Smashers/MugSmashers_Pocket.zip) |
| [Mysterious Stones](../Mysterious_Stones/) | Released | 1.0.0 (P001) | Portrait | Owner-tested; multiplayer and Dock not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Mysterious_Stones/MysteriousStones_Pocket.zip) |
| [Namco System 1 Multicore](../NamcoSystem1/) | Released | 1.0.0 | Horizontal and vertical | Owner-tested; timing passes (+0.650 ns worst setup slack); not every set individually verified; no pause; high scores are not saved; games use their default DIP settings; Dock and player 2 not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/NamcoSystem1/NamcoSystem1_Pocket.zip) |
| [Nichibutsu Armed F](../NichibutsuArmedF/) | Released | 1.0.0 | Vertical | Owner-tested on Analogue Pocket; timing passes; no save file, so high scores are not kept; Dock and player 2 not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/NichibutsuArmedF/NichibutsuArmedF_Pocket.zip) |
| [Nichibutsu M68000 Multicore](../NichibutsuM68000/) | Released | 1.0.0 | Vertical | Owner-tested on Analogue Pocket; timing passes; no save file, so high scores are not kept; Terra Cresta YM2203 (terracren) is not supported; Dock and player 2 not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/NichibutsuM68000/NichibutsuM68000_Pocket.zip) |
| [Nintendo 8080 Arcade Collection](../Nintendo_8080/) | Released | 1.0.1 (P008) | Vertical | Owner-tested; Dock and multiplayer not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Nintendo_8080/Nintendo8080_Pocket.zip) |
| [Nintendo VS. System](../NintendoVS/) | Released | 1.0.0 | Horizontal | Owner-tested; timing passes (+1.062 ns worst setup slack); not every set individually verified; no save file, so high scores are not kept; no DIP switch menu; Dock and player 2 not verified; two-screen sets and Vs. Platoon are not supported | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/NintendoVS/NintendoVS_Pocket.zip) |
| [Pacific Novelty Multicore](../PacificNovelty/) | Released | 1.0.0 | Horizontal and vertical | Owner-tested; timing passes (+0.119 ns worst slack); nothing is saved (no high scores); two-player controls and Dock not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/PacificNovelty/PacificNovelty_Pocket.zip) |
| [Pack 'n Bang Bang](../Pack_n_Bang_Bang/) | 🟢 Released | B02 (1.0.1) | Vertical (original ROT90) | Original arcade supports 2; Pocket not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Pack_n_Bang_Bang/PackNBangBang_Pocket.zip) |
| [PlayChoice-10 Multicore](../PlayChoice10/) | Released | 1.0.0 | Horizontal | Owner-tested; timing passes (+0.122 ns worst slack); not every set individually verified; nothing is saved (including the Punch-Out!! battery save); light gun shooting and Dock not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/PlayChoice10/PlayChoice10_Pocket.zip) |
| [Puckman Multi](../Puckman_Multi/) | Released | 1.1.1 | Per game | Owner-tested on Pocket including Ms. Pac-Man; other sets not individually verified; internal timing passes, +0.121 ns worst slack; external I/O unconstrained; Dock, player 2 and non-vertical rotation not verified; fixed DIP settings | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Puckman_Multi/Puckman_Multi_Pocket.zip) |
| [Qix](../Qix/) | Released | 1.0.0 (P015) | Vertical | Owner-tested P015; reported minimum internal timing slack +0.151 ns; Dock, multiplayer and persistent NVRAM not independently verified. | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Qix/Qix_Pocket.zip) |
| [Sega System 1 / 2](../Sega_System_1_2/) | Released | 1.0.1 (P001) | Varies by title | Owner smoke test passed; full catalogue and multiplayer unverified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Sega_System_1_2/SegaSystem12_Pocket.zip) |
| [Sega System 16](../Sega_System_16/) | Released | 1.0.0 | Horizontal and vertical | Owner-tested; timing passes (+0.366 ns worst setup slack); not every set individually verified; high scores are not saved; no DIP switch menu; Dock and player 2 not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Sega_System_16/SegaSystem16_Pocket.zip) |
| [Sega System E Arcade Multi](../Sega_System_E/) | Released | 1.0.1 (P003) | Horizontal and vertical | Owner-tested; multiplayer and Dock not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Sega_System_E/Sega_System_E_Pocket.zip) |
| [Sega VIC Dual](../Sega_VIC_Dual/) | Released | 1.0.0 | Horizontal and vertical | Owner-tested; timing passes (+0.110 ns worst slack); not every set individually verified on hardware; high scores are not saved; no DIP switch menu; Dock and player 2 not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Sega_VIC_Dual/SegaVICDual_Pocket.zip) |
| [Seibu SPI Multicore](../SeibuSPI/) | Released | 1.0.0 | Vertical and horizontal | All five games owner-tested; timing passes (+0.414 ns worst setup slack); settings and high scores are not saved; no pause; Dock and player 2 not verified; E-Jan High School not included (no mahjong input) | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/SeibuSPI/SeibuSPI_Pocket.zip) |
| [Seicross Arcade Multi](../Seicross/) | Released | 1.0.2 (P001) | Horizontal and vertical | Five selectable sets including Sector Zone and Radical Radial (Japan); owner-tested; multiplayer and Dock not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Seicross/Seicross_Pocket.zip) |
| [Seta 68K Arcade Collection](../Seta_68K/) | Released | 1.0.1 (P069R) | Mixed horizontal/vertical | Timing closed; owner-tested Pocket; Dock not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Seta_68K/Seta_68K_Arcade_Collection_Pocket.zip) |
| [SNK 68K](../SNK68/) | Released | 1.0.0 | Horizontal and vertical | All games owner-tested; timing passes; high scores are not saved; DIP switches are fixed at the arcade factory defaults; rotary control is on L and R; Dock and player 2 not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/SNK68/SNK68_Pocket.zip) |
| [Solomon's Key](../Solomons_Key/) | Released | 1.0.0 (P002) | Horizontal | Owner-tested; timing unqualified; multiplayer not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Solomons_Key/SolomonsKey_Pocket.zip) |
| [Space Gun](../Space_Gun/) | Released | 1.0.0 (P077) | Horizontal | Owner-tested P077; timing passes at four corners, +0.424 ns worst setup slack, with assumed board delays; 27 ports unconstrained; Dock, player 2 and saved calibration not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Space_Gun/SpaceGun_Pocket.zip) |
| [Sunsoft Arcade Collection](../Sunsoft_Arcade_Collection/) | Released | 1.0.1 (P004) | Horizontal 240 x 224 | Owner-tested; seven titles; Pettan Pyuu HLE provisional; Dock/multiplayer not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Sunsoft_Arcade_Collection/SunsoftArcadeCollection_Pocket.zip) |
| [Taito F2 Arcade Collection](../Taito_F2/) | Released | 1.0.2 (P106) | Horizontal and vertical | Owner-tested P106; timing passed; Dock/multiplayer not separately verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Taito_F2/Taito_F2_Pocket.zip) |
| [Taito L System](../Taito_L_System/) | Released | 1.0.0 (P005) | Horizontal and vertical | Owner-tested; formal timing closure outstanding; Dock/multiplayer not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Taito_L_System/Taito_L_System_Pocket.zip) |
| [Technos 6502](../Technos6502/) | Released | 1.0.0 | Horizontal and vertical | Owner-tested; timing passes (+0.118 ns worst slack); not every set individually verified; high scores are not saved; no DIP switch menu; Dock and players 2 to 4 not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Technos6502/Technos6502_Pocket.zip) |
| [Technos 68000 Multicore](../Technos68K/) | Released | 1.0.0 | Horizontal | Owner-tested; timing passes (+1.127 ns worst setup slack); not every set individually verified; Dock and players 3 and 4 not verified; high scores are not saved; no DIP switch menu | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Technos68K/Technos68K_Pocket.zip) |
| [Technos 6809](../Technos6809/) | Released | 1.0.0 | Horizontal and vertical | Owner-tested; timing passes (+0.319 ns worst setup slack); not every set individually verified; no pause; high scores are not saved; DIP switches are raw bit flips; Dock and player 2 not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Technos6809/Technos6809_Pocket.zip) |
| [Tehkan Z80 Multicore](../TehkanZ80/) | Released | 1.0.0 | Mixed | Owner-tested on Analogue Pocket; timing passes; not every set individually verified on hardware; Silk Worm (World, Conversion) is not included; trackball games use the D-pad or a docked left stick; no save file, so high scores are not kept; no mouse, screen flip or cabinet artwork; no DIP switch menu; player 2 not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/TehkanZ80/TehkanZ80_Pocket.zip) |
| [The Berlin Wall](../The_Berlin_Wall/) | 🟢 Released | 1.0.0 (B01/P013) | Horizontal | Owner-tested; multiplayer not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/The_Berlin_Wall/BerlinWall_Pocket.zip) |
| [The Outfoxies](../The_Outfoxies/) | Released | 1.0.1 (P002) | Horizontal | Owner-tested P002; internal timing passes at four corners, +0.109 ns worst setup slack; memory timing uses assumed board delays; Dock and extra players not verified; high scores and settings are not saved | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/The_Outfoxies/Outfoxies_Pocket.zip) |
| [Toaplan 68k Multicore](../Toaplan68K/) | Released | 1.0.0 | Horizontal and vertical | Owner-tested; timing passes (+0.446 ns worst setup slack); not every set individually verified; high scores are not saved; no DIP switch menu; Dock and player 2 not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Toaplan68K/Toaplan68K_Pocket.zip) |
| [Toki](../Toki/) | 🟢 Released | P024 (0.24.4) | Horizontal | Owner-tested baseline; multiplayer not qualified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Toki/Toki_Pocket.zip) |
| [Turtle Ship](../Turtle_Ship/) | 🟢 Released | B01 | Horizontal | Multiplayer not independently verified on Pocket | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Turtle_Ship/TurtleShip_Pocket.zip) |
| [Universal Do! Castle Family](../Mr_Do_Castle_Family/) | Released | 1.0.0 (B01/P005) | Per-title portrait/landscape | Owner-tested; multiplayer and Dock not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Mr_Do_Castle_Family/DoCastleFamily_Pocket.zip) |
| [UPL Arcade Collection](../UPL_Arcade_Collection/) | Released | 1.0.0 (P010) | Horizontal and vertical | Owner-tested; 16-set ROM loading and simulation passed; timing passed; Dock not separately verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/UPL_Arcade_Collection/UPL_Arcade_Collection_Pocket.zip) |
| [Williams Multicore](../Williams/) | Released | 1.0.0 | Horizontal and vertical | Owner-tested; timing passes (+0.120 ns worst slack); not every game individually verified; Speed Ball, Turkey Shoot and Conquest use the D-pad in place of trackball, gun and dial; high scores and game settings are not saved; no DIP switch menu; the alternate and bootleg versions from the MiSTer core are not included; Dock and player 2 not verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Williams/Williams_Pocket.zip) |
| [Wizard of Wor](../Wizard_of_Wor/) | Released | 1.0.0 (P017) | Horizontal | Owner-tested; timing passed; Dock and multiplayer not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Wizard_of_Wor/WizardOfWor_Pocket.zip) |
| [Xexex](../Xexex/) | Released | 1.0.0 | Horizontal | Owner-tested. Choosing another version from inside the running core hung on the loading squares in one test build; quit the core and open it again to change version; Dock and player 2 not verified; High scores and settings are not saved; Settings are fixed at the factory defaults; Not every version checked in every stage | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Xexex/Xexex_Pocket.zip) |
| [Zero Team USA](../Zero_Team_USA/) | Released | 0.1.0 (P011ZA) | Horizontal | Owner-tested on Pocket; Dock and multiplayer not independently verified | [ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Zero_Team_USA/ZeroTeamUSA_Pocket.zip) |

## Development and experimental

<!-- catalogue:status:development -->
| Core | Status | Published version | Original display | Multiplayer notes | Download |
| --- | --- | --- | --- | --- | --- |
| [Primal Rage II](../Primal_Rage_II/) | 🟠 In development — experimental preview | P083 (0.83.0-experimental) | Horizontal | Experimental; animation, sound and background faults remain | [Experimental ZIP](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Primal_Rage_II/PrimalRageII_Pocket.zip) |

> **Released** means a public installable package, not a promise that every feature or configuration is fully qualified. B.Rap Boys M15 retains the documented timing qualification caveat. Original arcade orientation and multiplayer do not automatically imply equivalent Pocket options.

## ROM Builder and controls

**Menu artwork** · The December 12 artwork update for Irem M62, Mr. Do!, Nintendo 8080, Sega System E, Sunsoft and Taito L preserves all six tested bitstreams. The compatibility notes above still apply. [Update the picture without rebuilding your ROMs](ROM_BUILDER_GUIDE.md#pocket-menu-artwork).

All public packages omit game ROMs. Use the included builder where provided and supply your own compatible ROM archives. See the [illustrated ROM Builder guide](ROM_BUILDER_GUIDE.md).

### Released — ROM requirements

<!-- catalogue:rom:released -->
| Core | Input archive | Control reference | ROM Builder |
| --- | --- | --- | --- |
| [Asuka Shoot 'em Up Collection](../Asuka_and_Asuka/) |asuka.zip, earthjkr.zip, galmedes.zip, asukaj.zip, mofflott.zip | [Guide](../Asuka_and_Asuka/README.md) | Included; [setup](ROM_BUILDER_GUIDE.md) |
| [Atari 68K Multicore](../Atari68K/) | 93 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Atari68K/BAZSET_Atari68K_ROM_Builder.exe) · [MRAs](../Atari68K/mra/README.md) | Assets/atari68k/common/ |
| [B.Rap Boys](../B_Rap_Boys/) | `brapboys.zip (World)` | [Guide](../B_Rap_Boys/README.md) | Included; [setup](ROM_BUILDER_GUIDE.md) |
| [Bally Midway MCR](../MidwayMCR/) | 33 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/MidwayMCR/BAZSET_MidwayMCR_ROM_Builder.exe) - [MRAs](../MidwayMCR/mra/README.md) | Assets/midwaymcr/common/ |
| [Bally/Sente SAC-1 Multicore](../BallySente/) | 40 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/BallySente/BAZSET_BallySente_ROM_Builder.exe) - [MRAs](../BallySente/mra/README.md) | Assets/ballysente/common/ |
| [Blood Warrior](../Blood_Warrior/) | `bloodwar.zip`, `oedfight.zip` (parent `bloodwar.zip` if needed) | [Guide](../Blood_Warrior/README.md) | Included; [setup](ROM_BUILDER_GUIDE.md) |
| [Bonk's Adventure](../Bonks_Adventure/) | `bonkadv.zip` (World) | [Guide](../Bonks_Adventure/README.md) | Included; [setup](ROM_BUILDER_GUIDE.md) |
| [Bonze Adventure](../Bonze_Adventure/) |`bonzeadv.zip` and `cchip.zip`, jigkmgri.zip | [Guide](../Bonze_Adventure/README.md) | Included; [setup](ROM_BUILDER_GUIDE.md) |
| [Capcom 6809 Multicore](../Capcom6809/) | 21 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Capcom6809/BAZSET_Capcom6809_ROM_Builder.exe) · [MRAs](../Capcom6809/mra/README.md) | Assets/capcom6809/common/ |
| [Capcom CPS III](../CPS3/) | `MAME 0.289` | [Guide](../CPS3/README.md) | Windows GUI and public Pocket Manager |
| [Capcom Z80](../CapcomZ80/) | 26 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/CapcomZ80/BAZSET_CapcomZ80_ROM_Builder.exe) - [MRAs](../CapcomZ80/mra/README.md) | Assets/capcomz80/common/ |
| [Chack'n Pop](../Chack_n_Pop/) | `chaknpop.zip` | [Guide](../Chack_n_Pop/README.md) | Included; [setup](ROM_BUILDER_GUIDE.md) |
| [Chase H.Q.](../Chase_HQ/) | chasehq.zip | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Chase_HQ/BAZSET_ChaseHQ_ROM_Builder.exe) · [MRAs](../Chase_HQ/mra/README.md) | Assets/chasehq/common/ |
| [Diamond Run](../Diamond_Run/) | `diamrun.zip` | [Guide](../Diamond_Run/README.md) | Included Windows GUI; [setup](ROM_BUILDER_GUIDE.md) |
| [Diver Boy](../Diver_Boy/) | diverboy.zip | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Diver_Boy/BAZSET_DiverBoy_ROM_Builder.exe) · [MRAs](../Diver_Boy/mra/README.md) | Assets/diverboy/common/ |
| [Dooyong Arcade](../Dooyong_Arcade/) | 25 MAME 0.289 variants, see game guide | [Guide](../Dooyong_Arcade/README.md) | Included Windows GUI; [setup](ROM_BUILDER_GUIDE.md) |
| [Dragon Gun](../Dragon_Gun/) | US/Japan authenticated DGR2. **Requires a MAME 0.290 or newer ROM set** | [Guide](../Dragon_Gun/ROM_BUILDER_GUIDE.md) | Windows GUI; builder-only MRA (custom preprocessing required) |
| [Dyger](../Dyger/) | dyger.zip, turtship.zip | [Guide](../Dyger/README.md) | Included Windows GUI; [setup](ROM_BUILDER_GUIDE.md) |
| [Dynamite Duke Multicore](../DynamiteDuke/) | 7 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/DynamiteDuke/BAZSET_DynamiteDuke_ROM_Builder.exe) - [MRAs](../DynamiteDuke/mra/README.md) | Assets/dynduke/common/ |
| [EXPRO-02 Arcade Collection](../Fantasia/) | 34 B96 source recipes; user-owned MAME ZIPs; missw02 exact u81/u80 CRCs verified | [Guide](../Fantasia/README.md) / [MRA + EXP2 recipes](../Fantasia/mra/README.md) | Native Windows GUI and pinned mra-tools-c/EXP2 wrapper real-MAME parity 34/34 |
| [Galaxian Hardware](../Galaxian_Hardware/) | 23 selectable sets (21 named titles); [exact set list](../Galaxian_Hardware/#games) | [Controls](../Galaxian_Hardware/#play-controls) | Included Windows GUI; [setup](ROM_BUILDER_GUIDE.md) |
| [Gals Panic II](../Gals_Panic_II/) | Parent / regional MAME archives | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Gals_Panic_II/BAZSET_GP2_Pocket_ROM_Builder_P024_Memguard_InstallSafe.exe) · [MRAs](../Gals_Panic_II/mra/README.md) | Assets/gp2_bazset/common/ |
| [Gorf](../Gorf/) | `gorf.zip` (World, 8 chips) and `votrsc01.zip` (sc01.bin) | [Guide](../Gorf/README.md) | Included Windows GUI; Python fallback; [setup](ROM_BUILDER_GUIDE.md) |
| [Great 1000 Miles Rally 2](../Great_1000_Miles_Rally_2/) |gtmr2.zip (gtmr2a merged), gtmr2u.zip | [Guide](../Great_1000_Miles_Rally_2/README.md) | Included native Windows GUI; [setup](ROM_BUILDER_GUIDE.md) |
| [Irem M62](../Irem_M62/) |ldrun.zip, ldrun2.zip, ldrun3.zip, ldrun4.zip, kungfum.zip, horizon.zip, battroad.zip, kidniki.zip, spelunkr.zip, spelunk2.zip, youjyudn.zip, spartanx.zip, spelunkrj.zip, ldrun3jc.zip, yanchamr.zip | [Guide](../Irem_M62/README.md) | Included Windows GUI; [setup](ROM_BUILDER_GUIDE.md) |
| [Irem M72](../IremM72/) | 49 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/IremM72/BAZSET_IremM72_ROM_Builder.exe) · [MRAs](../IremM72/mra/README.md) | Assets/irem_m72/common/ |
| [Irem M75 Multicore](../IremM75/) | 21 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/IremM75/BAZSET_IremM75_ROM_Builder.exe) · [MRAs](../IremM75/mra/README.md) | Assets/iremm75/common/ |
| [Kaneko Pandora Multicore](../KanekoPandora/) | 13 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/KanekoPandora/BAZSET_KanekoPandora_ROM_Builder.exe) &middot; [MRAs](../KanekoPandora/mra/README.md) | Assets/kpandora/common/ |
| [Konami 82](../Konami82/) | 86 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Konami82/BAZSET_Konami82_ROM_Builder.exe) - [MRAs](../Konami82/mra/README.md) | Assets/konami82/common/ |
| [Konami Scramble](../Konami_Scramble/) | 22 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Konami_Scramble/BAZSET_KonamiScramble_ROM_Builder.exe) - [MRAs](../Konami_Scramble/mra/README.md) | Assets/konami_scramble/common/ |
| [Krull](../Krull/) | krull.zip | [Guide](../Krull/README.md) | Included Windows GUI; [setup](ROM_BUILDER_GUIDE.md) |
| [Kyugo Arcade Collection](../Kyugo_Arcade_Collection/) | airwolf.zip, flashgal.zip, gyrodine.zip, legend.zip, repulse.zip, srdmissn.zip | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Kyugo_Arcade_Collection/BAZSET_Kyugo_ROM_Builder.exe) · [MRAs](../Kyugo_Arcade_Collection/mra/README.md) | Assets/kyugo/common/ |
| [Leland Multicore](../Leland/) | 6 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Leland/BAZSET_Leland_ROM_Builder.exe) - [MRAs](../Leland/mra/README.md) | Assets/leland/common/ |
| [Locked 'n Loaded](../Locked_n_Loaded/) | `lockloadu.zip` (US; merged parent `lockload.zip` where required) | [Guide](../Locked_n_Loaded/ROM_BUILDER_GUIDE.md) | Windows GUI; LNL1 builder required (MRA raw reference only) |
| [Mach Breakers](../Mach_Breakers/) | machbrkr.zip + namcoc75.zip | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Mach_Breakers/BAZSET_MachBreakers_ROM_Builder.exe) · [MRAs](../Mach_Breakers/mra/README.md) | Assets/machbreakers/common/ |
| [Meikyū Jima](../Meikyu_Jima/) | kikcubic.zip (Japan) | [Guide](../Meikyu_Jima/#play-controls) | Included Windows GUI; [setup](ROM_BUILDER_GUIDE.md) |
| [Mr. Do!](../Mr_Do/) | mrdo.zip | [Guide](../Mr_Do/README.md) | Included Windows GUI; [setup](ROM_BUILDER_GUIDE.md) |
| [Mug Smashers](../Mug_Smashers/) | `mugsmash.zip` | [Guide](../Mug_Smashers/README.md) | Included; [setup](ROM_BUILDER_GUIDE.md) |
| [Mysterious Stones](../Mysterious_Stones/) | mystston.zip / myststono.zip / myststonoi.zip | [Guide](../Mysterious_Stones/README.md) | Included Windows GUI; [setup](ROM_BUILDER_GUIDE.md) |
| [Namco System 1 Multicore](../NamcoSystem1/) | 51 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/NamcoSystem1/BAZSET_NamcoSystem1_ROM_Builder.exe) · [MRAs](../NamcoSystem1/mra/README.md) | Assets/namcos1/common/ |
| [Nichibutsu Armed F](../NichibutsuArmedF/) | 12 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/NichibutsuArmedF/BAZSET_NichibutsuArmedF_ROM_Builder.exe) - [MRAs](../NichibutsuArmedF/mra/README.md) | Assets/armedf/common/ |
| [Nichibutsu M68000 Multicore](../NichibutsuM68000/) | 10 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/NichibutsuM68000/BAZSET_NichibutsuM68000_ROM_Builder.exe) - [MRAs](../NichibutsuM68000/mra/README.md) | Assets/nichibutsu68k/common/ |
| [Nintendo 8080 Arcade Collection](../Nintendo_8080/) |sheriff.zip, spacefev.zip, highsplt.zip, spacelnc.zip, helifire.zip, bandido.zip | [Guide](../Nintendo_8080/README.md) | Included Windows GUI; [setup](ROM_BUILDER_GUIDE.md) |
| [Nintendo VS. System](../NintendoVS/) | 28 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/NintendoVS/BAZSET_NintendoVS_ROM_Builder.exe) · [MRAs](../NintendoVS/mra/README.md) | Assets/nintendovs/common/ |
| [Pacific Novelty Multicore](../PacificNovelty/) | 5 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/PacificNovelty/BAZSET_PacificNovelty_ROM_Builder.exe) - [MRAs](../PacificNovelty/mra/README.md) | Assets/pacificnovelty/common/ |
| [Pack 'n Bang Bang](../Pack_n_Bang_Bang/) | `packbang.zip` | [Guide](../Pack_n_Bang_Bang/README.md) | Included; [setup](ROM_BUILDER_GUIDE.md) |
| [PlayChoice-10 Multicore](../PlayChoice10/) | 56 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/PlayChoice10/BAZSET_PlayChoice10_ROM_Builder.exe) - [MRAs](../PlayChoice10/mra/README.md) | Assets/playchoice10/common/ |
| [Puckman Multi](../Puckman_Multi/) | Your MAME sets (see guide) | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Puckman_Multi/BAZSET_PuckmanMulti_ROM_Builder.exe) · [MRAs](../Puckman_Multi/mra/README.md) | Assets/pacman_bf/common/roms/ |
| [Qix](../Qix/) | qix.zip | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Qix/BAZSET_Qix_ROM_Builder.exe) · [MRAs](../Qix/mra/README.md) | Assets/qix/common/ |
| [Sega System 1 / 2](../Sega_System_1_2/) | [59 game/version profiles](../Sega_System_1_2/#game-and-mame-rom-catalogue) | [Game guide](../Sega_System_1_2/) | Native batch builder and ROM preflight included |
| [Sega System 16](../Sega_System_16/) | 174 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Sega_System_16/BAZSET_SegaSystem16_ROM_Builder.exe) · [MRAs](../Sega_System_16/mra/README.md) | Assets/segas16/common/ |
| [Sega System E Arcade Multi](../Sega_System_E/) |fantzn2.zip, hangonjr.zip, megrescu.zip, opaopa.zip, ridleofp.zip, slapshtr.zip, tetrisse.zip, transfrm.zip, astrofl.zip | [Guide](../Sega_System_E/README.md) | Included Windows GUI; [setup](ROM_BUILDER_GUIDE.md) |
| [Sega VIC Dual](../Sega_VIC_Dual/) | 58 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Sega_VIC_Dual/BAZSET_SegaVICDual_ROM_Builder.exe) - [MRAs](../Sega_VIC_Dual/mra/README.md) | Assets/vicdual/common/ |
| [Seibu SPI Multicore](../SeibuSPI/) | 5 games, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/SeibuSPI/BAZSET_SeibuSPI_ROM_Builder.exe) | Assets/seibuspi/common/ |
| [Seicross Arcade Multi](../Seicross/) |seicross.zip, friskyt.zip, radrad.zip, sectrzon.zip, radradj.zip | [Guide](../Seicross/README.md) | Included Windows GUI; [setup](ROM_BUILDER_GUIDE.md) |
| [Seta 68K Arcade Collection](../Seta_68K/) | 27 primary MAME sets; [game list](../Seta_68K/#planned-game-targets) | [Controls](../Seta_68K/#play-controls) | [ROM Builder and MRA](../Seta_68K/mra/) |
| [SNK 68K](../SNK68/) | 15 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/SNK68/BAZSET_SNK68_ROM_Builder.exe) - [MRAs](../SNK68/mra/README.md) | Assets/snk68/common/ |
| [Solomon's Key](../Solomons_Key/) | solomon.zip (arcade) | [Guide](../Solomons_Key/README.md) | Included Windows GUI; [setup](ROM_BUILDER_GUIDE.md) |
| [Space Gun](../Space_Gun/) | spacegun.zip | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Space_Gun/BAZSET_SpaceGun_ROM_Builder.exe) · [MRAs](../Space_Gun/mra/README.md) | Assets/spacegun/common/ |
| [Sunsoft Arcade Collection](../Sunsoft_Arcade_Collection/) | ikki.zip, markham.zip, strnskil.zip, banbam.zip, farmer.zip, guiness.zip, pettanp.zip | [Guide](../Sunsoft_Arcade_Collection/README.md) | Included Windows GUI; [setup](ROM_BUILDER_GUIDE.md) |
| [Taito F2 Arcade Collection](../Taito_F2/) |26 primary MAME archives, cameltryj.zip, dinorexj.zip, dondokodj.zip, driftoutj.zip, euroch92j.zip, finalbj.zip, htherou.zip, runark.zip, gunfrontj.zip, mizubaku.zip, megablstj.zip, metalbj.zip, pulirulaj.zip, majest12j.zip, ninjakj.zip, thundfoxj.zip | [Game and ROM catalogue](../Taito_F2/#game-and-mame-rom-catalogue) | Included Windows GUI; [setup](ROM_BUILDER_GUIDE.md) |
| [Taito L System](../Taito_L_System/) | 35 MAME 0.289 variants, see game guide | [Guide](../Taito_L_System/README.md) | Included Windows GUI; [setup](ROM_BUILDER_GUIDE.md) |
| [Technos 6502](../Technos6502/) | 26 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Technos6502/BAZSET_Technos6502_ROM_Builder.exe) - [MRAs](../Technos6502/mra/README.md) | Assets/technos6502/common/ |
| [Technos 68000 Multicore](../Technos68K/) | 33 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Technos68K/BAZSET_Technos68K_ROM_Builder.exe) &middot; [MRAs](../Technos68K/mra/README.md) | Assets/technos68k/common/ |
| [Technos 6809](../Technos6809/) | 36 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Technos6809/BAZSET_Technos6809_ROM_Builder.exe) · [MRAs](../Technos6809/mra/README.md) | Assets/technos6809/common/ |
| [Tehkan Z80 Multicore](../TehkanZ80/) | 61 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/TehkanZ80/BAZSET_TehkanZ80_ROM_Builder.exe) - [MRAs](../TehkanZ80/mra/README.md) | Assets/tehkanz80/common/ |
| [The Berlin Wall](../The_Berlin_Wall/) | `berlwall.zip` (World) | [Guide](../The_Berlin_Wall/README.md) | Included; [setup](ROM_BUILDER_GUIDE.md) |
| [The Outfoxies](../The_Outfoxies/) | outfxies.zip + namcoc75.zip | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/The_Outfoxies/BAZSET_Outfoxies_ROM_Builder.exe) · [MRAs](../The_Outfoxies/mra/README.md) | Assets/outfoxies/common/ |
| [Toaplan 68k Multicore](../Toaplan68K/) | 74 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Toaplan68K/BAZSET_Toaplan68K_ROM_Builder.exe) · [MRAs](../Toaplan68K/mra/README.md) | Assets/toaplan68k/common/ |
| [Toki](../Toki/) | `toki.zip` / `juju.zip` (parent if needed) | [Guide](../Toki/README.md) | Included; [setup](ROM_BUILDER_GUIDE.md) |
| [Turtle Ship](../Turtle_Ship/) | `turtship.zip`, `turtshipj.zip`, `turtshipk.zip`, `turtshipkn.zip`, `turtshipko.zip` (parent `turtship.zip` if needed) | [Guide](../Turtle_Ship/README.md) | Included; [setup](ROM_BUILDER_GUIDE.md) |
| [Universal Do! Castle Family](../Mr_Do_Castle_Family/) | Nine MAME sets | [Guide](../Mr_Do_Castle_Family/README.md) | Included Windows GUI; [setup](ROM_BUILDER_GUIDE.md) |
| [UPL Arcade Collection](../UPL_Arcade_Collection/) | 16 MAME 0.289 sets; see [game guide](../UPL_Arcade_Collection/README.md) | [Guide](../UPL_Arcade_Collection/README.md) | Included Windows GUI; [setup](ROM_BUILDER_GUIDE.md) |
| [Williams Multicore](../Williams/) | 20 sets, see game guide | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Williams/BAZSET_Williams_ROM_Builder.exe) - [MRAs](../Williams/mra/README.md) | Assets/williamsmulti/common/ |
| [Wizard of Wor](../Wizard_of_Wor/) | `wow.zip` and `votrsc01.zip` | [Guide](../Wizard_of_Wor/README.md) | Included native Windows builder; [setup](ROM_BUILDER_GUIDE.md) |
| [Xexex](../Xexex/) | `xexex.zip` | [ROM Builder](https://github.com/bazset/OpenFPGA_BAZSET/raw/refs/heads/main/Xexex/BAZSET_Xexex_ROM_Builder.exe) · [MRAs](../Xexex/mra/README.md) | Assets/xexex/common/ |
| [Zero Team USA](../Zero_Team_USA/) | `zeroteam.zip` | [Guide](../Zero_Team_USA/README.md) | Included native Windows builder and MRA; [setup](ROM_BUILDER_GUIDE.md) |

### Development and experimental — ROM requirements

<!-- catalogue:rom:development -->
| Core | Input archive | Control reference | ROM Builder |
| --- | --- | --- | --- |
| [Primal Rage II](../Primal_Rage_II/) | primrag2.zip + coh1000w.zip + primrag2.vhd | [Guide](../Primal_Rage_II/) | Windows GUI in the ZIP |

High-score saving, link play, save states, filters and controller compatibility are **not assumed**. Check the individual game notes for confirmed features.

---

[Browse the Arcade Collection](https://bazset.github.io/OpenFPGA_BAZSET/) · [Report a core bug](https://github.com/bazset/OpenFPGA_BAZSET/issues/new?template=core_bug.yml)

**Happy Gaming!**


## December 13, 2026 - curated ROM compatibility update

No new FPGA compilation. Every listed new ROM and existing builder entry has passed the Windows conversion hash check. Regional variants are intentionally limited to avoid menu clutter. Rally 1 excluded because it already has an independent Library core.

- **Asuka and Asuka 1.0.2**: Asuka & Asuka (Japan).
- **Bonze Adventure 1.0.1**: Jigoku Meguri (Japan).
- **Great 1000 Miles Rally 2 1.0.1**: Great 1000 Miles Rally 2 (USA).
- **Irem M62 1.0.1**: Spartan X (Japan), Spelunker (Japan), Lode Runner III (Japan).
- **Nintendo 8080 1.0.1**: Bandido.
- **Sega System E 1.0.1**: Astro Flash (Japan).
- **Seicross 1.0.2**: Radical Radial (Japan).
- **Taito F2 1.0.2**: bitstream fix, all 42 sets start (1.0.1 shipped the builder and MRA for these sets but the core refused 16 of them): Cameltry (Japan), Dino Rex (Japan), Don Doko Don (Japan), Drift Out (Japan), Euro Champ '92 (Japan), Final Blow (Japan), Hat Trick Hero (USA), Runark (Japan), Gun & Frontier (Japan), Mizubaku Daibouken (Japan), Mega Blast (Japan), Metal Black (Japan), PuLiRuLa (Japan), Majestic Twelve (Japan), The Ninja Kids (Japan), Thunder Fox (Japan).

- Sega System 1 / 2: 1.0.1 (P001), Ninja Princess (Japan) and Seishun Scandal (Japan); 59 game definitions verified.

- Blood Warrior 0.1.1: Oedo Fight (Japan) (oedfight.zip), verified native Windows ROM Builder; unchanged bitstream.

- Irem M62 1.0.2: Kaiketsu Yanchamaru (Japan) (yanchamr.zip), verified native Windows ROM Builder; unchanged bitstream.

- **Asuka Shoot 'em Up Collection 1.0.3**: adds Maze of Flott (Japan) as a bonus game; five verified ROM sets, unchanged P011 bitstream, core identity and approved marquee.
