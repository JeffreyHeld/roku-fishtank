# Fish species onboarding

This guide is the repository's working procedure for adding a fish species to Reef Tank. It describes the current data and artwork pipeline as implemented in this checkout. The fish renderer supports a body, independently swinging tail and pectoral fin, optional extra swinging layers, a turn transition between pre-mirrored poses, generic movement/pitch, and optional night light-organ treatment. It does not provide a general skeletal rig, arbitrary fin animation, eye/mouth animation, or a separate configurable behavior brain for every species.

## 1. Research the species

Create a short, cited species profile before selecting art or behavior. Use reliable species accounts, field guides, aquarium references, and photographs/illustrations of adult fish. Record URLs, access date, and disagreements between sources in <code>assets/source/species/&lt;species&gt;/PROVENANCE.md</code>; do not treat generated artwork as biological evidence. Label uncertain facts.

| Field | What to establish |
|---|---|
| Names | Common name(s), scientific name and spelling |
| Habitat | Reef/open-water association, microhabitat, depth range, geography |
| Look | Distinctive markings, colors, gradients, translucency, eye and scale details |
| Shape | Body depth/length, head profile, peduncle, juvenile/adult differences |
| Fins | Dorsal/anal/pectoral/pelvic/caudal shapes, streamers, spines and natural motion |
| Adult size | Source measurement and whether total or standard length |
| Relative tank size | Intended on-screen body length against other inhabitants |
| Movement | Cruise pace, acceleration, turns, hovering, darting, open-water or substrate pattern |
| Position | Typical depth and use of reef, coral, rocks, caves or sand |
| Social behavior | Solitary/pair/school, school cohesion, territoriality, aggression |
| Feeding | Grazing, picking, plankton feeding, ambush, or other visible feeding behavior |
| Activity | Day/night/crepuscular and resting behavior |
| Interactions | Typical use of coral, rocks, caves, anemones, conspecifics and other fish |

Translate reported adult size into a visual scale, not a claim that the 1920×1080 scene is a real aquarium volume. Existing lane scales are 0.6 (back), 0.8 (middle), and 1.0 (front); authored rig display lengths are at 1080p. Compare candidate length and silhouette to existing rig check images.

### Existing behavior choices

<code>config/behavior.json</code> maps a species ID to one behavior kind: <code>cruise</code>, <code>grazer</code>, <code>cave</code>, <code>bottom</code>, or <code>hover</code>. Tank hosting can give clownfish an anemone behavior through <code>config/extras.json</code>. <code>config/school.json</code> is specifically used for the green chromis school; <code>config/night_school.json</code> supports the flashlight-fish night school.

| Kind/reference | Suitable traits | Current implementation |
|---|---|---|
| <code>cruise</code> / ocellaris clownfish | Relaxed general swimming | Generic FishBrain wandering; optional anemone hosting in tank |
| <code>grazer</code> / yellow tang, royal blue tang, emperor angelfish, Moorish idol | Cruise, approach rock point, peck, pause | Grazer state machine and tank rock points |
| <code>cave</code> / royal gramma | Hover at cave mouth, retreat tail-first, hide, emerge | Cave state machine and cave mouth/den/out points |
| <code>bottom</code> / mandarin dragonet | Pause and short hops within sand/rock band | Bottom state machine |
| <code>hover</code> / lionfish | Slow drift then hang, no dart | Hover state machine with per-mode motion blocks |
| School / green chromis | Group cohesion, separation, leader following | <code>School</code> boids; requires tuning |
| Night school / flashlight fish | School fades in at night | Night school config and <code>nightOnly</code> organ |

The worked example uses green chromis. A field guide reports shallow lagoon reef habitat and maximum size around 8 cm; other sources report values up to about 10 cm and deeper ranges. Capture the chosen source and uncertainty for every new species. [Maldives fish field guide](https://www.mrc.gov.mv/assets/Uploads/fishes-of-the-maldives.pdf), [FishBase field guide](https://www.fishbase.se/FieldGuide/FieldGuideSummary.php?c_code=458&genusname=Chromis&speciesname=viridis).

## 2. Artwork creation and processing

### Locations and naming

- Original full-fish cutout: <code>assets/source/species/&lt;species&gt;/&lt;species&gt;_a1.png</code> (or <code>_a2.png</code> for a later selected take).
- Prompts and provenance: <code>prompts.txt</code>/<code>prompt.txt</code>, <code>PROVENANCE.md</code>; generation job JSON under <code>jobs/</code> when available.
- Authored rig measurements/source pointer: <code>config/species/&lt;species&gt;.json</code>.
- Generated renderer data: <code>config/species/&lt;species&gt;.rig.json</code> (generated; do not hand-edit).
- Generated runtime pieces: <code>images/fish/&lt;species&gt;_{body,tail,fin}.png</code>, mirrored versions, optional extra layers, and <code>docs/art/rig-check-&lt;species&gt;.png</code>.
- <code>images/</code> is packaged. <code>assets/source/</code> and <code>docs/</code> are not included by <code>bsconfig.json</code>.

### Prepare original artwork

Generate a single, isolated, right-facing side-profile cutout. Keep the complete caudal fin and narrow stalk visible; place the pectoral fin on the near side so it can be isolated. Use transparent RGBA, no floor, water, shadow, frame, text or checkerboard. Keep the fish horizontal and centered with margins. Match the approved painterly natural-history style board and soft overhead light. Typical inputs are 2048×1360 RGBA; exceptions include 2336×1744 lionfish and 768×512 flashlight fish. There is no hard-coded input dimension; rig coordinates must match the actual untrimmed source. Higher resolution helps clean cuts.

Reusable prompt template:

~~~text
A single adult [common name] ([scientific name]), exact right-facing side profile, entire fish visible including [tail shape], horizontal swimming pose, [body proportions and head profile], [distinctive fin anatomy and attachment points], accurate [color pattern/markings], [scale/tissue texture]. Anatomically plausible adult [sex/age if relevant]. Isolated cutout on a fully transparent background, no water, reef, shadow, bubbles, props, text, logo, watermark, crop, or extra fins. Detailed painterly natural-history digital illustration, realistic anatomy and coloration, soft overhead aquarium lighting, natural saturation, matching the approved Reef Tank art's brushwork and lighting only. [State how any reference image may be used; prohibit copying its species-specific shape, markings, or colors.]
~~~

Save actual prompt, provider/model/version, generation settings, seed if provided, date, selected take and manual edits. If the model does not expose a seed, state that. Keep original source unmodified and use a separate cleaned/keyed file only if needed.

### Automated versus manual work

Run <code>uv run tools/art/rig.py</code> or <code>make art</code>. The pipeline automatically trims alpha bounds, clears source alpha haze, splits tail/body with feathered overlap, extracts the pectoral polygon and fills its underlay, scales all layers to configured display length, uses premultiplied Lanczos resizing, tightly crops, bleeds edge color into transparent pixels, writes PNGs/rig JSON/rig-check image, and generates mirrored images. It checks mirrored rest-pose equivalence. Output is deterministic for fixed inputs/toolchain.

Human judgment remains necessary: select source art; remove backgrounds/artifacts; inspect stray alpha; measure tail cut, polygon(s), pivots, underlays and optional band; choose display length/swing; inspect seam/fill quality; accept final look. It does not automatically segment arbitrary fins or infer joints. <code>make art</code> processes all top-level species config JSON files; there is no single-species CLI switch.

The config coordinates below refer to untrimmed source pixels:

~~~json
{
  "species": "new_species",
  "source": "assets/source/species/new_species/new_species_a1.png",
  "facing": "right",
  "display_length_px": 120,
  "tail": { "cut_x_px": 550, "feather_px": 20, "overlap_px": 48, "swing_deg": 18 },
  "fin": {
    "polygon": [[1300, 600], [1380, 620], [1440, 700], [1420, 780], [1320, 760]],
    "pivot": [1400, 700], "feather_px": 6, "swing_deg": 15
  },
  "_notes": "Document source dimensions, anatomy evidence, cut, polygon, and pivot decisions."
}
~~~

This example's coordinates are illustrative; measure the actual art. Tail overlap must be at least tail feather. Put <code>cut_x_px</code> at the narrow peduncle. Fin polygon traces the near pectoral fin; pivot is the body attachment.

Optional implemented fields: <code>tail.cut_x_frac</code> instead of <code>cut_x_px</code>; <code>pivot_y_px</code>; <code>band_y_px: [top,bottom]</code> and <code>band_feather_px</code> when only bounded tail pixels swing (Moorish idol streamer); <code>fin.fill_axis: "vertical"</code> for vertical color bands; <code>underlay_polygon</code> when a broad fin should reveal reconstructed flank only in a selected area; <code>fill_seed_min_value</code>; and <code>extra_fins</code> entries with <code>name</code>, <code>polygon</code>, <code>pivot</code>, <code>swing_deg</code>, optional feather/underlay/fill and <code>z_after</code>. Lionfish <code>spines</code> is the extra-layer example. Extra layers swing in phase with the pectoral fin; they do not have independent cadence. For optional night organ configuration, follow <code>config/species/flashlight_fish.json</code> exactly; <code>components/Fish/Fish.brs</code> and <code>components/lib/glow.brs</code> consume its <code>night</code> fields.

Run <code>make art</code>, inspect rig-check on a contrasting background, then review all base and mirrored pieces for alpha fringes. Fish sprites are not processed by <code>tools/art/store_art.py</code>; that script targets authored lossless runtime masters for certification texture encoding, not fish rigs. Preserve full-quality source files and never copy compressed runtime output back to the source. Review ZIP size and device performance after adding art.

## 3. Rig and animation model

<code>components/Fish/Fish.xml</code> defines the fixed SceneGraph structure; <code>components/Fish/Fish.brs</code> loads species and generated rig data. A rig has body, independently animated tail and near-side pectoral fin. The renderer loads source-facing and pre-mirrored sets, switches/crossfades around the turn midpoint, and uses <code>rig.mirror_center</code> as scale/turn anchor. Roku OS 15 compatibility requires mirrored textures; negative-scale mirroring is unsupported.

<code>z_order</code> and optional <code>draw_order</code> define rig part order. Default parts are body, tail, fin; lionfish places <code>spines</code> above body, then tail and fin. Offsets and pivots are body Poster local coordinates at display size. Tail motion rotates a little and foreshortens in depth at swing extremes. Tail cadence is retimed from path velocity; fin cadence is speed-driven. Both pause/resume preserving phase. Turns narrow the body head-on, pitch/lift it, crossfade to the mirrored set and lag the tail. FishBrain supplies generic nose pitch from path speed. There is no articulated spine/body undulation.

Anatomy determines swing and display size. Short/deep bodies (clownfish, royal gramma) need restrained swing; streamlined cruisers (tangs, Moorish idol) can show more propulsion; green chromis is a small schooling fish; broad fans/spines (lionfish) need low angles and careful underlays. Hoverers read through low travel speed, not an unsupported fin-flutter control.

Rig <code>swing_deg</code> is the input amplitude, but the visible tail rotation uses 30% of that angle; tail foreshortening depth is 0.5 (the tail narrows to half-width at its swing extremes). Frequency is runtime-driven: fin period is <code>60 / max(swimSpeed, 1)</code> seconds, clamped to 0.35–8 seconds; tail frequency is <code>0.12 + max(tailSpeed, 0) / 140</code> Hz, capped at 2.1 Hz (period is its reciprocal). Negative tail speed falls back to swim speed. See <code>components/lib/fishbeat.brs</code>. There is no per-species frequency or turn duration field; turn timing is fixed/jittered in <code>Fish.brs</code> (~0.75–0.95 s). Fish scale is set by <code>display_length_px</code>, lane scale and optional scene tint, not a species scale setting.

## 4. Behavior configuration and runtime

Relevant files: <code>config/brain.json</code> (steering), <code>config/behavior.json</code> (species/kind state machine), <code>config/school.json</code> (chromis school), <code>config/night_school.json</code> (night school), <code>config/scene.json</code> (lanes, obstacles, behavior locations, population). Algorithms are in <code>components/lib/brain.brs</code>, <code>steer.brs</code>, <code>school.brs</code>, <code>weave.brs</code>; SceneGraph actors in <code>components/FishBrain/</code>, <code>components/School/</code>, and tank construction in <code>components/ReefTank/ReefTank.brs</code>.

Positions, lengths, radii, speeds and accelerations are scene design pixels (scene 1920×1080); speeds px/s, acceleration px/s², durations seconds, angles degrees, <code>alignRate</code> s⁻¹. Geometry fields are positions in design space. Unknown/missing kind falls back to ordinary cruise. No species min/max population field or settings control exists.

### Generic FishBrain (<code>config/brain.json</code>)

Tank population supplies URI references and overrides lane/obstacles; <code>brain.json</code> retains steering defaults. BrainDemoScene uses its own <code>species</code>, <code>count</code>, lane and ellipses.

| Key | Default | Effect |
|---|---:|---|
| <code>tick</code> | 0.125 | Fixed logic step, seconds |
| <code>segMinSec</code>, <code>segMaxSec</code> | 1.25, 2.75 | Path segment duration; main control of heading-choice cadence, seconds |
| <code>minSpeed</code>, <code>maxSpeed</code> | 35, 110 | Cruise range, px/s |
| <code>wanderJitter</code>, <code>wanderAccel</code> | 1.5, 65 | Random steering noise and acceleration |
| <code>avoidMargin</code>, <code>avoidAccel</code> | 0.5, 240 | Ellipse padding factor and avoidance acceleration |
| <code>laneBand</code>, <code>laneAccel</code> | 80, 320 | Boundary band and correction acceleration |
| <code>dartChance</code>, <code>dartSpeed</code>, <code>dartTurn</code>, <code>dartSteps</code>, <code>dartEase</code> | 0.004, 269, 1.2, 4, <code>outCubic</code> | Per-tick chance, px/s burst, turn factor, path steps, easing string |
| <code>pitch.maxDeg</code>, <code>cruiseDeg</code>, <code>speedLo</code>, <code>speedHi</code>, <code>follow</code> | 28, 4, 120, 300, 0.55 | Nose pitch ramps by speed; speed values px/s; follow response |
| <code>facingDeadband</code>, <code>wanderPull</code>, <code>speedBucket</code> | 6, 0.9, 15 | Direction deadband px/s, wander pull, speed bucket px/s |
| <code>spawnMargin</code> | 0.3 | Fractional spawn inset |
| <code>maxCatchUpTicks</code> | 240 | Maximum logic catch-up ticks |
| <code>nodeLogSeconds</code> | 0 | Node count diagnostic interval; zero disables |
| <code>lane</code> | rect | BrainDemoScene anchor bounds; tank overrides |
| <code>ellipses</code> | array | <code>cx,cy,rx,ry</code> obstacle areas; anchor bounds, not whole-sprite bounds |

There is no independent deceleration key. Steering/arrival smooths movement; <code>arriveTime</code> and <code>arriveResponse</code> shape arrival behavior. The user speed setting scales fish motion by 0.25, 0.50, 0.75, or 1.0. Avoid making fish lively by raising dart chance/speed.

### <code>config/behavior.json</code>

<code>species</code> maps ID → kind; <code>kinds</code> maps kind → parameters. Ranges are seconds unless stated; movement speeds are px/s and radii/distances px. <code>arriveTime: 0.6</code> seconds and <code>arriveResponse: 6</code> per second shape arrival. Its <code>population</code>, caves, rocks and band are BehaviorDemo fixtures; tank data replaces them.

| Kind and keys | Current values/effect |
|---|---|
| <code>grazer</code>: <code>cruiseSec [20,50]</code>, <code>approachSpeed 70</code>, <code>approachSec 15</code>, <code>arriveRadius 10</code>, <code>grazeSec [6,12]</code>, <code>peckSpeed 18</code>, <code>peckRadius 8</code>, <code>peckSec [0.25,0.5]</code>, <code>pauseSec [0.25,1.0]</code> | Roam, approach rock, arrive, peck, pause. Speeds px/s, radii px, times seconds. |
| <code>cave</code>: <code>hoverSec [5,12]</code>, <code>hoverSegSec [1,2.5]</code>, <code>hoverRadius 16</code>, <code>hoverSpeed 14</code>, <code>backSpeed 22</code>, <code>retreatSec 8</code>, <code>hideSec [4,9]</code>, <code>emergeSpeed 30</code>, <code>emergeSec 8</code>, <code>arriveRadius 3</code> | Hover at mouth, back to den, hide, emerge; <code>out</code> fixes facing. |
| <code>bottom</code>: <code>pauseSec [1,4]</code>, <code>hopPx [30,90]</code>, <code>hopSpeed 70</code>, <code>hopSec 3</code>, <code>arriveRadius 3</code> | Pause and hop inside band; distance/radius px, speed px/s, time sec. |
| <code>hover</code>: <code>driftSec [25,50]</code>, <code>hangSec [6,12]</code>; <code>drift</code>/<code>hang</code> each define <code>minSpeed</code>, <code>maxSpeed</code>, <code>wanderJitter</code>, <code>wanderAccel</code>, <code>segMinSec</code>, <code>segMaxSec</code>, <code>dartChance</code> | Drift defaults 8–20 px/s, jitter .6, accel 12 px/s², segments 3–6 sec, no darts. Hang 0–4 px/s, jitter .4, accel 4 px/s², segments 3–6 sec, no darts. |

Implemented names are determined by <code>components/lib/brain.brs</code>; arbitrary JSON modes are not interpreted. Generic cruise has no additional <code>kinds.cruise</code> block.

### School, depth, and night

<code>config/school.json</code> defaults: tick 0.125 sec, segSteps 16, member speed 30–120 px/s, viewRadius 220 px, sepRadius 70 px, sepAccel 600 px/s², hard minDist 42 px, alignRate 1.2 s⁻¹, cohesionAccel 40, followAccel 90, followRange 200 px, avoidance/lane controls, leader speed 40–75 px/s, leaderJitter 1.2, leaderAccel 48, leaderPad 70 px, leaderInset 110 px, leaderLeash 120 px, leaderLeashAccel 80, spawnRadius 150 px, spawnMargin .3, facing deadband 6, wanderPull .9, speedBucket 15, boundRadius 260 px, maxCatchUpTicks 16. See its <code>_notes</code> for units and override behavior; the values are school-wide, not per individual species.

Avoidance geometry is <code>population.ellipses</code> in <code>scene.json</code>; cave/rock/bottom behavior locations are <code>population.caves</code>, <code>rocks</code>, <code>band</code>. Lane IDs are <code>backLane</code>, <code>midLane</code>, <code>frontLane</code> with rectangles and scale. <code>population.weave</code> has <code>species</code>, <code>chance</code>, <code>seekSec</code>, <code>seekSpeed</code>, <code>holdSec</code>, <code>cooldownSec</code>, <code>slack</code>; lane changes only occur under occlusion/off-screen constraints. Use <code>?debug=1</code> to inspect geometry.

Night visibility is not a generic behavior schedule. Most fish remain visible and are tinted from <code>config/night.json</code>. Only flashlight fish has <code>nightOnly: true</code> and an organ; <code>Fish</code> hides/fades it from <code>m.global.nightLevel</code>. Day/night mode otherwise does not change individual species activity.

## 5. Species registration and aquarium integration

There is no central species registry, database, or display-name catalog. <code>Fish.species</code> loads <code>config/species/&lt;id&gt;.json</code> and <code>.rig.json</code>; population files refer to the same ID. Ordinary rig/config additions need no species-specific BrightScript or SceneGraph XML edit.

### Required for a visible fish

1. Add original art, prompts and provenance under <code>assets/source/species/&lt;id&gt;/</code>.
2. Add <code>config/species/&lt;id&gt;.json</code> with ID, source, facing, display length and measured cuts/pivots.
3. Run <code>make art</code>; commit generated rig JSON and all referenced base/mirrored <code>images/fish/</code> pieces.
4. Add explicit mapping to <code>config/behavior.json</code> (<code>"new_species": "cruise"</code> or closest implemented kind). Unknown IDs currently fall back to cruise.
5. Add species to <code>config/behavior.json</code> demo <code>population</code> if it should appear in BehaviorDemoScene.
6. Add species to a density's <code>config/scene.json</code> <code>population.densities.&lt;profile&gt;.lanes.&lt;lane&gt;</code> list: <code>[{"species":"new_species","count":1}]</code>. This is required for aquarium visibility.

Existing behavior registration shape, shown as a complete JSON object containing the relevant fields:

~~~json
{
  "species": { "green_chromis": "cruise", "royal_gramma": "cave" },
  "population": [{ "species": "green_chromis", "count": 1 }]
}
~~~

In <code>config/scene.json</code>, add this entry to the chosen lane list, for example <code>population.densities.normal.lanes.midLane</code>:

~~~json
{ "species": "green_chromis", "count": 1 }
~~~

Green chromis is configured as a school separately: each density has <code>school: {lane:"midLane", count:N}</code>; <code>schoolUri</code> points to <code>config/school.json</code>, whose <code>species</code> is green chromis.

### Optional additions

- School: current School config is species-specific, not mixed species. Do not assume any arbitrary species can join the chromis group unchanged.
- Grazing/cave/bottom/hover: map to an existing kind and provide valid visible shared points/bands. Locations are shared per lane/world, not keyed by species.
- Weaving: add to <code>population.weave.species</code> only when crossing matches foreground occluders.
- Anemone hosting: current host-aware behavior in <code>components/ReefTank/ReefTank.brs</code> and <code>components/lib/extras.brs</code>, configured through <code>config/extras.json</code>; no general object interaction API.
- Night organ: follow flashlight fish's species config and include in night school only when appropriate.
- Settings: no per-species toggle or population editor. Settings cover density, overall fish speed, and lighting mode.
- Localization: species names are not displayed in tank UI, so no localization change is currently required.
- Build: <code>bsconfig.json</code> packages <code>config/**/*</code> and <code>images/**/*</code>; source art/docs are excluded. No manifest/entry point/component registration is needed for a data-only fish.

Adjust applicable calm/normal/busy profiles intentionally. These are fixed lists, not species min/max population parameters. Review aggregate count, silhouette repetition, overlaps, lane scale/tint, spawn room and texture/node cost. Relative size uses rig <code>display_length_px</code> and lane scale. Spawns are generated inside the lane/world constraints; no per-species spawn coordinate exists. Depth comes from lane assignment. FishBrain avoidance uses configured ellipses/points, not general object collision detection.

## 6. Testing and validation

Browser-only success does not prove Roku correctness. brs-engine simulates a different runtime and its known SceneGraph deviations are patched in <code>preview/vite.config.ts</code>; preview simulates OS 16 while the app targets Roku OS 15.3.4. OS 15 lacks negative-scale mirroring and Effect/shader APIs; mirrored PNGs avoid that dependency. Texture loading, scaling, tint/blending and frame rate still need device review.

### Commands and previews

~~~bash
bun install
make art
make dev                     # http://localhost:8138/
make test FILTER=brain       # focused unit test filter
make checkall-ci             # non-browser checks, builds and packaging guards
make checkall                # checkall-ci plus Playwright visual gate
make build                   # dist/channel.zip
make zip-check
~~~

Preview paths:

- Rig: <code>http://localhost:8138/?scene=FishDemoScene&amp;species=&lt;id&gt;</code>. Compare rest, tail/fin extremes and turn. Demo defaults to tang and turns every 3 seconds. Freeze examples are documented in README; e.g. <code>?freeze=1.25</code> and <code>?freeze=2.0</code>.
- Behavior: <code>?scene=BehaviorDemoScene&amp;seed=1</code>; include the species in behavior demo population. Check transition logs and placement markers.
- Brain: <code>?scene=BrainDemoScene&amp;seed=7&amp;freeze=5</code> for generic motion/pitch.
- School: <code>?scene=SchoolDemoScene&amp;seed=3&amp;freeze=5</code> for current chromis school. This demo does not select arbitrary species by URL.
- Tank: <code>?seed=7&amp;freeze=3&amp;density=normal</code>, use calm/normal/busy, <code>?night=1</code>/<code>?night=0</code>, <code>?debug=1</code>. README documents all URL params including time.

<code>make test</code> runs BrightScript unit suites plus Python validation scripts. Suites are named in <code>tests/run_tests.brs</code>. There is no automatic species-config schema validator or species-specific visual test today. <code>make art</code> validates/produces rig output; inspect logs, JSON and rig-check. For behavior algorithm changes, add tests to the named suite runner. Visual changes to canonical snapshots require review; only update intended baselines with <code>bunx playwright test --update-snapshots</code> and inspect images.

For hardware, target Roku compatibility and build with <code>make build</code>. Set local <code>ROKU_HOST</code>/<code>ROKU_PASSWORD</code>, exit the active screensaver before deployment, then run <code>make deploy</code>. Start it from Roku Screensavers menu; inspect telnet console port 8087. Use <code>make device-check SCENE=ReefTank SECONDS=90 DENSITY=normal</code> and <code>make probe</code> for fps/node/texture evidence; compare with <code>docs/perf.md</code>. Do not claim device validation unless performed on physical hardware. Device ZIP limit is 4,000,000 bytes and <code>zip-check</code> enforces packaging rules.

### Visual inspection checklist

- [ ] Species-recognizable adult look, markings, proportions and colors.
- [ ] Transparent art; no background remnants or alpha fringe.
- [ ] Tail split at peduncle; fin and extra layers attach at pivots.
- [ ] Base and mirrored poses match; no seams at animation extremes.
- [ ] Natural movement and speed; relaxed acceleration and turns, varied timing.
- [ ] Body size suits lane and other inhabitants.
- [ ] Correct layering and intended coral/rock/cave/sand use; no false collision expectation.
- [ ] No unexpected clipping, cropped fins, off-lane spawns or visible joints.
- [ ] Correct day/night visibility; ordinary fish remain visible/tinted.
- [ ] No missing assets, URI failures or console errors.
- [ ] Density and device fps/texture/node counts stay within measured budgets.

## 7. Worked example: green chromis

| Stage | Current implementation |
|---|---|
| Profile | *Chromis viridis*, green chromis. <code>assets/source/species/green_chromis/PROVENANCE.md</code> records the art batch and source-image observations; <code>prompts.txt</code> retains the exact prompt. Field guide reports shallow lagoon reef and max 8 cm; sources vary up to ~10 cm. |
| Source | <code>assets/source/species/green_chromis/green_chromis_a1.png</code>, 2048×1360 RGBA, right-facing. Provenance records Higgsfield model/settings, style reference, job ID and that no seed was exposed. |
| Measurements | <code>config/species/green_chromis.json</code>: display length 80 px; tail cut x=562, feather 24 px, overlap 56 px, swing 22°; pectoral polygon/pivot are in source pixels. Notes describe peduncle profile. |
| Processed assets | <code>make art</code> writes generated <code>config/species/green_chromis.rig.json</code>, right and mirrored body/tail/fin files in <code>images/fish/</code>, and <code>docs/art/rig-check-green_chromis.png</code>. Generated body display bounds are 80×41 pixels. |
| Animation | Generic <code>Fish.xml</code>/<code>Fish.brs</code> rig; fin swing 15°, tail 22°. Tail retimes from travel speed; fin cadence is speed-driven. |
| Behavior | <code>config/behavior.json</code> maps it to cruise/demo population. Tank school is <code>components/School/</code> plus <code>config/school.json</code>; members use 30–120 px/s, view radius 220 px, separation radius 70 px and hard min spacing 42 px. |
| Registration/population | <code>config/scene.json</code> population points <code>schoolUri</code> to <code>config/school.json</code>. Each density sets school lane/count; normal is 5 in <code>midLane</code>. Lane scale is 0.8. This is separate from ordinary per-lane <code>groups</code>. |
| Preview | <code>make dev</code>: <code>?scene=FishDemoScene&amp;species=green_chromis</code>, <code>?scene=SchoolDemoScene&amp;seed=3&amp;freeze=5</code>, full tank day/night/debug. Then run checks above. |
| Device | Build/zip-check, exit screensaver, deploy and launch from Roku's screensaver selector. Check port 8087 and device-check/probe. This documentation change did not freshly revalidate this historical species on hardware. |

## 8. Copyable onboarding record

~~~markdown
# <Common name> (<species_id>)

## Profile
- Identifier:
- Common name(s):
- Scientific name:
- Sources and access dates:
- Habitat/depth/geography:
- Appearance/color pattern:
- Body proportions and fin/tail anatomy:
- Adult size (measurement type):
- Relative on-screen size and intended lane:
- Swim speed/acceleration/pattern/depth:
- Social/territorial/feeding/activity behavior:
- Coral/rock/cave/fish interactions:
- Confidence, uncertainties and engine mismatches:

## Artwork
- Prompt/model/version/settings/seed (or why unavailable):
- Source artwork path(s):
- Runtime asset paths:
- Background/artifact cleanup:
- Tail cut/feather/overlap/pivot:
- Fin polygon/pivot/fill/underlay:
- Extra layers and draw order:
- Mirrored assets checked:
- Rig check image:

## Animation rig
- Reference species/rig:
- display_length_px / lane scale:
- tail/fin swing_deg:
- Expected movement and observed result:
- Unsupported anatomy or motion:

## Behavior and environment
- Behavior kind / school config:
- Speeds, segment/state durations, darting:
- lane/depth and obstacle ellipses:
- cave/rock/band points, if used:
- weaving/occlusion/night behavior:
- Population by density (calm/normal/busy):
- Expected aggregate count/performance impact:

## Files changed
- Required config/art files:
- Optional source/docs/tests/localization changes:

## Validation
- make art:
- Rig preview:
- Behavior/school preview:
- Full aquarium day/night/debug preview:
- Automated/config/build/zip checks:
- Roku model/OS, deployment and console result:
- Runtime fps/texture/node evidence:

## Limitations
- Issues, assumptions, follow-up automation or engine work:
~~~

## 9. Instructions for Codex and other AI agents

When asked to onboard a fish:

1. Read this guide, <code>CLAUDE.md</code>, and closest species rig/config/provenance.
2. Research the requested species and record sourced physical/behavioral profile before selecting art.
3. Identify closest rig and behavior: chromis for school, clownfish for cruise/hosting, tang for grazer, gramma for cave, mandarin for bottom, lionfish for hover/extra fin, flashlight fish for night organ. State mismatches.
4. Generate original species-specific art when capability is available; otherwise produce prompt and source-art specifications. Never substitute an unrelated fish or claim art was produced.
5. Record prompt/provenance, measure rig config, run <code>make art</code>, review generated pieces and mirrored pose.
6. Add behavior mapping/demo population and intended tank density groups. Add school/night/hosting/weave only when supported.
7. Add or update automated tests when logic changes; do not invent missing schema/test hooks. Run current art/config/build checks.
8. Inspect individual rig, behavior/school, and full aquarium in day/night/debug; review density and performance.
9. Build/zip-check. Deploy/measure on a physical Roku only when available and requested; distinguish simulator from device validation.
10. Summarize files, sources, assumptions, reproducibility, limitations and exact validation results.

Prefer config additions over engine changes. If rig/behavior cannot reproduce the requested characteristic, explain the limitation and propose the smallest engine enhancement. Do not change existing species behavior or broad renderer code incidentally.

## 10. Definition of done

A fish is production-ready only when every applicable item is complete:

- [ ] Species profile and sources recorded; uncertain facts identified.
- [ ] Original species-specific artwork, prompt/provider/settings/provenance committed, or prompt/specification and explicit artwork blocker recorded.
- [ ] Source is clean right-facing RGBA with complete anatomy; cuts, polygons, pivots and overlaps documented.
- [ ] <code>make art</code> succeeds; generated rig JSON and all base/mirrored/optional images are committed, not hand-edited.
- [ ] Rig check and both facings reviewed at rest, fin/tail extremes and turning; no seams, fringe, clipping or missing parts.
- [ ] Species maps to supported behavior; speed, pause, social/activity/depth and environmental interactions are represented honestly.
- [ ] Intended calm/normal/busy populations and lane are updated; counts, size hierarchy, spawn/occlusion and night treatment reviewed.
- [ ] Existing checks pass: relevant tests (new tests for logic changes), format/lint/typecheck, <code>make checkall-ci</code>, visual gate when visuals changed, <code>make build</code> and <code>make zip-check</code>.
- [ ] Full aquarium day/night/debug and individual rig/behavior previews inspected; no console or missing-asset errors.
- [ ] Device result recorded when required; package remains Roku-compatible and within upload limit.
- [ ] Assumptions, limitations, evidence and follow-up work documented.

For documentation-only or artwork-blocked work, mark inapplicable items with a reason. Do not mark an unvalidated fish production-ready.

