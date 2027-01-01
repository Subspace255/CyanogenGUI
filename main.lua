-- modules/main.lua
-- Speed, JumpPower, Finish Meter Mastery (TP Walk), 2022 Materials, FOV, Fullbright, Auto GTE, Machine/Item TP, Monster Box, and ESPs

return function(ctx)
	local MaterialService = ctx.services.MaterialService
	local ReplicatedStorage = ctx.services.ReplicatedStorage
	local RunService = ctx.services.RunService
	local lp = ctx.lp
	local pgui = ctx.pgui
	local state = ctx.state
	local fns = ctx.fns
	local cyan = ctx.theme.cyan
	local origLighting = ctx.origLighting
	local origFov = ctx.origFov

	state.travelBoostEnabled = state.travelBoostEnabled or false
	state.travelBoostSpeed = state.travelBoostSpeed or 5000
	state.monsterHitboxEnabled = state.monsterHitboxEnabled or false
	state.monsterHitboxSize = state.monsterHitboxSize or 20
	state.monsterHitboxParts = state.monsterHitboxParts or {}

	local travelBoostConn = nil
	local monsterHitboxConn = nil
	local lastTpWalkTick = 0
	local lastHitboxSize = nil

	function fns.setNo2022Materials(active)
		state.no2022MaterialsEnabled = active
		if active then
			if state.origUse2022Materials == nil then
				local ok, cur = pcall(function()
					return MaterialService.Use2022Materials
				end)
				if ok then
					state.origUse2022Materials = cur
				end
			end
			pcall(function()
				MaterialService.Use2022Materials = false
			end)
		else
			local target = state.origUse2022Materials
			if target == nil then
				target = true
			end
			pcall(function()
				MaterialService.Use2022Materials = target
			end)
		end
	end

	function fns.applyJumpPowerState(hum)
		if not hum then
			return
		end
		hum.UseJumpPower = true
		hum.JumpPower = state.jumpPowerEnabled and state.jumpPowerVal or 0
	end

	function fns.restoreWalkSpeed(hum)
		if not hum then
			return
		end
		if state.baseWalkSpeed ~= nil then
			hum.WalkSpeed = state.baseWalkSpeed
		end
		state.lastAppliedWalkSpeed = nil
	end

	function fns.setTravelBoost(active, stepVal)
		state.travelBoostEnabled = active == true
		if stepVal ~= nil then
			state.travelBoostSpeed = tonumber(stepVal) or state.travelBoostSpeed
		end

		if travelBoostConn then
			travelBoostConn:Disconnect()
			travelBoostConn = nil
		end

		if not state.travelBoostEnabled then
			local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
			if hum then
				fns.restoreWalkSpeed(hum)
			end
			return
		end

		travelBoostConn = RunService.Heartbeat:Connect(function()
			if state.destroyed or not state.travelBoostEnabled then
				return
			end
			local now = os.clock()
			if now - lastTpWalkTick < 0.05 then
				return
			end

			local char = lp.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if not hum or not root then
				return
			end

			local moveDir = hum.MoveDirection
			if moveDir.Magnitude < 0.05 then
				local cam = workspace.CurrentCamera
				if cam then
					local look = cam.CFrame.LookVector
					moveDir = Vector3.new(look.X, 0, look.Z)
				end
			end

			if moveDir.Magnitude > 0.05 then
				local flatDir = Vector3.new(moveDir.X, 0, moveDir.Z).Unit
				local stepDist = tonumber(state.travelBoostSpeed) or 5000
				lastTpWalkTick = now
				root.AssemblyLinearVelocity = Vector3.zero
				root.CFrame = root.CFrame + (flatDir * stepDist)
			end
		end)
	end

	function fns.applyFullbright(active)
		if active then
			ctx.services.Lighting.Ambient = Color3.new(1, 1, 1)
			ctx.services.Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
			ctx.services.Lighting.Brightness = 2
			ctx.services.Lighting.GlobalShadows = false
			ctx.services.Lighting.FogStart = 100000
			ctx.services.Lighting.FogEnd = 100000
		else
			for k, v in pairs(origLighting) do
				ctx.services.Lighting[k] = v
			end
		end
	end

	local function clearMonsterHitboxes()
		for key, entry in pairs(state.monsterHitboxParts) do
			local part = type(entry) == "table" and entry.part or entry
			if part and part.Parent then
				part:Destroy()
			end
			state.monsterHitboxParts[key] = nil
		end
		lastHitboxSize = nil
	end

	local function stopMonsterHitboxLoop()
		if monsterHitboxConn then
			monsterHitboxConn:Disconnect()
			monsterHitboxConn = nil
		end
	end

	local function createMonsterHitboxPart(m, hrp, sz)
		local old = m:FindFirstChild("CyanMonsterBox")
		if old then
			old:Destroy()
		end

		local part = Instance.new("Part")
		part.Name = "CyanMonsterBox"
		part.Shape = Enum.PartType.Block
		part.Material = Enum.Material.SmoothPlastic
		part.Transparency = 1
		part.Size = Vector3.new(sz, sz, sz)
		part.CFrame = hrp.CFrame
		part.CanCollide = false
		part.CanTouch = true
		part.CanQuery = false
		part.Anchored = true
		part.Parent = m
		return part
	end

	local function syncMonsterHitboxPositions()
		if state.destroyed or not state.monsterHitboxEnabled or not fns.isInGame() then
			return
		end
		for m, entry in pairs(state.monsterHitboxParts) do
			if typeof(m) == "Instance" and m.Parent and type(entry) == "table" then
				local hrp = entry.hrp
				local hb = entry.part
				if hrp and hrp.Parent and hb and hb.Parent then
					hb.CFrame = hrp.CFrame
				end
			end
		end
	end

	local function startMonsterHitboxLoop()
		if monsterHitboxConn then
			return
		end
		monsterHitboxConn = RunService.Heartbeat:Connect(function()
			if state.destroyed or not state.monsterHitboxEnabled then
				stopMonsterHitboxLoop()
				clearMonsterHitboxes()
				return
			end
			syncMonsterHitboxPositions()
		end)
	end

	function fns.updateMonsterHitboxes()
		if not fns.isInGame() or not state.monsterHitboxEnabled then
			stopMonsterHitboxLoop()
			clearMonsterHitboxes()
			return
		end

		local floorObj = fns.getFloorFolder()
		local monstersFolder = floorObj and floorObj:FindFirstChild("Monsters")
		if not monstersFolder then
			stopMonsterHitboxLoop()
			clearMonsterHitboxes()
			return
		end

		local sz = tonumber(state.monsterHitboxSize) or 20
		local sizeChanged = (lastHitboxSize ~= sz)
		local vecSize = sizeChanged and Vector3.new(sz, sz, sz) or nil
		local activeMonsters = {}

		for _, m in ipairs(monstersFolder:GetChildren()) do
			if m:IsA("Model") or m:IsA("Folder") then
				local hrp = m:FindFirstChild("HumanoidRootPart", true)
				if hrp and hrp:IsA("BasePart") then
					activeMonsters[m] = true
					local entry = state.monsterHitboxParts[m]
					local hb = entry and entry.part

					if not hb or not hb.Parent or hb.Parent ~= m then
						hb = createMonsterHitboxPart(m, hrp, sz)
						state.monsterHitboxParts[m] = { part = hb, hrp = hrp }
					else
						entry.hrp = hrp
						hb.Anchored = true
						hb.CanCollide = false
						if sizeChanged and vecSize then
							hb.Size = vecSize
						end
					end

					hb.CFrame = hrp.CFrame
				end
			end
		end

		for m, entry in pairs(state.monsterHitboxParts) do
			if not activeMonsters[m] or not m.Parent then
				local hb = type(entry) == "table" and entry.part or entry
				if hb and hb.Parent then
					hb:Destroy()
				end
				state.monsterHitboxParts[m] = nil
			end
		end

		lastHitboxSize = sz
		startMonsterHitboxLoop()
	end

	function fns.setMonsterHitboxEnabled(active)
		state.monsterHitboxEnabled = active == true
		fns.updateMonsterHitboxes()
		if state.refreshes.monster_hitbox then
			state.refreshes.monster_hitbox()
		end
	end

	local function isMachineCompleted(genModel)
		if not genModel then
			return true
		end
		local stats = genModel:FindFirstChild("Stats")
		if stats then
			for _, flagName in ipairs({ "Completed", "Finished", "Done" }) do
				local fObj = stats:FindFirstChild(flagName)
				if (fObj and fObj:IsA("BoolValue") and fObj.Value == true) or stats:GetAttribute(flagName) == true then
					return true
				end
			end
			local curObj = stats:FindFirstChild("CurrentAmount")
			local reqObj = stats:FindFirstChild("RequiredAmount")
			local curVal = (curObj and curObj:IsA("ValueBase") and tonumber(curObj.Value)) or tonumber(stats:GetAttribute("CurrentAmount"))
			local reqVal = (reqObj and reqObj:IsA("ValueBase") and tonumber(reqObj.Value)) or tonumber(stats:GetAttribute("RequiredAmount"))
			if curVal and reqVal and reqVal > 0 and curVal >= reqVal then
				return true
			end
		end
		return false
	end

	local function findScrapsAttachPoint(genModel)
		if not genModel then
			return nil
		end
		return genModel:FindFirstChild("ScrapsAttachPoint", true) or genModel:FindFirstChild("ScrapsAttatchPoint", true)
	end

	local function getMachinePromptInfo(genModel)
		if not genModel then
			return nil, nil, nil
		end
		local scrapsPt = findScrapsAttachPoint(genModel)
		local promptObj = scrapsPt or genModel:FindFirstChild("Prompt", true)
		local targetCf, targetPos
		if promptObj then
			if promptObj:IsA("BasePart") then
				targetCf, targetPos = promptObj.CFrame, promptObj.Position
			elseif promptObj:IsA("Attachment") then
				targetCf, targetPos = promptObj.WorldCFrame, promptObj.WorldPosition
			elseif promptObj:IsA("Model") then
				targetCf, targetPos = promptObj:GetPivot(), promptObj:GetPivot().Position
			else
				local partInside = promptObj:FindFirstChildWhichIsA("BasePart", true)
				if partInside then
					targetCf, targetPos = partInside.CFrame, partInside.Position
				end
			end
		end
		if not targetCf or not targetPos then
			local fallbackPart = fns.getPrimaryPartOrTarget(genModel)
			if fallbackPart then
				targetCf, targetPos = fallbackPart.CFrame, fallbackPart.Position
			end
		end
		local prox = (scrapsPt and scrapsPt:FindFirstChildWhichIsA("ProximityPrompt", true))
			or (promptObj and promptObj:FindFirstChildWhichIsA("ProximityPrompt", true))
			or genModel:FindFirstChildWhichIsA("ProximityPrompt", true)
		return targetCf, targetPos, prox
	end

	local function tpAndPromptNearestMachineOnce()
		if not fns.isInGame() then
			return false
		end
		local char = lp.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not root then
			return false
		end
		local floorObj = fns.getFloorFolder()
		local gens = floorObj and floorObj:FindFirstChild("Generators")
		if not gens then
			return false
		end
		local bestCf, bestPos, bestProx, closestDist = nil, nil, nil, math.huge
		for _, g in ipairs(gens:GetChildren()) do
			if not isMachineCompleted(g) then
				local cf, pos, prox = getMachinePromptInfo(g)
				if cf and pos then
					local d = (pos - root.Position).Magnitude
					if d < closestDist then
						closestDist, bestCf, bestPos, bestProx = d, cf, pos, prox
					end
				end
			end
		end
		if not bestCf or not bestPos then
			return false
		end
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = CFrame.new(bestPos + Vector3.new(0, 2.5, 0)) * CFrame.Angles(0, select(2, bestCf:ToEulerAnglesYXZ()), 0)
		if hum then
			hum.Sit = false
		end
		fns.firePromptOnce(bestProx)
		return true
	end

	function fns.tpToNearestMachineAndPrompt()
		local ok = tpAndPromptNearestMachineOnce()
		if not ok then
			return
		end
		task.delay(0.14, function()
			if lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") then
				tpAndPromptNearestMachineOnce()
			end
		end)
	end

	function fns.getFloorItemOptions()
		local out = {}
		if not fns.isInGame() then
			return out
		end
		local floorObj = fns.getFloorFolder()
		local itemsFolder = floorObj and floorObj:FindFirstChild("Items")
		if not itemsFolder then
			return out
		end
		for _, it in ipairs(itemsFolder:GetChildren()) do
			if fns.getPrimaryPartOrTarget(it) then
				table.insert(out, { name = it.Name, instance = it })
			end
		end
		table.sort(out, function(a, b)
			return string.lower(a.name) < string.lower(b.name)
		end)
		return out
	end

	local function tpAndPromptFloorItemOnce(itemOpt)
		if not fns.isInGame() then
			return false
		end
		local char = lp.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not root then
			return false
		end
		local opt = itemOpt or state.pickedFloorItem
		if not opt or not opt.instance or not opt.instance.Parent then
			return false
		end
		local targetPart = fns.getPrimaryPartOrTarget(opt.instance)
		if not targetPart then
			return false
		end
		local itemPos = targetPart.Position
		local dir = Vector3.new(itemPos.X - root.Position.X, 0, itemPos.Z - root.Position.Z)
		dir = dir.Magnitude < 1e-4 and Vector3.new(0, 0, -1) or dir.Unit
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = CFrame.lookAt(itemPos - (dir * 2.0), itemPos)
		if hum then
			hum.Sit = false
		end
		fns.firePromptOnce(opt.instance:FindFirstChildWhichIsA("ProximityPrompt", true))
		return true
	end

	function fns.doTpToFloorItem(itemOpt)
		local ok = tpAndPromptFloorItemOnce(itemOpt)
		if not ok then
			return
		end
		task.delay(0.14, function()
			if lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") then
				tpAndPromptFloorItemOnce(itemOpt)
			end
		end)
	end

	function fns.clearEspByTag(tag)
		for key, guiObj in pairs(state.espGuis) do
			if string.sub(key, 1, #tag + 1) == tag .. "_" then
				if guiObj and guiObj.Parent then
					guiObj:Destroy()
				end
				state.espGuis[key] = nil
			end
		end
		for key, hl in pairs(state.espHighlights) do
			if string.sub(key, 1, #tag + 1) == tag .. "_" then
				if hl and hl.Parent then
					hl:Destroy()
				end
				state.espHighlights[key] = nil
			end
		end
	end

	function fns.clearAllEsps()
		fns.clearEspByTag("mach")
		fns.clearEspByTag("twst")
		fns.clearEspByTag("item")
		stopMonsterHitboxLoop()
		clearMonsterHitboxes()
	end

	local function lookupModuleData(folderName, targetName)
		local rep = ReplicatedStorage:FindFirstChild(folderName)
		if not rep then
			return nil
		end
		local exact = rep:FindFirstChild(targetName)
		if exact and exact:IsA("ModuleScript") then
			local ok, data = pcall(require, exact)
			if ok and type(data) == "table" then
				return data
			end
		end
		for _, ms in ipairs(rep:GetDescendants()) do
			if ms:IsA("ModuleScript") and string.lower(ms.Name) == string.lower(targetName) then
				local ok, data = pcall(require, ms)
				if ok and type(data) == "table" then
					return data
				end
			end
		end
		return nil
	end

	local function getRarityColor(rarity, fallback)
		local r = string.lower(tostring(rarity or ""))
		if r == "main" or r == "lethal" then
			return Color3.fromRGB(255, 70, 90)
		elseif r == "rare" then
			return Color3.fromRGB(255, 175, 55)
		elseif r == "uncommon" then
			return Color3.fromRGB(110, 210, 255)
		elseif r == "common" then
			return Color3.fromRGB(225, 230, 238)
		end
		return fallback
	end

	local function attachEsp(tag, keySuffix, inst, mainText, aboveText, iconAsset, color)
		local part = fns.getPrimaryPartOrTarget(inst)
		if not part then
			return
		end
		local fullKey = tag .. "_" .. keySuffix
		local hl = state.espHighlights[fullKey]
		if not hl or not hl.Parent then
			hl = Instance.new("Highlight")
			hl.Name = "CyanEspHl"
			hl.Adornee = inst:IsA("Model") and inst or part
			hl.FillTransparency = 0.65
			hl.OutlineTransparency = 0.1
			hl.Parent = pgui
			state.espHighlights[fullKey] = hl
		end
		hl.FillColor = color
		hl.OutlineColor = color

		local bb = state.espGuis[fullKey]
		if not bb or not bb.Parent then
			bb = Instance.new("BillboardGui")
			bb.Name = "CyanEspTag"
			bb.Adornee = part
			bb.Size = UDim2.fromOffset(185, 62)
			bb.StudsOffset = Vector3.new(0, 3.2, 0)
			bb.AlwaysOnTop = true
			bb.Parent = pgui

			local iconImg = Instance.new("ImageLabel")
			iconImg.Name = "EspIcon"
			iconImg.AnchorPoint = Vector2.new(0.5, 0)
			iconImg.Size = UDim2.fromOffset(22, 22)
			iconImg.Position = UDim2.new(0.5, 0, 0, 0)
			iconImg.BackgroundTransparency = 1
			iconImg.BorderSizePixel = 0
			iconImg.Parent = bb

			local aboveLbl = Instance.new("TextLabel")
			aboveLbl.Name = "AboveText"
			aboveLbl.Size = UDim2.new(1, 0, 0, 15)
			aboveLbl.BackgroundTransparency = 1
			aboveLbl.Font = Enum.Font.Code
			aboveLbl.TextSize = 11
			aboveLbl.TextStrokeTransparency = 0.25
			aboveLbl.TextStrokeColor3 = Color3.new(0, 0, 0)
			aboveLbl.Parent = bb

			local mainLbl = Instance.new("TextLabel")
			mainLbl.Name = "MainText"
			mainLbl.Size = UDim2.new(1, 0, 0, 16)
			mainLbl.BackgroundTransparency = 1
			mainLbl.Font = Enum.Font.Code
			mainLbl.TextSize = 12
			mainLbl.TextStrokeTransparency = 0.25
			mainLbl.TextStrokeColor3 = Color3.new(0, 0, 0)
			mainLbl.Parent = bb

			state.espGuis[fullKey] = bb
		end

		local hasIcon = type(iconAsset) == "string" and iconAsset ~= ""
		local hasAbove = type(aboveText) == "string" and aboveText ~= ""
		local iconImg = bb:FindFirstChild("EspIcon")
		local aboveLbl = bb:FindFirstChild("AboveText")
		local mainLbl = bb:FindFirstChild("MainText")
		if iconImg then
			iconImg.Visible = hasIcon
			iconImg.Image = hasIcon and iconAsset or ""
		end
		local curY = hasIcon and 22 or 0
		if aboveLbl then
			aboveLbl.Visible = hasAbove
			aboveLbl.Text = hasAbove and aboveText or ""
			aboveLbl.TextColor3 = color
			aboveLbl.Position = UDim2.fromOffset(0, curY)
			if hasAbove then
				curY += 15
			end
		end
		if mainLbl then
			mainLbl.Text = mainText
			mainLbl.TextColor3 = color
			mainLbl.Position = UDim2.fromOffset(0, curY)
		end
	end

	local function readGeneratorInfo(genModel)
		local stats = genModel:FindFirstChild("Stats")
		if not stats then
			return ""
		end
		local parts = {}
		local connieObj = stats:FindFirstChild("Connie")
		if (connieObj and connieObj:IsA("BoolValue") and connieObj.Value == true) or stats:GetAttribute("Connie") == true then
			table.insert(parts, "[[Connie]]")
		end
		local curObj = stats:FindFirstChild("CurrentAmount")
		local reqObj = stats:FindFirstChild("RequiredAmount")
		local curVal = (curObj and curObj:IsA("ValueBase") and tonumber(curObj.Value)) or tonumber(stats:GetAttribute("CurrentAmount"))
		local reqVal = (reqObj and reqObj:IsA("ValueBase") and tonumber(reqObj.Value)) or tonumber(stats:GetAttribute("RequiredAmount"))
		if curVal and reqVal then
			table.insert(parts, tostring(math.floor(curVal + 0.5)) .. " / " .. tostring(math.floor(reqVal + 0.5)))
		elseif curVal then
			table.insert(parts, tostring(math.floor(curVal + 0.5)))
		end
		return table.concat(parts, "  ")
	end

	local function readResearchCapsuleMonster(itemInst)
		local prompt = itemInst:FindFirstChild("Prompt", true)
		if not prompt then
			return nil
		end
		local monsterObj = prompt:FindFirstChild("Monster")
		local rawMonster = (monsterObj and monsterObj:IsA("ValueBase") and tostring(monsterObj.Value))
			or (prompt:GetAttribute("Monster") ~= nil and tostring(prompt:GetAttribute("Monster")) or nil)
		if not rawMonster or rawMonster == "" then
			return nil
		end
		local modData = lookupModuleData("MonsterData", rawMonster)
		return (modData and modData.Name) and tostring(modData.Name) or rawMonster
	end

	function fns.updateEsps()
		if not fns.isInGame() then
			fns.clearAllEsps()
			return
		end
		fns.updateMonsterHitboxes()
		local floorObj = fns.getFloorFolder()
		fns.clearEspByTag("mach")
		if state.machineEspEnabled and floorObj and floorObj:FindFirstChild("Generators") then
			for idx, g in ipairs(floorObj.Generators:GetChildren()) do
				attachEsp("mach", tostring(idx) .. "_" .. g:GetDebugId(), g, "Machine", readGeneratorInfo(g), nil, cyan)
			end
		end
		fns.clearEspByTag("twst")
		if state.twistedEspEnabled and floorObj and floorObj:FindFirstChild("Monsters") then
			for idx, m in ipairs(floorObj.Monsters:GetChildren()) do
				local modData = lookupModuleData("MonsterData", m.Name)
				local labelName = (modData and modData.Name) and tostring(modData.Name) or m.Name
				local rarityStr = (modData and modData.Rarity) and tostring(modData.Rarity) or ""
				local iconStr = (modData and modData.Icon) and tostring(modData.Icon) or ""
				attachEsp("twst", tostring(idx) .. "_" .. m:GetDebugId(), m, labelName, rarityStr ~= "" and ("[" .. rarityStr .. "]") or "", iconStr, getRarityColor(rarityStr, Color3.fromRGB(255, 85, 110)))
			end
		end
		fns.clearEspByTag("item")
		if state.itemEspEnabled and floorObj and floorObj:FindFirstChild("Items") then
			for idx, it in ipairs(floorObj.Items:GetChildren()) do
				local modData = lookupModuleData("ItemModules", it.Name)
				local labelName = (modData and modData.Name) and tostring(modData.Name) or it.Name
				local rarityStr = (modData and modData.Rarity) and tostring(modData.Rarity) or ""
				local iconStr = (modData and modData.Icon) and tostring(modData.Icon) or ""
				local aboveStr = rarityStr ~= "" and ("[" .. rarityStr .. "]") or ""
				if string.lower(it.Name) == "researchcapsule" or string.lower(labelName) == "research capsule" then
					local capMonster = readResearchCapsuleMonster(it)
					if capMonster then
						aboveStr = aboveStr ~= "" and (aboveStr .. "  " .. capMonster) or capMonster
					end
				end
				attachEsp("item", tostring(idx) .. "_" .. it:GetDebugId(), it, labelName, aboveStr, iconStr, getRarityColor(rarityStr, Color3.fromRGB(120, 255, 150)))
			end
		end
	end

	ctx.actionMap["main_setspeed"] = function()
		state.setSpeedEnabled = not state.setSpeedEnabled
		if not state.setSpeedEnabled then
			fns.restoreWalkSpeed(lp.Character and lp.Character:FindFirstChildOfClass("Humanoid"))
		end
		if state.refreshes.setspeed then
			state.refreshes.setspeed()
		end
	end
	ctx.actionMap["main_travelboost"] = function()
		fns.setTravelBoost(not state.travelBoostEnabled)
		if state.refreshes.travelboost then
			state.refreshes.travelboost()
		end
	end
	ctx.actionMap["main_jumppower"] = function()
		state.jumpPowerEnabled = not state.jumpPowerEnabled
		fns.applyJumpPowerState(lp.Character and lp.Character:FindFirstChildOfClass("Humanoid"))
		if state.refreshes.jumppower then
			state.refreshes.jumppower()
		end
	end
	ctx.actionMap["main_no2022mat"] = function()
		fns.setNo2022Materials(not state.no2022MaterialsEnabled)
		if state.refreshes.no2022mat then
			state.refreshes.no2022mat()
		end
	end
	ctx.actionMap["main_fov"] = function()
		state.fovEnabled = not state.fovEnabled
		if workspace.CurrentCamera then
			workspace.CurrentCamera.FieldOfView = state.fovEnabled and state.fovVal or origFov
		end
		if state.refreshes.fov then
			state.refreshes.fov()
		end
	end
	ctx.actionMap["main_fullbright"] = function()
		state.fullbrightEnabled = not state.fullbrightEnabled
		fns.applyFullbright(state.fullbrightEnabled)
		if state.refreshes.fullbright then
			state.refreshes.fullbright()
		end
	end
	ctx.actionMap["main_autogte"] = function()
		state.autoGteEnabled = not state.autoGteEnabled
		state.autoGteTriggered = false
		if state.refreshes.autogte then
			state.refreshes.autogte()
		end
	end
	ctx.actionMap["main_tpmachine"] = fns.tpToNearestMachineAndPrompt
	ctx.actionMap["main_tpflooritem"] = function()
		if not state.pickedFloorItem or not state.pickedFloorItem.instance or not state.pickedFloorItem.instance.Parent then
			if state.uiHooks.rebuildFloorItemDropdown then
				state.uiHooks.rebuildFloorItemDropdown()
			end
		end
		fns.doTpToFloorItem(state.pickedFloorItem)
	end
	ctx.actionMap["esp_machines"] = function()
		state.machineEspEnabled = not state.machineEspEnabled
		fns.updateEsps()
		if state.refreshes.mach_esp then
			state.refreshes.mach_esp()
		end
	end
	ctx.actionMap["esp_twisteds"] = function()
		state.twistedEspEnabled = not state.twistedEspEnabled
		fns.updateEsps()
		if state.refreshes.twst_esp then
			state.refreshes.twst_esp()
		end
	end
	ctx.actionMap["esp_items"] = function()
		state.itemEspEnabled = not state.itemEspEnabled
		fns.updateEsps()
		if state.refreshes.item_esp then
			state.refreshes.item_esp()
		end
	end
	ctx.actionMap["main_monsterhitbox"] = function()
		fns.setMonsterHitboxEnabled(not state.monsterHitboxEnabled)
	end
end
