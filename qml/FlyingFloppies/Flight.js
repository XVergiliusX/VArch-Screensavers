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
    const s = { seed: seed, disks: [], goldIn: 0, vintageIn: 0 }
    s.goldIn = delay(s, 55, 75)
    s.vintageIn = delay(s, 160, 160)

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
        for (let j = 0; j < count; ++j) {
            s.disks.push({
                x: left + (j + offset) * length / count, base: base, left: left, length: length,
                speed: speed, size: size, color: color, phase: random(s) * 16,
                rate: 0.67 + random(s) * 0.42, longPath: lane > 0 && lane < lanes-1
            })
            color = (color + 3) % 7
        }
    }
    return s
}

function step(s) {
    --s.goldIn
    --s.vintageIn
    for (const d of s.disks) {
        d.x -= d.speed
        d.phase = (d.phase + d.rate) % 16
        if (d.x > d.left) continue
        d.x += d.length
        d.color = (d.color + 1 + Math.floor(random(s)*6)) % 7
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
