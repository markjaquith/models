// Under-desk shelf
// Parameters define the internal dimensions of the shelf

// Main parameters
internalWidth = 200;      // Internal width (left to right)
internalDepth = 150;      // Internal depth (front to back)
internalHeight = 70;     // Internal height (bottom to top)
wallThickness = 3;        // Thickness of all walls and floor

// Small value to prevent z-fighting rendering artifacts
epsilon = 0.01;

// Calculate external dimensions
externalWidth = internalWidth + 2 * wallThickness;
externalDepth = internalDepth + wallThickness;  // No front wall
externalHeight = internalHeight + wallThickness;

// Chamfer size
chamferSize = wallThickness / 2;

// Module to create a chamfer along the front bottom edge
// This creates a triangular wedge to remove material at a 45-degree angle
// length = how long the chamfer runs (along X axis)
// size = how deep the chamfer cuts
module edgeChamfer(length, size) {
    // Triangle in YZ plane: starts at origin, extends in +Y and +Z
    // Then extrude along X axis
    rotate([90, 0, 90])
        linear_extrude(height = length)
            polygon([[0, 0], [0, size], [size, 0]]);
}

// Chamfer module - creates a 45-degree chamfer along bottom edges
module bottomChamfer() {
    // Front edge chamfer - cuts the bottom surface at the front edge
    translate([-epsilon, -epsilon, -epsilon])
        edgeChamfer(externalWidth + 2 * epsilon, chamferSize + epsilon);
    
    // Back edge chamfer - cuts the bottom surface at the back edge
    translate([externalWidth + epsilon, externalDepth + wallThickness - 2 * chamferSize + epsilon, -epsilon])
        rotate([0, 0, 180])
            edgeChamfer(externalWidth + 2 * epsilon, chamferSize + epsilon);
}

// Main shelf assembly
module underDeskShelf() {
    difference() {
        // Outer shell
        cube([externalWidth, externalDepth, externalHeight]);

        // Hollow out the internal space (open top and open front)
        translate([wallThickness, -epsilon, wallThickness])
            cube([internalWidth, internalDepth, internalHeight + wallThickness + epsilon]);
        
        // Apply chamfer to bottom surface
        bottomChamfer();
    }
}

// Render the shelf
underDeskShelf();
