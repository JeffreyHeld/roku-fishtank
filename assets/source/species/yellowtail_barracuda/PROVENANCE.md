# Yellowtail barracuda source-art provenance

Status: **rigging in progress** (2026-12-04). Source art supplied by owner; rig and aquarium integration require validation. Species ID: `yellowtail_barracuda`; requested scientific name *Sphyraena flavicauda* Rüppell, 1838 (also yellowstripe barracuda / shortjawed barracuda).

## Species profile

- **Identity and uncertainty:** FishBase and the European Commission treat *S. flavicauda* as distinct; the Australian CSIRO account treats it as a synonym of *S. obtusata*, noting confused historic usage. Common names are not sufficient to identify a reference. Match the diagnostic description and a verified specimen, and record the identification used. [1, 2, 5]
- **Range and habitat:** Indo-West Pacific; sheltered coastal bays, lagoons and seaward reefs. Range limits are uncertain because of identification confusion. Taiwan Fish Database gives 3–50 m; another account gives 2–25 m, so do not treat either as a definitive limit. [3, 4, 6, 7]
- **Form and markings:** Very elongated, shallow, silvery body, greenish to yellowish dorsally, pale below; large eye and long pointed head and jaws. Body depth is reported as 6.8–8.3 times in standard length. Two brown to brownish-yellow longitudinal stripes can fade in old fish; the field guide describes the stronger stripe from snout through eye to tail stalk and a fainter second stripe on the upper flank. A row of short upper bars is also described; keep them subtle. Yellowish caudal peduncle and tail are important. [1, 2, 3]
- **Fins:** Two separate dorsal fins, small paired fins, anal fin set back, and a yellow tail. FishBase describes a forked tail; the Lombok guide calls it truncate to slightly notched. Use the specimen image in [3] as a starting visual reference and avoid an exaggerated deep swallowtail; verify against additional reliably identified adult photographs before selection. [1, 3, 8]
- **Size and scale:** FishBase reports common length 40 cm and maximum 60 cm total length; the Lombok guide says 37 cm without specifying measurement type. Choose display length after comparing actual art with existing fish: green chromis is 80 px at 1080p before lane scale. A larger, slender silhouette is a starting art direction, not a real-world aquarium scale or a finalized number. [3, 4]
- **Movement and social pattern:** Often schools over coastal reefs; one field account reports daytime schools dispersing at night to hunt in more open water. Fish and invertebrates are reported as food. Cruise, bursts, prey pursuit and precise turns are plausible art/animation considerations, but their speed, cohesion, resting behavior, territoriality and interaction with tank inhabitants are not quantified here. Avoid inventing a specific attack or feeding animation. [3, 4, 7]
- **Life stage:** Request an adult with visible stripes; older fish may lose them. Juvenile appearance and sex differences are not established by these sources. [1]

## Rig and behavior handoff

- Start from `config/species/green_chromis.json` for a forked-tail cut, near-side pectoral polygon and pivots, and `config/species/flashlight_fish.json` for another narrow peduncle. Neither is a close body-shape match. For behavior, generic `cruise` / clownfish is the closest individual starting point; `config/school.json` and green chromis are the schooling reference, not a ready-made barracuda school. Current school setup is species-specific, and day-school/night-dispersal and predation are not represented by existing per-species behavior scheduling.
- Put the cut at the narrow peduncle, clear of the rear dorsal and anal fins. The shallow body and two lengthwise stripes make a moving seam and underlay discontinuity conspicuous; retain sufficient overlap and inspect both facings and swing extremes. The small translucent pectoral may be hard to isolate and reconstruct beneath; place it visibly at its anatomical root, with a clean traceable outline. Preserve the tail's yellow and its fine alpha edge at runtime scale.
- The renderer rotates/foreshortens a tail and swings a pectoral; it has no articulated body undulation, independent arbitrary-fin motion, mouth/eye animation or species-specific turn duration. Its fixed turn transition and anchor-based obstacle geometry may look awkward for a long fish; inspect clipping and turns. Extra fins share pectoral cadence, so avoid promising independent dorsal motion. Tail/fin cadence follows speed, not a per-species frequency. Tune only after viewing real art.
- Source coordinates must be measured on the untrimmed selected image. Record dimensions, tail cut/feather/overlap/swing, fin polygon/pivot/feather/swing and intended display length in a real config only after selection. `make art` processes all top-level species JSON files, so no placeholder config is placed there.

## Generation record (fill after generation)

| Field | Value |
|---|---|
| Selected original | `yellowtail_barracuda_a1.png`, 2172 × 724 RGBA; supplied by owner |
| Prompt | `prompts.txt` is the prepared prompt; exact submitted prompt not supplied |
| Provider, model, version | Generated with Google Gemini; background removed using ChatGPT image generation. Model versions not supplied. |
| Settings, dimensions, alpha, seed | 2172 × 724 RGBA; generation settings and seed not supplied. |
| Generation date, job ID and job metadata | Pending; save job JSON under `jobs/` when available |
| Style/species references and permissions | Pending; record exact inputs and allowed usage |
| Selection, cleanup, manual edits | Owner supplied background-removed image. No additional source edits. Original preserved. |

## Sources

Accessed 2026-12-04. Generated art is not biological evidence.

1. [European Commission / FishBase species description](https://fish-commercial-names.ec.europa.eu/fish-names/species/sphyraena-flavicauda_en) — morphology, markings and name.
2. [CSIRO Australian Aquatic Biota taxon report](https://www.cmar.csiro.au/data/caab/taxon_report.cfm?caab_code=37382007) — alternative taxonomy and name confusion.
3. [National Museum of Nature and Science, Lombok fish guide](https://www.kahaku.go.jp/research/db/zoology/FishGuide/data/fish297.html) — labeled specimen image, stripes, tail and schooling.
4. [FishBase species summary](https://www.fishbase.se/summary/Sphyraena-flavicauda) — habitat, length and identification.
5. [FishBase country summary](https://fishbase.se/country/CountrySpeciesSummary.php?c_code=360&genusname=Sphyraena&speciesname=flavicauda) — range uncertainty.
6. [Taiwan Fish Database](https://fishdb.sinica.edu.tw/eng/species.php?id=382646) — depth and names.
7. [What's That Fish species account](https://www.whatsthatfish.com/species/yellowtail-barracuda) — day/night schooling, diet and alternative depth.
8. [FAO western central Pacific identification guide, Sphyraenidae](https://www.fao.org/4/y0870e/y0870e32.pdf) — barracuda anatomy and species illustration.
