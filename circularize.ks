runOncePath("0:libraries/utils/utils").
runOncePath("0:libraries/utils/orbit").
runOncePath("0:libraries/read_line").
runOncePath("0:libraries/steering").
runOncePath("0:maneuver").

function circularizeInput {
    clearScreen.
    if getIsp() = 0 {
        print "Error: No engines activated".
        print "Press any key to exit".
        terminal:input:getchar().
        return 1.
    }
    local targetAlt to inputLine("Target altitude: ", 0):toNumber().
    local precision to inputLine("Precision (default 1000m): ", 1):toNumber(1000).
    circularize(targetAlt, precision).
}

function circularize {
    parameter targetAlt.
    parameter precision to 1000.
    parameter minBurnTime to 4.
    clearScreen.
    SAS off.
    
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

    // When timeAtAlt is closer than the burntime + 1 min to rotate, wait until after timeAtAlt
    // todo lock on steering and only wait for next if not rotated in time
    if timeAtAlt - time:seconds < burnTime(1, totalBurn) + 60 {
        clearScreen.
        print "Burn too close, wait for next option" at (0, 0).
        until time:seconds >= timeAtAlt {
            print "Seconds until next calc: " + round(timeAtAlt - time:seconds, 0) + "              " at (0, 1).
        }
        circularize(targetAlt, precision).
    }
    
    add node(
        timeAtAlt,
        radialBurn,
        0,
        progradeBurn
    ).

    if executeManeuver(minBurnTime, false) {
        return 0.
    }
    wait(1).
    unlock all.

    local apoapsisDiff to abs(apoapsis - targetAlt).
    local periapsisDiff to abs(periapsis - targetAlt).
    if apoapsisDiff > precision or periapsisDiff > precision {
        // Double the burn time for better precision, but not more than 180s
        circularize(targetAlt, precision, min(180, minBurnTime * 2)).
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

    // Bereken de doelradius en de benodigde circulaire snelheid
    // local body_radius to ship:body:radius.
    // local target_radius to target_altitude + body_radius.
    // local mu to ship:body:mu.
    // local circular_speed to sqrt(mu / target_radius).

    // Burn tot apoapsis of periapsis juiste hoogte heeft
    // Burn verschil snelheid en circulaire snelheid

    // Aligning twee satellieten
    // Verschil in gewilde en huidige angle naar de tijd van de orbit
    // maneuver maken die orbit vertraagd/versneld met gewilde verschil
    // Volgende orbit weer terug zetten

    
