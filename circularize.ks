runOncePath("0:libraries/utils/format").
runOncePath("0:libraries/utils/utils").
runOncePath("0:libraries/utils/orbit").
runOncePath("0:libraries/utils/ship").
runOncePath("0:libraries/read_line").
runOncePath("0:libraries/steering").
runOncePath("0:maneuver").

function circularizeInput {
    clearScreen.
    if getIspWithError() = 0 { return 1. }

    local targetAlt to inputLine("Target altitude: ", 0):toNumber().
    local precision to inputLine("Precision (default 1000m): ", 1):toNumber(1000).
    circularize(targetAlt, precision).
}

function circularize {
    parameter targetAlt.
    parameter precision to 1000.
    parameter minBurnDuration to 4.
    clearScreen.
    SAS off.
    
    local apoapsisDiff to abs(apoapsis - targetAlt).
    local periapsisDiff to abs(periapsis - targetAlt).
    if apoapsisDiff < precision or periapsisDiff < precision {
        return 0.
    }

    if apoapsis < targetAlt {
        print "Raising apoapsis to " + format(targetAlt) + "m" at (0, 0).
        lock steering to prograde.
        waitAlignmentDirection(prograde).

        lock throttle to 1.
        until apoapsis >= targetAlt.
        lock throttle to 0.
        wait 1.
    }
    else if periapsis > targetAlt {
        print "Lowering periapsis to " + format(targetAlt) + "m" at (0, 0).
        lock steering to retrograde.
        waitAlignmentDirection(retrograde).

        lock throttle to 1.
        until periapsis <= targetAlt.
        lock throttle to 0.
        wait 1.
    }
    clearScreen.

    local timeAtAlt to timeAtAltitude(targetAlt).
    local circSpeed to circularSpeed(targetAlt).
    local velAtTime to speedAtAltitude(targetAlt).

    local angle to firstAngleAtAltitude(targetAlt).

    local progradeBurn to circSpeed*cos(-angle) - velAtTime.
    local radialBurn to circSpeed*sin(-angle).
    
    local totalBurn to sqrt(progradeBurn^2 + radialBurn^2).

    add node(
        timeAtAlt,
        radialBurn,
        0,
        progradeBurn
    ).
    lock steering to nextnode:burnvector.
    print "Steering to burn vector" at (0, 0).
    waitAlignment(nextnode:burnvector).

    // Not rotated in time for the burn
    if timeAtAlt - time:seconds < max(minBurnDuration, burnDuration(1, totalBurn)) {
        clearScreen.
        print "Not enough time for burn" at (0, 0).
        if hasNode { remove nextNode. }
        until time:seconds >= timeAtAlt {
            print "Seconds until next calc: " + round(timeAtAlt - time:seconds, 0) + "              " at (0, 1).
        }
        circularize(targetAlt, precision).
        return 0.
    }

    if executeManeuver(minBurnDuration, false) {
        return 0.
    }
    wait(1).
    unlock all.

    set apoapsisDiff to abs(apoapsis - targetAlt).
    set periapsisDiff to abs(periapsis - targetAlt).
    if apoapsisDiff > precision or periapsisDiff > precision {
        circularize(targetAlt, precision, minBurnDuration).
    }
    return 0.
}

function circularizeApoapsis {
    local diff to circularDifference(apoapsis).
    add node(time:seconds + eta:apoapsis, 0, 0, diff).
    executeManeuver(5).
}

function circularizePeriapsis {
    local diff to circularDifference(periapsis).
    add node(time:seconds + eta:periapsis, 0, 0, diff).
    executeManeuver(5).
}

function circularizePeriod {
    clearScreen.
    if getIspWithError() = 0 { return 1. }

    local targetAlt to inputLine("Circular altitude (m): ", 0):toNumber(-1).
    if targetAlt <= 0 {
        print "Enter a valid altitude above 0 m." at (0, 2).
        terminal:input:getchar().
        return 1.
    }

    circularize(targetAlt, 20).
    local targetPeriod to orbitPeriod(body:radius + targetAlt).

    until abs(targetPeriod - orbit:period) <= 1 {
        local apsisAlt to 0.
        local apsisTime to 0.
        if orbit:period < targetPeriod {
            set apsisAlt to periapsis.
            set apsisTime to time:seconds + orbit:eta:periapsis.
        }
        else {
            set apsisAlt to apoapsis.
            set apsisTime to time:seconds + orbit:eta:apoapsis.
        }

        local targetSemiMajorAxis to periodToSemiMajorAxis(targetPeriod).
        local apsisRadius to body:radius + apsisAlt.
        local currentSpeed to speedAtAltitude(apsisAlt).
        local targetSpeed to sqrt(body:mu * (2 / apsisRadius - 1 / targetSemiMajorAxis)).
        local deltaV to targetSpeed - currentSpeed.

        add node(apsisTime, 0, 0, deltaV).
        if executeManeuver(5, false) <> 0 {
            return 1.
        }
    }

    clearScreen.
    print "Orbit period is within 1 second of target." at (0, 0).
    print "Target: " + formatTime(targetPeriod, 3) at (0, 2).
    print "Current: " + formatTime(orbit:period, 3) at (0, 3).
    print "Press any key to exit" at (0, 5).
    terminal:input:getchar().
    return 0.
}
