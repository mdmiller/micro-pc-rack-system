# Micro-PC rack system

3D-printable 19" rack mounting for 1-litre micro PCs. The current design is a 1U
shelf holding two machines side by side, front-loading, with a bay for the power
bricks at the rear of each tray. It prints as two trays that bolt together down the
middle; the gap between the machines is an open trough for cable slack.

![Assembled shelf](docs/preview.png)

**Status:** v4 (D35): the front keystone jacks are gone and the shelf is down from ten
printed pieces to six. Bay, lip, rear-stop, ear and brick-bay dimensions are unchanged
from the PLA prototype that was test-fitted (#24). Verified in CAD; v4 not printed yet.

## What it has to do

The requirements the design has to meet. [docs/DECISIONS.md](docs/DECISIONS.md)
explains how each one shaped it.

1. Two 1L micro PCs in 1U of a 19" rack, lying flat, fronts facing out.
2. Mixed models: currently one Lenovo Tiny (179 × 183 × 34.5 mm) and one Dell
   OptiPlex 7060 Micro (182 × 178 × 36 mm).
3. *Withdrawn 2026-12-06 (D35).* Was: front keystone jacks for DP/HDMI pass-through.
   The jacks cost more in complexity and weak spots than console access at the shelf
   was worth. The number stays so older decisions still point at the right thing.
4. Each machine removable from the front without disturbing the other.
5. A rear stop to locate each machine.
6. Power bricks and cord management on the shelf itself.
7. Metal, not plastic, in the rack-mounting load path.
8. Front-rail mounting only — no dependence on rear rails. That covers 2-post and
   wall-mount racks, and 4-post racks where the rear is taken up by cabling.
9. Modular toward a future 2U shelf for Minisforum MS-01s, sharing parts.

## Layout

```
cad/rack_1u_micro.scad   parametric OpenSCAD source — the single source of truth
stl/                     binary STLs, pre-oriented for printing; regenerate with build.sh
build.sh                 renders every part from the source
tests/run.sh             interference, clearance and alignment checks
tools/canon_stl.py       makes STL output stable, so git diffs mean real changes
tools/stiffness.py       how far the middle of the shelf sags, by material and option (D35)
docs/BUILD.md            parts, bill of materials, assembly, servicing
docs/DECISIONS.md        why the design is the way it is
docs/prior-art.md        survey of public designs and what was learned from them
```

## Working on it

```
bash build.sh                                    # all parts
openscad -o stl/tray_left.stl -D 'part="tray_left"' cad/rack_1u_micro.scad
uv run tools/stiffness.py                        # the sag table in D35
```

Change dimensions in the source, not in the STLs. `build.sh` writes STLs in a canonical
triangle order, so rebuilding unchanged geometry leaves git clean — an STL diff means
the shape really changed.

**OpenSCAD version: 2026.09.18** (a development snapshot). Different versions
tessellate curves differently, so everyone builds with the same one. `build.sh` warns if
yours differs. On macOS, `brew install --cask openscad@snapshot`; elsewhere, see
<https://openscad.org/downloads.html#snapshots>. Snapshots move daily, so don't
`brew upgrade` it on your own: moving the pin means changing `OPENSCAD_VERSION` in
`build.sh` and committing the rebuilt STLs together.

v1 to v3.1 were iterated in Claude Cowork before this repo had any git
history, so the first commit is v3.1 (tagged `v3.1`) and the earlier versions survive
only in [docs/DECISIONS.md](docs/DECISIONS.md). Development continues here with Claude
Code; later delivered designs get their own tags. **Run
`bash tests/run.sh` after changing any parameter** — it checks every part pair on
both sides for collisions, that each machine still slides out, that screw holes
still line up, that every nut can be put in and every bolt reached, and that each part
prints in its exported orientation with no overhang beyond the known bridges and the
features listed as needing support.

Questions and test-fit results are best as GitHub issues, one per topic, with photos
where relevant.

## Open items

- [ ] Print the two `fit_joint` pieces (a few minutes each) and bolt them together
      before printing a tray: they check the nut slots, the counterbores and that the
      holes meet.
- [ ] Measure the sag: with the shelf racked and the bricks in, measure the height of
      the front centre, slide both machines in, and measure again. The model says the
      machines add about 1.2 mm in PLA and 2.0 mm in PETG (D35). That one number
      decides whether plain PETG is enough, or the trays want a stiffer filament or a
      bar across the front.
- [ ] Watch temperatures for the first few weeks — see the thermal note in
      DECISIONS.md.
- [ ] Get the MS-01 power adapter dimensions, then design the 2U shelf.

## Licence

© 2026 Matt Miller and contributors. Everything in this repo — CAD source, STLs,
scripts and docs — is licensed under
[CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/); full text in
[LICENSE](LICENSE). In short: print it, use it and remix it freely, as long as you
credit this project, don't use it commercially (that includes selling prints), and
share your remixes under the same licence. For anything commercial, open an issue
and ask.
