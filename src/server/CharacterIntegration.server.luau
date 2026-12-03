local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local dialogue = Instance.new("RemoteEvent")
dialogue.Name = "CharacterDialogue"
dialogue.Parent = ReplicatedStorage

local sylvara = workspace:WaitForChild("Sylvara")

local function addPrompt(parent, actionText)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = actionText
	prompt.ObjectText = parent.Name
	prompt.KeyboardKeyCode = Enum.KeyCode.F
	prompt.GamepadKeyCode = Enum.KeyCode.ButtonY
	prompt.HoldDuration = 0
	prompt.RequiresLineOfSight = true
	prompt.MaxActivationDistance = 12
	prompt.Parent = parent
	return prompt
end

local kael = sylvara:WaitForChild("Kael")
local kaelHead = kael:FindFirstChild("Cabeza") or kael:WaitForChild("Cabeza")
addPrompt(kaelHead, "Hablar").Triggered:Connect(function(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or (root.Position - kaelHead.Position).Magnitude > 14 then
		return
	end
	dialogue:FireClient(player, "Kael", "El bosque recuerda tu nombre. Sigue los faroles hasta el altar.")
end)

local moth = sylvara:WaitForChild("PolillaFaro")
local mothBody = moth:FindFirstChild("Abdomen") or moth
addPrompt(mothBody, "Escuchar Eco").Triggered:Connect(function(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or (root.Position - mothBody.Position).Magnitude > 12 then
		return
	end
	dialogue:FireClient(player, "Polilla Faro", "La luz trazó un sendero hacia las dos voces.")
end)

Players.PlayerAdded:Connect(function() end)
