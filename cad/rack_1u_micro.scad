// =====================================================================
//  MODULAR 19" MICRO-PC RACK SYSTEM  —  v4
//  1U shelf: two 1-litre micro PCs, front-loading, power bricks in each
//  tray's rear section.  Two printed trays bolt together down the middle;
//  the gap between the machines is an open cable trough (D35).  Mounts on
//  steel rack ears (Penn-Elcom R1206/1U or equivalent) — no printed ear.
//
//  x = 0 at the left rail face, y = 0 at the rack face, z = 0 at the
//  bottom of the U.  Units: millimetres.
//
//  © 2026 Matt Miller and contributors.  Licence: CC BY-NC-SA 4.0
//  SPDX-License-Identifier: CC-BY-NC-SA-4.0
// =====================================================================

/* [Part to render] */
part = "tray_left"; // [tray_left,tray_right,front_lip,rear_stop,fit_joint_left,fit_joint_right,assembly]
show_devices = true;

/* [Rack + steel bracket] */
rack_u      = 1;
u_h         = 44.45;
panel_gap   = 0.8;
panel_t     = 6;
brk_h       = 43.8;    // bracket leg height
brk_row_z   = 9.4;     // lowest hole, up from bracket bottom edge
brk_row_dz  = 23.8;    // vertical spacing of the two hole rows
brk_col_dy  = 110;     // depth spacing of the two hole columns
brk_len     = 139.4;   // bracket web length
brk_t       = 1.5;     // bracket steel thickness
rack_open   = 450.85;  // measured clear width between the front rails (#5)
rack_margin = 2.0;     // minimum clearance per side, across the ear-bolt heads (D28)

/* [Device] */
dev_w = 182;
dev_d = 183;
dev_h = 36;
fit   = 1;
dev_depths = [178, 183]; // machines the rear stop must reach: Dell 7060 Micro, Lenovo Tiny (D32)

/* [Structure] */
wall_o   = 11;    // outer wall — carries the M4 ear-bolt pockets
wall_i   = 8;     // inner wall — carries the lip screw; the right one is half the centre joint
trough_w = 33;    // cable trough between the inner walls; sets the body width (D28, D35)
floor_t  = 3;
tray_d   = 206;
pad_t    = 3;

/* [M4 ear bolts] */
nut_s    = 7.0;   // M4 square nut (DIN 557) across flats; the pocket is sized to it
nut_m    = 3.2;   // nut thickness
nut_clr  = 0.4;   // pocket clearance over nut_s; the diagonal (9.9) can't turn in it
skin_t   = 7.3;   // solid outer skin the bolt passes through
bolt_slot = 4.5;  // M4 clearance slot height
ear_c0   = 22;    // first bracket hole column at mid-travel, from the rack face
ear_travel = 16;  // fore-aft adjustment of the shelf against the bracket

/* [Rear stop] */
stop_h = 8;       // top of the stop face above the tray floor; the stop touches
                  // only this band of the rear face, so any port layout clears it

/* [Brick bay] — the rear section of each tray (D34) */
bb_front = 12;    // open plenum slot at the front of the bay
bb_depth = 82;
bb_rear  = 16;    // rear strip of the bay: the rear beam, printed with the tray (D35)
lead_y   = [4, 39]; // window in each inner wall into the trough, from the bay front
lead_h   = 20;
win_cap  = 4;     // rear beam left over the crown of the trough's cable window
bb_clear = 25;    // bay depth kept clear behind the machines' rear plugs; the
                  // bricks' front edges sit here, located by the strap row

/* [Bricks] — calipered 2026-09-25 (D33); L x W x T, laid crosswise so W runs
   front to back and T stands up */
bricks   = [[107, 46, 29],   // Lenovo 65 W slim
            [128, 66, 23]];  // Dell 90 W
strap_w  = 16;               // velcro strap width; the slots and grooves fit it
strap_y  = 48;               // one slot row, centred on the narrower brick
strap_x  = [30, 70, 110, 150]; // two loops per brick, (30,70) and (110,150)
strap_loop = 40;             // slot pitch of a loop; the groove runs between them
vent_rows = [[15, 22], [59, 32]]; // bay-y start and height of each vent row:
                                  // ahead of and behind the strap row

/* [Centre joint] — the right tray's inner wall bolts to the left tray's joint
   wall: M4 x 16 button heads from inside the right bay, nuts dropped into slots
   in the trough (D35) */
jw       = 5;      // joint wall, the trough's right-hand side
j_y      = [24, 190, 286];  // bolt stations: front, behind the machines, at the rear beam
j_z      = [10, 31];        // a low and a high bolt at each
j_dy     = 4.9;    // the low bolt sits this far ahead of the station, the high one behind
j_bolt_d = 4.5;    // M4 clearance, horizontal
j_cb_d   = 8.4;    // button-head counterbore (7.6 + 0.8)
j_cb_h   = 2.6;    // head (2.2) sits 0.4 below the bay wall, so a machine slides past
j_nut_w  = 7.3;    // nut slot across the flats (7.0 + 0.3): a nut can't turn in it
j_nut_t  = 3.5;    // and through its thickness (3.2 + 0.3)
j_nut_drop = 4.1;  // slot floor below the bolt axis: a hex nut rests on a corner
j_back   = 1.5;    // boss wall behind the nut
j_foot   = 0.6;    // chamfer that keeps elephant's foot out of the joint
trough_tie_y = [60, 120, 266]; // zip-tie anchors along the trough floor

/* [Hardware] */
d_pilot = 2.7;
d_free  = 3.4;

/* [Hidden] */
$fn = 40;
eps = 0.01;

// ---------------------- derived ----------------------
panel_h = rack_u*u_h - panel_gap;
bay_w   = dev_w + 2*fit;
body_w  = 2*bay_w + 2*wall_o + 2*wall_i + trough_w;
seam_l  = wall_o + bay_w + wall_i;
seam_r  = body_w - seam_l;          // the joint plane: left tray up to here, right tray from here
bay_x0  = wall_o;
bay_cx  = bay_x0 + bay_w/2;
wall_ho = 42;                       // outer wall height
wall_hi = floor_t + dev_h;          // inner wall height = device top
open_z0 = floor_t;
open_z1 = floor_t + dev_h + 1.0;
brk_z   = [for (r=[0,1]) (u_h-brk_h)/2 + brk_row_z + r*brk_row_dz];
ret_y   = tray_d-10;                 // stop reaches 175.5-186.5 mm deep machines (D32)
ret_w   = 64;
pad_y0  = tray_d-14;
lip_h     = 5;                          // bar height across the opening
lip_t     = 6;                          // 6 deep: stiff to handle; M3 x 12 screws (D32)
lip_tab_h = 11;                         // taller tabs over the two wall strips
lip_tab_w = 8;
lip_scr_x = [wall_o/2, seam_l-wall_i/2];// tray x of the two lip screws
lip_edge  = wall_i/2;                   // hole centre to lip end, both ends
lip_x0    = lip_scr_x[0] - lip_edge;
lip_len   = seam_l - lip_x0;            // symmetric: same part fits either tray
lip_scr_z = floor_t + lip_tab_h/2;
bb_d    = bb_front + bb_depth + bb_rear;
depth   = tray_d + bb_d;            // overall, front face to back edge
beam_y0 = depth - bb_rear;          // front face of the rear beam
rb_top  = floor_t + 1 + max([for (b=bricks) b[2]]);  // rear beam top, level with the tallest
                                    // brick: the rear stays open above it for air and cables
trough_i = trough_w - jw;           // clear width of the trough
j_boss   = j_nut_t + j_back;        // nut boss, proud of the joint wall into the trough
j_boss_l = 2*(j_dy + j_nut_w/2 + 2.45);
j_pos    = [for (y=j_y) each [[y-j_dy, j_z[0]], [y+j_dy, j_z[1]]]];  // [y, z] of every bolt

module rr(w,h,r=2) { offset(r=r) square([w-2*r,h-2*r],center=true); }
module yprism(x,z,len) { translate([x,-eps,z]) rotate([-90,0,0]) linear_extrude(len) children(); }

// =====================================================================
//  TRAY SIDE  — everything a tray has on its own side of the trough: panel,
//  floor, outer and inner wall, brick bay and its half of the rear beam.
//  The left tray is this plus the spine; the right tray is its mirror image.
// =====================================================================
// One pocket per bracket hole, open to the bay: a square nut slides in from
// inside before the PC does, the bolt comes in from outside through the slot.
// The pocket is nut-height, so the nut's 9.9 mm diagonal can't turn in it; it
// only slides fore-aft with the travel. Every roof is a short bridge. (D29)
ear_y_min = ear_c0 - ear_travel/2 - (nut_s+nut_clr)/2;   // front edge of the front pockets
module ear_pockets() {
  for (z = brk_z, c = [0,1]) {
    y0 = ear_c0 + c*brk_col_dy - ear_travel/2;
    translate([-1, y0-bolt_slot/2, z-bolt_slot/2])
      cube([skin_t+1+eps, ear_travel+bolt_slot, bolt_slot]);            // bolt slot
    translate([skin_t, y0-(nut_s+nut_clr)/2, z-(nut_s+nut_clr)/2])
      cube([wall_o-skin_t+1, ear_travel+nut_s+nut_clr, nut_s+nut_clr]); // square nut
  }
}

module inner_wall_vents(xc=seam_l-wall_i/2, t=wall_i) {
  for (i=[0:2])
    translate([xc, panel_t+55+i*42+15, wall_hi/2-1])
      rotate([0,90,0]) linear_extrude(t+2, center=true) rr(22,30,4);
}

module tray_side() {
  difference() {
    union() {
      cube([seam_l, panel_t, panel_h]);                                  // panel
      translate([0, panel_t, 0]) cube([seam_l, tray_d-panel_t, floor_t]);// floor: solid (D35)
      translate([0, tray_d, 0]) cube([seam_l, bb_d, floor_t+1]);         // brick bay floor
      translate([0, panel_t, 0]) cube([wall_o, depth-panel_t, wall_ho]); // outer wall
      translate([seam_l-wall_i, panel_t, 0])
        cube([wall_i, beam_y0-panel_t, wall_hi]);                        // inner wall
      translate([wall_o, beam_y0, 0])
        cube([seam_l-wall_o, bb_rear, rb_top]);                          // rear beam (D35)
      translate([bay_cx-ret_w/2, pad_y0, floor_t])
        cube([ret_w, tray_d-pad_y0, pad_t]);                             // rear-stop pad
    }
    yprism(bay_x0+bay_w/2, (open_z0+open_z1)/2, panel_t+2*eps)
      rr(bay_w, open_z1-open_z0, 2);                                     // PC face opening
    ear_pockets();
    for (x=lip_scr_x)                                                    // front lip pilots
      translate([x, -eps, lip_scr_z]) rotate([-90,0,0])                  // outer stops short
        cylinder(d=d_pilot, h=(x < wall_o) ? ear_y_min-1 : 9);           // of the ear pocket
    for (dx=[-20,20])                                                    // rear stop
      translate([bay_cx+dx, ret_y, 0.6]) cylinder(d=d_pilot, h=floor_t+pad_t);  // M3 x 8 tip clears
    inner_wall_vents();
    translate([0, tray_d, 0]) brick_bay_cuts();
  }
}

// Brick bay (D33, D34), in bay coordinates: y = 0 at the back of the PC section.
module brick_bay_cuts() {
  translate([wall_o+8, 2, -eps]) cube([seam_l-wall_o-30, bb_front-4, floor_t+2]); // plenum slot
  for (x=strap_x)                                          // velcro strap slots, one
    translate([x, strap_y, -eps]) linear_extrude(floor_t+2) rr(5,strap_w,2); // row (D33)
  for (x0=[strap_x[0], strap_x[2]])                        // strap recessed under the
    translate([x0, strap_y-strap_w/2, -eps]) cube([strap_loop, strap_w, 2+eps]); // floor
  for (i=[0:2], r=vent_rows)                               // vent grid: a row each side
    translate([wall_o+26+i*52, r[0]+r[1]/2, -eps])         // of the strap row
      linear_extrude(floor_t+2) rr(40,r[1],4);
  translate([seam_l-wall_i-1, lead_y[0], floor_t+1])       // lead window into the trough
    cube([wall_i+2, lead_y[1]-lead_y[0], lead_h]);
  for (y=[30,60,90]) {                                     // zip-tie anchors: slot
    for (x=[170,186])                                      // pairs, strap recessed
      translate([x, y, -eps]) linear_extrude(floor_t+2) square([2.2,5],center=true);
    translate([170, y-2.5, -eps]) cube([16, 5, 1.6]);      // in an underside groove
  }
}

// =====================================================================
//  SPINE  (left tray only; D35). The gap between the two machines: a blank
//  centre face, a floor, and the joint wall the right tray bolts to. Open on
//  top, it is a trough for cable slack. The rear beam crosses it as an arch
//  over a cable window, so the beam still runs unbroken across the shelf.
// =====================================================================
module spine() {
  translate([seam_l, 0, 0]) cube([trough_w, panel_t, panel_h]);               // centre face
  translate([seam_l, panel_t, 0]) cube([trough_w, tray_d-panel_t, floor_t]);  // trough floor
  translate([seam_l, tray_d, 0]) cube([trough_w, bb_d, floor_t+1]);
  translate([seam_r-jw, panel_t, 0]) cube([jw, beam_y0-panel_t, wall_hi]);    // joint wall
  for (y=j_y)                                                                 // nut bosses
    translate([seam_r-jw-j_boss, y-j_boss_l/2, 0]) cube([j_boss, j_boss_l, wall_hi]);
  translate([seam_l, beam_y0, 0]) difference() {                              // rear beam, with
    cube([trough_w, bb_rear, rb_top]);                                        // the cable window:
    zs = rb_top - win_cap - trough_i/2;                                       // 45-degree arch,
    translate([0, bb_rear+eps, 0]) rotate([90,0,0]) linear_extrude(bb_rear+2*eps) // prints
      polygon([[0,floor_t+1],[trough_i,floor_t+1],[trough_i,zs],[trough_i/2,zs+trough_i/2],[0,zs]]); // unsupported
  }
}

// Bolt holes through the joint: boss, joint wall, right inner wall; counterbored
// from the right bay. The same cut is taken from both trays, so they line up.
module joint_bolts() {
  for (p=j_pos) translate([0, p[0], p[1]]) rotate([0,90,0]) {
    translate([0,0,seam_r-jw-j_boss-1]) cylinder(d=j_bolt_d, h=jw+j_boss+wall_i+2);
    translate([0,0,seam_r+wall_i-j_cb_h]) cylinder(d=j_cb_d, h=j_cb_h+1);
  }
}
// Nut slots, open at the top of the boss: the nut drops in and can't turn.
module joint_nut_slots() {
  for (p=j_pos) translate([seam_r-jw-j_nut_t, p[0]-j_nut_w/2, p[1]-j_nut_drop])
    cube([j_nut_t, j_nut_w, wall_hi-p[1]+j_nut_drop+eps]);
}
// Both trays stand on the bed along the joint: chamfer the bottom edge of each, and
// the front edge where the seam shows on the face.
module joint_relief() {
  translate([seam_r, -1, 0]) rotate([-90,0,0]) linear_extrude(depth+2)
    polygon([[-j_foot,eps],[j_foot,eps],[0,-j_foot]]);
  translate([seam_r, 0, -1]) linear_extrude(panel_h+2)
    polygon([[-j_foot,-eps],[j_foot,-eps],[0,j_foot]]);
}

module tray_left() {
  difference() {
    union() { tray_side(); spine(); }
    inner_wall_vents(seam_r-jw/2, jw);                         // right bay's vents reach the trough
    translate([seam_r-jw-1, tray_d+lead_y[0], floor_t+1])      // and its lead window
      cube([jw+2, lead_y[1]-lead_y[0], lead_h]);
    joint_bolts();
    joint_nut_slots();
    joint_relief();
    for (y=trough_tie_y) {                                     // zip-tie anchors in the trough
      for (dx=[-6,6])
        translate([seam_l+trough_i/2+dx, y, -eps]) linear_extrude(floor_t+2) square([2.2,5],center=true);
      translate([seam_l+trough_i/2-6, y-2.5, -eps]) cube([12, 5, 1.6]);
    }
  }
}

module tray_right() {
  difference() {
    translate([body_w,0,0]) mirror([1,0,0]) tray_side();
    joint_bolts();
    joint_relief();
  }
}

// =====================================================================
//  FRONT LIP  (removable forward stop, sits on the panel face)
// =====================================================================
module front_lip() {
  difference() {
    union() {
      cube([lip_len, lip_t, lip_h]);
      cube([lip_tab_w, lip_t, lip_tab_h]);
      translate([lip_len-lip_tab_w, 0, 0]) cube([lip_tab_w, lip_t, lip_tab_h]);
    }
    for (x=[lip_edge, lip_len-lip_edge])                 // M3 pan head, no countersink
      translate([x, -eps, lip_tab_h/2]) rotate([-90,0,0]) cylinder(d=d_free, h=lip_t+2*eps);
  }
}

// =====================================================================
//  REAR STOP
// =====================================================================
module stop_profile() {             // a low curb: catches only the bottom edge
  polygon([[0,0],[26,0],[26,pad_t],[5,pad_t],[5,stop_h-pad_t],[0,stop_h-pad_t]]);
}
module rear_stop() {
  difference() {
    rotate([0,0,90]) rotate([90,0,0]) linear_extrude(ret_w) stop_profile();
    for (dx=[-20,20])
      translate([ret_w/2+dx,15,-1]) hull() for(s=[-1,1])
        translate([0,s*5.5,0]) cylinder(d=d_free,h=pad_t+2);
  }
}

// =====================================================================
//  FIT TEST  — the middle bolt station cut out of each tray: prints in a few
//  minutes and checks the nut slots, the counterbores and that the holes meet.
// =====================================================================
fit_y0 = j_y[1] - 14;
fit_x0 = [seam_r-jw-j_boss-3, seam_r];
module fit_joint_left()  intersection() { tray_left();
  translate([fit_x0[0], fit_y0, 0]) cube([jw+j_boss+3, 28, wall_hi]); }
module fit_joint_right() intersection() { tray_right();
  translate([fit_x0[1], fit_y0, 0]) cube([wall_i+6, 28, wall_hi]); }

// =====================================================================
//  ASSEMBLY
// =====================================================================
module ghost(x0) { %translate([x0+fit, 0, floor_t]) cube([dev_w,dev_d,dev_h]); }  // against the lip
module steel_ear(x, mir) {
  translate([x,0,(u_h-brk_h)/2]) mirror([mir,0,0]) %union() {
    cube([brk_t, brk_len, brk_h]);
    translate([-20,0,0]) cube([20, brk_t, brk_h]);
  }
}
module assembly() {
  tray_left(); tray_right();
  translate([lip_x0, -lip_t, floor_t]) front_lip();
  translate([body_w-lip_x0-lip_len, -lip_t, floor_t]) front_lip();
  for (cx=[bay_cx, body_w-bay_cx])
    translate([cx-ret_w/2, dev_d, floor_t+pad_t]) rear_stop();
  steel_ear(-brk_t,0); steel_ear(body_w+brk_t,1);
  if (show_devices) { ghost(bay_x0); ghost(body_w-bay_x0-bay_w); }
}

// ---------------------- render ----------------------
// Each part in its print orientation. build.sh exports these; tests/run.sh
// checks them for unsupported overhangs (D31).
module printed(p) {
  if      (p=="tray_left")   tray_left();
  else if (p=="tray_right")  tray_right();
  else if (p=="front_lip")   translate([0, lip_tab_h, 0]) rotate([90,0,0]) front_lip();  // face down
  else if (p=="rear_stop")   rear_stop();
  else if (p=="fit_joint_left")  translate([-fit_x0[0], -fit_y0, 0]) fit_joint_left();
  else if (p=="fit_joint_right") translate([-fit_x0[1], -fit_y0, 0]) fit_joint_right();
}
if      (part=="none")     { }                 // used by tests/run.sh
else if (part=="assembly") assembly();
else                       printed(part);
