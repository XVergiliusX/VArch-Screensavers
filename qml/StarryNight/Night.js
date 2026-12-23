// The original black sky gains a backdrop only outside the marked ranges.
const stars = ["#253457", "#374970", "#526894", "#7d9ec9", "#c5e0ff", "#fff4df"]
const windows = [
    ["#743d1f", "#b5733a", "#eba758", "#ffcf7e", "#ffeac1"],
    ["#63533f", "#ad8957", "#e7c68c", "#ffe9a8", "#fff9db"],
    ["#334064", "#51658d", "#8da9c9", "#c5e0f9", "#effdff"]
]

// The standalone preview uses the same range definitions as VArch's settings.json.
function controls() {
    function range(key, label, min, max, step, value, low, high) {
        return {type:"range", key, label, min, max, step, default:value, marks:[low,high]}
    }
    return [
        range("meteorRate", "Meteor frequency (%)", -200, 700, 10, 100, 0, 500),
        range("heightSpread", "Height variation (%)", -60, 240, 5, 100, 0, 180),
        range("density", "Building density (%)", -50, 200, 5, 100, 0, 150),
        range("height", "Average height (%)", 0, 210, 5, 100, 40, 170),
        range("clarity", "Sky clarity (%)", -75, 275, 5, 100, 0, 200),
        range("litWindows", "Lit windows (%)", -35, 135, 1, 69, 0, 100),
        range("revealTime", "Reveal time (s)", 0, 900, 1, 60, 5, 150)
    ]
}

const fields = controls()
const neon = [
    ["#c03b71","#ff5486","#ff7798","#ffbe89","#fff1c8"],
    ["#235ac9","#317ced","#42cffe","#64ffef","#daffff"],
    ["#563d98","#854dd7","#b079ff","#f68dff","#ffc8fe"]
]
function options(values) {
    const result = {}
    for (const f of fields) {
        const value = values && values[f.key]
        result[f.key] = Number.isFinite(value) && value >= f.min && value <= f.max
            && (value - f.min) % f.step === 0 ? value : f.default
    }
    return result
}

function random(s) {
    s.seed = (1664525 * s.seed + 1013904223) >>> 0
    return s.seed / 4294967296
}

// Traverse the visible windows of a single building. The front layer masks
// the layers behind it. Keep the original random sequence even for dark rooms.
function building(s, roof, b, lit) {
    const top = 450 - Math.floor(b.height)
    const center = b.x + Math.floor(b.w/2)
    for (let px = Math.max(0,b.x); px < Math.min(b.x+b.w,roof.length); ++px) {
        const edge = Math.min(px-b.x, b.x+b.w-1-px)
        const start = top + (edge < 3 ? 2*b.step : edge < 6 ? b.step : 0)
        if (edge>0 && (px-b.x-2) % b.pitch === 0) {
            for (let y=top+2; y<roof[px]-2; y+=b.pitch) {
                if (y<start) continue
                const chance = random(s)
                const tint = chance >= 0.31 ? random(s) : (chance*213) % 1
                if (!s.lights || chance < (100-lit)/100) continue
                const level = Math.floor(tint*3) + b.bright
                const boost = (lit-100)/35
                const bright = boost > 0 && tint < boost
                const palette = bright ? neon : windows
                const size = bright && chance < boost*0.8 ? 4 : b.pane
                s.lights.push({x:px, y:y, color:palette[b.color][level], size, sky:false})
            }
        }
        roof[px] = Math.min(roof[px], start)
    }
    if (b.step && center>3 && center<roof.length-3 && s.beacons.length<7) {
        s.beacons.push({ x:center, y:top-8, period:7+Math.floor(random(s)*6) })
        for (let k=center-2; k<=center+2; ++k) roof[k]=Math.min(roof[k],top-11)
    }
}

function create(seed, width, values) {
    const cfg = options(values)
    const s = { seed:seed, lights:[], beacons:[], drawn:0, steady:0, reveal:cfg.revealTime*25 }
    const roof = new Int16Array(width).fill(450)
    // Only custom skylines need a reference roof. It keeps all subsequent
    // buildings in place when a slider changes the number of window rows.
    const custom = cfg.height !== 100 || cfg.heightSpread !== 100 || cfg.density !== 100
    const layout = custom ? { seed:seed, lights:null, beacons:[] } : s
    const density = cfg.density < 0 ? -cfg.density*3 : cfg.density
    const packed = Math.max(0, (density-150)/50)
    const inverted = Math.max(0,-cfg.heightSpread/60)
    const rugged = Math.max(0,(cfg.heightSpread-180)/60)
    const high = Math.max(0,(cfg.height-170)/40)
    const low = Math.max(0,(40-cfg.height)/40)
    const spread = cfg.heightSpread + rugged*500 - inverted*300
    const limit = 322 + 102*Math.max(high,rugged,inverted)
    const scale = Math.max(1,density/100 + packed*0.75)
    const span = Math.round(width * scale)
    const reference = custom ? new Int16Array(span).fill(450) : roof
    const choice = {seed: seed ^ 0x4ab79d25}
    const peaks = [0.18 + random(layout)*0.18, 0.57 + random(layout)*0.21]

    for (let layer = 0; layer < 3; ++layer) {
        let x = -6
        while (x < span) {
            const w = 12 + Math.floor(random(layout) * (21 + layer * 4))
            const center = x + Math.floor(w / 2)
            const near = Math.min(Math.abs(center / span - peaks[0]), Math.abs(center / span - peaks[1]))
            const hill = Math.max(0, 1 - near * 4.8)
            const tall = layer === 1 && hill > 0.56 && random(layout) < 0.46
            const height = layer === 0 ? 9 + random(layout)*41
                         : layer === 1 ? 34 + random(layout)*55 + hill * (tall ? 117 : 62)
                         : 25 + random(layout)*60 + hill*50
            const b = { x, w, height,
                step: tall ? 10 + Math.floor(random(layout)*10) : 0,
                pitch: layer === 2 ? 3 : 4 + Math.floor(random(layout)*2),
                color: layer === 2 || random(layout)<0.15 ? 2 : Math.floor(random(layout)*2),
                bright: layer === 2 ? 0 : 1 + Math.floor(random(layout)*2),
                pane: layer !== 2 && random(layout)<0.55 ? 2 : 1 }
            const windowSeed = layout.seed
            building(layout, reference, b, cfg.litWindows)
            if (custom && random(choice)*100 < density) {
                const mid = layer === 0 ? 30 : layer === 1 ? 94 : 71
                b.x = Math.round(x / scale)
                b.w = Math.round((x+w) / scale) - b.x
                const base = mid + (height-mid)*spread/100 + inverted*mid*1.6
                b.height = Math.min(limit, Math.max(7,base)*(cfg.height + high*270 + low*8)/100)
                if (packed > 0) {
                    b.w = Math.max(5,b.w)
                    b.pitch = Math.max(3,Math.round(b.pitch-packed*1.8))
                }
                b.step = Math.min(Math.floor(b.height/4), Math.round(b.step*Math.abs(cfg.heightSpread)/100))
                s.seed = windowSeed
                building(s, roof, b, cfg.litWindows)
            }
            x += w + 1 + Math.floor(random(layout)*6)
        }
    }

    s.seed = layout.seed
    let highest = 450
    for (const y of roof) highest = Math.min(highest,y)
    s.skyScale = Math.min(1, (highest-3)/220)
    const clear = Math.max(0, Math.min(200,cfg.clarity))
    const count = Math.round(width * 4 * clear/100)
    const falloff = 2.6 + (100-clear)*0.012
    s.fog = Math.max(0,-cfg.clarity/75)
    s.galaxy = Math.max(0,(cfg.clarity-200)/75)
    s.outline = Math.max(0,-cfg.litWindows/35)
    if (s.fog || s.galaxy || s.outline) s.roof = roof
    // Raising a roof must not reshuffle the stars above it. Use a separate
    // sequence only for stars newly revealed behind a shorter building.
    const uncovered = {seed:seed ^ 0x587a24b1}
    for (let i=0; i<count; ++i) {
        const x = Math.floor(random(s)*width)
        const y = Math.floor(random(s)*450)
        const source = y < reference[Math.floor(x*span/width)]-1 ? s : uncovered
        const tint = random(source), sparkle = random(source)
        if (y>=roof[x]-1) continue
        const level = Math.floor(Math.pow(tint,falloff)*6)
        s.lights.push({ x:x, y:y, color:stars[level], size:sparkle<0.006 ? 3 : 1, sky:true })
    }

    if (s.galaxy) {
        // A narrow, irregular band with a few bright knots. Generated just once.
        const dust = ["#465483","#496492","#9b83c2","#e9cafb","#fff2cb","#affffa"]
        const length = Math.round(width*16*s.galaxy)
        for (let i=0; i<length; ++i) {
            const x = Math.floor(random(s)*width)
            const center = 36 + x/width*221 + Math.sin(x/width*15)*10
            const dy = (random(s)+random(s)+random(s)-1.5)*(18+random(s)*110)
            const y = Math.floor(center+dy)
            if (y<0 || y>=roof[x]-1) continue
            const level = Math.floor(Math.pow(random(s),2)*dust.length)
            s.lights.push({x, y, color:dust[level], size:random(s)<0.012 ? 3 : 1, sky:true})
        }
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

// Paint the extreme sky and silhouette only once, behind the emerging points.
function backdrop(ctx,s) {
    const w = s.roof.length
    if (s.fog || s.galaxy) {
        const slope = 221/w
        const rise = 212/(1+slope*slope)
        const g = s.fog ? ctx.createLinearGradient(0,0,0,450)
                        : ctx.createLinearGradient(0,-70,-slope*rise,rise-70)
        if (s.fog) {
            g.addColorStop(0,"#020011")
            g.addColorStop(0.35,"#191341")
            g.addColorStop(0.72,"#983d79")
            g.addColorStop(0.92,"#ff8864")
            g.addColorStop(1,"#ffe39a")
        } else {
            g.addColorStop(0,"#000000")
            g.addColorStop(0.5,"#332265")
            g.addColorStop(0.24,"#151330")
            g.addColorStop(0.75,"#101732")
            g.addColorStop(1,"#000000")
        }
        ctx.globalAlpha = s.fog || s.galaxy
        ctx.fillStyle = g
        for (let x=0; x<w;) {
            const y=s.roof[x]
            let end=x+1
            while (end<w && s.roof[end]===y) ++end
            ctx.fillRect(x,0,end-x,y)
            x=end
        }
        ctx.globalAlpha = 1
    }
    if (s.outline) {
        ctx.globalAlpha = s.outline
        ctx.fillStyle = "#59f7eb"
        for (let x=0; x<w; ++x) {
            const y=s.roof[x]
            const prev=x>0 ? s.roof[x-1] : y
            ctx.fillRect(x,Math.min(y,prev),1,1+Math.abs(y-prev))
        }
        ctx.globalAlpha = 1
    }
}

// Consecutive groups overlap. The last group reaches full brightness exactly
// at the end of the build, even with a one-second reveal.
const layers = 3
function starEnd(s, frame) {
    if (!s.reveal) return s.lights.length
    if (frame < 0) return 0
    const groups = s.reveal/5 - layers + 1
    return Math.floor(s.lights.length * Math.min(1, (Math.floor(frame/5)+1)/groups))
}

function points(ctx, lights, first, end, sky) {
    for (let i=first; i<end; ++i) {
        const p = lights[i]
        if (p.sky !== sky) continue
        if (p.size === 3) {
            ctx.fillStyle = "#415780"
            ctx.fillRect(p.x-1, p.y, 3, 1)
            ctx.fillRect(p.x, p.y-1, 1, 3)
        }
        ctx.fillStyle = p.size === 3 ? "#ebf9ff" : p.color
        ctx.fillRect(p.x, p.y, p.size % 2 ? 1 : 2, p.size === 4 ? 2 : 1)
    }
}

function draw(ctx, s, frame) {
    if (s.roof) {
        backdrop(ctx,s)
        s.roof = null
    }
    const lights = s.lights
    // A short build should also start with only a few lights.
    const first = Math.min(10, s.reveal * 0.01)
    const end = s.reveal ? Math.floor(lights.length * Math.min(1, (frame + first) / s.reveal)) : lights.length
    const steady = starEnd(s,frame - layers*5)
    points(ctx,lights,s.drawn,end,false)
    points(ctx,lights,s.steady,steady,true)
    s.steady = steady
    const settled = Math.min(end,steady)
    s.drawn = end

    // A few points change brightness per tick. The rest are left untouched.
    for (let i=0; i<12 && settled; ++i) {
        const p = lights[Math.floor(random(s)*settled)]
        ctx.fillStyle = p.sky ? (random(s)<0.65 ? p.color : stars[Math.floor(random(s)*6)])
                              : (random(s)<0.72 ? p.color : "#0a0808")
        ctx.fillRect(p.x, p.y, p.size % 2 ? 1 : 2, p.size === 4 ? 2 : 1)
    }
    for (let i=0; i<s.beacons.length; ++i) {
        const b = s.beacons[i]
        if (frame < (180+i*45)*s.reveal/1500) continue
        const on = (Math.floor(frame/5)+3*i) % b.period < 3
        ctx.fillStyle = on ? "#64131b" : "#110408"
        ctx.fillRect(b.x-1,b.y-1,4,4)
        ctx.fillStyle = on ? "#ff4641" : "#571421"
        ctx.fillRect(b.x,b.y,2,2)
    }
}

function intensity(rate) {
    return Math.max(0, rate < 0 ? -rate/200 : (rate-500)/200)
}

// Delay after the previous tail has disappeared. One resting tick is 200 ms.
function delay(seconds, rate) {
    if (!rate) return 0
    const scale = rate < 0 ? 1 : 100/Math.min(500,rate)
    const boost = Math.pow(1 + 4*intensity(rate), rate < 0 ? 4 : 3)
    return 5 * Math.max(1, Math.round(seconds * 5 * scale / boost))
}

function meteor(s, rate = 100) {
    const right = random(s)<0.5
    const gap = delay(45 + Math.floor(random(s)*56),rate)
    const power = intensity(rate)
    if (power) {
        const colors = ["#86d8ff","#ffbd87","#a19bff","#ff899f","#70fff2"]
        const x = random(s)
        const rise = 0.13 + power*(0.2 + random(s)*0.39)
        const start = random(s)*(1-rise)
        return {gap, x, y:rate<0 ? start+rise : start, dy:rate<0 ? -rise : rise,
                dx:(0.5-x)*(0.25+random(s)*0.68), color:colors[Math.floor(random(s)*colors.length)]}
    }
    const x = (right ? 0.12 : 0.5) + random(s)*0.35
    const y = (0.035 + random(s)*0.16)*s.skyScale
    const dx = (right ? 1 : -1)*(0.16 + random(s)*0.19)
    const dy = (0.12 + random(s)*0.17)*s.skyScale
    return {gap,x,y,dx,dy}
}
