// Mirror the gallery's settings.json in the self-contained QML scene.
const fields = [
    {key:"pipeCount", label:"Starting pipes", min:1, max:6, step:1, default:2},
    {key:"growthSpeed", label:"Growth speed (%)", min:5, max:600, step:5, default:100},
    {key:"fillLevel", label:"Fill level (%)", min:2, max:90, step:1, default:45},
    {key:"pipeLength", label:"Max pipe length (steps)", min:3, max:300, step:1, default:107},
    {key:"bends", label:"Bend frequency (%)", min:0, max:100, step:1, default:40},
    {key:"ballJoints", label:"Ball joints (%)", min:0, max:100, step:1, default:23}
]

function options(values) {
    const result = {}
    for (const f of fields) {
        const v = values && values[f.key]
        result[f.key] = Number.isFinite(v) && v >= f.min && v <= f.max
            && (v - f.min) % f.step === 0 ? v : f.default
    }
    return result
}

const defaults = options({})

// A node is a free or reserved point on the 3D lattice. Segments run
// between edge midpoints, leaving half a cell for a rounded corner.
const palette = [
    [247, 25, 30],  [16, 222, 95],  [32, 99, 255], [255, 171, 13],
    [180, 39, 255], [0, 211, 235],  [255, 65, 12], [240, 33, 155],
    [187, 241, 22], [198, 208, 228]
]

function random(s) {
    s.seed = (1664525 * s.seed + 1013904223) >>> 0
    return s.seed / 4294967296
}

function create(width, height, seed, count, joints) {
    const s = {width, height, seed, joints, tips: [], used: 0, search: 0}
    const spacing = Math.max(12, Math.sqrt(width * height / 375))
    const columns = Math.ceil(width / spacing) + 10
    const rows = Math.ceil(height / spacing) + 10
    const layer = columns * rows
    const layers = 9
    s.focal = Math.max(width, height) * 1.18
    s.distance = s.focal / spacing
    const yaw = (0.15 + 0.26 * random(s)) * (random(s) < 0.5 ? 1 : -1)
    const pitch = (0.08 + 0.19 * random(s)) * (random(s) < 0.5 ? 1 : -1)
    const cy = Math.cos(yaw), sy = Math.sin(yaw)
    const cp = Math.cos(pitch), sp = Math.sin(pitch)

    // Basis vectors after turning the grid relative to the camera.
    const axes = [[cy, sy * sp, -sy * cp], [0, cp, sp], [sy, -cy * sp, cy * cp]]
    s.axes = []
    for (const axis of axes) {
        s.axes.push(axis, [-axis[0], -axis[1], -axis[2]])
    }
    s.offsets = [1, -1, columns, -columns, layer, -layer]
    s.taken = new Uint8Array(layer * layers)
    s.columns = columns
    s.rows = rows
    s.layers = layers

    s.color = Math.floor(random(s) * palette.length)
    for (let i = 0; i < count; ++i) {
        const tip = {}
        if (start(s, tip)) s.tips.push(tip)
    }
    return s
}

// Project only points that a pipe might visit. The grid retains one
// byte per cell, independent of how many bends have already been drawn.
function point(s, i) {
    const col = i % s.columns, row = Math.floor(i / s.columns) % s.rows
    if (col === 0 || col === s.columns - 1 || row === 0 || row === s.rows - 1) return null
    const x = col - (s.columns - 1) / 2, y = row - (s.rows - 1) / 2
    const z = Math.floor(i / (s.columns * s.rows)) - (s.layers - 1) / 2
    const u = s.axes[0], v = s.axes[2], w = s.axes[4]
    const a = x*u[0] + z*w[0]
    const b = x*u[1] + y*v[1] + z*w[1]
    const c = s.distance + x*u[2] + y*v[2] + z*w[2]
    if (c < 2 || (Math.abs(a) + 0.49)*s.focal > s.width*c/2
            || (Math.abs(b) + 0.49)*s.focal > s.height*c/2) return null
    return [a,b,c]
}

function start(s, tip) {
    // Spread the new starting points across the display, also in portrait.
    let best = -1, score = -1
    for (let tries = 0; tries < 96; ++tries) {
        const cell = Math.floor(random(s) * s.taken.length)
        if (s.taken[cell]) continue
        const p = point(s, cell)
        if (!p) continue
        const x = p[0] * s.focal / p[2], y = p[1] * s.focal / p[2]
        let gap = Math.min(s.width / 2 - Math.abs(x), s.height / 2 - Math.abs(y)) * 1.5
        for (const t of s.tips) {
            if (t === tip || !t.position) continue
            const q = t.position
            gap = Math.min(gap, Math.hypot(x - q[0]*s.focal/q[2], y - q[1]*s.focal/q[2]))
        }
        const rank = gap * (0.6 + random(s))
        if (rank > score) { best = cell; score = rank }
    }
    // At high fill levels random samples may miss the last free cells.
    // Each cell is checked at most once by this fallback over the entire round.
    while (best < 0 && s.search < s.taken.length) {
        const cell = s.search++
        if (!s.taken[cell] && point(s, cell)) best = cell
    }
    if (best < 0) return false
    s.taken[best] = 1
    ++s.used
    tip.position = point(s, best)
    tip.cell = best
    tip.steps = 0
    tip.out = -1
    tip.left = 0
    tip.lengthFactor = 0.5 + random(s) * 0.5
    tip.color = palette[s.color]
    s.color = (s.color + 1) % palette.length
    return true
}

function plan(s, tip, cfg) {
    const incoming = tip.out
    const choices = []
    for (let d = 0; d < 6; ++d) {
        const next = tip.cell + s.offsets[d]
        if (s.taken[next] === 0 && point(s, next)) choices.push(d)
    }
    let out = -1
    if (choices.length && tip.steps < Math.ceil(cfg.pipeLength * tip.lengthFactor)) {
        const straight = choices.indexOf(incoming)
        if (straight >= 0 && (choices.length === 1 || random(s)*100 >= cfg.bends)) {
            out = incoming
        } else {
            if (straight >= 0) choices.splice(straight, 1)
            out = choices[Math.floor(random(s) * choices.length)]
        }
    }
    tip.center = point(s, tip.cell)
    tip.incoming = incoming
    tip.out = out
    tip.progress = 0
    const turn = incoming >= 0 && out >= 0 && incoming !== out
    tip.ball = turn && (s.joints === "balls" || (s.joints === "mixed" && random(s)*100 < cfg.ballJoints))
    tip.round = turn && !tip.ball
    if (tip.round) {
        const a = s.axes[incoming], b = s.axes[out], c = tip.center
        tip.bend = {a, b, origin: [c[0]+(b[0]-a[0])*0.5,
                                    c[1]+(b[1]-a[1])*0.5,
                                    c[2]+(b[2]-a[2])*0.5]}
    } else tip.bend = null
    tip.left = tip.round ? Math.PI / 4 : incoming < 0 || out < 0 ? 0.5 : 1
    if (out >= 0) {
        tip.cell += s.offsets[out]
        s.taken[tip.cell] = 1
        ++s.used
    }
    ++tip.steps
}

// Advance by physical distance. Small chords along each quarter-circle
// produce the same bend at different frame rates.
function advance(s, amount, draw, cfg = defaults) {
    for (const tip of s.tips) {
        let remaining = amount
        while (remaining > 1e-7) {
            if (tip.left < 1e-7) {
                if (tip.out < 0 && tip.steps > 0) {
                    draw(tip.position, tip.position, 0.325, tip.color)
                    if (!start(s, tip)) return false
                }
                plan(s, tip, cfg)
            }
            const a = s.axes[tip.incoming] || [0, 0, 0]
            const b = s.axes[tip.out] || [0, 0, 0]
            const first = tip.incoming < 0
            let step = Math.min(remaining, tip.left)
            if (tip.round) step = Math.min(step, Math.PI / 20)
            if (tip.ball && tip.progress < 0.5) step = Math.min(step, 0.5 - tip.progress)
            remaining -= step
            tip.left -= step
            tip.progress += step
            const t = tip.progress
            const u = tip.round ? 0.5 * (Math.sin(t * 2) - 1) : Math.min(0, t - 0.5)
            const v = tip.round ? 0.5 * (1 - Math.cos(t * 2)) : first ? t : Math.max(0, t - 0.5)
            const c = tip.center
            const end = [c[0]+u*a[0]+v*b[0], c[1]+u*a[1]+v*b[1], c[2]+u*a[2]+v*b[2]]
            if (tip.bend) {
                tip.bend.sin = 1 + 2*u
                tip.bend.cos = 1 - 2*v
            }
            draw(tip.position, end, 0.255, tip.color, tip.bend)
            if (tip.ball && t === 0.5) draw(end, end, 0.382, tip.color)
            tip.position = end
        }
    }
    return s.tips.length > 0
}
