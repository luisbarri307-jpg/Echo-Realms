--!strict
local Resonance = {
    Range = 18,
    Cooldown = 0.5,
    CompleteAttribute = "SylvaraAwakened",
}

function Resonance.inRange(distance: number): boolean
    return distance >= 0 and distance <= Resonance.Range
end

return table.freeze(Resonance)
