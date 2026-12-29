# Friend (formerly Wrist Diary)

> **For the home PC: 0.16.1, 0.16.0, 0.15.0 and 0.14.0 are all unbuilt; one build covers
> them.** 0.16.1 is what a read-through of that unbuilt code changed (see Versions).
> 0.16.0 is the smallest (see Versions): one new accessor in `FriendPet.mc`
> (`activeDays`), two changed constants, and in the view `effortDaysToMark`, `mTrailReached`
> and a few changed lines in `walkKept`, `drawReward` and `drawWalkResultScreen`. Nothing in
> it is a new kind of call.
>
> **0.15.0 is the first build for two watches.** The
> manifest now lists `vivoactive6` beside `fr265`, so `scripts/home-verify.ps1` builds both.
> 0.15.0 changes how input arrives (see 0.15.0 under Versions), so the FR265 needs a look
> too, not only the new watch. Written with no SDK; what only a compiler and a wrist can say:
>
> - `WristDiaryDelegate.mc` no longer has `onSelect`. START is read in `onKey`
>   (`KEY_ENTER`, and `KEY_START` behind a `has` check). On the FR265: START must still do
>   everything it did, and a tap on home should now pet the friend (it never has).
> - `onHold`, `System.getDeviceSettings().inputButtons & System.BUTTON_INPUT_UP`, and which
>   key the Vivoactive's upper button sends. The DEBUG DATA card's second line ends in `BT`
>   (buttons) or `SW` (swipes): the FR265 should say `BT`, the Vivoactive `SW`.
> - One touch-and-hold on the Vivoactive's home screen should open the DEBUG DATA card and
>   stop there. If the watch raises both the menu behavior and `onHold` for one hold, it
>   would go straight on to the new-look path.
> - Text on the 390 px screen. The mock draws it with the FR265's font sizes, which is a
>   guess: `preview/12-touch.png` is what to compare the simulator with.
> - The sprites are one pixel size, baked for 416 px. On 390 px the friend is about 6%
>   larger against the text. `smallDrop` lowers it on the two pick cards; nothing else moved.
>
> **0.14.0 is under it and also unbuilt.** It was written on top of the 0.13.1 that builds. It adds a way to bring a saved friend back and keeps what Friend
> asked (`WALKING?`, `WORKING OUT?`) inside the export (see 0.14.0 under Versions). New and
> uncompiled: the file `FriendAdopt.mc` (two global functions, one returning an empty typed
> array literal), `FriendPet.adopt`, and in `WristDiaryView.mc` `noteOffer`, `answerOffer`,
> `exportOffers` (an array read back from `Storage`, changed in place and stored again) and
> the adopt lines at the top of `beginPet`. `scripts/build-friend.ps1` gained `-Device` and
> `-Adopt` and was only syntax-checked here, like `install-friend.ps1` and `read-friend.ps1`.
> After a build: the export marker should read `FRIEND_EXPORT_BEGIN,7,` and the version, and
> `read-friend.ps1` prints a "What Friend asked" table once Friend has asked something.
>
> **0.13.1** clarifies the shared screen text, including effort messages, daily progress,
> rewards, activity instructions, and recording errors.
>
> **0.13.0 builds for the FR265** with indoor Cardio and Strength recording. It still needs
> a physical workout and Garmin Connect sync to confirm both activity labels.
>
> **0.12.0 runs on the watch** (its 2026-12-17 export says so, and the pet evolved on
> 2026-12-16), with 0.11.1, 0.11.0 and 0.10.1 under it. What the compiler and the first look
> said never came back to this repo: if the build needed edits, they are not here, and the
> notes below stand as they were written before it. One thing the export showed: the
> `FRIEND_WALK_OFFER*` lines do not survive. Every exit writes a full export (about 4 KB)
> into a log that keeps about 10 KB, so a session's event lines are gone two opens later.
> The `WALKING?` card has fired on the watch at least once (seen 2026-12-28, at the gym while
> sitting on a bench, and dismissed): a false alarm the log could not show. 0.14.0 keeps the
> offers in the export for that reason.
>
> All four were written on a machine with no SDK. 0.12.0 is the `WALKING?` card (see Versions); new and
> uncompiled when written: `using Toybox.Attention` in the view with `Attention.vibrate` (the call is
> the hardware probe's), `ActivityMonitor.Info.distance` read as cm, and `trackWalking`,
> `walkOfferDue`, `beginWalkOffer`, `endWalkOffer`, `acceptWalkOffer`, `drawWalkOffer`. Its
> thresholds come from two logged walks, so the first real ones are the test: every offer writes
> `FRIEND_WALK_OFFER,<second>,<steps>,<buckets>` and `FRIEND_WALK_OFFER_END,<0 nobody, 1 yes,
> 2 Back>,<second>` to the log, and a late yes adds `FRIEND_WALK_BACKFILL,<meters>,<seconds>`.
> 0.11.1 only changes four strings and a font list. 0.11.0 puts the time of day at the top of the home and walk screens and
> shows distances in miles on a watch set to miles (see Versions). Unproven on a compiler:
> `Float.format("%.2f")` on `Number / Float`, `DeviceSettings.distanceUnits == System.UNIT_STATUTE`
> and `is24Hour` (`clockText`, `isStatute`, `walkDistanceText`, `kmText`, `trailGoalShown`).
> 0.10.1 was one fix: the card Friend leaves through said `ready to evolve!` and every button on it
> left. START there now opens the evolution choice (see 0.10.1 under Versions). New and
> uncompiled: `rewardOffersEvolve`, `beginEvolveFromReward`, `leaveEvolve` and `rearmExitTimer`
> in `WristDiaryView.mc` (a stopped one-shot `Timer` started again is the unproven call).
>
> **0.10.0 ran on the watch before that** (its 2026-12-07 export, read 2026-12-09), and
> nothing came back from that build either. Run `scripts/home-verify.ps1` (or `scripts/build-friend.ps1`)
> and expect compiler errors in the pet files (`FriendPet.mc`, `FriendArt.mc`, `FriendVoice.mc`,
> and 0.9.0's `FriendSprites.mc` and generated `FriendSpriteTable.mc`) and the pet section at the
> end of `WristDiaryView.mc`; the sensing code above it is unchanged from 0.7.1. Then compare the
> simulator with the sheets in [preview/](preview/) (`python scripts/friend_preview.py`
> redraws them; `--check` holds the mock to the Monkey C). Unproven on a compiler: the
> `FriendLook` module constants, the three-deep `mLines` array cast, `Math.pow(...).toFloat()`,
> `onTap` in the behavior delegate, and whether a tap on the FR265 would otherwise arrive as
> START. Add what the compiler says to `common/language/COMPILER_FACTS.md`.
>
> **0.9.0 put the real art on the watch and 0.10.0 gave it faces. Three things about that are
> unproven:**
> 1. *A bitmap bigger than the screen.* The friend is drawn from sprite strips (one per
>    character, colorway and size), and the home-size strips run up to 659 x 520 px, about
>    1.3 MB in the graphics pool. The ink face has only ever loaded 416 x 416. If the watch
>    refuses a strip, Friend does not crash: that character shows as the old drawn shapes.
>    So the first look at the home screen answers it. If it is the shapes, the fix is in
>    `scripts/bake_friend_sprites.py` (`pack`: smaller strips), not in the watch code.
> 2. *81 more resources* (60 pose strips, 5 face strips, 16 emblem strips, 1.4 MB of PNG). The bitmap-budget probe
>    built and loaded 400, so this should be routine; the PRG size is the number to note.
> 3. *`setClip` + `drawBitmap` at five frames a second* on a strip that size. Both calls are
>    the ink face's, but it never animated with them. A frame is three copies: the pose, its
>    face, the emblem. Watch the home screen for stutter.
>
> Everything else about the art is done before the build: `python scripts/bake_friend_sprites.py
> --check` passes when the committed strips match the sheets.

A deliberately plain, local-only first friend. It reuses Wrist Diary's application UUID so
installing it replaces that prototype instead of adding another app slot.

## Versions

Friend uses `major.minor.patch` versions. The current version is `0.16.1`, shown beside `FRIEND`
at the top of the DEBUG DATA card (Up once from home) and included in every export marker. The earlier unlabelled first
dogfood build is treated as `0.1.0`. A `0.3.1` export may appear in old logs: it was a local
build that never reached git, and `0.4.0` was built on `0.3.0` instead. Increase the patch number for fixes, minor for compatible
data/features, and major if stored data or behavior is intentionally broken or replaced.

**0.5.0 — Walk with Friend:** the T19-proven foreground recorder is now an explicit Friend mode.
It creates a standard Walking FIT activity with GPS, HR and distance for Garmin Connect. Ending a
walk is an explicit foreground confirmation; a `CLOSED`/`onStop` save remains best-effort only,
because T20 returned success but produced no FIT file.

**0.5.1 — No trap on the walk result:** START and Back always leave the `WE WALKED` /
`WALK FAILED` card, even when the FIT session refuses to discard; the next walk retries that
cleanup and reports `CLEANUP ERR` if it still fails. Also two casts for the type checker.

**0.6.0 — Beat intervals (test plan T11):** the sensor listener also asks for beat-to-beat
intervals. Every session summary now tallies how many arrived, how many differed from the one
before (a constant 1000 ms means interpolated beats, not HRV), the min and max in ms, and the
same count/changes pair taken while a Friend Walk was recording. Export format 5. If the watch
refuses the option, Friend logs `FRIEND_RR_ERROR`, records `rr_count` −1 and falls back to the
motion-only listener 0.4.0 ran with.

**0.7.0 -- Export on every exit:** the watch firmware encrypts Connect IQ app storage
(`GARMIN/Apps/DATA/*.DAT` reads as random bytes over USB), so the log export is the only readable
copy. Friend now writes the same export the DEBUG DATA card does every time it exits, Back or
watch-closed, after the session summary is saved. A failed export logs `FRIEND_AUTO_EXPORT_ERROR`
and changes nothing stored. The DEBUG DATA card still works for an export mid-session.

**0.7.1 -- Hide/show timeline:** every `onShow` / `onHide` writes `FRIEND_SHOW,<elapsed s>` /
`FRIEND_HIDE,<elapsed s>,<hide count>` to the log beside `FRIEND_EXIT`, so a session the watch
closed can show whether the close followed a hide that never got its show back. The 2026-10-31
[field log](../../field-logs/2026-10-31_friend-export.md) counted 3 hides in each such session and
could say no more. No stored data or export format change.

**0.16.1 -- A tap never keeps a choice (unbuilt):** 0.15.0 let a tap do the main action on
the voice and emblem cards, and the main action there is the one that keeps the friend's
look: three stray taps on a new watch would have hatched a friend with whatever color and
voice were showing. Those two cards now take the button (`PRESS keep` on a swipe watch); a
tap still moves from the egg to the voice card, and from the voice card to the emblem card
when one follows. Found by reading the unbuilt code, along with a comment that claimed more
than `effortDaysToMark` does. No stored data changed.

**0.16.0 -- More to notice between evolutions (unbuilt):** the band ladder is sized for
someone who shows up daily. The pacing sim gained a twice-a-week walker
(`scripts/pet-pacing-sim.ps1`), and for them the bands land on days 41, 65, 93 and 132: a
month or more with nothing new after the first evolution. Three changes, none of which
touches a stored number:

- **Trail landmarks are said out loud.** A walk that carries the trail past its landmark ends
  on `WE MADE IT!` with the landmark's name, where it used to change only the trail card's
  `next:` line.
- **Past the marathon there is a club every 10 km, or every 10 miles** on a watch set to
  miles, where there was one every 50. At two walks a week that is one every two or three
  weeks.
- **Every fifth day with effort in it** is said on that day's reward card (`25 days of
  effort!`, in place of the voice's line).

And the daily window is wider: effort is paid in full for the day's first **45** effort
minutes and at half to 90 (30 and 60 before). One ordinary 45 to 60 minute session is now
counted nearly in full; a daily 20 to 30 minute habit earns what it did. Why, with the
numbers: `garmin-pet/12-pet-state-and-economy.md` §7.1 and §7.2. The today card's goal is
still 30 minutes. Lifetime XP is stored, so no friend moves; a trail already past the
marathon gets a nearer next landmark.

**0.15.0 -- A watch with two buttons (unbuilt):** Friend was written on a watch with five
buttons, and every hint named them. The Vivoactive 6 has a touch screen, an upper button and
a lower one, and it pages by swiping. Friend now asks the watch whether it has an Up button
and words itself to match; the [touch preview](preview/12-touch.png) shows the second set.

| | five buttons | no Up/Down buttons |
|---|---|---|
| start, record, save, keep a look or an evolution | `START` | `PRESS` (the upper button) |
| hatch the egg, look at a form, continue, go home | `START` | `TAP`, or the button |
| change the choice | `UP/DOWN` | `SWIPE` up or down |
| debug card | Up once from home, or Menu | touch and hold on home |
| Back from home in an effort | leaves | asks `LEAVING?` first |

*Taps.* A tap now does the main action on the cards where nothing can be lost (the egg, the
evolution look, a reward, a saved walk's result, the growth card when evolution is ready).
It never starts, ends, saves or discards a recording, and never keeps a hatch, a new look or
an evolution (since 0.16.1): those stay on the button, so a sleeve cannot do them. This is true on
the FR265 too.

*START comes from the key.* The delegate used the "select" behavior for START, and Garmin's
documentation says a tap on a touch screen raises that same behavior, before `onTap` is
tried. That fits two things seen on the FR265: before 0.8.0 a screen tap acted as START
(2026-11-10 field log), and seven weeks of wear since recorded no petting at all, which is
the one thing `onTap` did. Neither proves it: the wearer may simply never have tapped.
START is now read from the key itself and `onSelect` is left alone, so the button and the
tap arrive apart whichever the watch asks first, and the fix does not depend on the guess.

*Leaving.* On a touch watch a swipe to the right is Back, and Back from home ends the visit,
which stops the counting. One stray swipe mid-workout would do it. While an effort is being
counted on a swipe watch, the first Back shows `LEAVING?`; a second Back leaves, and a tap,
the button, a swipe or six seconds stays. A button watch is unchanged.

*The debug card* is out of the swipe cycle on a swipe watch (home, today, growing, trail);
touch and hold on home opens it, and hold again there starts the new-look path.

The two titles `HOW DO I TALK?` and `KEEP FOREVER?` sit one percent lower on every watch,
which is what lets them fit a 390 px screen. `FRIEND_LOOK` gained a second number (1 on a
swipe watch) and `read-friend.ps1` prints which controls Friend chose. No stored data
changed. `python scripts/friend_preview.py` now also draws every sheet at 390 px with the
swipe wording and fails on a cropped line there; `scripts/test-friend-controls.ps1` holds
the tap list and the hint words.

**0.14.0 -- A friend can come back, and the export remembers what Friend asked (unbuilt):**
two things, both about not losing what the watch knows.

*Adopt.* The friend is 32 numbers plus a belly emblem, and until now nothing could put them
back: uninstalling Friend, resetting or replacing the watch, or a rewrite under a new app id
lost the friend for good. Every export already carried the 32 numbers (`FRIEND_PET`); it now
carries the emblem too (`FRIEND_LOOK,<emblem>`), and `read-friend.ps1` writes both to
`pet.json`. `build-friend.ps1 -Adopt <pet.json>` makes one build that carries that friend
(`FriendAdopt.mc`, written by `scripts/friend-adopt.ps1` and put back to its empty form when
the build ends). On a watch with no friend, that build skips the egg and opens with the saved
one saying `I remember you!`; on a watch that has a friend it changes nothing, so it can never
replace a living one. A save from a newer layout is refused. The reward the friend was owed is
dropped, since it belonged to the watch it left. Install a normal build afterwards. The
steps are under "Bring a friend back" below.

*Offers.* Friend logged every `WALKING?` and `WORKING OUT?` it raised, but the log holds about
two exports and every exit writes one, so those lines were gone two opens later. The last six
offers are now kept in Storage under `offers` and the newest four are printed in each export
as `FRIEND_OFFERS,<n>` followed by five numbers per offer: when, kind (1 walk, 2 workout),
answer (0 nobody, 1 yes, 2 Back, 3 unanswered when Friend closed), then for a walk the steps
that raised it and the meters credited from before the yes, for a workout the chapter's age in
20-second buckets and 1 for strength. Only offers Friend raised itself are kept, not a gym
workout started by hand. `read-friend.ps1` prints them and archives them as `offers.csv`.

The export is format 7. To stay under the log's size it sends the newest 27 live rows (nine
minutes) where it sent 30; nothing else moved. Stored data gains one key (`offers`); the pet's
layout is unchanged. The build and install scripts take `-Device vivoactive6`, and each watch
reads into its own folder (`bin/friend` for the FR265, `bin/friend-vivoactive6`), because the
archive merges rows by timestamp and two wearers must not share one. The manifest still lists
only the FR265: the second watch comes with the next version.
`scripts/test-friend-adopt.ps1` checks the adopt file number for number and that the committed
one is empty.

**0.13.0 -- Gym workouts:** while Friend is observing, a sustained effort chapter of about
three minutes without a current walking run offers `WORKING OUT?`. UP/DOWN selects Cardio or
Strength, START starts recording and Back declines. The manual route is START from home,
then UP on the ready-to-walk card. The recorder creates a Garmin FIT with `SPORT_TRAINING`
and the corresponding `SUB_SPORT_CARDIO_TRAINING` or `SUB_SPORT_STRENGTH_TRAINING`, enabling
heart rate and leaving GPS off. Recording continues through rests until START or Back opens
`DONE?`, then START saves and shows `GOOD JOB!`. Friend's effort chapters still earn XP,
including the time before accepting the offer. The FIT starts when recording is accepted;
start manually before a class to capture its full duration. Walking retains its existing
GPS, Walking FIT type, and trail credit. There is no change to stored data or export format.
The [workout preview](preview/11-workout.png) shows the new cards.

**0.13.1 -- Clearer screen text:** effort summaries say `3 min of effort!`, daily progress
uses a goal label, warmth is labeled momentum, and the reward card says `XP EARNED`.
The activity screens use clearer button hints, recording states and error messages.
The four personality voice packs retain their individual character. No data or recording
behavior changes.

**0.12.0 -- "Walking?" (unbuilt):** open Friend, start walking without pressing anything, and
after about two minutes it buzzes once and asks `WALKING?`. START records it as a Friend Walk
from that moment; Back, or a minute without an answer, puts the card away, and Friend does not
ask again that session (START on the home screen still starts a walk). It asks only from the
home screen, with an effort chapter open, the heart rate being read, and the step counter
showing a run of walking: six 20-second records in a row that average 23 steps or more (about
70 a minute), where a record under 15 steps is a pause and three pauses in a row end the run.
GPS starts looking when the card appears, so a yes has a fix sooner.

Garmin cannot backdate a recording, so the activity in Garmin Connect starts at the yes. Friend
counts the whole walk anyway: the effort chapter (the XP) already ran from the first minute, and
the trail gets the recording's distance plus what the watch's own step distance says was walked
between the first walking record and the yes (an estimate, not GPS; capped at 20 km; logged as
`FRIEND_WALK_BACKFILL`). The result card then reads `TRAIL +1.1 mi` under the recording's own
time and distance. A walk said yes to late is never dropped as "too short". No change to the
pet's rules, its save or the export format.

**0.11.1 -- Cropped words (unbuilt):** three lines ran off the round screen: `START walk
BACK cancel` on the ready-to-walk screen (now `START go`; Back still cancels), `BACK keep
walking` under a stray-press `END WALK?` (now `BACK resume`, as on the ordinary one) and the
title `IT'S HATCHING!` (now `HATCHING!`). The walk result's trail line can also fall back to
the smallest font. `python scripts/friend_preview.py` now lists every line no font could fit
as `[cropped]` and fails when there is one; it measures with the mock's stand-in font, so a
line within a few px of the edge can still differ on the watch.

**0.11.0 -- The time, and miles (unbuilt):** the home screen and the walk screen now lead
with the time of day, where `FRIEND 0.10.1` and `FRIEND WALK` were, in the watch's own 12 or 24
hour setting; the version moved to the DEBUG DATA card, which already showed it. Distances
follow the watch's unit setting: on a watch set to miles a walk reads `0.68 mi` and the trail
`23.7 mi`, the landmarks are named `first 1K`, `5K picnic`, `10K ridge`, `half marathon` and
`marathon`, and past the marathon the clubs come every 50 miles instead of every 50 km. A
watch set to kilometers shows what it did before. Everything is still stored in meters; the
pet's rules, its save and the export are unchanged.

**0.10.1 -- Evolving from the card that says so (unbuilt):** from wearing 0.10.0 with enough
XP banked: the reward card after Back said `ready to evolve!`, START and Back both left Friend
and Up/Down did nothing, and the home screen only said `I feel different...`. The choice was
on the GROWING card alone (Down twice from home). Now that card says `START evolve` and START
opens `WHO WILL I BE?`; Back still leaves, Back from the choice returns to the card, and the
`GREW UP!` card after choosing leaves on a press or after 20 seconds. If the session also
gained a band, its `GREW UP!` card comes first and offers the same START. The reward seen at
the next open is unchanged (START there is one press from starting a walk, and this choice is
permanent), and the home line now alternates with `DOWN x2 to evolve`. No change to the pet's
rules or its save.

**0.10.0 -- Faces:** the friend's face is its own layer. The plain face each pose was
painted with is taken off in the bake, and one sheet of twelve faces is fitted to every
character. So the mood shows on the face (misty, fair, sunny, radiant), it blinks, it grits its
teeth while working, and it sleeps with its eyes closed. See "Art slots" below. No change to the
pet's rules or its save.

**0.9.0 -- The real art, first pass (unbuilt):** the hatchling, the sprout and the three first
grown forms are drawn from the generator sheets instead of shapes, in all six colorways, and the
belly carries a pickable emblem that brightens with warmth. See "Art slots" below. No change to
the pet's rules or its save; the emblem is one new Storage key.

**0.8.0 -- The friend becomes a pet (unbuilt):** designed against the
[2026-11-10 field log](../../field-logs/2026-11-10_friend-export.md). The effort chapters Friend
already senses now feed a pet that grows, following
[`12-pet-state-and-economy.md`](../../12-pet-state-and-economy.md):

- **First open is an egg.** Up/Down picks its colorway, START hatches it, then Up/Down picks one
  of four voices (Drill Sergeant, Hype Cheerleader, Deadpan, Zen), each shown with a sample line.
  The egg "heard it all": every chapter Friend still holds is credited at the hatch, so the pet is
  born with its history (about 370 XP, band 2, on the watch this was designed against).
- **Effort is XP.** A chapter earns effort minutes (x1, x1.25 or x1.5 by heart rate over the
  four-hour baseline, shown as one to three flames), tapered within a day, plus a daily-first
  bonus. While a chapter is open the home screen shows the flames and the XP it has earned so far,
  and the bar fills in gold.
- **Back pays out.** After the session is saved, a reward card shows the XP, the flames, one line
  in the pet's voice and the bar moving; START or Back leaves, or it leaves by itself after 20
  seconds. If nobody pressed, or the watch closed Friend, the card opens the next visit instead
  (`LAST TIME`). A band gained adds a `GREW UP!` card.
- **Bands change the pet:** Hatchling (in its shell), Sprout (a leaf, the flex emote), Trainee
  (a headband, the spin emote), then the first **evolution** at 660 XP: the GROWING card offers
  it, Up/Down previews three forms (sleek, round, wild) and a second START makes it permanent.
  Since 0.10.1 the reward card after Back offers it too.
  Later bands add flames, a cape and an aura. The pet waits one band below an evolution until
  the wearer chooses.
- **Mood is weather**, drawn in the sky and on the face (misty, fair, sunny, radiant). It drifts
  to a calm middle, stops drifting after 48 hours away and greets a return warmly. Nothing decays
  as a punishment and there is no fail state.
- **Up/Down is a card stack:** TODAY (weather, today's effort snack out of 30 minutes, warmth and
  rest-day shields), GROWING (band, XP to the next, what it unlocks), OUR TRAIL (distance walked
  with Friend, toward landmarks at 1, 5, 10, 21.1 and 42.2 km) and DEBUG DATA.
- **A tap pets it** (an emote, a line, +5 mood once a day). A tap is never START, so a sleeve on
  the touchscreen cannot start or save a walk.
- **A stray walk is not saved.** Ending a walk under a minute and under 50 m offers
  `START drop it` instead of `START save`.
- The pet is one array of 32 numbers under the Storage key `pet`; every exit exports it as a
  `FRIEND_PET` line (export format 6) and `read-friend.ps1` prints it, so the watch's XP can be
  held against `pet-model.ps1`. `scripts/test-friend-pet.ps1` holds the watch's integer math and
  every tuning constant to the model.
- On the DEBUG DATA card, MENU reopens the colorway and voice choice (a dogfood escape hatch;
  nothing else resets). From band 1 on it ends with the belly mark (0.9.0).

Where 0.8.0 departs from doc 12 as written: flames at +15 / +30 bpm instead of +10 / +20 (the
field log shows why); the displayed band waits below an evolution instead of showing it early;
the only care action is petting; every band's unlock is expressive, because no classifier for
naming moves or counting reps exists yet.

## Art slots

Everything the pet shows comes from five numbers the game sets on `FriendArt` (`setLook`,
`setPose`): **stage** (egg, baby, child, adult), **band**, **form** (sleek, round, wild; adult
only), **colorway** (6) and **face/pose** (faces: misty, fair, sunny, radiant, effort, joy,
sleep; poses: idle, run, hop, flex, spin, flames, sleep), plus a frame counter at 5 frames a
second, and since 0.9.0 the belly emblem (`setEmblem`). Nothing else in the game knows how the
pet is drawn.

**The art is baked on the PC; the watch only copies pixels (0.9.0).** The source is the
generator sheets in [`garmin-pet/art/sheets/`](../../art/sheets/) (the cast and the prompts are
in [PROMPTS.md](../../art/sheets/PROMPTS.md)). `python scripts/bake_friend_sprites.py` cuts every
pose out of its sheet, makes the six colorways by swapping the hue of the blue body, shrinks
each pose to the two sizes it is drawn at (home, and 52% for the cards), and packs the twelve
poses of one character in one colorway at one size into one strip. It also measures where each
pose's feet and belly patch are, and writes `resources/drawables/sprites.xml` and
`source/FriendSpriteTable.mc`. On the watch `FriendSprites` loads the one strip it is showing
and draws a pose with `setClip` + `drawBitmap`: no scaling, tinting or blending, one copy per
frame, and no load when the pose changes.

**The face is a second layer (0.10.0).** Every pose was painted with the same plain face. The
bake finds its two eyes, paints the eyes and the mouth over with the body color around them, and
records the point between the eyes; the cheeks stay on the body. The faces come from one sheet
(`2026-11-11_faces-b.png`, twelve faces on blue discs): each is cut off its disc, its cheeks are
dropped, and it is shrunk until its eyes are as far apart as that character's own. A character
gets one small face strip that serves all six colorways, and the watch copies one face over the
pose each frame. Which face shows: the mood picks misty, fair, sunny or radiant; working picks
the gritted one; the flex is proud; a hop shouts; a tap or a kept memory is glad (the radiant
face); asleep has its eyes closed; and the fair and sunny faces blink once every 23 frames.

| | What ships in 0.10.0 |
|---|---|
| Characters with a sheet | hatchling (Nub), sprout (Sprig), and the first grown form of each lane (Dash, Chonk, Scamp) |
| Poses per character | idle, breathe, droop, back view, crouch, hop, cheer, flex, run A, run B, effort, asleep (the hatchling has eight and shares the rest) |
| Faces per character | fair, blink, sunny, radiant, misty, effort, shout, proud, asleep; two glances and a surprised face are baked and not used yet |
| Storage | 60 pose strips, 1.3 MB of PNG (five characters x six colorways x two sizes); 5 face strips, 39 KB; 16 emblem strips, 82 KB |
| Loaded at once | one home strip (at most 659 x 520 px) or one card strip, one face strip (at most 328 x 255 px) and one emblem strip |
| Belly emblems | 16, each baked in every colorway at three brightness levels: dull below warmth 70, steady from 70, glowing from 90, and a pulse while the friend is working |

Which pose shows: the mood face picks droop (misty) or the idle and breathe pair; effort picks
the effort pose; the emotes use crouch and hop, cheer and flex, front and back; a chapter runs.
Code moves the whole sprite for a hop or a run's bounce and nothing more.

What is still the drawn stand-in, because its sheet has not been made: the egg, the sky, the
flames and the aura behind the friend, the sleeping z's, and the small icons. Not shown on a
sprite at all until their sheets exist: the headband and the cape (the unlock lines still name
them), and the second and third grown forms of each lane, which show the first. The wild form
was painted with a small tooth; it came off with the painted face, and the shared faces have
none. A character whose pose strip or face strip the watch refuses falls back to the drawn
stand-in.

Every emblem can be picked for now (DEBUG DATA, MENU, then START through color and voice); the
plan to start with four and earn the rest is in PROMPTS.md and is not built. The pick is stored
under its own Storage key, `emblem`, because the 32-number save is full.

## What it does

- Opening Friend captures a daily/wrist snapshot and immediately starts observing. There is no
  workout chooser or start confirmation; leave the app open and ignore it.
- While open it reads live HR, compares it with the trailing four-hour baseline, and processes
  25 Hz accelerometer samples. Every 20 seconds it saves compact motion and HR evidence.
- Keeps a rolling 700 live records (about 3 h 53 m), plus 60 launch snapshots and 60 session
  summaries. A session summary preserves the shape of older workouts after detailed data rolls.
- Automatically groups sustained HR and/or wrist-motion evidence into neutral **effort chapters**.
  Two positive buckets within one minute open a chapter; six quiet buckets among the latest eight
  close it at the last strong evidence, excluding a forgotten-at-the-desk tail. Friend never names
  the activity: lifting, stress, chores, and other everyday movement remain deliberately indistinguishable.
- During a chapter the friend speaks in its voice (`With you.` is one of the lines). Afterward it
  says `N min of effort!` and remembers the chapter at the next check-in. Memories never decay and
  skipped days carry no penalty.
- Since 0.12.0 Friend asks `WALKING?` once when the steps say so (see Versions). Since
  0.13.0 it can also offer Cardio or Strength for a sustained effort without a walking run.
- From the companion screen, START enters `FRIEND WALK` and begins warming GPS; START again begins
  the activity even if a fix is still settling. While walking, START or Back opens `END WALK?`;
  START explicitly stops and saves, while Back resumes without a route gap. A successful result
  says `WE WALKED` and the activity syncs through Garmin normally.
- Up/Down pages through the cards to the debug-data card. START there performs the larger text export on demand and
  shows `EXPORTED`; ordinary open/close use does not serialize the whole history. The card also
  shows the T11 tally at a glance: `RR 812  93% VARY` (intervals this session and the share that
  differed from the previous one), `RR NONE YET`, or `RR OFF` when the watch refused the option.
- Back from the companion screen exits immediately after saving a compact session summary, even
  if that save fails. Back from preparation cancels it, and Back from a walk result returns home.
- Every text line is sized to fit the round screen at its height.
- Every session summary records how it ended (`exit_reason` `1` Back, `2` the watch closed the
  app), the elapsed second of the last button press (`last_input_s`, `-1` for none) and the
  number of presses (`inputs`). Each exit also prints one `FRIEND_EXIT,reason,elapsed,last_input,
  inputs` log line. A launch with no session summary at all means Friend crashed; the reader
  copies Garmin's `CIQ_LOG.YML`/`.BAK` crash log next to the export to confirm it.
- Makes no web requests and sends nothing off the watch.

Garmin rotates the app log at about 5 KB and keeps one older file (measured on the FR265:
`.BAK` files of 5150 and 5160 bytes), so only an export under 5 KB is always retrieved whole; a
7.3 KB export on 2026-10-22 lost its start. Export format 6 is therefore host-tested below 4.8 KB
with conservative high-width values even when every detailed row came from a separate short session:

- `FRIEND_DEVICE`: part number, firmware, Connect IQ version, and whether tones and vibration
  are switched on (`1`/`0`).
- CSV rows without header lines (the column names live in `scripts/friend-export.ps1`): the 4
  newest check-in snapshots, the 8 newest session summaries and the 10 newest effort chapters.
- Since 0.8.0, one `FRIEND_PET` line: the pet's 32 saved numbers.
- The 30 newest 20-second live records (the last 10 minutes Friend was open) in a compact
  fixed-width base-36 form, 22 characters a row instead of about 65.

Each check-in snapshot also answers open hardware questions: respiration rate, time to recovery
(hours), SpO2, barometric pressure (Pa) and the age of the newest stress-history sample (s).
There `-1` means the watch answered null, `-2` that this firmware lacks the field, and `-3` that
the call threw. Session summaries also carry battery % at start and end (`battery_start`, `battery_end`), peak
app memory in KB (`mem_peak_kb`) and how many times the screen went away (`hides`; a close by the
watch usually adds one). Since 0.6.0 they end with the T11 beat-interval tally: `rr_count`,
`rr_changes` (intervals unlike the previous one), `rr_min_ms`, `rr_max_ms`, and `rr_walk_count` /
`rr_walk_changes` for the part of the session a Friend Walk was recording; `rr_count` −1 means the
watch refused the option. Session rows stored by an older build are shorter and the reader leaves
their `rr_*` fields blank. Chapter summaries include duration, HR range and peak delta, motion, step
change, whether Back ended the chapter early, and a numeric evidence reason (`1` motion, `2` HR,
`3` both). Missing values are `-1`; Friend never invents a sensor result. All 700 live records
stay in on-watch storage.

## Bounce 2 inspiration

Bounce 2 includes a simple Tamagotchi-style digital pet that rewards returning but requires
manual daily care. Garmin Jr. separately turns daily activity goals into collectible gems and
revealed adventure memories. Friend borrows the persistent character and visible memory, but
automates the credit and rejects pet death, decay, and streak punishment. The chapter is earned
from sensed evidence without a workout chooser or care chore.

- [Garmin Bounce 2 product features](https://www.garmin.com/en-GB/p/pn/010-03399-02/)
- [Garmin collectible-gem thresholds](https://support.garmin.com/en-GB/?faq=z6f6hx0uDc7rd7QjOLPx97)
- [Hands-on description of the Bounce 2 digital pet](https://www.todaysparent.com/family/garmin-bounce-2-review/)

## Build

```powershell
.\scripts\build-friend.ps1
.\scripts\install-friend.ps1
```

### Bring a friend back

A friend that was read off a watch at least once can be put on any watch that has none:

```powershell
.\scripts\read-friend.ps1                        # while the old watch (or the old install) still works
.\scripts\build-friend.ps1 -Adopt bin\friend\downloads\<stamp>\pet.json
.\scripts\install-friend.ps1 -SkipBuild
# open Friend once on the watch: it says "I remember you!"
.\scripts\build-friend.ps1                       # then a normal build
.\scripts\install-friend.ps1 -SkipBuild
```

`install-friend.ps1` refuses to replace a different `friend-<device>.prg` that is still staged
on the watch, so let the watch take the adopt build in before staging the normal one. Keep a
`pet.json` from time to time: it is the only copy of the friend outside the watch, and it is
under 1 KB. A friend read from an export older than 0.14.0 comes back with the watch's default
emblem, which the new-look path can change.

The build is `bin/friend/friend-fr265.prg`. The installer copies it and the required empty
`wrist-diary-fr265.txt` log through the watch's MTP interface. Garmin retains that original log
basename because Friend intentionally reuses Wrist Diary's app identity.

After installation, **safely disconnect** means using the button/control on the Forerunner itself
to leave its USB connection mode, then letting the watch finish its on-watch app sync/update step.
Do not interpret it as merely pulling the cable immediately. Wait until the watch finishes
processing the staged app; then open Friend, press Up once for the DEBUG DATA card and confirm the version at its top.

## Retrieve later

Reconnect the watch and run:

```powershell
.\scripts\read-friend.ps1
```

Since 0.7.0 every exit already left the newest export in the log; on older builds, open Friend,
use Up/Down to reach `DEBUG DATA` and press START before reconnecting. The reader copies both the live log and rotated backup, writes parsed CSV files under the
ignored `bin/friend/downloads/` directory, and leaves on-watch data untouched. Every read also
merges its rows into `bin/friend/archive/` (no duplicates), so reading after each session builds
the full history that no single export can carry. `scripts/test-friend-export.ps1` checks the
compact format and the size budget on the host.
