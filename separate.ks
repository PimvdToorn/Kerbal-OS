@lazyGlobal off.
runOncePath("0:libraries/read_line").
runOncePath("0:libraries/utils/orbit").
runOncePath("0:libraries/utils/format").
runOncePath("0:maneuver").

function transferOrbit {
    parameter targetAlt.
    parameter ratio to 2/3.

    local targetRadius to body:radius + targetAlt.
    local targetPeriod to orbitPeriod(targetRadius).
    local transferPeriod to targetPeriod * ratio.
    local semiMajorAxis to periodToSemiMajorAxis(transferPeriod).
    local transferSpeed to speedAtAltitude(targetAlt, semiMajorAxis).

    local transferOrb to lexicon().
    set transferOrb["period"] to transferPeriod.
    set transferOrb["semiMajorAxis"] to semiMajorAxis.
    set transferOrb["otherApsis"] to (2 * semiMajorAxis - targetRadius - body:radius).
    set transferOrb["insertDv"] to transferSpeed - circularSpeed(targetAlt).

    return transferOrb.
}

function separate {
    clearScreen.
    local targetAlt to inputLine("Final circular altitude (m): ", 0):toNumber(-1).
    if targetAlt <= 0 {
        print "Enter a valid altitude above 0 m." at (0, 2).
        terminal:input:getchar().
        return.
    }

    local distribution to inputLine("Number of satellites: ", 1):toNumber(-1).
    if distribution < 2 or distribution <> round(distribution, 0) {
        print "Enter a whole number of at least 2 satellites." at (0, 2).
        terminal:input:getchar().
        return.
    }

    clearScreen.
    print "Choose temporary orbit:" at (0, 0).
    print "1: Lower / faster" at (0, 2).
    print "2: Higher / slower" at (0, 3).
    print "Choose [1-2, q to quit]:" at (0, 5).
    local direction to "".
    until direction = "1" or direction = "2" or direction = "q" {
        set direction to terminal:input:getchar():toLower.
        if direction <> "1" and direction <> "2" and direction <> "q" {
            print "Invalid choice. Choose 1, 2, or q." at (0, 6).
        }
    }
    if direction = "q" {
        return.
    }
    local isFaster to direction = "1".

    clearScreen.
    // The ratios of the transfer orbit period to the final orbit period
    local orbCounts to lexicon(1, 0, 2, 0, 3, 0).
    for count in orbCounts:keys {
        local ratio to 1 / (distribution * count).
        if isFaster {
            // Orbits will be 2/3, 5/6 and 8/9 of the final orbit period
            set orbCounts[count] to 1 - ratio.
        }
        else {
            set orbCounts[count] to 1 + ratio.
        }
    }
    
    print "-------------------------------------" at (0, 0).
    for option in list(0, 1, 2) {
        local printOffset to option * 5.
        local ratio to orbCounts:values[option].
        local orbits to orbCounts:keys[option].
        local transferOrb to transferOrbit(targetAlt, ratio).
        set orbCounts[orbits] to transferOrb. 
        print "[" + (option + 1) + "] " at (0, 1 + printOffset).
        print "Orbits: " + orbits at (4, 1 + printOffset).
        // print if in atmosphere or below surface?
        print "Other apsis: " + format(transferOrb:otherApsis, 1) + " m" at (0, 2 + printOffset).
        print "Insert delta-v: " + abs(round(transferOrb:insertDv, 1)) + " m/s" at (0, 3 + printOffset).
        print "Time btwn satellite deployments: " + formatTime(transferOrb:period * orbits, 1) at (0, 4 + printOffset).
        print "--------------------------------------" at (0, 5 + printOffset).
    }

    print "Choose transfer orbit [1-3, q to quit]:" at (0, 17).
    local choice to "".
    until choice = "1" or choice = "2" or choice = "3" or choice = "q" {
        set choice to terminal:input:getchar():toLower.
        if choice <> "1" and choice <> "2" and choice <> "3" and choice <> "q" {
            print "Invalid choice. Choose 1, 2, 3, or q." at (0, 19).
        }
    }
    if choice = "q" {
        return.
    }

    local optionIndex to choice:toNumber() - 1.
    local transferOrb to orbCounts:values[optionIndex].
    local transfApoaps to max(transferOrb:otherApsis, targetAlt).
    local transfPeriaps to min(transferOrb:otherApsis, targetAlt).
    local margin to 100.

    if transferOrb:otherApsis <= 0 {
        clearScreen.
        print "This transfer orbit would pass below the surface." at (0, 0).
        terminal:input:getchar().
        return.
    }
    if transfPeriaps < body:atm:height {
        clearScreen.
        print "This transfer orbit would pass through the atmosphere." at (0, 0).
        terminal:input:getchar().
        return.
    }

    // If crossing transfer orbit, burn at the height of the apsis that is crossed
    local circAtApoapsHeight to false.
    local circAtPeriapsHeight to false.

    // Apoaps is higher and periaps is between transf apoaps and periaps
    if apoapsis - margin > transfApoaps and periapsis < transfApoaps and periapsis - margin > transfPeriaps {
        set circAtApoapsHeight to true.
    }
    // Apoaps is higher and periaps is below transf periaps
    else if apoapsis - margin > transfApoaps and periapsis - margin < transfPeriaps {
        if timeAtAltitude(transfApoaps) < timeAtAltitude(transfPeriaps) {
            set circAtApoapsHeight to true.
        } else {
            set circAtPeriapsHeight to true.
        }
    }
    // Apoaps is between transf apoaps and periaps and periaps is below transf periaps
    else if apoapsis + margin < transfApoaps and apoapsis > transfPeriaps and periapsis - margin < transfPeriaps {
        set circAtPeriapsHeight to true.
    }

    if circAtApoapsHeight {
        local transfSpeed to speedAtAltitude(transfApoaps, transferOrb:semiMajorAxis).
        local velAtTime to speedAtAltitude(transfApoaps).
        local angle to firstAngleAtAltitude(transfApoaps).

        local progradeBurn to transfSpeed*cos(-angle) - velAtTime.
        local radialBurn to transfSpeed*sin(-angle).
        local burnTime to timeAtAltitude(transfApoaps).

        add node(burnTime, radialBurn, 0, progradeBurn).
        if executeManeuver(4, false) return.
    }
    else if circAtPeriapsHeight {
        local transfSpeed to speedAtAltitude(transfPeriaps, transferOrb:semiMajorAxis).
        local velAtTime to speedAtAltitude(transfPeriaps).
        local angle to firstAngleAtAltitude(transfPeriaps).

        local progradeBurn to transfSpeed*cos(-angle) - velAtTime.
        local radialBurn to transfSpeed*sin(-angle).
        local burnTime to timeAtAltitude(transfPeriaps).

        add node(burnTime, radialBurn, 0, progradeBurn).
        if executeManeuver(4, false) return.
    }

    // If both apses are wrong, burn at the apsis that is reached first
    if abs(apoapsis - transfApoaps) > margin and abs(periapsis - transfPeriaps) > margin {
        if eta:periapsis < eta:apoapsis {
            local speed to speedAtAltitude(periapsis).
            local semiMajorAxis to ((body:radius + periapsis) + (body:radius + transfApoaps)) / 2.
            local insertDv to speedAtAltitude(periapsis, semiMajorAxis) - speed.
            add node(time:seconds + eta:periapsis, 0, 0, insertDv).
        }
        else {
            local speed to speedAtAltitude(apoapsis).
            local semiMajorAxis to ((body:radius + apoapsis) + (body:radius + transfPeriaps)) / 2.
            local insertDv to speedAtAltitude(apoapsis, semiMajorAxis) - speed.
            add node(time:seconds + eta:apoapsis, 0, 0, insertDv).
        }
        if executeManeuver(4, false) return.
    }

    // Here one or none of the apses are wrong, burn if necessary
    if abs(apoapsis - transfApoaps) > margin {
        local speed to speedAtAltitude(periapsis).
        local insertDv to speedAtAltitude(periapsis, transferOrb:semiMajorAxis) - speed.
        add node(time:seconds + eta:periapsis, 0, 0, insertDv).
        if executeManeuver(4, false) return.
    }
    else if abs(periapsis - transfPeriaps) > margin {
        local speed to speedAtAltitude(apoapsis).
        local insertDv to speedAtAltitude(apoapsis, transferOrb:semiMajorAxis) - speed.
        add node(time:seconds + eta:apoapsis, 0, 0, insertDv).
        if executeManeuver(4, false) return.
    }

    clearScreen.
    print "Transfer orbit established." at (0, 0).
    print "Target period: " + formatTime(transferOrb:period, 1) at (0, 2).
    print "Current period: " + formatTime(orbit:period, 1) at (0, 3).
    print "Press any key to exit" at (0, 5).
    terminal:input:getchar().
}

    // Aligning twee satellieten
    // Verschil in gewilde en huidige angle naar de tijd van de orbit
    // maneuver maken die orbit vertraagd/versneld met gewilde verschil
    // Volgende orbit weer terug zetten