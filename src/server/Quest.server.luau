local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Resonance = require(ReplicatedStorage:WaitForChild("EchoShared"):WaitForChild("Resonance"))
local DataStoreService
pcall(function()
	DataStoreService = game:GetService("DataStoreService")
end)

local saveStore
if DataStoreService and not RunService:IsStudio() then
	saveStore = DataStoreService:GetDataStore("EchoRealms_PlayerData", "v1")
end
local playerData = {}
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

local function loadPlayer(player)
	if not saveStore then
		return
	end

	local success, data = pcall(function()
		return saveStore:GetAsync("player_" .. player.UserId)
	end)
	if not success or type(data) ~= "table" then
		return
	end

	playerData[player] = data
	for _, attribute in { Resonance.CompleteAttribute, "EcoDescubierto", "FragmentosDeEco", "Experiencia" } do
		local value = data[attribute]
		if typeof(value) == "number" or typeof(value) == "boolean" then
			player:SetAttribute(attribute, value)
		end
	end
	if player:GetAttribute(Resonance.CompleteAttribute) == true then
		setBridgeUnlocked(true)
	end
end

local function savePlayer(player)
	if not saveStore then
		return
	end

	local data = {
		version = 1,
		[Resonance.CompleteAttribute] = player:GetAttribute(Resonance.CompleteAttribute) == true,
		EcoDescubierto = player:GetAttribute("EcoDescubierto") == true,
		FragmentosDeEco = tonumber(player:GetAttribute("FragmentosDeEco")) or 0,
		Experiencia = tonumber(player:GetAttribute("Experiencia")) or 0,
	}

	pcall(function()
		saveStore:UpdateAsync("player_" .. player.UserId, function(previous)
			previous = type(previous) == "table" and previous or {}
			if data.version > (previous.version or 0) then
				return data
			end
			if data[Resonance.CompleteAttribute] and not previous[Resonance.CompleteAttribute] then
				return data
			end
			if data.Experiencia > (tonumber(previous.Experiencia) or 0) then
				return data
			end
			return previous
		end)
	end)
	playerData[player] = data
end

Lighting.ClockTime = 15.8
Lighting.Brightness = 2
Lighting.Ambient = Color3.fromRGB(65, 84, 81)
Lighting.OutdoorAmbient = Color3.fromRGB(112, 134, 110)
Lighting.EnvironmentDiffuseScale = 0.28
Lighting.EnvironmentSpecularScale = 0.68
Lighting.ClockTime = 15.8
Lighting.GeographicLatitude = 18

local existingBloom = Lighting:FindFirstChild("SylvaraBloom")
if existingBloom then
	existingBloom:Destroy()
end
local bloom = Instance.new("BloomEffect")
bloom.Name = "SylvaraBloom"
bloom.Intensity = 0.32
bloom.Size = 38
bloom.Threshold = 1.05
bloom.Parent = Lighting

local existingDof = Lighting:FindFirstChild("SylvaraDepth")
if existingDof then
	existingDof:Destroy()
end
local depth = Instance.new("DepthOfFieldEffect")
depth.Name = "SylvaraDepth"
depth.FarIntensity = 0.12
depth.NearIntensity = 0.08
depth.FocusDistance = 28
depth.InFocusRadius = 42
depth.Parent = Lighting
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
	savePlayer(player)
	playerData[player] = nil
end)

if Players.PlayerAdded then
	Players.PlayerAdded:Connect(loadPlayer)
end
if Players.GetPlayers then
	for _, player in Players:GetPlayers() do
		task.defer(loadPlayer, player)
	end
end

pcall(function()
	game:BindToClose(function()
		if Players.GetPlayers then
			for _, player in Players:GetPlayers() do
				savePlayer(player)
			end
		end
	end)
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
		savePlayer(player)
	elseif target == workspace.Sylvara.SelloSimple then
		activation:FireClient(player, "WrongSeal")
	else
		player:SetAttribute("FragmentosDeEco", 3)
		player:SetAttribute("Experiencia", 40)
		player:SetAttribute(Resonance.CompleteAttribute, true)
		setBridgeUnlocked(true)
		savePlayer(player)
	end
end)

activation.Parent = ReplicatedStorage
