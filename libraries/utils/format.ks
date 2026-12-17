function format {
    parameter number.
    parameter decimals to 0.
    local negator to "".

    if number < 0 {
        set negator to "-".
        set number to abs(number).
    }

    local str to round(mod(number, 1000), decimals) + "".
    set number to number / 1000.

    until number < 1 {
        local num to floor(mod(number, 1000)) + "".
        local last to number < 1000.
        if not last {
            set num to num:padLeft(3):replace(" ", "0").
        }
        set str to num + "," + str.
        set number to number / 1000.
    }
    set str to negator + str.
    return str. //:substring(0, str:length - 1). // remove trailing dot
}

function formatTime {
    parameter period.
    parameter decimals to 0.
    local totalSeconds to period.
    local hours to floor(totalSeconds / 3600).
    local minutes to floor(mod(totalSeconds, 3600) / 60).
    local seconds to mod(totalSeconds, 60).
    return hours + "h " + minutes + "m " + round(seconds, decimals) + "s".
}