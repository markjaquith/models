// Under-desk shelf

debugCuts = true;

// Parameters define the internal dimensions of the shelf

// Main parameters
internalWidth = 200;      // Internal width (left to right)
internalDepth = 150;      // Internal depth (front to back)
internalHeight = 70;     // Internal height (bottom to top)
wallThickness = 3;        // Thickness of all walls and floor

// Mounting bracket parameters
screwsPerSide = 3;        // Number of screws per side of bracket
bracketThickness = 3;     // Thickness of mounting bracket
screwDiameter = 4.2;      // Diameter of mounting screws
bracketLength = 18;       // Length of mounting bracket
bracketWidth = 16;        // Width of mounting bracket
bracketHeight = 20;       // Height of mounting bracket

// Small value to prevent z-fighting rendering artifacts
epsilon = 0.01;

// Calculate external dimensions
externalWidth = (internalWidth / 2) + wallThickness;
externalDepth = internalDepth + wallThickness;  // No front wall
externalHeight = internalHeight + wallThickness;

// Chamfer size
chamferSize = wallThickness / 2;

// Fillet radius (full-round fillet on front edges of side walls)
filletRadius = wallThickness / 2;

// Inside back corner fillet radius (smaller for tighter corners)
insideCornerFilletRadius = wallThickness / 4;

// Module to create a chamfer along the front bottom edge
// This creates a triangular wedge to remove material at a 45-degree angle
// length = how long the chamfer runs (along X axis)
// size = how deep the chamfer cuts
// Epsilon is applied internally to prevent z-fighting and extends beyond origin
module edgeChamfer(length, size) {
    // Shift to extend beyond origin
    translate([-epsilon, -epsilon, -epsilon]) {
        // Triangle in YZ plane: starts at origin, extends in +Y and +Z
        // Then extrude along X axis
        // Add epsilon in the extrusion direction (X) and triangle dimensions (Y, Z)
        rotate([90, 0, 90])
            linear_extrude(height = length + 2 * epsilon)
                polygon([[0, 0], [0, size + epsilon], [size + epsilon, 0]]);
    }
}

// Module to create a vertical fillet (quarter-cylinder)
// radius = fillet radius
// height = vertical height of the fillet
// Epsilon is applied internally to prevent z-fighting
// The fillet extends slightly beyond its nominal dimensions for clean boolean operations
module verticalFillet(radius, height) {
    // Shift the entire shape by -epsilon to extend beyond origin
    translate([-epsilon, -epsilon, -epsilon]) {
        // Create a quarter-cylinder by removing a cylinder from a cube
        difference() {
            cube([radius + 2 * epsilon, radius + 2 * epsilon, height + 2 * epsilon]);
            translate([radius + epsilon, radius + epsilon, -epsilon])
                cylinder(r = radius, h = height + 4 * epsilon, $fn=32);
        }
    }
}

// Module to create a positive vertical fillet (adds material instead of removing)
// This is a concave fillet - a cube with a quarter-cylinder cut out
// radius = fillet radius
// height = vertical height of the fillet
module positiveVerticalFillet(radius, height) {
    // Extend slightly in Z to ensure clean boolean operations
    translate([0, 0, -epsilon]) {
        // Create a concave fillet by removing a quarter-cylinder from a cube
        difference() {
            cube([radius, radius, height + 2 * epsilon]);
            translate([0, 0, -epsilon])
                cylinder(r = radius, h = height + 4 * epsilon, $fn=32);
        }
    }
}

module cut() {
		if ($preview)
				#children();
		else
				children();
}

// Chamfer module - creates a 45-degree chamfer along bottom edges
module bottomChamfer() {
    // Front edge chamfer - cuts the bottom surface at the front edge
    translate([0, 0, 0])
        edgeChamfer(externalWidth, chamferSize);

    // Back edge chamfer - cuts the bottom surface at the back edge
    translate([externalWidth, externalDepth + wallThickness - 2 * chamferSize, 0])
        rotate([0, 0, 180])
            edgeChamfer(externalWidth, chamferSize);

    // Left edge chamfer - cuts the bottom surface at the left edge
    translate([0, externalDepth, 0])
        rotate([0, 0, -90])
            edgeChamfer(externalDepth, chamferSize);
}

// Fillet module - creates fillets on front edges of side walls
module frontFillets() {
    // Left wall front edge fillet - extends from bottom through to top
    translate([0, 0, 0])
        verticalFillet(filletRadius, externalHeight);
}

// Inside edge fillets - creates fillets on inside edges of side walls
module insideFillets() {
    // Left wall inside edge fillet - from top of floor to top of shelf
    translate([wallThickness, 0, wallThickness])
        rotate([0, 0, 90])
            verticalFillet(filletRadius, internalHeight);
}

// Bracket fillet parameters
bracketFilletRadius = 2;  // Radius of fillet on hypotenuse of triangular wedge

// Mounting bracket module
module mountingBracket() {
    difference() {
        union() {
            // Main horizontal bracket
            cube([bracketWidth, bracketLength, bracketThickness]);
            
            // Triangular support wedge
            rotate([90, 0, 90])
                linear_extrude(height = bracketWidth)
                    polygon([[0, 0], [bracketLength, 0], [0, -bracketHeight]]);
        }
        
        // Fillet on hypotenuse of triangular wedge
        // Calculate the angle of the hypotenuse
        hypotenuseAngle = atan2(bracketLength, bracketHeight);
		hypotenuseLength = sqrt(bracketLength * bracketLength + bracketHeight * bracketHeight);
        
        // Position and rotate the verticalFillet along the hypotenuse (left side)
		cut()
				translate([0, 0, -bracketHeight])
						rotate([-hypotenuseAngle, 0, 0])
				translate([0, bracketFilletRadius, 0])
				rotate([0, 0, -90])
				translate([bracketFilletRadius, 0, 0])
						verticalFillet(bracketFilletRadius, hypotenuseLength + bracketThickness * cos(hypotenuseAngle));
        
        // Fillet on hypotenuse (right side)
		cut()
				translate([0, 0, -bracketHeight])
				rotate([-hypotenuseAngle, 0, 0])
				translate([bracketWidth, 0, 0])
				rotate([0, 0, 180])
						verticalFillet(bracketFilletRadius, hypotenuseLength + bracketThickness * cos(hypotenuseAngle));
        
        // Screw hole in center of horizontal bracket
        translate([bracketWidth / 2, bracketLength / 2, -epsilon])
            cylinder(d = screwDiameter, h = bracketThickness + 2 * epsilon, $fn = 32);
        
        // Countersink for screw head (bottom side)
        translate([bracketWidth / 2, bracketLength / 2, -epsilon])
            cylinder(d1 = screwDiameter * 2, d2 = screwDiameter, h = bracketThickness / 2, $fn = 32);
        
        // Cylindrical cutout for screw to extend down to bracket height
        translate([bracketWidth / 2, bracketLength / 2, -bracketHeight])
            cylinder(d = screwDiameter * 2, h = bracketHeight, $fn = 32);
    }
}

// Main shelf assembly
module underDeskShelf() {
    // Union to add positive fillets
    union() {
        difference() {
            // Outer shell
            cube([externalWidth, externalDepth, externalHeight]);

            // Hollow out the internal space (open top and open front)
            translate([wallThickness, -epsilon, wallThickness])
                cube([internalWidth / 2 + epsilon, internalDepth + epsilon, internalHeight + epsilon]);

            // Apply fillets to front edges of side walls (before chamfers)
            frontFillets();

            // Apply fillets to inside edges of side walls
            insideFillets();

            // Apply chamfer to bottom surface (after fillets)
            bottomChamfer();

            // Apply fillets to outside back corners
            // Left outside back corner
            translate([0, externalDepth, 0])
                rotate([0, 0, 270])
                    verticalFillet(filletRadius, externalHeight);
        }

        // Add positive fillets to inside back corners
        // Left back corner
        translate([wallThickness + insideCornerFilletRadius, internalDepth - insideCornerFilletRadius, wallThickness])
            rotate([0, 0, 90])
                positiveVerticalFillet(insideCornerFilletRadius, internalHeight);
    }
}

// Module to place multiple mounting brackets evenly spaced
module placeBrackets() {
    for (i = [0 : screwsPerSide - 1]) {
        // Calculate spacing: distribute evenly from front to back
        spacing = (internalDepth - bracketWidth - wallThickness) / (screwsPerSide - 1);
        yPosition = wallThickness + (i * spacing);
        
        translate([0, yPosition, internalHeight])
            rotate([0, 0, 90])
                mountingBracket();
    }
}

// Render the shelf - both halves mirrored
union() {
    underDeskShelf();
    placeBrackets();
}

translate([2 * externalWidth, 0, 0])
    mirror([1, 0, 0])
        union() {
            underDeskShelf();
            placeBrackets();
        }
