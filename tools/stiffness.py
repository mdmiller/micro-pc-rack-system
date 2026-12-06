# /// script
# requires-python = ">=3.10"
# dependencies = ["numpy"]
# ///
"""Left-to-right stiffness of the shelf: how far the middle sags (D35).

    uv run tools/stiffness.py            # the table in DECISIONS.md D35
    uv run tools/stiffness.py --sweep    # sensitivity to the assumptions

A grillage: every wall and cross member is a beam in the horizontal plane, loaded
vertically.  Each node has a deflection and two rotations.  It is a hand model with
honest inputs, not an FEA of the mesh: trust the ratios between cases more than any
single figure, and trust a print with a dial gauge more than either.

What is in it
  - Outer walls, held by the steel ears at the two bolt columns.  The ears stop the
    walls moving down.  They only weakly stop them rolling inward, because the ear
    web is 1.5 mm steel in twist (ROLL_K).
  - The centre spine (both inner walls, the trough floor and the joint wall).
  - Cross members between each outer wall and the spine: the bay floors, as strips
    built in at both walls; the lintel over each PC opening; the rear beam.
  - At the front face the lintel and the sill sit 40 mm apart, so they also hold
    the wall upright as a push-pull pair (COUPLE_K).  Nowhere else has a top member.

What is not
  - Shear deflection, the screws' and joints' own give, vent holes in the walls.
  - The machines.  A micro PC is a steel box far stiffer than the tray, but it only
    rests on the floor, so it is counted as weight and not as structure.

Units: N, mm, MPa.
"""
from dataclasses import dataclass, replace
import sys
import numpy as np

G_ACC = 9.81e-3            # N per gram

# ---- geometry, from cad/rack_1u_micro.scad ------------------------------------
BODY_W = 439.0
WALL_O = 11.0              # outer wall
BAY_W = 184.0
SPINE_W = BODY_W - 2 * (WALL_O + BAY_W)    # 49: everything between the two bays
WALL_HO, WALL_HI = 42.0, 39.0
FLOOR_T, BAY_FLOOR_T = 3.0, 4.0
TRAY_D, DEPTH = 206.0, 316.0
LINTEL = (6.0, 3.65)       # depth front to back, height
BEAM = (16.0, 33.0)        # rear beam with the floor under it
BEAM_Y = DEPTH - BEAM[0] / 2
EAR_Y = (22.0, 132.0)      # ear bolt columns
FRAME_H = 40.0             # sill centre to lintel centre

# ---- loads, grams (D6; the bricks weigh less than this) -----------------------
PC_G, BRICK_G, CABLE_G = 1300.0, 550.0, 300.0
DENSITY = 1.27e-3          # g/mm3, PETG

# ---- ear restraint -------------------------------------------------------------
# Rolling the wall inward twists the ear web between the bend and the bolts:
# k = G J / a, J = 43.8 x 1.5^3 / 3, a = distance from the bend.
ROLL_K = tuple(79_000 * 43.8 * 1.5**3 / 3 / a for a in EAR_Y)   # N mm / rad


@dataclass(frozen=True)
class Case:
    name: str
    E: float = 2000.0          # PETG, short term
    floor_solid: float = 1.0   # fraction of the PC floor that runs wall to wall
    brow: float = 0.0          # lintel carried back over the machine as a plate, mm
    roof: bool = False         # a full top plate over each PC bay
    beam: bool = True
    front_bar_EI: float = 0.0  # a metal bar across the front, in place of the lintel
    bar_built_in: bool = True  # screwed down so its ends can't tilt (two screws per wall);
                               # False: one screw per wall, so it only props the centre
    rear_bar_EI: float = 0.0
    roll: float = 1.0          # multiplier on ROLL_K
    pcs: tuple = (1, 1)        # machines fitted, left and right


def rect_J(a, b):
    """Torsion constant of a solid rectangle."""
    a, b = max(a, b), min(a, b)
    return a * b**3 * (1 / 3 - 0.21 * b / a * (1 - b**4 / (12 * a**4)))


def solve(c: Case):
    E, G = c.E, c.E / 2.7
    ys = sorted(set(list(np.arange(0, DEPTH + 0.1, 8.0)) + [3.0, *EAR_Y, TRAY_D, BEAM_Y, DEPTH]))
    xs = [WALL_O / 2, WALL_O, WALL_O + BAY_W, BODY_W / 2,
          BODY_W - WALL_O - BAY_W, BODY_W - WALL_O, BODY_W - WALL_O / 2]
    nid = {(i, j): 3 * (i * len(ys) + j) for i in range(len(xs)) for j in range(len(ys))}
    n = 3 * len(xs) * len(ys)
    K = np.zeros((n, n))
    f = np.zeros(n)

    def beam(a, b, EI, GJ):
        (xa, ya), (xb, yb) = (xs[a[0]], ys[a[1]]), (xs[b[0]], ys[b[1]])
        L = float(np.hypot(xb - xa, yb - ya))
        cx, sy = (xb - xa) / L, (yb - ya) / L
        k = np.zeros((6, 6))
        kb = EI / L**3 * np.array([[12, 6 * L, -12, 6 * L], [6 * L, 4 * L * L, -6 * L, 2 * L * L],
                                   [-12, -6 * L, 12, -6 * L], [6 * L, 2 * L * L, -6 * L, 4 * L * L]])
        ib = [0, 2, 3, 5]
        k[np.ix_(ib, ib)] = kb
        k[np.ix_([1, 4], [1, 4])] = GJ / L * np.array([[1, -1], [-1, 1]])
        # local (w, twist, slope) from global (w, rx, ry): rx = dw/dy, ry = -dw/dx
        t = np.array([[1, 0, 0], [0, cx, sy], [0, sy, -cx]])
        T = np.zeros((6, 6)); T[:3, :3] = t; T[3:, 3:] = t
        d = [nid[a] + i for i in range(3)] + [nid[b] + i for i in range(3)]
        K[np.ix_(d, d)] += T.T @ k @ T

    RIGID = 1e13
    I_out = WALL_O * WALL_HO**3 / 12
    J_out = rect_J(WALL_HO, WALL_O)
    # spine: two inner walls and the joint wall (8 + 8 + 5) by 39, on the trough floor
    I_sp = 21 * WALL_HI**3 / 12
    J_sp = 2 * rect_J(WALL_HI, 8) + rect_J(WALL_HI, 5) + rect_J(SPINE_W, FLOOR_T)
    for j in range(len(ys) - 1):
        beam((0, j), (0, j + 1), E * I_out, G * J_out)
        beam((6, j), (6, j + 1), E * I_out, G * J_out)
        beam((3, j), (3, j + 1), E * I_sp, G * J_sp)
    for j, y in enumerate(ys):
        for a, b in ((0, 1), (2, 3), (3, 4), (5, 6)):       # wall centre to wall face
            beam((a, j), (b, j), RIGID, RIGID)
        lo = ys[j - 1] if j else y
        hi = ys[j + 1] if j + 1 < len(ys) else y
        trib = (hi - lo) / 2
        # floor strip; a plate bends 1/(1-nu^2) stiffer than a beam of the same section
        t = FLOOR_T if y < TRAY_D else BAY_FLOOR_T
        frac = c.floor_solid if y < TRAY_D else 0.5        # brick bay floor is half vents
        if y > DEPTH - BEAM[0]:
            frac = 0.0                                     # counted in the beam
        EI = E / (1 - 0.38**2) * frac * trib * t**3 / 12
        GJ = G * frac * trib * t**3 / 3
        top = LINTEL[1]
        if c.roof and y < TRAY_D or y <= LINTEL[0] + c.brow and y > LINTEL[0]:
            EI += E / (1 - 0.38**2) * trib * top**3 / 12
            GJ += G * trib * top**3 / 3
        if y == 3.0:                                       # lintel, and any metal bar
            EI += E * LINTEL[0] * top**3 / 12 + (c.front_bar_EI if c.bar_built_in else 0)
        if y == BEAM_Y:
            if c.beam:
                EI += E * BEAM[0] * BEAM[1]**3 / 12
                GJ += G * rect_J(*BEAM)
            EI += c.rear_bar_EI
        for a, b in ((1, 2), (4, 5)):
            beam((a, j), (b, j), EI, GJ)

    # the front frame holds each outer wall upright against the centre post
    j3 = ys.index(3.0)
    area = LINTEL[0] * LINTEL[1] * (1 + c.brow / LINTEL[0]) if not c.roof else LINTEL[1] * TRAY_D
    kc = FRAME_H**2 * c.E * area / BAY_W
    if c.front_bar_EI and c.bar_built_in:
        kc += FRAME_H**2 * 200_000 * 80 / BAY_W            # a 1/8 x 1 in bar
    for side in (0, 6):
        d = [nid[(side, j3)] + 2, nid[(3, j3)] + 2]
        K[np.ix_(d, d)] += kc * np.array([[1, -1], [-1, 1]])
    # A bar held by one screw per wall can't pass a moment into the walls.  It is a
    # beam from outer wall to outer wall that the centre post rests on: 48 EI / L^3.
    if c.front_bar_EI and not c.bar_built_in:
        span = BODY_W - WALL_O
        kb = 48 * c.front_bar_EI / span**3
        d = [nid[(0, j3)], nid[(3, j3)], nid[(6, j3)]]
        K[np.ix_(d, d)] += kb * np.outer([-0.5, 1, -0.5], [-0.5, 1, -0.5])
    # ears
    for side in (0, 6):
        for y, kr in zip(EAR_Y, ROLL_K):
            d = nid[(side, ys.index(y))]
            K[d, d] += 1e12                                # held vertically
            K[d + 2, d + 2] += kr * c.roll

    # loads: half of everything in a bay goes to each side of it
    def at(i, y, grams):
        j = int(np.argmin([abs(v - y) for v in ys]))
        f[nid[(i, j)]] -= grams * G_ACC

    for bay, (io, ii) in enumerate(((1, 2), (5, 4))):
        for y in (20, 163):                                # the machine's feet
            for i in (io, ii):
                at(i, y, c.pcs[bay] * PC_G / 4)
        for i in (io, ii):
            at(i, 264, BRICK_G / 2)
    for j, y in enumerate(ys):
        lo = ys[j - 1] if j else y
        hi = ys[j + 1] if j + 1 < len(ys) else y
        trib = (hi - lo) / 2
        floor = BAY_W * trib * (FLOOR_T if y < TRAY_D else BAY_FLOOR_T) * DENSITY
        for i in (1, 2, 4, 5):
            f[nid[(i, j)]] -= floor / 2 * G_ACC
        for i in (0, 6):
            f[nid[(i, j)]] -= WALL_O * WALL_HO * trib * DENSITY * G_ACC
        f[nid[(3, j)]] -= (21 * WALL_HI + SPINE_W * FLOOR_T) * trib * DENSITY * G_ACC
        f[nid[(3, j)]] -= CABLE_G * trib / DEPTH * G_ACC
    for i in (1, 2, 4, 5):
        at(i, BEAM_Y, BEAM[0] * BEAM[1] * BAY_W * DENSITY / 2)

    u = np.linalg.solve(K, f)
    w = lambda i, y: -u[nid[(i, ys.index(y))]]
    return {"front": w(3, 0.0), "rear": w(3, DEPTH), "edge": max(w(0, DEPTH), w(6, DEPTH))}


STEEL_BAR = 200_000 * 25.4 * 3.175**3 / 12       # 1/8 x 1 in flat bar lying flat

# Bending modulus, MPa.  Short term is the data-sheet figure for a part printed flat.
# Long term is a year under load at about 40 C: 45 % of short term for PETG (D6),
# and assumed 70 % for the fibre-filled grades, which creep much less.  Check a
# data sheet before relying on the last column.
MATERIALS = {"PLA": (3300, None),          # prototypes only: it creeps badly when warm
             "PETG": (2000, 900), "PETG-CF": (2900, 1750), "PET-CF": (5300, 3700)}

CASES = [
    Case("as merged (vented floors, keystone tie)", floor_solid=0.45),
    Case("this change: solid floors, two trays bolted"),
    Case("  ... with one machine pulled", pcs=(1, 0)),
    Case("  ... plus a 40 mm brow over each opening", brow=40),
    Case("  ... plus a full roof over each machine", roof=True),
    Case("  ... plus a steel bar at the lintel, 1 screw/wall", front_bar_EI=STEEL_BAR,
         bar_built_in=False),
    Case("  ... plus a steel bar at the lintel, 2 screws/wall", front_bar_EI=STEEL_BAR),
    Case("steel bars front and rear, no printed beam", front_bar_EI=STEEL_BAR,
         rear_bar_EI=STEEL_BAR, beam=False),
]


def table():
    print(f"{'front-centre sag, mm (short term / long term)':<52}" +
          "".join(f"{m:>14}" for m in MATERIALS))
    for c in CASES:
        row = f"{c.name:<52}"
        for m, (e0, e1) in MATERIALS.items():
            a = solve(replace(c, E=e0))["front"]
            b = f"{solve(replace(c, E=e1))['front']:>5.1f}" if e1 else "    -"
            row += f"{a:>7.1f} /{b}"
        print(row)
    r = solve(CASES[1])
    print(f"\nthis change, PETG short term: front centre {r['front']:.2f}, rear centre "
          f"{r['rear']:.2f}, outer wall rear tip {r['edge']:.2f} mm")
    e = solve(replace(CASES[1], pcs=(0, 0)))
    print(f"bricks in, no machines: front centre {e['front']:.2f} mm, so two machines add "
          f"{r['front'] - e['front']:.2f} mm (PETG) / "
          f"{(r['front'] - e['front']) * 2000 / 3300:.2f} mm (PLA)")


def sweep():
    base = CASES[1]
    print("this change, PETG short term, front-centre sag in mm")
    for label, c in [("as modelled", base),
                     ("ears do not resist roll at all", replace(base, roll=0)),
                     ("ears rigid in roll", replace(base, roll=1e6)),
                     ("no rear beam", replace(base, beam=False)),
                     ("floors still vented", replace(base, floor_solid=0.45)),
                     ("brow 80 mm", replace(base, brow=80))]:
        print(f"  {label:<34}{solve(c)['front']:>6.2f}")


if __name__ == "__main__":
    sweep() if "--sweep" in sys.argv else table()
