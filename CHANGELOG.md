# Changelog

## [2.1.7] - 2026-12-28

### Fixed

- **The Fusion Altar is visible in the technology menu again.** It now unlocks at level 48 instead of 43. A game update filled the level 43 row, which pushed the altar under the Ancient Technology column. If you set `altarTechLevel` yourself, your value stays. Thanks to Grace Ashcroft for the report.

## [2.1.6] - 2026-12-07

### Changed

- **The flower Gumoss is now called Gumoss (Special).** The game calls it plain Gumoss, and "Botan" belongs to grass variants. Thanks to FrozenParagon for asking.

### Fixed

- **Evolving a Pal no longer empties your feedbag.** A form with a bigger stomach used to start nearly empty, so the Pal ate four or five pieces of food right after the evolution. Now a Pal that was 80% full stays 80% full. Thanks to Valdacil for the report and Narayan for finding the cause.
- **Evolutions that need a passive now see it.** A route like Starryon to Frostallion Noct stayed greyed out with "must have Legend passive", even when the Pal had Legend. Every "Has passive" condition failed this way. Thanks to Valdacil for the report.
- **The egg filter no longer hatches blank Pals from the Large Incubator.** Eggs came out with zero IVs, no passives, no moves and 0 HP. Eggs that already sat in a Large Incubator with the filter on before this update can still hatch blank. Thanks to Valdacil for the report and the test file.

## [2.1.5] - 2026-11-24

### Added

- **Every evolution, adaptation and altar fusion now counts as a real capture of the new species: +1 in your Palpedia, capture bonus EXP, the reward for completing a species and progress on capture quests.** Prestige and battle fusions do not count, and the game's usual limits apply, so bonus EXP stops after the first captures of a species. Set `countAsCapture = false` in your `config_user.lua` to count only the first evolution into a species, as before. Thanks to Valdacil for the report.

### Changed

- **`unlockCatchTech = false` alone no longer keeps the catch-gated gear locked.** An evolution now counts as a capture, and a capture unlocks the gear. Set `countAsCapture = false` as well for the vanilla rule.

## [2.1.4] - 2026-11-21

### Fixed

- **A prestige link you draw in the configurator now shows up in the wheel, even when the Pal can still evolve.** Prestige sits beside the evolutions. Automatic prestige links still appear only at the end of an evolution line. Thanks to Valdacil for the report.
- **Evolving a summoned fire or ice Pal no longer leaves you warmed or chilled.** The old form's warmth or chill used to stay, even after a recall, and stacked with each evolution until you went back to the title screen. Now only the new form's effect is on you. Thanks to Burro Cansado, MrMutt and Valdacil for the reports.

## [2.1.3] - 2026-11-09

### Added

- **The Prestige marker check interval is now configurable.** Set `prestigeMarkerIntervalMs` in your local config or in the configurator, from 500 to 10000 ms (default 500 ms). Longer intervals delay shimmer changes and sound muting after a summon or recall. Thanks to Narayan for the request.

### Fixed

- **Permanent fusions no longer add the cosmetic Fused passive.** Existing Pals lose it when the world loads and keep their other passives and fusion stats. The marker for battle fusions stays in place.
- **Evolved and prestiged Pals no longer keep their old body with Altermatic recolors.** Before, a summoned Pal showed its old form and stood without walk or fly animations; Altermatic now picks a recolor for the new species. In multiplayer, a guest running Altermatic can still see the old body until they delete their own Altermatic persist file. Thanks to SephVII, lupiv, CrimsonStarfall and MrMutt for the reports.
- **An evolved Pal now gets the new form's maximum hunger.** Before, it kept the old form's value until it went into the Palbox and back out.
- **A prestige at the last rank no longer eats the Prestige Stone.** Before, a request that slipped past the wheel took the stone and levels for nothing. The host now refuses it.
- **The Evolutions page of the Palpedia now closes when you enter photo mode.** Before, it stayed drawn over the game after you left photo mode. Thanks to lupiv for the report.
- **The Evolutions tab no longer flashes a white panel with a URL error the first time it opens.** Thanks to CrimsonStarfall for the report.
- **The manual download now loads without a `mods.txt` edit.** The Palvolve folder now ships an `enabled.txt`; before, skipping that edit left you with stones and the workbench but no Evolve option. A `Palvolve : 1` line in `mods.txt` still works and sets the load order. Thanks to PhanFatGod for the log.
- **The log now says why the Evolve option is missing from the wheel.** Each case that keeps it out (a wheel another mod changed, a part of Palvolve that failed to start, the wheel turned off) writes one line to `UE4SS.log`, and so does F2 when it is turned off. Found while helping PhanFatGod.

## [2.1.2] - 2026-10-10

### Fixed

- **An altar fusion that stops partway no longer leaves the camera circling the two Pals forever.** The scene now continues after about three seconds and finishes the fusion. If it cannot, it ends and you get the camera, both Pals and the cost back. Thanks to lupiv for the report and the log.
- **The log shows where a fusion scene stopped.** If a fusion still goes wrong for you, send your UE4SS.log.

## [2.1.1] - 2026-10-07

### Fixed

- **Palvolve no longer makes the game stutter.** The game froze for a moment about twice a second, even while you stood still with no menu open. Thanks to lupiv and Acacia for the reports.
- **Prestiged Pals no longer add to the stutter.** Every Pal with a Prestige rank slowed the game a little twice a second, and the game hitched when its shimmer appeared.
- **The Pal portraits for the Palpedia now load one at a time while you play.**

## [2.1.0] - 2026-09-27

### Added

- **Servers set the recipes of the Evolution, Prestige and Adaptation Stones and the build cost of the Pal Alchemy Workbench in the config.** Every Adaptation Stone still needs the essence of its element on top. Changes apply after the next game start. Thanks to Narayan, who found the Meteorite Fragments too hard to get early on.
- **Each prestige stage can ask for more levels.** A new setting adds a number of levels to the minimum for each stage a Pal has already reached, up to level 80. At 0 every stage asks the same, as before. Thanks to Narayan.
- **New conditions for evolutions and fusions:**
  - **Alpha Pal.** Thanks to Jackie.
  - **Pal level, at least or at most.** Thanks to Ddsjsa.
  - **Your own state: hungry, poisoned, burning, wet, frozen, electrified, and your HP in percent.** Thanks to Cold Baka and TheDungeonToucan.
  - **The Pal fainted within the last minutes.** Thanks to Cold Baka.
  - **A work suitability at a rank, like Mining 3 or more.** Thanks to Cold Baka.
  - **A tower boss beaten, an Alpha of a species beaten, or a number of Alphas beaten.** They count exactly the fights the game counts. Thanks to Narayan.
- **The editor warns when a Pal can never get a required status.** A Fire Pal never burns, a Water Pal never gets wet. Thanks to Narayan.
- **A countdown shows how long a fight fusion has left.** It sits above the party panel with a Fusion Shard, the fused Pal's icon, the seconds and a bar that turns amber for the last ten seconds. Players on a server see their own, and their wheel now knows their fusion cooldowns. Thanks to Narayan for the idea.

### Fixed

- **A fusion that ends while you ride the fused Pal no longer locks the game.** You get off first, then the two split. Before, only the camera still moved and the menu did not open. Thanks to Narayan for the report and the log.
- **You can evolve or fuse the Pal you ride.** On the ground you get off and it starts. In the air the wheel says "Land first".
- **Gym leaders and other special Pals show their name in the wheel.** A Grizzbolt caught in a gym read as "GYM_ElecPanda". Pals without breeding data now say that there is no fusion for them, not that nothing is stronger. Thanks to Narayan.
- **An Alpha partner no longer leaves the fused Pal missing.** Before, the fused Pal tried to come back for 25 seconds, then gave up.
- **When a Pal does not come back after an evolution or a fusion, the chat tells you to summon it again.**
- **A fusion that ends during another player's evolution now waits for it.** Before, the fused Pal stayed out with the other Pal's stats.
- **The partner of a fused Pal you released comes back after two minutes instead of staying fainted.**
- **A game closed during a fusion gives the Pal back the HP it had before, not full HP.**
- **"Player level" counts your level while you ride.** It read the mount's level.

## [2.0.0] - 2026-09-26

### Added

- **Two Pals can fuse in a fight for 60 seconds.** Pick "Fusion" in the wheel, then the partner from your party: it steps out of its ball with a lightning strike, charges up and shoots into your summoned Pal. The fused Pal lands with an impact and a roar. It costs a Fusion Shard, and the same two Pals wait five minutes before the next fusion.
- **The fused Pal takes the best of both.** It gets the higher IVs and souls, the four best passives and the combined experience. Nothing can hit it while it fuses or splits.
- **When the time runs out, the two split again and share the damage.** If the fused Pal faints, both do.
- **The Fusion Altar turns two Pals into one for good.** It is a stone gate over two pedestals, and the two Pals wait there facing each other. The fusion plays as a filmed scene with its own sound: both Pals roar, rise off their pedestals and circle each other in front of the gate until they burst into the new Pal, which lands on the first pedestal and roars. It unlocks at technology level 43 and is built from the Pal section of the build menu. Set two of your Pals into it and the fusion window opens: choose up to four passives and the gender, or cancel to swap a Pal. The second Pal is used up, and each fusion costs a Fusion Core.
- **On a server, every player near the altar sees the fusion.**
- **Servers choose when the altar unlocks and what fusion costs.** The config sets the altar's technology level, the Shard and Core recipes and the altar's build cost, so a server can make fusion a core feature from level 20. Changes apply after the next game start. Thanks to Narayan for asking for an earlier unlock.
- **Fusion rules decide which two Pals become which Pal.** A rule works in a fight, at the altar or both, from a set level on, with the same conditions evolutions use. The default tree ships 17, most turning a Pal into the element variant of its partner, like Penking and Beakon into Penking Lux.
- **Pairs without a rule fuse into a stronger species by the breeding formula.** You can switch that formula off.
- **The configurator has a fusion tree.** A new tab draws every rule as two Pals joining into one, and a calculator shows what any two Pals would become.
- **The Palpedia shows fusions.** Next to a Pal's evolutions there is a Fusions tab: which pairs make this Pal, and what it fuses into, with the level each rule needs.
- **Fusion Shards and Fusion Cores are crafted at the Pal Alchemy Workbench.** By default a Shard takes an Evolution Stone, a Core takes a Prestige Stone and five Shards.

### Fixed

- **Palvolve no longer crashes the game or a dedicated server.** A crash could hit a few minutes after an evolution or a fusion, or while standing idle.
- **The party panel shows the new Pal right after an evolution.** It kept the old name and element until you switched slots.
- **The Save Cleaner also cleans lost Pals that can be bought back.** One of them with an Evolved, Prestige or Fused passive stopped the cleanup.

### Changed

- **The uninstall command and the Save Cleaner also clean up the fusion items, the Fusion Altar and the fusion passives.** Take both Pals out of every Fusion Altar before uninstalling.
- **The uninstall command also removes Prestige Stones.**

## [1.9.8] - 2026-09-24

### Fixed

- **IV conditions count the three IVs the game has.** The game rolls and shows HP, Attack and Defense. The save also holds a Melee IV that the game never rolls or uses, so it is 0 on every Pal, and Palvolve counted it anyway. "Each IV at least" failed on every Pal, and "IV total at least" could never go past 300. Both now look at HP, Attack and Defense. The total reaches 300, and a rule that asks for more, up to the old 400, counts as 300. Reported by Cold Baka.
- **"Shot IV" is called "Attack IV".** It is the attack IV you see in game. A rule that asks for "Melee IV" counts the attack IV now, and the editor no longer offers Melee IV for new rules.
- **The evolution bonus no longer raises the Melee IV.** Nothing in the game reads it.

## [1.9.7] - 2026-09-23

### Fixed

- **The fourth move slot can be edited.** From 1.9.4 on it was only shown. Click it and the swap list opens, hover it and the move description comes up, like the other three rows. Reported by SephVII.
- **An emptied fourth slot stays there.** Remove the fourth move from a Pal that earned the slot and the row now reads "Free slot" instead of disappearing. A Pal that never earned a fourth slot still shows three rows. Reported by SephVII.
- **The swap list no longer offers "ACTION_SKILL_None" with 999 power.** An evolution could leave empty entries in the Pal's learned moves, and the swap list showed each one as a move. Picking it filled the slot with that same broken entry. New evolutions no longer leave them, and a Pal that already has them is cleaned the next time you open its status screen. Reported by SephVII.

### Changed

- **Players on a server use the server's bonus slot settings.** The server hands out the fourth slot, and your status screen now decides from the server's value whether an emptied slot stays visible. Before, your own setting could show a slot the server never granted, or hide one it did.

## [1.9.6] - 2026-09-23

### Fixed

- **Prestige shows up next to an element variant.** 1.9.5 worked out the prestige connection for a Pal whose only remaining connection is an adaptation, and the editor drew it, but the wheel still hid Prestige as long as the Pal had any connection at all. The wheel now lists the adaptation and a Prestige entry side by side, greyed out with the level it needs until the Pal gets there. Reported by CrimsonStarfall.
- **A "last ate" condition counts hand feeding again.** Feeding a Pal from the wheel was never recorded on the current UE4SS, so a rule that asks for a specific food never unlocked. The mod now reads the food at the moment you hand it over and writes a log line when it counts. Food a Pal takes from the food pouch on its own still does not count. Reported by xuhefengshuai.

### Changed

- **Adaptations no longer pay out evolution rewards.** An adaptation is the same Pal in another element, so it no longer grants the Evolved passive, the IV bonus or the extra move slot. Switching back and forth between two element variants was a way to farm the Evolved passive. The Adaptation Stone is still used up. Reported by CrimsonStarfall.

## [1.9.5] - 2026-09-11

### Fixed

- **Prestige is offered again when an element variant hangs at the end of a line.** A Pal whose only remaining connection was an adaptation counted as unfinished, so the wheel never offered Prestige for it. An adaptation is the same Pal in another element, not a step forward. In the shipped tree eleven more Pals can prestige, among them Captain Penguin, King Alpaca and Cryolinx, and no Pal loses it. The editor draws the same connections. Reported by CrimsonStarfall.

## [1.9.4] - 2026-09-10

### Added

- **The line about a missing PalSchema now says how to fix it.** It named the fault and stopped there, and eight people still needed a support thread. It now names what is gone, what still works, the Workshop order, and the leftover folder to delete.
- **The mod says when UE4SS is installed twice.** Only one of them runs, and the log you were reading came from the other one. Startup now names the one that is running, and the idle one if it is there.
- **The Workshop load order is written down.** Subscribe order decides whether any of it works: UE4SS, then PalSchema, then Palvolve. HenryFrost spent two days ruling out everything else before finding it.
- **The fourth move slot is finally on screen.** The extra attack has been handed out for a while and drawn nowhere, because the status screen is built with three rows. A Pal that carries four moves now shows four. Reported by SephVII.
- **A rule can ask for a Lucky Pal.** English uses that one word for two different things: the passive skill, and the shiny Pal itself. Only the passive could be picked, so a rule meant for a shiny failed on a Pal that plainly looked the part. Reported by Aulent.
- **A recipe that names an item the game does not have says so.** One wrong material and that recipe never reaches the Pal Alchemy Workbench, while the item it makes is still registered and still logged. The startup line now names the item, the recipe and the file. Reported by SephVII.

### Fixed

- **The extra move slot says what happened.** With the setting on, some evolutions handed out nothing and said nothing, so the setting looked broken. A Pal with four moves already, or with no move better than the three it has, now says so instead of leaving you counting slots. Reported by SephVII.
- **A long session with the evolve wheel could take the game down.** After the wheel closed, its Evolve entry stayed behind and the next wheel reused it.
- **Players on a server get the server's evolution rules.** How evolutions are offered, and how much a condition gives away, are the server's call, and neither setting reached anyone. You could be offered an evolution the server then refused, or read an exact requirement it had chosen to keep vague.
- **A version difference between you and the server is written to the log.** The chat already said it, the log did not. Three of these were diagnosed by hand before the line existed.
- **A required passive is matched however the name is spelled.** Whichever mod registers a name first decides its capitalisation for that session, so a Pal carrying the passive could read as one that does not.

## [1.9.3] - 2026-09-06

### Fixed

- **The Palpedia tree does not show a prestige connection as an evolution any more.** A prestige connection you drew in the editor appeared there as "evolves into", with the wrong stone under it. The tree shows evolutions and adaptations. Prestige is on the wheel. Reported by CrimsonStarfall.

## [1.9.2] - 2026-09-02

### Fixed

- **F5 is off until you ask for it.** F5 changed the look of a prestiged Pal. Set `devMode = true` in `config_user.lua` to get the key back. Reported by Dobrynya, who uses F5 in Pal Squad: All Out! to summon the fifth Pal.
- **An evolution that asks for "not in water" works now.** It stayed greyed out on the wheel. Dry land made no difference.

## [1.9.1] - 2026-08-31

### Added

- **You can stop one Pal from evolving on its own.** Pick Auto-Evo on the wheel, or type `!palvolve lock`. `!palvolve unlock` allows it again. The Pal gets a passive skill that shows this. Asked for by ferkin1, who had built the same thing himself.
- **A path your Pal once qualified for stays open.** Rain, night, low health and the like pass quickly. Now you can still take that evolution later in the same play session.
- **New setting `prestigeEnabled`.** Off means no Pal can prestige.
- **New setting `prestigeAutoLink`.** Off means only the prestige connections you drew in the editor count. Asked for by Narayan.

### Changed

- **Two evolutions ready at the same time? Your Pal waits for you.** It used to pick one by itself. Now it takes neither, and both stay open on the wheel. Asked by SephVII.
- **The editor's settings panel shows all 44 settings.** It showed four. It has a search box now. Reported by TheDungeonToucan.
- **You can switch each kind of line in the editor on and off.** Show evolutions and prestige, hide adaptations, however you like.
- **The wheel tells you what an entry is before you pick it.** Point at a target and the middle of the wheel says Prestige or Auto-Evo, then the level and the price. A greyed out entry says why it is greyed out.
- **Installing your config is one step.** Put `config_user.lua` in the mod's scripts folder and start the game.

### Fixed

- **Settings a server switches off now reach the players on it.** A server with prestige off still showed everyone a Prestige button, and then refused it. Seven settings were affected.
- **Greyed out entries in the wheel are grey again instead of black.**
- **A prestige on a server no longer announces itself as an evolution.**
- **A server with prestige off says so, instead of making it look like your Pal's fault.**
- **The lock is called Auto-Evo now and says whether it is on or off.** The passive skill read "Manual only" before. An evolved Pal keeps its rank on the card.
- **Deleting a prestige connection in the editor sticks.** It used to come straight back. Reported by Narayan.
- **The Pal Alchemy Workbench has its colour.** It was never tinted, since the day it was added.

Special thanks: SephVII, Narayan, ferkin1, TheDungeonToucan, Layoned and Reign. The automatic evolution rules in this release came out of their threads.

## [1.9.0] - 2026-08-27

### Added

- **A Pal at the end of its line can prestige and start over.** Level goes back to 1 and everything it earned stays: name, IVs, soul ranks, moves, other passives. Each prestige adds a rank of the Prestige passive, up to 10, and a Pal that has reached the tenth cannot prestige again. A Pal that still has an evolution ahead of it evolves first.
- **Prestige needs a Prestige Stone.** Craft it at the Pal Alchemy Workbench from one Evolution Stone and one Nightstar Sand. `prestigeStoneCount` sets how many a prestige costs.
- **Two settings decide who may prestige.** `prestigeMinEvolutions` is how long the chain behind a Pal has to be, `prestigeMinLevel` the level it has to reach. On the shipped tree, 0 opens prestige to 174 connections and 4 narrows it to 3. Both travel with the tree, so a server decides for everyone on it.
- **Prestige has its own show, and it gets bigger every time.** Ten stages, 13.5 seconds at the first and 20 at the tenth, against 12.5 for an evolution.
- **A prestiged Pal shimmers from then on.** Eight looks across the ten stages, growing with the rank, and everyone who can see the Pal sees it. It is silent: the game's own sound for those effects is turned down on the marker alone, so the Pal keeps its voice. Nothing is written to your save.
- **An evolved Pal keeps every move it knew.** The pool it can pick from carries over, so the choice grows with each evolution instead of being traded in. Exclusive moves are still dropped: they belong to the old form and break the new one.
- **New setting `moveInheritance`:** `off`, `equipped` or `known`. It replaces `inheritNonUniqueMoves`, and a config that still sets the old one is read as `equipped` or `off` to match what it asked for.
- **Six new condition types.** A named move, a named passive, an item or an amount of gold in the inventory, condenser rank, condenser souls, and the last food you fed the Pal by hand. All six can be flipped to mean the opposite, and none of them consume what they check.
- **An evolution can happen on its own.** Summon the Pal and play; when it meets everything that evolution asks for, it evolves. The mod watches your summoned Pal and looks more often the closer it gets. It costs the same and rolls back the same as if you had used the wheel.
- **A single evolution can charge its own materials**, instead of the price the global settings work out.
- **Two ways to offer an evolution.** `evolutionMode` stays on `selected`, where the wheel lists every target you configured. On `conditioned` it works out the strongest rule that passes and offers only that one.
- **You decide how much a condition gives away.** `conditionDisclosure` is `exact`, `partial` or `hidden`, and one setting covers the wheel, the refusals and the guide pages. Jackie argued that a condition should say what it wants instead of reading as unknown.
- **An evolution or a prestige can hand out a fourth move slot.** `evolutionBonusSlot` and `prestigeBonusSlot`, both off until you turn them on. Asked for by Layoned, who wanted evolving the same Pal to be worth it, and shaped into a fourth move rather than a passive by SephVII.
- **Evolved I to IV.** A passive that gains a rank with every evolution, next to the +5 IV each stage already gives. Each rank adds max HP, movement speed and work speed, so an evolved Pal is also a faster mount. The movement speed is Narayan's idea, for the Pals you keep around because you like them rather than because they are fast.

### Fixed

- **Evolution stones show up at the Pal Alchemy Workbench again when you run other mods that add items.** Palvolve took the last slot the bench had for a custom item type, so the next mod to ask for one pushed the stones out. Reported by Shas Hakomairos.
- **Feeding a Pal by hand could take a dedicated server down when someone joined.**
- **A dedicated server could go down when a wild Pal died.** Palvolve reads a Pal's work suitability whenever the base camp asks for it, and it kept reading Pals that the game had already thrown away. Every one of those reads now checks with the game first. Reported by BlakeLiam, whose server went down whenever Selyne or Bellanoir landed a beam on a wild Pal.
- **Evolving a Pal that wore a skin broke the mod for that Pal.** The skin still pointed at the old species afterwards, and the entry disappeared from the wheel until the mod was reinstalled. An incompatible skin is now removed at the species change, and a rollback brings it back. `clearIncompatibleSkins` turns that off if you would rather keep the skin and the risk.
- **An exclusive move carried into a new form broke the Pal.** It span, it grew, and it rained meteors from the sky. Those moves belong to one species and are dropped now. Reported by Reign with a video, pinned down by Layoned, and reported again from a dedicated server by ZyniX.
- **A config built with a newer version than the mod locks the evolutions it cannot read, and tells you how many.** It used to offer them instead, which meant an evolution whose condition nobody could check came for free.
- **Picking one variant of a pair could evolve the other.** The price of whichever variant resolved first was also quoted for both.
- **The wheel unlocked before the evolution had finished playing.**
- **The config-loaded notice was English for everyone.** The sentence already existed in all 17 languages.
- **When something went wrong, the log stayed silent about it.** A step that failed read exactly like a step that never ran, which is the worst thing a log can do to whoever is trying to help you. Costs, config loading, the tree a server sends its players, chat replies and the workbench and survival guide entries now say what was attempted and on what, and a rollback that could not finish tells you where your original is.

### Thanks

Layoned, SephVII, Reign, ZyniX, Shas Hakomairos, BlakeLiam, Jackie, Narayan and Ryan. More of this release came out of their threads than any before it.

## [1.8.4] - 2026-08-16

### Fixed

- **1.8.3 could take a dedicated server down when a player connected.** Working out the role brought in the engine's own answer as a cross check, and that call returns the right answer and then kills the process: the log ends on the line the answer was written to, with a minidump beside it. It is gone. The role comes from the name of the running executable alone, which is settled before a world exists and needs nothing from the engine. Reported by 夜光閃亮亮復仇鬼 on Discord, whose log ended on exactly that line.

### Added

- **The server console carries what a support case starts with.** Version and role at startup, then which config was loaded and from where, and a warning when a config is moved out of the mod folder or when a second one is being ignored. Same shape and colour as the lines other server mods print, so it reads as one console rather than two.

## [1.8.3] - 2026-08-15

### Fixed

- **On some hosts a dedicated server behaved as if it were a single player game.** Evolving worked, but no client ever saw the evolution animation, and the work suitability on screen kept showing the old form. The mod worked out whether it was a server from where its own files sat, and one host puts UE4SS under `Mods\NativeMods\UE4SS` instead of `Pal\Binaries\Win64\ue4ss`. Nothing in that path says server, so the half that drives the clients never ran. The role now comes from the name of the running executable, which is the server's own binary and cannot be arranged differently by a host. Reported by Reign on Discord.

### Added

- **The server console says which version is running and what it thinks it is.** `[Palvolve] v1.8.3 loaded (dedicated server)`, at startup, next to the lines the other server mods print. The same fact used to sit in a log file, and the case above would have been visible on the first line instead of after a week of guessing.

## [1.8.2] - 2026-08-14

### Fixed

- **An evolved Pal was put to work and produced nothing.** It walked to the campfire, played the animation, and the fire cooked at its unaided speed. Every question the base camp asks was already answered for the new species, which is why the Pal was assigned at all. The work speed asks for the same rank through a different path, and that one still held the old form: a work type the old species never had counts as rank 0, and rank 0 in the game's own speed table is a flat zero. An evolved Fox Mage now contributes 140 at a campfire, the same as a caught one. You no longer have to drop the Pal and pick it back up. Reported by Reign and iknowimgodly on Discord.
- **Chat commands did nothing on a dedicated server.** `!palvolve rollback` and every other command ran on the player's own client instead of the server, against an empty local list, and the host never saw them. Reported by SirmittensI on Nexus and JJCool on Discord. The hook sat on `PalPlayerState:EnterChat`, which runs on the machine where the player types, not on the world authority as the code claimed. It now hooks `PalGameStateInGame:BroadcastChatMessage`, which is where the server sees a chat line and who sent it. Rollback is the documented way to undo an evolution, and on a dedicated server it did not exist.
- **`!palvolve help` answered with nothing, and it was not alone.** The chat drops a line that runs too long instead of shortening it: the mod sends it, the log shows it, the screen stays empty. The last width that still arrives is 120 characters. The help line ran to 121 in English and 149 in German, so the command was silent in 13 of the 17 languages. Six more messages sat over the same edge, among them the warning to keep the PalSchema folder when removing the mod. Without that folder a world stops loading. All of them are short enough to arrive now, in every language, and the build refuses a message that grows past the limit again.
- **A Pal with more than seven ways out lost the rest, and a full wheel had no way back.** The evolve wheel was capped at seven segments after a wheel of 23 took the game down. Measured properly this time: thirteen is smooth, twenty works but drags, twenty-three still kills it. The cap is twelve targets plus a cancel entry, which covers every Pal in the largest published community tree. The cancel entry was also appended before the cut, so a full wheel truncated the way out. Tommy sent the log that got the wheel measured instead of guessed at.
- **A rollback that could not hand your items back said nothing about it.** With a full inventory the refund fails, and the reply was the same line as an ordinary rollback. It now says the items stayed behind.
- **Five Pals showed their internal id instead of a name.** Gumoss Botan, Hangyu, Hangyu Cryst, Snock Ignis and Tanzee Cryst have no name in the game's own text table, so the wheel fell back to `WindChimes_Ice` and the like. They are named from the same source the website uses, in all 17 languages. Reported by iknowimgodly.
- **The Evolutions tab was hard to read, the condition lines worst.** They carry what you need to know before evolving and were the smallest text on the page. Everything is bigger now, the conditions most. Reported by iknowimgodly.
- **A file nothing ever read was written after every evolution.** `palvolve_state.lua` was truncated at startup and rewritten on the game thread on every evolution and rollback, and it stayed behind after uninstalling. It is gone, and an old one is cleaned up on the next start.

### Notes

- A rollback still does not re-lock catch-gated technologies. Taking that unlock away would also take it from someone who caught the species themselves, which is the worse of the two mistakes. Noted in the README.
- An evolved Pal keeps the old form's maximum hunger until it is stored and taken back out. Found while tracking the work speed down and left alone for now: it changes how often the Pal eats, not what it can do.

## [1.8.1] - 2026-08-13

### Fixed

- **A second dropped config used to erase the backup of the first.** The config that a migration replaces is kept, but the backup had one fixed name, so dropping another file overwrote it. That is the moment it mattered: something looks wrong, you drop a second file to fix it, and the config you actually wanted back is already gone. Backups now carry the date and time they were made, and the five most recent are kept.

## [1.8.0] - 2026-08-13

### Added

- **Your `config_user.lua` can now set twenty settings it could only read about before.** The animation timings, the finale style, the multiplayer request limits, the talent bonus per stage, how many stones an evolution costs, which key confirms - all of it used to mean editing `scripts\config.lua`, which the next mod update overwrites. The website writes them and `config_user.lua` carries them through updates.
- **Every setting is on the website, grouped and searchable.** [palvolve.doodesch.de/simple](https://palvolve.doodesch.de/simple) keeps the four quick switches at the top and puts the full list under them, with a search box, a running list of what you changed, and a reset for each value.
- **Each setting says which file it belongs in.** "Server file" or "Player file", and for the ones the host hands to its players, that too. Guessing which half of a dedicated setup a value belongs to was the most common way to set it in the wrong place.
- **You can load your running config back into the website.** Drop your `config_user.lua` on the quick setup page, change the two values you came for, download it again. Your tree and every other setting survive the trip.
- **The settings you changed copy out as text.** One block for a Discord thread or a ticket, with both the readable name and the line to put in the file.
- **A config dropped next to the mod moves itself somewhere an update cannot reach.** The mod's own `scripts\` folder is the one people find on their own, and the one a mod update replaces. A `config_user.lua` left there is now moved to `%LocalAppData%\Pal\Saved\Palvolve\`, or on a server to `<server>\Pal\Saved\Palvolve\`, and a note stays behind saying where it went. A config already at that path is kept as `config_user.lua.bak`. A file that does not compile is left where it is rather than replacing a working one.
- **A server decides how an evolution looks, not each player.** The five sequence timings, the top spin speed, the element colours and the finale style now travel to a client with the tree, the way the costs and the stone rule already did. A server owner sets the look once on the website and every player sees it. What stays with the player: the confirm key and its timings, because a server has no business over someone's keyboard, the effect budget, because it exists for the machine drawing the frames, and the diagnostics. Leaving the server gives all of it back.
- **A value the mod cannot use says so in the log.** A number outside its range names the range and what it was read as, an unknown `chatMessages` or `confirmKey` lists what is accepted. Values used to be corrected in silence, which left an author watching the old behaviour with nothing to go on.

### Fixed

- **`unlockCatchTech = false` in a user config did nothing.** The README has described that switch since 1.4.0, but the loader never read it - the only way to get the vanilla rule back was editing the mod's own copy, which every update replaced.
- **An unknown `confirmKey` took the whole key binding down with it.** A name UE4SS does not know reached the binding as nil. The config now accepts sixteen keys and says so in the log when it rejects one, and the binding step checks before it registers.

## [1.7.1] - 2026-08-13

### Fixed

- **The evolve wheel crashed the game for a Pal with many ways out.** The submenu grows the game's own wheel to the number of options, and the wheel the game draws has seven segments. One with 23 took the process down with it, with no error and nothing in the log. 1.7.0 is what made this reachable: a client is now handed its server's tree, and a big tree has Pals like that. The wheel stops at seven, the ones you can actually use come first, and the log says how many are not shown. The Evolutions tab in the Palpedia lists them all.
- **A tree borrowed from a server outlived the visit.** Going from a Palvolve server straight to a server without Palvolve kept the first server's tree. The decision now sits where the world is classified, which is the one place that can tell "no tree is coming" from "it has not arrived yet".
- **"Please try again in a moment" never resolved.** Reaching for evolution while the mod was still working out whether the server runs Palvolve asked the player to retry and then said nothing more. The answer now arrives by itself, whichever way it settles.
- **A quiet server never said which version it runs.** `chatMessages = "replies"` and `"off"` also swallowed the line that names the server's Palvolve version, and that line is where every support case starts: a player has no other way to see it. It is now sent whatever the setting says. Everything else the mod says on its own still follows the setting.

## [1.7.0] - 2026-08-12

### Added

- **A server hands its evolution tree to every player who joins.** Until now every client needed the same `config_user.lua`, copied by hand. Picking an evolution sends the position in a list, and the server read that position in its own list: two files that differed could mean two different pairs, with nothing on screen to say so. The tree now arrives in the handshake, in one message, and the client draws and offers exactly what the server runs.
- **The rules travel with the tree.** Whether a stone is required and how many, the material cost model and the workbench level come from the server too, so the numbers a player sees are the numbers the server acts on.
- **Leaving a server gives you your own tree back.** Entering a world you own restores the file on your disk, so a visit cannot outlive itself.
- **The chat can be turned down.** `chatMessages = "replies"` keeps what answers something you did and drops the rest, `"off"` keeps only the answers to `!palvolve` commands. A server carries its setting to its players, so an admin sets the tone once. Whether your client and the server agree on a version is always shown.

### Fixed

- **Every player-facing message on a server showed raw ids after the first disconnect.** "SheepBall" instead of "Lamball". The name lookup holds two game objects between calls since 1.6.4, and one of them belongs to a player: when that player left, the handle stayed valid to look at and dead to use. A failed lookup now fetches both again.
- **Chat lines from the mod are tagged.** They used to be tagged only when they happened to take one particular path, so the same screen showed some with `[Palvolve]` and some without.

Measured for this release and written up in the server notes: the channel to a client carries 65535 bytes in one message, and 131072 kills the server process outright. The largest published community tree, 613 pairs across 279 Pals, encodes to 11995 bytes - so no splitting, no retransmission, and a wide margin below the size that is fatal.

## [1.6.4] - 2026-08-12

### Fixed

- **The Evolutions tab had no portraits in it after a Workshop install.** The mod looked for its images at a few fixed paths that only ever matched a manual install, while the game's own loader puts the mod four folders deeper. Every subscriber got circles with two letters in them. The mod now reads its images from wherever it was loaded, which covers both layouts.
- **137 portraits were missing from the mod.** The website had them all along; the mod shipped 287 of 424. Custom trees hit the gaps first, which is why some Pals stayed blank while their neighbours were fine.
- **Three adaptations have no artwork anywhere.** Snock Ignis, Tanzee Cryst and Gumoss Botan now show their base form instead of an empty circle.
- **A dedicated server never got its config folder.** It was only created when the mod found no config at all, so every server that already had one somewhere kept looking for a folder that was never there. A server now creates `<server>\Pal\Saved\Palvolve` on startup before it reads anything, and says so in the log if it cannot.
- **The Workshop install left a second LogicMods folder inside the first one.** The install rule named a folder instead of its contents. The pak worked from there, it was just in a place nobody would look.
- **F2 named a target you could not afford while ignoring one you could.** The check picked the first target that passed level and conditions, and only looked at materials afterwards. A Pal with several ways out reported a missing stone and never mentioned the evolution that was ready. Materials are part of the choice now.
- **An evolution can no longer hang silently.** When another mod tears down the shared timer hook that UE4SS gives Lua mods, every timed step of this mod stops: the Pal stays recalled, the stone is spent and nothing says why. The mod now notices when the timer stops, names the cause, aborts the run and refunds the cost, from the wheel as well as from the key.

### Changed

- **Clicking through the tree is much faster, measured against the largest tree anyone has published.** 613 pairs across 279 Pals: every click used to walk the whole list and sort every Pal with a comparison that resolved two names each time, roughly 4600 name lookups before a single line of the page was written. The list is built once now, the names are resolved once, and a page you have already seen is not built again.
- **A portrait costs a fraction of what it did.** Encoding one ran four string operations per byte; those are table lookups now.
- **The mod does nothing while the tree is closed.** A hook that ran on every button press anywhere in the game now returns immediately unless the tree is open, and the pollers keep the widgets they found instead of searching for them sixteen times a second.
- **F2 is off until you ask for it.** A mod that claims a function key on every install collides with the rest of a player's setup, and the wheel and `!palvolve evolve` already cover the same ground. Set `confirmKeyEnabled = true` in `config_user.lua` to get the key back.
- **The tree header counts the way the configurator does.** It read "224 Pals" and was taken for the number of evolutions twice in one hour. It now says the same two numbers the website prints for the same file: Pals, and how many pairs of it are active.
- **The mod reports the game build it was tested against as 1283** (Palworld v1.0.3.101283). That is the last five digits of the title screen version, which is what the Workshop item asks for.

Reported by players on Discord: the empty portraits with a screenshot, the doubled LogicMods folder, and the server whose config folder never appeared.

Tested against the largest published community tree, "我的树(仿造数码树)" with 613 pairs across 279 Pals.

## [1.6.3] - 2026-08-12

### Fixed

- **A dedicated server no longer loses its tree when the mod is updated.** The only spot a rented server could keep `config_user.lua` was the mod's own folder, and updating the mod replaces that folder wholesale. Servers now read `<server>\Pal\Saved\Palvolve\config_user.lua` first, next to the world saves, where no update reaches. The folder is created on the first start.
- **A config still sitting in the mod folder says so in the log**, with the path to move it to, instead of vanishing without a trace on the next update.
- **The Workshop install left the Evolutions tab empty.** The page ships in a small pak, and the item's install rules never mentioned it, so the game copied everything except the page. Manual installs from the release zip were not affected.

Nothing changes for players: `%LocalAppData%\Pal\Saved\Palvolve\` stays the only place the game client looks.

Reported by iknowimgodly on Discord after an update wiped a 166-pair server tree.

### Changed

- **A missing pak says so in the log now.** Without `Palvolve.pak` the Evolutions tab opens onto an empty frame, and the log gave nothing to work with. The mod checks the page asset shortly after startup and names the file and the folder it belongs in.
- **The same goes for the other two parts of an install.** A missing `main.dll` and PalSchema data that never arrived each get one line saying what stops working.

## [1.6.2] - 2026-08-12

### Fixed

- **The game froze for seconds when you switched Pals with the Evolutions tab open, and could stop responding entirely.** Drawing the page reads every Pal portrait off disk and encodes it, and that work ran at a point where the whole game waits for it. One player's log shows a single page taking 7.4 seconds; switching a few Pals in a row stacked those waits. The page is now built beside the game instead of in front of it.
- **The portraits were never loaded ahead of time in a released build.** That step existed but sat in a development-only file, so every player paid for it on the first page. It ships now and runs quietly in the background after startup.

Reported by a player on Discord with a full log, which is what made both causes visible.

## [1.6.1] - 2026-08-12

### Fixed

- **The Evolutions tab stayed empty.** The page it shows lives in a small pak that 1.6.0 never packed, so the tab opened onto nothing. The pak ships now, and the tab shows the tree.
- **The native part reported the wrong version.** It said 1.5.2 while everything around it said 1.6.0.

## [1.6.0] - 2026-08-12

### Added

- **The evolution tree is in the game now, as a third tab in the Palpedia.** Open the Palpedia, pick a Pal, and "Evolutions" shows what it evolves from and what it evolves into, with the level, the stone and the conditions each step needs.
- **The tree follows the list on the left.** Click another Pal and the tree moves with it. Click a Pal inside the tree and it becomes the new centre, so you can walk a whole line without leaving the screen.
- **Conditions fold away when a Pal has many ways out.** Lamball has twenty-two; the switch in the corner shows or hides the details.
- **The tab is in your language.** All nineteen lines of the screen come in the same seventeen languages as the rest of the mod.
- **The page carries no close button of its own.** The Palpedia closes with ESC like every other menu, and switching tabs leaves the page too. Set `treeCloseButton = true` in `config_user.lua` to put one back.
- **Palvolve can give up F2 entirely.** Set `confirmKeyEnabled = false` in `config_user.lua` and the mod claims no key at all. Evolving still works through the wheel and `!palvolve evolve`.

### Fixed

- **The main menu ran hundreds of failed name lookups per screen.** Pal names are resolved through the local player character, which does not exist in the menu, and a failed lookup is not remembered - so every pass asked again.

## [1.5.3] - 2026-08-07

### Fixed

- **Lamball can evolve again, and so can 41 other Pals.** The evolve option was greyed out with "has no evolution" even though the tree had one for it.
- **The cause is how Palworld spells its own Pal ids.** An id ignores upper and lower case, but the game reports back whichever spelling it saw first. Its own files spell 42 species two ways: "SheepBall" 260 times, "Sheepball" once. Which spelling your session gets depends on load order, so the same tree worked for one player and not for the next.
- **Palvolve now matches ids whatever the spelling.** Nothing in your config needs to change, and a tree that worked keeps working.
- **Three more places had the same problem.** Evolving into one of those species could say "swap failed" and refund you even though the swap had worked, and a rollback could fail to find the Pal it was meant to restore.

Reported by SephVII, Ryan and HenryFrost.

## [1.5.2] - 2026-08-05

### Fixed

- **Evolved Pals take up new work now.** Lamball to Sekhmet starts mining, Cativa to Nyafia switches to lumbering. No relog needed.
- **Only half of it worked before.** A Pal that lost a job type dropped it right away, but a Pal that gained one never picked it up. The game asks *whether* a Pal does a job at all before it asks *how well*, and only the second question looked at the new form.
- **The log now says when the new work takes effect.** One line at that point, plus a `WORK_DIAG` file next to the mod for the full breakdown.

Reported by NyX.

## [1.5.1] - 2026-08-05

### Fixed

- The mod now says what it hands a Pal and whether the base camp acted on it. A report that an evolved Pal would not work took a day to chase and turned out to be timing: the base camp asks about each Pal on its own schedule, so for a while after an evolution the Pal carries on with its old job. There was nothing to repair, and no way to see that from the outside. The log now names the suitabilities a Pal was given and counts how many of the base camp's questions were answered from the new species, which turns "it does not work" into one line instead of a day. Reported by NyX.
- The key space the game's database uses for work types is checked against the one the work system expects, instead of being taken on trust. It matches today. If a game update ever moves it, the mod says so rather than quietly giving every Pal the wrong job.

## [1.5.0] - 2026-08-03

### Added

- The Survival Guide now carries the evolution tree your world actually runs. It lists every species that can evolve, what each target needs, and what it costs, in the game's own guide screen rather than a separate window. The pages are built from your configuration, so a downloaded tree describes itself; like every other guide entry they are read at startup, which means a config you just installed shows up the next time you start the game.
- The evolve wheel names what a target asks for. Each entry now carries the level, the conditions and the materials under the species name, so choosing between three targets no longer means trying each one to find out what it wants.
- `!palvolve tree` answers which tree a world is running: a short identity, the number of pairs, and whether it is the built-in one. On a server it is the fastest way to tell whether everyone is playing by the same rules.
- `devMode = true` can go into your own `config_user.lua`. The diagnostics that name the Pal id behind a refusal sit behind that switch, and it used to live only in a file that belongs to Steam on a Workshop install, where the next update undoes the edit. Now it sits with the rest of your settings.

### Changed

- A greyed-out Evolve entry now tells the player why, not just the log. The four causes read apart: the host is not confirmed as a Palvolve host, no Pal is out, the Pal belongs to another player, or nothing is configured for its species. The line arrives once per cause per session, so it explains without turning into chat noise.

### Fixed

- Work suitability follows the evolution at the Pal, not just on the status screen. A Pengullet hauls; evolve it into a Penking and the Penking starts mining. Evolve that Penking down to a Chikipi and the mining stops. Until now the base camp kept handing out work by the species the Pal used to be, and only a relog fixed it. The game asks a Pal what it can do through a path that never reaches the scripting layer, which is why every earlier attempt corrected the icons and changed nothing about the behaviour; the answer now comes from the mod's native part instead. That read is located at startup and checked against the game's own answer across every work type before anything is changed. If a game update moves it, the mod leaves it alone and writes that to the log rather than guessing.
- A greyed-out Evolve entry now says why in the log. Until now the entry looked the same whether no Pal was out, the Pal belonged to another player, nothing was configured for its species, or the host had not confirmed it runs Palvolve. The reason is written once whenever it changes, so a log from a stuck player names the cause. Found while working through a report by HenryFrost, with first triage by Ryan.
- The mod says when it is running its built-in tree because no config file was found, and names the folders it looked in. A config that never arrived used to be indistinguishable from one that loaded, and the only symptom was one species showing no evolution at all.
- A `config_user.lua` that sits in the right folder but does not compile now reports its syntax error instead of being skipped in silence.
- If a second `config_user.lua` sits next to the mod's scripts, the log names it and says it is ignored. The copy in `%LocalAppData%\Pal\Saved\Palvolve` wins, which is why editing the other one changed nothing.
- The header comment inside a downloaded `config_user.lua` named the mod's scripts folder, the path that loses against that copy. It names `%LocalAppData%\Pal\Saved\Palvolve` now, the same folder the website and the README have always given.


## [1.4.2] - 2026-07-28

### Added

- The player level that unlocks the Pal Alchemy Workbench is now yours to set. It sits in the configurator next to the other global settings and defaults to 10, the level it has always been. Some players want the workbench earlier, others later, and until now the only way to move it was editing a mod file that the next update overwrote. The setting lives in your config instead, so it survives updates, and the mod restores it on every start. A change applies the next time you start the game, because the technology tree reads its levels once at load.
- Four weather conditions are now available in the configurator: raining, snowing, thunderstorm and foggy. They already existed in the mod but stayed hidden while their thresholds were guesses. They are checked against the game's own weather definitions now, so a pair that asks for rain fires in rain and nowhere else.
- A rollback hands back what the evolution cost. The stones go to the player who owns the Pal, and the reply names them. Reported by JJCool.
- Rolling back also recalls and re-summons the Pal when it is the one you have out. The species changes in the save either way, but the Pal standing in front of you keeps the model it was spawned with, which meant recalling it by hand to see the result.

### Changed

- Chat commands answer to `!palvolve` now. Palworld reads any chat line starting with a slash as an admin command and replies "You are not an Admin" before a mod is ever involved, and that reply cannot be intercepted. `/palvolve` still works for anyone used to it, it just comes with the game's complaint attached. `!` is the prefix the other Palworld command mods use for the same reason.
- Rollbacks now reach back to the start of your session and no further. Restore points are no longer read from disk on startup. The promise is undoing what you just did, and a restore point from three sessions ago would hand back stones for an evolution on a Pal that has been levelled, bred or traded since.

### Fixed

- The Evolve entry could be missing from the radial wheel for a whole session. Its hooks are registered when the wheel's widget is first built, and that registration ran on a timer that UE4SS can shut down mid-session. The registration no longer depends on that timer.
- Snowfall was only recognised from moderate snow upwards, so the lightest of the game's four snow states never counted as snowing.
- Fog was measured by density alone, which is why it read as foggy on any clear night: that value climbs after sunset all by itself, and heavy snow pushes it higher than real fog does. Fog now also requires a dry sky, so it means fog rather than darkness or a snowstorm.
- Cost messages named materials by their internal id: a missing Pal Souls read as "PalUpgradeStone". Items now use the name the game itself shows, in your game language. The mod's own Evolution and Adaptation Stones go through the same path and are localized too, instead of being English everywhere.


## [1.4.1] - 2026-07-27

### Fixed

- On a dedicated server with more than one player, the saddle and Pal Gear unlock added in 1.4.0 could fail with "player record ambiguous" and skip without telling anyone. The mod picked the right player's record by comparing an id it read from the replicated player state, and when that id was empty or wrong there was no way to tell two players apart. The mod now tells the native component which player state to read, so the id comes straight off the server's own object, and it looks the record up through the player account rather than scanning every record in the world. Single player is unaffected and takes the same path as before. Reported by SirmittensI, whose server log made the failure visible in the first place.
- With the egg filter on, an egg of an evolved form could hatch an element variant of its base instead of the base itself - a Penking egg giving you a Pengullet Lux, which you cannot turn back into a Pengullet. Eggs now only ever hatch a form the egg's Pal can be reached from again, so nothing you get is a dead end. A Penking egg gives Pengullet; a Penking Lux egg gives Pengullet Lux or Pengullet, since a Pengullet can still be adapted into one. `EGG-FILTER.md` has the updated rules and example.

### Changed

- When a recipe unlock fails, the affected player now gets a single private chat line saying so, once per session. The evolution itself is unaffected. Previously this only ever appeared in the server log.
- The README lists known mod conflicts in one place, each marked with what was reported and when, and flagged as a player report rather than something I tested myself.

### Known issues

- The multiplayer case behind the first fix could not be reproduced here, since it needs two players on a dedicated server. If a recipe unlock still fails on 1.4.1, the log now names the reason, how the player id was resolved and how many records were in play. Please send that line.

## [1.4.0] - 2026-07-25

### Added

- A Pal you evolved into now unlocks that species' saddle and Pal Gear recipes in the Technology tree, the same way catching one would. This was the longest-standing gap in the mod: evolving a Helzephyr into a Helzephyr Lux gave you the Pal, but its saddle stayed uncraftable for good. Palworld ties those recipes to having caught the species, not to owning it. Turn it off with `unlockCatchTech = false` in the config if you would rather keep the catch requirement. Thanks to everyone on Discord who kept reporting the missing saddle.

### Changed

- The mod now ships a small native component next to the Lua scripts. Only the technology unlock uses it; everything else works exactly as before. It is built against the current UE4SS Experimental (Palworld) release, so an older UE4SS will not load it. In that case evolutions still run normally and only the recipe unlock is skipped.

## [1.3.11] - 2026-07-24

### Fixed

- The `inWater` condition now also counts when the player is swimming, not only the summoned Pal. Hovering and flying species like Suzaku float above the surface and never enter the swim state, which made water evolutions (Suzaku into Suzaku Aqua) impossible to trigger. The region conditions already read the player's position, so this brings water in line. Thanks to the player who reported the stuck water adaptation.

## [1.3.10] - 2026-07-24

### Added

- Every evolution condition can now be negated with a leading `!`: `"!night"` requires it not to be night, `"!knowsMove:Dragon"` requires knowing no Dragon move. Negated thresholds check strictly below - `"!trustRank:4"` means trust rank 1-3, `"!ivEach:70"` means at least one IV under 70. That makes opposite branches possible, like a Depresso that becomes Katress at trust rank 4+ but Daedream below it. The radial menu names negated requirements the readable way ("Trust rank < 4", "not Daytime"). In the web configurator every condition token got a small invert toggle. Works in hand-written configs too; mod versions before 1.3.10 simply ignore `!` conditions. Thanks to the player on Discord who suggested trust-based branching.

### Fixed

- Evolve rejection notices (missing materials, level or conditions) now arrive as a private system line instead of a chat line attributed to you. On a server the host delivers the reason, so it reads as a system message rather than something you appeared to type in chat.
- After a dedicated server restarts and you reconnect without restarting your game, evolution no longer gets stuck showing "This server does not run Palvolve". The client used to drop the host's re-greet if it arrived before the reconnect finished settling, then time out and disable evolution until a full game restart. It now keeps that greet, so a rejoin re-enables evolution on its own.

### Known issues

- A Pal you only evolved into, never caught, does not unlock its saddle or Pal Gear recipe in the Technology tree. Catch that species once to unlock it.

## [1.3.9] - 2026-07-23

### Added

- Per-stat IV conditions for custom trees: `ivHP:<n>`, `ivMelee:<n>`, `ivShot:<n>` and `ivDefense:<n>`, each an at-least threshold on that single talent (1-100). They sit next to the existing `ivTotal` and `ivEach`, work in hand-written configs and in the web configurator, and name their requirement in the radial menu like every other condition.

### Changed

- The egg filter is now off by default. Eggs hatch the species they normally would; enable the filter in the config or the configurator if you want eggs to only ever hatch base forms. A new guide, `EGG-FILTER.md`, explains what it does with diagrams and a worked example.

### Fixed

- With the egg filter on, the game's special eggs are now left alone. Mutation eggs and the glowing WorldTree eggs hatch what they should; only ordinary evolved-form eggs are turned back into their base. Thanks to the players who flagged the breeding side effect.
- A pair you disabled in a custom tree no longer affects what eggs hatch. The egg filter now respects the enabled switch on each pair.

## [1.3.8] - 2026-07-22

### Fixed

- On a busy dedicated server the host's join greet can arrive a few seconds after you enter the world. When that happened the client gave up too early, showed "This server does not run Palvolve" and disabled evolution for a moment - even though the server ran Palvolve and evolution still worked. The wait before that verdict is now longer, and reaching it no longer pops the warning on its own. The message shows only if you reach for evolution before the server has answered, and a late greet re-enables everything quietly.

## [1.3.7] - 2026-07-21

### Added

- Four new evolution conditions for custom trees: `playerLevel:<n>` (your trainer level), `trustRank:<n>` (the pal's trust rank, 1-10), `ivTotal:<n>` (the four IVs combined) and `ivEach:<n>` (every single IV). All are at-least thresholds, work in hand-written configs and in the web configurator, and show their requirement in the radial menu like every other condition.
- Palvolve now writes its version to the UE4SS log at startup, next to the existing loaded marker, on both the server and the client. This makes support logs identify the running build at a glance, which matters most on servers where the version was previously not visible anywhere in the log.

### Fixed

- Closing the radial menu with ESC committed the hovered entry anyway - only the radial key itself counted as a cancel gesture. ESC now cancels cleanly and nothing triggers.
- On dedicated servers, replies to `/palvolve` chat commands showed up twice: once as the private system line from the server and once as a line attributed to the player, produced by their own client. The client half now only writes to the log; the server's system line is the single visible reply.

## [1.3.6] - 2026-07-20

### Fixed

- The Save Cleaner set `LocalData.sav` aside and cost players their revealed map - the file carries the map fog, and the rebuilt one starts black. The stale mod reference inside it turned out to be harmless (isolation-tested), so the cleaner no longer touches the file at all. If an earlier cleaner run took your map, run the new cleaner once on the world: it restores the set-aside file and brings the map back, keeping the rebuilt one next to it. Reported on Nexus within hours - thank you.

### Changed

- The cleaner's write routine now refuses to run unless the automatic full world backup exists, as a hard guarantee instead of a convention. The backup was always created first; now nothing can write without it.

## [1.3.5] - 2026-07-20

### Fixed

- The uninstall assistant spoke English regardless of your game language. Everything it says in chat - the findings, the workbench locations, the clean verdict, the keep-the-data-folder reminder - now uses the same seventeen languages as the rest of the mod, as do the rollback messages and the help line. Log lines for support stay English.

## [1.3.4] - 2026-07-20

### Added

- A guided uninstall: run `/palvolve uninstall` in chat (single player or host) while the mod is still installed. It deletes every Palvolve item from your inventory for real, removes the technology unlock from your save, scans every container in the world - chests, pals, other players - and names the exact spot of every remaining stack, and lists placed workbenches. Run it until it reports the world clean. Background: the game keeps references to mod items in places nobody can reach by hand, discarding an item only drops it for base pals to haul into chests, and a destroyed chest can leave its contents alive inside the save. Reported by MADMIKEYMAN and Joryuu, whose chest find led straight to the deepest of these cases.
- The Save Cleaner, a small offline tool (in `save-cleaner/`, also attached to the GitHub release): with the game closed it removes every Palvolve trace from a world's save files - remaining item stacks become plain Stone, placed workbenches and their work assignments go away, and the crafting statistics inside each player file lose their mod entries. After it runs, the world loads on a machine with no Palvolve at all - including a save the cloud synced to a PC that never had the mod, and a world that already refuses to load.
- When you join a server that runs Palvolve with the same version as your client, the chat now also shows your own client version right under the server's line, so a match is visible at a glance. A version difference keeps showing the existing warning.

### Fixed

- On rented game servers Palvolve could fail to notice it was running on a dedicated server, and started the parts of the mod that only belong on a player's machine. Those parts then kept searching for menus that never exist on a server, which wears on the server the longer it runs. The mod recognized a server by the name of the folder it was installed in, but a host may name that folder anything it likes - GPortal names it exactly like a player's installation. Palvolve now looks for the dedicated server's own program file, which no game client ever has.
- Messages meant for a single player - evolution confirmations, costs, rejections - appeared in the global chat attributed to that player, readable by everyone on the server. They now arrive as a private system line only the addressed player sees.

### Known issues

- A running game cannot clean its own crafting statistics, so `/palvolve uninstall` alone does not make a world independent of the mod. Two supported ways close the gap: keep the small `PalSchema\mods\Palvolve` data folder installed (it defines the items so the save stays readable, and does nothing else - remember it again after a game reinstall, since Steam syncs saves but not mods), or run the offline Save Cleaner once and the world needs nothing at all. The README has both procedures; a world that no longer loads recovers with either.

## [1.3.3] - 2026-07-20

### Added

- Palvolve now checks whether the server you join runs it. On a server without Palvolve the mod tells you once and disables evolution for that session, instead of letting you unlock the technology and craft stones that the server then discards. On a server that does run Palvolve you get a chat line naming the version it runs, plus a warning if that version differs from your own. Single player and hosted games are unaffected and never show a message. Reported by Learoyjenkins.

### Fixed

- The game could crash when leaving for the title screen, or disconnecting from a server, while a transformation was still playing. The recall scheduled for the end of the dissolve kept running after the world was already gone and reached for characters the game had freed in the meantime. Every stage of the transformation now confirms the world is still there before it touches anything, and an interrupted transformation ends where it stood.
- The Evolve entry could be missing from the hold-4 wheel for a whole session, and only came back after a restart. The wheel's interface classes load late in some sessions, and registration used to give up after a fixed number of attempts. It now waits for those classes to appear.
- A retry loop that installs the egg filter never noticed it had succeeded and kept running for the entire session, on servers as well. It now stops once the filter is in place.

### Changed

- License changed from MIT to GPL-3.0. Derived mods must be released under the GPL-3.0 as well, with source available and credit kept. Releases up to v1.3.2 remain MIT.

### Known issues

- Work suitability keeps the values of the form a Pal evolved from until you reload. The base suitability shown in the team and Palbox screens is built once when a Pal is loaded and is not rebuilt when its species changes, and it cannot be rebuilt from a mod while the world is running. Job skill book bonuses are unaffected. Relogging shows the correct values, and Pals evolved in earlier sessions are already correct. Reported by mat pet telo tiga.

## [1.3.2] - 2026-07-19

### Fixed

- Eggs that would hatch an evolved form hatched nothing at all - the egg was consumed and no Pal appeared. The filter rewrote only the model's replicated hatch copy, not the egg's own stored save parameter that the game builds the hatched Pal from, so the mismatched hatch produced an empty result. The egg's stored species is now normalized server-side at hatch-complete, before the Pal is built, so a base form hatches as intended. Reported by Catch 34.
- The "X was born" message named the evolved form while a different base-form Pal was received. That message reads the replicated hatch parameter, which is now written to the same base form as the Pal, so the notification and the hatched Pal always match (previously mismatched on dedicated servers, where the two replicate separately).

### Changed

- Eggs follow evolution chains only. An egg of an evolved form hatches a base form; a pure element adaptation (the same Pal in a different element) hatches unchanged. Where the chain runs through an element-adapted form, or a base carries element variants, the egg hatches one of the whole base family - the plain base or any of its element variants - and where several lineages or variants qualify, one is chosen with equal chance.

## [1.3.1] - 2026-07-18

### Fixed

- Fix attempt for installs that lost the Pal Alchemy Workbench, the level 10 technology entry and every stone. Affected logs point to a load-order problem in the modding frameworks: when the game boots faster than UE4SS finishes initializing, the session's first text conversion fails and stays failed (a one-time lookup cache in the UE4SS library), and PalSchema then drops the whole schema half of the mod. This could not be reproduced locally, so it is the best-supported theory from the reports rather than a proven diagnosis. Item and building names now live in the translation files alone, so those loaders run without the fragile conversion; unaffected setups behave exactly as before (verified).
- On sessions with that broken text conversion the Evolve entry in the hold-4 wheel showed Japanese template text. The label now falls back to the engine's own text converter.

## [1.3.0] - 2026-07-18

### Changed

- The transformation finale is rebuilt around the target form's elements. A light beam wraps the growing Pal while element bursts climb around it; the moment it snaps to full size, its primary element fires a centerpiece - a flame explosion, a lightning strike, a water geyser, ice blades or a dark pillar wrapped in a darkness shroud - while the second element rings the body. Dual types alternate both elements through the accents, adaptations reveal in the element they change into, and every effect scales with the size of the target species.
- Transformations now sit exactly on the ground. Placement follows the engine's own collision capsule and floor measurements instead of species table values, which used to sink large evolutions into the floor, float effects far above small ones and let the growing Pal jitter against gravity.
- On dedicated servers the full transformation cinematic plays for the evolving player, correct heights included. Bystanders see the regular recall and resummon.
- No effect ever plays above the new form's head, and the finale goes quiet right before the Pal lands facing you.

### Fixed

- Aborted transformations no longer leave effect systems running or the Pal hovering at the wrong height.
- If a game update removes one of the effect assets, the finale falls back to simpler bursts for that element instead of failing.

## [1.2.1] - 2026-07-17

### Fixed

- Steam Workshop installs were missing the entire PalSchema half of the mod (Pal Alchemy Workbench, stones, technology entry): the official mod loader copies the contents of the PalSchema install target into `PalSchema\mods\Palvolve\`, and the package carried an extra inner folder, so everything landed one level too deep and PalSchema loaded nothing. The Workshop package now ships the schema content directly under its install target. Manual installs from the GitHub zip were never affected.
- Info.json `MinRevision` now follows the official revision convention (trailing digits of the title-screen version, currently 619) instead of the Steam buildid, which the loader could reject as an impossible requirement.

## [1.2.0] - 2026-07-17

### Changed

- New default tree, curated with the community (DooDesch + Patman): 143 transformations, up from 99. Every v1.1.0 pair is kept; 45 pairs join, including full crossover families (Kelpsea to Jormuntide/Suzaku Aqua, Ribbuny to Petallia, Hoocrates to Shadowbeak, Depresso to Nyafia).
- The default tree now uses conditions: Mau becomes Sekhmet only in the desert by day and Wispaw only at night or in caves; Pengullet Lux branches into Penking Lux or - while electrified or in a wildlife sanctuary - Dynamoff; Kelpsea reaches Suzaku Aqua in water and Jormuntide while electrified or knowing a Dragon move; Relaxaurus turns Lux only while electrified (just like the Palpedia tells it); Suzaku needs water for Aqua; a Swee is only promoted to Sweepa with a Sweepa in the party.
- Balance pass on the new pairs: Petallia routes 21 -> 30, Lyleen 28 -> 40, Shadowbeak 44 -> 48, Cryolinx 28 -> 36, Grizzbolt 35 -> 38, Kelpsea crossovers 33 -> 38; Teafant -> Mammorest Cryst is labeled the fun chain it is (level 40).

### Compatibility

- Existing config_user.lua files and share links keep working unchanged - a user config fully replaces the default tree, and material costs stay opt-in.

## [1.1.0] - 2026-07-17

### Added

- Multiplayer and dedicated server support: a connected client can evolve on a dedicated server. The server validates ownership, level and cost, performs the species swap authoritatively and consumes the stones from the requesting player, and the client plays back the transformation. Singleplayer and co-op host keep the identical in-process path. Info.json ships separate server-side install rules (`IsServer`), so dedicated servers using the official Workshop flow install the mod as well.
- Conditional evolutions: every pair can carry `conditions = { ... }` (AND semantics) that must hold at evolve time - day/night, in water, status effects (burning, electrified, frozen, wet, poisoned, stunned, sleeping, muddy, blinded, toxic gas), locations (cave, desert, volcano, snow, grassland, forest, sakura, dark island, sky islands, mushroom island, World Tree, oil rig, wildlife sanctuary), gender, gliding, own base, in combat, plus parameterized `knowsMove:<Element>` and `inParty:<CharacterID>`. Either/or branches (X/Y evolutions) are two pairs with the same target and different conditions; the radial menu merges them into one entry that unlocks when any variant holds.
- Configurator support: conditions are editable per pair (with a duplicate button for either/or branches), travel through share links (payload v2; old v1 links keep working) and the exported `config_user.lua`.
- Blocked radial options now name the missing conditions ("Dynamoff needs: Electrified or In a wildlife sanctuary"); the level-up hint names conditions as "(when: ...)".
- Chat command `/palvolve rollback`: typed into the normal in-game chat, it restores your last evolved Pal to its previous form (IVs included) from the automatic pre-evolution snapshot. Works in singleplayer, co-op and on dedicated servers, scoped to the requesting player.
- All chat messages, blocked reasons and menu entries follow the game language (17 languages), including localized Pal names; on dedicated servers each client gets messages in its own language.

### Compatibility

- Older mod versions ignore the `conditions` field entirely (those pairs behave as unconditional); unknown condition ids from newer configs are dropped at load with a log line.
- Config schema version 4 (mod) / emitted `config_user.lua` schema 2 (web).

### Known issues

- Dedicated servers: the final reveal effects (target element bursts + evolution flash) do not render on the client yet; the evolution itself completes correctly and preserves the Pal's identity.

## [1.0.0] - 2026-07-15

### Added

- Evolution chains, fun chains and 87 element adaptations, curated and config-driven, with per-pair level thresholds.
- Radial menu integration: an "Evolve" entry in the hold-4 wheel opens a submenu with every available option plus cancel; unavailable entries are greyed out and entries follow the game language.
- Staged transformation sequence: spin-up, shrink into light, growth reveal, with the game's element effects (old element while dissolving, target element at the reveal; dual-element Pals alternate).
- Alpha and Lucky preservation: Alphas evolve into the Alpha form of the target species, Luckys stay Lucky.
- Stone-based cost system: Evolution Stones and per-element Adaptation Stones, fully transactional with refunds on abort; optional drop-based material costs on top.
- Pal Alchemy Workbench: an own buildable crafting bench (technology level 10) for element essences (skill fruits 1:1 or 10x elemental parts) and for forging Evolution and Adaptation Stones, with a recipe list ordered stone > adaptation stones > essences.
- Egg filter: eggs hatch base forms only (on by default, configurable).
- Identity preservation across transformations: level, nickname, gender, passives, IVs, souls, condenser rank and learned moves; +5 to all IV talents per stage.
- Snapshots before every transformation with automatic cost refunds on abort.
- Configuration overlay: the [Palvolve Configurator](https://palvolve.doodesch.de) exports a `config_user.lua` that loads from `%LocalAppData%\Pal\Saved\Palvolve\` (or next to `config.lua`) and survives mod updates.
- F2 keyboard fallback for check and confirm without the radial menu.
