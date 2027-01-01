-- modules/skins.lua
-- Skin presets, Twisted animation packs, Vintage fake skin loader, Head texture swapper, Name Changer, Fake Vote, and Overhead PrimaryPart test

return function(ctx)
	local ReplicatedStorage = ctx.services.ReplicatedStorage
	local RunService = ctx.services.RunService
	local TweenService = ctx.services.TweenService
	local lp = ctx.lp
	local state = ctx.state
	local fns = ctx.fns
	local cyan = ctx.theme.cyan
	local boxDark = ctx.theme.boxDark
	local textLight = ctx.theme.textLight
	local tFast = ctx.theme.tFast

	state.customNameText = state.customNameText or ""
	state.customUsernameText = state.customUsernameText or ""
	state.nameOverrideActive = state.nameOverrideActive or false
	state.titleOpts = state.titleOpts or {}
	state.pickedTitle = state.pickedTitle or nil
	state.titleDropOpen = state.titleDropOpen or false
	state.forcedTitleEntry = state.forcedTitleEntry or nil

	-- Fake Vote state
	state.voteChoices = {
		"Dessa",
		"Dioda",
		"Sprout",
		"Vee",
		"Pebble",
		"Bobette",
		"Gourdy",
		"Astro",
		"Bassie",
		"Shelly",
	}
	state.pickedVoteChar = state.pickedVoteChar or state.voteChoices[1]
	state.voteDropOpen = state.voteDropOpen or false
	state.fakeVoteCounts = state.fakeVoteCounts or {}

	-- Overhead PrimaryPart test state
	state.overheadPrimaryEnabled = state.overheadPrimaryEnabled or false
	state.overheadPart = state.overheadPart or nil
	state.origPrimaryPart = state.origPrimaryPart or nil
	state.overheadConn = state.overheadConn or nil

	local function findVoteRemote()
		for _, inst in ipairs(ReplicatedStorage:GetDescendants()) do
			if inst:IsA("RemoteFunction") then
				local low = string.lower(inst.Name)
				if string.find(low, "vote", 1, true) then
					return inst
				end
			end
		end
		return nil
	end

	local function bumpVisualVoteUi(characterName)
		state.fakeVoteCounts[characterName] = (state.fakeVoteCounts[characterName] or 0) + 1
		local pg = lp:FindFirstChildOfClass("PlayerGui")
		if not pg then
			return
		end
		for _, guiObj in ipairs(pg:GetDescendants()) do
			if guiObj:IsA("TextLabel") or guiObj:IsA("TextButton") then
				local txt = guiObj.Text or ""
				if string.find(string.lower(txt), string.lower(characterName), 1, true) then
					local numStr = string.match(txt, "(%d+)%s*$")
					if numStr then
						local nextNum = (tonumber(numStr) or 0) + 1
						guiObj.Text = string.gsub(txt, "(%d+)%s*$", tostring(nextNum), 1)
					end
				end
			end
		end
	end

	function fns.triggerFakeVote(characterName)
		local target = characterName or state.pickedVoteChar
		if type(target) ~= "string" or target == "" then
			return false
		end
		state.pickedVoteChar = target

		local voteEvent = findVoteRemote()
		if voteEvent and voteEvent:IsA("RemoteFunction") then
			local function vote(character)
				local success, err = pcall(function()
					voteEvent:InvokeServer(character)
				end)
				if not success then
					warn("Vote failed:", err)
				end
				return success
			end
			vote(target)
		end

		bumpVisualVoteUi(target)
		return true
	end

	-- 10-stud invisible PrimaryPart test helpers
	local function destroyOverheadPart()
		if state.overheadConn then
			state.overheadConn:Disconnect()
			state.overheadConn = nil
		end
		if state.overheadPart and state.overheadPart.Parent then
			state.overheadPart:Destroy()
		end
		state.overheadPart = nil
	end

	function fns.setOverheadPrimaryPart(enabled, char)
		char = char or lp.Character
		state.overheadPrimaryEnabled = enabled == true

		if not state.overheadPrimaryEnabled then
			if char and state.origPrimaryPart and state.origPrimaryPart.Parent then
				pcall(function()
					char.PrimaryPart = state.origPrimaryPart
				end)
			end
			state.origPrimaryPart = nil
			destroyOverheadPart()
			return
		end

		if not char then
			return
		end
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if not hrp or not hrp:IsA("BasePart") then
			return
		end

		if not state.origPrimaryPart and char.PrimaryPart and char.PrimaryPart ~= state.overheadPart then
			state.origPrimaryPart = char.PrimaryPart
		end

		destroyOverheadPart()

		local part = Instance.new("Part")
		part.Name = "CyanogenOverheadPrimary"
		part.Size = Vector3.new(2, 2, 2)
		part.Transparency = 1
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.Massless = true
		part.Anchored = false
		part.CFrame = hrp.CFrame * CFrame.new(0, 10, 0)
		part.Parent = char

		local weld = Instance.new("WeldConstraint")
		weld.Part0 = hrp
		weld.Part1 = part
		weld.Parent = part

		state.overheadPart = part
		pcall(function()
			char.PrimaryPart = part
		end)

		state.overheadConn = RunService.Heartbeat:Connect(function()
			if state.destroyed or not state.overheadPrimaryEnabled then
				return
			end
			local curChar = lp.Character
			local curHrp = curChar and curChar:FindFirstChild("HumanoidRootPart")
			if curChar and curHrp and state.overheadPart and state.overheadPart.Parent then
				if curChar.PrimaryPart ~= state.overheadPart then
					pcall(function()
						curChar.PrimaryPart = state.overheadPart
					end)
				end
			end
		end)
	end

	lp.CharacterAdded:Connect(function(newChar)
		if state.overheadPrimaryEnabled then
			task.defer(function()
				if not state.destroyed and state.overheadPrimaryEnabled then
					fns.setOverheadPrimaryPart(true, newChar)
				end
			end)
		end
	end)

	local skins = {
		{
			name = "Lucky Block Boxten",
			module = "Boxten",
			on = {
				NormalTexture = "rbxassetid://77123061480140",
				BlinkTexture = "rbxassetid://112127428117113",
				HurtTexture = "rbxassetid://103365476467863",
				anims = {},
			},
			off = {},
		},
		{
			name = "Skin 2",
			module = "Skin2Module",
			on = {
				NormalTexture = "rbxassetid://144076760",
				anims = {
					Walk = "rbxassetid://10921387807",
					Run = "rbxassetid://10921387807",
					Idle = "rbxassetid://913404223",
				},
			},
			off = {},
		},
	}

	local twistedAnimPacks = {
		{ name = "Twisted Astro", module = "", on = { anims = { Attack = "rbxassetid://99236635864072", Idle = "rbxassetid://73270244949564", LostInterest = "rbxassetid://90684895252170", Run = "rbxassetid://86706524253159", Walk = "rbxassetid://124340398861243" } }, off = {} },
		{ name = "Twisted Blot", module = "", on = { anims = { Attack = "rbxassetid://86596451974030", Idle = "rbxassetid://111341564828974", LostInterest = "rbxassetid://113443913568233", Run = "rbxassetid://102718775893345", Walk = "rbxassetid://136494123759902" } }, off = {} },
		{ name = "Twisted Bobette", module = "", on = { anims = { Attack = "rbxassetid://110457418675287", Idle = "rbxassetid://92649757944698", LostInterest = "rbxassetid://139014858392831", Run = "rbxassetid://124902427828033", Walk = "rbxassetid://112758791648621" } }, off = {} },
		{ name = "Twisted Boxten", module = "", on = { anims = { Attack = "rbxassetid://95375900370480", Idle = "rbxassetid://112873555468785", LostInterest = "rbxassetid://89715408307054", Run = "rbxassetid://76555864904864", Walk = "rbxassetid://85920017605876" } }, off = {} },
		{ name = "Twisted Brightney", module = "", on = { anims = { Attack = "rbxassetid://100633962836877", Idle = "rbxassetid://116170928283344", LostInterest = "rbxassetid://136454867646714", Run = "rbxassetid://86246359459049", Walk = "rbxassetid://89370863229185" } }, off = {} },
		{ name = "Twisted Brusha", module = "", on = { anims = { Attack = "rbxassetid://136331754033175", Idle = "rbxassetid://122123246629207", LostInterest = "rbxassetid://138555477963908", Run = "rbxassetid://95016300494521", Walk = "rbxassetid://99268483331258" } }, off = {} },
		{ name = "Twisted Coal", module = "", on = { anims = { Attack = "rbxassetid://90067465470355", Idle = "rbxassetid://101231527013004", LostInterest = "rbxassetid://130429201619542", Run = "rbxassetid://88133391461421", Walk = "rbxassetid://132967583757528" } }, off = {} },
		{ name = "Twisted Connie", module = "", on = { anims = { Attack = "rbxassetid://123465626752220", Idle = "rbxassetid://140696695675999", LostInterest = "rbxassetid://88637009290048", Run = "rbxassetid://81505996760447", Walk = "rbxassetid://73609609622544" } }, off = {} },
		{ name = "Twisted Cosmo", module = "", on = { anims = { Attack = "rbxassetid://131601332654193", Idle = "rbxassetid://71318591294356", LostInterest = "rbxassetid://75955446097347", Run = "rbxassetid://107284633129144", Walk = "rbxassetid://95353122605055" } }, off = {} },
		{ name = "Twisted Dandy", module = "", on = { anims = { Attack = "rbxassetid://120683801124381", Idle = "rbxassetid://84347286634113", LostInterest = "rbxassetid://111289321081611", Run = "rbxassetid://72530417895259", Walk = "rbxassetid://85916188716341" } }, off = {} },
		{ name = "Twisted Dessa", module = "", on = { anims = { Attack = "rbxassetid://79695349867428", Idle = "rbxassetid://83660329023674", LostInterest = "rbxassetid://72846536743985", Run = "rbxassetid://87192506606646", Walk = "rbxassetid://133667268008958" } }, off = {} },
		{ name = "Twisted Dioda", module = "", on = { anims = { Attack = "rbxassetid://97330448735824", Idle = "rbxassetid://85335222629006", LostInterest = "rbxassetid://91792581029392", Run = "rbxassetid://102470515421994", Walk = "rbxassetid://71803583216370" } }, off = {} },
		{ name = "Twisted Dyle", module = "", on = { anims = { Attack = "rbxassetid://77216203934263", Idle = "rbxassetid://139886336881690", LostInterest = "rbxassetid://112193361748129", Run = "rbxassetid://103691735003760", Walk = "rbxassetid://117483289959872" } }, off = {} },
		{ name = "Twisted Finn", module = "", on = { anims = { Attack = "rbxassetid://131753033150717", Idle = "rbxassetid://99343300734486", LostInterest = "rbxassetid://89634188067916", Run = "rbxassetid://99984974593681", Walk = "rbxassetid://87654208794570" } }, off = {} },
		{ name = "Twisted Flutter", module = "", on = { anims = { Attack = "rbxassetid://86392922458989", Idle = "rbxassetid://112024138939540", LostInterest = "rbxassetid://83233493108615", Run = "rbxassetid://84147397883351", Walk = "rbxassetid://107773423382516" } }, off = {} },
		{ name = "Twisted Gigi", module = "", on = { anims = { Attack = "rbxassetid://106872927462435", Idle = "rbxassetid://89379060070412", LostInterest = "rbxassetid://94052243014703", Run = "rbxassetid://94852327969050", Walk = "rbxassetid://86154965787827" } }, off = {} },
		{ name = "Twisted Ginger", module = "", on = { anims = { Attack = "rbxassetid://137520427453859", Idle = "rbxassetid://82455189191938", LostInterest = "rbxassetid://131331420784709", Run = "rbxassetid://75137556095690", Walk = "rbxassetid://87274628660556" } }, off = {} },
		{ name = "Twisted Glisten", module = "", on = { anims = { Attack = "rbxassetid://109837193619675", Idle = "rbxassetid://139032602395740", LostInterest = "rbxassetid://73762238611008", Run = "rbxassetid://121947942763776", Walk = "rbxassetid://99163528213976" } }, off = {} },
		{ name = "Twisted Goob", module = "", on = { anims = { Attack = "rbxassetid://94889513327752", Idle = "rbxassetid://96656148743605", LostInterest = "rbxassetid://72957690481481", Run = "rbxassetid://89452606547339", Walk = "rbxassetid://73924035862251" } }, off = {} },
		{ name = "Twisted Looey", module = "", on = { anims = { Attack = "rbxassetid://110454030222904", Idle = "rbxassetid://112606771950932", LostInterest = "rbxassetid://101633908025346", Run = "rbxassetid://131136472849981", Walk = "rbxassetid://100370803921306" } }, off = {} },
		{ name = "Twisted Poppy", module = "", on = { anims = { Attack = "rbxassetid://110724973964417", Idle = "rbxassetid://130847164676280", LostInterest = "rbxassetid://130607697705549", Run = "rbxassetid://80073059237786", Walk = "rbxassetid://105925404854422" } }, off = {} },
		{ name = "Twisted Razzle N Dazzle", module = "", on = { anims = { Attack = "rbxassetid://115004983183813", Idle = "rbxassetid://130925049770009", LostInterest = "rbxassetid://113443913568233", Run = "rbxassetid://105388242822572", Walk = "rbxassetid://134459370783019" } }, off = {} },
		{ name = "Twisted Rudie", module = "", on = { anims = { Attack = "rbxassetid://100664979016648", Idle = "rbxassetid://122501058377674", LostInterest = "rbxassetid://102004443378644", Run = "rbxassetid://137822127469681", Walk = "rbxassetid://94861044577621" } }, off = {} },
		{ name = "Twisted Scraps", module = "", on = { anims = { Attack = "rbxassetid://104485969907637", Idle = "rbxassetid://139174267105577", LostInterest = "rbxassetid://118414700001108", Run = "rbxassetid://88088648590918", Walk = "rbxassetid://111821488545412" } }, off = {} },
		{ name = "Twisted Shelly", module = "", on = { anims = { Attack = "rbxassetid://92687837450305", Idle = "rbxassetid://121673945983918", LostInterest = "rbxassetid://130546312668959", Run = "rbxassetid://125313721011936", Walk = "rbxassetid://88563553283443" } }, off = {} },
		{ name = "Twisted Shrimpo", module = "", on = { anims = { Attack = "rbxassetid://85919717023303", Idle = "rbxassetid://116481247301256", LostInterest = "rbxassetid://101562397422358", Run = "rbxassetid://99355157689749", Walk = "rbxassetid://111132998582131" } }, off = {} },
		{ name = "Twisted Sprout", module = "", on = { anims = { Attack = "rbxassetid://128710825378720", Idle = "rbxassetid://120388640080430", LostInterest = "rbxassetid://100966930839128", Run = "rbxassetid://126212244949811", Walk = "rbxassetid://127806534408120" } }, off = {} },
		{ name = "Twisted Squirm", module = "", on = { anims = { Attack = "rbxassetid://86590696616235", Idle = "rbxassetid://114383959496929", LostInterest = "rbxassetid://84512728604558", Run = "rbxassetid://133878846749474", Walk = "rbxassetid://119271165450398" } }, off = {} },
		{ name = "Twisted Teagan", module = "", on = { anims = { Attack = "rbxassetid://138990728557079", Idle = "rbxassetid://123449196305388", LostInterest = "rbxassetid://135123155720084", Run = "rbxassetid://81307173524862", Walk = "rbxassetid://125197415920586" } }, off = {} },
		{ name = "Twisted Tisha", module = "", on = { anims = { Attack = "rbxassetid://120156200738056", Idle = "rbxassetid://73852763320187", LostInterest = "rbxassetid://138223746048751", Run = "rbxassetid://77777629677290", Walk = "rbxassetid://71239402554532" } }, off = {} },
		{ name = "Twisted Toodles", module = "", on = { anims = { Attack = "rbxassetid://126192309051074", Idle = "rbxassetid://114626600596441", LostInterest = "rbxassetid://98808060374554", Run = "rbxassetid://106522945418088", Walk = "rbxassetid://95061902377153" } }, off = {} },
		{ name = "Twisted Vee", module = "", on = { anims = { Attack = "rbxassetid://122320701385700", Idle = "rbxassetid://121275292923999", LostInterest = "rbxassetid://123014360614322", Run = "rbxassetid://73725947198210", Walk = "rbxassetid://140422342173966" } }, off = {} },
		{ name = "Twisted Waxwell (Aggro)", module = "", on = { anims = { Idle = "rbxassetid://105028326611083", LostInterest = "rbxassetid://129459822159720", Run = "rbxassetid://126885482494103", Walk = "rbxassetid://121015259020386" } }, off = {} },
		{ name = "Twisted Waxwell (Scared)", module = "", on = { anims = { Idle = "rbxassetid://99122691822097", LostInterest = "rbxassetid://80629302857570", Run = "rbxassetid://85163833126414", Walk = "rbxassetid://92113036864516" } }, off = {} },
		{ name = "Twisted Yatta", module = "", on = { anims = { Attack = "rbxassetid://97409614067549", Idle = "rbxassetid://118127032092109", LostInterest = "rbxassetid://136414501780962", Run = "rbxassetid://104220653814120", Walk = "rbxassetid://130346494434784" } }, off = {} },
	}

	state.skins = skins
	state.twistedAnimPacks = twistedAnimPacks
	state.pickedTwistedPack = twistedAnimPacks[1]

	local allSkinEntries = {}
	for _, s in ipairs(skins) do
		table.insert(allSkinEntries, s)
	end
	for _, tpPack in ipairs(twistedAnimPacks) do
		table.insert(allSkinEntries, tpPack)
	end
	state.allSkinEntries = allSkinEntries

	-- Name Changer helpers
	local function getNameTagFrame(char)
		if not char then
			return nil
		end
		local head = char:FindFirstChild("Head")
		local candidates = {}
		if head then
			table.insert(candidates, head)
		end
		table.insert(candidates, char)

		for _, root in ipairs(candidates) do
			for _, desc in ipairs(root:GetDescendants()) do
				if desc:IsA("BillboardGui") or desc:IsA("SurfaceGui") then
					if desc:FindFirstChild("DisplayName", true) or desc:FindFirstChild("UserName", true) or desc:FindFirstChild("Title", true) then
						return desc
					end
				end
			end
		end
		return nil
	end

	local function restoreNameTagLabel(frame, labelName)
		if not frame then
			return
		end
		for _, desc in ipairs(frame:GetDescendants()) do
			if desc:IsA("TextLabel") and desc.Name == labelName then
				if state.origNameTagTexts and state.origNameTagTexts[desc] ~= nil then
					desc.Text = state.origNameTagTexts[desc]
				end
			end
		end
	end

	function fns.applyNameTagOverrides(char)
		char = char or lp.Character
		if not char or not state.nameOverrideActive then
			return
		end
		local frame = getNameTagFrame(char)
		if not frame then
			return
		end
		state.origNameTagTexts = state.origNameTagTexts or {}

		local dispTarget = (type(state.customNameText) == "string" and state.customNameText ~= "") and state.customNameText or nil
		local userTarget = nil
		if type(state.customUsernameText) == "string" and state.customUsernameText ~= "" then
			userTarget = string.sub(state.customUsernameText, 1, 1) == "@" and state.customUsernameText or ("@" .. state.customUsernameText)
		end

		for _, desc in ipairs(frame:GetDescendants()) do
			if desc:IsA("TextLabel") then
				if desc.Name == "DisplayName" and dispTarget then
					if state.origNameTagTexts[desc] == nil then
						state.origNameTagTexts[desc] = desc.Text
					end
					desc.Text = dispTarget
				elseif desc.Name == "UserName" and userTarget then
					if state.origNameTagTexts[desc] == nil then
						state.origNameTagTexts[desc] = desc.Text
					end
					desc.Text = userTarget
				end
			end
		end
	end

	function fns.restoreNameTagOverrides(char)
		char = char or lp.Character
		local frame = getNameTagFrame(char)
		if frame then
			restoreNameTagLabel(frame, "DisplayName")
			restoreNameTagLabel(frame, "UserName")
		end
		if state.origNameTagTexts then
			for lbl, origText in pairs(state.origNameTagTexts) do
				if lbl and lbl.Parent and lbl:IsA("TextLabel") and lbl.Name ~= "Title" then
					lbl.Text = origText
				end
			end
		end
	end

	-- Fake Title Changer helpers (reads ReplicatedStorage.SharedData.Titles)
	local function normalizeAssetId(val)
		if type(val) == "number" and val > 0 then
			return "rbxassetid://" .. tostring(math.floor(val))
		end
		if type(val) ~= "string" then
			return nil
		end
		local trimmed = string.match(val, "^%s*(.-)%s*$")
		if not trimmed or trimmed == "" or trimmed == "0" or trimmed == "rbxassetid://0" or trimmed == "rbxthumb://0" then
			return nil
		end
		if string.match(trimmed, "^%d+$") then
			return "rbxassetid://" .. trimmed
		end
		return trimmed
	end

	local function findTitleObjects(char)
		local results = {}
		local frame = getNameTagFrame(char)
		if frame then
			for _, desc in ipairs(frame:GetDescendants()) do
				if desc.Name == "Title" and (desc:IsA("TextLabel") or desc:IsA("Frame") or desc:IsA("GuiObject")) then
					table.insert(results, desc)
				end
			end
		end
		if #results == 0 and char then
			for _, desc in ipairs(char:GetDescendants()) do
				if desc.Name == "Title" and (desc:IsA("TextLabel") or desc:IsA("Frame") or desc:IsA("GuiObject")) then
					table.insert(results, desc)
				end
			end
		end
		return results
	end

	local function applyGradientPresetToTitle(titleObj, presetName)
		if not titleObj or type(presetName) ~= "string" or presetName == "" then
			return
		end

		local matchedDirect = nil
		for _, ch in ipairs(titleObj:GetChildren()) do
			if ch:IsA("UIGradient") and string.lower(ch.Name) == string.lower(presetName) then
				matchedDirect = ch
				break
			end
		end

		if matchedDirect then
			for _, ch in ipairs(titleObj:GetChildren()) do
				if ch:IsA("UIGradient") then
					ch.Enabled = (ch == matchedDirect)
				end
			end
			local shineObj = titleObj:FindFirstChild("Shine")
			if shineObj then
				local shineGrad = shineObj:FindFirstChildOfClass("UIGradient")
				if shineGrad then
					shineGrad.Color = matchedDirect.Color
					shineGrad.Enabled = matchedDirect.Enabled
				end
			end
			return
		end

		local curGrad = titleObj:FindFirstChildOfClass("UIGradient")
		if not curGrad then
			curGrad = Instance.new("UIGradient")
			curGrad.Name = presetName
			curGrad.Parent = titleObj
		end
		curGrad.Enabled = true

		local lower = string.lower(presetName)
		if lower == "bronze" then
			curGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(185, 118, 72)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(228, 166, 118)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(132, 78, 42)),
			})
		elseif lower == "silver" then
			curGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(175, 185, 198)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(242, 246, 252)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(132, 142, 156)),
			})
		elseif lower == "gold" then
			curGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(218, 165, 32)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 232, 125)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(184, 134, 11)),
			})
		elseif lower == "iridescent" or lower == "iridescent2" then
			curGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(140, 255, 245)),
				ColorSequenceKeypoint.new(0.35, Color3.fromRGB(195, 155, 255)),
				ColorSequenceKeypoint.new(0.7, Color3.fromRGB(255, 165, 225)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(145, 255, 210)),
			})
		elseif lower == "rainbow" then
			curGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 85, 85)),
				ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 210, 85)),
				ColorSequenceKeypoint.new(0.4, Color3.fromRGB(105, 255, 125)),
				ColorSequenceKeypoint.new(0.6, Color3.fromRGB(85, 215, 255)),
				ColorSequenceKeypoint.new(0.8, Color3.fromRGB(165, 115, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 105, 200)),
			})
		elseif lower == "onyx" then
			curGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(70, 75, 88)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(145, 155, 175)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(35, 38, 46)),
			})
		elseif lower == "normal" then
			curGrad.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
		end
	end

	function fns.getTitleOptions()
		local results = {}
		local sharedData = ReplicatedStorage:FindFirstChild("SharedData")
		local titlesMod = sharedData and sharedData:FindFirstChild("Titles")
		if not titlesMod or not titlesMod:IsA("ModuleScript") then
			return results
		end

		local ok, data = pcall(require, titlesMod)
		if not ok or type(data) ~= "table" then
			return results
		end

		for key, entry in pairs(data) do
			if type(entry) == "table" then
				local label = (type(entry.DisplayName) == "string" and entry.DisplayName ~= "") and entry.DisplayName or tostring(key)
				local gradName = entry.TextGradient or entry.UIGradient or "Normal"
				local rawImg = entry.Icon or entry.Image or entry.ImageId or entry.AssetId or entry.Texture or entry.IconId
				local imgId = normalizeAssetId(rawImg)
				table.insert(results, {
					id = tostring(key),
					name = label,
					gradient = tostring(gradName),
					image = imgId,
				})
			end
		end

		table.sort(results, function(a, b)
			return string.lower(a.name) < string.lower(b.name)
		end)
		return results
	end

	local function writeTitleToObject(titleObj, chosen)
		if not titleObj or not titleObj.Parent or not chosen then
			return
		end
		if titleObj:IsA("TextLabel") then
			titleObj.Text = chosen.name
		else
			local innerLbl = titleObj:FindFirstChildWhichIsA("TextLabel", true)
			if innerLbl then
				innerLbl.Text = chosen.name
			end
		end

		local shineObj = titleObj:FindFirstChild("Shine")
		if shineObj and shineObj:IsA("TextLabel") then
			shineObj.Text = chosen.name
		end

		applyGradientPresetToTitle(titleObj, chosen.gradient)

		local imgObj = titleObj:FindFirstChild("ImageLabel")
		if imgObj and (imgObj:IsA("ImageLabel") or imgObj:IsA("ImageButton")) and chosen.image then
			imgObj.Image = chosen.image
		end
	end

	local function ensureTitleEnforcer()
		if state.titleEnforcerConn then
			return
		end
		state.titleEnforcerConn = RunService.RenderStepped:Connect(function()
			if state.destroyed or not state.forcedTitleEntry then
				return
			end
			local objs = findTitleObjects(lp.Character)
			for _, obj in ipairs(objs) do
				writeTitleToObject(obj, state.forcedTitleEntry)
			end
		end)
	end

	function fns.applyFakeTitle(titleEntry, char)
		char = char or lp.Character
		local chosen = titleEntry or state.pickedTitle
		if not char or not chosen then
			return false
		end

		state.pickedTitle = chosen
		state.forcedTitleEntry = chosen
		ensureTitleEnforcer()

		local objs = findTitleObjects(char)
		if #objs == 0 then
			return false
		end
		for _, obj in ipairs(objs) do
			writeTitleToObject(obj, chosen)
		end
		return true
	end

	function fns.clearFakeTitleEnforcer()
		state.forcedTitleEntry = nil
		if state.titleEnforcerConn then
			state.titleEnforcerConn:Disconnect()
			state.titleEnforcerConn = nil
		end
	end

	-- Existing texture & skin functions
	function fns.readConfigTextureId(char, texKey)
		if not char then
			return nil
		end
		local cfg = char:FindFirstChild("Config")
		if cfg then
			local child = cfg:FindFirstChild(texKey)
			if child then
				if child:IsA("Decal") or child:IsA("Texture") then
					if type(child.Texture) == "string" and child.Texture ~= "" then
						return child.Texture
					end
				elseif child:IsA("ValueBase") then
					local v = tostring(child.Value or "")
					if v ~= "" then
						return v
					end
				end
			end
			local attr = cfg:GetAttribute(texKey)
			if attr ~= nil and tostring(attr) ~= "" then
				return tostring(attr)
			end
		end
		if state.currSkin then
			for _, entry in ipairs(allSkinEntries) do
				if entry.name == state.currSkin and entry.on and entry.on[texKey] then
					return entry.on[texKey]
				end
			end
		end
		return nil
	end

	local function captureHeadOriginals(char)
		if not char then
			return nil
		end
		local head = char:FindFirstChild("Head")
		if not head then
			return nil
		end
		local snap = {
			headPartTex = head:IsA("MeshPart") and head.TextureID or nil,
			decals = {},
		}
		for _, d in ipairs(head:GetDescendants()) do
			if d:IsA("Decal") or d:IsA("Texture") then
				snap.decals[d] = d.Texture
			end
		end
		return snap
	end

	function fns.applyTextureToHeadOnly(char, texId)
		if not char or type(texId) ~= "string" or texId == "" then
			return false
		end
		local head = char:FindFirstChild("Head")
		if not head then
			return false
		end
		if not state.origHeadData then
			state.origHeadData = captureHeadOriginals(char)
		end
		if head:IsA("MeshPart") then
			head.TextureID = texId
		end
		local appliedAny = head:IsA("MeshPart")
		for _, d in ipairs(head:GetDescendants()) do
			if d:IsA("Decal") or d:IsA("Texture") then
				d.Texture = texId
				appliedAny = true
			end
		end
		return appliedAny
	end

	function fns.restoreHeadTexture(char)
		state.headTexModeActive = false
		if not char or not state.origHeadData then
			return
		end
		local head = char:FindFirstChild("Head")
		if head then
			if head:IsA("MeshPart") and state.origHeadData.headPartTex ~= nil then
				head.TextureID = state.origHeadData.headPartTex
			end
			for d, oldTex in pairs(state.origHeadData.decals or {}) do
				if d and d.Parent and (d:IsA("Decal") or d:IsA("Texture")) then
					d.Texture = oldTex
				end
			end
		end
		state.origHeadData = nil
	end

	function fns.applySelectedHeadTexture(texKey)
		if texKey then
			state.pickedHeadTex = texKey
		end
		state.headTexModeActive = true
		local texId = fns.readConfigTextureId(lp.Character, state.pickedHeadTex)
		if texId then
			fns.applyTextureToHeadOnly(lp.Character, texId)
		end
	end

	function fns.readModName(char)
		if not char then
			return nil
		end
		local cfg = char:FindFirstChild("Config")
		if not cfg then
			return nil
		end
		local m = cfg:FindFirstChild("ModuleName")
		if m and m:IsA("ValueBase") then
			return tostring(m.Value)
		end
		local attr = cfg:GetAttribute("ModuleName")
		return attr ~= nil and tostring(attr) or nil
	end

	function fns.saveOrigs(char)
		table.clear(state.origs)
		local animFolder = char:FindFirstChild("Animations")
		if animFolder then
			for _, a in ipairs(animFolder:GetDescendants()) do
				if a:IsA("Animation") then
					state.origs["a_" .. a:GetDebugId()] = a.AnimationId
				end
			end
		end
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("MeshPart") then
				state.origs["mp_" .. d:GetDebugId()] = d.TextureID
			elseif (d:IsA("Decal") or d:IsA("Texture")) and (d.Name == "NormalTexture" or d.Name == "BlinkTexture" or d.Name == "HurtTexture") then
				state.origs["tx_" .. d:GetDebugId()] = d.Texture
			end
		end
	end

	local function resolveAnimAlias(animMap, animName)
		if not animMap then
			return nil
		end
		if animMap[animName] then
			return animMap[animName]
		end
		if animName == "Quirk" and animMap.LostInterest then
			return animMap.LostInterest
		end
		if animName == "LostInterest" and animMap.Quirk then
			return animMap.Quirk
		end
		if animName == "Ability" and animMap.Attack then
			return animMap.Attack
		end
		if animName == "Attack" and animMap.Ability then
			return animMap.Ability
		end
		return nil
	end

	function fns.applyState(char, entry, isOn)
		local data = isOn and (entry.on or {}) or (entry.off or {})
		local animMap = data.anims or {}
		local animChanged = false
		local animFolder = char:FindFirstChild("Animations")
		if animFolder then
			for _, a in ipairs(animFolder:GetDescendants()) do
				if a:IsA("Animation") then
					local id = resolveAnimAlias(animMap, a.Name)
					if id == nil and not isOn then
						id = state.origs["a_" .. a:GetDebugId()]
					end
					if type(id) == "string" and id ~= "" and a.AnimationId ~= id then
						a.AnimationId = id
						animChanged = true
					end
				end
			end
		end
		local fallbackTex = data.NormalTexture or data.BlinkTexture or data.HurtTexture
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("MeshPart") then
				local texId = data[d.Name] or (isOn and (data.NormalTexture or fallbackTex)) or (not isOn and state.origs["mp_" .. d:GetDebugId()])
				if type(texId) == "string" and texId ~= "" then
					d.TextureID = texId
				end
			elseif (d:IsA("Decal") or d:IsA("Texture")) and (d.Name == "NormalTexture" or d.Name == "BlinkTexture" or d.Name == "HurtTexture") then
				local texId = data[d.Name] or (isOn and fallbackTex) or (not isOn and state.origs["tx_" .. d:GetDebugId()])
				if type(texId) == "string" and texId ~= "" then
					d.Texture = texId
				end
			end
		end
		if animChanged then
			local hum = char:FindFirstChildOfClass("Humanoid")
			local animtr = hum and hum:FindFirstChildOfClass("Animator")
			if animtr then
				for _, tr in ipairs(animtr:GetPlayingAnimationTracks()) do
					tr:Stop(0.1)
				end
			end
			if hum then
				hum:ChangeState(hum:GetState())
			end
		end
	end

	local function isVintageSkin(modScript, tbl, displayName)
		if tbl.Vintage == true or tbl.IsVintage == true then
			return true
		end
		local metaFields = {
			displayName,
			modScript.Name,
			tbl.Category,
			tbl.Type,
			tbl.Rarity,
			tbl.Tag,
		}
		for _, val in ipairs(metaFields) do
			if type(val) == "string" and string.find(string.lower(val), "vintage", 1, true) then
				return true
			end
		end
		return false
	end

	local function buildFakeSkinEntryFromModule(modScript, fallbackModName)
		local ok, tbl = pcall(require, modScript)
		if not ok or type(tbl) ~= "table" then
			return nil
		end
		local displayName = (type(tbl.Name) == "string" and tbl.Name ~= "") and tbl.Name or modScript.Name
		if not isVintageSkin(modScript, tbl, displayName) then
			return nil
		end
		local towerMod = (type(tbl.TowerName) == "string" and tbl.TowerName ~= "") and tbl.TowerName or fallbackModName
		local anims = {}
		if type(tbl.OverwriteAnimations) == "table" then
			for k, v in pairs(tbl.OverwriteAnimations) do
				if type(v) == "string" and v ~= "" then
					anims[k] = v
				end
			end
		end
		local face = type(tbl.FaceTextures) == "table" and tbl.FaceTextures or {}
		return {
			name = displayName,
			module = towerMod,
			on = {
				NormalTexture = type(face.Normal) == "string" and face.Normal or nil,
				BlinkTexture = type(face.Blink) == "string" and face.Blink or nil,
				HurtTexture = type(face.Hurt) == "string" and face.Hurt or nil,
				anims = anims,
			},
			off = {},
		}
	end

	function fns.getFakeSkinOptionsForChar(char)
		local out = {}
		local modName = fns.readModName(char)
		if not modName or modName == "" then
			return out
		end
		local sharedData = ReplicatedStorage:FindFirstChild("SharedData")
		local skinDataRoot = sharedData and sharedData:FindFirstChild("SkinData")
		if not skinDataRoot then
			return out
		end
		local charSkinFolder = skinDataRoot:FindFirstChild(modName)
		if not charSkinFolder then
			for _, child in ipairs(skinDataRoot:GetChildren()) do
				if string.lower(child.Name) == string.lower(modName) then
					charSkinFolder = child
					break
				end
			end
		end
		if not charSkinFolder then
			return out
		end
		for _, d in ipairs(charSkinFolder:GetDescendants()) do
			if d:IsA("ModuleScript") then
				local entry = buildFakeSkinEntryFromModule(d, modName)
				if entry then
					entry.id = "fakeskin_" .. d:GetDebugId()
					table.insert(out, entry)
				end
			end
		end
		table.sort(out, function(a, b)
			return string.lower(a.name) < string.lower(b.name)
		end)
		return out
	end

	function fns.syncSkinBtns()
		for name, b in pairs(state.skinBtns) do
			local active = state.currSkin == name
			b.Text = name .. (active and "  [ON]" or "  [OFF]")
			TweenService:Create(b, tFast, {
				BackgroundColor3 = active and cyan or boxDark,
				BackgroundTransparency = active and 0.15 or 0.35,
				TextColor3 = active and Color3.fromRGB(0, 0, 0) or textLight,
			}):Play()
		end
		if state.uiHooks.syncTwistedToggleUi then
			state.uiHooks.syncTwistedToggleUi()
		end
		if state.uiHooks.syncFakeSkinToggleUi then
			state.uiHooks.syncFakeSkinToggleUi()
		end
	end

	function fns.toggleSkin(entry)
		local char = lp.Character
		if not char or not entry then
			return
		end
		if state.currSkin == entry.name then
			fns.applyState(char, entry, false)
			state.currSkin = nil
			state.activeFakeSkin = nil
			fns.syncSkinBtns()
			return
		end
		if entry.module and entry.module ~= "" then
			local curMod = fns.readModName(char)
			if curMod ~= entry.module then
				return
			end
		end
		fns.saveOrigs(char)
		fns.applyState(char, entry, true)
		state.currSkin = entry.name
		state.activeFakeSkin = entry
		fns.syncSkinBtns()
	end

	for i, s in ipairs(allSkinEntries) do
		local id = "skin_" .. tostring(i)
		s.id = id
		ctx.actionMap[id] = function()
			fns.toggleSkin(s)
		end
	end
end
