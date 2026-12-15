@lazyGlobal off.

function getIsp {
    parameter vess is ship.

    local isp is 0.
    local count is 0.

    for e in vess:engines {
        if e:availableThrust > 0 {
            set isp to isp + e:visp.
            set count to count + 1.
        } 
    }

    if count = 0 {
        return 0.
    }

    return isp.
}

function burnTime {
    parameter throt to 1.
    parameter dV to nextNode:burnvector:mag.
    parameter isp to getIsp().

    local thrust to ship:availablethrust*throt.
    local massFlow is thrust/(isp * constant:g0).

    return - (CONSTANT:E^(ln(ship:mass)-(dV*massFlow)/thrust)-ship:mass)/massFlow.
}

function executeManeuver {
    parameter minBurnTime to 0.
    parameter askExit to true.
    clearScreen.
    SAS off.

    local throt is 1.

    if hasnode = false {
        print "Error: No maneuver node found".
        print " ".
        print "Press any key to exit".
        terminal:input:getchar().
        return 1.
    }
    local maneuverNode is nextNode.

    lock steering to maneuverNode:burnvector.

    local nodedV to maneuverNode:burnvector:mag.

    local isp is getIsp().
    if isp = 0 {
        print "Error: No engines activated".
        print "Press any key to exit".
        terminal:input:getchar().
        return 1.
    }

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

        local burnT is burnTime(throt, nodedV, isp).

        if burnT < minBurnTime {
            set throt to (burnT/minBurnTime)*throt.
            calculateBurn().
        } 
        else {
            local halfdVBurnTime is burnTime(throt, nodedV/2, isp).

            print "Burn:" at (0, 6).
            print "     Throt:          " + round(throt*100, 1) + "%" at (0, 7).
            print "     Half dV time:   " + round(halfdVBurnTime, 2) + "s" at (0, 8).
            print "     Total time:     " + round(burnT, 2) + "s" at (0, 9).
            print "-------------------------------------" at (0, 10).
            print "[C] Change min burn time (" + minBurnTime + "s)" at (0, 11).


            set startTime to maneuverNode:time - halfdVBurnTime.
            set endTime to startTime + burnT.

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
                set minBurnTime to inputLine("Min burn time: ", 1):toNumber(0).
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
        print "Start burn":padRight(terminal:width) at (0, 11).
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

    print "Burn finished                 " at (0, 11).
    unlock all.

    if askExit {
        print "Press any key to exit                          " at (0, 13).
        terminal:input:getchar().
    }

    clearScreen.
    if hasNode and nextNode = maneuverNode { remove nextNode. }
    return 0.
}   
