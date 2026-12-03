"""Run the actual quest script with small stand-ins for Roblox services."""

from pathlib import Path
from subprocess import run
from tempfile import TemporaryDirectory
import sys
import shutil

ROOT = Path(__file__).resolve().parents[1]
RULES = ROOT / "src/shared/Resonance.luau"
QUEST = ROOT / "src/server/Quest.server.luau"

HARNESS = """
local clock = 0
local leaving
local acceptAttempt
local replicatedStorage = {WaitForChild = function(self) return self end}
local services = {
    Players = { PlayerRemoving = {Connect = function(_, callback) leaving = callback end} },
    ReplicatedStorage = replicatedStorage,
    Lighting = {
        FindFirstChild = function(self, name)
            return self[name]
        end,
        Add = function(self, name, value)
            self[name] = value
            return value
        end,
    },
}
local game = { GetService = function(_, name) return services[name] end }
local axis = {__sub = function(a, b)
    local dx, dy, dz = a.x - b.x, a.y - b.y, a.z - b.z
    return {Magnitude = math.sqrt(dx * dx + dy * dy + dz * dz)}
end}
local function position(x, y, z) return setmetatable({x = x, y = y or 0, z = z or 0}, axis) end
local function child(self, name) return assert(self[name], name) end
local crystal = {Position = position(0)}
local bridgePieces = {}
for index = 1, 7 do
    table.insert(bridgePieces, {
        CanCollide = false,
        Transparency = 1,
        IsA = function(_, kind) return kind == "BasePart" end,
    })
end
local bridge = {
    GetDescendants = function()
        return bridgePieces
    end,
}
local level = {
    WaitForChild = child, ResonanceCrystal = crystal,
    SelloSimple = {Position = position(-30)}, SelloDoble = {Position = position(30)},
    EchoBridge = bridge,
}
local workspace = {WaitForChild = child, Sylvara = level}
local function require() return rules end
local os = {clock = function() return clock end}
local Color3 = {fromRGB = function(...) return {...} end}
local Instance = {new = function(kind)
    if kind == "Atmosphere" or kind == "BloomEffect" or kind == "DepthOfFieldEffect" then
        return setmetatable({
            Destroy = function() end,
            Parent = nil,
        }, {})
    end
    assert(kind == "RemoteEvent")
    return {
        OnServerEvent = { Connect = function(_, callback) acceptAttempt = callback end },
        FireClient = function(_, player, reason)
            table.insert(player.feedback, reason)
        end,
    }
end}
"""

CHECKS = """
local function makePlayer()
    local character = {
        root = {Position = crystal.Position, IsA = function(_, kind) return kind == "BasePart" end},
        humanoid = {Health = 100},
        FindFirstChild = function(self) return self.root end,
        FindFirstChildOfClass = function(self) return self.humanoid end,
    }
    return {
        Character = character, feedback = {}, writes = 0,
        GetAttribute = function(self, key) return self[key] end,
        SetAttribute = function(self, key, value)
            self[key] = value
            self.writes += 1
        end,
    }
end

assert(not rules.inRange(-1) and rules.inRange(18) and not rules.inRange(18.01))
local first, second = makePlayer(), makePlayer()
local attribute = rules.CompleteAttribute
first.Character.root.Position = level.SelloDoble.Position
acceptAttempt(first)
assert(first.feedback[1] == "OutOfRange" and first.writes == 0, "Seal before discovery")
first.Character.root.Position = position(rules.Range)
clock = rules.Cooldown / 2
acceptAttempt(first)
assert(first.writes == 0, "Cooldown did not apply to the previous attempt")
clock = rules.Cooldown
acceptAttempt(first)
assert(first.EcoDescubierto and first.writes == 1 and not first[attribute], "Echo discovery")
first.Character.root.Position = position(90)
clock += rules.Cooldown
acceptAttempt(first)
assert(first.feedback[2] == "OutOfRange" and first.writes == 1, "Pulse range")
first.Character.root.Position = level.SelloSimple.Position
clock += rules.Cooldown
acceptAttempt(first)
assert(first.feedback[3] == "WrongSeal" and first.writes == 1, "Wrong seal")
first.Character.root.Position = level.SelloDoble.Position
clock += rules.Cooldown
acceptAttempt(first)
assert(first[attribute] and first.Experiencia == 40 and first.FragmentosDeEco == 3, "Reward")
local visible = 0
local collidable = 0
for _, piece in bridgePieces do
    if piece.Transparency < 1 then visible += 1 end
    if piece.CanCollide then collidable += 1 end
end
assert(visible == 7 and collidable == 7, "The awakening must unlock all bridge pieces")
assert(second.writes == 0, "Quest completion must be per player")
local writes = first.writes
clock += rules.Cooldown
acceptAttempt(first)
assert(first.writes == writes, "Quest rewarded twice")
second.Character.humanoid.Health = 0
acceptAttempt(second)
assert(second.writes == 0, "A dead character activated resonance")
leaving(second)
second.Character.humanoid.Health = 100
acceptAttempt(second)
assert(second.EcoDescubierto and not second[attribute], "The second player could not start independently")
second.Character = makePlayer().Character
second.Character.root.Position = level.SelloDoble.Position
clock += rules.Cooldown
acceptAttempt(second)
assert(second[attribute] and second.Experiencia == 40, "Respawn lost session progress")
print("OK: alcance, enfriamiento, Eco, sellos, recompensa unica, aislamiento, vida, reaparicion y puente")
"""

executable = sys.argv[1] if len(sys.argv) > 1 else shutil.which("luau")
if not executable:
    print(
        "Falta la CLI de Luau. Ejecuta Python pasando su ruta:\n"
        "python tools/check_quest.py RUTA_AL_EJECUTABLE_LUAU",
        file=sys.stderr,
    )
    raise SystemExit(2)

with TemporaryDirectory() as directory:
    test = Path(directory) / "check_quest.luau"
    test.write_text(
        "local rules = (function()\n" + RULES.read_text(encoding="utf-8")
        + "\nend)()\n" + HARNESS + "\ndo\n" + QUEST.read_text(encoding="utf-8")
        + "\nend\n" + CHECKS,
        encoding="utf-8",
    )
    run([executable, str(test)], check=True)
