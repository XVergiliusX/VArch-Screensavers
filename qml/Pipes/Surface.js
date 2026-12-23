.import "Network.js" as Network

// The camera stays still while the pipes grow. Keep the nearest surface at
// each pixel, so a new bend only needs to draw its own small rectangle.
// This script has its own scope for each QML instance.
const tileSize = 32
let buffer
function setup(ctx, width, height, seed, count, joints) {
    // Reuse a single small image. Keeping a full screen of ImageData alive
    // puts heavy pressure on Qt's JavaScript garbage collector.
    const image = buffer ? buffer.image : ctx.createImageData(tileSize, tileSize)
    buffer = {scene: Network.create(width, height, seed, count, joints),
              depth: new Array(height), image, changed: [], covered: 0}
}

// Intersect camera rays with a finite cylinder and its two hemispherical
// ends. Consecutive capsules join without seams, including inside bends.
function stroke(ctx, buffer, start, end, radius, color, bend) {
    const s = buffer.scene
    const width = s.width, height = s.height, f = s.focal
    const ax = start[0], ay = start[1], az = start[2]
    const bx = end[0], by = end[1], bz = end[2]
    const len = Math.hypot(bx-ax, by-ay, bz-az)
    const inv = len > 1e-8 ? 1/len : 0
    const dx = (bx-ax)*inv, dy = (by-ay)*inv, dz = (bz-az)*inv
    const axisStart = ax*dx + ay*dy + az*dz
    const sphereA = ax*ax + ay*ay + az*az - radius*radius
    const sphereB = bx*bx + by*by + bz*bz - radius*radius
    const cylinder = sphereA - axisStart*axisStart

    // Expand the projected bounds to include oblique rays.
    const pad = 1 + radius * f * 1.1 / (Math.min(az,bz) - radius)
    const x0 = Math.max(0, Math.floor(width/2 + Math.min(ax/az,bx/bz)*f - pad))
    const y0 = Math.max(0, Math.floor(height/2 + Math.min(ay/az,by/bz)*f - pad))
    const x1 = Math.min(width, Math.ceil(width/2 + Math.max(ax/az,bx/bz)*f + pad))
    const y1 = Math.min(height, Math.ceil(height/2 + Math.max(ay/az,by/bz)*f + pad))
    const red = color[0], green = color[1], blue = color[2]
    const rgb = buffer.image.data, changed = buffer.changed
    const invRadius = 1/radius
    for (let top = y0; top < y1; top += tileSize) {
        for (let left = x0; left < x1; left += tileSize)
            paint(left, top, Math.min(x1, left + tileSize), Math.min(y1, top + tileSize))
    }

    function paint(left, top, right, bottom) {
        for (let y = top; y < bottom; ++y) {
            const ry = (y + 0.5 - height/2) / f
            if (!buffer.depth[y]) buffer.depth[y] = new Array(width).fill(0)
            const depth = buffer.depth[y]
            for (let x = left; x < right; ++x) {
                const rx = (x + 0.5 - width/2) / f
                const rr = rx*rx + ry*ry + 1
                const ra = rx*ax + ry*ay + az
                const rd = rx*dx + ry*dy + dz
                const A = rr - rd*rd, B = ra - rd*axisStart
                let hit, along
                if (len > 1e-8 && A > 1e-10) {
                    const det = B*B - A*cylinder
                    if (det < 0) continue
                    hit = (B - Math.sqrt(det))/A
                    along = hit*rd - axisStart
                } else {
                    along = rd >= 0 ? -1 : len + 1
                }
                if (along < 0 || along > len) {
                    const front = along < 0
                    const dot = front ? ra : rx*bx + ry*by + bz
                    const det = dot*dot - rr*(front ? sphereA : sphereB)
                    if (det < 0) continue
                    hit = (dot - Math.sqrt(det))/rr
                    along = front ? 0 : len
                }
                // Fixed-point depth relative to the centre of the grid. Zero is untouched.
                const old = depth[x]
                const z = Math.round((hit - s.distance + 48) * 640)
                if (old && old <= z) continue
                if (!old) ++buffer.covered
                depth[x] = z
                let nx = (rx*hit - ax - along*dx)*invRadius
                let ny = (ry*hit - ay - along*dy)*invRadius
                let nz = (hit - az - along*dz)*invRadius

                // Shade the exact torus normal between the chord endpoints.
                // Keep the sphere normal on the moving cap beyond the arc.
                if (bend) {
                    const a = bend.a, b = bend.b, o = bend.origin
                    const px = rx*hit-o[0], py = ry*hit-o[1], pz = hit-o[2]
                    const u = px*a[0] + py*a[1] + pz*a[2]
                    const v = -(px*b[0] + py*b[1] + pz*b[2])
                    if (u >= 0 && u*bend.cos <= v*bend.sin) {
                        const scale = 0.5 / Math.sqrt(u*u + v*v)
                        nx = px - scale * (a[0]*u - b[0]*v)
                        ny = py - scale * (a[1]*u - b[1]*v)
                        nz = pz - scale * (a[2]*u - b[2]*v)
                        const m = 1 / Math.sqrt(nx*nx + ny*ny + nz*nz)
                        nx *= m
                        ny *= m
                        nz *= m
                    }
                }

                // Coloured diffuse light, a white highlight and a cool rim.
                const light = Math.max(0, -0.39*nx - 0.53*ny - 0.753*nz)
                const view = Math.max(0, -(rx*nx + ry*ny + nz)/Math.sqrt(rr))
                const rim = (1 - view) * (1 - view)
                const spec = Math.max(0, -0.155*nx - 0.207*ny - 0.966*nz)
                const highlight = 250 * Math.pow(spec, 31)
                const falloff = Math.max(0.42, Math.min(1.09, 0.95 - (hit - s.distance)*0.047))
                const tint = (0.18 + 0.88*light + 0.23*rim)*falloff
                const white = (highlight + 18*rim)*falloff
                const r = Math.min(255, red*tint + white)
                const g = Math.min(255, green*tint + white)
                const b = Math.min(255, blue*tint + white + 14*rim)
                const i = ((y - top) * tileSize + x - left) * 4
                changed.push(i)
                rgb[i] = r
                rgb[i+1] = g
                rgb[i+2] = b
                rgb[i+3] = 255
            }
        }
        if (changed.length === 0) return
        // Qt Quick composites the transparent pixels over the existing canvas.
        ctx.putImageData(buffer.image, left, top, 0, 0, tileSize, tileSize)
        for (const i of changed) rgb[i+3] = 0
        changed.length = 0
    }
}

function grow(ctx, distance, cfg) {
    const buf = buffer
    const active = Network.advance(buf.scene, distance, (a, b, r, color, bend) => {
        stroke(ctx, buf, a, b, r, color, bend)
    }, cfg)
    // Count each visible pixel once, even when a new pipe crosses an old one.
    return active && buf.covered * 100 < buf.scene.width * buf.scene.height * cfg.fillLevel
}
