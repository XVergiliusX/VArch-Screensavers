// The sky and all the walls stay black. Only the lights occupy the canvas.
const stars = ["#253457", "#374970", "#526894", "#7d9ec9", "#c5e0ff", "#fff4df"]
const windows = [
    ["#743d1f", "#b5733a", "#eba758", "#ffcf7e", "#ffeac1"],
    ["#63533f", "#ad8957", "#e7c68c", "#ffe9a8", "#fff9db"],
    ["#334064", "#51658d", "#8da9c9", "#c5e0f9", "#effdff"]
]

function random(s) {
    s.seed = (1664525 * s.seed + 1013904223) >>> 0
    return s.seed / 4294967296
}

function create(seed, width) {
    const s = { seed: seed, lights: [], beacons: [], drawn: 0 }
    const roof = new Int16Array(width)
    roof.fill(450)
    const peaks = [0.18 + random(s)*0.18, 0.57 + random(s)*0.21]

    // Start at the front. Each column remembers the highest roof so far.
    for (let layer = 0; layer < 3; ++layer) {
        let x = -6
        while (x < width) {
            const w = 12 + Math.floor(random(s) * (21 + layer * 4))
            const center = x + Math.floor(w / 2)
            const near = Math.min(Math.abs(center / width - peaks[0]), Math.abs(center / width - peaks[1]))
            const hill = Math.max(0, 1 - near * 4.8)
            const tall = layer === 1 && hill > 0.56 && random(s) < 0.46
            const height = layer === 0 ? 9 + random(s)*41
                         : layer === 1 ? 34 + random(s)*55 + hill * (tall ? 117 : 62)
                         : 25 + random(s)*60 + hill*50
            const top = 450 - Math.floor(height)
            const step = tall ? 10 + Math.floor(random(s)*10) : 0
            const pitch = layer === 2 ? 3 : 4 + Math.floor(random(s)*2)
            const color = layer === 2 || random(s)<0.15 ? 2 : Math.floor(random(s)*2)
            const bright = layer === 2 ? 0 : 1 + Math.floor(random(s)*2)
            const pane = layer !== 2 && random(s)<0.55 ? 2 : 1

            for (let px = Math.max(0,x); px < Math.min(x+w,width); ++px) {
                const edge = Math.min(px-x, x+w-1-px)
                const start = top + (edge < 3 ? 2*step : edge < 6 ? step : 0)
                if (edge>0 && (px-x-2) % pitch === 0) {
                    for (let y=top+2; y<roof[px]-2; y+=pitch) {
                        if (y<start || random(s)<0.31) continue
                        const level = Math.floor(random(s)*3) + bright
                        s.lights.push({ x:px, y:y, color:windows[color][level], size:pane, sky:false })
                    }
                }
                roof[px] = Math.min(roof[px], start)
            }
            if (tall && center>3 && center<width-3 && s.beacons.length<7) {
                s.beacons.push({ x:center, y:top-8, period:7+Math.floor(random(s)*6) })
                for (let k=center-2; k<=center+2; ++k) roof[k]=top-11
            }
            x += w + 1 + Math.floor(random(s)*6)
        }
    }

    for (let i=0; i<width*4; ++i) {
        const x = Math.floor(random(s)*width)
        const y = Math.floor(random(s)*450)
        if (y>=roof[x]-1) continue
        const level = Math.floor(Math.pow(random(s),2.6)*6)
        s.lights.push({ x:x, y:y, color:stars[level], size:random(s)<0.006 ? 3 : 1, sky:true })
    }

    // One shuffled list reveals windows and stars in no particular order.
    for (let i=s.lights.length-1; i>0; --i) {
        const j = Math.floor(random(s)*(i+1))
        const swap = s.lights[i]
        s.lights[i] = s.lights[j]
        s.lights[j] = swap
    }
    return s
}

function draw(ctx, s, frame) {
    const lights = s.lights
    const end = Math.floor(lights.length * Math.min(1, (frame + 10) / 1500))
    for (let i=s.drawn; i<end; ++i) {
        const p = lights[i]
        if (p.size === 3) {
            ctx.fillStyle = "#415780"
            ctx.fillRect(p.x-1, p.y, 3, 1)
            ctx.fillRect(p.x, p.y-1, 1, 3)
        }
        ctx.fillStyle = p.size === 3 ? "#ebf9ff" : p.color
        ctx.fillRect(p.x, p.y, p.size === 2 ? 2 : 1, 1)
    }
    s.drawn = end

    // A few points change brightness per tick. The rest are left untouched.
    for (let i=0; i<12 && s.drawn; ++i) {
        const p = lights[Math.floor(random(s)*s.drawn)]
        ctx.fillStyle = p.sky ? (random(s)<0.65 ? p.color : stars[Math.floor(random(s)*6)])
                              : (random(s)<0.72 ? p.color : "#0a0808")
        ctx.fillRect(p.x, p.y, p.size === 2 ? 2 : 1, 1)
    }
    for (let i=0; i<s.beacons.length; ++i) {
        const b = s.beacons[i]
        if (frame < 180+i*45) continue
        const on = (Math.floor(frame/5)+3*i) % b.period < 3
        ctx.fillStyle = on ? "#64131b" : "#110408"
        ctx.fillRect(b.x-1,b.y-1,4,4)
        ctx.fillStyle = on ? "#ff4641" : "#571421"
        ctx.fillRect(b.x,b.y,2,2)
    }
}

function meteor(s) {
    const right = random(s)<0.5
    return { gap: (45 + Math.floor(random(s)*56))*25,
             x: (right ? 0.12 : 0.5) + random(s)*0.35, y: 0.035 + random(s)*0.16,
             dx: (right ? 1 : -1)*(0.16 + random(s)*0.19), dy: 0.12 + random(s)*0.17 }
}
