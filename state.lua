-- core/state.lua
-- Shared services, state, theme constants, and world/info helpers

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local MaterialService = game:GetService("MaterialService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")

local lp = Players.LocalPlayer
local pgui = lp:WaitForChild("PlayerGui")

if pgui:FindFirstChild("CyanogenGui") then
	pgui.CyanogenGui:Destroy()
end

local function patchSharedDataScraps()
	local sharedData = ReplicatedStorage:FindFirstChild("SharedData")
	local scrapsMod = sharedData and sharedData:FindFirstChild("Scraps")
	if scrapsMod and scrapsMod:IsA("ModuleScript") then
		local ok, modTbl = pcall(require, scrapsMod)
		if ok and type(modTbl) == "table" then
			modTbl.GeneratorAbility = true
			modTbl.CanTargetStash = true
		end
	end
end
pcall(patchSharedDataScraps)

local lobbyTps = {
	{ name = "Dandy Store", path = { "DandyStore", "Head" } },
	{ name = "Dioda Store", path = { "DiodaStore", "Head" } },
	{ name = "Dyle Store", path = { "DyleStore", "Head" } },
	{ name = "Lobby", path = { "ToonSpawn" } },
	{ name = "Baseplate", path = { "Baseplate" } },
	{ name = "Elevator Middle", path = { "Elevators", "CenterGate", "Gate" } },
	{ name = "Elevator Left", path = { "Elevators", "LeftGate", "Gate" } },
	{ name = "Elevator Right", path = { "Elevators", "RightGate", "Gate" } },
}

local ingameTps = {
	{
		name = "Inside Elevator",
		path = { "Elevators", "Elevator", "SpawnZones" },
		fallbackPath = { "Elevators", "Elevator" },
	},
	{ name = "Baseplate", path = { "Baseplate" } },
}

local slotChoices = { "Slot1", "Slot2", "Slot3" }

local theme = {
	cyan = Color3.fromRGB(0, 225, 255),
	bgDark = Color3.fromRGB(16, 18, 22),
	boxDark = Color3.fromRGB(26, 30, 36),
	borderGray = Color3.fromRGB(70, 76, 86),
	textLight = Color3.fromRGB(235, 240, 248),
	tPanel = TweenInfo.new(0.28, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
	tFast = TweenInfo.new(0.16, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
	tBack = TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	tOut = TweenInfo.new(0.35, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
}

local origLighting = {
	Ambient = Lighting.Ambient,
	OutdoorAmbient = Lighting.OutdoorAmbient,
	Brightness = Lighting.Brightness,
	GlobalShadows = Lighting.GlobalShadows,
	FogEnd = Lighting.FogEnd,
	FogStart = Lighting.FogStart,
}
local origFov = workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView or 70

local state = {
	origs = {},
	currSkin = nil,
	skinBtns = {},
	skins = {},
	twistedAnimPacks = {},
	allSkinEntries = {},
	fakeSkinOpts = {},
	pickedFakeSkin = nil,
	activeFakeSkin = nil,
	fakeSkinDropOpen = false,
	pickedTwistedPack = nil,
	twistedDropOpen = false,
	pickedHeadTex = "NormalTexture",
	headTexModeActive = false,
	origHeadData = nil,
	lobbyTps = lobbyTps,
	ingameTps = ingameTps,
	slotChoices = slotChoices,
	activeTpList = lobbyTps,
	pickedTp = lobbyTps[1],
	dropOpen = false,
	binds = {},
	bindBtns = {},
	listeningId = nil,
	listeningBtn = nil,
	floorItemOpts = {},
	pickedFloorItem = nil,
	floorItemDropOpen = false,
	setSpeedEnabled = false,
	setSpeedVal = 24,
	addSpeedVal = 0,
	baseWalkSpeed = nil,
	lastAppliedWalkSpeed = nil,
	autoGteEnabled = false,
	autoGteTriggered = false,
	no2022MaterialsEnabled = false,
	origUse2022Materials = nil,
	spinEnabled = false,
	spinSpeedVal = 12,
	fovEnabled = false,
	fovVal = 70,
	jumpPowerEnabled = false,
	jumpPowerVal = 50,
	fullbrightEnabled = false,
	backflipBusy = false,
	votingEnabled = false,
	origVoting = nil,
	finishedMachinesEnabled = false,
	finishedMachinesVal = 0,
	origFinishedMachines = nil,
	neededMachinesEnabled = false,
	neededMachinesVal = 1,
	origNeededMachines = nil,
	pickedSlotName = "Slot1",
	slotDropOpen = false,
	slotItemOpts = {},
	pickedSlotItem = nil,
	slotItemDropOpen = false,
	slotOrigValues = {},
	customNameText = "",
	customUsernameText = "",
	nameOverrideActive = false,
	origNameTagTexts = {},
	machineEspEnabled = false,
	twistedEspEnabled = false,
	itemEspEnabled = false,
	fakeItemOpts = {},
	pickedFakeItem = nil,
	itemDropOpen = false,
	spawnedFakeItems = {},
	espGuis = {},
	espHighlights = {},
	refreshes = {},
	contextCallbacks = {},
	lastInGameState = nil,
	uiHooks = {},
}

do
	local ok, val = pcall(function()
		return MaterialService.Use2022Materials
	end)
	if ok then
		state.origUse2022Materials = val
	end
end

local ctx = {
	services = {
		Players = Players,
		Lighting = Lighting,
		MaterialService = MaterialService,
		ReplicatedStorage = ReplicatedStorage,
		RunService = RunService,
		TweenService = TweenService,
		UserInputService = UserInputService,
		CollectionService = CollectionService,
	},
	lp = lp,
	pgui = pgui,
	theme = theme,
	origLighting = origLighting,
	origFov = origFov,
	state = state,
	actionMap = {},
	fns = {},
}

function ctx.fns.isInGame()
	if workspace:FindFirstChild("CurrentRoom") ~= nil then
		return true
	end
	local elevatorsFolder = workspace:FindFirstChild("Elevators")
	if elevatorsFolder and elevatorsFolder:FindFirstChild("Elevator") ~= nil then
		return true
	end
	if workspace:FindFirstChild("Elevator") ~= nil then
		return true
	end
	local info = workspace:FindFirstChild("Info")
	if info then
		local floorActive = info:FindFirstChild("FloorActive")
		if floorActive and floorActive:IsA("BoolValue") and floorActive.Value == true then
			return true
		end
	end
	return false
end

function ctx.fns.getFloorFolder()
	local curRoom = workspace:FindFirstChild("CurrentRoom")
	if not curRoom then
		return nil
	end
	for _, child in ipairs(curRoom:GetChildren()) do
		if (child:IsA("Model") or child:IsA("Folder"))
			and (child:FindFirstChild("Generators") or child:FindFirstChild("Monsters") or child:FindFirstChild("Items")) then
			return child
		end
	end
	return curRoom:FindFirstChildWhichIsA("Model") or curRoom:FindFirstChildWhichIsA("Folder")
end

function ctx.fns.getPrimaryPartOrTarget(inst)
	if not inst then
		return nil
	end
	if inst:IsA("BasePart") then
		return inst
	end
	if inst:IsA("Attachment") then
		return inst.Parent and inst.Parent:IsA("BasePart") and inst.Parent or nil
	end
	if inst:IsA("Model") then
		return inst.PrimaryPart or inst:FindFirstChild("HumanoidRootPart") or inst:FindFirstChild("Head") or inst:FindFirstChildWhichIsA("BasePart", true)
	end
	return inst:FindFirstChildWhichIsA("BasePart", true)
end

function ctx.fns.readInfoValue(name)
	local info = workspace:FindFirstChild("Info")
	if not info then
		return nil
	end
	local obj = info:FindFirstChild(name)
	if obj and obj:IsA("ValueBase") then
		return obj.Value
	elseif info:GetAttribute(name) ~= nil then
		return info:GetAttribute(name)
	end
	return nil
end

function ctx.fns.writeInfoValue(name, val)
	local info = workspace:FindFirstChild("Info")
	if not info then
		return
	end
	local obj = info:FindFirstChild(name)
	if obj and obj:IsA("ValueBase") then
		pcall(function()
			obj.Value = val
		end)
	elseif info:GetAttribute(name) ~= nil then
		pcall(function()
			info:SetAttribute(name, val)
		end)
	end
end

function ctx.fns.firePromptOnce(prox)
	if not prox then
		return
	end
	pcall(function()
		if fireproximityprompt then
			fireproximityprompt(prox)
		else
			prox:InputHoldBegin()
			task.delay(0.06, function()
				pcall(function()
					prox:InputHoldEnd()
				end)
			end)
		end
	end)
end

return ctx
