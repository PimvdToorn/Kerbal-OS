@lazyGlobal off.
runOncePath("0:libraries/read_line").
runOncePath("0:libraries/utils/orbit").
runOncePath("0:libraries/utils/format").

function transferOrbit {
    parameter targetAlt.
    parameter ratio to 2/3.

    local targetRadius to body:radius + targetAlt.
    local targetPeriod to orbitPeriod(targetRadius).
    local transferPeriod to targetPeriod * ratio.
    local semiMajorAxis to periodToSemiMajorAxis(transferPeriod).

    local transferOrb to lexicon().
    set transferOrb["otherApsis"] to (2 * semiMajorAxis - targetRadius - body:radius).
    set transferOrb["insertDv"] to circularSpeed(targetAlt) - speedAtAltitude(targetAlt, semiMajorAxis).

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
    local direction to terminal:input:getchar().
    if direction <> "1" and direction <> "2" {
        print "Invalid choice." at (0, 5).
        terminal:input:getchar().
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
        local printOffset to option * 4.
        local ratio to orbCounts:values[option].
        local transferOrb to transferOrbit(targetAlt, ratio).
        print "Orbits: " + orbCounts:keys[option] at (0, 1 + printOffset).
        // print if in atmosphere or below surface
        print "Other apsis: " + format(transferOrb:otherApsis, 1) + " m" at (0, 2 + printOffset).
        print "Insert delta-v: " + abs(round(transferOrb:insertDv, 1)) + " m/s" at (0, 3 + printOffset).
        print "--------------------------------------" at (0, 4 + printOffset).
    }

    // target apsis iets hoger/lager
    // Maneuver iets minder en langzaam het laatste stukje voor exacte tijd
    // Bijstellen na afgeven elke satelliet, zodat de volgende correct is
    
    // Per satelliet circ met preciesie van 100m
    // Verv langzaam aanpassen voor juiste period

    terminal:input:getchar().
}
