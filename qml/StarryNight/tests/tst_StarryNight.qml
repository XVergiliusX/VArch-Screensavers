import QtQuick
import QtTest
import ".."
import "../Night.js" as Night

TestCase {
    id: test
    name: "StarryNight"
    when: windowShown
    width: 800
    height: 450
    visible: true

    StarryNight { id: scene; anchors.fill: parent; playing: false; seed: 782524 }
    readonly property var sky: scene.children[0]

    function init() {
        scene.playing = false
        scene.gameMode = false
        scene.showComplete = Qt.binding(() => scene.gameMode)
        scene.saverSettings = ({})
        scene.restart()
    }

    function test_liveControls() {
        const saved = {density: 0, clarity: 225}
        scene.saverSettings = saved
        scene.playing = true
        function tap(action) {
            scene.gameAction(action, true)
            scene.gameAction(action, false)
        }
        tap("right")
        compare(scene.config.meteorRate,100)
        scene.gameMode = true
        verify(scene.showComplete)
        tap("back")
        tap("back")
        tap("left")
        compare(scene.config.density,-5)
        compare(sky.y,scene.height)
        const snapshot = JSON.stringify(scene.defaultValues)
        scene.pendingDefaults = snapshot
        tap("left")
        compare(scene.config.density,-10)
        tap("restore")
        compare(scene.config.density,0)
        compare(scene.pendingDefaults,snapshot)
        compare(JSON.parse(scene.pendingDefaults).density,-5)
        scene.pendingDefaults = undefined
        tap("left")
        tap("unknown")
        compare(scene.config.clarity,225)
        scene.gameMode = false
        tap("right")
        compare(scene.config.density,-5)
        compare(saved.density,0)
        scene.gameMode = true
        tap("forward")
        tap("right")
        compare(scene.config.revealTime,61)
        scene.gameMode = false
        compare(scene.frame,0)
        scene.saverSettings = {density: 75}
        compare(scene.config.density,75)
        compare(scene.config.revealTime,60)
    }

    function test_ranges() {
        const defaults = Night.options({})
        compare(Night.options({height: -10, density: 3, litWindows: "99", meteorRate: 9999}), defaults)
        const limits = {}
        for (const f of Night.controls()) {
            verify(f.min < f.marks[0] && f.marks[0] < f.default)
            verify(f.default < f.marks[1] && f.marks[1] < f.max)
            for (const mark of f.marks) compare((mark-f.min)%f.step,0)
            limits[f.key] = f.max
        }
        for (const w of [200, 800, 1200]) {
            for (let i=0; i<10; ++i) {
                const s = Night.create(i*1953, w, limits)
                verify(s.beacons.length <= 7 && s.lights.length <= w*50)
                compare(s.galaxy,1)
                for (const p of s.lights) {
                    if (!(p.x>=0 && p.x<w && p.y>=0 && p.y<450 && p.color)) fail("Out of range")
                }
                const m = Night.meteor(s, 500)
                verify(m.y + m.dy < s.skyScale*0.49)
                verify(m.gap >= 9*25 && m.gap <= 20*25 && m.gap%5 === 0)
                for (const rate of [-200,700]) {
                    const p = Night.meteor(s, rate)
                    compare(p.gap,5)
                    verify(!("trails" in p))
                    verify(rate*p.dy>0 && p.y+p.dy>=0 && p.y+p.dy<=1)
                    verify(p.x+p.dx>=0 && p.x+p.dx<=1)
                }
            }
        }
    }

    function test_invertedCity() {
        scene.saverSettings = {density:-50, litWindows:-35, clarity:-75, revealTime:0, meteorRate:-200}
        tryVerify(() => sky.night !== null)
        compare(sky.y,scene.height)
        compare(sky.transform[0].yScale,-1)
        compare(sky.night.fog,1)
        compare(sky.night.outline,1)
        compare(sky.night.lights.length,0)
        scene.advance()
        verify(scene.flight.dy < 0)
        scene.saverSettings = {density:-50, clarity:275, litWindows:135, revealTime:0}
        tryVerify(() => sky.night !== null && sky.night.drawn > 0)
        compare(sky.night.drawn,sky.night.lights.length)
        scene.showMeteor(true)
        verify(scene.flight.y>0.5 && scene.flight.y+scene.flight.dy<1)
        scene.saverSettings = {revealTime:900}
        compare(sky.y,0)
        compare(scene.cycle,22550)
        scene.frame=7500
        tryVerify(() => sky.night !== null && sky.night.drawn < sky.night.lights.length/2)
        scene.frame=22500
        scene.advance()
        tryVerify(() => sky.night.drawn === sky.night.lights.length)
    }

    function test_independent_sliders() {
        function skyline(values) {
            const s = Night.create(782524, 800, values)
            let high=0, stars=0, rooms=0
            for (const p of s.lights) {
                if (p.sky) ++stars
                else { ++rooms; high=Math.max(high,450-p.y) }
            }
            return {high, stars, rooms}
        }
        const base = skyline({})
        compare(skyline({density:0}).rooms, 0)
        compare(skyline({litWindows:0}).rooms, 0)
        compare(skyline({clarity:0}).stars, 0)
        compare(skyline({clarity:0}).rooms, base.rooms)
        compare(skyline({litWindows:0}).stars, base.stars)
        verify(skyline({litWindows:100}).rooms > base.rooms)
        verify(skyline({clarity:200}).stars > base.stars)
        verify(skyline({density:25}).rooms < base.rooms)
        verify(skyline({heightSpread:0}).high < base.high)
        verify(skyline({heightSpread:180}).high > base.high)
        verify(skyline({height:40}).high < base.high)
        verify(skyline({height:170}).high > base.high)
    }

    function test_meteorRate() {
        scene.saverSettings = { meteorRate: 500 }
        tryVerify(() => sky.night !== null)
        verify(scene.nextMeteor>=120 && scene.nextMeteor<=210)
        scene.nextMeteor = 5
        scene.advance()
        verify(!!scene.flight)
        scene.advance()
        scene.saverSettings = {meteorRate:0}
        compare(scene.flight,null)
        tryVerify(() => sky.night !== null)
        const count = sky.night.drawn
        for (let i=0; i<25; ++i) scene.advance()
        tryVerify(() => sky.night.drawn>count)
        scene.frame = scene.cycle - 1
        scene.advance()
        compare(scene.flight,null)
        tryVerify(() => sky.night !== null)
        scene.showMeteor(true)
        verify(!!scene.flight)
    }

    function test_oneMeteorAtATime() {
        for (const seconds of [24,45,75,100]) {
            for (let rate=10; rate<700; rate+=10)
                verify(Night.delay(seconds,rate+10) <= Night.delay(seconds,rate))
            for (let rate=-10; rate>-200; rate-=10)
                verify(Night.delay(seconds,rate-10) <= Night.delay(seconds,rate))
        }
        for (const rate of [-200,540,700]) {
            scene.saverSettings = {meteorRate:rate, revealTime:60}
            scene.restart()
            tryVerify(() => sky.night !== null)
            scene.nextMeteor = 5
            scene.advance()
            const flight = scene.flight
            verify(flight && !("trails" in flight))
            verify(flight.gap >= 5 && flight.gap < 9*25)
            for (let n=1; n<25; ++n) {
                scene.advance()
                scene.showMeteor(true)
                verify(scene.flight === flight)
                compare(scene.flightFrame,n)
            }
            scene.advance()
            compare(scene.flight,null)
            compare(scene.nextMeteor,flight.gap)
            for (let t=5; t<flight.gap; t+=5) {
                scene.advance()
                compare(scene.flight,null)
            }
            scene.advance()
            verify(!!scene.flight && scene.flight !== flight)
        }
    }

    function test_shortCitiesKeepMeteorClock() {
        scene.saverSettings = {revealTime:3, meteorRate:100}
        scene.restart()
        compare(scene.cycle,125)
        const due = scene.nextMeteor
        for (let i=1; i<=3; ++i) {
            const old = scene.seed
            tryVerify(() => sky.night !== null && sky.night.drawn < sky.night.lights.length/20)
            for (let n=0; n<15; ++n) scene.advance()
            tryVerify(() => sky.night.drawn === sky.night.lights.length)
            compare(sky.opacity,1)
            for (let n=0; n<5; ++n) scene.advance()
            verify(scene.fading)
            for (let n=0; n<25; ++n) scene.advance()
            verify(scene.seed !== old)
            compare(scene.frame,0)
            compare(scene.nextMeteor,due-125*i)
        }
        tryVerify(() => sky.night !== null)
        scene.frame = scene.cycle-5
        scene.showMeteor(true)
        const flight = scene.flight
        for (let i=0; i<5; ++i) scene.advance()
        compare(scene.frame,0)
        compare(scene.flightFrame,5)
        verify(scene.flight === flight)
    }

    function test_instantCityAndEditor() {
        scene.saverSettings = {revealTime:0, meteorRate:0}
        scene.restart()
        const old = scene.seed
        compare(scene.cycle,250)
        scene.gameMode = true
        for (let i=0; i<120; ++i) scene.advance()
        compare(scene.seed,old)
        compare(sky.opacity,1)
        scene.gameMode = false
        compare(scene.frame,0)
        scene.frame = scene.cycle-1
        scene.advance()
        verify(scene.seed !== old)
        tryVerify(() => sky.night !== null && sky.night.drawn === sky.night.lights.length)
    }

    function test_stable_sky() {
        function upperSky(height) {
            return Night.create(532931, 800, {height:height}).lights
                .filter(p => p.sky && p.y < 90)
                .map(p => p.x+":"+p.y+":"+p.color+":"+p.size).sort().join(",")
        }
        compare(upperSky(40), upperSky(100))
        compare(upperSky(170), upperSky(100))
    }

    function test_reveal() {
        scene.saverSettings = {revealTime: 5}
        scene.frame = 125
        tryVerify(() => sky.night !== null && sky.night.drawn === sky.night.lights.length)
        scene.saverSettings = {revealTime:150}
        tryVerify(() => sky.night !== null && sky.night.drawn < sky.night.lights.length/20)
        scene.showComplete = true
        tryVerify(() => sky.night !== null && sky.night.drawn === sky.night.lights.length)
        scene.showComplete = false
        compare(scene.frame, 3750)
        scene.saverSettings = {density:0, clarity:0}
        tryVerify(() => sky.night !== null && sky.night.lights.length===0)
        compare(sky.night.beacons.length,0)
    }

    function test_lightBudget() {
        for (const w of [200, 450, 800, 1200]) {
            for (let seed=1; seed<=10; ++seed) {
                const state = Night.create(seed*97871, w)
                verify(state.lights.length > w*3 && state.lights.length < w*14)
                verify(state.beacons.length <= 7)
                for (const p of state.lights) {
                    if (!(p.x>=0 && p.x<w && p.y>=0 && p.y<450 && p.color))
                        fail("Invalid light")
                }
                const m = Night.meteor(state)
                verify(m.x + m.dx > 0 && m.x + m.dx < 1)
                verify(m.y + m.dy < 0.5)
            }
        }
    }

    function test_starsFadeBeforeSettling() {
        scene.saverSettings = {density:0, meteorRate:0, revealTime:3}
        scene.playing = true
        tryVerify(() => sky.night !== null && sky.children[0].opacity > 0.02)
        const layer = sky.children[0]
        verify(layer.opacity < 1)
        compare(sky.night.steady,0)
        scene.playing = false
        const level = layer.opacity
        wait(240)
        compare(layer.opacity,level)
        scene.playing = true
        tryVerify(() => layer.opacity > level && sky.children[1].opacity > 0)
        tryVerify(() => sky.night.steady > 0)
        scene.gameMode = true
        tryVerify(() => sky.night !== null && sky.night.steady === sky.night.lights.length)
    }

    function test_starTiming() {
        for (const duration of [1,3,60,900]) {
            const s = Night.create(1551, 200, {revealTime:duration})
            const last = s.reveal - Night.layers*5
            compare(Night.starEnd(s,-5),0)
            // A sparse sky can have fewer points than 200 ms intervals.
            verify(Night.starEnd(s,Math.floor(last/2))>0)
            verify(Night.starEnd(s,Math.floor(last/2))<s.lights.length)
            verify(Night.starEnd(s,last-5)<s.lights.length)
            compare(Night.starEnd(s,last),s.lights.length)
        }
        const instant = Night.create(1551,200,{revealTime:0})
        compare(Night.starEnd(instant,-Night.layers*5),instant.lights.length)
    }

    function test_buildUp() {
        const s = Night.create(1551, 800)
        const count = s.lights.length
        let calls = 0
        const ctx = { fillStyle: "", fillRect: function() { ++calls } }
        Night.draw(ctx, s, 0)
        verify(s.drawn > 0 && s.drawn < count*0.01)
        Night.draw(ctx, s, 750)
        verify(s.drawn > count/2 && s.drawn < count*0.52)
        Night.draw(ctx, s, 1500)
        compare(s.drawn, count)
        compare(s.steady, count)
        calls = 0
        Night.draw(ctx, s, 1650)
        verify(calls > 0 && calls <= 26)
        compare(s.lights.length, count)
    }

    function test_flightAndNewCity() {
        scene.seed = 1234
        tryVerify(() => sky.night !== null)
        verify(scene.nextMeteor >= 24*25 && scene.nextMeteor <= 42*25)
        scene.nextMeteor = 5
        scene.advance()
        verify(!!scene.flight)
        for (let i=0; i<25; ++i) scene.advance()
        compare(scene.flight, null)
        verify(scene.nextMeteor >= 45*25 && scene.nextMeteor <= 100*25)
        compare(scene.cycle,62*25)
        scene.frame = scene.cycle - 1
        scene.advance()
        compare(scene.frame, 0)
        verify(scene.seed !== 1234)
        tryVerify(() => sky.night !== null && sky.night.drawn < 100)
    }

    function test_pause() {
        scene.playing = true
        tryVerify(() => scene.frame > 0)
        scene.playing = false
        const paused = scene.frame
        wait(310)
        compare(scene.frame, paused)
        scene.visible = false
        scene.playing = true
        wait(310)
        compare(scene.frame, paused)
        scene.visible = true
        tryVerify(() => scene.frame > paused)
        scene.playing = false
    }

    function test_resolution() {
        width = 3840
        height = 2160
        compare(sky.width, 800)
        compare(sky.height, 450)
        width = 7680
        compare(sky.width, 1200)
        width = 800
        height = 450
    }
}
