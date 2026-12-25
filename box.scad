include <token_params.scad>;

// --- Box Parameters ---
// Tolerance for the token slots
token_tolerance = 0.5;
slot_radius = (coin_diameter + token_tolerance) / 2;
tokens_per_slot = 10;
slot_depth = tokens_per_slot * coin_thickness + 0.5; 

floor_thickness = 2;
base_height = floor_thickness + slot_depth; // ~16.5

// Central magnet (8mm x 3mm + tolerance)
magnet_d = 8.2;
magnet_h = 3.2;

// Box Outer Dimensions
// Tokens are at R=32. Max token R = 32 + 12.775 = 44.775
lid_inner_r = 45.2; // Clears the tokens
lid_outer_r = 47.2; // 2mm outer wall

// Twist Lock Parameters
pillar_r = 14;
pillar_h = base_height + 4.5; // ~21.0
pin_z = base_height + 1.5; // ~18.0
pin_r = 1.5;
pin_out = 1.5;
lid_tube_r = 17.5;

// What to render: "both", "base", "lid"
part = "both";
$fn = 100;

if (part == "both") {
    translate([-50, 0, 0]) box_base();
    translate([50, 0, 0]) printable_lid();
} else if (part == "base") {
    box_base();
} else if (part == "lid") {
    printable_lid();
}

module box_base() {
    color("DarkGray")
    difference() {
        union() {
            // Floor
            cylinder(h=floor_thickness, r=lid_outer_r);
            
            // Main body (radius 41 means tokens stick out by ~3.8mm)
            difference() {
                cylinder(h=base_height, r=41);
                // Create space below the pegs for the lid's slider mechanism
                translate([0, 0, base_height - 2.5])
                cylinder(h=3.5, r=lid_tube_r + 0.5);
            }
            
            // Central pillar
            cylinder(h=pillar_h, r=pillar_r);
            
            // Twist lock pins
            for (i=[0:120:359]) {
                rotate([0, 0, i])
                translate([pillar_r, 0, pin_z])
                rotate([0, 90, 0])
                cylinder(h=pin_out, r=pin_r, $fn=30);
            }
        }
        
        // 7 Token slots
        for (i=[0:360/7:359]) {
            rotate([0, 0, i])
            translate([32, 0, floor_thickness])
            cylinder(h=slot_depth + 1, r=slot_radius);
        }
        
        // Center Magnet Hole
        translate([0, 0, pillar_h - magnet_h])
        cylinder(h=magnet_h + 1, d=magnet_d);
    }
}

module printable_lid() {
    // Flip the lid upside down so it prints flat on the build plate
    rotate([180, 0, 0])
    translate([0, 0, -(pillar_h + 4)])
    lid();
}

module lid() {
    color("LightGray")
    difference() {
        union() {
            // Top plate (4mm thick to cover the 3.2mm magnet hole)
            translate([0, 0, pillar_h])
            cylinder(h=4, r=lid_outer_r);
            
            // Outer shell (drops down over the tokens, leaving 0.2mm gap from floor)
            translate([0, 0, floor_thickness + 0.2])
            difference() {
                cylinder(h=pillar_h - floor_thickness, r=lid_outer_r);
                translate([0, 0, -1])
                cylinder(h=pillar_h - floor_thickness + 2, r=lid_inner_r);
            }
            
            // Token retainer layer to prevent tokens from falling out
            translate([0, 0, base_height + 0.2])
            difference() {
                cylinder(h=pillar_h - (base_height + 0.2), r=lid_inner_r);
                translate([0, 0, -1])
                cylinder(h=pillar_h - (base_height + 0.2) + 2, r=22); // Avoid central mechanism
            }
            
            // Central tube (slides over the base pillar)
            translate([0, 0, pin_z - 3])
            difference() {
                cylinder(h=pillar_h - (pin_z - 3), r=lid_tube_r);
                translate([0, 0, -1])
                cylinder(h=pillar_h - (pin_z - 3) + 2, r=pillar_r + 0.3); // 0.3mm clearance
            }
        }
        
        // Twist lock grooves (cut out of the central tube)
        for (i=[0:120:359]) {
            rotate([0, 0, i]) {
                // Vertical entry slot
                hull() {
                    translate([pillar_r, 0, pin_z - 4])
                    rotate([0, 90, 0])
                    cylinder(h=5, r=pin_r + 0.3, $fn=20);
                    
                    translate([pillar_r, 0, pin_z])
                    rotate([0, 90, 0])
                    cylinder(h=5, r=pin_r + 0.3, $fn=20);
                }
                // Horizontal twist slot (20 degrees clockwise lock)
                hull() {
                    translate([pillar_r, 0, pin_z])
                    rotate([0, 90, 0])
                    cylinder(h=5, r=pin_r + 0.3, $fn=20);
                    
                    rotate([0, 0, 20])
                    translate([pillar_r, 0, pin_z])
                    rotate([0, 90, 0])
                    cylinder(h=5, r=pin_r + 0.3, $fn=20);
                }
            }
        }
        
        // Center Magnet Hole
        translate([0, 0, pillar_h])
        cylinder(h=magnet_h, d=magnet_d);
    }
}
