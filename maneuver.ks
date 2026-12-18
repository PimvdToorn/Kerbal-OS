@lazyGlobal off.
runOncePath("0:libraries/utils/orbit").
runOncePath("0:libraries/utils/orientationVectors").
runOncePath("0:libraries/utils/ship").

function burnDuration {
    parameter throt to 1.
    parameter dV to nextNode:burnvector:mag.
    parameter isp to getIsp().

    local thrust to ship:availablethrust*throt.
    local massFlow is thrust/(isp * constant:g0).

    return - (CONSTANT:E^(ln(ship:mass)-(dV*massFlow)/thrust)-ship:mass)/massFlow.
}

function executeManeuver {
    parameter minBurnDuration to 0.
    parameter askExit to true.
    parameter burnVector to v(0, 0, 0).
    parameter burnTime to 0.
    
    clearScreen.

    local maneuverNode is 0.
    if burnVector:mag = 0 or burnTime = 0 {
        if hasnode {
            set maneuverNode to nextNode.
            set burnVector to maneuverNode:burnvector.
            set burnTime to maneuverNode:time.
        }
        else {
            print "Error: No maneuver node found".
            print " ".
            print "Press any key to exit".
            terminal:input:getchar().
            return 1.
        }
    }
    else {
        local velVec to orbitableVelocityAtTime(burnTime):orbit.
        local progradeVec to vDot(burnVector, progradeVector(velVec)).
        local normalVec to vDot(burnVector, normalVector(velVec)).
        local radialVec to vDot(burnVector, radialVector(velVec)).
        set maneuverNode to node(burnTime, radialVec, normalVec, progradeVec).
        add maneuverNode.
    }
    local nodedV to burnVector:mag.

    SAS off.
    local throt is 1.
    lock steering to burnVector.

    local isp is getIspWithError().
    if isp = 0 { return 1. }

    local totalThrust is ship:availablethrust.
    local startMass is ship:mass.

    local startTime is 0.
    local endTime is 0.

    function calculateBurn {

        clearScreen.
        print "-------------------------------------" at (0, 0).
        print "Node dV: " + round(nodedV, 2) + "m/s" at (0, 1).
        print "Isp:     " + round(isp, 2) + "m/s" at (0,2).
        print "Thrust:  " + round(totalThrust, 2) + "kN" at (0,3).
        print "Mass:    " + round(startMass, 2) + "t" at (0,4).
        print "-------------------------------------" at (0,5).

        local burnD is burnDuration(throt, nodedV, isp).

        if burnD < minBurnDuration {
            set throt to (burnD/minBurnDuration)*throt.
            calculateBurn().
        } 
        else {
            local halfdVBurnDuration is burnDuration(throt, nodedV/2, isp).

            print "Burn:" at (0, 6).
            print "     Throt:          " + round(throt*100, 1) + "%" at (0, 7).
            print "     Total duration: " + round(burnD, 2) + "s" at (0, 8).
            print "-------------------------------------" at (0, 9).
            print "[C] Change min burn duration (" + minBurnDuration + "s)" at (0, 10).


            set startTime to burnTime - halfdVBurnDuration.
            set endTime to startTime + burnD.

            print "[Q] Cancel" at (0, 36).
        }
    }

    calculateBurn().

    // Warping
    local startedBurn to false.
    local maxWarpLevel is kuniverse:timewarp:RAILSRATELIST:length - 1.
    function printWarpLevel {
        print "Max warp: " + kuniverse:timewarp:RAILSRATELIST[maxWarpLevel] + "                      " at (0, 13).
        print "At level: " + (maxWarpLevel + 1) at (0, 14).
    }
    when (startTime - time:seconds - 10 < kuniverse:timewarp:RAILSRATELIST[maxWarpLevel - 1]*10) or startedBurn then {
        if startedBurn { return. }
        set maxWarpLevel to maxWarpLevel - 1.
        printWarpLevel().
        if maxWarpLevel > 0 {
            preserve.
        }
    }
    when (warp > maxWarpLevel and warpmode = "RAILS") or startedBurn then {
        if startedBurn { return. }

        set warp to maxWarpLevel.
        preserve.
    }

    // Countdown
    until time:seconds >= startTime - 0.5 {
        print "Start in:  " + round(startTime - time:seconds) + "s      " at (0, 16). 

        if terminal:input:hasChar {
            local input is terminal:input:getChar():toLower.

            if input = "q" {
                lock throttle to 0.
                set startedBurn to true.
                unlock all.
                return 1.
            }
            if input = "c" {
                clearScreen.
                print "-------------------------------------".
                print "Default 0s" at (0, 2).
                set minBurnDuration to inputLine("Min burn duration: ", 1):toNumber(0).
                set throt to 1.
                calculateBurn().
                printWarpLevel().
            }
        }
    }

    set startedBurn to true.
    lock throttle to choose throt if time:seconds >= startTime else 0.
    until time:seconds >= startTime.
    lock throttle to choose throt if time:seconds <= endTime else 0.

    if endTime - startTime > 1 {
        // Remove countdown
        print "Start burn":padRight(terminal:width) at (0, 10).
        print "":padRight(terminal:width) at (0, 14).
        print "":padRight(terminal:width) at (0, 16).

        // Burn
        // 1 second before end, end printing for precision
        until time:seconds >= endTime - 1 {
            print round(endTime - time:seconds, 2) + "s left                    " at (0, 13). 

            if terminal:input:hasChar if terminal:input:getChar():toLower = "q" {
                reboot.
            }
        }.
    }
    // Last second to avoid erratic end movement
    lock steering to facing.

    until time:seconds >= endTime.
    lock throttle to 0.

    print "Burn finished                 " at (0, 10).
    unlock all.

    if askExit {
        print "Press any key to exit                          " at (0, 13).
        terminal:input:getchar().
    }

    clearScreen.
    if hasNode and nextNode = maneuverNode { remove nextNode. }
    return 0.
}   
