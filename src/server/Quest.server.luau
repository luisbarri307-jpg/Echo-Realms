local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local Resonance = require(ReplicatedStorage:WaitForChild("EchoShared"):WaitForChild("Resonance"))
local crystal = workspace:WaitForChild("Sylvara"):WaitForChild("ResonanceCrystal")
local bridge = workspace:WaitForChild("Sylvara"):WaitForChild("EchoBridge")

local function setBridgeUnlocked(unlocked)
	for _, piece in bridge:GetDescendants() do
		if piece:IsA("BasePart") then
			piece.CanCollide = unlocked
			piece.Transparency = unlocked and 0.08 or 1
		end
	end
end

setBridgeUnlocked(false)

Lighting.ClockTime = 15.8
Lighting.Brightness = 2
Lighting.Ambient = Color3.fromRGB(65, 84, 81)
Lighting.OutdoorAmbient = Color3.fromRGB(112, 134, 110)
local atmosphere = Instance.new("Atmosphere")
atmosphere.Density = 0.26
atmosphere.Color = Color3.fromRGB(192, 220, 195)
atmosphere.Decay = Color3.fromRGB(100, 143, 141)
atmosphere.Haze = 1.1
atmosphere.Parent = Lighting

local activation = Instance.new("RemoteEvent")
activation.Name = "ActivateResonance"
local lastAttempt = {}

Players.PlayerRemoving:Connect(function(player)
	lastAttempt[player] = nil
end)

activation.OnServerEvent:Connect(function(player)
	if player:GetAttribute(Resonance.CompleteAttribute) == true then
		return
	end

	local now = os.clock()
	if now - (lastAttempt[player] or -math.huge) < Resonance.Cooldown then
		return
	end
	lastAttempt[player] = now

	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not root:IsA("BasePart") or not humanoid or humanoid.Health <= 0 then
		return
	end

	local scanned = player:GetAttribute("EcoDescubierto") == true
	local target = crystal
	if scanned then
		local twin = workspace.Sylvara.SelloDoble
		local single = workspace.Sylvara.SelloSimple
		if (root.Position - single.Position).Magnitude < (root.Position - twin.Position).Magnitude then
			target = single
		else
			target = twin
		end
	end
	if not Resonance.inRange((root.Position - target.Position).Magnitude) then
		activation:FireClient(player, "OutOfRange")
		return
	end

	if not scanned then
		player:SetAttribute("EcoDescubierto", true)
	elseif target == workspace.Sylvara.SelloSimple then
		activation:FireClient(player, "WrongSeal")
	else
		player:SetAttribute("FragmentosDeEco", 3)
		player:SetAttribute("Experiencia", 40)
		player:SetAttribute(Resonance.CompleteAttribute, true)
		setBridgeUnlocked(true)
	end
end)

activation.Parent = ReplicatedStorage
