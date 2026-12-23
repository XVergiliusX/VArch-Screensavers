// One small state per runner. All distances are pixels on the 800 x 450 track.
function random(race) {
    race.seed = (1664525 * race.seed + 1013904223) >>> 0
    return race.seed / 4294967296
}

function create(seed) {
    const race = { seed: seed, rats: [], countdown: 36, finished: 0, hold: 75, leader: -1 }
    const first = ["SIR", "LADY", "TINY", "MAX", "EDDY", "MISS", "DR.", "LUCKY",
                   "BILLY", "FLASH", "LIL", "CAPT.", "FAT", "LAZY", "ROXY", "PIP"]
    const last = ["GOUDA", "BRIE", "SNOOZ", "BEAN", "CRUMB", "DASH", "FETA", "FLOOF",
                  "BOLT", "CHEEZ", "NIBBS", "SWISS", "PAWS", "TOAST", "TURBO", "ZIPP"]
    function draw(words) {
        return words.splice(Math.floor(random(race) * words.length), 1)[0]
    }
    for (let i = 0; i < 3; ++i) {
        const radius = 96 - 32 * i
        race.rats.push({
            name: draw(first) + " " + draw(last), radius: radius, lap: 2 * (560 + 210 + Math.PI * radius),
            distance: -24, speed: 0, action: "READY", ticks: 0, place: 0
        })
    }
    return race
}

function choose(race, rat) {
    const roll = random(race)
    rat.ticks = 14 + Math.floor(52 * random(race))
    rat.speed = 0
    if (roll < 0.13 && rat.distance >= 0) {
        rat.action = "NAP"
        rat.ticks += 65
    } else if (roll < 0.34 && rat.distance >= 0) {
        rat.action = "SNIFF"
    } else {
        const back = roll < (race.finished ? 0.49 : 0.59) && rat.distance > 0
        rat.action = back ? "BACK" : "RUN"
        rat.speed = (back ? -1 : 1) * (1.4 + random(race) * 1.8) * rat.lap / 1850
    }
}

// One tick every 80 ms. Keep the final standings on screen for six seconds.
function step(race) {
    if (race.countdown > 0) {
        --race.countdown
        return true
    }
    for (const rat of race.rats) {
        if (rat.place) {
            rat.distance = Math.min(rat.lap + 24, rat.distance + 2)
            continue
        }
        if (rat.ticks <= 0) choose(race, rat)
        --rat.ticks
        rat.distance += rat.speed
        if (rat.speed < 0 && rat.distance <= 0) {
            rat.distance = 0
            rat.ticks = 0
        }
        if (rat.distance >= rat.lap) {
            rat.place = ++race.finished
            rat.action = ["", "1ST", "2ND", "3RD"][rat.place]
        }
    }
    race.leader = leader(race.rats)
    return race.finished < 3 || --race.hold > 0
}

// Compare fractions of a lap. The winner keeps the glow until the next start.
function leader(rats) {
    let best = 0, index = -1
    for (let i = 0; i < rats.length; ++i) {
        const rat = rats[i]
        if (rat.place === 1) return i
        const progress = rat.distance / rat.lap
        if (progress > best) {
            best = progress
            index = i
        }
    }
    return index
}

// The second half of the track is the first half rotated by 180 degrees.
function pose(rat, frame) {
    const r = rat.radius
    const turn = Math.PI * r / 2
    const half = rat.lap / 2
    const distance = (rat.distance + 280) % rat.lap
    const d = distance % half
    let x, y, angle
    if (d < 560) {
        x = 120 + d
        y = 120 - r
        angle = 0
    } else if (d < 560 + turn) {
        angle = (d - 560) / r
        x = 680 + r * Math.sin(angle)
        y = 120 - r * Math.cos(angle)
    } else if (d < 770 + turn) {
        angle = Math.PI / 2
        x = 680 + r
        y = 120 + (d - 560 - turn)
    } else {
        angle = Math.PI / 2 + (d - 770 - turn) / r
        x = 680 + r * Math.sin(angle)
        y = 330 - r * Math.cos(angle)
    }
    if (distance >= half) {
        x = 800 - x
        y = 450 - y
        angle += Math.PI
    }
    if (rat.speed < 0) angle += Math.PI
    let sprite = frame % 4
    if (rat.action === "NAP") sprite = 6 + (frame >> 3 & 1)
    else if (rat.action === "SNIFF") sprite = 4 + (frame >> 1 & 1)
    else if (rat.action === "READY" || rat.distance >= rat.lap + 24) sprite = 4 + (frame >> 4 & 1)
    return { x: Math.round(x), y: Math.round(y), heading: Math.round(angle * 8 / Math.PI) % 16,
             sprite: sprite }
}

// Names are independent of the motion generator. Changing the lineup never
// resets a runner's position, animation, nap or finish time.
function clean(text) {
    return typeof text === "string" ? text.trim().replace(/\s+/g," ") : ""
}

function validName(name) {
    return name.length > 0 && name.length <= 16
        && !/[\x00-\x1f\x7f-\x9f,;\u200b-\u200f\u202a-\u202e\u2060-\u206f\ufeff]/.test(name)
}

function unique(words) {
    const seen = new Set()
    const result = []
    for (const word of words) {
        const name = clean(word)
        const key = name.toUpperCase()
        if (!name || seen.has(key)) continue
        seen.add(key)
        result.push(name)
    }
    return result
}

function roster(data) {
    // The gallery may deliver a QVariantList rather than a JS Array.
    const raw = data?.names
    const list = []
    if (raw && typeof raw === "object" && Number.isInteger(raw.length)) {
        for (let i=0; i<Math.min(64,raw.length); ++i) list.push(raw[i])
    }
    const names = unique(list).filter(validName)
    const mode = data?.mode === "pool" && names.length >= 3 ? "pool"
               : data?.mode === "random" ? "random" : "mixed"
    return {names, mode}
}

function lineup(seed, race, pool) {
    const usual = race.rats.map(r => r.name)
    if (!pool.names.length || pool.mode === "random") return usual
    const rng = {seed: seed ^ 0x3c6ef372}
    const available = pool.names.slice()
    const count = pool.mode === "pool" ? 3 : Math.min(available.length, 1 + Math.floor(random(rng)*2))
    const result = []
    while (result.length < count)
        result.push(available.splice(Math.floor(random(rng)*available.length),1)[0])
    // Even a user called SIR GOUDA should not meet their twin on the track.
    const reserved = pool.names.map(n => n.toUpperCase())
    for (let i=0; result.length<3; ++i) {
        const next = usual[i] || ("RAT " + (i-2))
        if (!reserved.includes(next)) result.push(next)
    }
    for (let i=2; i>0; --i) {
        const j = Math.floor(random(rng)*(i+1))
        const swap = result[i]
        result[i] = result[j]
        result[j] = swap
    }
    return result
}

function taken(names, index, name) {
    const key = name.toUpperCase()
    return names.some((n,i) => i !== index && n.toUpperCase() === key)
}

function rename(names, index, input) {
    const name = clean(input)
    if (index < 0 || index >= names.length || !validName(name) || taken(names,index,name)) return names
    const next = names.slice()
    next[index] = name
    return next
}
