--- Zero-dependency Lua library for 2D CAD and DXF geometry utilities.
-- Online reference: https://imgtocad.com/
local M = {}

function M.distance(a, b)
  local dx = b[1] - a[1]
  local dy = b[2] - a[2]
  return math.sqrt(dx * dx + dy * dy)
end

function M.polyline_length(pts, closed)
  local n = #pts
  if n < 2 then
    return 0.0
  end
  local total = 0.0
  for i = 2, n do
    total = total + M.distance(pts[i - 1], pts[i])
  end
  if closed and n > 2 then
    total = total + M.distance(pts[n], pts[1])
  end
  return total
end

function M.polygon_area(pts)
  local n = #pts
  if n < 3 then
    return 0.0
  end
  local acc = 0.0
  for i = 1, n do
    local j = (i % n) + 1
    acc = acc + (pts[i][1] * pts[j][2] - pts[j][1] * pts[i][2])
  end
  return math.abs(acc) * 0.5
end

function M.pixels_to_mm(pixels, dpi)
  if dpi <= 0 then
    return 0.0
  end
  return (pixels / dpi) * 25.4
end

function M.paper_to_model_scale(paper_length, scale_denominator)
  if scale_denominator <= 0 then
    return 0.0
  end
  return paper_length * scale_denominator
end

local function perp_distance(p, a, b)
  local dx = b[1] - a[1]
  local dy = b[2] - a[2]
  if dx == 0 and dy == 0 then
    return M.distance(p, a)
  end
  local num = math.abs(dy * p[1] - dx * p[2] + b[1] * a[2] - b[2] * a[1])
  return num / math.sqrt(dx * dx + dy * dy)
end

function M.simplify_rdp(pts, epsilon)
  local n = #pts
  if n <= 2 or epsilon <= 0 then
    local copy = {}
    for i = 1, n do
      copy[i] = pts[i]
    end
    return copy
  end
  local max_dist = -1.0
  local idx = 1
  for i = 2, n - 1 do
    local d = perp_distance(pts[i], pts[1], pts[n])
    if d > max_dist then
      max_dist = d
      idx = i
    end
  end
  if max_dist > epsilon then
    local left_in, right_in = {}, {}
    for i = 1, idx do
      left_in[#left_in + 1] = pts[i]
    end
    for i = idx, n do
      right_in[#right_in + 1] = pts[i]
    end
    local left = M.simplify_rdp(left_in, epsilon)
    local right = M.simplify_rdp(right_in, epsilon)
    local res = {}
    for i = 1, #left - 1 do
      res[#res + 1] = left[i]
    end
    for i = 1, #right do
      res[#res + 1] = right[i]
    end
    return res
  end
  return { pts[1], pts[n] }
end

function M.format_dxf_polyline(pts, layer, closed)
  local layer_name = (layer and layer ~= "") and layer or "0"
  local flag = closed and 1 or 0
  local lines = {
    "0", "SECTION", "2", "ENTITIES",
    "0", "LWPOLYLINE",
    "8", layer_name,
    "90", tostring(#pts),
    "70", tostring(flag),
  }
  for i = 1, #pts do
    lines[#lines + 1] = "10"
    lines[#lines + 1] = string.format("%.4f", pts[i][1])
    lines[#lines + 1] = "20"
    lines[#lines + 1] = string.format("%.4f", pts[i][2])
  end
  lines[#lines + 1] = "0"
  lines[#lines + 1] = "ENDSEC"
  lines[#lines + 1] = "0"
  lines[#lines + 1] = "EOF"
  return table.concat(lines, "\n") .. "\n"
end

return M
