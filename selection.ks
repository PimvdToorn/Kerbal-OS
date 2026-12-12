runOncePath("0:launch").
runOncePath("0:maneuver").
runOncePath("0:dock").
runOncePath("0:rendezvous").
runOncePath("0:circularize").
runOncePath("0:seperate").
runOncePath("0:sstoLaunch").
runOncePath("0:sstoReentry").
runOncePath("0:test").

function selection {
    clearScreen.

    print "1: Launch".
    print "2: Execute maneuver".
    print "3: Dock".
    print "4: Rendezvous".
    print "5: Circularize".
    print "6: Separate".
    print "7: SSTO launch".
    print "8: SSTO reentry".
    print "9: Test".
    print "[Q] Reboot" at (0, 36).

    local mode to terminal:input:getchar().

    print mode at (0, 15).

    if mode = "q" { reboot. }
    else if mode = "1" { launch(). }
    else if mode = "2" { executeManeuver(). }
    else if mode = "3" { dock(). }
    else if mode = "4" { rendezvous(). }
    else if mode = "5" { circularizeInput(). }
    else if mode = "6" { separate(). }
    else if mode = "7" { sstoLaunch(). }
    else if mode = "8" { sstoReentry(). }
    else if mode = "9" { test(). }
    else { print "Invalid mode". }
    unlock all.
}