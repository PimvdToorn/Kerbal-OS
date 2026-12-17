runOncePath("0:launch").
runOncePath("0:maneuver").
runOncePath("0:dock").
runOncePath("0:rendezvous").
runOncePath("0:circularize").
runOncePath("0:separate").
runOncePath("0:sstoLaunch").
runOncePath("0:sstoReentry").
runOncePath("0:test").

function selection {
    clearScreen.

    print "1: Launch".
    print "2: Execute maneuver".
    print " ".
    print "3: <Orbital>".
    print "4: <SSTO>".
    print " ".
    print "5: Test".
    print "[Q] Reboot" at (0, 36).

    local mode to terminal:input:getchar().

    print mode at (0, 15).

    if mode = "q" { reboot. }
    else if mode = "1" { launch(). }
    else if mode = "2" { executeManeuver(). }
    else if mode = "3" { selectOrbital(). }
    else if mode = "4" { selectSsto(). }
    else if mode = "5" { test(). }
    else { print "Invalid mode". }
    unlock all.
}

function selectOrbital {
    clearScreen.
    print "Select orbital maneuver:".
    print "".
    print "1: Dock".
    print "2: Rendezvous".
    print "3: Circularize".
    print "4: Circularize Period".
    print "5: Separate".

    print "[Q] Return" at (0, 36).

    local mode to terminal:input:getchar().

    if mode = "q" { return. }
    else if mode = "1" { dock(). }
    else if mode = "2" { rendezvous(). }
    else if mode = "3" { circularizeInput(). }
    else if mode = "4" { circularizePeriod(). }
    else if mode = "5" { separate(). }
    else { print "Invalid mode". }
}

function selectSsto {
    clearScreen.
    print "Select SSTO maneuver:".
    print "".
    print "1: Launch".
    print "2: Reentry".

    print "[Q] Return" at (0, 36).

    local mode to terminal:input:getchar().

    if mode = "q" { return. }
    else if mode = "1" { sstoLaunch(). }
    else if mode = "2" { sstoReentry(). }
    else { print "Invalid mode". }
}