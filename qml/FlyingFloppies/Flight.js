// Mirror the gallery's settings.json in the self-contained QML scene.
const fields = [
    {key:"flightSpeed", label:"Flight speed (%)", min:10, max:300, step:5, default:100},
    {key:"variation", label:"Speed variation (%)", min:0, max:80, step:5, default:35},
    {key:"flybyRate", label:"Fast flybys (%)", min:0, max:500, step:10, default:100}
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

// Coordinates are in pixels on a 450-pixel-high stage. A tick takes 60 ms.
const slope = 0.47
const gold = 7
const floppy525 = 8

function random(s) {
    s.seed = (1664525 * s.seed + 1013904223) >>> 0
    return s.seed / 4294967296
}

function delay(s, seconds, spread) {
    return Math.round((seconds + random(s) * spread) / 0.06)
}

function create(seed, width) {
    const s = { seed, width, disks: [], goldIn: 0, vintageIn: 0,
                dash: {active:false, x:-120, base:0, phase:0, color:0, size:1} }
    s.goldIn = delay(s, 55, 75)
    s.vintageIn = delay(s, 160, 160)
    s.dashIn = delay(s, 9, 9)

    // Parallel paths have different speeds. Disks sharing one path keep their spacing.
    const span = 450 + width * slope
    const lanes = Math.max(4, Math.round(span / 114))
    const depth = [0.75, 0.57, 0.96, 0.68, 0.90, 0.59, 0.80]
    const start = Math.floor(random(s) * depth.length)
    let color = Math.floor(random(s) * 7)
    for (let lane = 0; lane < lanes; ++lane) {
        const base = (lane + 0.5) * span / lanes
        const left = Math.max(-100, (base - 530) / slope)
        const right = Math.min(width + 100, (base + 80) / slope)
        const length = right - left
        const count = Math.max(1, Math.round(length / 340))
        const size = depth[(lane + start) % depth.length]
        const speed = 0.35 + size * 1.62 + random(s) * 0.18
        const offset = count === 1 ? 0.35 + random(s)*0.3 : random(s)
        const first = s.disks.length
        for (let j = 0; j < count; ++j) {
            s.disks.push({
                x: left + (j + offset) * length / count, base: base, left: left, length: length,
                ahead: count === 1 ? -1 : first + (j + count - 1) % count,
                drift: random(s) * 2 - 1,
                speed: speed, size: size, color: color, phase: random(s) * 16,
                rate: 0.67 + random(s) * 0.42, longPath: lane > 0 && lane < lanes-1
            })
            color = (color + 3) % 7
        }
    }
    return s
}

// One extra disk crosses in front of the flock. It never has to queue in a lane.
function flyby(s, cfg, dt) {
    const d = s.dash
    if (!d.active) {
        if (!cfg.flybyRate) return
        s.dashIn -= dt * cfg.flybyRate / 100
        if (s.dashIn > 0) return
        d.base = s.width * slope / 2 + 125 + random(s) * 200
        d.left = Math.max(-100, (d.base - 530) / slope)
        d.x = Math.min(s.width + 100, (d.base + 80) / slope)
        d.speed = (d.x - d.left) / delay(s, 2.4, 1.2)
        d.color = Math.floor(random(s) * 7)
        d.phase = random(s) * 16
        d.active = true
    }
    d.x -= d.speed * dt * Math.sqrt(cfg.flightSpeed / 100)
    d.phase = (d.phase + 2.6 * dt) % 16
    if (d.x <= d.left) {
        d.active = false
        s.dashIn = delay(s, 25, 40)
    }
}

function step(s, cfg = defaults, dt = 1) {
    s.goldIn -= dt
    s.vintageIn -= dt
    flyby(s, cfg, dt)
    const distance = dt * cfg.flightSpeed / 100
    for (const d of s.disks) {
        const pace = 1 + d.drift * cfg.variation / 100
        let dx = d.speed * pace * distance
        if (d.ahead >= 0) {
            const gap = (d.x - s.disks[d.ahead].x + d.length) % d.length
            dx = Math.min(dx, Math.max(0, gap - 165))
        }
        d.x -= dx
        d.phase = (d.phase + d.rate * (0.5 + 0.5 * pace) * dt) % 16
        if (d.x > d.left) continue
        d.x += d.length
        d.color = (d.color + 1 + Math.floor(random(s)*6)) % 7
        d.drift = random(s) * 2 - 1
        d.rate = 0.67 + random(s) * 0.42
        // Both surprises enter from outside the screen, away from the short corner paths.
        if (d.longPath && s.vintageIn <= 0) {
            d.color = floppy525
            s.vintageIn = delay(s, 300, 240)
            s.goldIn = Math.max(s.goldIn, 900)
        } else if (d.longPath && s.goldIn <= 0 && s.vintageIn > 900) {
            d.color = gold
            s.goldIn = delay(s, 125, 125)
        }
    }
}

function pose(d, tick, scale) {
    // Round at display resolution to keep pixel edges steady in flight.
    const zoom = scale || 1
    const bob = Math.cos(d.phase * Math.PI / 8 - 0.6) * 3 * d.size
    return { x: Math.round(d.x * zoom) / zoom, y: Math.round((d.base - slope*d.x + bob) * zoom) / zoom,
             glint: d.color === gold ? tick % 60 : -1,
             size: d.color === floppy525 ? 1.04 : d.color === gold ? 1 : d.size,
             color: d.color, wing: Math.floor(d.phase) + (d.color === gold ? 16 : 0) }
}
