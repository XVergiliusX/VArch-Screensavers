// One grid unit equals the width of a passage. East, south, west, north.
const dx = [1, 0, -1, 0]
const dy = [0, 1, 0, -1]
const size = 16
const stride = [1, size, -1, -size]

function generate(seed) {
    function pick(n) {
        seed = (1664525 * seed + 1013904223) >>> 0
        return Math.floor(seed * n / 4294967296)
    }
    const doors = Array(size * size).fill(0)
    const pictures = {}
    const path = []

    function connect(cell, d) {
        doors[cell] |= 1 << d
        doors[cell + stride[d]] |= 1 << ((d + 2) % 4)
    }

    // The straight gallery is shared by successive mazes. Replace the rest
    // only while the camera faces down this gallery, away from the join.
    let x = 2, y = 2
    function line(toX, toY) {
        const d = x < toX ? 0 : x > toX ? 2 : y < toY ? 1 : 3
        while (x !== toX || y !== toY) {
            path.push({x, y, d})
            connect(x + size * y, d)
            x += dx[d]
            y += dy[d]
        }
    }
    const bend = 5 + pick(3), outer = 10 + pick(4)
    const bottom = 10 + pick(4), inner = 5 + pick(2), last = 5 + pick(4)
    line(7, 2)
    pictures[(7 + 2 * size) * 4] = "spiral"
    line(7, bend)
    line(outer, bend)
    pictures[(outer + bend * size) * 4] = "orbit"
    line(outer, bottom)
    line(inner, bottom)
    pictures[(inner + bottom * size) * 4 + 2] = "sun"
    line(inner, last)
    line(2, last)
    line(2, 2)

    // Grow branching side passages without cutting through pictures or
    // changing the entrance. Both doors at the mouse crossing are open.
    const frontier = []
    function extend(cell, d) {
        const next = cell + stride[d]
        if (doors[next] || next < size || next >= size * (size - 1)
                || next % size === 0 || next % size === size - 1
                || pictures[cell * 4 + d]) return
        connect(cell, d)
        frontier.push(next)
    }
    connect(5 + size * 2, 1)
    connect(5 + size * 2, 3)
    for (const step of path) {
        if (step.y <= 3) continue
        if (pick(3) !== 0) extend(step.x + size * step.y, (step.d + (pick(2) ? 1 : 3)) % 4)
    }
    while (frontier.length) {
        const cell = frontier.pop()
        const start = pick(4)
        for (let i = 0; i < 4; ++i) extend(cell, (start + i) % 4)
    }
    return {doors, path, pictures}
}

function camera(path, phase) {
    const n = path.length
    const s = phase + 1
    const i = Math.round(s)
    const p = path[i % n]
    const before = path[(i + n - 1) % n].d, after = p.d
    const delta = s - i
    const radius = 0.44
    // A tangent quadratic arc keeps the eye inside the open corner cell.
    const u = Math.max(0, Math.min(1, (delta + radius) / (2 * radius)))
    const a = Math.min(0, delta + radius) - radius * (1 - u) * (1 - u)
    const b = Math.max(0, delta - radius) + radius * u * u
    const turn = ((after - before + 5) % 4) - 1
    const angle = (before + turn * u * u * (3 - 2 * u)) * Math.PI / 2
    return {x: p.x + a * dx[before] + b * dx[after],
            y: p.y + a * dy[before] + b * dy[after],
            cos: Math.cos(angle), sin: Math.sin(angle)}
}

// Traverse only the portion of the view that fits through each doorway.
// Opaque faces are drawn far to near. Distance along both grid axes is
// monotone on any ray, including at a perpendicular corner.
function faces(maze, eye, halfView) {
    const result = []
    const seen = {}
    function visit(x, y, left, right) {
        const cell = x + size * y
        const rx = x - eye.x, ry = y - eye.y
        for (let d = 0; d < 4; ++d) {
            if (rx * dx[d] + ry * dy[d] + 0.5 <= 0) continue
            const ax = rx + (dx[d] + dy[d]) * 0.5
            const ay = ry + (dy[d] - dx[d]) * 0.5
            const bx = ax - dy[d], by = ay + dx[d]
            const z1 = eye.cos * ax + eye.sin * ay
            const z2 = eye.cos * bx + eye.sin * by
            if (z1 <= 0 && z2 <= 0) continue
            const l = z1 > 0 ? Math.max(left, (eye.cos * ay - eye.sin * ax) / z1) : left
            const r = z2 > 0 ? Math.min(right, (eye.cos * by - eye.sin * bx) / z2) : right
            if (l >= r) continue
            if (maze.doors[cell] & (1 << d)) {
                visit(x + dx[d], y + dy[d], l, r)
            } else {
                const key = cell * 4 + d
                if (seen[key]) continue
                seen[key] = true
                result.push({ax, ay, bx, by, d, picture: maze.pictures[key] || "",
                             depth: Math.abs(rx + dx[d] * 0.5) + Math.abs(ry + dy[d] * 0.5)})
            }
        }
    }
    // At a doorway choose the cell ahead, even when travelling north or west.
    visit(Math.floor(eye.x + 0.5 + 1e-10 * eye.cos),
          Math.floor(eye.y + 0.5 + 1e-10 * eye.sin), -halfView, halfView)
    return result.sort((a, b) => b.depth - a.depth)
}

// QPainter can discard a whole tiled surface if it straddles the eye.
// Keep only half-unit strips in front of the camera and merge neighbours.
// At the shortest focal length the nearest visible floor is 0.72 units
// away, greater than the diagonal of a half-unit tile.
function floorStrips(eye) {
    const strips = []
    const width = size * 2
    for (let row = 0; row < width; ++row) {
        const y = eye.sin < 0 ? row + 1 : row
        const base = (y - 2*eye.y) * eye.sin - 2*eye.x * eye.cos
        const cut = Math.max(0, Math.min(width, (0.01 - base) / (eye.cos || 1e-12)))
        const left = eye.cos < 0 ? 0 : Math.ceil(cut)
        const right = eye.cos < 0 ? Math.floor(cut) : width
        if (right <= left) continue
        const last = strips[strips.length - 1]
        if (last && last.x === left && last.w === right - left) last.h++
        else strips.push({x: left, y: row, w: right - left, h: 1})
    }
    return strips
}
