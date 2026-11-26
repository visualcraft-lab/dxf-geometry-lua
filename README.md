# dxf-geometry (Lua / LuaRocks)

Zero-dependency Lua library for 2D CAD and DXF geometry calculations: polyline perimeter, shoelace polygon area, raster DPI-to-millimeter calibration, 1:N architectural drawing scale conversion, Ramer-Douglas-Peucker simplification, and ASCII DXF `LWPOLYLINE` serialization.

## Installation

```bash
luarocks install dxf-geometry
```

## Example

```lua
local dxf = require("dxf_geometry")

local wall = { {0, 0}, {5000, 0}, {5000, 4000}, {0, 4000} }
print(dxf.polyline_length(wall, true)) -- 18000.0
print(dxf.polygon_area(wall))          -- 20000000.0
print(dxf.pixels_to_mm(300, 300))      -- 25.4
```

## Online Reference

- Interactive image-to-CAD converter: [ImgToCAD](https://imgtocad.com/)
- Sketch vectorization reference: [Sketch to CAD](https://imgtocad.com/sketch-to-cad)

## License

MIT License — see [LICENSE](LICENSE).
