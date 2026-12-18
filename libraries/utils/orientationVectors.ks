function eastVector {
    return vcrs(ship:north:vector, ship:up:vector):normalized.
}

function normalVector {
    parameter velVec to velocity:orbit.
    parameter bdy to body.
    return vcrs(bdy:position, velVec):normalized.
}

function radialVector {
    parameter velVec to velocity:orbit.
    parameter bdy to body.
    return -vcrs(normalVector(velVec, bdy), velVec):normalized.
}

function progradeVector {
    parameter velVec to velocity:orbit.
    return velVec:normalized.
}