-- init.lua
-- Entrypoint: loads modules over HTTP/GitHub from the repo root and starts loops

local BASE_URL = "https://raw.githubusercontent.com/Subspace255/CyanogenGUI/main/"

local function loadMod(fileName)
	local src = game:HttpGet(BASE_URL .. fileName)
	local fn, err = loadstring(src, "@" .. fileName)
	assert(fn, "Failed to compile " .. fileName .. ": " .. tostring(err))
	return fn()
end

local ctx = loadMod("state.lua")
loadMod("main.lua")(ctx)
loadMod("fun.lua")(ctx)
loadMod("skins.lua")(ctx)
loadMod("teleports.lua")(ctx)
loadMod("gui.lua")(ctx)
loadMod("loading.lua")(ctx)

local lp = ctx.lp
local state = ctx.state
local fns = ctx.fns
local RunService = ctx.services.RunService

lp.CharacterAdded:Connect(function(char)
	state.currSkin = nil
	state.activeFakeSkin = nil
	state.headTexModeActive = false
	state.origHeadData = nil
	state.baseWalkSpeed = nil
	state.lastAppliedWalkSpeed = nil
	state.autoGteTriggered = false
	state.backflipBusy = false
	table.clear(state.origs)
	table.clear(state.slotOrigValues)
	table.clear(state.origNameTagTexts)
	fns.syncSkinBtns()
	local hum = char:WaitForChild("Humanoid", 5)
	if hum then
		state.baseWalkSpeed = hum.WalkSpeed
		fns.applyJumpPowerState(hum)
	end
	if state.spinEnabled then
		task.defer(function()
			fns.applySpinState(char, true, state.spinSpeedVal)
		end)
	end
	if state.nameOverrideActive then
		task.defer(function()
			fns.applyNameTagOverrides(char)
		end)
	end
end)

do
	local espAccum = 0
	state.loopConn = RunService.Heartbeat:Connect(function(dt)
		if state.destroyed then
			return
		end

		local char = lp.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local inGame = fns.isInGame()
		fns.syncContextVisibility(false)

		if state.no2022MaterialsEnabled then
			fns.setNo2022Materials(true)
		end

		if state.nameOverrideActive then
			fns.applyNameTagOverrides(char)
		end

		if state.headTexModeActive and char then
			local texId = fns.readConfigTextureId(char, state.pickedHeadTex)
			if texId then
				fns.applyTextureToHeadOnly(char, texId)
			end
		end

		if hum then
			if state.baseWalkSpeed == nil or state.lastAppliedWalkSpeed == nil or math.abs(hum.WalkSpeed - state.lastAppliedWalkSpeed) > 0.05 then
				state.baseWalkSpeed = hum.WalkSpeed
			end
			fns.applyJumpPowerState(hum)

			local desiredSpeed = state.setSpeedEnabled and math.max(0, state.setSpeedVal + state.addSpeedVal)
				or (state.addSpeedVal ~= 0 and math.max(0, state.baseWalkSpeed + state.addSpeedVal) or nil)

			if desiredSpeed ~= nil then
				hum.WalkSpeed = desiredSpeed
				state.lastAppliedWalkSpeed = desiredSpeed
			elseif state.lastAppliedWalkSpeed ~= nil then
				hum.WalkSpeed = state.baseWalkSpeed
				state.lastAppliedWalkSpeed = nil
			end
		end

		if state.fovEnabled and workspace.CurrentCamera then
			workspace.CurrentCamera.FieldOfView = state.fovVal
		end
		if state.fullbrightEnabled then
			fns.applyFullbright(true)
		end
		if state.votingEnabled then
			fns.setVotingState(true)
		end
		if state.finishedMachinesEnabled then
			fns.setNumberInfoState("GeneratorsCompleted", true, state.finishedMachinesVal, "finished")
		end
		if state.neededMachinesEnabled then
			fns.setNumberInfoState("RequiredGenerators", true, state.neededMachinesVal, "needed")
		end

		if state.autoGteEnabled and inGame then
			local info = workspace:FindFirstChild("Info")
			local panicObj = info and info:FindFirstChild("Panic")
			local isPanic = (panicObj and panicObj:IsA("BoolValue") and panicObj.Value == true) or (info and info:GetAttribute("Panic") == true)
			if isPanic and not state.autoGteTriggered then
				state.autoGteTriggered = true
				fns.doTp({ name = "Inside Elevator", path = { "Elevators", "Elevator", "SpawnZones" }, fallbackPath = { "Elevators", "Elevator" } })
			elseif not isPanic then
				state.autoGteTriggered = false
			end
		end

		espAccum += dt
		if espAccum >= 0.4 then
			espAccum = 0
			if not inGame or not (state.machineEspEnabled or state.twistedEspEnabled or state.itemEspEnabled) then
				fns.clearAllEsps()
			else
				fns.updateEsps()
			end
		end
	end)
end
