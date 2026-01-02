local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local remoteEvent = game.ReplicatedStorage:WaitForChild("TeleportEvent")

local SOUND_ACTIVATE = "rbxassetid://9126102562"
local SOUND_PROCESSING = "rbxassetid://1841106534"
local SOUND_TELEPORT = "rbxassetid://9126102562"

local function createUI()
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "TeleportUI"
	screenGui.DisplayOrder = 10
	screenGui.IgnoreGuiInset = true
	screenGui.ResetOnSpawn = false
	screenGui.Parent = playerGui

	local blackFrame = Instance.new("Frame")
	blackFrame.Name = "BlackFrame"
	blackFrame.Size = UDim2.new(1, 0, 1, 0)
	blackFrame.Position = UDim2.new(0, 0, 0, 0)
	blackFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	blackFrame.BackgroundTransparency = 1
	blackFrame.BorderSizePixel = 0
	blackFrame.ZIndex = 1
	blackFrame.Parent = screenGui

	local vignette = Instance.new("ImageLabel")
	vignette.Name = "Vignette"
	vignette.Size = UDim2.new(1, 0, 1, 0)
	vignette.BackgroundTransparency = 1
	vignette.Image = "rbxassetid://4576475446"
	vignette.ImageTransparency = 1
	vignette.ZIndex = 2
	vignette.Parent = blackFrame

	local warningLine = Instance.new("Frame")
	warningLine.Name = "WarningLine"
	warningLine.Size = UDim2.new(1, 0, 0, 4)
	warningLine.Position = UDim2.new(0, 0, 0.1, 0)
	warningLine.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
	warningLine.BackgroundTransparency = 1
	warningLine.BorderSizePixel = 0
	warningLine.ZIndex = 3
	warningLine.Parent = blackFrame

	local container = Instance.new("Frame")
	container.Name = "Container"
	container.Size = UDim2.new(0.6, 0, 0.3, 0)
	container.Position = UDim2.new(0.2, 0, 0.35, 0)
	container.BackgroundTransparency = 1
	container.ZIndex = 3
	container.Parent = blackFrame

	local mainText = Instance.new("TextLabel")
	mainText.Name = "MainText"
	mainText.Size = UDim2.new(1, 0, 0.4, 0)
	mainText.Position = UDim2.new(0, 0, 0.3, 0)
	mainText.AnchorPoint = Vector2.new(0, 0)
	mainText.BackgroundTransparency = 1
	mainText.Text = "TELEPORTING."
	mainText.TextColor3 = Color3.fromRGB(255, 255, 255)
	mainText.TextScaled = true
	mainText.Font = Enum.Font.GothamBold
	mainText.TextTransparency = 1
	mainText.TextXAlignment = Enum.TextXAlignment.Center
	mainText.ZIndex = 5
	mainText.Parent = container

	local subText = Instance.new("TextLabel")
	subText.Name = "SubText"
	subText.Size = UDim2.new(1, 0, 0.15, 0)
	subText.Position = UDim2.new(0, 0, 0.75, 0)
	subText.BackgroundTransparency = 1
	subText.Text = "ACCESSING LOWER SECTOR"
	subText.TextColor3 = Color3.fromRGB(200, 200, 200)
	subText.TextScaled = true
	subText.Font = Enum.Font.Gotham
	subText.TextTransparency = 1
	subText.TextXAlignment = Enum.TextXAlignment.Center
	subText.ZIndex = 4
	subText.Parent = container

	local barBG = Instance.new("Frame")
	barBG.Name = "BarBG"
	barBG.Size = UDim2.new(0.8, 0, 0.02, 0)
	barBG.Position = UDim2.new(0.1, 0, 0.65, 0)
	barBG.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
	barBG.BackgroundTransparency = 1
	barBG.BorderSizePixel = 0
	barBG.ZIndex = 4
	barBG.Parent = container

	local barFill = Instance.new("Frame")
	barFill.Name = "BarFill"
	barFill.Size = UDim2.new(0, 0, 1, 0)
	barFill.BackgroundColor3 = Color3.fromRGB(255, 70, 70)
	barFill.BorderSizePixel = 0
	barFill.ZIndex = 5
	barFill.Parent = barBG

	return screenGui, blackFrame, mainText, subText, vignette, warningLine, barBG, barFill
end

local function playSoundEffect(soundId, volume, looped)
	local sound = Instance.new("Sound")
	sound.SoundId = soundId
	sound.Volume = volume or 0.5
	sound.Looped = looped or false
	sound.Parent = workspace.CurrentCamera
	sound:Play()

	if not looped then
		game:GetService("Debris"):AddItem(sound, 5)
	end

	return sound
end

local function disableCoreGuis()
	local coreGuiTypes = {
		Enum.CoreGuiType.PlayerList,
		Enum.CoreGuiType.Health,
		Enum.CoreGuiType.Backpack,
		Enum.CoreGuiType.Chat,
		Enum.CoreGuiType.EmotesMenu,
	}

	for _, guiType in ipairs(coreGuiTypes) do
		pcall(function()
			StarterGui:SetCoreGuiEnabled(guiType, false)
		end)
	end
end

local function enableCoreGuis()
	local coreGuiTypes = {
		Enum.CoreGuiType.Health,
		Enum.CoreGuiType.Backpack,
		Enum.CoreGuiType.Chat,
		Enum.CoreGuiType.EmotesMenu,
	}

	for _, guiType in ipairs(coreGuiTypes) do
		pcall(function()
			StarterGui:SetCoreGuiEnabled(guiType, true)
		end)
	end
end

remoteEvent.OnClientEvent:Connect(function(action)
	if action == "Start" then
		disableCoreGuis()

		local screenGui, blackFrame, mainText, subText, vignette, warningLine, barBG, barFill = createUI()

		playSoundEffect(SOUND_ACTIVATE, 0.6)

		local fadeIn = TweenService:Create(blackFrame, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {BackgroundTransparency = 0})
		fadeIn:Play()

		TweenService:Create(vignette, TweenInfo.new(0.8), {ImageTransparency = 0.3}):Play()

		task.wait(0.4)

		TweenService:Create(warningLine, TweenInfo.new(0.3), {BackgroundTransparency = 0}):Play()

		TweenService:Create(mainText, TweenInfo.new(0.5), {TextTransparency = 0}):Play()
		TweenService:Create(subText, TweenInfo.new(0.5), {TextTransparency = 0.3}):Play()
		TweenService:Create(barBG, TweenInfo.new(0.5), {BackgroundTransparency = 0}):Play()

		task.wait(0.5)

		local processSound = playSoundEffect(SOUND_PROCESSING, 0.4, true)

		local dotTask = task.spawn(function()
			local dotFrames = {"TELEPORTING.", "TELEPORTING..", "TELEPORTING..."}
			local index = 1
			while mainText.Parent do
				mainText.Text = dotFrames[index]
				index = index + 1
				if index > 3 then index = 1 end
				task.wait(0.5)
			end
		end)

		TweenService:Create(barFill, TweenInfo.new(4.5, Enum.EasingStyle.Linear), {Size = UDim2.new(1, 0, 1, 0)}):Play()

		local pulseTask = task.spawn(function()
			while warningLine.Parent do
				TweenService:Create(warningLine, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {BackgroundTransparency = 0.5}):Play()
				task.wait(0.5)
				TweenService:Create(warningLine, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {BackgroundTransparency = 0}):Play()
				task.wait(0.5)
			end
		end)

		task.wait(4)

		task.cancel(dotTask)
		task.cancel(pulseTask)
		if processSound then processSound:Stop() end

		playSoundEffect(SOUND_TELEPORT, 0.8)

		local flashFrame = Instance.new("Frame")
		flashFrame.Size = UDim2.new(1, 0, 1, 0)
		flashFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		flashFrame.BackgroundTransparency = 0
		flashFrame.BorderSizePixel = 0
		flashFrame.ZIndex = 10
		flashFrame.Parent = screenGui

		TweenService:Create(flashFrame, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
		task.wait(0.3)
		flashFrame:Destroy()

	elseif action == "Finish" then
		local screenGui = playerGui:FindFirstChild("TeleportUI")
		if not screenGui then return end

		local blackFrame = screenGui:FindFirstChild("BlackFrame")

		for _, obj in ipairs(blackFrame:GetDescendants()) do
			if obj:IsA("GuiObject") then
				if obj:IsA("TextLabel") then
					TweenService:Create(obj, TweenInfo.new(1), {TextTransparency = 1}):Play()
				elseif obj:IsA("ImageLabel") then
					TweenService:Create(obj, TweenInfo.new(1), {ImageTransparency = 1}):Play()
				else
					TweenService:Create(obj, TweenInfo.new(1), {BackgroundTransparency = 1}):Play()
				end
			end
		end

		local fadeOut = TweenService:Create(blackFrame, TweenInfo.new(1), {BackgroundTransparency = 1})
		fadeOut:Play()
		fadeOut.Completed:Wait()

		screenGui:Destroy()

		enableCoreGuis()
	end
end)