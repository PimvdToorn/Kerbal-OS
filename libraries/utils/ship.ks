function maxAcceleration {
    return ship:availablethrust / ship:mass.
}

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

function getIspWithError {
    parameter vess is ship.

    local isp is getIsp(vess).

    if isp = 0 {
        print "Error: No engines activated" at (0, 0).
        print "Press any key to exit" at (0, 1).
        terminal:input:getchar().
        return 0.
    }

    return isp.
}