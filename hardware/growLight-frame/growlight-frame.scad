// Automato growLight – 2x2 hengeramme / hanging frame (parametric)
// Koordinater / coordinates (print orientation):
//   z=0      = oppheng-siden (hanger side), ligger på printbed
//   z=T      = baksiden av PCB-ene ligger mot denne flaten (PCB back rests here)
//   +z       = LED-siden av PCB-ene (LED side). Sett ramma opp-ned (LED ned) ved montering.
//   x,y      = sett forfra på PCB-en (KiCad front view, y opp), PCB 0 har hjørne i (0,0)
// part: "assembly" | "upper" | "lower" | "splice" | "full"

part = "assembly";

/* ---------- PCB (fra KiCad / from KiCad) ---------- */
bd        = 100;     // board size (square)
pcb_t     = 1.6;     // PCB thickness  <-- parameter
hole_d    = 6;       // mounting hole dia
hole_x    = [15, 83];// from left edge
hole_y    = [15, 88];// from bottom edge (KiCad: 85 and 12 from top, 100-85=15, 100-12=88)
n_cols    = 2;
n_rows    = 2;
gap       = 8;       // spacing between boards (5–10)

/* ---------- Ramme / frame ---------- */
T         = 6;       // plate thickness (>=2 mm walls)
bw        = 12;      // bar width
pad_d     = 13;      // pad around each hole
peg_clear = 0.4;     // peg = hole_d - peg_clear
peg_h     = pcb_t - 0.2;   // peg sticks through PCB, 0.2 mm short so washer clamps the PCB
pilot_d   = 2.6;     // M3 self-tapping pilot
pilot_len = 6;       // depth from peg tip (M3x6 + 0.8 washer)
corner_r  = 2;

/* ---------- Oppheng / hanging ---------- */
rail_w    = 24;      // top rail width (y)
rail_T    = 9;       // top rail thickness
hang_d    = 6.5;     // M6 eye bolt clearance
slot_len  = 22;      // short slot along x
rail_hole_dx = 45;   // eye bolt holes at centre +/- this
ear_r     = 9;       // bottom ears radius
ear_on    = true;    // lower ears (for horizontal / LED-down hanging, 4 points)

/* ---------- Deling / split ---------- */
split_on  = true;
// splice plates joining lower/upper half
sp_w = 22; sp_l = 24; sp_t = 4;
screw_d = 3.4; nut_af = 5.5+0.4; nut_depth = 2.6;
$fn = 48;

pitch = bd + gap;
function hx(c,k) = c*pitch + hole_x[k];
function hy(r,k) = r*pitch + hole_y[k];
grid_w = n_cols*bd + (n_cols-1)*gap;
grid_h = n_rows*bd + (n_rows-1)*gap;
xmin = hx(0,0)-bw/2;  xmax = hx(n_cols-1,1)+bw/2;
ymin = hy(0,0)-bw/2;
rail_y0 = grid_h + 0.5;
rail_y1 = rail_y0 + rail_w;
xc = (xmin+xmax)/2;
split_y = (n_rows>1) ? bd + gap/2 : -1000;   // split between row 0 and row 1
// splice screw positions (relative to each vertical bar x)
function sp_pts(x) = [for (dx=[-5,5]) for (yy=[split_y-6, split_y+6]) [x+dx, yy]];

module holes_each() { for (c=[0:n_cols-1]) for (r=[0:n_rows-1]) for (i=[0,1]) for (j=[0,1])
    translate([hx(c,i), hy(r,j)]) children(); }

module plate2d() {
  offset(r=corner_r) offset(delta=-corner_r) union() {
    // horizontal bars at hole rows (full width)
    for (r=[0:n_rows-1]) for (j=[0,1]) translate([xmin, hy(r,j)-bw/2]) square([xmax-xmin, bw]);
    // vertical bars at hole columns, from bottom bar up to top of grid (rail joined below)
    for (c=[0:n_cols-1]) for (i=[0,1]) translate([hx(c,i)-bw/2, ymin]) square([bw, rail_y0 - ymin + 1]);
    holes_each() circle(d=pad_d);
    // widened pads where splice plates sit
    if (n_rows>1) for (c=[0:n_cols-1]) for (i=[0,1])
      translate([hx(c,i)-sp_w/2, split_y-sp_l/2]) square([sp_w, sp_l]);
    // lower ears
    if (ear_on) for (x=[hx(0,0), hx(n_cols-1,1)]) hull() {
      translate([x, ymin-ear_r+3]) circle(r=ear_r);
      translate([x-bw/2, ymin]) square([bw,1]);
    }
  }
}

module rail2d() { translate([xmin, rail_y0]) square([xmax-xmin, rail_w]); }

module hang_holes2d() {
  for (s=[-1,1]) translate([xc + s*rail_hole_dx, (rail_y0+rail_y1)/2]) circle(d=hang_d);
  // short slot
  hull() for (s=[-1,1]) translate([xc + s*(slot_len-hang_d)/2, (rail_y0+rail_y1)/2]) circle(d=hang_d);
}

module hex(af, h) { cylinder(d=af/cos(30), h=h, $fn=6); }

module frame_full() {
  difference() {
    union() {
      linear_extrude(T) plate2d();
      // rail (thicker), rounded
      linear_extrude(rail_T) offset(r=corner_r) offset(delta=-corner_r) rail2d();
      // pegs
      holes_each() translate([0,0,T-0.01]) cylinder(d1=hole_d-peg_clear, d2=hole_d-peg_clear-0.6, h=peg_h+0.01);
    }
    // M6 hang holes + slot
    translate([0,0,-1]) linear_extrude(rail_T+2) hang_holes2d();
    // ear holes
    if (ear_on) for (x=[hx(0,0), hx(n_cols-1,1)])
      translate([x, ymin-ear_r+3, -1]) cylinder(d=hang_d, h=T+2);
    // M3 pilot holes in pegs
    holes_each() translate([0,0,T+peg_h-pilot_len]) cylinder(d=pilot_d, h=pilot_len+1);
    // splice screw holes with nut pockets (nut flush with PCB-face, z=T)
    if (n_rows>1) for (c=[0:n_cols-1]) for (i=[0,1]) for (p=sp_pts(hx(c,i)))
      translate([p[0],p[1],-1]) { cylinder(d=screw_d, h=T+2);
        translate([0,0,1+T-nut_depth]) rotate(30) hex(nut_af, nut_depth+0.01+1); }
  }
}

module half_box(lower=true) {
  // lower: y < split ; upper: y >= split
  if (lower) translate([xmin-50, ymin-100, -10]) cube([xmax-xmin+100, split_y-(ymin-100), 50]);
  else       translate([xmin-50, split_y, -10]) cube([xmax-xmin+100, 500, 50]);
}

module splice_plate() {
  difference() {
    translate([-sp_w/2, -sp_l/2, 0]) cube([sp_w, sp_l, sp_t]);
    for (dx=[-5,5]) for (dy=[-6,6]) translate([dx,dy,-1]) {
      cylinder(d=screw_d, h=sp_t+2);
      translate([0,0,sp_t-2.5+1]) cylinder(d=6.2, h=3);   // head counterbore (pan/cheese head)
    }
  }
}

module pcb_dummy() {
  color("green", 0.6) difference() {
    cube([bd, bd, pcb_t]);
    for (i=[0,1]) for (j=[0,1]) translate([hole_x[i], hole_y[j], -1]) cylinder(d=hole_d, h=pcb_t+2);
  }
}

module assembly() {
  frame_full();
  for (c=[0:n_cols-1]) for (r=[0:n_rows-1]) translate([c*pitch, r*pitch, T]) pcb_dummy();
  if (n_rows>1) for (c=[0:n_cols-1]) for (i=[0,1]) translate([hx(c,i), split_y, -sp_t]) color("orange") splice_plate();
}

if (part=="assembly") assembly();
else if (part=="full") frame_full();
else if (part=="upper") intersection() { frame_full(); half_box(false); }
else if (part=="lower") intersection() { frame_full(); half_box(true); }
else if (part=="splice") splice_plate();
