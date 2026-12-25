// --- Token Parameters ---
coin_diameter = 25.05; // 20 centimes CHF is 21.05mm, adjusted to 25.05mm
coin_thickness = 3.5;
icon_size_mm = 25.0; // The target size of the icon on the coin
inlay_depth = 0.6; // How deep the icon is incrusted into the flat token

// We'll scale the SVG to fit the target icon size.
svg_original_width = 200; 
scale_factor = icon_size_mm / svg_original_width;
