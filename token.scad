include <token_params.scad>;

// The image file to use (can be overridden via command line)
image_file = "images/icons/buff-token.svg";

// The part to render: "all", "body", or "icon" (can be overridden via command line)
part = "all";

// Flip the bottom icon so it's oriented correctly when the coin is flipped.
// true = coin alignment (flip vertically / top-to-bottom)
// false = medal alignment (flip horizontally / left-to-right)
coin_alignment = true;

$fn = 120; // Smoothness for the cylinder

// Render the selected part
if (part == "body") {
    token_body();
} else if (part == "icon") {
    token_icon();
} else {
    token_body();
    token_icon();
}

// The main body of the token (Top and Bottom Faces)
module token_body() {
    color("Gold") {
        // Top Face (Token color, with icon cut out)
        translate([0, 0, coin_thickness - inlay_depth])
        difference() {
            cylinder(h = inlay_depth, d = coin_diameter);
            icon_shape(is_bottom = false);
        }
        
        // Bottom Face (Token color, with icon cut out)
        difference() {
            cylinder(h = inlay_depth, d = coin_diameter);
            icon_shape(is_bottom = true);
        }
    }
}

// The incrusted Icon and the center core
module token_icon() {
    color("Black") {
        // Top Icon Inlay
        translate([0, 0, coin_thickness - inlay_depth])
        icon_shape(is_bottom = false);
        
        // Bottom Icon Inlay
        icon_shape(is_bottom = true);
        
        // Center Core
        // Making the entire middle slice the icon color saves filament 
        // by avoiding color switches on all the middle layers! 
        // It will look like a sandwich with an icon-colored stripe on the edge.
        translate([0, 0, inlay_depth])
        cylinder(h = coin_thickness - (2 * inlay_depth), d = coin_diameter);
    }
}

// Helper module to generate the correct 2D->3D SVG shape
module icon_shape(is_bottom) {
    linear_extrude(height = inlay_depth)
    if (is_bottom) {
        if (coin_alignment) {
            // Mirror vertically so it's upright when flipped like a coin
            mirror([0, 1, 0])
            scale([scale_factor, scale_factor, 1])
            import(file=image_file, center=true);
        } else {
            // Mirror horizontally so it's upright when flipped like a medal/book
            mirror([1, 0, 0])
            scale([scale_factor, scale_factor, 1])
            import(file=image_file, center=true);
        }
    } else {
        scale([scale_factor, scale_factor, 1])
        import(file=image_file, center=true);
    }
}
