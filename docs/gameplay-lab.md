# Gameplay lab 01 — movement

Temporary geometry and UI for testing, not final level design or art.

Controls: A/D or arrows, Space/W/Up jump, R reset, Tab hide tuning.
Eight adjustable movement parameters: speed, acceleration, braking, jump strength, gravity, fall multiplier, coyote time and jump buffer.
Short/long jumps use jump release. Falling into a gap resets the player to spawn.
Three gap widths and ascending platforms provide repeatable traversal experiments. Defaults are provisional; judge them in play.
No combat, abilities, narrative, health or progression implemented yet. Keep the original pipeline check scene available for diagnostics.

## Iteration 02 — snappy controller

Provisional values: speed 365, acceleration 10000, braking 14000, jump speed 540, gravity 1900, fall multiplier 1.55. Reversal acceleration is 1.8 times ground acceleration; normal air control is 82 percent of ground control, with full reversal assistance. S/Down fast-falls while descending. Camera smoothing is faster. Existing tuning sliders remain available. No dash, double jump, or wall jump yet; test ordinary movement first.

## Iteration 03 — momentum

Run speed 540, acceleration 4200, ground braking 2800, jump speed 570, gravity 2100. Air coasting decelerates at 180 px/s² without direction input; turning actively brakes and accelerates. Horizontal velocity survives jumps and landings. A same-direction re-jump within 140 ms of landing above 70% run speed adds 65 px/s, up to 135% of run speed. Excess speed decays on ground after the chain window. Added long runway, speed/peak/chain telemetry and velocity-based camera look-ahead. Placeholder speed lines indicate motion. No dash, health or story changes.

## Iteration 04 — higher jumps and auto bunny hopping

Jump speed 760 (previously 570) with unchanged gravity. Holding jump automatically launches again on landing; tapping retains variable height. Directional landing chains gain 85 px/s up to 150% of run speed (810 px/s by default). No automatic airborne jump. Fast-fall remains available to shorten the hop cycle. T teleports to the extended flat runway for testing; R returns to original spawn. Speed, peak and chain counter remain visible. Values are provisional.

## Iteration 05 — manual timing-based bunny hops

Replaces auto-hop: holding jump does not cause a repeat. Every jump requires a new press; the ordinary one-use jump buffer still works. A landing hop grants the existing 85 px/s boost only if the fresh input occurred 50 ms before to 67 ms after landing (approximately 3–4 physics ticks each side at 60 Hz), same direction held and speed at least 70% of run speed. Early buffered normal jumps and late jumps grant no boost and reset the chain; excess ground speed decays faster outside the landing window. HUD reports timing or miss reason. Higher jump, fast-fall, camera, speed cap and runway are unchanged. This is a 2D adaptation, not an exact recreation of any FPS movement engine.

## Iteration 06 — vertical flow

Jump speed 1000 with unchanged gravity. Space jumps or wall-kicks; W/Up is now dedicated to climbing. Press toward a wall or stay neutral to slide; hold W/Up to climb briefly (380 ms of powered ascent, renewed by reaching the opposite wall or ground). Space on/near a wall kicks away with a strong upward launch, preserves incoming horizontal speed within the existing cap, and briefly protects the launch from opposing input. A new press is required for each kick. No automatic hopping. G teleports to a 230 px-wide, 1160+ px-tall wall shaft; T still opens the runway. The lab geometry and climb limits remain experimental; no health cost or narrative systems yet.

## Iteration 07 — contextual wall traversal

Jump speed 880 (between 760 and 1000), unchanged gravity. Restore Space/W/Up as the same jump action. No separate climb action. Airborne directional input into a wall automatically runs upward for the existing 380 ms budget, with upward speed scaled by incoming horizontal momentum (470–690 px/s). Neutral input does not initiate a climb, moving away disengages, and S/Down overrides climbing and sliding. Fresh jump inputs still wall-kick and preserve horizontal momentum; manual timed bunny hops remain unchanged. Ground movement alone does not initiate a climb. G/T/R/Tab diagnostics remain available.

## Iteration 08 — fixed-input momentum-scaled jumps

Base launch strength 800, with a linear bonus of up to 20% at the existing maximum chained horizontal speed (810 by default). A normal full-speed run launches at about 907, capped momentum at 960, and a stationary jump at 800. The speed sample is taken at takeoff, including a successful bunny-hop boost; wall kicks use their launch horizontal speed with the existing 0.96 multiplier. Removed hold-dependent launch strength and release-dependent jump cutting. A short press and a held press at the same takeoff speed now produce the same arc (absent wall interaction or fast-fall). Fresh presses and one-use jump buffer, manual timing, gravity, and contextual wall traversal are preserved. Added a live tuning slider for the bonus.

## Iteration 09 — lower jump arcs

Reduce base jump strength from 800 to 600 and maximum momentum bonus from 20% to 15%. At default gravity 2100, ideal continuous-physics apex heights are about 86 px stationary, 104 px at full run speed and 113 px at max chained speed. Fixed-input jumps remain in effect; no hold/release modulation. Wall kick uses the same momentum-scaled launch function and existing 0.96 factor. Contextual climb, horizontal physics and timing-based bunny hops are unchanged. Values remain provisional for playtesting.

## Iteration 10 — double jump

A fresh jump press in the air grants one extra jump per airtime, recharged on ground contact or reset. Wall kick and grounded/coyote jumps take precedence. The air jump sets vertical launch speed to 85% of the momentum-scaled normal jump, preserving horizontal velocity and existing chain state. No hold-repeat. A descending press with a predicted floor collision within the ordinary jump-buffer interval is reserved for a landing jump instead of consuming the extra jump; actual bunny-hop timing still uses the stricter existing window. Wall kicks do not recharge the air jump. HUD displays air jump availability. Base jump 600, speed bonus 15%, gravity and other movement unchanged.

## Iteration 11 — contextual duck and momentum slide

S/Down on ground crouches if nearly stationary; at 100 px/s or faster it starts a slide at actual current speed without a boost. Hold down to slide with 850 px/s² friction; opposing direction brakes harder. At low speed the slide ends in crouch, which supports slow crawling. Releasing down exits if standing clearance permits, otherwise the reduced collision shape remains active. Body height is halved from 36 to 18 px while feet stay fixed. Jumping from a slide preserves speed, provided overhead clearance permits standing. S in air still fast-falls, and held down can enter a slide on landing. HUD reports posture and traveled slide distance. A 24 px-high tunnel at x=6250 tests collision clearance. Normal jumps, wall traversal, and timed hops retain their existing values. Slide friction is adjustable in the lab.

## Iteration 12 — player-tuned movement baseline

Use the exact values selected in the playtest tuning panel as the new defaults: run speed 600, acceleration 5000, ground braking 6000, slide friction 850, base jump strength 600, jump momentum bonus 0.20, gravity 2100, fall multiplier 1.55, coyote time 0.10 s, jump buffer 0.12 s. The panel initializes from these exports, and Restore defaults returns to them. Existing mechanics, input scheme and other parameters are unchanged. Maximum chained speed now 900 px/s (existing 1.5 multiplier). Future tuning starts here.

## Iteration 13 — stronger vertical wall kicks

Keep all player-selected baseline settings unchanged. Wall jumps now use independent base vertical strength 950 (instead of 96% of the normal jump strength), with the same momentum scaling up to 20%. At default horizontal kick speeds 672–900 px/s, vertical launch strength is about 1092–1140 px/s. Ideal unobstructed apex gain is approximately 284–309 px versus 105–114 px previously. Horizontal kick speed, launch protection, automatic wall run, double jump and ground movement are unchanged. Added wall-jump tuning slider and scrollable tuning panel. Test alternate-wall traversal with G. Values are provisional pending playtest.

## Iteration 14 — summit ledges and corner vaults

The outward summit shelves of the shaft were solid overhangs, blocking vertical travel on the outer walls. Make just those two shelves one-way (pass from below, stand from above), keeping shaft walls and the slide tunnel solid. Add an automatic exposed-corner vault when airborne, moving toward a nearby wall and ascending/climbing, with no new button. Check a short upward sweep, a horizontal sweep and a valid landing surface before stepping around the corner; do not cross solid overhead geometry. The assist is bounded to 48 px of vertical correction and 24 px forward movement. Explicit jumps take priority. Existing movement defaults and wall kick strength remain unchanged.

## Iteration 15 — open wall shaft

Remove both protruding horizontal summit shelves entirely for now. Keep vertical walls, other test platforms, contextual corner vault assistance and all physics parameters unchanged.

## Iteration 16 — air strafing

A/D now drives a separate airborne steering model. Air acceleration 5200 px/s², opposite-direction braking 9000 px/s², neutral drag 60 px/s². Normal airborne acceleration caps at 110% of run speed (660 px/s with current defaults), while same-direction input retains preexisting higher bunny-hop or wall-kick speed up to the existing 900 px/s hard cap. Opposite input brakes before reversing; no instant velocity flip. Air strafing does not change vertical velocity, jump height at takeoff, or the air-jump charge. Existing wall-kick lock and contextual wall movement retain priority. Ground physics are unchanged. Air acceleration and turn strength are adjustable in the tuning panel. This is a side-view adaptation rather than mouse-driven 3D strafe acceleration.

## Iteration 17 — remove automatic ledge vault

Remove the exposed-corner vault introduced in iteration 14, including its position correction and momentum injection. Players must physically clear the top of walls using normal wall runs, wall jumps and air steering. The removed summit shelves stay removed. All other movement mechanics and tuning defaults remain unchanged.

## Iteration 18 — balanced wall traversal

Reduce base wall kick strength from 950 to 760 while keeping the existing momentum multiplier. At default minimum and maximum horizontal kick speeds, the vertical launch is about 851–912 px/s (ideal unobstructed apex gain 172–198 px). Minimum horizontal kick speed is 90% of normal run speed (540), rather than 112% (672); higher incoming momentum is preserved up to the existing 900 cap. Reduce automatic wall-run duration from 0.38 to 0.30 s, use base climbing speed 320 and a momentum-scaled maximum of 464 (actual default maximum 450 at 900 approach speed), and accelerate toward the climb speed instead of instantly setting vertical velocity. Already-rising jumps are not slowed by the climb assist. Add wall-climb speed tuning slider. All user-selected ground, jump, air-strafe, slide and bunny-hop defaults remain unchanged; no automatic ledge vault. Provisional values for playtesting.

## Iteration 19 — timed wall momentum

A separate wall-hop chain rewards fresh jump presses 50 ms before to 67 ms after contact on alternating walls, with at least 70% of normal running speed on approach. First timed kick may start a chain. Each successful wall hop adds 35 px/s versus 85 on ground, with a generated wall kick cap of 125% of run speed (750 vs ground 900). Misses and repeated same-side kicks reset the chain and cap launch at the normal 660 air-strafe speed; ground contact resets the wall chain. Vertical wall-kick strength remains 760 but momentum bonus is capped at 8% instead of 20%. Existing contextual climb scales with incoming speed and adds up to 30 px/s from the wall chain within the previous climb cap. Early wall-bound input is buffered instead of spending double jump when a wall collision is predicted. HUD shows separate wall chain and hop timing. All ground defaults unchanged. Timing and bonus values provisional.

## Iteration 20 — precision landings

Release A/D while descending near a real upward-facing landing surface to use 14000 px/s² contextual air braking instead of normal 60 air drag. The downward probe is 120 px and also checks the projected stopping point when the player is not directly above a surface. For 160 ms after landing near a narrow platform edge, neutral input also gets stronger ground braking. Holding a direction bypasses precision braking, preserving existing air steering and hop mechanics. Wall runs end naturally when side contact ends; no positional corrections, ledge snaps, extra buttons, or jump-strength changes. Fast-fall, slide and protected wall kick retain priority. Added Landing brake slider and AIR BRAKE diagnostic. Provisional settings for playtest.

## Iteration 21 — ground and air dash

E triggers a horizontal dash in held movement direction, or facing direction without input. Ground dash defaults 1200 px/s for 0.14 s, air dash 1100 px/s for 0.12 s; shared 0.35 s cooldown measured from activation. One air dash per airborne period, recharged on floor contact. Air dash pauses vertical velocity; gravity resumes afterward. Ground dash follows normal collision and gravity, including running off an edge. Fresh jump cancels active dash, and dash does not refill the double jump in midair. Solid walls terminate the dash, and exit speed is clamped to the existing momentum cap. Dash can interrupt a wall kick, but cannot stand through blocked overhead geometry. Add five tuning sliders, E controls label, dash HUD and placeholder afterimages. No health cost or invulnerability yet. Existing movement values preserved. Timing provisional.

## Iteration 22 — combat-oriented variable dash

E tap starts the existing normal dash (ground 0.14 s / air 0.12 s). Holding E continuously extends either by up to 0.10 s (ground 0.24 s / air 0.22 s total). Release after minimum ends the dash; release before minimum completes the minimum. A release is latched and holding cannot auto-repeat. Added independent hold-duration tuning. During the dash, opposite direction is buffered and the character faces that way on exit, even after releasing the direction; pressing forward again cancels the turn. Velocity is not reversed by the facing change. The existing jump cancel, wall collision stop, cooldown and single air charge remain. is_invulnerable() exposes the active dash state to future combat damage/hit-stun handling; the lab has no damage or enemies yet. Terrain remains solid. Blue body indicates invulnerability, gold mark indicates queued turn, HUD shows INVULN / TURN. Provisional timing; all previous movement tuning unchanged.

## Dash keybind update

Shift replaces E for all ground and air dash actions, including tap, hold, invulnerability and buffered exit turns. No dash physics changes.

## Iteration 23 — expanded mechanics playground

Expand the connected greybox from 7,800 to 26,400 px wide, with camera limits extending to y=-1900. Keep the original tests and shaft. Beyond them add progressive 180/280/380/460 px gaps, 100-to-35 px precision pillars, short/long low tunnels, 150/260/350 px wall pairs including a tall shaft, dash gaps and a mixed traversal course. No attached summit shelves or automatic vaults. Nine station shortcuts (1–9), a station selector, automatic checkpoint marking on walking past the spawn, and R/fall reset to selected checkpoint. Existing G/T shortcuts map to the same original stations. Preserve the controller and tuning exactly; only world layout, navigation, and camera bounds are edited. Course distances are deliberately varied and not all have been human-playtested.

## Iteration 24 — vertical playground

Extend world to 31,000 px wide and camera range from y=-2850 to y=2350 (5,200 px vertical span). Add a connected vertical district at x=26400: a 22-step zigzag ascent, a separate suspended 230 px wall-hop tower accessible beneath the walls, a summit skyway with aerial gaps, a second staircase connecting the high route and ground, and a deep underground basin with a central free-fall chute, staggered ledges and a return staircase. Three checkpoint shortcuts V (ascent), B (summit), N (underground) join existing 1–9. Original pits retain y=740 reset; new district allows deep traversal before y=2480 reset. Camera bounds and fall-limit location logic only; no movement-physics adjustments. Geometry is a greybox for testing, not final level design. Reachability is not yet human-verified.

## Iteration 25 — chained dash and stationary anticipation

Each fresh Shift activation begins a 0.10 s wind-up during which both velocity axes are zero and gravity/movement are suspended, then performs the existing tap/hold dash. Wind-up is vulnerable; only active travel provides the combat invulnerability flag. Releasing during anticipation preserves a minimum-length tap. A fresh press during anticipation or travel queues exactly one following dash, with its own wind-up and direction, and ends extension of the current dash. No automatic repeats on holding. Remove default cooldown (still tunable); unlimited ground dashes, three air charges per airborne period, restored on floor contact. Jump cancels active dash/wind-up and clears queue. Air charge spent when wind-up starts, even if cancelled. Existing turn buffer, dash speeds/durations, collision rules and normal movement parameters retained. Gold body shows wind-up, blue shows invulnerability; HUD includes air charges and + for queued dash. Provisional 0.10 s and three-charge defaults chosen for playtesting.

## Iteration 26 — separate tap and charged dash, timed chains

A standalone short Shift tap launches on release with no stationary wind-up (a same-button hold cannot be known on key-down). During the 67 ms classification window normal movement continues. Holding past threshold commits a long dash with 180 ms stationary, vulnerable wind-up. Long travel duration is 0.34 s ground / 0.32 s air, versus 0.14 / 0.12 s tap, at unchanged speeds. Once charged, release does not shorten it. Fresh presses within the last 80 ms of active travel or 100 ms after successful completion chain without wind-up; the next dash starts short immediately, and continuously holding past the threshold commits its longer travel duration without a pause. One queued follow-up; no auto-repeat. Jump cancellation and wall impact break the chain. Existing three air charges, zero default cooldown, exit facing, terrain collision and damage-state API remain. HUD displays combo count. Provisional windows and durations.

## Iteration 27 — responsive dash charge

Fix accidental full charged dashes from a very short 67 ms threshold: now 120 ms, ordinary movement continues until a release or hold recognition. A tap still starts on release (same-key classification); no stationary wind-up. Holding enters the existing 180 ms stationary charge. Release during charge fires a proportional dash between tap and maximum durations, with a visible charge meter; full charge auto-launches. Chained dashes start without wind-up, maintain the minimum tap duration, extend only while held, and stop on release once past the minimum rather than locking in a full long dash. Chain timing 100 ms early / 120 ms late; early input receives feedback. Existing speeds, max distances, three air charges, direction recovery, collision and combat invulnerability semantics retained. This is a tuning experiment, not yet human-playtested.

## Iteration 28 — controlled wall movement

A wall kick spends that wall side until a kick off the opposite side or floor contact; no repeated same-side kicks or fresh climb bursts. Air dash does not bypass the restriction. A stale held climb direction is ignored after kick until release/change/repress, while deliberate away input preserves the existing stronger momentum kick. Neutral or toward input uses a 360 px/s soft kick (timed hops can add a small boost), with wall-specific neutral braking 1100 px/s² after the existing 140 ms lock. Normal air steering and jump strengths remain unchanged. Reject horizontal probes that do not hit an actual side-facing normal. A blocked same-side jump while against the wall does not consume the double jump; ordinary airborne double jump remains available. Two tuning sliders added. Side-based eligibility deliberately requires alternating wall sides rather than distinguishing individual same-facing wall colliders; provisional playtest values.

## Iteration 29 — wall-course geometry rebalanced

Replace the original solid 1160/1310 px walls that blocked the runway approach with suspended tutorial walls, 150 px inner gap, 320/440 px summit heights above the floor, integral 160/180 px wide tops, approach stairs and a ground bypass. Move station 03 to the approach at x=6660; G/3 continue to work. Rebuild canyon as 150/190/220 px shafts with suspended entrances, wide tops, detached recovery islands and outside recovery/descent steps. Rework the tall mixed-course pair with 200 px gap and detached recovery islands; add an accessible bypass under both. Narrow express tower to 180 px, widen its tops, add detached recovery islands and increase ground entrance clearance. No projecting ledges, auto vaults or controller changes. Check geometry against existing wall-kick velocity, 20 px player width and 140 ms launch lock; routes still require interactive playtesting.

## Iteration 30 — platform-fighter-inspired movement

Reference: Brawlhalla movement wiki, especially dash jumping and fast-fall sequences. Adapt rather than replicate: keep 600 run speed, base jump strength, gravity, ground acceleration/braking, existing momentum hop cap, three air dash charges, stationary charge, exit turn and same-side wall restriction. Raise air acceleration 5200→7200, air reversal 9000→12000, ordinary neutral air braking 60→650 (dash jumps preserve low drag, wall kicks retain their separate brake). Ground Shift + jump during pending/active dash or successful exit window converts to a lower 0.78 launch-strength dash jump at up to existing 900 px/s momentum cap, ending dash invulnerability. S can fast-fall immediately during a dash jump; ordinary jumps only fast-fall after apex. Fast-fall entry speed 760; landing prediction uses the same entry speed. Buffer a valid opposite-wall jump during short kick lock to prevent accidental consumption of the double jump. Three new tuning sliders and runway practice labels. These are original tuning choices, not Brawlhalla engine values. No combat or recovery attacks yet; playtest required.

## Iteration 31 — directional dash intent

Read left/right dash intent directly from input before wall-kick movement suppression. A pending Shift tap tracks the latest nonzero direction through release, preserving it if A/D is released; queued follow-up taps likewise latch intent until release. A newly pressed direction wins if both movement keys overlap. No-input fallback is facing (or buffered turn for a queued follow-up). Direction remains fixed once dash starts; a subsequent opposite input still buffers exit facing. Dash launch clears the old wall steering lock as before and does not refill spent wall sides or air charges. Horizontal dash only; no changes to movement tuning, dash distance, timing, charge count, invulnerability, or terrain collisions.

## Iteration 32 — stylized wall-kick hangtime

After a wall kick, blend gravity smoothly across a ±120 px/s vertical apex band toward 0.40× base gravity. Descending wall-kick gravity is 60% of normal fall gravity, with a 1000 px/s terminal fall cap. The ascent outside the apex band and the horizontal launch are unchanged. Active wall contact uses ordinary gravity/climb/slide rules. Ground contact, dash, double jump and explicit fast-fall end the special arc; the fast-fall entry speed and gravity remain unchanged. Landing buffer prediction uses the active gravity scale. Two live sliders allow refinement. Provisional arcade-style exaggeration, not yet human-playtested.

## Iteration 33 — wall hugging and time-based fatigue

Replace the hard same-side kick lockout with recovery hops. Fresh/alternating wall kicks keep the previous full strength, apex and hangtime; held direction is available again after the existing full-kick lock. Same-side repeated kicks have a short 75 ms lock and 230 px/s base lateral push. Their upward impulse is capped by remaining headroom and 220 px/s times remaining grip. The first recovery hop establishes a ceiling 12 px above that hop; that ceiling drifts downward 30 px/s, and upward velocity is limited rather than position snapped. Recovery hops do not use the exaggerated wall arc, refresh air abilities, or restore the wall climb burst. Grip depletes over 1.8 s from the first full kick; wall hugging descends at 65 px/s initially, ramping toward 260 px/s on the spent side. Alternate-side full kick or landing resets grip, not leaving the wall/dashing. Once grip reaches zero, same-side hops still push sideways without upward impulse. HUD grip percentage, contact meter and three tuning sliders. This is an original adaptation inspired by platform-fighter wall recovery, not an exact recreation. No level changes. Human playtesting required.

## Iteration 34 — tighter wall routes

Narrow the tutorial and canyon beginner gap from 150 to 110 px, canyon rhythm 190 to 130, challenge 220 to 150, mixed 200 to 140, express 180 to 120. Extend right-hand walls inward so outside faces, summits, approach routes and ground bypass remain intact. Recenter and narrow detached recovery islands to 40 px so side passages retain at least 40 px clearance (20 px player width). Nominal neutral full kick travel is roughly 100 px before stopping, assuming no obstacles or precision braking; beginner center travel is 90 px. Wider gaps reward deliberate away input. No controller changes. Geometry calculations are not a substitute for interactive playtesting.

## Iteration 35 — softer wall fatigue

Increase fatigue duration from 1.8 to 3.5 s, with 0.65 s of full grip at the default duration (scaled for short slider settings) and quadratic ease-in thereafter. Reduce initial wall-hug descent from 65 to 45 px/s and exhausted descent cap from 260 to 175 px/s. Existing recovery-hop ceiling still drifts downward at 30 px/s, and repeated wall hops cannot replenish grip. Alternating full kicks or ground contact reset fatigue as before. No change to wall gap geometry, kick strength, dash, or other physics. Values are provisional playtest defaults.

## Iteration 36 — action camera

Camera-only presentation pass. Nonlinear horizontal velocity lead up to 220 px (250 during dash), vertical lead follows rise and fall, with reduced lead at wall contact. Dynamic zoom out at speed (approximately 0.90 at high run momentum, 0.835 during peak dash burst), zoom in to 1.045–1.06 during charge, smooth asymmetric response/recovery. Small deterministic dash recoil and landing impact, not random shake. Physics-tick camera update, smoothing speed 16, world limits preserved; offset/zoom/follow state reset on checkpoint travel or respawn. Intensity slider 0–1.5, 0 disables added lead/zoom/impulses (standard camera smoothing remains). No controller or world geometry changes. Motion comfort and framing require browser playtesting; numbers are provisional.

### Action camera tuning

Playtest-selected default: camera intensity 0.50. All camera response curves and movement parameters remain unchanged.

## Iteration 37 — optional eight-layer parallax background

Add a screen-space parallax renderer behind the greybox. It reads the actual camera center and zoom, draws eight named PNGs from `res://parallax_background/`, repeats non-sky layers horizontally, uses overscan and clamped vertical motion, nearest filtering and a subdued contrast overlay. If any image is missing, the original grid remains. All collision geometry, movement and camera intensity 0.5 are unchanged. The assets are not in GitHub at implementation time; upload the eight originals (not preview.png) at the exact repository-root folder path. Image canvas alignment, seams and visual framing require verification with the actual assets. The export preset includes all resources.

## Iteration 38 — independent dashes with recovery

Remove chain activation, chain extension and combo counter. Each dash ends into a 150 ms recovery measured from completion, wall collision or cancellation (minimum configurable 50 ms). Recovery allows normal movement, gravity and vulnerability; no dash can start during it. One fresh press in the last 80 ms of recovery may buffer a tap or hold until ready; presses during active travel or earlier recovery are ignored. Holding Shift cannot repeat. Standalone tap/hold classification, charged wind-up, directional intent, exit turning, 3 air charges and dash-jump exit window remain; the latter only permits a jump, not a dash, and a dash jump also incurs recovery. No level, background or camera changes. Provisional timing, gameplay verification required.

## Iteration 39 — subtle parallax

Reduce horizontal layer depths to 0/0.025/0.05/0.08/0.12/0.17/0.23/0.30; reduce vertical sensitivity from 0.12 to 0.08 and camera zoom coupling from 0.35 to 0.15. Compute repeating horizontal phase independently of camera zoom using the base tile width, then scale around the screen center to prevent absolute world position from magnifying camera zoom changes. Camera intensity remains 0.5. No movement, collision, dash or asset changes. Visual tuning is provisional; browser playtesting required.
