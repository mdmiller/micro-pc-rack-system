# Modular 19" Micro-PC Rack System — build guide

A 1U shelf for two 1-litre micro PCs, front-loading, with a rear bay for the power
bricks printed as part of each tray. Two trays bolt together down the middle. Mounts on
**steel rack ears** — there is no printed ear, so no plastic in the critical load path.

Bays accept up to **182 × 183 × 36 mm**: Lenovo ThinkCentre/ThinkStation Tiny, Dell
OptiPlex Micro, HP EliteDesk Mini. Overall depth ~316 mm. Overall width 439 mm, or
446.4 mm across the ear-bolt heads with the steel ears fitted: allow at least 450.4 mm
clear between the front rails (2 mm per side; D28).

Source: `cad/rack_1u_micro.scad`. Pre-exported binary meshes in `stl/`; regenerate with `bash build.sh`.

---

## Parts

| Part | Qty | Footprint |
|---|---|---|
| `tray_left` | 1 | 236 × 316 × 44 mm — the left bay, plus the centre trough and its blank face |
| `tray_right` | 1 | 203 × 316 × 44 mm — the right bay |
| `rear_stop` | 2 | 64 × 26 × 5 mm |
| `front_lip` | 2 | 202 × 11 × 6 mm — symmetric, same part both sides |
| `fit_joint_left` / `fit_joint_right` | 1 each | 13 × 28 × 39 mm — test pieces, not part of the shelf |

Six printed pieces in the shelf. There is no keystone module, tie plate, cable floor or
separate rear beam any more (D35), and nothing is glued.

One rear stop fits every machine. It's a low curb that touches only the bottom 8 mm of
the rear face, so it doesn't care about case height or where the ports are.

**Printing.** The trays are 316 mm deep. On a Bambu Lab H3C (330 × 320 mm plate), turn
each tray so its depth runs along the 330 mm axis: that leaves 7 mm at each end instead
of 2 (`tests/run.sh` checks both trays fit with 5 mm to spare all round). An H2D takes
them the same way. The STLs are exported in print orientation, floor down. In that
orientation one feature needs support: the strip above each tray's PC opening.
Everything else prints without (`tests/run.sh` checks this; D31), including the arch
over the cable window in the rear beam.

About 1,060 cm³ of plastic in all. The left tray is the largest part, somewhere around
430 g and a long print: check the slicer's figures before starting it.

**Print the two `fit_joint` pieces first.** They are the middle bolt station cut out of
each tray. Drop two M4 nuts into the slots, bolt the pieces together with two M4 × 16
and check that the nuts drop to the bottom of their slots and don't turn, that the bolt
heads sit below the surface, and that the two faces close up with no gap.

**Material.** Not PLA for a shelf that stays in the rack: it creeps when warm. PLA is
fine for a test fit. The choice among the others is about stiffness, not strength: see
[How stiff it is](#how-stiff-it-is).

## Bill of materials

**Rack mounting**
- 2 × steel 1U rack ear brackets (Penn-Elcom R1206/1U or equivalent, ~$5.50 each)
- 8 × M4 × 12 button head — anything taller than a button head fouls the rail
- 8 × M4 **square** nuts (7.0 mm across flats, 3.2 thick — standard DIN 557). No washers.
- 4 × rack screws + cage nuts for the brackets themselves

**Assembly**
- 6 × M4 × 16 button head + 6 × M4 hex nuts — the centre joint
- 4 × M3 × 8 pan or button head — rear stops
- 4 × M3 × 12 pan or button head — front lips
- The M3s thread directly into 2.7 mm printed pilots. No inserts, no glue.

**Other**
- 4 × velcro straps, 16 mm wide and at least 250 mm long, for the power bricks (two
  loops per brick)
- Small zip ties (up to 4 mm wide) for the leads

## The ear bolts

Each outer wall has four pockets, one per bracket hole, at z = 9.7 and 33.5 mm to match
the bracket's two hole rows (9.4 mm up from the bracket's bottom edge, 23.8 mm apart) and
110 mm apart front to back. Each pocket opens into the bay: slide a square nut in from
inside, then bolt through the bracket's Ø4.8 hole from outside. An M4 × 12 lands flush
with the nut face and stops 0.5 mm short of the bay.

The bolt passes through a slot rather than a hole, giving ±8 mm of fore-aft travel. The
bracket's hole column position doesn't need to be exact, and you can slide the shelf to
set how far it sits proud of the rack face. The pocket is only 0.4 mm taller than the
nut, so the nut slides along the slot but can't turn: no tool needed on the inside.

Tighten **snug, not hard.** The nut bears on the strips of plastic either side of the
slot, and those crush long before an M4 is at full torque. The joint doesn't need clamp
force: the shelf's weight is carried by the bolt shanks bearing on the slot edges.

## The centre joint

The right tray's inner wall sits flat against the joint wall on the left tray's trough
and six M4 × 16 bolts hold them together: a low and a high bolt at the front, behind the
machines, and just ahead of the rear beam. Each nut drops into a slot from the top of
the trough and can't turn there. Each bolt goes in from inside the right-hand bay with a
2.5 mm hex key, and its head sits in a counterbore 0.4 mm below the wall, so the machine
slides past it.

The rear beam is printed in two halves, one on each tray, and the joint makes it one
beam: that is what holds up the middle of the shelf at the back (D34, D35).

Like the ear bolts: snug, not hard.

## Assembly

Everything up to racking happens on the bench. Once the shelf is racked, the ear bolts,
the joint bolts, the nuts and the rear-stop screws can't be reached, because the U above
blocks access from the top and the machines fill the bays.

1. Stand both trays on a flat surface, side by side. Drop a hex nut into each of the six
   slots along the trough. Bolt the trays together from inside the right-hand bay,
   pressing both down flat as you tighten. From here the shelf is one unit; undo the six
   bolts and it comes apart again.
2. Slide a square nut into each of the four pockets in each tray's outer wall, from
   inside the bay, and bolt the steel ears on loosely.
3. Set the depth: slide the shelf along the bracket slots until its front sits where you
   want it relative to the ear legs, then tighten all eight M4s snug.
4. Set the rear stops: slide each machine in from the front, push its rear stop forward
   against the bottom of the rear face, tighten, then slide the machine back out.
5. Thread the four velcro straps first: each goes down through one slot of a pair, along
   the groove under the floor, and up through the other, so two loops wait in each bay.
   Bricks go in crosswise on top of them, mains-cord ends outboard, DC ends toward the
   centre. The strap row sets each brick's front edge ~25 mm back from the bay front,
   which keeps that space clear for the machines' rear plugs. Cinch the straps.
6. Lay the cables. Each bay has a window into the trough just behind its machine. Fold
   each brick's spare DC lead into the trough ahead of the windows, and bring the plug
   back out through the window to the machine. Network and other rear leads go through
   the same window and back along the trough, out through the arch in the rear beam.
   Zip-tie anchors run along the trough floor and the inboard edge of each brick bay.
   Mains cords pass over the rear beam near the outer walls.
7. Rack the shelf empty.
8. Slide each machine in from the front, connect its rear cables, and fit the front lip.

## Servicing

To remove a machine:

1. From behind the rack, unplug its rear cables (power, network). The ports are about
   130 mm into the shelf, past the brick, so it's a tight reach, but a rare one.
2. Undo the two front-lip screws, lift the lip off, and slide the machine out the front.

To refit, do the reverse: slide the machine in until it meets the rear stop, refit the
lip, and reconnect its cables from behind.

The shelf doesn't store service loops. These machines have no hot-swappable parts, so
there's no reason to pull one while it's running, and pulling a machine out with its
cables attached would need ~200 mm of slack per cable. The trough holds the bricks' spare
DC lead, not a loop long enough for that.

The rear stop stays put. It's a set-once adjustment, not a service item.

## How stiff it is

The shelf hangs from the two ears, 440 mm apart, and the weight sits in between. At the
back, the rear beam holds the middle up: about 0.3 mm of sag. At the front it can't be
done the same way, because each machine fills its opening: there is 3 mm of plastic
under it and 3.65 mm over it, and nothing deeper can cross the front without blocking
the machine. So the front centre is where the shelf droops. `tools/stiffness.py`
estimates how much (D35):

| Front-centre sag, two machines and bricks | New | After a warm year |
|---|---|---|
| PLA (test prints only) | 1.8 mm | not suitable |
| PETG | 3.0 mm | ~6.7 mm |
| PETG-CF | 2.1 mm | ~3.4 mm |
| PET-CF | 1.1 mm | ~1.6 mm |
| PETG plus a 1/8" × 1" steel flat bar across the top front, two screws into each wall | 0.2 mm | ~0.3 mm |

The gap to the equipment in the next U down is about 0.8 mm. These are estimates from a
hand model, the fibre-filled long-term figures most of all. **Measure a printed shelf
before choosing** (README, open items): if the machines add about what the model says,
the table holds.

What this means:
- **Nothing directly below, or a little droop is acceptable:** PETG as designed.
- **No metal, tight rack:** print both trays in PET-CF or a similar stiff, low-creep
  fibre-filled filament. It needs a hardened nozzle and dry filament; an H3C has the
  first and can do the second.
- **Stiffest:** the steel bar. It is not in this design. It would replace the strip
  above the openings, and it only works if it can't tilt where it meets the walls, so
  two screws into each outer wall and into the centre, not one.

## Customising

```
openscad -o tray_left.stl -D 'part="tray_left"' cad/rack_1u_micro.scad
```

| Parameter | Default | Effect |
|---|---|---|
| `dev_w`, `dev_d`, `dev_h` | 182, 183, 36 | device envelope |
| `stop_h` | 8 | how far up the rear face the rear stop reaches |
| `dev_depths` | 178, 183 | machine depths the rear stop must reach (Dell 7060 Micro, Lenovo Tiny); the stop adjusts over 175.5–186.5 mm and `tests/run.sh` checks each |
| `bricks` | 107 × 46 × 29, 128 × 66 × 23 | the power bricks, L × W × T (Lenovo 65 W slim, Dell 90 W); `tests/run.sh` checks each fits the bay and sits under the strap band |
| `strap_y`, `bb_clear` | 48, 25 | the velcro slot row, and where it puts the bricks' front edges; move both for a much deeper brick |
| `brk_row_z`, `brk_row_dz` | 9.4, 23.8 | bracket hole rows — change these if your brackets measure differently |
| `wall_o` | 11 | outer wall; must stay thick enough to hold the ear-bolt pockets |
| `nut_s`, `nut_clr`, `skin_t` | 7.0, 0.4, 7.3 | square nut size, its pocket clearance (the nut's 9.9 mm diagonal must not fit), and the solid skin the bolt passes through |
| `ear_c0`, `ear_travel` | 22, 16 | first bracket hole column at mid-travel, and the fore-aft travel of the slots |
| `bb_depth`, `bb_rear` | 82, 16 | brick bay depth, and the rear beam's depth behind it; a deeper shelf has to stay inside the printer's plate (`fits_bed` tests) |
| `rb_top` | 33 | rear beam top, set from the tallest entry in `bricks`; the rear is open above it for air and cables (D34) |
| `win_cap` | 4 | rear beam left over the crown of the cable window; less opens the window and weakens the beam at the centre |
| `trough_w` | 33 | the centre trough; with the walls and bays it sets the 439 mm body width (D28) |
| `jw` | 5 | the trough's joint wall, which the right tray bolts to |
| `j_y`, `j_z` | 24 / 190 / 286, 10 / 31 | joint bolt stations and heights; `tests/run.sh` checks they clear every other hole and can be reached |
| `j_nut_w`, `j_nut_t`, `j_cb_d`, `j_cb_h` | 7.3, 3.5, 8.4, 2.6 | nut slot and bolt-head counterbore; adjust these from the `fit_joint` print |
| `rack_open`, `rack_margin` | 450.85, 2.0 | measured rail opening and the clearance `tests/run.sh` enforces across the ear-bolt heads |

## Known limitations

- **Sag at the front centre:** see [How stiff it is](#how-stiff-it-is).
- **Thermal:** both machines exhaust rearward toward the brick bay. There's a ~40 mm gap
  behind each machine (17 mm to the tray's rear edge plus the 25 mm kept clear at the
  front of the bay), an open vent grid under the bricks and an open rear, but two adapters sitting in
  a 1U exhaust stream is not a configuration I can promise runs cool. The bays are part of
  the trays (D34), so moving the bricks to their own U means a different shelf. The floor
  under each machine is solid: the machines this was fitted with don't draw air from
  underneath (D35).
- The bays are laid out for the two calipered bricks (Lenovo 65 W slim 107 × 46 × 29 mm,
  Dell 90 W 128 × 66 × 23; ~11 mm of headroom over the taller one). A different adapter
  needs to be 31–77 mm front to back to sit under the strap band and inside the bay, and
  under ~37 mm tall with a strap over it. Add it to `bricks` and `tests/run.sh` checks both.
- The Dell 7060 Micro only clears the front opening with its rubber feet off (#24).
- Front-rail mounting only. The cantilever is fine — 0.4 mm of creep deflection over a
  warm year (D6) — it's the span between the ears that sags.
