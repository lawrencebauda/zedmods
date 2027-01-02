# Changelog: the releases

What each published version brought, newest first. Download only from the [releases page](https://github.com/lawrencebauda/zedmods/releases). Every single build: [CHANGELOG_BUILDS.md](CHANGELOG_BUILDS.md).

## Next release: 1.3 (not published yet)

- The mod is called **ZED MOD - BANK HEIST Enhanced** everywhere: in VISE's menu, in the installer and in Windows.

## 1.2: build 316 (2027-01-02)

[Release page](https://github.com/lawrencebauda/zedmods/releases/tag/RELEASE_1.2), `ZED_MOD_Setup.exe` and `ZED_MOD.zip`. Builds .256 to .316.

**New: Renzu**
- Renzu sits in his parked Thrax by the black market, with a song on the car radio. Look at him and the game shows his name, RENZU. Neither he nor the car can be hurt, moved or stolen.
- Attack him or his car and he gets out, sprints after you and uses nothing but his fists, with the moves of your own character. Nothing knocks him down, and one punch that lands kills.
- The shop is in his trunk now: open it to take the drill and to buy drill charges and breaching charges.
- He writes the mission messages instead of Yasmani, in a bubble like the game's own.
- His first two messages come from "Unknown", with a question mark as the picture, and send you to Little Cuba. With the second one his own icon appears on the map and the minimap, blinking, and it stays at the edge of the minimap until you have the drill; after that the minimap only shows it near him. Come close to his car and he writes again, now with his own picture; once you have the drill, the game tells you that you can drill bank vaults.

**Update notice**
- The game shows a notice when a newer release is out. Once per start, the mod asks GitHub for the number of the newest release; nothing is downloaded or sent along. `update_notice = false` switches it off.

**Menu (Inventory)**
- Complete the first mission at once, reset your mission progress, or delete your whole inventory of this mod.

**The Big One**
- Steadier: the mod reads how much room the game has left for things of mods and keeps some free, so the vault no longer crashes it when it is full, and there is a switch for slower PCs.
- Jason and Lucia can both place the breaching charge, and nothing else opens the vault. The first one is free, every other one costs $250,000 instead of $20,000.
- Its red zone reaches two miles if you did not cut the alarm on the roof: you cannot lose your stars inside it, only outside.
- The helicopter comes back 1 minute after you shot it down, then sooner and sooner, one at a time.
- It closes behind you once it is robbed or its alarm went off.
- Forced doors and the blast of the vault set off the bank's alarm every time. With the vault open, the police push much faster.
- No table in the vault is filled up again with money you have already taken, and the bag holds whole piles again.
- At most 5 stars, held for 30 minutes.

**Fixes**
- The song on Renzu's car radio no longer stumbles or jumps from one ear to the other.
- The Big One opens again after it was closed. Driving past it used to close it for another 3 days.
- While it is closed its entrances stay locked.
- Renzu's list stays open when you buy a breaching charge.
- No spike strips from a TRU cruiser while you are dead or being arrested.

**Police and chases**
- When you die or get arrested, the red zone, the countdown and all of our police are gone.
- Our helicopter no longer sinks into the ground after a chase.
- Switching characters in a chase keeps the police: they go on after the one you are now.
- A stolen TRU cruiser gets the best mod shop parts, stays bulletproof, keeps its spike strips, and nobody gets in any more.
- Your car is pressed onto the road in a chase and does not float, and cruisers do not lean on it any more.

## 1.1: build 255 (2027-01-01)

[Release page](https://github.com/lawrencebauda/zedmods/releases/tag/RELEASE_1.1), `ZED_MOD.zip`. Builds .230 to .255.

**The Big One**
- It is the mod's own system now, with its doors, cards, puzzles, guards, loot and alarm.
- Customers, staff and guards no longer appear or vanish before your eyes.
- Officers push in when you stay too long, also in the basement and on the roof.
- Robbing it never makes you Irredeemable in the criminal profile.
- Your partner (Jason or Lucia) is not evacuated with the customers and never counts as a witness.

**Police and chases**
- Cruisers keep up with really fast cars, up to 500 m behind you from 160 km/h on.
- Small banks at 5 stars: another cruiser every 30 seconds, at most 3 at once.
- A crash only damages a cruiser you drive yourself.
- Staring at a cruiser holds it back for 2 seconds at most.
- Spike strips land closer in front of you, and tyres that roll over them blow out down to the rim. They also work when your partner drives and you shoot.

**Under the hood**
- One plugin, `ZED_DLC.asi`, instead of two.
- Less work for the game.
- No logs, diagnostics or debugging tools in the player package.
- The sounds of the security PC, countdown and alarm are heard from where you are.

## 1.0: build 229 (2026-12-31)

[Release page](https://github.com/lawrencebauda/zedmods/releases/tag/RELEASE), `INSTALL_RELEASES.zip`. The first official release.

- Rob 8 small banks and the Big One.
- The Big One's police helicopter carries two snipers, follows your car and comes back. Hide on the roof and officers take the elevator.
- Steal a TRU cruiser and deploy its spike strips yourself.
- Fairer chases: you can escape them, and your car is no longer thrown around when they hit it.
- Crashes damage the police cruisers; bullets do not stop them.
- Smoother animations for the bank cards, the security reader and the roof alarm.
- Yasmani waits with his first message until you are really playing.
- Fixed: the mod starts again. Build 228 did not load at all.
