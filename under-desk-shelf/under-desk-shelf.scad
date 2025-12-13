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

// Main shelf assembly
module underDeskShelf() {
    difference() {
        // Outer shell
        cube([externalWidth, externalDepth, externalHeight]);

        // Hollow out the internal space (open top and open front)
        translate([wallThickness, -epsilon, wallThickness])
            cube([internalWidth, internalDepth, internalHeight + wallThickness + epsilon]);
    }
}

// Render the shelf
underDeskShelf();
