//////////////////////////////
// PARAMS
//////////////////////////////

// What to render (easy STL export)
// "box" | "lid" | "both"
part = "box";

// Box
box_len    = 160;   // along connectors
box_wid    = 80;    // depth (front to back)
box_hgt    = 42;    // internal height
wall       = 2.4;

// Lid
lid_th      = wall;   // top thickness
lid_lip_h   = 8.0;    // how far the lid inserts into the box
lid_clear   = 0.30;   // XY clearance for a printable slip fit

// Magnets (optional retention)
magnet_d        = 6.0;    // common: 6mm
magnet_h        = 2.0;    // common: 2mm
magnet_clear    = 0.25;   // clearance on diameter and depth
magnet_inset    = 14.0;   // distance from outer edges to magnet center
lid_cover_th    = 0.7;    // plastic left above lid magnet pocket

// ESP32 DevKit
esp_len    = 68.5;
esp_wid    = 25.4;
esp_hgt    = 12.5;

// ESP position (halfway up)
esp_z_mid      = box_hgt/2;
esp_shelf_z    = esp_z_mid - esp_hgt/2;

// Shelves (ribs)
shelf_th   = 2.0;
shelf_wid  = 4.0;
shelf_len  = esp_len - 10;

// Screw tab
tab_th     = 3.0;
tab_wid    = 10.0;
tab_hgt    = 12.0;
screw_r    = 1.6;   // M3

// USB knockout
usb_w      = 12.0;
usb_h      = 6.0;
usb_th     = 0.8;
usb_z      = esp_z_mid;
usb_offset = 15.0;

// Connectors (3x)
conn_w     = 43.0;
conn_h     = 32.0;
conn_gap   = 4.0;
conn_z     = (box_hgt - conn_h)/2;

//////////////////////////////
// MAIN
//////////////////////////////

if (part == "box") {
    esp_box();
} else if (part == "lid") {
    esp_lid();
} else if (part == "both") {
    esp_box();
    translate([0, 0, box_hgt + 2*wall + 5])
        esp_lid();
}

//////////////////////////////
// MODULES
//////////////////////////////

module esp_box() {
    difference() {
        // Outer box
        cube([box_len + 2*wall, box_wid + 2*wall, box_hgt + 2*wall]);

        // Hollow inside (open top for lid)
        translate([wall, wall, wall])
            cube([box_len, box_wid, box_hgt + wall + 0.2]);

        // Connector cutouts (front side)
        for (i = [0:2]) {
            x_pos = wall + 5 + i*(conn_w + conn_gap);
            translate([x_pos, 0, wall + conn_z])
                cube([conn_w, wall+0.2, conn_h]);
        }

        // USB knockout (back side)
        // Leave a thin membrane centered in the back wall for easy cutout later
        translate([wall + usb_offset, box_wid + wall/2 - usb_th/2, wall + usb_z - usb_h/2])
            cube([usb_w, usb_th, usb_h]);

        // Magnet pockets in the top rim (match lid pockets)
        for (sx = [0, 1])
        for (sy = [0, 1]) {
            x = (sx == 0) ? magnet_inset : (box_len + 2*wall - magnet_inset);
            y = (sy == 0) ? magnet_inset : (box_wid + 2*wall - magnet_inset);
            translate([x, y, wall + box_hgt - (magnet_h + magnet_clear)])
                cylinder(h = magnet_h + magnet_clear + 0.2, d = magnet_d + magnet_clear, $fn=48);
        }
    }

    // Internal features
    esp_internal_features();
}

module esp_lid() {
    // Lid sits on top of the box. Modelled starting at z=0 for easy printing.
    // Overall height is (lid_lip_h + lid_th).
    difference() {
        union() {
            // Outer top plate
            translate([0, 0, lid_lip_h])
                cube([box_len + 2*wall, box_wid + 2*wall, lid_th]);

            // Inner lip (slip-fit into the box cavity)
            translate([wall + lid_clear, wall + lid_clear, 0])
                cube([box_len - 2*lid_clear, box_wid - 2*lid_clear, lid_lip_h]);
        }

        // Magnet pockets in underside of the top plate
        for (sx = [0, 1])
        for (sy = [0, 1]) {
            x = (sx == 0) ? magnet_inset : (box_len + 2*wall - magnet_inset);
            y = (sy == 0) ? magnet_inset : (box_wid + 2*wall - magnet_inset);
            z0 = lid_lip_h + lid_th - (lid_cover_th + magnet_h + magnet_clear);
            translate([x, y, z0])
                cylinder(h = magnet_h + magnet_clear + 0.2, d = magnet_d + magnet_clear, $fn=48);
        }
    }
}

module esp_internal_features() {

    // Center ESP in width
    esp_x0 = wall + (box_len - esp_len)/2;
    esp_y0 = wall + (box_wid - esp_wid)/2;

    // Left shelf
    translate([esp_x0, esp_y0 - shelf_wid, wall + esp_shelf_z])
        cube([shelf_len, shelf_wid, shelf_th]);

    // Right shelf
    translate([esp_x0, esp_y0 + esp_wid, wall + esp_shelf_z])
        cube([shelf_len, shelf_wid, shelf_th]);

    // Screw tab
    tab_x = esp_x0 + esp_len - 10;
    tab_y = esp_y0 + esp_wid + 2;
    tab_z = wall + esp_shelf_z + esp_hgt/2 - tab_hgt/2;

    difference() {
        translate([tab_x, tab_y, tab_z])
            cube([tab_th, tab_wid, tab_hgt]);

        // Screw hole
        translate([tab_x + tab_th/2, tab_y + tab_wid/2, tab_z])
            rotate([90,0,0])
                cylinder(h = tab_wid+1, r = screw_r, $fn=24);
    }
}
