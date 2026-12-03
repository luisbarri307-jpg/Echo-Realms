local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local Resonance = require(ReplicatedStorage:WaitForChild("EchoShared"):WaitForChild("Resonance"))
local VisualPalette = require(ReplicatedStorage:WaitForChild("EchoShared"):WaitForChild("VisualPalette"))
local activation = ReplicatedStorage:WaitForChild("ActivateResonance")
local characterDialogue = ReplicatedStorage:WaitForChild("CharacterDialogue")
local sylvara = workspace:WaitForChild("Sylvara")
local crystal = sylvara:WaitForChild("ResonanceCrystal")
local bridge = sylvara:WaitForChild("EchoBridge")
local aqua = VisualPalette.Resonance
local muted = Color3.fromRGB(181, 207, 201)
local ink = VisualPalette.DeepBlue

local crystalAura = Instance.new("ParticleEmitter")
crystalAura.Name = "AuraDeResonancia"
crystalAura.Color = ColorSequence.new(VisualPalette.Resonance)
crystalAura.Size = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.12),
	NumberSequenceKeypoint.new(1, 0),
})
crystalAura.Lifetime = NumberRange.new(0.5, 1.2)
crystalAura.Rate = 5
crystalAura.Speed = NumberRange.new(0.8, 2.2)
crystalAura.SpreadAngle = Vector2.new(180, 180)
crystalAura.Parent = crystal

local lowPower = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
if lowPower then
	crystalAura.Rate = 3
	crystalAura.Speed = NumberRange.new(0.35, 1.2)
	local depth = Lighting:FindFirstChild("SylvaraDepth")
	if depth then
		depth.FarIntensity = 0.04
	end
	local bloom = Lighting:FindFirstChild("SylvaraBloom")
	if bloom then
		bloom.Intensity = 0.18
	end
end

local crystalBaseCFrame = crystal.CFrame
local crystalFloat = Instance.new("CFrameValue")
crystalFloat.Value = crystalBaseCFrame
crystalFloat.Changed:Connect(function(value)
	crystal.CFrame = value
end)
if not lowPower then
	local floatTween = TweenService:Create(
		crystalFloat,
		TweenInfo.new(2.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Value = crystalBaseCFrame * CFrame.new(0, 0.75, 0) }
	)
	floatTween:Play()
end

local gui = Instance.new("ScreenGui")
gui.Name = "EchoHUD"
gui.ResetOnSpawn = false
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets

local menuOpen = false
local menu = Instance.new("Frame")
menu.Name = "MenuDeExploracion"
menu.AnchorPoint = Vector2.new(0.5, 0.5)
menu.Position = UDim2.fromScale(0.5, 0.5)
menu.Size = UDim2.fromOffset(420, 280)
menu.BackgroundColor3 = ink
menu.BackgroundTransparency = 0.04
menu.Visible = false
menu.Parent = gui

local function decorateMenu(target, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = target
end
decorateMenu(menu, 16)

local menuStroke = Instance.new("UIStroke")
menuStroke.Color = aqua
menuStroke.Transparency = 0.45
menuStroke.Parent = menu

local menuTitle = Instance.new("TextLabel")
menuTitle.Name = "Titulo"
menuTitle.Position = UDim2.fromOffset(24, 16)
menuTitle.Size = UDim2.new(1, -48, 0, 34)
menuTitle.BackgroundTransparency = 1
menuTitle.Text = "DIARIO DEL EXPLORADOR"
menuTitle.Font = Enum.Font.GothamBold
menuTitle.TextSize = 20
menuTitle.TextColor3 = aqua
menuTitle.TextXAlignment = Enum.TextXAlignment.Left
menuTitle.Parent = menu

local menuStatus = Instance.new("TextLabel")
menuStatus.Name = "Contenido"
menuStatus.Position = UDim2.fromOffset(24, 58)
menuStatus.Size = UDim2.new(1, -48, 0, 150)
menuStatus.BackgroundTransparency = 1
menuStatus.Text =
	"Misiones\n• El Despertar: disponible\n\nInventario\n• Guante de Resonancia\n\nMapa\n• Claro · Santuario · Mirador"
menuStatus.Font = Enum.Font.GothamMedium
menuStatus.TextSize = 15
menuStatus.TextColor3 = VisualPalette.Light
menuStatus.TextWrapped = true
menuStatus.TextXAlignment = Enum.TextXAlignment.Left
menuStatus.TextYAlignment = Enum.TextYAlignment.Top
menuStatus.Parent = menu

local closeMenu = Instance.new("TextButton")
closeMenu.Name = "CerrarMenu"
closeMenu.AnchorPoint = Vector2.new(1, 1)
closeMenu.Position = UDim2.new(1, -20, 1, -16)
closeMenu.Size = UDim2.fromOffset(108, 38)
closeMenu.Text = "CERRAR"
closeMenu.Font = Enum.Font.GothamBold
closeMenu.TextSize = 14
closeMenu.TextColor3 = ink
closeMenu.BackgroundColor3 = aqua
closeMenu.BorderSizePixel = 0
closeMenu.Parent = menu

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 9)
closeCorner.Parent = closeMenu
closeMenu.Activated:Connect(function()
	menuOpen = false
	menu.Visible = false
end)

local card = Instance.new("Frame")
card.Size = UDim2.new(1, -32, 0, 112)
card.Position = UDim2.fromOffset(16, 12)
card.BackgroundColor3 = ink
card.BackgroundTransparency = 0.08
card.Parent = gui

local limit = Instance.new("UISizeConstraint")
limit.MaxSize = Vector2.new(355, 112)
limit.Parent = card

local function decorate(target, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = target
end

decorate(card, 14)

local outline = Instance.new("UIStroke")
outline.Color = aqua
outline.Transparency = 0.66
outline.Parent = card

local function label(top, height, font, size, color)
	local item = Instance.new("TextLabel")
	item.BackgroundTransparency = 1
	item.Position = UDim2.fromOffset(14, top)
	item.Size = UDim2.new(1, -28, 0, height)
	item.Font = font
	item.TextSize = size
	item.TextColor3 = color
	item.TextXAlignment = Enum.TextXAlignment.Left
	item.TextWrapped = true
	item.Parent = card
	return item
end

local region = label(9, 24, Enum.Font.GothamBold, 13, aqua)
region.Size = UDim2.new(1, -150, 0, 24)
region.Text = "SYLVARA  /  EL DESPERTAR"
local reduced = game:GetService("GuiService").ReducedMotionEnabled
local fx = Instance.new("TextButton")
fx.Name = "Movimiento"
fx.AnchorPoint = Vector2.new(1, 0)
fx.Position = UDim2.new(1, -8, 0, 3)
fx.Size = UDim2.fromOffset(112, 34)
fx.TextSize = 12
fx.Font = Enum.Font.GothamMedium
fx.BackgroundColor3 = ink
fx.TextColor3 = muted
fx.Parent = card
decorate(fx, 8)
local function describeMotion()
	fx.Text = reduced and "Efectos mínimos" or "Efectos normales"
end
describeMotion()
fx.Activated:Connect(function()
	reduced = not reduced
	describeMotion()
end)
local objective = label(33, 38, Enum.Font.GothamBold, 17, Color3.fromRGB(241, 250, 246))
local status = label(72, 31, Enum.Font.GothamMedium, 13, muted)

local button = Instance.new("TextButton")
button.Name = "ResonanceButton"
button.AnchorPoint = Vector2.new(0.5, 1)
button.Position = UDim2.new(0.5, 0, 1, -22)
button.Size = UDim2.fromOffset(174, 48)
button.Font = Enum.Font.GothamBold
button.TextSize = 14
button.TextColor3 = ink
button.Parent = gui
decorate(button, 12)
gui.Parent = player:WaitForChild("PlayerGui")

local retryAfter = 0
local feedbackUntil = 0
local feedback = ""
local journalOpen = false
local visitedOverlook = false
local twin = sylvara:WaitForChild("SelloDoble")
local single = sylvara:WaitForChild("SelloSimple")
local tone = Instance.new("Sound")
tone.Volume = 0.4
tone.Parent = gui

local gauntletCore
local function equip(character)
	local hum = character:WaitForChild("Humanoid", 10)
	if not hum then
		return
	end
	local r6 = hum.RigType == Enum.HumanoidRigType.R6
	local hand = character:WaitForChild(r6 and "Right Arm" or "RightHand", 10)
	if not hand or player.Character ~= character then
		return
	end
	local offset = r6 and -hand.Size.Y * 0.33 or 0
	local function fit(name, size, color, material, localFrame)
		local piece = Instance.new("Part")
		piece.Name = name
		piece.Size = size
		piece.Color = color
		piece.Material = material
		piece.Massless = true
		piece.CanCollide = false
		piece.CanTouch = false
		piece.CanQuery = false
		piece.CFrame = hand.CFrame * localFrame
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = hand
		weld.Part1 = piece
		weld.Parent = piece
		piece.Parent = character
		return piece
	end
	fit(
		"Brazal de resonancia",
		Vector3.new(hand.Size.X + 0.12, 0.35, hand.Size.Z + 0.12),
		Color3.fromRGB(173, 133, 74),
		Enum.Material.Metal,
		CFrame.new(0, offset, 0)
	)
	gauntletCore = fit(
		"Núcleo del guante",
		Vector3.new(0.19, 0.32, 0.32),
		aqua,
		Enum.Material.Neon,
		CFrame.new(hand.Size.X / 2 + 0.07, offset, 0) * CFrame.Angles(math.rad(45), 0, 0)
	)
end
player.CharacterAdded:Connect(equip)
if player.Character then
	task.spawn(equip, player.Character)
end

local moth = sylvara:WaitForChild("PolillaFaro")
local perch = moth:GetPivot()
local flight = Instance.new("CFrameValue")
flight.Value = perch
flight.Changed:Connect(function(frame)
	moth:PivotTo(frame)
end)
local route = { Vector3.new(-4, 1, -18), Vector3.new(5, 1, -39), Vector3.new(-3, 3, -64), Vector3.new(2, 2, -83) }
local perchIndex = 0
local flying = false
local function guide(root)
	if flying or perchIndex >= #route or (root.Position - flight.Value.Position).Magnitude > 16 then
		return
	end
	perchIndex += 1
	local target = perch + route[perchIndex]
	if reduced then
		flight.Value = target
		return
	end
	flying = true
	local glide = TweenService:Create(
		flight,
		TweenInfo.new(1.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
		{ Value = target }
	)
	glide.Completed:Once(function()
		flying = false
	end)
	glide:Play()
end

local function project(part, words, duration)
	tone:Play()
	local panel = Instance.new("BillboardGui")
	panel.Adornee = part
	panel.Size = UDim2.fromOffset(230, 62)
	panel.StudsOffset = Vector3.new(0, 5, 0)
	panel.AlwaysOnTop = true
	local glyph = Instance.new("TextLabel")
	glyph.Size = UDim2.fromScale(1, 1)
	glyph.BackgroundColor3 = ink
	glyph.BackgroundTransparency = 0.12
	glyph.TextColor3 = aqua
	glyph.TextWrapped = true
	glyph.Font = Enum.Font.GothamBold
	glyph.TextSize = 16
	glyph.Text = words
	glyph.Parent = panel
	decorate(glyph, 10)
	panel.Parent = gui
	game:GetService("Debris"):AddItem(panel, duration)
end

local function complete()
	return player:GetAttribute(Resonance.CompleteAttribute) == true
end

local monolith = sylvara:WaitForChild("Santuario"):WaitForChild("Monolito del mirador")
local inscription = Instance.new("ProximityPrompt")
inscription.ObjectText = "Mirador del Primer Pulso"
inscription.ActionText = "Leer inscripción"
inscription.KeyboardKeyCode = Enum.KeyCode.F
inscription.GamepadKeyCode = Enum.KeyCode.ButtonY
inscription.RequiresLineOfSight = false
inscription.MaxActivationDistance = 10
inscription.Enabled = complete()
inscription.Parent = monolith

local function refresh()
	if complete() then
		objective.Text = journalOpen and "Diario · Memoria del primer pulso" or "El Despertar · Misión completada"
		status.Text = journalOpen and "Alguien cerró el paso desde dentro. Investiga el monolito del mirador."
			or "+40 EXP  ·  +3 fragmentos  ·  Diario desbloqueado"
		if visitedOverlook and journalOpen then
			status.Text = "Mirador registrado. Tres estrellas señalan un archivo bajo el lago."
		end
		button.Visible = true
		button.BackgroundColor3 = aqua
		button.Text = journalOpen and "Cerrar diario" or "Abrir diario"
		return
	end

	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root then
		guide(root)
	end
	local distance = root and (root.Position - crystal.Position).Magnitude
	local scanned = player:GetAttribute("EcoDescubierto")
	if scanned and root then
		distance = math.min((root.Position - twin.Position).Magnitude, (root.Position - single.Position).Magnitude)
	end
	local ready = distance and Resonance.inRange(distance)

	objective.Text = ready and "Despierta el cristal" or "Sigue las luces hasta el altar"
	if scanned then
		objective.Text = "Pulso · Interpreta la memoria del altar"
	end
	if os.clock() < feedbackUntil then
		status.Text = feedback
	elseif scanned then
		status.Text = "Memoria del altar: «Dos voces abren el paso»."
	elseif ready then
		status.Text = "El Guante de Resonancia está listo."
	elseif distance then
		status.Text = string.format("Kael: «Sigue los faroles». Altar a %d m", math.ceil(distance * 0.28))
	else
		status.Text = "Preparando tu llegada a Sylvara…"
	end

	button.Visible = true
	button.BackgroundColor3 = ready and aqua or muted
	local hint = ({ [Enum.PreferredInput.KeyboardAndMouse] = "  [E]", [Enum.PreferredInput.Gamepad] = "  [X]" })[UserInputService.PreferredInput]
		or ""
	button.Text = (scanned and "PULSO" or "ECO") .. hint
end

inscription.Triggered:Connect(function()
	if not complete() then
		return
	end
	visitedOverlook = true
	journalOpen = true
	inscription.Enabled = false
	project(monolith, "CARTA CELESTE\n«Bajo el lago duerme el archivo».", 8)
	refresh()
end)

local function showCompletion()
	refresh()
	if not complete() then
		return
	end
	inscription.Enabled = not visitedOverlook

	for _, marker in bridge:GetChildren() do
		if marker:IsA("BasePart") then
			marker.CanCollide = true
			TweenService:Create(marker, TweenInfo.new(reduced and 0 or 0.55), { Transparency = 0.08 }):Play()
		end
	end
	TweenService:Create(crystal, TweenInfo.new(0.5), { Color = Color3.fromRGB(249, 223, 146) }):Play()
	local light = crystal:FindFirstChildOfClass("PointLight")
	if light then
		TweenService:Create(light, TweenInfo.new(0.5), { Color = Color3.fromRGB(249, 223, 146), Brightness = 3 }):Play()
	end
end

local function activate()
	if complete() then
		journalOpen = not journalOpen
		menuOpen = journalOpen
		menu.Visible = menuOpen
		menuStatus.Text = journalOpen
				and "Diario · Primer Pulso\n\nAlguien cerró el paso desde dentro.\n\nRecompensas\n• 40 EXP\n• 3 Fragmentos de Eco\n\nPróximo objetivo\n• Leer el monolito del mirador"
			or "Misiones\n• El Despertar: disponible\n\nInventario\n• Guante de Resonancia\n\nMapa\n• Claro · Santuario · Mirador"
		refresh()
		return
	end
	if os.clock() < retryAfter then
		return
	end
	retryAfter = os.clock() + Resonance.Cooldown
	if gauntletCore and gauntletCore.Parent and not reduced then
		gauntletCore.Size = Vector3.new(0.33, 0.52, 0.52)
		TweenService:Create(gauntletCore, TweenInfo.new(0.4), { Size = Vector3.new(0.19, 0.32, 0.32) }):Play()
	end
	activation:FireServer()
end

button.Activated:Connect(activate)
UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and (input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonX) then
		activate()
	end
end)

activation.OnClientEvent:Connect(function(result)
	if result == "OutOfRange" or result == "WrongSeal" then
		feedback = result == "WrongSeal" and "Una sola voz. Busca el sello con dos agujas."
			or "Acércate al objetivo para usar el guante."
		feedbackUntil = os.clock() + 2.5
		refresh()
	end
end)

characterDialogue.OnClientEvent:Connect(function(speaker, words)
	feedback = speaker .. ": «" .. words .. "»"
	feedbackUntil = os.clock() + 5
	refresh()
end)

local elapsed = 0
local update = RunService.Heartbeat:Connect(function(delta)
	elapsed += delta
	if elapsed >= 0.15 then
		elapsed = 0
		refresh()
	end
end)
player:GetAttributeChangedSignal(Resonance.CompleteAttribute):Connect(function()
	showCompletion()
	if complete() then
		project(twin, "ARQUITECTA 07\n«Yo cerré el paso. Desde dentro».", 9)
		update:Disconnect()
	end
end)
player:GetAttributeChangedSignal("EcoDescubierto"):Connect(function()
	project(crystal, "ARCHIVO DEL ALTAR\n«Dos voces abren el paso».", 6)
	refresh()
end)
showCompletion()
if complete() then
	update:Disconnect()
end
