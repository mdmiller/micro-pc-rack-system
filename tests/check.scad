// Geometry checks. Run via tests/run.sh, not directly.
// Each test renders an intersection; the runner measures its volume.
include <../cad/rack_1u_micro.scad>
test = "";

// Machines sit where the front lip holds them: front face at y = 0 (D32).
module dev(x0){ translate([x0+fit,0,floor_t]) cube([dev_w,dev_d,dev_h]); }
module devL(){ dev(bay_x0); }
module devR(){ dev(body_w-bay_x0-bay_w); }
module corrL(){ hull(){ devL(); translate([0,-260,0]) devL(); } }   // pull-out path
module corrR(){ hull(){ devR(); translate([0,-260,0]) devR(); } }
lipLx = lip_x0;  lipRx = body_w - lip_x0 - lip_len;
module lipL(){ translate([lipLx,-lip_t,floor_t]) front_lip(); }
module lipR(){ translate([lipRx,-lip_t,floor_t]) front_lip(); }
module stopL(d=dev_d){ translate([bay_cx-ret_w/2,d,floor_t+pad_t]) rear_stop(); }
module stopR(d=dev_d){ translate([body_w-bay_cx-ret_w/2,d,floor_t+pad_t]) rear_stop(); }
module trays(){ tray_left(); tray_right(); }
// thin rods down each lip hole *as placed*: they must pass cleanly into the pilots
module lipRods(x0){ for(h=[lip_edge, lip_len-lip_edge])
  translate([x0+h,0.5,lip_scr_z]) rotate([-90,0,0]) cylinder(d=2.0,h=5); }
// voids modelled as solids, so void-vs-void contact can be measured
module outerPilot(){ translate([lip_scr_x[0],-eps,lip_scr_z]) rotate([-90,0,0]) cylinder(d=d_pilot,h=ear_y_min-1); }
module openingAboveLip(){ translate([bay_x0,-10,floor_t+lip_h]) cube([bay_w,10,dev_h]); }
// M4 x 12 button head on the 1.5 mm steel web: shank x -1.5..10.5, square nut
// (DIN 557) skin_t..skin_t+nut_m. 'ins' sweeps the nut in from the bay, which is
// the only way it can get there. Checked at both ends of travel, all 4 holes.
module xcyl(d,x0,x1,fn=40){ translate([x0,0,0]) rotate([0,90,0]) cylinder(d=d,h=x1-x0,$fn=fn); }
module sqnut(x0) translate([x0, -nut_s/2, -nut_s/2]) cube([nut_m, nut_s, nut_s]);
module m4hw(ins){
  xcyl(4,-brk_t,-brk_t+12);
  if (ins) hull(){ sqnut(skin_t); sqnut(wall_o+2); } else sqnut(skin_t);
}
module m4all(ins,past=0){ for(z=brk_z, c=[0,1], e=[-1,1])
  translate([0, ear_c0+c*brk_col_dy+e*(ear_travel/2+past), z]) m4hw(ins); }

if (test=="tray_lip_L")       intersection(){ tray_left();  lipL(); }
if (test=="tray_lip_R")       intersection(){ tray_right(); lipR(); }
if (test=="tray_stop_L")      intersection(){ tray_left();  stopL(); }
if (test=="tray_stop_R")      intersection(){ tray_right(); stopR(); }
if (test=="tray_device_L")    intersection(){ tray_left();  devL(); }
if (test=="tray_device_R")    intersection(){ tray_right(); devR(); }
if (test=="pullout_L")        intersection(){ tray_left();  corrL(); }
if (test=="pullout_R")        intersection(){ union(){ tray_right(); jointHeads(); } corrR(); } // past the joint bolts
if (test=="lip_blocks_L")     intersection(){ lipL(); corrL(); }
if (test=="lip_blocks_R")     intersection(){ lipR(); corrR(); }
if (test=="lip_holes_L")      intersection(){ tray_left();  lipRods(lipLx); }
if (test=="lip_holes_R")      intersection(){ tray_right(); lipRods(lipRx); }
if (test=="pilot_vs_pocket")  intersection(){ outerPilot(); ear_pockets(); }
if (test=="lip_clear_of_face")intersection(){ lipL(); openingAboveLip(); }
if (test=="m4_hw_seated")     intersection(){ tray_left(); m4all(false); }
if (test=="m4_hw_insertable") intersection(){ tray_left(); m4all(true); }
if (test=="m4_past_travel")   intersection(){ tray_left(); m4all(false, 4); } // must hit
// the nut can't spin: its full turning circle (the 9.9 mm diagonal) must hit wall
module nutSpin() for(z=brk_z, c=[0,1], e=[-1,1])
  translate([skin_t, ear_c0+c*brk_col_dy+e*ear_travel/2, z]) rotate([0,90,0]) cylinder(d=nut_s*sqrt(2), h=nut_m);
if (test=="m4_nut_cannot_spin") intersection(){ tray_left(); nutSpin(); }
// rear stop band
module rearFaceAbove(){ translate([bay_x0+fit,dev_d,floor_t+stop_h]) cube([dev_w,1,dev_h-stop_h]); }
module rearFaceBand(){  translate([bay_x0+fit,dev_d,floor_t]) cube([dev_w,1,stop_h]); }
if (test=="rear_face_open_L") intersection(){ stopL(); rearFaceAbove(); }
if (test=="stop_meets_face_L")intersection(){ stopL(); rearFaceBand(); }

// Screw cores are 2.6 mm: inside a 2.7 pilot they measure zero, but a tip that runs
// past the pilot bottom into the skin below shows up above the 2 mm3 threshold.
// M3 x 8 (the BOM screw) plus 0.5 mm, so the tip still clears if the 3 mm foot prints thin
module stopRods(cx){ for(dx=[-20,20]) translate([cx+dx,ret_y,floor_t+2*pad_t-8.5]) cylinder(d=2.6,h=8.5); }
if (test=="stop_screws_L")    intersection(){ tray_left();  stopRods(bay_cx); }
if (test=="stop_screws_R")    intersection(){ tray_right(); stopRods(body_w-bay_cx); }
// Rack width (D28): with the steel webs and M4 button heads (ISO 7380: 7.6 mm x 2.2 mm)
// fitted, the shelf must clear the measured rail opening by rack_margin each side.
module earHeads(){ for (s=[0,1], z=brk_z, c=[0,1])
  translate([s==0 ? -brk_t : body_w+brk_t, ear_c0+c*brk_col_dy, z]) rotate([0,s==0?-90:90,0]) cylinder(d=7.6, h=2.2); }
module outsideEnvelope(){ half=rack_open/2-rack_margin;
  translate([body_w/2-half-50,-10,-10]) cube([50,260,70]); translate([body_w/2+half,-10,-10]) cube([50,260,70]); }
if (test=="rack_width_margin") intersection(){ union(){ trays(); earHeads(); } outsideEnvelope(); }
// #15 fixes (D30)
// plastic between the plenum slot and the strap slots must be solid
if (test=="bb_plenum_velcro_rib") intersection(){ tray_left(); for (x=strap_x)
  translate([x-2.5, tray_d+10, 0]) cube([5, 2.5, floor_t+1]); }
// the velcro strap path under the floor is recessed (clear up to z 1.8)
if (test=="velcro_groove_clear") intersection(){ tray_left(); for (x0=[strap_x[0],strap_x[2]])
  translate([x0+3, tray_d+strap_y-strap_w/2+0.5, 0]) cube([strap_loop-6, strap_w-1, 1.8]); }
// Bricks (D33): each brick, laid crosswise with its front edge bb_clear back, must
// clear the bay's lips, and the strap band must fall wholly within its footprint
// (the strap goes over the brick, so a band past its edge holds nothing).
module brick(i) translate([wall_o+1, tray_d+bb_clear, floor_t+1]) cube(bricks[i]);
module strapBand() translate([0, tray_d+strap_y-strap_w/2, floor_t+1]) cube([seam_l, strap_w, 1]);
for (i=[0:len(bricks)-1]) {
  if (test==str("brick_in_bay_",i))     intersection(){ tray_left(); brick(i); }
  if (test==str("strap_under_brick_",i)) difference(){ strapBand();
    translate([-1, tray_d+bb_clear, floor_t]) cube([seam_l+2, bricks[i][1], 3]); }
}
// ---------------------------------------------------------------------------
// Unsupported overhangs in print orientation (D31). Each part is sliced every
// ov_dz; material not within 45 deg of the slice below is unsupported. An
// opening of ov_open removes slivers narrower than 2*ov_open (the caps of small
// horizontal holes, which bridge trivially). Each slice is extruded ov_h tall so
// the runner's volume threshold sees small areas. Everything left must sit in
// that part's allow-list: bridges that print as bridges, and the features that
// need support in this orientation. A new overhang anywhere else fails.
ov_dz = 0.4; ov_open = 1.3; ov_h = 5;
module ovSlice(z) projection(cut=true) translate([0,0,-z]) children();
module unsupported(H) for (i=[1:ceil(H/ov_dz)]) {
  z = (i+0.5)*ov_dz;
  translate([0,0,i*ov_dz]) linear_extrude(ov_h)
    offset(r=ov_open) offset(delta=-ov_open)
      difference(){ ovSlice(z) children(); offset(r=ov_dz+0.05) ovSlice(z-ov_dz) children(); }
}
ovH = [["tray_left",panel_h],["tray_right",panel_h],["front_lip",lip_t],["rear_stop",stop_h],
       ["fit_joint_left",wall_hi],["fit_joint_right",wall_hi]];
function ovHeight(p) = ovH[search([p],ovH)[0]][1];
// Allow-lists, in each part's print coordinates. Every box reaches ov_h + 1 above
// its band so it covers the measuring extrusion.
module ovVentRoofs(x0, t) for (i=[0:2])                    // wall vent roofs: bridges
  translate([x0-1, panel_t+55+i*42+15-16, wall_hi/2-1+11-5]) cube([t+2, 32, 5+ov_h+2]);
module ovLeadRoof(x0, t)                                   // lead window roof: bridge
  translate([x0-1, tray_d+lead_y[0]-1, floor_t+lead_h]) cube([t+2, lead_y[1]-lead_y[0]+2, ov_h+3]);
module ovSideAllow() {                                     // tray_side(); mirrored for the right tray
  translate([bay_x0-1, -1, open_z1-1]) cube([bay_w+2, panel_t+2, panel_h-open_z1+ov_h+3]); // strip over the opening: NEEDS SUPPORT
  for (z=brk_z, c=[0,1]) { y0 = ear_c0+c*brk_col_dy-ear_travel/2;                        // ear-bolt pocket + slot roofs: bridges
    translate([-1, y0-(nut_s+nut_clr)/2-1, z]) cube([wall_o+2, ear_travel+nut_s+nut_clr+2, (nut_s+nut_clr)/2+ov_h+2]); }
  ovVentRoofs(seam_l-wall_i, wall_i);
  ovLeadRoof(seam_l-wall_i, wall_i);
  translate([0, tray_d, 0]) {                                                             // brick bay:
    for (x0=[strap_x[0],strap_x[2]]) translate([x0-1, strap_y-strap_w/2-1, 1])            // velcro groove roofs: bridges
      cube([strap_loop+2, strap_w+2, 1+ov_h+2]);
    for (y=[30,60,90]) translate([169, y-3.5, 0.6]) cube([18, 7, 1+ov_h+2]);              // zip-tie groove roofs: bridges
  }
}
module ovJointAllow() for (p=j_pos)                        // joint bolt holes and counterbores: bridges <= 8.4
  translate([seam_r-jw-j_boss-1, p[0]-j_cb_d/2-1, p[1]]) cube([jw+j_boss+wall_i+2, j_cb_d+2, j_cb_d/2+ov_h+2]);
module ovAllow(p) {
  if (p=="tray_left") { ovSideAllow(); ovJointAllow();
    ovVentRoofs(seam_r-jw, jw); ovLeadRoof(seam_r-jw, jw);
    for (y=trough_tie_y) translate([seam_l+trough_i/2-7, y-3.5, 0.6]) cube([14, 7, 1+ov_h+2]); } // trough zip-tie grooves: bridges
  if (p=="tray_right") { translate([body_w,0,0]) mirror([1,0,0]) ovSideAllow(); ovJointAllow(); }
  if (p=="fit_joint_left")  translate([-fit_x0[0], -fit_y0, 0]) ovJointAllow();
  if (p=="fit_joint_right") translate([-fit_x0[1], -fit_y0, 0]) ovJointAllow();
}
module ovCheck(p) difference(){ unsupported(ovHeight(p)+1) printed(p); ovAllow(p); }
for (p=[for (e=ovH) e[0]])
  if (test==str("ov_",p)) ovCheck(p);
// control: with no allow-list the strip over the PC opening must be caught
if (test=="ov_control_lintel") unsupported(ovHeight("tray_left")+1) printed("tray_left");
// debugging: -D 'test="ov_raw"' -D 'ov_part="tray_left"' exports everything flagged
ov_part = "tray_left";
if (test=="ov_raw") unsupported(ovHeight(ov_part)+1) printed(ov_part);

// ---------------------------------------------------------------------------
// D32
// The rear stop must set snug against every machine in dev_depths: with the stop's
// face at that depth, an M3 through each pad pilot must pass cleanly through its slot.
module stopPilotRods() for (dx=[-20,20]) translate([bay_cx+dx, ret_y, 0]) cylinder(d=3.0, h=20);
for (k=[0:len(dev_depths)-1])
  if (test==str("stop_reaches_", k)) intersection(){ stopL(dev_depths[k]); stopPilotRods(); }
// Front lip screws: M3 x 12 pan heads on the lip face, 2.6 mm cores (+0.5 margin) must
// sit inside the tray pilots without reaching their bottoms.
module lipScrews(x0) for(h=[lip_edge, lip_len-lip_edge])
  translate([x0+h,-lip_t,lip_scr_z]) rotate([-90,0,0]) cylinder(d=2.6,h=12.5);
if (test=="lip_screws_L") intersection(){ tray_left();  lipScrews(lipLx); }
if (test=="lip_screws_R") intersection(){ tray_right(); lipScrews(lipRx); }
// ---------------------------------------------------------------------------
// D34 / D35: the brick bay and the rear beam are part of each tray.
if (test=="bay_spine")    intersection(){ tray_left();
  translate([seam_l-wall_i+0.5, tray_d-10, floor_t+1+lead_h+1]) cube([wall_i-1, bb_d-bb_rear+10-0.5, wall_hi-floor_t-lead_h-3]); }
// lead windows: the left bay's through its inner wall, the right bay's through its
// inner wall and the joint wall
if (test=="lead_window")  intersection(){ trays(); for (x=[seam_l-wall_i-1, seam_r-jw-1])
  translate([x, tray_d+lead_y[0]+1, floor_t+2]) cube([(x<seam_l ? wall_i : jw+wall_i)+2, lead_y[1]-lead_y[0]-2, lead_h-2]); }
// the rear stays open above the beam, between the outer walls, for air and cables
if (test=="rear_open")    intersection(){ trays();
  translate([wall_o+0.5, beam_y0+0.1, rb_top+0.1]) cube([body_w-2*wall_o-1, bb_rear+5, u_h-rb_top]); }

// ---------------------------------------------------------------------------
// D35: two trays bolted through the centre joint; the trough between the machines.
// M4 x 16 button head (ISO 7380: 7.6 x 2.2) seated in its counterbore, and its nut.
// The nut is a hex (7.0 across flats, 8.08 across corners, 3.2 thick), flats upright.
module xhex(af, t) rotate([0,90,0]) cylinder(d=af/cos(30), h=t, $fn=6);   // corners up and down
module jointShanks() for (p=j_pos) translate([seam_r+wall_i-j_cb_h-16, p[0], p[1]]) xcyl(4, 0, 16);
module jointHeads()  for (p=j_pos) translate([seam_r+wall_i-j_cb_h, p[0], p[1]]) xcyl(7.6, 0, 2.2);
module jointNut(p, lift=0) translate([seam_r-jw-3.2, p[0], p[1]+lift]) xhex(7.0, 3.2);
if (test=="tray_tray")          intersection(){ tray_left(); tray_right(); }
// the two mating faces meet: moved 0.3 mm together they overlap along the whole joint
if (test=="joint_faces_meet")   intersection(){ tray_left(); translate([-0.3,0,0]) tray_right(); }
if (test=="joint_hw_seated")    intersection(){ trays(); union(){ jointShanks(); jointHeads(); for (p=j_pos) jointNut(p); } }
// each nut drops in from above the wall, which is the only way it can get there
if (test=="joint_nut_insertable") intersection(){ tray_left(); for (p=j_pos) hull(){ jointNut(p); jointNut(p, wall_hi-p[1]+6); } }
// and can't turn once there: its corner circle must hit the slot walls
if (test=="joint_nut_cannot_spin") intersection(){ tray_left();
  for (p=j_pos) translate([seam_r-jw-3.2, p[0], p[1]+0.5]) xcyl(8.08, 0, 3.2); }
// no head stands proud of the bay wall, where a machine slides past
if (test=="joint_heads_flush")  intersection(){ jointHeads(); translate([seam_r+wall_i, 0, 0]) cube([10, depth, u_h]); }
// a hex key reaches every head along its axis, from inside the right bay
if (test=="joint_driver_path")  intersection(){ tray_right();
  for (p=j_pos) translate([seam_r+wall_i-j_cb_h, p[0], p[1]]) xcyl(5, 0, 150); }
// the bolt reaches right through the nut
if (test=="joint_bolt_engages") difference(){ for (p=j_pos) translate([seam_r-jw-3.2, p[0], p[1]]) xcyl(3, 0, 3.2); jointShanks(); }
// Void against void: the joint's holes, counterbores and nut slots must not run into
// any other hole. Each is grown 1.5 mm, so this also keeps that much plastic between.
module jointVoids() minkowski(){ union(){ joint_bolts(); joint_nut_slots(); } sphere(r=1.5, $fn=12); }
module otherVoids() {
  for (m=[0,1]) translate([m*body_w,0,0]) mirror([m,0,0]) {
    inner_wall_vents();
    translate([0, tray_d, 0]) brick_bay_cuts();
    for (x=lip_scr_x) translate([x, -eps, lip_scr_z]) rotate([-90,0,0]) cylinder(d=d_pilot, h=9);
    for (dx=[-20,20]) translate([bay_cx+dx, ret_y, 0.6]) cylinder(d=d_pilot, h=floor_t+pad_t);
  }
  inner_wall_vents(seam_r-jw/2, jw);
  translate([seam_r-jw-1, tray_d+lead_y[0], floor_t+1]) cube([jw+2, lead_y[1]-lead_y[0], lead_h]);
  for (y=trough_tie_y) translate([seam_l+trough_i/2-6, y-2.5, -eps]) cube([12, 5, floor_t+2]);
}
if (test=="joint_voids")        intersection(){ jointVoids(); otherVoids(); }
// every bolt has solid plastic round it in both walls (a ring 1.5 mm outside each hole)
module jointRings() for (p=j_pos) translate([0, p[0], p[1]]) difference(){
  xcyl(j_bolt_d+3, seam_r-jw+0.7, seam_r+wall_i-j_cb_h-0.1); xcyl(j_bolt_d+0.2, seam_r-jw-1, seam_r+wall_i); }
if (test=="joint_rings_solid")  difference(){ jointRings(); trays(); }
// The rear beam runs unbroken across the trough: at least 3 mm of it over the cable
// window's crown, and the floor under the window, must be solid from bay to bay.
module chordBox(z0, z1) translate([seam_l-wall_i-10, beam_y0+1, z0]) cube([trough_w+2*wall_i+20, bb_rear-2, z1-z0]);
if (test=="rear_beam_span")     difference(){ union(){ chordBox(rb_top-3, rb_top-0.5); chordBox(1, floor_t+0.5); } trays(); }
// the cable window is open across its width, and tall enough at its middle for an
// RJ45 boot (14 x 16)
if (test=="cable_window_open")  intersection(){ trays();
  translate([seam_l+1, beam_y0-1, floor_t+1.5]) cube([trough_i-2, bb_rear+2, 10]); }
if (test=="cable_window_boot")  intersection(){ trays();
  translate([seam_l+trough_i/2-7, beam_y0-1, floor_t+1.5]) cube([14, bb_rear+2, 16]); }
// the trough is clear from the centre face to the rear beam: 22 mm wide beside the
// nut bosses, the full height of the walls
if (test=="trough_clear")       intersection(){ trays();
  translate([seam_l+0.5, panel_t+1, floor_t+1.5]) cube([22, beam_y0-panel_t-2, u_h]); }
// Each tray fits the H3C's plate (330 x 320) with 5 mm to spare all round, turned so
// its depth runs along the 330 mm axis.
module bedOutside(){ difference(){ translate([-500,-500,-1]) cube([1500,1500,100]); translate([5,5,-2]) cube([330-10,320-10,200]); } }
if (test=="fits_bed_L") intersection(){ bedOutside(); translate([5+depth, 5, 0]) rotate([0,0,90]) printed("tray_left"); }
if (test=="fits_bed_R") intersection(){ bedOutside(); translate([5+depth, 5-seam_r, 0]) rotate([0,0,90]) printed("tray_right"); }
