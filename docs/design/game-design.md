# Seeker of Stars — Game Design Document

*Living document. Last updated: November 30, 2026 (brainstorm session 2).*

## Premise

A 2D pixel-art action survival RPG built in Godot. Troy and Allie, two teenagers, are trapped aboard a derelict peacekeeping vessel after an alien attack. The ship is being pulled into a nearby star. Their goal is to restore the ship, keep each other alive, and get home.

## Rating and tone

- **Mature.** Gore and violence are intended. It's a horror-survival story with a heart: think *Dead Space* meets *The Last of Us*.
- Persistent blood decals and corpses (stored in section state), gore-heavy death animations for aliens and humans, stylized pixel gore.
- Optional gore toggle in settings (helps with streamers and storefronts).
- The protagonists start as minors. Their relationship stays age-appropriate; anything intimate stays off-screen and only after both are 18.

---

## Characters

### Troy (17 at start)
- From the **engineering deck**. His parents were power core engineers.
- **Strengths:** power grid routing, reactor and mechanical repairs, knows the engineering maintenance shafts and crawlways, heavier tools and heavier melee.
- **Arc:** rebuilding the thing that killed his parents. Every reactor repair is grief work.

### Allie (16 at start)
- From the **command deck**. Her parents were biochemistry professionals.
- **Strengths:** grow bay and food production, medicine and treating injuries, chemistry as a weapon (acids, toxins, flash compounds), alien biology research, command-deck biometric clearance, hacking, first contact with the Ship AI.
- **Arc:** losing her parents slowly, but getting the goodbye Troy never had.

### Dynamic
- Class friction at the start: engineering vs. command. Troy sees command kids as soft; Allie sees engineering kids as reckless. Both are partly right.
- Troy keeps the **ship** alive; Allie keeps **them** alive. Neither can finish alone.
- Over roughly two years, they grow from kids into adults: a coming-of-age story built into the clock.

### The parents (truth, revealed over time)
- **Troy's parents:** dead. Killed instantly in the power core explosion that disabled the ship. No goodbye. The game should make Troy walk through the place they died.
- **Allie's parents:** captured by the aliens and taken to the nest. They don't survive, but they get a final conversation with Allie at the end. That conversation should give her something that changes the rest of the game (research findings, why they were taken, an alien weakness).
- Most of the ship's population is dead.

---

## The ship's mission

- The ship is the ***Seekin Soru***. (The game is *Seeker of Stars*; the ship has its own name.)
- A **peacekeeping / first-contact mission**: the ship was on its way to establish relations with a friendly alien species on their home planet.
- On the way, it was ambushed by a hostile alien species. A peace mission ending in a massacre is the central irony of the story.
- That gives the game **two alien species:**
  - **The attackers:** hostile, some stranded aboard.
  - **The friendly species:** the planet the crew was heading for. They're a possible rescue later in the game.

## The aliens' goal

- The stranded attackers want to **get home**. They intend to use the ship's comms to signal their own ship to come back for them.
- They **took Allie's parents because of their command access**: the bridge and the command systems they need to send that signal.
- Once her parents are gone, **Allie becomes their next key to the bridge.** She's a target, not just a survivor.

## The war (why a peace mission was attacked)

- The two alien species are **at war with each other**. The humans didn't know: as a first contact, they never understood why the friendly species wanted an alliance so badly.
- The hostile species attacked the *Seekin Soru* to **stop the treaty**, because an alliance between the humans and their enemy would leave them much worse off.
- **Hidden truth:** the "friendly" species is really **using the humans** to recruit an ally for their war. The main story never confirms this. If the kids are rescued or make it home, it doesn't matter to their story.
- *Proposed:* scatter a few hints (crew logs, recovered Ship AI fragments) for players who dig, and keep it as a possible sequel hook.

## The comms dilemma (major story choice)

A scarce part (or set of parts) can go one of two ways:

- **Repair the comms tower:** gain communication, ship information, and the ability to signal the friendly planet or home. But the signal could also bring the enemy ship back.
- **Disable the comms tower:** stop the aliens from ever calling for help. But lose vital ship information and the chance to call for rescue.

Sending a signal **starts a race**: whichever ship arrives first, friendly or hostile, shapes the ending.
- *Proposed:* a restored Ship AI can encrypt the signal, making it harder for the enemy to trace, so investing in the AI improves the odds.

## Endings

- **Multiple endings, kept within scope:** one main story path, a few big choices (like comms) that change the world along the way, and divergence concentrated in the final act.
- **3–4 endings, each an epilogue** rather than a separate storyline, so most dialogue is shared.
- Whether the kids are rescued, make it home, or die depends on how the player performs and chooses (comms decision, ship repairs, the star clock, the signal race).

## Story structure and pacing

- The story moves forward on **milestones, not dates**: acts are gated by what the player has done, so the variable clock doesn't break the story.
- 730 in-game days doesn't mean 730 play sessions. Multi-day projects and time skips compress quiet stretches; a typical player might actively play around 200 days.
- Calendar-based content (birthdays, the attack's anniversary, random events) fills the time between major beats.

## Saving

- **Stardew-style saves** at the start of each new day.
- **Three rotating daily slots** (the last three mornings), so a player can back up from a bad decision without undoing the whole game.
- **Optional Ironman mode:** a single save with no going back, for players who want every choice to stick.

---

## Story: opening sequence

**How they survived:** when the attack began, the ship went into lockdown, sealing the kids in their habitation rooms. The core rupture sent a shockwave through the ship that knocked them unconscious.

1. **Troy prologue (playable).** Troy tries to get back to engineering to find his parents.
   - The way into engineering is blocked: flames, or a door damaged beyond repair. Lesson: the ship fights you. (Payoff later: when he finally gets through, he finds where his parents died.)
   - Forced to take another route, he hears shouting in an alien language, coming his way. Lesson: sneak.
   - The player succeeds at sneaking a couple of times first.
   - **The capture is scripted:** a dead end, or an alien dropping out of a vent just as he thinks he's safe. It should feel like the ship turning on him, not like the player failed. He's knocked out and dragged away.
2. **Allie wakes up.** Bruise on her head, locked in her quarters. The ship is in very bad shape. Hacking tutorial: she has to remember console commands her mom and dad talked about, so the player learns the commands as she remembers them.
3. **The console.** Allie reaches a ship console and spots the aliens dragging an unknown boy. She recognizes the location.
4. **The blast door.** She forces a blast door shut, **crushing the alien** dragging Troy. This costs a significant amount of power, so the game starts in a power deficit.
5. **The consequence.** The sealed door also locks both kids out of most of the ship. That gives a safe starting zone and the first major goal: reopening the ship, knowing every door you open lets the aliens back in.

The game's two halves are introduced through the two characters: muscle (Troy) and brains (Allie).

---

## Core systems

### Star clock
- Day-based. About **730 days** to impact at the start (target range 700–912).
- The number moves: thruster burns and stabilizer repairs buy days; hull damage and failed burns cost days.

### Day and hour scheduler
- **Morning briefing:** ship status, countdown, the kids' condition, overnight events.
- **Hour budget:** about 14–16 waking hours per kid. Tasks cost hours (scavenging, repairs, crafting, puzzles).
- **Multi-day projects:** e.g. "Rebuild coolant pump: 6 days × 4 hrs." Random events can interrupt them.
- **Night phase:** sleep, recovery, event rolls.
- While exploring, time passes in real time (about 1 real second = 1 game minute) and pauses in menus.

### Events and blackouts
- Small, medium and catastrophic random events.
- **Blackouts:** injuries or events can knock a kid out for days or weeks. The world keeps going: vitals drop, the clock advances, systems degrade, aliens spread. If only one kid is down, the player controls the other one solo.

### Two-character control
- **No free swapping and no companion following.** The kid you're not playing stays where they are, or is busy with an assigned task off-screen.
- **Split objectives:** the kids separate to reach different places (e.g. Troy into the walls to fix wiring or pipes, Allie to a console to push the command that uses his fix). You play each path in turn, and the story continues once both are in position.
- **Story beats force swaps** when the plot puts one kid in the spotlight.
- **Daily focus choice:** each morning the player picks which kid to play that day; the other handles an assigned task off-screen (grow bay, repairs, crafting). Players can lean toward the kid they prefer.
- Some puzzles need both kids, solved through split objectives.

### Combat (real-time, top-down, Zelda-like)
- Desperate, not heroic. These are kids.
- One kid fights at a time; no mid-fight swapping.
- Improvised weapons: wrench, plasma cutter, arc welder, flare gun, Allie's chemical compounds.
- Environmental kills: venting rooms, electrifying floor plates, slamming blast doors (each costs power).
- A stamina bar for dodging and heavy swings.
- Fights cost supplies, so avoiding a fight, stealth and venting are real options.

### Aliens (ecology)
- They attacked the ship, which is why it's derelict. Some were left stranded aboard.
- They have their own goals: survive, nest, maybe take the ship.
- **Darkness is their territory:** they nest in unpowered sections. Powering a deck drives them out or exposes them. Power routing is also a combat decision.
- **The population grows over time.** A nest you ignore early becomes a breeding colony later.

### Ship AI (ally)
A damaged AI rebuilt in tiers. Each tier costs ongoing power plus rare components that compete with every other need.

1. **Barely awake:** text terminal, basic status.
2. **Deck mapping:** layouts of powered sections, finds hidden rooms.
3. **Sensor net:** tracks alien movement and nest growth.
4. **Prediction:** warns about failures and events in advance.
5. **Navigation:** calculates thruster burns that buy days on the star clock.

Its damaged memory holds the attack logs. Restoring it reveals the story, including where the aliens took Allie's parents.

### Resources and scarcity
| Resource | How it works |
|---|---|
| **Power** | Ongoing capacity routed between systems, not stockpiled |
| **Scrap** | Common; crafting and basic repairs |
| **Rare components** | Few, finite, wanted by everything; the hard decisions |
| **Food / water** | Daily drain, offset by the grow bay |
| **Medical** | Scarce; heal now or save for worse |

**Design rule:** there's never enough to fix everything. Every playthrough ends with sections the player abandoned.

### Power grid
- Subsystems: life support, lighting, doors, lifts, fabricator, grow bay, sensors, comms, Ship AI, engines/thrusters.
- Limited capacity. Routing is a puzzle with consequences (powering one thing darkens another, and darkness invites aliens).

### Vitals
- Per kid: oxygen, temperature, food, water, fatigue, lasting injuries.
- Environmental hazards: hull breaches/vacuum, fires, radiation, zero-G sections, rising heat on the star-facing side.

### Food production
- Ration packs won't last two years. A hydroponics/grow bay is needed: seeds, water reclamation, light (power), real-time grow cycles.

### Crafting and salvage
- Scrap and components feed workbench recipes: repair parts, tools that open new areas, weapons, medicine (Allie).

### Morale (proposed)
- Clues, small wins and moments together raise it; finding the dead, empty quarters and hard stretches lower it.
- Low morale reduces stamina and working hours and can cause arguments between the kids.

### Progression and aging
- Skills, unlocks and learned schematics. The kids go from clumsy to competent.
- They age visibly over two years: sprite updates at milestones, with birthdays tied to story beats.

### Hacking (console commands)
- Allie hacks by **typing commands into a console**.
- Commands are a **vocabulary she builds up**: she starts with a few remembered from her parents, then learns more from manuals, crew notes and the Ship AI.
- **Controller support:** a quick command picker as an alternative to typing.

### Puzzles
- Circuit/power routing, pressure and airlock sequencing, terminal hacking, two-person puzzles.

### Narrative delivery
- Crew logs, personal effects, empty bunks, last messages. The environment carries the grief.
- Troy's father's repair notes and Allie's mother's research data are scattered through the ship as both story and tools.
- Dialogue between the kids reflects their relationship and morale.

---

## The ship

- **6–8 decks** stacked vertically, connected by lifts (need power), ladders and shafts.
- Each deck has its own identity: habitation, command/bridge, labs, hydroponics, engineering, reactor core, cargo, alien-held sections.
- **Kid-only crawlspaces:** their size is an advantage (shortcuts, flanking, hidden areas).
- **Hidden things:** sealed vaults, crew stashes, personal logs, vents, areas reachable only by EVA on the hull.
- **Fog-of-war map:** unexplored areas stay dark until visited or revealed by the AI's deck mapping.
- **Metroidvania gating:** the opening blast door locks the kids into a starting zone; opening the ship back up is the first major goal.

---

## Technical architecture (Godot)

- **`GameState` autoload:** star clock, day/hour, power grid, vitals, resources, world flags.
- **Event bus:** signal-based communication between systems.
- **Data-driven content:** items, recipes, subsystems, events and AI tiers as custom `Resource`s.
- **Section scenes:** each ship section is its own scene, loaded and unloaded as needed.
- **Persistent section state:** doors, loot taken, damage, corpses/decals and alien population stored per section, so a section remembers what happened even months later.
- **Save/load from day one:** essential with a persistent clock and world. To do: switch SaveManager from a single autosave slot to three rotating morning slots plus an Ironman option.

---

## Systems list

Star Clock · Day/Hour Scheduler · Events & Blackouts · Two-Character Control · Companion AI · Power Grid · Vitals · Food Production · Crafting & Salvage · Inventory · Ship Map & Sections · Puzzles · Alien Ecology AI · Combat (+ gore) · Ship AI Tiers · Morale · Progression & Aging · Dialogue & Story · Save/Load

## Open questions

- Names: the friendly species and their planet, the hostile species.
- Where is "home," and how far is it?
- The 3–4 endings: what exactly is each one?
- Can the kids ever talk to the stranded aliens, or are they purely hostile? (Earlier idea: one non-hostile outcast.)
