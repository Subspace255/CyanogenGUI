-- fun.lua
-- Character fun actions, NameTag changer, inventory slot overrider, info counters, pickable fake items, and in-game Glisten/Vee helpers

return function(ctx)
	local ReplicatedStorage = ctx.services.ReplicatedStorage
	local RunService = ctx.services.RunService
	local workspace = ctx.services.Workspace or game:GetService("Workspace")
	local lp = ctx.lp
	local state = ctx.state
	local fns = ctx.fns

	state.spawnedFakeItems = state.spawnedFakeItems or {}
	state.fakeItemPromptConns = state.fakeItemPromptConns or {}
	state.glistenDialogueText = state.glistenDialogueText or ""
	state.veePopupTexture = state.veePopupTexture or nil

	local FAKE_MARKER_NAME = "IsCyanFakeItem"
	local DEFAULT_VEE_TEXTURES = {
		"rbxassetid://136371163511611",
		"rbxassetid://119960326838607",
		"rbxassetid://115036728029758",
		"rbxassetid://138767367991230",
	}

	local function getTargetItemsFolder()
		local floorObj = fns.getFloorFolder and fns.getFloorFolder() or nil
		local itemsFolder = floorObj and floorObj:FindFirstChild("Items")
		return itemsFolder or workspace
	end

	local function isFakeItemInstance(inst)
		if not inst or not inst.Parent then
			return false
		end
		local marker = inst:FindFirstChild(FAKE_MARKER_NAME, true)
		return (marker and marker:IsA("BoolValue") and marker.Value == true)
			or inst:GetAttribute(FAKE_MARKER_NAME) == true
	end

	local function attachFakeMarker(inst)
		if not inst then
			return
		end
		inst:SetAttribute(FAKE_MARKER_NAME, true)
		local existing = inst:FindFirstChild(FAKE_MARKER_NAME)
		if existing and existing:IsA("BoolValue") then
			existing.Value = true
			return
		end
		local marker = Instance.new("BoolValue")
		marker.Name = FAKE_MARKER_NAME
		marker.Value = true
		marker.Parent = inst
	end

	local function getEventsFolder()
		return ReplicatedStorage:FindFirstChild("Events")
	end

	local function fireLocalEventConnections(remoteEvent, ...)
		if not remoteEvent or type(getconnections) ~= "function" then
			return false
		end
		local firedAny = false
		for _, conn in ipairs(getconnections(remoteEvent.OnClientEvent)) do
			if conn.Function then
				local ok = pcall(conn.Function, ...)
				if ok then
					firedAny = true
				end
			end
		end
		return firedAny
	end

	function fns.sendSingleGlistenDialogue(messageText)
		if not (fns.isInGame and fns.isInGame()) then
			return false
		end
		local eventsFolder = getEventsFolder()
		local dialogueEvent = eventsFolder and eventsFolder:FindFirstChild("MonsterDialogueEvent")
		local trimmed = string.match(tostring(messageText or ""), "^%s*(.-)%s*$")
		local textToShow = (trimmed and trimmed ~= "") and trimmed or "Hello? Anyone out there...?"
		return fireLocalEventConnections(dialogueEvent, "GlistenMonster", textToShow, 5)
	end

	local function collectExistingVeeTextures()
		local textures = {}
		local seen = {}
		local function addTexture(val)
			if typeof(val) == "string" and val ~= "" and not seen[val] then
				seen[val] = true
				table.insert(textures, val)
			end
		end

		local roots = {}
		local floorObj = fns.getFloorFolder and fns.getFloorFolder() or nil
		if floorObj then
			table.insert(roots, floorObj)
		end
		table.insert(roots, workspace)

		for _, rootObj in ipairs(roots) do
			for _, desc in ipairs(rootObj:GetDescendants()) do
				if desc.Name == "TargetAbilityConfig" then
					for _, child in ipairs(desc:GetChildren()) do
						addTexture(child:GetAttribute("Texture"))
						local texObj = child:FindFirstChild("Texture")
						if texObj and texObj:IsA("ValueBase") then
							addTexture(texObj.Value)
						end
						if child:IsA("Decal") or child:IsA("Texture") or child:IsA("ImageLabel") or child:IsA("ImageButton") then
							addTexture(child.Texture or child.Image)
						end
					end
				end
			end
		end

		if #textures == 0 then
			for _, tex in ipairs(DEFAULT_VEE_TEXTURES) do
				addTexture(tex)
			end
		end

		return textures
	end

	function fns.getVeePopupTextureOptions()
		return collectExistingVeeTextures()
	end

	function fns.fireLocalVeePopup(chosenTexture)
		if not (fns.isInGame and fns.isInGame()) then
			return false
		end
		local eventsFolder = getEventsFolder()
		local popupEvent = eventsFolder and eventsFolder:FindFirstChild("PopUpEvent")
		local textures = collectExistingVeeTextures()
		local tex = chosenTexture or state.veePopupTexture
		if not tex or tex == "" then
			tex = textures[math.random(1, #textures)]
		end
		if not tex or tex == "" then
			return false
		end
		return fireLocalEventConnections(popupEvent, tex)
	end

	function fns.getNameTagFrame(char)
		local targetChar = char or lp.Character
		local root = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
		local nameTag = root and root:FindFirstChild("NameTag")
		return nameTag and nameTag:FindFirstChild("Frame") or nil
	end

	local function captureNameTagOriginal(lbl)
		if not lbl or not (lbl:IsA("TextLabel") or lbl:IsA("TextBox")) then
			return
		end
		if state.origNameTagTexts[lbl] == nil then
			state.origNameTagTexts[lbl] = lbl.Text
		end
	end

	local function setNameTagLabelText(frame, childName, newText)
		if not frame then
			return false
		end
		local lbl = frame:FindFirstChild(childName, true)
		if lbl and (lbl:IsA("TextLabel") or lbl:IsA("TextBox")) then
			captureNameTagOriginal(lbl)
			pcall(function()
				lbl.Text = newText
			end)
			return true
		end
		return false
	end

	function fns.restoreNameTagLabel(frame, childName)
		if not frame then
			return
		end
		local lbl = frame:FindFirstChild(childName, true)
		if lbl and state.origNameTagTexts[lbl] ~= nil then
			pcall(function()
				lbl.Text = state.origNameTagTexts[lbl]
			end)
			state.origNameTagTexts[lbl] = nil
		end
	end

	function fns.applyNameTagOverrides(char)
		local frame = fns.getNameTagFrame(char)
		if not frame then
			return
		end
		if state.nameOverrideActive then
			if state.customNameText ~= "" then
				setNameTagLabelText(frame, "DisplayName", state.customNameText)
			end
			if state.customUsernameText ~= "" then
				local formattedUser = string.sub(state.customUsernameText, 1, 1) == "@" and state.customUsernameText or ("@" .. state.customUsernameText)
				setNameTagLabelText(frame, "UserName", formattedUser)
			end
		end
	end

	function fns.restoreNameTagOverrides(char)
		local frame = fns.getNameTagFrame(char)
		if frame then
			fns.restoreNameTagLabel(frame, "DisplayName")
			fns.restoreNameTagLabel(frame, "UserName")
		end
		for lbl, oldTxt in pairs(state.origNameTagTexts) do
			if lbl and lbl.Parent and (lbl:IsA("TextLabel") or lbl:IsA("TextBox")) then
				pcall(function()
					lbl.Text = oldTxt
				end)
			end
		end
		table.clear(state.origNameTagTexts)
	end

	local function getCharInventoryFolder()
		local char = lp.Character
		return char and char:FindFirstChild("Inventory") or nil
	end

	local function isSlotEmpty(slotObj)
		if not slotObj then
			return false
		end
		if slotObj:IsA("ValueBase") then
			local v = slotObj.Value
			if v == nil then
				return true
			end
			if typeof(v) == "string" then
				local cleaned = string.lower(string.match(v, "^%s*(.-)%s*$") or "")
				return cleaned == "" or cleaned == "none" or cleaned == "empty" or cleaned == "nil"
			end
			return false
		end
		return #slotObj:GetChildren() == 0
	end

	local function findAvailableInventorySlot()
		local invFolder = getCharInventoryFolder()
		if not invFolder then
			return state.pickedSlotName
		end

		local orderedSlots = {}
		local seen = {}
		for _, sName in ipairs(state.slotChoices or { "Slot1", "Slot2", "Slot3" }) do
			local child = invFolder:FindFirstChild(sName)
			if child and not seen[child] then
				seen[child] = true
				table.insert(orderedSlots, child)
			end
		end
		for _, child in ipairs(invFolder:GetChildren()) do
			if not seen[child] then
				seen[child] = true
				table.insert(orderedSlots, child)
			end
		end

		for _, slotChild in ipairs(orderedSlots) do
			if isSlotEmpty(slotChild) then
				return slotChild.Name
			end
		end

		return state.pickedSlotName
	end

	local function getSlotValueObj(slotName)
		local invFolder = getCharInventoryFolder()
		if not invFolder then
			return nil
		end
		local slotObj = invFolder:FindFirstChild(slotName or state.pickedSlotName)
		if slotObj and slotObj:IsA("ValueBase") then
			return slotObj
		end
		return nil
	end

	function fns.getSlotItemNameOptions()
		local names = {}
		local seen = {}
		local itemsRoot = ReplicatedStorage:FindFirstChild("Items")
		if itemsRoot then
			for _, d in ipairs(itemsRoot:GetDescendants()) do
				if (d:IsA("BasePart") or d:IsA("Model") or d:IsA("ModuleScript")) and string.lower(d.Name) ~= "module" then
					local clean = d.Name
					if not seen[string.lower(clean)] then
						seen[string.lower(clean)] = true
						table.insert(names, clean)
					end
				end
			end
		end
		table.sort(names, function(a, b)
			return string.lower(a) < string.lower(b)
		end)
		return names
	end

	function fns.applySlotOverride(slotName, itemName)
		if not fns.isInGame() then
			return false
		end
		local targetSlot = slotName or state.pickedSlotName
		local valObj = getSlotValueObj(targetSlot)
		if not valObj or not itemName or itemName == "" then
			return false
		end
		if state.slotOrigValues[targetSlot] == nil then
			state.slotOrigValues[targetSlot] = valObj.Value
		end
		pcall(function()
			valObj.Value = itemName
		end)
		return true
	end

	function fns.restoreSlotOverride(slotName)
		local targetSlot = slotName or state.pickedSlotName
		local savedVal = state.slotOrigValues[targetSlot]
		if savedVal == nil then
			return false
		end
		local valObj = getSlotValueObj(targetSlot)
		if valObj then
			pcall(function()
				valObj.Value = savedVal
			end)
		end
		state.slotOrigValues[targetSlot] = nil
		return true
	end

	function fns.restoreAllSlotOverrides()
		for slotName in pairs(state.slotOrigValues) do
			fns.restoreSlotOverride(slotName)
		end
	end

	function fns.applySpinState(char, active, speed)
		if not char then
			return
		end
		local root = char:FindFirstChild("HumanoidRootPart")
		if not root then
			return
		end
		local old = root:FindFirstChild("CyanSpin")
		if old then
			old:Destroy()
		end
		if active then
			local av = Instance.new("AngularVelocity")
			av.Name = "CyanSpin"
			av.Attachment0 = root:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", root)
			av.AngularVelocity = Vector3.new(0, speed or state.spinSpeedVal, 0)
			av.MaxTorque = math.huge
			av.Parent = root
		end
	end

	function fns.doTrip(char)
		if not char then
			return
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart")
		if hum then
			hum.Sit = false
			hum:ChangeState(Enum.HumanoidStateType.FallingDown)
		end
		if root then
			root.AssemblyLinearVelocity = (root.CFrame.LookVector * 14) + Vector3.new(0, -10, 0)
			root.AssemblyAngularVelocity = Vector3.new(8, 4, -8)
		end
	end

	function fns.doBackflip(char)
		if not char or state.backflipBusy then
			return
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart")
		if not root then
			return
		end
		state.backflipBusy = true
		if hum then
			hum.Sit = false
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
		local startCf = root.CFrame
		root.AssemblyLinearVelocity = (-startCf.LookVector * 18) + Vector3.new(0, 42, 0)

		task.spawn(function()
			local elapsed = 0
			local flipTime = 0.42
			while elapsed < flipTime and root and root.Parent do
				elapsed += RunService.RenderStepped:Wait()
				local alpha = math.clamp(elapsed / flipTime, 0, 1)
				local flatLook = Vector3.new(startCf.LookVector.X, 0, startCf.LookVector.Z)
				flatLook = flatLook.Magnitude < 1e-4 and Vector3.new(0, 0, -1) or flatLook.Unit
				root.CFrame = CFrame.new(root.Position) * CFrame.lookAt(Vector3.zero, flatLook) * CFrame.Angles(math.rad(360) * alpha, 0, 0)
			end
			if root and root.Parent then
				local flatLook = Vector3.new(startCf.LookVector.X, 0, startCf.LookVector.Z)
				if flatLook.Magnitude >= 1e-4 then
					root.CFrame = CFrame.lookAt(root.Position, root.Position + flatLook.Unit)
				end
			end
			state.backflipBusy = false
		end)
	end

	function fns.doKillSelf(char)
		if not char then
			return
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.Health = 0
		end
		char:BreakJoints()
	end

	function fns.setVotingState(active)
		if active then
			if state.origVoting == nil then
				state.origVoting = fns.readInfoValue("Voting")
			end
			fns.writeInfoValue("Voting", true)
		else
			fns.writeInfoValue("Voting", state.origVoting ~= nil and state.origVoting or false)
			state.origVoting = nil
		end
	end

	function fns.setNumberInfoState(name, active, targetVal, savedRefName)
		local rounded = math.floor((tonumber(targetVal) or 0) + 0.5)
		if active then
			if savedRefName == "finished" and state.origFinishedMachines == nil then
				state.origFinishedMachines = fns.readInfoValue(name)
			elseif savedRefName == "needed" and state.origNeededMachines == nil then
				state.origNeededMachines = fns.readInfoValue(name)
			end
			fns.writeInfoValue(name, rounded)
		else
			if savedRefName == "finished" and state.origFinishedMachines ~= nil then
				fns.writeInfoValue(name, state.origFinishedMachines)
				state.origFinishedMachines = nil
			elseif savedRefName == "needed" and state.origNeededMachines ~= nil then
				fns.writeInfoValue(name, state.origNeededMachines)
				state.origNeededMachines = nil
			end
		end
	end

	function fns.clearFakeItems()
		for _, conn in ipairs(state.fakeItemPromptConns) do
			if conn and conn.Connected then
				conn:Disconnect()
			end
		end
		table.clear(state.fakeItemPromptConns)

		for _, inst in ipairs(state.spawnedFakeItems) do
			if inst and inst.Parent then
				inst:Destroy()
			end
		end
		table.clear(state.spawnedFakeItems)

		local itemsFolder = getTargetItemsFolder()
		if itemsFolder then
			for _, child in ipairs(itemsFolder:GetChildren()) do
				if isFakeItemInstance(child) then
					child:Destroy()
				end
			end
		end
	end

	function fns.getItemTemplates()
		local out = {}
		local itemsRoot = ReplicatedStorage:FindFirstChild("Items")
		if not itemsRoot then
			return out
		end
		for _, child in ipairs(itemsRoot:GetChildren()) do
			if (child:IsA("BasePart") or child:IsA("Model")) and string.lower(child.Name) ~= "module" then
				if child:IsA("BasePart") or child:FindFirstChildWhichIsA("BasePart", true) then
					table.insert(out, { name = child.Name, source = child })
				end
			elseif child:IsA("Folder") then
				for _, sub in ipairs(child:GetChildren()) do
					if (sub:IsA("BasePart") or sub:IsA("Model")) and string.lower(sub.Name) ~= "module" then
						table.insert(out, { name = sub.Name, source = sub })
					end
				end
			end
		end
		table.sort(out, function(a, b)
			return string.lower(a.name) < string.lower(b.name)
		end)
		return out
	end

	local function weldModelParts(container, anchorPart)
		if not container or not anchorPart then
			return
		end
		for _, d in ipairs(container:GetDescendants()) do
			if d:IsA("BasePart") and d ~= anchorPart then
				local w = Instance.new("WeldConstraint")
				w.Name = "CyanWeld"
				w.Part0 = anchorPart
				w.Part1 = d
				w.Parent = anchorPart
			end
		end
	end

	local function findMainItemPart(container)
		if not container then
			return nil
		end
		if container:IsA("BasePart") then
			return container
		end
		if container:IsA("Model") and container.PrimaryPart then
			return container.PrimaryPart
		end
		for _, d in ipairs(container:GetDescendants()) do
			if d:IsA("BasePart") and string.lower(d.Name) ~= "prompt" then
				return d
			end
		end
		return container:FindFirstChildWhichIsA("BasePart", true)
	end

	local function resolveOrCreatePromptPart(clone, mainPart, spawnCf)
		local foundPromptInst = clone:FindFirstChild("Prompt", true)
		if foundPromptInst then
			if foundPromptInst:IsA("BasePart") or foundPromptInst:IsA("Attachment") then
				return foundPromptInst
			end
			local innerPart = foundPromptInst:FindFirstChildWhichIsA("BasePart", true)
			if innerPart then
				return innerPart
			end
		end

		if clone:IsA("BasePart") then
			return clone
		end

		local anchor = mainPart or (clone:IsA("Model") and clone:FindFirstChildWhichIsA("BasePart", true))
		local promptPart = Instance.new("Part")
		promptPart.Name = "Prompt"
		promptPart.Size = Vector3.new(1, 1, 1)
		promptPart.Transparency = 1
		promptPart.CanCollide = false
		promptPart.Anchored = false
		promptPart.Massless = true
		promptPart.CFrame = anchor and anchor.CFrame or spawnCf
		promptPart.Parent = clone

		if anchor then
			local w = Instance.new("WeldConstraint")
			w.Name = "CyanPromptWeld"
			w.Part0 = anchor
			w.Part1 = promptPart
			w.Parent = promptPart
		end
		return promptPart
	end

	local function attachPickupPrompt(clone, opt, mainPart, spawnCf)
		local promptAdornee = resolveOrCreatePromptPart(clone, mainPart, spawnCf)
		if not promptAdornee then
			return
		end

		local prompt = promptAdornee:FindFirstChildWhichIsA("ProximityPrompt", true) or clone:FindFirstChildWhichIsA("ProximityPrompt", true)
		if not prompt then
			prompt = Instance.new("ProximityPrompt")
			prompt.Name = "CyanFakePickupPrompt"
			prompt.Parent = promptAdornee
		end

		prompt.ActionText = "Pick Up"
		prompt.ObjectText = opt.name
		prompt.HoldDuration = 0
		prompt.MaxActivationDistance = 12
		prompt.RequiresLineOfSight = false
		prompt.Enabled = true

		local conn = prompt.Triggered:Connect(function(plr)
			if plr ~= lp then
				return
			end
			local targetSlot = findAvailableInventorySlot()
			fns.applySlotOverride(targetSlot, opt.name)
			for i = #state.spawnedFakeItems, 1, -1 do
				if state.spawnedFakeItems[i] == clone then
					table.remove(state.spawnedFakeItems, i)
					break
				end
			end
			if clone and clone.Parent then
				clone:Destroy()
			end
		end)
		table.insert(state.fakeItemPromptConns, conn)
	end

	function fns.spawnFakeItem(itemOpt)
		local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		if not root then
			return nil
		end
		local opt = itemOpt or state.pickedFakeItem
		if not opt or not opt.source then
			return nil
		end
		local ok, clone = pcall(function()
			return opt.source:Clone()
		end)
		if not ok or not clone then
			return nil
		end

		local targetParent = getTargetItemsFolder()
		clone.Name = opt.name
		attachFakeMarker(clone)

		local spawnCf = root.CFrame * CFrame.new(0, 1.5, -4)
		local mainPart = findMainItemPart(clone)
		for _, d in ipairs(clone:GetDescendants()) do
			if d:IsA("BaseScript") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.Anchored = false
				d.CanCollide = true
			end
		end
		if clone:IsA("BasePart") then
			clone.CanCollide = true
			clone.Anchored = false
			clone.CFrame = spawnCf
			clone.Parent = targetParent
		elseif clone:IsA("Model") then
			if mainPart then
				mainPart.CanCollide = true
				if not clone.PrimaryPart then
					clone.PrimaryPart = mainPart
				end
			end
			clone.Parent = targetParent
			clone:PivotTo(spawnCf)
			weldModelParts(clone, mainPart)
		else
			clone.Parent = targetParent
			weldModelParts(clone, mainPart)
		end

		attachPickupPrompt(clone, opt, mainPart, spawnCf)
		table.insert(state.spawnedFakeItems, clone)
		return clone
	end

	ctx.actionMap["fun_spin"] = function()
		state.spinEnabled = not state.spinEnabled
		fns.applySpinState(lp.Character, state.spinEnabled, state.spinSpeedVal)
		if state.refreshes.spin then
			state.refreshes.spin()
		end
	end
	ctx.actionMap["fun_trip"] = function()
		fns.doTrip(lp.Character)
	end
	ctx.actionMap["fun_backflip"] = function()
		fns.doBackflip(lp.Character)
	end
	ctx.actionMap["fun_killself"] = function()
		fns.doKillSelf(lp.Character)
	end
	ctx.actionMap["fun_namechanger"] = function()
		state.nameOverrideActive = not state.nameOverrideActive
		if state.nameOverrideActive then
			fns.applyNameTagOverrides(lp.Character)
		else
			local frame = fns.getNameTagFrame(lp.Character)
			if frame then
				fns.restoreNameTagLabel(frame, "DisplayName")
				fns.restoreNameTagLabel(frame, "UserName")
			end
		end
		if state.refreshes.name_changer then
			state.refreshes.name_changer()
		end
	end
	ctx.actionMap["fun_overrideslot"] = function()
		if not fns.isInGame() then
			return
		end
		if not state.pickedSlotItem and state.uiHooks.refreshSlotItemDropdown then
			state.uiHooks.refreshSlotItemDropdown()
		end
		if state.pickedSlotItem then
			fns.applySlotOverride(state.pickedSlotName, state.pickedSlotItem)
		end
	end
	ctx.actionMap["fun_restoreslot"] = function()
		if not fns.isInGame() then
			return
		end
		fns.restoreSlotOverride(state.pickedSlotName)
	end
	ctx.actionMap["fun_voting"] = function()
		state.votingEnabled = not state.votingEnabled
		fns.setVotingState(state.votingEnabled)
		if state.refreshes.voting then
			state.refreshes.voting()
		end
	end
	ctx.actionMap["fun_finished"] = function()
		state.finishedMachinesEnabled = not state.finishedMachinesEnabled
		fns.setNumberInfoState("GeneratorsCompleted", state.finishedMachinesEnabled, state.finishedMachinesVal, "finished")
		if state.refreshes.finished then
			state.refreshes.finished()
		end
	end
	ctx.actionMap["fun_needed"] = function()
		state.neededMachinesEnabled = not state.neededMachinesEnabled
		fns.setNumberInfoState("RequiredGenerators", state.neededMachinesEnabled, state.neededMachinesVal, "needed")
		if state.refreshes.needed then
			state.refreshes.needed()
		end
	end
	ctx.actionMap["fun_fakeitem"] = function()
		if #state.fakeItemOpts == 0 and state.uiHooks.refreshItemDropdown then
			state.uiHooks.refreshItemDropdown()
		end
		fns.spawnFakeItem(state.pickedFakeItem)
	end
	ctx.actionMap["fun_clearfakeitems"] = fns.clearFakeItems
	ctx.actionMap["fun_glistendialogue"] = function()
		fns.sendSingleGlistenDialogue(state.glistenDialogueText)
	end
	ctx.actionMap["fun_veepopup"] = function()
		fns.fireLocalVeePopup(state.veePopupTexture)
	end
end
