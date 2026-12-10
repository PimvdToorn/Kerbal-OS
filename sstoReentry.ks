@lazyGlobal off.
runOncePath("0:libraries/read_line").
runOncePath("0:libraries/steering").
runOncePath("0:libraries/utils/utils").
runOncePath("0:libraries/utils/orbit").
runOncePath("0:circularize").
runOncePath("0:maneuver").

function sstoReentry {
    clearScreen.
    // lock steering to prograde.
    // waitAlignmentDirection(prograde).

    local maxAngleOfAttack to 45.
    local targetHead to 90.4.
    local targetClimb to 0.
    local targetRoll to 0.
    local pitchStrength to 3.
    local yawStrength to 3.

    local lastSteerTime to time:seconds.

    function hud {
        if terminal:input:hasChar {
            local input is terminal:input:getChar():toLower.

            if input = "q" {
                reboot.
            }
            else if input = "w" {
                set targetClimb to targetClimb + 1.
            }
            else if input = "s" {
                set targetClimb to targetClimb - 1.
            }
            else if input = "a" {
                set targetHead to targetHead - 0.1.
            }
            else if input = "d" {
                set targetHead to targetHead + 0.1.
            }
        }

        local groundDistance to geoDistance(ship:geoposition, latlng(-0.0485, -74.7293)).
        local targetAltitude to groundDistance / 6 + 78.

        drawHud(list(
            // "Max TWR:        " + round(ship:availablethrust / (ship:mass * constant:g0), 2),
            // "TWR:            " + round(ship:thrust / (ship:mass * constant:g0), 2),
            // "Throttle:       " + round(throt, 2),
            // "Target speed:   " + round(targetSpeed(), 0) + " m/s",
            "-------------------------------------",
            "Heading:        " + round(getHeading(), 1),
            "Target heading: " + round(targetHead, 1),
            "Roll:           " + round(getHorizonRoll(), 2),
            "Target roll:    " + round(targetRoll, 2),
            "-------------------------------------",
            "Pitch:          " + round(getPitch(), 1),
            "Target climb:   " + round(targetClimb, 1),
            "Prograde pitch: " + round(getPitch(prograde:vector), 1),
            "AoA:            " + round(getAoA(), 1),
            "Max AoA:        " + round(maxAngleOfAttack, 1),
            "-------------------------------------",
            "Ground distance: " + format(round(groundDistance, 0)),
            "Target altitude: " + format(round(targetAltitude, 0))
        )).
        print "[Q] Quit" at (0, 36).
    }

    function loop {
        local now to time:seconds.
        hud().

        // Steering
        if now > lastSteerTime + 0.1 {
        

            steerPlane(maxAngleOfAttack, targetClimb, getHeading(progradeVector()), targetRoll, pitchStrength, yawStrength).
            set lastSteerTime to now.
        }
    }

    lock steering to prograde.
    if altitude > 70000 waitAlignmentDirection(prograde).

    until altitude < 45000 {
        // between 70 and 20 km from 90 to 0 degrees
        // below 45 km below 30 degrees
        set maxAngleOfAttack to valueMap(altitude, 45000, 70000, 33, 90).//33 + (altitude - 45000)/25000 * 50.
        loop().
    }

    until altitude < 28000 {
        set maxAngleOfAttack to valueMap(altitude, 28000, 45000, 22, 33).//18 + (altitude - 25000)/20000 * 15.
        loop().
    }

    // until altitude < 18000 {
    //     set maxAngleOfAttack to valueMap(altitude, 18000, 25000, 7, 18).//7 + (altitude - 18000)/15000 * 11.
    //     loop().
    // }

    // Keep between latitudes approaching the runway
    // move naar latitude van runway

    // Roll enkele graden, relatief aan hoe hard je gaat

    // Target climb veranderen op basis van afstand tot de runway
    // richting het gewilde pad

    // max angle of attack op basis van snelheid en hoogte


    set maxAngleOfAttack to 4.
    set pitchStrength to 0.1.
    local decentRatio to 1/6.
    local decentAngle to -arcSin(decentRatio).

    until altitude < 125 {
        // Pitch
        local groundDistance to geoDistance(ship:geoposition, latlng(-0.0485, -74.7293)).
        local targetAltitude to groundDistance * decentRatio + 78.
        local tAltDifference to targetAltitude - altitude.
        set targetClimb to decentAngle + tAltDifference / 1000.

        // Roll
        local coords to ship:geoposition.
        local dist to latlng(-0.0485, coords:lng):distance.
        if coords:lat < -0.0485 { set dist to -dist. }
        set targetRoll to valueMap(dist, 0, 1000, 0, 75).

        // Heading
        local head to getHeading(progradeVector()).
        set targetHead to head + valueMap(dist, 0, 1000, 0, 10).

            
        loop().
    }
    gear on.


    // when altitude < 125 then {
    //     gear on.

    //     when altitude < 80 then {
    //         set maxAngleOfAttack to 0.
    //     }
    // }

    until false { loop(). }
}


