# Fish Factory discovery

This is a design record, not an implemented tool. The yellowtail barracuda onboarding is incomplete: only its initial rig and source-art review have been performed. Revisit this record after behavior and aquarium validation.

## Observed work

Created or supplied: `assets/source/species/yellowtail_barracuda/{PROVENANCE.md,prompts.txt,yellowtail_barracuda_a1.png}`, `config/species/yellowtail_barracuda.json`, generated `.rig.json`, `images/fish/yellowtail_barracuda_{body,tail,fin}.png` and their `_mirrored` counterparts, and `docs/art/rig-check-yellowtail_barracuda.png`. The supplied original was preserved; generation and background-removal provenance were recorded without invented settings. Art inspection required viewing transparency against a contrasting background, checking margins and anatomy, and tracing an untrimmed-image tail cut and pectoral outline. The cut and pivot, feather, overlap, fin polygon and pivot, swing amplitudes and display size are still provisional until animated review.

`make art` processes every species and the backdrop; this run rewrote existing optimized runtime fish PNGs and created an untracked backdrop. Those unrelated outputs were restored/removed. A future single-species command must avoid touching any other species or decor and report its output paths and hashes. Script dependencies are pinned, and a restricted environment may need a writable `UV_CACHE_DIR` and network access for initial installation.

## Automation opportunities

- Validate PNG dimensions, alpha and borders, detect stray isolated pixels, and preview on contrasting backgrounds; retain human review for anatomical accuracy, remaining fringe and style.
- Validate species ID, unique names, source existence, right-facing declaration, in-bounds untrimmed coordinates, polygon size and validity, pivot location, positive display length, feather and overlap. Flag suspicious geometry, but do not assert biological correctness.
- For registration, compare species config and generated rig/PNG paths against behavior mapping, demo population and each intended density/lane; report missing references and school-specific wiring separately. Never silently register an unreviewed species.
- A visual rig editor should show the actual untrimmed source and coordinates, let an operator place the stalk cut, pivot, polygon and optional underlay, preview both facings and seam extremes on contrasting backgrounds, and save only authored config. Provide zoom, undo, current scale and validation, with generated outputs reproducible by the existing pipeline.
- Interactive behavior tuning should preview deterministic seeds, state and speed timelines, lane/obstacle overlays and all global speed settings, with inspectable suspend/burst transitions and editable configuration. It must preserve existing species behavior and export reviewable config changes.
- Humans approve biological reference and source image, cleanup and rig seams, animation and behavior, scene placement, and final device performance and visual quality. Automated metrics support but do not replace these decisions.

## Candidate CLI (proposals, not available commands)

- `fish validate <species-id>`: read source/config/registration, emit diagnostics with paths and coordinates; exit nonzero for invalid required fields.
- `fish rig <species-id> [--check]`: take existing authored config and source, write only that species' generated rig, sprites, and check image; check mode reports differences without writes.
- `fish preview <species-id> [--seed N]`: launch an individual preview with deterministic controls and report its local URL.
- `fish registration-check <species-id>`: show behavior/demo/density references, missing assets and expected files without modifying registration.

These interfaces are hypotheses; validate them against completion of the remaining onboarding and real workflow constraints before implementation.

## Repeatable preview and validation

Start `make dev` on port 8138. For an onboarded `<id>`, use `http://localhost:8138/?scene=FishDemoScene&species=<id>` for rig/turning; `http://localhost:8138/?scene=BehaviorDemoScene&species=<id>&seed=7` for six deterministic behavior instances; `http://localhost:8138/?species=<id>&forceSpecies=1&speciesCount=1&seed=7&density=normal&night=0` for a single-species aquarium; omit `forceSpecies=1` to add a guaranteed instance to the mixed density, and set `night=1` or `debug=1` for those views. `speciesCount` defaults to one and only affects preview. Validate the config with `make test`, full code/package gates with `make checkall-ci`, and generated art with `make art SPECIES=<id>`; production checks `make build` and `make zip-check`.
