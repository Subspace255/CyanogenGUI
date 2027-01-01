-- ui/gui.lua
-- ScreenGui, tabs (Main, Fun, Skins, Teleports, Keybinds), dragging, minimize, close, and input handling

return function(ctx)
	local TweenService = ctx.services.TweenService
	local UserInputService = ctx.services.UserInputService
	local lp = ctx.lp
	local pgui = ctx.pgui
	local state = ctx.state
	local fns = ctx.fns
	local cyan = ctx.theme.cyan
	local bgDark = ctx.theme.bgDark
	local boxDark = ctx.theme.boxDark
	local borderGray = ctx.theme.borderGray
	local textLight = ctx.theme.textLight
	local tPanel = ctx.theme.tPanel
	local tFast = ctx.theme.tFast
	local origFov = ctx.origFov

	local tSnappy = TweenInfo.new(0.14, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local tPop = TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	local tTabSlide = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

	local gui = Instance.new("ScreenGui")
	gui.Name = "CyanogenGui"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 999999
	gui.Parent = pgui
	state.gui = gui

	local w, fullH, hh, tabH = 620, 480, 28, 26

	local win = Instance.new("Frame")
	win.Size = UDim2.fromOffset(w, fullH)
	win.Position = UDim2.fromOffset(40, 80)
	win.BackgroundColor3 = bgDark
	win.BackgroundTransparency = 0.14
	win.BorderSizePixel = 0
	win.ClipsDescendants = true
	win.Visible = false
	win.ZIndex = 10
	win.Parent = gui

	local winScale = Instance.new("UIScale")
	winScale.Scale = 1
	winScale.Parent = win

	local bgImg = Instance.new("ImageLabel")
	bgImg.Name = "CyanBgImage"
	bgImg.Size = UDim2.fromScale(1, 1)
	bgImg.Position = UDim2.fromScale(0, 0)
	bgImg.BackgroundTransparency = 1
	bgImg.BorderSizePixel = 0
	bgImg.Image = "rbxassetid://82972427376568"
	bgImg.ImageTransparency = 0.9
	bgImg.ScaleType = Enum.ScaleType.Crop
	bgImg.ZIndex = 10
	bgImg.Parent = win

	local outerStroke = Instance.new("UIStroke")
	outerStroke.Color = borderGray
	outerStroke.Thickness = 1.5
	outerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	outerStroke.Parent = win

	local top = Instance.new("Frame")
	top.Size = UDim2.new(1, 0, 0, hh)
	top.BackgroundColor3 = Color3.fromRGB(12, 14, 18)
	top.BackgroundTransparency = 0.18
	top.BorderSizePixel = 0
	top.ZIndex = 12
	top.Parent = win

	do
		local hdrIcon = Instance.new("ImageLabel")
		hdrIcon.Name = "CyanogenHeaderIcon"
		hdrIcon.Size = UDim2.fromOffset(18, 18)
		hdrIcon.Position = UDim2.fromOffset(10, 5)
		hdrIcon.BackgroundTransparency = 1
		hdrIcon.BorderSizePixel = 0
		hdrIcon.Image = "rbxassetid://77413075013453"
		hdrIcon.ZIndex = 13
		hdrIcon.Parent = top

		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, -100, 1, 0)
		title.Position = UDim2.fromOffset(33, 0)
		title.BackgroundTransparency = 1
		title.Text = "Cyanogen Mod 1"
		title.TextColor3 = textLight
		title.Font = Enum.Font.Code
		title.TextSize = 13
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.ZIndex = 13
		title.Parent = top
	end

	local function bindPressBounce(btn, strokeObj)
		local sc = Instance.new("UIScale")
		sc.Scale = 1
		sc.Parent = btn

		btn.MouseEnter:Connect(function()
			TweenService:Create(sc, tSnappy, { Scale = 1.02 }):Play()
			if strokeObj then
				TweenService:Create(strokeObj, tFast, { Color = cyan }):Play()
			end
		end)
		btn.MouseLeave:Connect(function()
			TweenService:Create(sc, tSnappy, { Scale = 1 }):Play()
			if strokeObj then
				TweenService:Create(strokeObj, tFast, { Color = borderGray }):Play()
			end
		end)
		btn.MouseButton1Down:Connect(function()
			TweenService:Create(sc, tSnappy, { Scale = 0.965 }):Play()
		end)
		btn.MouseButton1Up:Connect(function()
			TweenService:Create(sc, tPop, { Scale = 1.015 }):Play()
			task.delay(0.12, function()
				if btn and btn.Parent then
					TweenService:Create(sc, tSnappy, { Scale = 1 }):Play()
				end
			end)
		end)
	end

	local function makeTopBtn(txt, xOff)
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(20, 20)
		b.Position = UDim2.new(1, xOff, 0.5, -10)
		b.BackgroundColor3 = boxDark
		b.BackgroundTransparency = 0.25
		b.TextColor3 = textLight
		b.Font = Enum.Font.Code
		b.TextSize = 12
		b.Text = txt
		b.BorderSizePixel = 0
		b.AutoButtonColor = false
		b.ZIndex = 13
		b.Parent = top

		local st = Instance.new("UIStroke")
		st.Color = borderGray
		st.Thickness = 1
		st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		st.Parent = b

		local sc = Instance.new("UIScale")
		sc.Scale = 1
		sc.Parent = b

		b.MouseEnter:Connect(function()
			TweenService:Create(sc, tSnappy, { Scale = 1.08 }):Play()
			TweenService:Create(b, tFast, { BackgroundColor3 = cyan, BackgroundTransparency = 0.15, TextColor3 = Color3.fromRGB(0, 0, 0) }):Play()
			TweenService:Create(st, tFast, { Color = cyan }):Play()
		end)
		b.MouseLeave:Connect(function()
			TweenService:Create(sc, tSnappy, { Scale = 1 }):Play()
			TweenService:Create(b, tFast, { BackgroundColor3 = boxDark, BackgroundTransparency = 0.25, TextColor3 = textLight }):Play()
			TweenService:Create(st, tFast, { Color = borderGray }):Play()
		end)
		b.MouseButton1Down:Connect(function()
			TweenService:Create(sc, tSnappy, { Scale = 0.9 }):Play()
		end)
		b.MouseButton1Up:Connect(function()
			TweenService:Create(sc, tPop, { Scale = 1.05 }):Play()
		end)
		return b
	end

	local minB = makeTopBtn("_", -50)
	local clsB = makeTopBtn("X", -26)

	local topLine = Instance.new("Frame")
	topLine.Size = UDim2.new(1, 0, 0, 1)
	topLine.Position = UDim2.fromOffset(0, hh)
	topLine.BackgroundColor3 = cyan
	topLine.BackgroundTransparency = 0.35
	topLine.BorderSizePixel = 0
	topLine.ZIndex = 12
	topLine.Parent = win

	local tabBar = Instance.new("Frame")
	tabBar.Size = UDim2.new(1, 0, 0, tabH)
	tabBar.Position = UDim2.fromOffset(0, hh + 1)
	tabBar.BackgroundColor3 = Color3.fromRGB(18, 20, 25)
	tabBar.BackgroundTransparency = 0.22
	tabBar.BorderSizePixel = 0
	tabBar.ZIndex = 12
	tabBar.Parent = win

	local activeTabBar = Instance.new("Frame")
	activeTabBar.Name = "ActiveTabIndicator"
	activeTabBar.Size = UDim2.fromOffset(56, 2)
	activeTabBar.Position = UDim2.fromOffset(8, tabH - 2)
	activeTabBar.BackgroundColor3 = cyan
	activeTabBar.BackgroundTransparency = 0.05
	activeTabBar.BorderSizePixel = 0
	activeTabBar.ZIndex = 14
	activeTabBar.Parent = tabBar

	local tabLine = Instance.new("Frame")
	tabLine.Size = UDim2.new(1, 0, 0, 1)
	tabLine.Position = UDim2.fromOffset(0, hh + tabH + 1)
	tabLine.BackgroundColor3 = cyan
	tabLine.BackgroundTransparency = 0.2
	tabLine.BorderSizePixel = 0
	tabLine.ZIndex = 12
	tabLine.Parent = win

	local bodyTop = hh + tabH + 2
	local bodyH = fullH - bodyTop

	local function addStroke(inst, col, thick)
		local s = Instance.new("UIStroke")
		s.Color = col or borderGray
		s.Thickness = thick or 1
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Parent = inst
		return s
	end

	local function makeSectionBox(parent, headerText, xPos, yPos, boxW, boxH)
		local box = Instance.new("Frame")
		box.Size = UDim2.fromOffset(boxW, boxH)
		box.Position = UDim2.fromOffset(xPos, yPos)
		box.BackgroundColor3 = boxDark
		box.BackgroundTransparency = 0.55
		box.BorderSizePixel = 0
		box.ZIndex = 11
		box.Parent = parent
		addStroke(box, borderGray, 1)

		local secHdr = Instance.new("TextLabel")
		secHdr.Size = UDim2.new(1, -16, 0, 18)
		secHdr.Position = UDim2.fromOffset(8, 4)
		secHdr.BackgroundTransparency = 1
		secHdr.Text = headerText
		secHdr.TextColor3 = textLight
		secHdr.Font = Enum.Font.Code
		secHdr.TextSize = 12
		secHdr.TextXAlignment = Enum.TextXAlignment.Left
		secHdr.ZIndex = 12
		secHdr.Parent = box

		local rule = Instance.new("Frame")
		rule.Size = UDim2.new(1, -16, 0, 1)
		rule.Position = UDim2.fromOffset(8, 22)
		rule.BackgroundColor3 = cyan
		rule.BackgroundTransparency = 0.3
		rule.BorderSizePixel = 0
		rule.ZIndex = 12
		rule.Parent = box

		local inner = Instance.new("ScrollingFrame")
		inner.Size = UDim2.new(1, -12, 1, -30)
		inner.Position = UDim2.fromOffset(6, 26)
		inner.BackgroundTransparency = 1
		inner.BorderSizePixel = 0
		inner.ScrollBarThickness = 5
		inner.ScrollBarImageColor3 = cyan
		inner.CanvasSize = UDim2.fromOffset(0, 0)
		inner.AutomaticCanvasSize = Enum.AutomaticSize.Y
		inner.ZIndex = 12
		inner.Parent = box

		return box, inner
	end

	local function makeMiniHdr(parent, txt, yPos)
		local l = Instance.new("TextLabel")
		l.Size = UDim2.new(1, -12, 0, 20)
		l.Position = UDim2.fromOffset(6, yPos)
		l.BackgroundTransparency = 1
		l.Text = "-- " .. txt .. " --"
		l.TextColor3 = cyan
		l.Font = Enum.Font.Code
		l.TextSize = 12
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.Parent = parent
		return l, 24
	end

	local function makeInputBox(parent, placeholderText, yPos, onChanged)
		local tb = Instance.new("TextBox")
		tb.Size = UDim2.new(1, -12, 0, 28)
		tb.Position = UDim2.fromOffset(6, yPos)
		tb.BackgroundColor3 = boxDark
		tb.BackgroundTransparency = 0.25
		tb.TextColor3 = textLight
		tb.PlaceholderText = placeholderText
		tb.PlaceholderColor3 = Color3.fromRGB(145, 155, 170)
		tb.Text = ""
		tb.ClearTextOnFocus = false
		tb.Font = Enum.Font.Code
		tb.TextSize = 11
		tb.TextXAlignment = Enum.TextXAlignment.Left
		tb.BorderSizePixel = 0
		tb.Parent = parent
		local st = addStroke(tb)

		tb.Focused:Connect(function()
			TweenService:Create(st, tFast, { Color = cyan, Thickness = 1.5 }):Play()
			TweenService:Create(tb, tFast, { BackgroundTransparency = 0.12 }):Play()
		end)
		tb.FocusLost:Connect(function()
			TweenService:Create(st, tFast, { Color = borderGray, Thickness = 1 }):Play()
			TweenService:Create(tb, tFast, { BackgroundTransparency = 0.25 }):Play()
			if onChanged then
				onChanged(tb.Text)
			end
		end)
		tb:GetPropertyChangedSignal("Text"):Connect(function()
			if onChanged then
				onChanged(tb.Text)
			end
		end)
		return tb, 34
	end

	local function makeSlider(parent, labelPrefix, minVal, maxVal, initVal, yPos, onChanged)
		local holder = Instance.new("Frame")
		holder.Size = UDim2.new(1, -12, 0, 38)
		holder.Position = UDim2.fromOffset(6, yPos)
		holder.BackgroundColor3 = boxDark
		holder.BackgroundTransparency = 0.35
		holder.BorderSizePixel = 0
		holder.Parent = parent
		local st = addStroke(holder)

		local topLbl = Instance.new("TextLabel")
		topLbl.Size = UDim2.new(1, -10, 0, 16)
		topLbl.Position = UDim2.fromOffset(6, 2)
		topLbl.BackgroundTransparency = 1
		topLbl.Text = labelPrefix .. ": " .. tostring(initVal)
		topLbl.TextColor3 = textLight
		topLbl.Font = Enum.Font.Code
		topLbl.TextSize = 11
		topLbl.TextXAlignment = Enum.TextXAlignment.Left
		topLbl.Parent = holder

		local track = Instance.new("Frame")
		track.Size = UDim2.new(1, -12, 0, 8)
		track.Position = UDim2.fromOffset(6, 23)
		track.BackgroundColor3 = bgDark
		track.BorderSizePixel = 0
		track.Parent = holder

		local ratio = math.clamp((initVal - minVal) / math.max(1e-5, maxVal - minVal), 0, 1)
		local fill = Instance.new("Frame")
		fill.Size = UDim2.new(ratio, 0, 1, 0)
		fill.BackgroundColor3 = cyan
		fill.BorderSizePixel = 0
		fill.Parent = track

		local sliding = false
		local function setFromX(xPos)
			local r = math.clamp((xPos - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
			local val = math.floor((minVal + (maxVal - minVal) * r) + 0.5)
			TweenService:Create(fill, tSnappy, { Size = UDim2.new(r, 0, 1, 0) }):Play()
			topLbl.Text = labelPrefix .. ": " .. tostring(val)
			if onChanged then
				onChanged(val)
			end
		end

		track.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				sliding = true
				TweenService:Create(st, tFast, { Color = cyan }):Play()
				setFromX(inp.Position.X)
				inp.Changed:Connect(function()
					if inp.UserInputState == Enum.UserInputState.End then
						sliding = false
						TweenService:Create(st, tFast, { Color = borderGray }):Play()
					end
				end)
			end
		end)
		UserInputService.InputChanged:Connect(function(inp)
			if sliding and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
				setFromX(inp.Position.X)
			end
		end)
		return holder, 44
	end

	local function makeStepper(parent, labelPrefix, minVal, maxVal, stepVal, initVal, yPos, onChanged)
		local curVal = initVal
		local holder = Instance.new("Frame")
		holder.Size = UDim2.new(1, -12, 0, 30)
		holder.Position = UDim2.fromOffset(6, yPos)
		holder.BackgroundColor3 = boxDark
		holder.BackgroundTransparency = 0.35
		holder.BorderSizePixel = 0
		holder.Parent = parent
		addStroke(holder)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -66, 1, 0)
		lbl.Position = UDim2.fromOffset(6, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = labelPrefix .. ": " .. tostring(curVal)
		lbl.TextColor3 = textLight
		lbl.Font = Enum.Font.Code
		lbl.TextSize = 11
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = holder

		for _, info in ipairs({ { "-", -58, -stepVal }, { "+", -28, stepVal } }) do
			local b = Instance.new("TextButton")
			b.Size = UDim2.fromOffset(26, 22)
			b.Position = UDim2.new(1, info[2], 0.5, -11)
			b.BackgroundColor3 = bgDark
			b.BackgroundTransparency = 0.2
			b.TextColor3 = cyan
			b.Font = Enum.Font.Code
			b.TextSize = 12
			b.Text = info[1]
			b.BorderSizePixel = 0
			b.AutoButtonColor = false
			b.Parent = holder
			local bSt = addStroke(b)
			bindPressBounce(b, bSt)
			b.MouseButton1Click:Connect(function()
				curVal = math.clamp(curVal + info[3], minVal, maxVal)
				lbl.Text = labelPrefix .. ": " .. tostring(curVal)
				if onChanged then
					onChanged(curVal)
				end
			end)
		end
		return holder, 36
	end

	local function makeToggleBtn(parent, labelText, yPos, refKey, getState, onClick)
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1, -12, 0, 28)
		b.Position = UDim2.fromOffset(6, yPos)
		b.BackgroundColor3 = boxDark
		b.BackgroundTransparency = 0.35
		b.TextColor3 = textLight
		b.Font = Enum.Font.Code
		b.TextSize = 12
		b.BorderSizePixel = 0
		b.AutoButtonColor = false
		b.Parent = parent
		local st = addStroke(b)
		bindPressBounce(b, st)

		local function refresh()
			local active = getState() == true
			b.Text = labelText .. (active and "  [ON]" or "  [OFF]")
			TweenService:Create(b, tFast, {
				BackgroundColor3 = active and cyan or boxDark,
				BackgroundTransparency = active and 0.15 or 0.35,
				TextColor3 = active and Color3.fromRGB(0, 0, 0) or textLight,
			}):Play()
		end

		if refKey then
			state.refreshes[refKey] = refresh
		end
		refresh()

		b.MouseButton1Click:Connect(function()
			onClick()
			refresh()
		end)
		return b, 34
	end

	local function makeActionBtn(parent, labelText, yPos, onClick)
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1, -12, 0, 28)
		b.Position = UDim2.fromOffset(6, yPos)
		b.BackgroundColor3 = boxDark
		b.BackgroundTransparency = 0.35
		b.TextColor3 = textLight
		b.Font = Enum.Font.Code
		b.TextSize = 12
		b.Text = labelText
		b.BorderSizePixel = 0
		b.AutoButtonColor = false
		b.Parent = parent
		local st = addStroke(b)
		bindPressBounce(b, st)
		b.MouseButton1Click:Connect(onClick)
		return b, 34
	end

	local function makePage()
		local p = Instance.new("ScrollingFrame")
		p.Size = UDim2.new(1, 0, 0, bodyH)
		p.Position = UDim2.fromOffset(0, bodyTop)
		p.BackgroundTransparency = 1
		p.BorderSizePixel = 0
		p.ScrollBarThickness = 5
		p.ScrollBarImageColor3 = cyan
		p.CanvasSize = UDim2.fromOffset(0, 0)
		p.AutomaticCanvasSize = Enum.AutomaticSize.Y
		p.Visible = false
		p.ZIndex = 11
		p.Parent = win
		return p
	end

	local mainPage = makePage()
	mainPage.Visible = true
	local funPage = makePage()
	local skinsPage = makePage()
	local tpPage = makePage()
	local bindsPage = makePage()

	local colW = (w - 30) / 2
	local leftX = 10
	local rightX = 20 + colW
	local secH = bodyH - 20

	local setFloorItemDropOpen, rebuildFloorItemDropdown
	local setItemDropOpen, refreshItemDropdown
	local setSlotDropOpen, setSlotItemDropOpen, refreshSlotItemDropdown
	local setDropOpen, rebuildTpDropdown
	local setTwistedDropOpen
	local setFakeSkinDropOpen, rebuildFakeSkinDropdown
	local setTitleDropOpen, rebuildTitleDropdown
	local setVoteDropOpen

	-- MAIN TAB: Left = Lobby / Both, Right = In-Game
	do
		local _, mainList = makeSectionBox(mainPage, "Lobby / Both", leftX, 10, colW, secH)
		local _, extraMainList = makeSectionBox(mainPage, "In-Game", rightX, 10, colW, secH)

		local mainRows = {}
		local function addMainRow(inst, height, mode)
			table.insert(mainRows, { inst = inst, height = height, mode = mode or "any" })
		end

		local h1, h1H = makeMiniHdr(mainList, "Lobby & In-Game", 4)
		addMainRow(h1, h1H, "any")

		local bSpeed, bSpeedH = makeToggleBtn(mainList, "Set Speed", 0, "setspeed", function()
			return state.setSpeedEnabled
		end, function()
			state.setSpeedEnabled = not state.setSpeedEnabled
			if not state.setSpeedEnabled then
				fns.restoreWalkSpeed(lp.Character and lp.Character:FindFirstChildOfClass("Humanoid"))
			end
		end)
		addMainRow(bSpeed, bSpeedH, "any")

		local sTargetSpeed, sTargetSpeedH = makeSlider(mainList, "Target Speed", 8, 80, state.setSpeedVal, 0, function(v)
			state.setSpeedVal = v
		end)
		addMainRow(sTargetSpeed, sTargetSpeedH, "any")

		local sAddSpeed, sAddSpeedH = makeSlider(mainList, "Add Walkspeed", -15, 40, state.addSpeedVal, 0, function(v)
			state.addSpeedVal = v
			if state.addSpeedVal == 0 and not state.setSpeedEnabled then
				fns.restoreWalkSpeed(lp.Character and lp.Character:FindFirstChildOfClass("Humanoid"))
			end
		end)
		addMainRow(sAddSpeed, sAddSpeedH, "any")

		local bJump, bJumpH = makeToggleBtn(mainList, "JumpPower Changer", 0, "jumppower", function()
			return state.jumpPowerEnabled
		end, function()
			state.jumpPowerEnabled = not state.jumpPowerEnabled
			fns.applyJumpPowerState(lp.Character and lp.Character:FindFirstChildOfClass("Humanoid"))
		end)
		addMainRow(bJump, bJumpH, "any")

		local stJump, stJumpH = makeStepper(mainList, "JumpPower", 16, 150, 5, state.jumpPowerVal, 0, function(v)
			state.jumpPowerVal = v
			if state.jumpPowerEnabled then
				fns.applyJumpPowerState(lp.Character and lp.Character:FindFirstChildOfClass("Humanoid"))
			end
		end)
		addMainRow(stJump, stJumpH, "any")

		local bNo2022Mat, bNo2022MatH = makeToggleBtn(mainList, "Disable 2022 Materials", 0, "no2022mat", function()
			return state.no2022MaterialsEnabled
		end, function()
			fns.setNo2022Materials(not state.no2022MaterialsEnabled)
		end)
		addMainRow(bNo2022Mat, bNo2022MatH, "any")

		local bFov, bFovH = makeToggleBtn(mainList, "FOV Changer", 0, "fov", function()
			return state.fovEnabled
		end, function()
			state.fovEnabled = not state.fovEnabled
			if workspace.CurrentCamera then
				workspace.CurrentCamera.FieldOfView = state.fovEnabled and state.fovVal or origFov
			end
		end)
		addMainRow(bFov, bFovH, "any")

		local sFov, sFovH = makeSlider(mainList, "FOV", 40, 120, state.fovVal, 0, function(v)
			state.fovVal = v
			if state.fovEnabled and workspace.CurrentCamera then
				workspace.CurrentCamera.FieldOfView = v
			end
		end)
		addMainRow(sFov, sFovH, "any")

		local bFb, bFbH = makeToggleBtn(mainList, "Fullbright", 0, "fullbright", function()
			return state.fullbrightEnabled
		end, function()
			state.fullbrightEnabled = not state.fullbrightEnabled
			fns.applyFullbright(state.fullbrightEnabled)
		end)
		addMainRow(bFb, bFbH, "any")

		local igHdr, igHdrH = makeMiniHdr(extraMainList, "In-Game", 4)
		addMainRow(igHdr, igHdrH, "ingame")

		local bGte, bGteH = makeToggleBtn(extraMainList, "Auto GTE", 0, "autogte", function()
			return state.autoGteEnabled
		end, function()
			state.autoGteEnabled = not state.autoGteEnabled
			state.autoGteTriggered = false
		end)
		addMainRow(bGte, bGteH, "ingame")

		local bTpMach, bTpMachH = makeActionBtn(extraMainList, "TP to Machine", 0, fns.tpToNearestMachineAndPrompt)
		addMainRow(bTpMach, bTpMachH, "ingame")

		local fiDropBtn = Instance.new("TextButton")
		fiDropBtn.Size = UDim2.new(1, -12, 0, 28)
		fiDropBtn.Position = UDim2.fromOffset(6, 0)
		fiDropBtn.BackgroundColor3 = boxDark
		fiDropBtn.BackgroundTransparency = 0.25
		fiDropBtn.TextColor3 = textLight
		fiDropBtn.Font = Enum.Font.Code
		fiDropBtn.TextSize = 12
		fiDropBtn.Text = "No Floor Items   v"
		fiDropBtn.BorderSizePixel = 0
		fiDropBtn.AutoButtonColor = false
		fiDropBtn.Parent = extraMainList
		local fiDropStroke = addStroke(fiDropBtn)
		bindPressBounce(fiDropBtn, fiDropStroke)
		addMainRow(fiDropBtn, 34, "ingame")

		local fiDropList = Instance.new("ScrollingFrame")
		fiDropList.Size = UDim2.new(1, -12, 0, 0)
		fiDropList.Position = UDim2.fromOffset(6, 0)
		fiDropList.BackgroundColor3 = bgDark
		fiDropList.BackgroundTransparency = 0.08
		fiDropList.BorderSizePixel = 0
		fiDropList.ClipsDescendants = true
		fiDropList.ScrollBarThickness = 4
		fiDropList.ScrollBarImageColor3 = cyan
		fiDropList.CanvasSize = UDim2.fromOffset(0, 0)
		fiDropList.Visible = false
		fiDropList.ZIndex = 28
		fiDropList.Parent = extraMainList
		addStroke(fiDropList, cyan, 1)

		local fiTpBtn = Instance.new("TextButton")
		fiTpBtn.Size = UDim2.new(1, -12, 0, 28)
		fiTpBtn.Position = UDim2.fromOffset(6, 0)
		fiTpBtn.BackgroundColor3 = boxDark
		fiTpBtn.BackgroundTransparency = 0.35
		fiTpBtn.TextColor3 = textLight
		fiTpBtn.Font = Enum.Font.Code
		fiTpBtn.TextSize = 12
		fiTpBtn.Text = "TP to Item"
		fiTpBtn.BorderSizePixel = 0
		fiTpBtn.AutoButtonColor = false
		fiTpBtn.Parent = extraMainList
		local fiTpStroke = addStroke(fiTpBtn)
		bindPressBounce(fiTpBtn, fiTpStroke)
		addMainRow(fiTpBtn, 34, "ingame")

		local bMachEsp, bMachEspH = makeToggleBtn(extraMainList, "Machine ESP", 0, "mach_esp", function()
			return state.machineEspEnabled
		end, function()
			state.machineEspEnabled = not state.machineEspEnabled
			fns.updateEsps()
		end)
		addMainRow(bMachEsp, bMachEspH, "ingame")

		local bTwstEsp, bTwstEspH = makeToggleBtn(extraMainList, "Twisted ESP", 0, "twst_esp", function()
			return state.twistedEspEnabled
		end, function()
			state.twistedEspEnabled = not state.twistedEspEnabled
			fns.updateEsps()
		end)
		addMainRow(bTwstEsp, bTwstEspH, "ingame")

		local bItemEsp, bItemEspH = makeToggleBtn(extraMainList, "Item ESP", 0, "item_esp", function()
			return state.itemEspEnabled
		end, function()
			state.itemEspEnabled = not state.itemEspEnabled
			fns.updateEsps()
		end)
		addMainRow(bItemEsp, bItemEspH, "ingame")

		local bMonsterBox, bMonsterBoxH = makeToggleBtn(extraMainList, "Monster Box", 0, "monster_hitbox", function()
			return state.monsterHitboxEnabled
		end, function()
			fns.setMonsterHitboxEnabled(not state.monsterHitboxEnabled)
		end)
		addMainRow(bMonsterBox, bMonsterBoxH, "ingame")

		local sMonsterBox, sMonsterBoxH = makeSlider(extraMainList, "Box Size", 5, 80, state.monsterHitboxSize, 0, function(v)
			state.monsterHitboxSize = v
			if state.monsterHitboxEnabled then
				fns.updateMonsterHitboxes()
			end
		end)
		addMainRow(sMonsterBox, sMonsterBoxH, "ingame")

		local function layoutMainRows(inGame)
			local curYByParent = {
				[mainList] = 4,
				[extraMainList] = 4,
			}
			local fiBtnY, fiTpBaseY = 0, 0
			for _, row in ipairs(mainRows) do
				local show = (row.mode == "any") or (row.mode == "ingame" and inGame) or (row.mode == "lobby" and not inGame)
				row.inst.Visible = show
				if show then
					local p = row.inst.Parent
					local curY = curYByParent[p] or 4
					row.inst.Position = UDim2.fromOffset(6, curY)
					if row.inst == fiDropBtn then
						fiBtnY = curY
					elseif row.inst == fiTpBtn then
						fiTpBaseY = curY
					end
					curYByParent[p] = curY + row.height
				end
			end
			fiDropList.Position = UDim2.fromOffset(6, fiBtnY + 30)
			local visH = state.floorItemDropOpen and math.min(#state.floorItemOpts * 26, 110) or 0
			fiTpBtn.Position = UDim2.fromOffset(6, fiTpBaseY + (state.floorItemDropOpen and (visH + 4) or 0))
		end

		setFloorItemDropOpen = function(v)
			state.floorItemDropOpen = v
			fiDropBtn.Text = (state.pickedFloorItem and state.pickedFloorItem.name or "No Floor Items") .. (v and "   ^" or "   v")
			local totalH = #state.floorItemOpts * 26
			local visH = math.min(totalH, 110)
			local baseTpY = fiDropBtn.Position.Y.Offset + 34
			if v then
				fiDropList.CanvasSize = UDim2.fromOffset(0, totalH)
				fiDropList.Visible = true
				fiDropList.Size = UDim2.new(1, -12, 0, 0)
				TweenService:Create(fiDropList, tFast, { Size = UDim2.new(1, -12, 0, visH) }):Play()
				TweenService:Create(fiTpBtn, tFast, { Position = UDim2.fromOffset(6, baseTpY + visH + 4) }):Play()
			else
				local tw = TweenService:Create(fiDropList, tFast, { Size = UDim2.new(1, -12, 0, 0) })
				TweenService:Create(fiTpBtn, tFast, { Position = UDim2.fromOffset(6, baseTpY) }):Play()
				tw:Play()
				tw.Completed:Connect(function()
					if not state.floorItemDropOpen then
						fiDropList.Visible = false
					end
				end)
			end
			layoutMainRows(fns.isInGame())
		end

		rebuildFloorItemDropdown = function()
			for _, ch in ipairs(fiDropList:GetChildren()) do
				if ch:IsA("TextButton") then
					ch:Destroy()
				end
			end
			state.floorItemOpts = fns.getFloorItemOptions()
			local valid = false
			if state.pickedFloorItem and state.pickedFloorItem.instance and state.pickedFloorItem.instance.Parent then
				for _, opt in ipairs(state.floorItemOpts) do
					if opt.instance == state.pickedFloorItem.instance then
						state.pickedFloorItem = opt
						valid = true
						break
					end
				end
			end
			if not valid then
				state.pickedFloorItem = state.floorItemOpts[1]
			end
			fiDropBtn.Text = (state.pickedFloorItem and state.pickedFloorItem.name or "No Floor Items") .. (state.floorItemDropOpen and "   ^" or "   v")
			for idx, opt in ipairs(state.floorItemOpts) do
				local b = Instance.new("TextButton")
				b.Size = UDim2.new(1, 0, 0, 26)
				b.Position = UDim2.fromOffset(0, (idx - 1) * 26)
				b.BackgroundColor3 = boxDark
				b.BackgroundTransparency = 0.2
				b.TextColor3 = textLight
				b.Font = Enum.Font.Code
				b.TextSize = 12
				b.Text = opt.name
				b.BorderSizePixel = 0
				b.AutoButtonColor = false
				b.ZIndex = 29
				b.Parent = fiDropList
				b.MouseEnter:Connect(function()
					TweenService:Create(b, tFast, { BackgroundColor3 = cyan, BackgroundTransparency = 0.15, TextColor3 = Color3.fromRGB(0, 0, 0) }):Play()
				end)
				b.MouseLeave:Connect(function()
					TweenService:Create(b, tFast, { BackgroundColor3 = boxDark, BackgroundTransparency = 0.2, TextColor3 = textLight }):Play()
				end)
				b.MouseButton1Click:Connect(function()
					state.pickedFloorItem = opt
					setFloorItemDropOpen(false)
				end)
			end
		end

		state.uiHooks.setFloorItemDropOpen = setFloorItemDropOpen
		state.uiHooks.rebuildFloorItemDropdown = rebuildFloorItemDropdown

		rebuildFloorItemDropdown()
		fiDropBtn.MouseButton1Click:Connect(function()
			rebuildFloorItemDropdown()
			setFloorItemDropOpen(not state.floorItemDropOpen)
		end)
		fiTpBtn.MouseButton1Click:Connect(function()
			if not state.pickedFloorItem or not state.pickedFloorItem.instance or not state.pickedFloorItem.instance.Parent then
				rebuildFloorItemDropdown()
			end
			fns.doTpToFloorItem(state.pickedFloorItem)
		end)

		table.insert(state.contextCallbacks, function(inGame)
			if not inGame and state.floorItemDropOpen then
				setFloorItemDropOpen(false)
			elseif inGame then
				rebuildFloorItemDropdown()
			end
			layoutMainRows(inGame)
		end)
	end

	-- FUN TAB: Left = Lobby / Both, Right = In-Game
	do
		local _, funList = makeSectionBox(funPage, "Lobby / Both", leftX, 10, colW, secH)
		local _, funExtraList = makeSectionBox(funPage, "In-Game", rightX, 10, colW, secH)

		local funRows = {}
		local function addFunRow(inst, height, mode)
			table.insert(funRows, { inst = inst, height = height, mode = mode or "any" })
		end

		local hChar, hCharH = makeMiniHdr(funList, "Character Fun", 4)
		addFunRow(hChar, hCharH, "any")

		local bSpin, bSpinH = makeToggleBtn(funList, "Spin", 0, "spin", function()
			return state.spinEnabled
		end, function()
			state.spinEnabled = not state.spinEnabled
			fns.applySpinState(lp.Character, state.spinEnabled, state.spinSpeedVal)
		end)
		addFunRow(bSpin, bSpinH, "any")

		local sSpin, sSpinH = makeSlider(funList, "Spin Speed", 1, 60, state.spinSpeedVal, 0, function(v)
			state.spinSpeedVal = v
			if state.spinEnabled then
				fns.applySpinState(lp.Character, true, state.spinSpeedVal)
			end
		end)
		addFunRow(sSpin, sSpinH, "any")

		local bTrip, bTripH = makeActionBtn(funList, "Trip", 0, function()
			fns.doTrip(lp.Character)
		end)
		addFunRow(bTrip, bTripH, "any")

		local bFlip, bFlipH = makeActionBtn(funList, "Backflip", 0, function()
			fns.doBackflip(lp.Character)
		end)
		addFunRow(bFlip, bFlipH, "any")

		local bKill, bKillH = makeActionBtn(funList, "Reset Character", 0, function()
			fns.doKillSelf(lp.Character)
		end)
		addFunRow(bKill, bKillH, "any")

		local voteHdr, voteHdrH = makeMiniHdr(funList, "Fake Vote (Fun)", 0)
		addFunRow(voteHdr, voteHdrH, "any")

		local voteDropBtn = Instance.new("TextButton")
		voteDropBtn.Size = UDim2.new(1, -12, 0, 28)
		voteDropBtn.Position = UDim2.fromOffset(6, 0)
		voteDropBtn.BackgroundColor3 = boxDark
		voteDropBtn.BackgroundTransparency = 0.25
		voteDropBtn.TextColor3 = textLight
		voteDropBtn.Font = Enum.Font.Code
		voteDropBtn.TextSize = 12
		voteDropBtn.Text = (state.pickedVoteChar or "Dessa") .. "   v"
		voteDropBtn.BorderSizePixel = 0
		voteDropBtn.AutoButtonColor = false
		voteDropBtn.Parent = funList
		local voteDropStroke = addStroke(voteDropBtn)
		bindPressBounce(voteDropBtn, voteDropStroke)
		addFunRow(voteDropBtn, 34, "any")

		local voteDropList = Instance.new("ScrollingFrame")
		voteDropList.Size = UDim2.new(1, -12, 0, 0)
		voteDropList.Position = UDim2.fromOffset(6, 0)
		voteDropList.BackgroundColor3 = bgDark
		voteDropList.BackgroundTransparency = 0.08
		voteDropList.BorderSizePixel = 0
		voteDropList.ClipsDescendants = true
		voteDropList.ScrollBarThickness = 4
		voteDropList.ScrollBarImageColor3 = cyan
		voteDropList.CanvasSize = UDim2.fromOffset(0, 0)
		voteDropList.Visible = false
		voteDropList.ZIndex = 32
		voteDropList.Parent = funList
		addStroke(voteDropList, cyan, 1)

		local fakeVoteBtn = Instance.new("TextButton")
		fakeVoteBtn.Size = UDim2.new(1, -12, 0, 28)
		fakeVoteBtn.Position = UDim2.fromOffset(6, 0)
		fakeVoteBtn.BackgroundColor3 = cyan
		fakeVoteBtn.BackgroundTransparency = 0.15
		fakeVoteBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
		fakeVoteBtn.Font = Enum.Font.Code
		fakeVoteBtn.TextSize = 12
		fakeVoteBtn.Text = "Fake Vote"
		fakeVoteBtn.BorderSizePixel = 0
		fakeVoteBtn.AutoButtonColor = false
		fakeVoteBtn.Parent = funList
		bindPressBounce(fakeVoteBtn, nil)
		addFunRow(fakeVoteBtn, 34, "any")

		local glHdr, glHdrH = makeMiniHdr(funExtraList, "Visual Twisted Whatever", 4)
		addFunRow(glHdr, glHdrH, "ingame")

		local glInput, glInputH = makeInputBox(funExtraList, "Glisten message (5s)...", 0, function(txt)
			state.glistenDialogueText = txt
		end)
		addFunRow(glInput, glInputH, "ingame")

		local sendGlBtn = Instance.new("TextButton")
		sendGlBtn.Size = UDim2.new(1, -12, 0, 28)
		sendGlBtn.Position = UDim2.fromOffset(6, 0)
		sendGlBtn.BackgroundColor3 = cyan
		sendGlBtn.BackgroundTransparency = 0.15
		sendGlBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
		sendGlBtn.Font = Enum.Font.Code
		sendGlBtn.TextSize = 12
		sendGlBtn.Text = "Send Glisten Dialogue"
		sendGlBtn.BorderSizePixel = 0
		sendGlBtn.AutoButtonColor = false
		sendGlBtn.Parent = funExtraList
		bindPressBounce(sendGlBtn, nil)
		sendGlBtn.MouseButton1Click:Connect(function()
			fns.sendSingleGlistenDialogue(state.glistenDialogueText)
		end)
		addFunRow(sendGlBtn, 34, "ingame")

		local sendVeeBtn = Instance.new("TextButton")
		sendVeeBtn.Size = UDim2.new(1, -12, 0, 28)
		sendVeeBtn.Position = UDim2.fromOffset(6, 0)
		sendVeeBtn.BackgroundColor3 = boxDark
		sendVeeBtn.BackgroundTransparency = 0.35
		sendVeeBtn.TextColor3 = textLight
		sendVeeBtn.Font = Enum.Font.Code
		sendVeeBtn.TextSize = 12
		sendVeeBtn.Text = "Send Vee Popup"
		sendVeeBtn.BorderSizePixel = 0
		sendVeeBtn.AutoButtonColor = false
		sendVeeBtn.Parent = funExtraList
		local sendVeeStroke = addStroke(sendVeeBtn)
		bindPressBounce(sendVeeBtn, sendVeeStroke)
		sendVeeBtn.MouseButton1Click:Connect(function()
			fns.fireLocalVeePopup(state.veePopupTexture)
		end)
		addFunRow(sendVeeBtn, 34, "ingame")

		local slotHdr, slotHdrH = makeMiniHdr(funExtraList, "Slot Overrider (In-Game)", 0)
		addFunRow(slotHdr, slotHdrH, "ingame")

		local slotDropBtn = Instance.new("TextButton")
		slotDropBtn.Size = UDim2.new(1, -12, 0, 28)
		slotDropBtn.Position = UDim2.fromOffset(6, 0)
		slotDropBtn.BackgroundColor3 = boxDark
		slotDropBtn.BackgroundTransparency = 0.25
		slotDropBtn.TextColor3 = textLight
		slotDropBtn.Font = Enum.Font.Code
		slotDropBtn.TextSize = 12
		slotDropBtn.Text = state.pickedSlotName .. "   v"
		slotDropBtn.BorderSizePixel = 0
		slotDropBtn.AutoButtonColor = false
		slotDropBtn.Parent = funExtraList
		local slotDropStroke = addStroke(slotDropBtn)
		bindPressBounce(slotDropBtn, slotDropStroke)
		addFunRow(slotDropBtn, 34, "ingame")

		local slotDropList = Instance.new("ScrollingFrame")
		slotDropList.Size = UDim2.new(1, -12, 0, 0)
		slotDropList.Position = UDim2.fromOffset(6, 0)
		slotDropList.BackgroundColor3 = bgDark
		slotDropList.BackgroundTransparency = 0.08
		slotDropList.BorderSizePixel = 0
		slotDropList.ClipsDescendants = true
		slotDropList.ScrollBarThickness = 4
		slotDropList.ScrollBarImageColor3 = cyan
		slotDropList.CanvasSize = UDim2.fromOffset(0, 0)
		slotDropList.Visible = false
		slotDropList.ZIndex = 32
		slotDropList.Parent = funExtraList
		addStroke(slotDropList, cyan, 1)

		local slotItemDropBtn = Instance.new("TextButton")
		slotItemDropBtn.Size = UDim2.new(1, -12, 0, 28)
		slotItemDropBtn.Position = UDim2.fromOffset(6, 0)
		slotItemDropBtn.BackgroundColor3 = boxDark
		slotItemDropBtn.BackgroundTransparency = 0.25
		slotItemDropBtn.TextColor3 = textLight
		slotItemDropBtn.Font = Enum.Font.Code
		slotItemDropBtn.TextSize = 12
		slotItemDropBtn.Text = "Select Slot Item   v"
		slotItemDropBtn.BorderSizePixel = 0
		slotItemDropBtn.AutoButtonColor = false
		slotItemDropBtn.Parent = funExtraList
		local slotItemStroke = addStroke(slotItemDropBtn)
		bindPressBounce(slotItemDropBtn, slotItemStroke)
		addFunRow(slotItemDropBtn, 34, "ingame")

		local slotItemDropList = Instance.new("ScrollingFrame")
		slotItemDropList.Size = UDim2.new(1, -12, 0, 0)
		slotItemDropList.Position = UDim2.fromOffset(6, 0)
		slotItemDropList.BackgroundColor3 = bgDark
		slotItemDropList.BackgroundTransparency = 0.08
		slotItemDropList.BorderSizePixel = 0
		slotItemDropList.ClipsDescendants = true
		slotItemDropList.ScrollBarThickness = 4
		slotItemDropList.ScrollBarImageColor3 = cyan
		slotItemDropList.CanvasSize = UDim2.fromOffset(0, 0)
		slotItemDropList.Visible = false
		slotItemDropList.ZIndex = 33
		slotItemDropList.Parent = funExtraList
		addStroke(slotItemDropList, cyan, 1)

		local applySlotBtn = Instance.new("TextButton")
		applySlotBtn.Size = UDim2.new(1, -12, 0, 28)
		applySlotBtn.Position = UDim2.fromOffset(6, 0)
		applySlotBtn.BackgroundColor3 = cyan
		applySlotBtn.BackgroundTransparency = 0.15
		applySlotBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
		applySlotBtn.Font = Enum.Font.Code
		applySlotBtn.TextSize = 12
		applySlotBtn.Text = "Override Slot"
		applySlotBtn.BorderSizePixel = 0
		applySlotBtn.AutoButtonColor = false
		applySlotBtn.Parent = funExtraList
		bindPressBounce(applySlotBtn, nil)
		addFunRow(applySlotBtn, 34, "ingame")

		local restoreSlotBtn = Instance.new("TextButton")
		restoreSlotBtn.Size = UDim2.new(1, -12, 0, 28)
		restoreSlotBtn.Position = UDim2.fromOffset(6, 0)
		restoreSlotBtn.BackgroundColor3 = boxDark
		restoreSlotBtn.BackgroundTransparency = 0.35
		restoreSlotBtn.TextColor3 = textLight
		restoreSlotBtn.Font = Enum.Font.Code
		restoreSlotBtn.TextSize = 12
		restoreSlotBtn.Text = "Restore Original Slot"
		restoreSlotBtn.BorderSizePixel = 0
		restoreSlotBtn.AutoButtonColor = false
		restoreSlotBtn.Parent = funExtraList
		local restoreSlotStroke = addStroke(restoreSlotBtn)
		bindPressBounce(restoreSlotBtn, restoreSlotStroke)
		addFunRow(restoreSlotBtn, 34, "ingame")

		local hInfo, hInfoH = makeMiniHdr(funExtraList, "Info & Machines", 0)
		addFunRow(hInfo, hInfoH, "ingame")

		local bVote, bVoteH = makeToggleBtn(funExtraList, "Voting Screen", 0, "voting", function()
			return state.votingEnabled
		end, function()
			state.votingEnabled = not state.votingEnabled
			fns.setVotingState(state.votingEnabled)
		end)
		addFunRow(bVote, bVoteH, "ingame")

		local bFin, bFinH = makeToggleBtn(funExtraList, "Finished Machines", 0, "finished", function()
			return state.finishedMachinesEnabled
		end, function()
			state.finishedMachinesEnabled = not state.finishedMachinesEnabled
			fns.setNumberInfoState("GeneratorsCompleted", state.finishedMachinesEnabled, state.finishedMachinesVal, "finished")
		end)
		addFunRow(bFin, bFinH, "ingame")

		local stFin, stFinH = makeStepper(funExtraList, "Finished", 0, 50, 1, state.finishedMachinesVal, 0, function(v)
			state.finishedMachinesVal = v
			if state.finishedMachinesEnabled then
				fns.setNumberInfoState("GeneratorsCompleted", true, state.finishedMachinesVal, "finished")
			end
		end)
		addFunRow(stFin, stFinH, "ingame")

		local bNeed, bNeedH = makeToggleBtn(funExtraList, "Needed Machines", 0, "needed", function()
			return state.neededMachinesEnabled
		end, function()
			state.neededMachinesEnabled = not state.neededMachinesEnabled
			fns.setNumberInfoState("RequiredGenerators", state.neededMachinesEnabled, state.neededMachinesVal, "needed")
		end)
		addFunRow(bNeed, bNeedH, "ingame")

		local stNeed, stNeedH = makeStepper(funExtraList, "Needed", 0, 50, 1, state.neededMachinesVal, 0, function(v)
			state.neededMachinesVal = v
			if state.neededMachinesEnabled then
				fns.setNumberInfoState("RequiredGenerators", true, state.neededMachinesVal, "needed")
			end
		end)
		addFunRow(stNeed, stNeedH, "ingame")

		local spHdr, spHdrH = makeMiniHdr(funExtraList, "Fake Item Spawner", 0)
		addFunRow(spHdr, spHdrH, "ingame")

		local itemDropBtn = Instance.new("TextButton")
		itemDropBtn.Size = UDim2.new(1, -12, 0, 28)
		itemDropBtn.Position = UDim2.fromOffset(6, 0)
		itemDropBtn.BackgroundColor3 = boxDark
		itemDropBtn.BackgroundTransparency = 0.25
		itemDropBtn.TextColor3 = textLight
		itemDropBtn.Font = Enum.Font.Code
		itemDropBtn.TextSize = 12
		itemDropBtn.Text = "Select Item   v"
		itemDropBtn.BorderSizePixel = 0
		itemDropBtn.AutoButtonColor = false
		itemDropBtn.Parent = funExtraList
		local itemDropStroke = addStroke(itemDropBtn)
		bindPressBounce(itemDropBtn, itemDropStroke)
		addFunRow(itemDropBtn, 34, "ingame")

		local itemDropList = Instance.new("ScrollingFrame")
		itemDropList.Size = UDim2.new(1, -12, 0, 0)
		itemDropList.Position = UDim2.fromOffset(6, 0)
		itemDropList.BackgroundColor3 = bgDark
		itemDropList.BackgroundTransparency = 0.08
		itemDropList.BorderSizePixel = 0
		itemDropList.ClipsDescendants = true
		itemDropList.ScrollBarThickness = 4
		itemDropList.ScrollBarImageColor3 = cyan
		itemDropList.CanvasSize = UDim2.fromOffset(0, 0)
		itemDropList.Visible = false
		itemDropList.ZIndex = 30
		itemDropList.Parent = funExtraList
		addStroke(itemDropList, cyan, 1)

		local spawnItemBtn = Instance.new("TextButton")
		spawnItemBtn.Size = UDim2.new(1, -12, 0, 28)
		spawnItemBtn.Position = UDim2.fromOffset(6, 0)
		spawnItemBtn.BackgroundColor3 = cyan
		spawnItemBtn.BackgroundTransparency = 0.15
		spawnItemBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
		spawnItemBtn.Font = Enum.Font.Code
		spawnItemBtn.TextSize = 12
		spawnItemBtn.Text = "Spawn Fake Item"
		spawnItemBtn.BorderSizePixel = 0
		spawnItemBtn.AutoButtonColor = false
		spawnItemBtn.Parent = funExtraList
		bindPressBounce(spawnItemBtn, nil)
		addFunRow(spawnItemBtn, 34, "ingame")

		local clearItemsBtn = Instance.new("TextButton")
		clearItemsBtn.Size = UDim2.new(1, -12, 0, 28)
		clearItemsBtn.Position = UDim2.fromOffset(6, 0)
		clearItemsBtn.BackgroundColor3 = boxDark
		clearItemsBtn.BackgroundTransparency = 0.35
		clearItemsBtn.TextColor3 = textLight
		clearItemsBtn.Font = Enum.Font.Code
		clearItemsBtn.TextSize = 12
		clearItemsBtn.Text = "Clear Fake Items"
		clearItemsBtn.BorderSizePixel = 0
		clearItemsBtn.AutoButtonColor = false
		clearItemsBtn.Parent = funExtraList
		local clearItemsStroke = addStroke(clearItemsBtn)
		bindPressBounce(clearItemsBtn, clearItemsStroke)
		addFunRow(clearItemsBtn, 34, "ingame")

		local function layoutFunRows(inGame)
			local curYByParent = {
				[funList] = 4,
				[funExtraList] = 4,
			}
			local voteBtnY, fakeVoteBaseY = 0, 0
			local slotBtnY, slotItemBtnY, applySlotBaseY, restoreSlotBaseY = 0, 0, 0, 0
			local dropBtnY, spawnBaseY, clearBaseY = 0, 0, 0

			for _, row in ipairs(funRows) do
				local show = (row.mode == "any") or (row.mode == "ingame" and inGame) or (row.mode == "lobby" and not inGame)
				row.inst.Visible = show
				if show then
					local p = row.inst.Parent
					local curY = curYByParent[p] or 4
					row.inst.Position = UDim2.fromOffset(6, curY)
					if row.inst == voteDropBtn then
						voteBtnY = curY
					elseif row.inst == fakeVoteBtn then
						fakeVoteBaseY = curY
					elseif row.inst == slotDropBtn then
						slotBtnY = curY
					elseif row.inst == slotItemDropBtn then
						slotItemBtnY = curY
					elseif row.inst == applySlotBtn then
						applySlotBaseY = curY
					elseif row.inst == restoreSlotBtn then
						restoreSlotBaseY = curY
					elseif row.inst == itemDropBtn then
						dropBtnY = curY
					elseif row.inst == spawnItemBtn then
						spawnBaseY = curY
					elseif row.inst == clearItemsBtn then
						clearBaseY = curY
					end
					curYByParent[p] = curY + row.height
				end
			end

			local voteListH = state.voteDropOpen and math.min(#state.voteChoices * 26, 110) or 0
			voteDropList.Position = UDim2.fromOffset(6, voteBtnY + 30)
			fakeVoteBtn.Position = UDim2.fromOffset(6, fakeVoteBaseY + (state.voteDropOpen and (voteListH + 4) or 0))

			local slotListH = (inGame and state.slotDropOpen) and math.min(#state.slotChoices * 26, 82) or 0
			local slotItemListH = (inGame and state.slotItemDropOpen) and math.min(#state.slotItemOpts * 26, 110) or 0
			slotDropList.Position = UDim2.fromOffset(6, slotBtnY + 30)
			slotItemDropBtn.Position = UDim2.fromOffset(6, slotItemBtnY + slotListH)
			slotItemDropList.Position = UDim2.fromOffset(6, slotItemBtnY + slotListH + 30)
			applySlotBtn.Position = UDim2.fromOffset(6, applySlotBaseY + slotListH + slotItemListH)
			restoreSlotBtn.Position = UDim2.fromOffset(6, restoreSlotBaseY + slotListH + slotItemListH)

			itemDropList.Position = UDim2.fromOffset(6, dropBtnY + 30)
			local fakeVisH = (inGame and state.itemDropOpen) and math.min(#state.fakeItemOpts * 26, 110) or 0
			spawnItemBtn.Position = UDim2.fromOffset(6, spawnBaseY + ((inGame and state.itemDropOpen) and (fakeVisH + 4) or 0))
			clearItemsBtn.Position = UDim2.fromOffset(6, clearBaseY + ((inGame and state.itemDropOpen) and (fakeVisH + 4) or 0))
		end

		setVoteDropOpen = function(v)
			state.voteDropOpen = v
			voteDropBtn.Text = (state.pickedVoteChar or "Dessa") .. (v and "   ^" or "   v")
			local totalH = #state.voteChoices * 26
			local visH = math.min(totalH, 110)
			if v then
				voteDropList.CanvasSize = UDim2.fromOffset(0, totalH)
				voteDropList.Visible = true
				voteDropList.Size = UDim2.new(1, -12, 0, 0)
				TweenService:Create(voteDropList, tFast, { Size = UDim2.new(1, -12, 0, visH) }):Play()
			else
				local tw = TweenService:Create(voteDropList, tFast, { Size = UDim2.new(1, -12, 0, 0) })
				tw:Play()
				tw.Completed:Connect(function()
					if not state.voteDropOpen then
						voteDropList.Visible = false
					end
				end)
			end
			layoutFunRows(fns.isInGame())
		end

		for idx, cName in ipairs(state.voteChoices) do
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(1, 0, 0, 26)
			b.Position = UDim2.fromOffset(0, (idx - 1) * 26)
			b.BackgroundColor3 = boxDark
			b.BackgroundTransparency = 0.2
			b.TextColor3 = textLight
			b.Font = Enum.Font.Code
			b.TextSize = 12
			b.Text = cName
			b.BorderSizePixel = 0
			b.AutoButtonColor = false
			b.ZIndex = 33
			b.Parent = voteDropList
			b.MouseEnter:Connect(function()
				TweenService:Create(b, tFast, { BackgroundColor3 = cyan, BackgroundTransparency = 0.15, TextColor3 = Color3.fromRGB(0, 0, 0) }):Play()
			end)
			b.MouseLeave:Connect(function()
				TweenService:Create(b, tFast, { BackgroundColor3 = boxDark, BackgroundTransparency = 0.2, TextColor3 = textLight }):Play()
			end)
			b.MouseButton1Click:Connect(function()
				state.pickedVoteChar = cName
				setVoteDropOpen(false)
			end)
		end

		voteDropBtn.MouseButton1Click:Connect(function()
			setVoteDropOpen(not state.voteDropOpen)
		end)
		fakeVoteBtn.MouseButton1Click:Connect(function()
			fns.triggerFakeVote(state.pickedVoteChar)
		end)
		state.uiHooks.setVoteDropOpen = setVoteDropOpen

		setSlotDropOpen = function(v)
			state.slotDropOpen = v
			if v and state.slotItemDropOpen then
				state.slotItemDropOpen = false
				slotItemDropList.Visible = false
				slotItemDropList.Size = UDim2.new(1, -12, 0, 0)
			end
			slotDropBtn.Text = state.pickedSlotName .. (v and "   ^" or "   v")
			local totalH = #state.slotChoices * 26
			local visH = math.min(totalH, 82)
			if v then
				slotDropList.CanvasSize = UDim2.fromOffset(0, totalH)
				slotDropList.Visible = true
				slotDropList.Size = UDim2.new(1, -12, 0, 0)
				TweenService:Create(slotDropList, tFast, { Size = UDim2.new(1, -12, 0, visH) }):Play()
			else
				local tw = TweenService:Create(slotDropList, tFast, { Size = UDim2.new(1, -12, 0, 0) })
				tw:Play()
				tw.Completed:Connect(function()
					if not state.slotDropOpen then
						slotDropList.Visible = false
					end
				end)
			end
			layoutFunRows(fns.isInGame())
		end

		setSlotItemDropOpen = function(v)
			state.slotItemDropOpen = v
			if v and state.slotDropOpen then
				state.slotDropOpen = false
				slotDropList.Visible = false
				slotDropList.Size = UDim2.new(1, -12, 0, 0)
			end
			slotItemDropBtn.Text = (state.pickedSlotItem or "Select Slot Item") .. (v and "   ^" or "   v")
			local totalH = #state.slotItemOpts * 26
			local visH = math.min(totalH, 110)
			if v then
				slotItemDropList.CanvasSize = UDim2.fromOffset(0, totalH)
				slotItemDropList.Visible = true
				slotItemDropList.Size = UDim2.new(1, -12, 0, 0)
				TweenService:Create(slotItemDropList, tFast, { Size = UDim2.new(1, -12, 0, visH) }):Play()
			else
				local tw = TweenService:Create(slotItemDropList, tFast, { Size = UDim2.new(1, -12, 0, 0) })
				tw:Play()
				tw.Completed:Connect(function()
					if not state.slotItemDropOpen then
						slotItemDropList.Visible = false
					end
				end)
			end
			layoutFunRows(fns.isInGame())
		end

		refreshSlotItemDropdown = function()
			for _, ch in ipairs(slotItemDropList:GetChildren()) do
				if ch:IsA("TextButton") then
					ch:Destroy()
				end
			end
			state.slotItemOpts = fns.getSlotItemNameOptions()
			state.pickedSlotItem = state.slotItemOpts[1]
			slotItemDropBtn.Text = (state.pickedSlotItem or "No Items") .. (state.slotItemDropOpen and "   ^" or "   v")
			for idx, itemName in ipairs(state.slotItemOpts) do
				local b = Instance.new("TextButton")
				b.Size = UDim2.new(1, 0, 0, 26)
				b.Position = UDim2.fromOffset(0, (idx - 1) * 26)
				b.BackgroundColor3 = boxDark
				b.BackgroundTransparency = 0.2
				b.TextColor3 = textLight
				b.Font = Enum.Font.Code
				b.TextSize = 12
				b.Text = itemName
				b.BorderSizePixel = 0
				b.AutoButtonColor = false
				b.ZIndex = 34
				b.Parent = slotItemDropList
				b.MouseEnter:Connect(function()
					TweenService:Create(b, tFast, { BackgroundColor3 = cyan, BackgroundTransparency = 0.15, TextColor3 = Color3.fromRGB(0, 0, 0) }):Play()
				end)
				b.MouseLeave:Connect(function()
					TweenService:Create(b, tFast, { BackgroundColor3 = boxDark, BackgroundTransparency = 0.2, TextColor3 = textLight }):Play()
				end)
				b.MouseButton1Click:Connect(function()
					state.pickedSlotItem = itemName
					setSlotItemDropOpen(false)
				end)
			end
		end

		for idx, sName in ipairs(state.slotChoices) do
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(1, 0, 0, 26)
			b.Position = UDim2.fromOffset(0, (idx - 1) * 26)
			b.BackgroundColor3 = boxDark
			b.BackgroundTransparency = 0.2
			b.TextColor3 = textLight
			b.Font = Enum.Font.Code
			b.TextSize = 12
			b.Text = sName
			b.BorderSizePixel = 0
			b.AutoButtonColor = false
			b.ZIndex = 33
			b.Parent = slotDropList
			b.MouseEnter:Connect(function()
				TweenService:Create(b, tFast, { BackgroundColor3 = cyan, BackgroundTransparency = 0.15, TextColor3 = Color3.fromRGB(0, 0, 0) }):Play()
			end)
			b.MouseLeave:Connect(function()
				TweenService:Create(b, tFast, { BackgroundColor3 = boxDark, BackgroundTransparency = 0.2, TextColor3 = textLight }):Play()
			end)
			b.MouseButton1Click:Connect(function()
				state.pickedSlotName = sName
				setSlotDropOpen(false)
			end)
		end

		refreshSlotItemDropdown()

		slotDropBtn.MouseButton1Click:Connect(function()
			setSlotDropOpen(not state.slotDropOpen)
		end)
		slotItemDropBtn.MouseButton1Click:Connect(function()
			refreshSlotItemDropdown()
			setSlotItemDropOpen(not state.slotItemDropOpen)
		end)
		applySlotBtn.MouseButton1Click:Connect(function()
			if not fns.isInGame() then
				return
			end
			if not state.pickedSlotItem then
				refreshSlotItemDropdown()
			end
			if state.pickedSlotItem then
				fns.applySlotOverride(state.pickedSlotName, state.pickedSlotItem)
			end
		end)
		restoreSlotBtn.MouseButton1Click:Connect(function()
			if not fns.isInGame() then
				return
			end
			fns.restoreSlotOverride(state.pickedSlotName)
		end)

		setItemDropOpen = function(v)
			state.itemDropOpen = v
			itemDropBtn.Text = (state.pickedFakeItem and state.pickedFakeItem.name or "Select Item") .. (v and "   ^" or "   v")
			local totalH = #state.fakeItemOpts * 26
			local visH = math.min(totalH, 110)
			local baseSpawnY = itemDropBtn.Position.Y.Offset + 34
			local baseClearY = baseSpawnY + 34
			if v then
				itemDropList.CanvasSize = UDim2.fromOffset(0, totalH)
				itemDropList.Visible = true
				itemDropList.Size = UDim2.new(1, -12, 0, 0)
				TweenService:Create(itemDropList, tFast, { Size = UDim2.new(1, -12, 0, visH) }):Play()
				TweenService:Create(spawnItemBtn, tFast, { Position = UDim2.fromOffset(6, baseSpawnY + visH + 4) }):Play()
				TweenService:Create(clearItemsBtn, tFast, { Position = UDim2.fromOffset(6, baseClearY + visH + 4) }):Play()
			else
				local tw = TweenService:Create(itemDropList, tFast, { Size = UDim2.new(1, -12, 0, 0) })
				TweenService:Create(spawnItemBtn, tFast, { Position = UDim2.fromOffset(6, baseSpawnY) }):Play()
				TweenService:Create(clearItemsBtn, tFast, { Position = UDim2.fromOffset(6, baseClearY) }):Play()
				tw:Play()
				tw.Completed:Connect(function()
					if not state.itemDropOpen then
						itemDropList.Visible = false
					end
				end)
			end
			layoutFunRows(fns.isInGame())
		end

		refreshItemDropdown = function()
			for _, ch in ipairs(itemDropList:GetChildren()) do
				if ch:IsA("TextButton") then
					ch:Destroy()
				end
			end
			state.fakeItemOpts = fns.getItemTemplates()
			state.pickedFakeItem = state.fakeItemOpts[1]
			itemDropBtn.Text = (state.pickedFakeItem and state.pickedFakeItem.name or "No Items") .. (state.itemDropOpen and "   ^" or "   v")
			for idx, opt in ipairs(state.fakeItemOpts) do
				local b = Instance.new("TextButton")
				b.Size = UDim2.new(1, 0, 0, 26)
				b.Position = UDim2.fromOffset(0, (idx - 1) * 26)
				b.BackgroundColor3 = boxDark
				b.BackgroundTransparency = 0.2
				b.TextColor3 = textLight
				b.Font = Enum.Font.Code
				b.TextSize = 12
				b.Text = opt.name
				b.BorderSizePixel = 0
				b.AutoButtonColor = false
				b.ZIndex = 31
				b.Parent = itemDropList
				b.MouseEnter:Connect(function()
					TweenService:Create(b, tFast, { BackgroundColor3 = cyan, BackgroundTransparency = 0.15, TextColor3 = Color3.fromRGB(0, 0, 0) }):Play()
				end)
				b.MouseLeave:Connect(function()
					TweenService:Create(b, tFast, { BackgroundColor3 = boxDark, BackgroundTransparency = 0.2, TextColor3 = textLight }):Play()
				end)
				b.MouseButton1Click:Connect(function()
					state.pickedFakeItem = opt
					setItemDropOpen(false)
				end)
			end
		end

		state.uiHooks.setItemDropOpen = setItemDropOpen
		state.uiHooks.refreshItemDropdown = refreshItemDropdown
		state.uiHooks.setSlotDropOpen = setSlotDropOpen
		state.uiHooks.setSlotItemDropOpen = setSlotItemDropOpen
		state.uiHooks.refreshSlotItemDropdown = refreshSlotItemDropdown

		itemDropBtn.MouseButton1Click:Connect(function()
			refreshItemDropdown()
			setItemDropOpen(not state.itemDropOpen)
		end)
		spawnItemBtn.MouseButton1Click:Connect(function()
			if #state.fakeItemOpts == 0 then
				refreshItemDropdown()
			end
			fns.spawnFakeItem(state.pickedFakeItem)
		end)
		clearItemsBtn.MouseButton1Click:Connect(function()
			fns.clearFakeItems()
		end)

		table.insert(state.contextCallbacks, function(inGame)
			if not inGame then
				if state.itemDropOpen then
					setItemDropOpen(false)
				end
				if state.slotDropOpen then
					setSlotDropOpen(false)
				end
				if state.slotItemDropOpen then
					setSlotItemDropOpen(false)
				end
			else
				refreshItemDropdown()
				refreshSlotItemDropdown()
			end
			layoutFunRows(inGame)
		end)
	end

	-- SKINS TAB: Left = Lobby / Both, Right = In-Game
	do
		local _, skinList = makeSectionBox(skinsPage, "Lobby / Both", leftX, 10, colW, secH)
		local _, skinExtraList = makeSectionBox(skinsPage, "In-Game", rightX, 10, colW, secH)

		local skinRows = {}
		local function addSkinRow(inst, height)
			table.insert(skinRows, { inst = inst, height = height })
		end

		local hSkins, hSkinsH = makeMiniHdr(skinList, "Available Skins", 4)
		addSkinRow(hSkins, hSkinsH)

		for _, s in ipairs(state.skins) do
			local b, bH = makeToggleBtn(skinList, s.name, 0, nil, function()
				return state.currSkin == s.name
			end, function()
				fns.toggleSkin(s)
			end)
			state.skinBtns[s.name] = b
			addSkinRow(b, bH)
		end

		local hFakeSkins, hFakeSkinsH = makeMiniHdr(skinList, "Fake Skins (Vintage)", 0)
		addSkinRow(hFakeSkins, hFakeSkinsH)

		local fsDropBtn = Instance.new("TextButton")
		fsDropBtn.Size = UDim2.new(1, -12, 0, 28)
		fsDropBtn.Position = UDim2.fromOffset(6, 0)
		fsDropBtn.BackgroundColor3 = boxDark
		fsDropBtn.BackgroundTransparency = 0.25
		fsDropBtn.TextColor3 = textLight
		fsDropBtn.Font = Enum.Font.Code
		fsDropBtn.TextSize = 12
		fsDropBtn.Text = "No Vintage Skins   v"
		fsDropBtn.BorderSizePixel = 0
		fsDropBtn.AutoButtonColor = false
		fsDropBtn.Parent = skinList
		local fsDropStroke = addStroke(fsDropBtn)
		bindPressBounce(fsDropBtn, fsDropStroke)
		addSkinRow(fsDropBtn, 34)

		local fsDropList = Instance.new("ScrollingFrame")
		fsDropList.Size = UDim2.new(1, -12, 0, 0)
		fsDropList.Position = UDim2.fromOffset(6, 0)
		fsDropList.BackgroundColor3 = bgDark
		fsDropList.BackgroundTransparency = 0.08
		fsDropList.BorderSizePixel = 0
		fsDropList.ClipsDescendants = true
		fsDropList.ScrollBarThickness = 4
		fsDropList.ScrollBarImageColor3 = cyan
		fsDropList.CanvasSize = UDim2.fromOffset(0, 0)
		fsDropList.Visible = false
		fsDropList.ZIndex = 30
		fsDropList.Parent = skinList
		addStroke(fsDropList, cyan, 1)

		local fsToggleBtn = Instance.new("TextButton")
		fsToggleBtn.Size = UDim2.new(1, -12, 0, 28)
		fsToggleBtn.Position = UDim2.fromOffset(6, 0)
		fsToggleBtn.BackgroundColor3 = boxDark
		fsToggleBtn.BackgroundTransparency = 0.35
		fsToggleBtn.TextColor3 = textLight
		fsToggleBtn.Font = Enum.Font.Code
		fsToggleBtn.TextSize = 12
		fsToggleBtn.Text = "Apply Fake Skin  [OFF]"
		fsToggleBtn.BorderSizePixel = 0
		fsToggleBtn.AutoButtonColor = false
		fsToggleBtn.Parent = skinList
		local fsToggleStroke = addStroke(fsToggleBtn)
		bindPressBounce(fsToggleBtn, fsToggleStroke)
		addSkinRow(fsToggleBtn, 34)

		local nameHdr, nameHdrH = makeMiniHdr(skinList, "Name Changer", 0)
		addSkinRow(nameHdr, nameHdrH)

		local nameInput, nameInputH = makeInputBox(skinList, "Custom DisplayName...", 0, function(txt)
			state.customNameText = txt
			if state.nameOverrideActive then
				fns.applyNameTagOverrides(lp.Character)
			end
		end)
		addSkinRow(nameInput, nameInputH)

		local userInput, userInputH = makeInputBox(skinList, "Custom @UserName...", 0, function(txt)
			state.customUsernameText = txt
			if state.nameOverrideActive then
				fns.applyNameTagOverrides(lp.Character)
			end
		end)
		addSkinRow(userInput, userInputH)

		local bApplyName, bApplyNameH = makeToggleBtn(skinList, "Name Changer", 0, "name_changer", function()
			return state.nameOverrideActive
		end, function()
			state.nameOverrideActive = not state.nameOverrideActive
			if state.nameOverrideActive then
				fns.applyNameTagOverrides(lp.Character)
			else
				fns.restoreNameTagOverrides(lp.Character)
			end
		end)
		addSkinRow(bApplyName, bApplyNameH)

		local bRstNameTag, bRstNameTagH = makeActionBtn(skinList, "Restore Name", 0, function()
			state.nameOverrideActive = false
			fns.restoreNameTagOverrides(lp.Character)
			if state.refreshes.name_changer then
				state.refreshes.name_changer()
			end
		end)
		addSkinRow(bRstNameTag, bRstNameTagH)

		local titleHdr, titleHdrH = makeMiniHdr(skinList, "Fake Title Selector", 0)
		addSkinRow(titleHdr, titleHdrH)

		local titleDropBtn = Instance.new("TextButton")
		titleDropBtn.Size = UDim2.new(1, -12, 0, 28)
		titleDropBtn.Position = UDim2.fromOffset(6, 0)
		titleDropBtn.BackgroundColor3 = boxDark
		titleDropBtn.BackgroundTransparency = 0.25
		titleDropBtn.TextColor3 = textLight
		titleDropBtn.Font = Enum.Font.Code
		titleDropBtn.TextSize = 12
		titleDropBtn.Text = "Select Title   v"
		titleDropBtn.BorderSizePixel = 0
		titleDropBtn.AutoButtonColor = false
		titleDropBtn.Parent = skinList
		local titleDropStroke = addStroke(titleDropBtn)
		bindPressBounce(titleDropBtn, titleDropStroke)
		addSkinRow(titleDropBtn, 34)

		local titleDropList = Instance.new("ScrollingFrame")
		titleDropList.Size = UDim2.new(1, -12, 0, 0)
		titleDropList.Position = UDim2.fromOffset(6, 0)
		titleDropList.BackgroundColor3 = bgDark
		titleDropList.BackgroundTransparency = 0.08
		titleDropList.BorderSizePixel = 0
		titleDropList.ClipsDescendants = true
		titleDropList.ScrollBarThickness = 4
		titleDropList.ScrollBarImageColor3 = cyan
		titleDropList.CanvasSize = UDim2.fromOffset(0, 0)
		titleDropList.Visible = false
		titleDropList.ZIndex = 32
		titleDropList.Parent = skinList
		addStroke(titleDropList, cyan, 1)

		local changeTitleBtn = Instance.new("TextButton")
		changeTitleBtn.Size = UDim2.new(1, -12, 0, 28)
		changeTitleBtn.Position = UDim2.fromOffset(6, 0)
		changeTitleBtn.BackgroundColor3 = cyan
		changeTitleBtn.BackgroundTransparency = 0.15
		changeTitleBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
		changeTitleBtn.Font = Enum.Font.Code
		changeTitleBtn.TextSize = 12
		changeTitleBtn.Text = "Change Title"
		changeTitleBtn.BorderSizePixel = 0
		changeTitleBtn.AutoButtonColor = false
		changeTitleBtn.Parent = skinList
		bindPressBounce(changeTitleBtn, nil)
		addSkinRow(changeTitleBtn, 34)

		local hTwisted, hTwistedH = makeMiniHdr(skinExtraList, "Twisted Animations", 4)
		addSkinRow(hTwisted, hTwistedH)

		local twDropBtn = Instance.new("TextButton")
		twDropBtn.Size = UDim2.new(1, -12, 0, 28)
		twDropBtn.Position = UDim2.fromOffset(6, 0)
		twDropBtn.BackgroundColor3 = boxDark
		twDropBtn.BackgroundTransparency = 0.25
		twDropBtn.TextColor3 = textLight
		twDropBtn.Font = Enum.Font.Code
		twDropBtn.TextSize = 12
		twDropBtn.Text = (state.pickedTwistedPack and state.pickedTwistedPack.name or "Twisted Animations") .. "   v"
		twDropBtn.BorderSizePixel = 0
		twDropBtn.AutoButtonColor = false
		twDropBtn.Parent = skinExtraList
		local twDropStroke = addStroke(twDropBtn)
		bindPressBounce(twDropBtn, twDropStroke)
		addSkinRow(twDropBtn, 34)

		local twDropList = Instance.new("ScrollingFrame")
		twDropList.Size = UDim2.new(1, -12, 0, 0)
		twDropList.Position = UDim2.fromOffset(6, 0)
		twDropList.BackgroundColor3 = bgDark
		twDropList.BackgroundTransparency = 0.08
		twDropList.BorderSizePixel = 0
		twDropList.ClipsDescendants = true
		twDropList.ScrollBarThickness = 4
		twDropList.ScrollBarImageColor3 = cyan
		twDropList.CanvasSize = UDim2.fromOffset(0, 0)
		twDropList.Visible = false
		twDropList.ZIndex = 28
		twDropList.Parent = skinExtraList
		addStroke(twDropList, cyan, 1)

		local twToggleBtn = Instance.new("TextButton")
		twToggleBtn.Size = UDim2.new(1, -12, 0, 28)
		twToggleBtn.Position = UDim2.fromOffset(6, 0)
		twToggleBtn.BackgroundColor3 = boxDark
		twToggleBtn.BackgroundTransparency = 0.35
		twToggleBtn.TextColor3 = textLight
		twToggleBtn.Font = Enum.Font.Code
		twToggleBtn.TextSize = 12
		twToggleBtn.Text = "Twisted Animations  [OFF]"
		twToggleBtn.BorderSizePixel = 0
		twToggleBtn.AutoButtonColor = false
		twToggleBtn.Parent = skinExtraList
		local twToggleStroke = addStroke(twToggleBtn)
		bindPressBounce(twToggleBtn, twToggleStroke)
		addSkinRow(twToggleBtn, 34)

		local hHead, hHeadH = makeMiniHdr(skinExtraList, "Head Texture Swapper", 0)
		addSkinRow(hHead, hHeadH)

		for _, texInfo in ipairs({
			{ key = "NormalTexture", label = "Use NormalTexture" },
			{ key = "BlinkTexture", label = "Use BlinkTexture" },
			{ key = "HurtTexture", label = "Use HurtTexture" },
		}) do
			local b, bH = makeActionBtn(skinExtraList, texInfo.label, 0, function()
				fns.applySelectedHeadTexture(texInfo.key)
			end)
			addSkinRow(b, bH)
		end

		local bRstHead, bRstHeadH = makeActionBtn(skinExtraList, "Restore Head Texture", 0, function()
			fns.restoreHeadTexture(lp.Character)
		end)
		addSkinRow(bRstHead, bRstHeadH)

		local function layoutSkinRows()
			local curYByParent = {
				[skinList] = 4,
				[skinExtraList] = 4,
			}
			local fsDropY, fsToggleBaseY, titleDropY, changeTitleBaseY = 0, 0, 0, 0
			local twDropY, twToggleBaseY = 0, 0

			for _, row in ipairs(skinRows) do
				local p = row.inst.Parent
				local curY = curYByParent[p] or 4
				row.inst.Position = UDim2.fromOffset(6, curY)
				if row.inst == fsDropBtn then
					fsDropY = curY
				elseif row.inst == fsToggleBtn then
					fsToggleBaseY = curY
				elseif row.inst == titleDropBtn then
					titleDropY = curY
				elseif row.inst == changeTitleBtn then
					changeTitleBaseY = curY
				elseif row.inst == twDropBtn then
					twDropY = curY
				elseif row.inst == twToggleBtn then
					twToggleBaseY = curY
				end
				curYByParent[p] = curY + row.height
			end

			local fsShift = state.fakeSkinDropOpen and (math.min(#state.fakeSkinOpts * 26, 130) + 4) or 0
			fsDropList.Position = UDim2.fromOffset(6, fsDropY + 30)
			fsToggleBtn.Position = UDim2.fromOffset(6, fsToggleBaseY + fsShift)

			local titleShift = state.titleDropOpen and (math.min(#state.titleOpts * 26, 130) + 4) or 0
			titleDropList.Position = UDim2.fromOffset(6, titleDropY + fsShift + 30)
			changeTitleBtn.Position = UDim2.fromOffset(6, changeTitleBaseY + fsShift + titleShift)

			for _, row in ipairs(skinRows) do
				if row.inst.Parent == skinList and row.inst ~= fsDropBtn and row.inst ~= fsToggleBtn and row.inst ~= titleDropBtn and row.inst ~= changeTitleBtn then
					local baseY = row.inst.Position.Y.Offset
					if baseY > fsToggleBaseY and baseY < titleDropY then
						row.inst.Position = UDim2.fromOffset(6, baseY + fsShift)
					elseif baseY > changeTitleBaseY then
						row.inst.Position = UDim2.fromOffset(6, baseY + fsShift + titleShift)
					end
				end
			end

			local twVisH = state.twistedDropOpen and math.min(#state.twistedAnimPacks * 26, 130) or 0
			twDropList.Position = UDim2.fromOffset(6, twDropY + 30)
			twToggleBtn.Position = UDim2.fromOffset(6, twToggleBaseY + twVisH + (state.twistedDropOpen and 4 or 0))

			local afterTwShift = twVisH + (state.twistedDropOpen and 4 or 0)
			for _, row in ipairs(skinRows) do
				if row.inst.Parent == skinExtraList and row.inst ~= twDropBtn and row.inst ~= twToggleBtn then
					local baseY = row.inst.Position.Y.Offset
					if baseY > twToggleBaseY then
						row.inst.Position = UDim2.fromOffset(6, baseY + afterTwShift)
					end
				end
			end
		end

		setTitleDropOpen = function(v)
			state.titleDropOpen = v
			titleDropBtn.Text = (state.pickedTitle and state.pickedTitle.name or "Select Title") .. (v and "   ^" or "   v")
			local totalH = #state.titleOpts * 26
			local visH = math.min(totalH, 130)
			if v then
				titleDropList.CanvasSize = UDim2.fromOffset(0, totalH)
				titleDropList.Visible = true
				titleDropList.Size = UDim2.new(1, -12, 0, 0)
				TweenService:Create(titleDropList, tFast, { Size = UDim2.new(1, -12, 0, visH) }):Play()
			else
				local tw = TweenService:Create(titleDropList, tFast, { Size = UDim2.new(1, -12, 0, 0) })
				tw:Play()
				tw.Completed:Connect(function()
					if not state.titleDropOpen then
						titleDropList.Visible = false
					end
				end)
			end
			layoutSkinRows()
		end

		rebuildTitleDropdown = function()
			for _, ch in ipairs(titleDropList:GetChildren()) do
				if ch:IsA("TextButton") then
					ch:Destroy()
				end
			end
			state.titleOpts = fns.getTitleOptions()
			local matched = nil
			if state.pickedTitle then
				for _, opt in ipairs(state.titleOpts) do
					if opt.id == state.pickedTitle.id or opt.name == state.pickedTitle.name then
						matched = opt
						break
					end
				end
			end
			state.pickedTitle = matched or state.titleOpts[1]
			titleDropBtn.Text = (state.pickedTitle and state.pickedTitle.name or "No Titles Found") .. (state.titleDropOpen and "   ^" or "   v")

			for idx, opt in ipairs(state.titleOpts) do
				local b = Instance.new("TextButton")
				b.Size = UDim2.new(1, 0, 0, 26)
				b.Position = UDim2.fromOffset(0, (idx - 1) * 26)
				b.BackgroundColor3 = boxDark
				b.BackgroundTransparency = 0.2
				b.TextColor3 = textLight
				b.Font = Enum.Font.Code
				b.TextSize = 12
				b.Text = opt.name
				b.BorderSizePixel = 0
				b.AutoButtonColor = false
				b.ZIndex = 33
				b.Parent = titleDropList
				b.MouseEnter:Connect(function()
					TweenService:Create(b, tFast, { BackgroundColor3 = cyan, BackgroundTransparency = 0.15, TextColor3 = Color3.fromRGB(0, 0, 0) }):Play()
				end)
				b.MouseLeave:Connect(function()
					TweenService:Create(b, tFast, { BackgroundColor3 = boxDark, BackgroundTransparency = 0.2, TextColor3 = textLight }):Play()
				end)
				b.MouseButton1Click:Connect(function()
					state.pickedTitle = opt
					setTitleDropOpen(false)
				end)
			end
			layoutSkinRows()
		end

		state.uiHooks.syncFakeSkinToggleUi = function()
			local picked = state.pickedFakeSkin
			local isActive = picked ~= nil and state.currSkin == picked.name
			fsToggleBtn.Text = "Apply Fake Skin" .. (isActive and "  [ON]" or "  [OFF]")
			TweenService:Create(fsToggleBtn, tFast, {
				BackgroundColor3 = isActive and cyan or boxDark,
				BackgroundTransparency = isActive and 0.15 or 0.35,
				TextColor3 = isActive and Color3.fromRGB(0, 0, 0) or textLight,
			}):Play()
		end

		setFakeSkinDropOpen = function(v)
			state.fakeSkinDropOpen = v
			fsDropBtn.Text = (state.pickedFakeSkin and state.pickedFakeSkin.name or "No Vintage Skins") .. (v and "   ^" or "   v")
			local totalH = #state.fakeSkinOpts * 26
			local visH = math.min(totalH, 130)
			if v then
				fsDropList.CanvasSize = UDim2.fromOffset(0, totalH)
				fsDropList.Visible = true
				fsDropList.Size = UDim2.new(1, -12, 0, 0)
				TweenService:Create(fsDropList, tFast, { Size = UDim2.new(1, -12, 0, visH) }):Play()
			else
				local tw = TweenService:Create(fsDropList, tFast, { Size = UDim2.new(1, -12, 0, 0) })
				tw:Play()
				tw.Completed:Connect(function()
					if not state.fakeSkinDropOpen then
						fsDropList.Visible = false
					end
				end)
			end
			layoutSkinRows()
		end

		rebuildFakeSkinDropdown = function()
			for _, ch in ipairs(fsDropList:GetChildren()) do
				if ch:IsA("TextButton") then
					ch:Destroy()
				end
			end
			state.fakeSkinOpts = fns.getFakeSkinOptionsForChar(lp.Character)
			local matched = nil
			if state.pickedFakeSkin then
				for _, opt in ipairs(state.fakeSkinOpts) do
					if opt.name == state.pickedFakeSkin.name then
						matched = opt
						break
					end
				end
			end
			state.pickedFakeSkin = matched or state.fakeSkinOpts[1]
			fsDropBtn.Text = (state.pickedFakeSkin and state.pickedFakeSkin.name or "No Vintage Skins") .. (state.fakeSkinDropOpen and "   ^" or "   v")

			for idx, pack in ipairs(state.fakeSkinOpts) do
				local opt = Instance.new("TextButton")
				opt.Size = UDim2.new(1, 0, 0, 26)
				opt.Position = UDim2.fromOffset(0, (idx - 1) * 26)
				opt.BackgroundColor3 = boxDark
				opt.BackgroundTransparency = 0.2
				opt.TextColor3 = textLight
				opt.Font = Enum.Font.Code
				opt.TextSize = 12
				opt.Text = pack.name
				opt.BorderSizePixel = 0
				opt.AutoButtonColor = false
				opt.ZIndex = 31
				opt.Parent = fsDropList
				opt.MouseEnter:Connect(function()
					TweenService:Create(opt, tFast, { BackgroundColor3 = cyan, BackgroundTransparency = 0.15, TextColor3 = Color3.fromRGB(0, 0, 0) }):Play()
				end)
				opt.MouseLeave:Connect(function()
					TweenService:Create(opt, tFast, { BackgroundColor3 = boxDark, BackgroundTransparency = 0.2, TextColor3 = textLight }):Play()
				end)
				opt.MouseButton1Click:Connect(function()
					local prevPack = state.pickedFakeSkin
					state.pickedFakeSkin = pack
					setFakeSkinDropOpen(false)
					if prevPack and state.currSkin == prevPack.name and prevPack.name ~= pack.name then
						local char = lp.Character
						if char then
							fns.applyState(char, prevPack, false)
							state.currSkin = nil
							fns.saveOrigs(char)
							fns.applyState(char, pack, true)
							state.currSkin = pack.name
							state.activeFakeSkin = pack
						end
					end
					fns.syncSkinBtns()
				end)
			end
			if state.uiHooks.syncFakeSkinToggleUi then
				state.uiHooks.syncFakeSkinToggleUi()
			end
			layoutSkinRows()
		end

		state.uiHooks.syncTwistedToggleUi = function()
			local picked = state.pickedTwistedPack
			local isActive = picked ~= nil and state.currSkin == picked.name
			twToggleBtn.Text = "Twisted Animations" .. (isActive and "  [ON]" or "  [OFF]")
			TweenService:Create(twToggleBtn, tFast, {
				BackgroundColor3 = isActive and cyan or boxDark,
				BackgroundTransparency = isActive and 0.15 or 0.35,
				TextColor3 = isActive and Color3.fromRGB(0, 0, 0) or textLight,
			}):Play()
		end

		setTwistedDropOpen = function(v)
			state.twistedDropOpen = v
			twDropBtn.Text = (state.pickedTwistedPack and state.pickedTwistedPack.name or "Twisted Animations") .. (v and "   ^" or "   v")
			local totalH = #state.twistedAnimPacks * 26
			local visH = math.min(totalH, 130)
			if v then
				twDropList.CanvasSize = UDim2.fromOffset(0, totalH)
				twDropList.Visible = true
				twDropList.Size = UDim2.new(1, -12, 0, 0)
				TweenService:Create(twDropList, tFast, { Size = UDim2.new(1, -12, 0, visH) }):Play()
			else
				local tw = TweenService:Create(twDropList, tFast, { Size = UDim2.new(1, -12, 0, 0) })
				tw:Play()
				tw.Completed:Connect(function()
					if not state.twistedDropOpen then
						twDropList.Visible = false
					end
				end)
			end
			layoutSkinRows()
		end

		state.uiHooks.setTwistedDropOpen = setTwistedDropOpen
		state.uiHooks.setFakeSkinDropOpen = setFakeSkinDropOpen
		state.uiHooks.rebuildFakeSkinDropdown = rebuildFakeSkinDropdown
		state.uiHooks.setTitleDropOpen = setTitleDropOpen
		state.uiHooks.rebuildTitleDropdown = rebuildTitleDropdown

		titleDropBtn.MouseButton1Click:Connect(function()
			rebuildTitleDropdown()
			setTitleDropOpen(not state.titleDropOpen)
		end)
		changeTitleBtn.MouseButton1Click:Connect(function()
			if not state.pickedTitle then
				rebuildTitleDropdown()
			end
			if state.pickedTitle then
				fns.applyFakeTitle(state.pickedTitle, lp.Character)
			end
		end)

		fsDropBtn.MouseButton1Click:Connect(function()
			rebuildFakeSkinDropdown()
			setFakeSkinDropOpen(not state.fakeSkinDropOpen)
		end)

		fsToggleBtn.MouseButton1Click:Connect(function()
			if not state.pickedFakeSkin then
				rebuildFakeSkinDropdown()
			end
			if state.pickedFakeSkin then
				fns.toggleSkin(state.pickedFakeSkin)
			end
		end)

		for idx, pack in ipairs(state.twistedAnimPacks) do
			local opt = Instance.new("TextButton")
			opt.Size = UDim2.new(1, 0, 0, 26)
			opt.Position = UDim2.fromOffset(0, (idx - 1) * 26)
			opt.BackgroundColor3 = boxDark
			opt.BackgroundTransparency = 0.2
			opt.TextColor3 = textLight
			opt.Font = Enum.Font.Code
			opt.TextSize = 12
			opt.Text = pack.name
			opt.BorderSizePixel = 0
			opt.AutoButtonColor = false
			opt.ZIndex = 29
			opt.Parent = twDropList
			opt.MouseEnter:Connect(function()
				TweenService:Create(opt, tFast, { BackgroundColor3 = cyan, BackgroundTransparency = 0.15, TextColor3 = Color3.fromRGB(0, 0, 0) }):Play()
			end)
			opt.MouseLeave:Connect(function()
				TweenService:Create(opt, tFast, { BackgroundColor3 = boxDark, BackgroundTransparency = 0.2, TextColor3 = textLight }):Play()
			end)
			opt.MouseButton1Click:Connect(function()
				local prevPack = state.pickedTwistedPack
				state.pickedTwistedPack = pack
				setTwistedDropOpen(false)
				if prevPack and state.currSkin == prevPack.name and prevPack.name ~= pack.name then
					local char = lp.Character
					if char then
						fns.applyState(char, prevPack, false)
						state.currSkin = nil
						fns.saveOrigs(char)
						fns.applyState(char, pack, true)
						state.currSkin = pack.name
					end
				end
				fns.syncSkinBtns()
			end)
		end

		twDropBtn.MouseButton1Click:Connect(function()
			setTwistedDropOpen(not state.twistedDropOpen)
		end)

		twToggleBtn.MouseButton1Click:Connect(function()
			if state.pickedTwistedPack then
				fns.toggleSkin(state.pickedTwistedPack)
			end
		end)

		rebuildFakeSkinDropdown()
		rebuildTitleDropdown()
		layoutSkinRows()
		if state.uiHooks.syncTwistedToggleUi then
			state.uiHooks.syncTwistedToggleUi()
		end
	end

	-- TELEPORTS TAB: Left = Lobby / Both, Right = In-Game
	do
		local _, tpLobbyList = makeSectionBox(tpPage, "Lobby / Both", leftX, 10, colW, secH)
		local _, tpIngameList = makeSectionBox(tpPage, "In-Game", rightX, 10, colW, secH)

		local lobbyY = 4
		local lobbyHdr, lobbyHdrH = makeMiniHdr(tpLobbyList, "Lobby Teleports", lobbyY)
		lobbyY += lobbyHdrH

		local lobbyDropBtn = Instance.new("TextButton")
		lobbyDropBtn.Size = UDim2.new(1, -12, 0, 28)
		lobbyDropBtn.Position = UDim2.fromOffset(6, lobbyY)
		lobbyDropBtn.BackgroundColor3 = boxDark
		lobbyDropBtn.BackgroundTransparency = 0.25
		lobbyDropBtn.TextColor3 = textLight
		lobbyDropBtn.Font = Enum.Font.Code
		lobbyDropBtn.TextSize = 12
		lobbyDropBtn.Text = (state.lobbyTps[1] and state.lobbyTps[1].name or "Lobby TP") .. "   v"
		lobbyDropBtn.BorderSizePixel = 0
		lobbyDropBtn.AutoButtonColor = false
		lobbyDropBtn.Parent = tpLobbyList
		local lobbyDropStroke = addStroke(lobbyDropBtn)
		bindPressBounce(lobbyDropBtn, lobbyDropStroke)

		local lobbyDropList = Instance.new("ScrollingFrame")
		lobbyDropList.Size = UDim2.new(1, -12, 0, 0)
		lobbyDropList.Position = UDim2.fromOffset(6, lobbyY + 30)
		lobbyDropList.BackgroundColor3 = bgDark
		lobbyDropList.BackgroundTransparency = 0.08
		lobbyDropList.BorderSizePixel = 0
		lobbyDropList.ClipsDescendants = true
		lobbyDropList.ScrollBarThickness = 4
		lobbyDropList.ScrollBarImageColor3 = cyan
		lobbyDropList.CanvasSize = UDim2.fromOffset(0, 0)
		lobbyDropList.Visible = false
		lobbyDropList.ZIndex = 25
		lobbyDropList.Parent = tpLobbyList
		addStroke(lobbyDropList, cyan, 1)

		local lobbyTpBtn = Instance.new("TextButton")
		lobbyTpBtn.Size = UDim2.new(1, -12, 0, 30)
		lobbyTpBtn.Position = UDim2.fromOffset(6, lobbyY + 36)
		lobbyTpBtn.BackgroundColor3 = cyan
		lobbyTpBtn.BackgroundTransparency = 0.15
		lobbyTpBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
		lobbyTpBtn.Font = Enum.Font.Code
		lobbyTpBtn.TextSize = 12
		lobbyTpBtn.Text = "Teleport (Lobby)"
		lobbyTpBtn.BorderSizePixel = 0
		lobbyTpBtn.AutoButtonColor = false
		lobbyTpBtn.Parent = tpLobbyList
		bindPressBounce(lobbyTpBtn, nil)

		local igTpY = 4
		local igTpHdr, igTpHdrH = makeMiniHdr(tpIngameList, "In-Game Teleports", igTpY)
		igTpY += igTpHdrH

		local igDropBtn = Instance.new("TextButton")
		igDropBtn.Size = UDim2.new(1, -12, 0, 28)
		igDropBtn.Position = UDim2.fromOffset(6, igTpY)
		igDropBtn.BackgroundColor3 = boxDark
		igDropBtn.BackgroundTransparency = 0.25
		igDropBtn.TextColor3 = textLight
		igDropBtn.Font = Enum.Font.Code
		igDropBtn.TextSize = 12
		igDropBtn.Text = (state.ingameTps[1] and state.ingameTps[1].name or "In-Game TP") .. "   v"
		igDropBtn.BorderSizePixel = 0
		igDropBtn.AutoButtonColor = false
		igDropBtn.Parent = tpIngameList
		local igDropStroke = addStroke(igDropBtn)
		bindPressBounce(igDropBtn, igDropStroke)

		local igDropList = Instance.new("ScrollingFrame")
		igDropList.Size = UDim2.new(1, -12, 0, 0)
		igDropList.Position = UDim2.fromOffset(6, igTpY + 30)
		igDropList.BackgroundColor3 = bgDark
		igDropList.BackgroundTransparency = 0.08
		igDropList.BorderSizePixel = 0
		igDropList.ClipsDescendants = true
		igDropList.ScrollBarThickness = 4
		igDropList.ScrollBarImageColor3 = cyan
		igDropList.CanvasSize = UDim2.fromOffset(0, 0)
		igDropList.Visible = false
		igDropList.ZIndex = 25
		igDropList.Parent = tpIngameList
		addStroke(igDropList, cyan, 1)

		local igTpBtn = Instance.new("TextButton")
		igTpBtn.Size = UDim2.new(1, -12, 0, 30)
		igTpBtn.Position = UDim2.fromOffset(6, igTpY + 36)
		igTpBtn.BackgroundColor3 = cyan
		igTpBtn.BackgroundTransparency = 0.15
		igTpBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
		igTpBtn.Font = Enum.Font.Code
		igTpBtn.TextSize = 12
		igTpBtn.Text = "Teleport (In-Game)"
		igTpBtn.BorderSizePixel = 0
		igTpBtn.AutoButtonColor = false
		igTpBtn.Parent = tpIngameList
		bindPressBounce(igTpBtn, nil)

		local quickMachBtn, quickMachH = makeActionBtn(tpIngameList, "TP to Nearest Machine", igTpY + 72, function()
			if fns.isInGame() then
				fns.tpToNearestMachineAndPrompt()
			end
		end)

		local quickItemBtn, quickItemH = makeActionBtn(tpIngameList, "TP to Picked Floor Item", igTpY + 72 + quickMachH, function()
			if fns.isInGame() then
				if not state.pickedFloorItem or not state.pickedFloorItem.instance or not state.pickedFloorItem.instance.Parent then
					if rebuildFloorItemDropdown then
						rebuildFloorItemDropdown()
					end
				end
				fns.doTpToFloorItem(state.pickedFloorItem)
			end
		end)

		local pickedLobbyTp = state.lobbyTps[1]
		local pickedIngameTp = state.ingameTps[1]
		local lobbyDropOpen = false
		local igDropOpen = false

		local function setLobbyDropOpen(v)
			lobbyDropOpen = v
			lobbyDropBtn.Text = (pickedLobbyTp and pickedLobbyTp.name or "Lobby TP") .. (v and "   ^" or "   v")
			local listH = #state.lobbyTps * 26
			local visH = math.min(listH, 130)
			if v then
				lobbyDropList.CanvasSize = UDim2.fromOffset(0, listH)
				lobbyDropList.Visible = true
				lobbyDropList.Size = UDim2.new(1, -12, 0, 0)
				TweenService:Create(lobbyDropList, tFast, { Size = UDim2.new(1, -12, 0, visH) }):Play()
				TweenService:Create(lobbyTpBtn, tFast, { Position = UDim2.fromOffset(6, lobbyY + 36 + visH + 4) }):Play()
			else
				local tw = TweenService:Create(lobbyDropList, tFast, { Size = UDim2.new(1, -12, 0, 0) })
				TweenService:Create(lobbyTpBtn, tFast, { Position = UDim2.fromOffset(6, lobbyY + 36) }):Play()
				tw:Play()
				tw.Completed:Connect(function()
					if not lobbyDropOpen then
						lobbyDropList.Visible = false
					end
				end)
			end
		end

		local function setIgDropOpen(v)
			igDropOpen = v
			igDropBtn.Text = (pickedIngameTp and pickedIngameTp.name or "In-Game TP") .. (v and "   ^" or "   v")
			local listH = #state.ingameTps * 26
			local visH = math.min(listH, 130)
			local shift = v and (visH + 4) or 0
			if v then
				igDropList.CanvasSize = UDim2.fromOffset(0, listH)
				igDropList.Visible = true
				igDropList.Size = UDim2.new(1, -12, 0, 0)
				TweenService:Create(igDropList, tFast, { Size = UDim2.new(1, -12, 0, visH) }):Play()
			else
				local tw = TweenService:Create(igDropList, tFast, { Size = UDim2.new(1, -12, 0, 0) })
				tw:Play()
				tw.Completed:Connect(function()
					if not igDropOpen then
						igDropList.Visible = false
					end
				end)
			end
			TweenService:Create(igTpBtn, tFast, { Position = UDim2.fromOffset(6, igTpY + 36 + shift) }):Play()
			TweenService:Create(quickMachBtn, tFast, { Position = UDim2.fromOffset(6, igTpY + 72 + shift) }):Play()
			TweenService:Create(quickItemBtn, tFast, { Position = UDim2.fromOffset(6, igTpY + 72 + quickMachH + shift) }):Play()
		end

		local function populateTpLists()
			for _, ch in ipairs(lobbyDropList:GetChildren()) do
				if ch:IsA("TextButton") then
					ch:Destroy()
				end
			end
			for idx, t in ipairs(state.lobbyTps) do
				local opt = Instance.new("TextButton")
				opt.Size = UDim2.new(1, 0, 0, 26)
				opt.Position = UDim2.fromOffset(0, (idx - 1) * 26)
				opt.BackgroundColor3 = boxDark
				opt.BackgroundTransparency = 0.2
				opt.TextColor3 = textLight
				opt.Font = Enum.Font.Code
				opt.TextSize = 12
				opt.Text = t.name
				opt.BorderSizePixel = 0
				opt.AutoButtonColor = false
				opt.ZIndex = 26
				opt.Parent = lobbyDropList
				opt.MouseEnter:Connect(function()
					TweenService:Create(opt, tFast, { BackgroundColor3 = cyan, BackgroundTransparency = 0.15, TextColor3 = Color3.fromRGB(0, 0, 0) }):Play()
				end)
				opt.MouseLeave:Connect(function()
					TweenService:Create(opt, tFast, { BackgroundColor3 = boxDark, BackgroundTransparency = 0.2, TextColor3 = textLight }):Play()
				end)
				opt.MouseButton1Click:Connect(function()
					pickedLobbyTp = t
					state.pickedTp = t
					setLobbyDropOpen(false)
				end)
			end
			if not pickedLobbyTp then
				pickedLobbyTp = state.lobbyTps[1]
			end
			lobbyDropBtn.Text = (pickedLobbyTp and pickedLobbyTp.name or "Lobby TP") .. (lobbyDropOpen and "   ^" or "   v")

			for _, ch in ipairs(igDropList:GetChildren()) do
				if ch:IsA("TextButton") then
					ch:Destroy()
				end
			end
			for idx, t in ipairs(state.ingameTps) do
				local opt = Instance.new("TextButton")
				opt.Size = UDim2.new(1, 0, 0, 26)
				opt.Position = UDim2.fromOffset(0, (idx - 1) * 26)
				opt.BackgroundColor3 = boxDark
				opt.BackgroundTransparency = 0.2
				opt.TextColor3 = textLight
				opt.Font = Enum.Font.Code
				opt.TextSize = 12
				opt.Text = t.name
				opt.BorderSizePixel = 0
				opt.AutoButtonColor = false
				opt.ZIndex = 26
				opt.Parent = igDropList
				opt.MouseEnter:Connect(function()
					TweenService:Create(opt, tFast, { BackgroundColor3 = cyan, BackgroundTransparency = 0.15, TextColor3 = Color3.fromRGB(0, 0, 0) }):Play()
				end)
				opt.MouseLeave:Connect(function()
					TweenService:Create(opt, tFast, { BackgroundColor3 = boxDark, BackgroundTransparency = 0.2, TextColor3 = textLight }):Play()
				end)
				opt.MouseButton1Click:Connect(function()
					pickedIngameTp = t
					state.pickedTp = t
					setIgDropOpen(false)
				end)
			end
			if not pickedIngameTp then
				pickedIngameTp = state.ingameTps[1]
			end
			igDropBtn.Text = (pickedIngameTp and pickedIngameTp.name or "In-Game TP") .. (igDropOpen and "   ^" or "   v")
		end

		setDropOpen = function(v)
			if fns.isInGame() then
				setIgDropOpen(v)
			else
				setLobbyDropOpen(v)
			end
		end

		rebuildTpDropdown = function()
			populateTpLists()
			state.activeTpList = fns.isInGame() and state.ingameTps or state.lobbyTps
			state.pickedTp = fns.isInGame() and (pickedIngameTp or state.activeTpList[1]) or (pickedLobbyTp or state.activeTpList[1])
		end

		state.uiHooks.setDropOpen = setDropOpen
		state.uiHooks.rebuildTpDropdown = rebuildTpDropdown

		populateTpLists()
		lobbyDropBtn.MouseButton1Click:Connect(function()
			populateTpLists()
			setLobbyDropOpen(not lobbyDropOpen)
		end)
		lobbyTpBtn.MouseButton1Click:Connect(function()
			if not fns.isInGame() and pickedLobbyTp then
				fns.doTp(pickedLobbyTp)
			end
		end)

		igDropBtn.MouseButton1Click:Connect(function()
			populateTpLists()
			setIgDropOpen(not igDropOpen)
		end)
		igTpBtn.MouseButton1Click:Connect(function()
			if fns.isInGame() and pickedIngameTp then
				fns.doTp(pickedIngameTp)
			end
		end)

		table.insert(state.contextCallbacks, function(inGame)
			if lobbyDropOpen then
				setLobbyDropOpen(false)
			end
			if igDropOpen then
				setIgDropOpen(false)
			end
			rebuildTpDropdown()
			lobbyHdr.Text = inGame and "Lobby Teleports (Lobby Only)" or "Lobby Teleports"
			igTpHdr.Text = inGame and "In-Game Teleports" or "In-Game Teleports (In-Game Only)"
		end)
	end

	-- KEYBINDS TAB: Left = Lobby / Both, Right = In-Game
	do
		local _, bindList = makeSectionBox(bindsPage, "Lobby / Both", leftX, 10, colW, secH)
		local _, bindRightList = makeSectionBox(bindsPage, "In-Game", rightX, 10, colW, secH)

		local bindEntries = {
			{ "main_setspeed", "Main: Set Speed", "any", bindList },
			{ "main_jumppower", "Main: JumpPower", "any", bindList },
			{ "main_no2022mat", "Main: Disable 2022 Materials", "any", bindList },
			{ "main_fov", "Main: FOV Changer", "any", bindList },
			{ "main_fullbright", "Main: Fullbright", "any", bindList },
			{ "fun_spin", "Fun: Spin", "any", bindList },
			{ "fun_trip", "Fun: Trip", "any", bindList },
			{ "fun_backflip", "Fun: Backflip", "any", bindList },
			{ "fun_killself", "Fun: Reset Character", "any", bindList },
			{ "fun_namechanger", "Skins: Name Changer", "any", bindList },
			{ "main_autogte", "Main: Auto GTE", "ingame", bindRightList },
			{ "main_tpmachine", "Main: TP to Machine", "ingame", bindRightList },
			{ "main_tpflooritem", "Main: TP to Item", "ingame", bindRightList },
			{ "esp_machines", "ESP: Machine ESP", "ingame", bindRightList },
			{ "esp_twisteds", "ESP: Twisted ESP", "ingame", bindRightList },
			{ "esp_items", "ESP: Item ESP", "ingame", bindRightList },
			{ "main_monsterhitbox", "Main: Monster Box", "ingame", bindRightList },
			{ "fun_glistendialogue", "Fun: Send Glisten Dialogue", "ingame", bindRightList },
			{ "fun_veepopup", "Fun: Send Vee Popup", "ingame", bindRightList },
			{ "fun_overrideslot", "Fun: Override Slot", "ingame", bindRightList },
			{ "fun_restoreslot", "Fun: Restore Slot", "ingame", bindRightList },
			{ "fun_voting", "Fun: Voting Screen", "ingame", bindRightList },
			{ "fun_finished", "Fun: Finished Machines", "ingame", bindRightList },
			{ "fun_needed", "Fun: Needed Machines", "ingame", bindRightList },
			{ "fun_fakeitem", "Fun: Spawn Fake Item", "ingame", bindRightList },
			{ "fun_clearfakeitems", "Fun: Clear Fake Items", "ingame", bindRightList },
		}
		for _, s in ipairs(state.allSkinEntries) do
			table.insert(bindEntries, { s.id, "Skin: " .. s.name, "any", bindList })
		end

		makeMiniHdr(bindList, "Lobby & Both Binds", 4)
		makeMiniHdr(bindRightList, "In-Game Binds", 4)
		local bindRowsByMode = { any = {}, ingame = {}, lobby = {} }
		for _, be in ipairs(bindEntries) do
			local targetParent = be[4] or bindList
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -12, 0, 28)
			row.Position = UDim2.fromOffset(6, 28)
			row.BackgroundColor3 = boxDark
			row.BackgroundTransparency = 0.35
			row.BorderSizePixel = 0
			row.Parent = targetParent
			addStroke(row)

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(0.58, -6, 1, 0)
			lbl.Position = UDim2.fromOffset(6, 0)
			lbl.BackgroundTransparency = 1
			lbl.Text = be[2]
			lbl.TextColor3 = textLight
			lbl.Font = Enum.Font.Code
			lbl.TextSize = 11
			lbl.TextTruncate = Enum.TextTruncate.AtEnd
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Parent = row

			local kb = Instance.new("TextButton")
			kb.Size = UDim2.new(0.42, -8, 1, -6)
			kb.Position = UDim2.new(0.58, 2, 0, 3)
			kb.BackgroundColor3 = bgDark
			kb.BackgroundTransparency = 0.2
			kb.TextColor3 = cyan
			kb.Font = Enum.Font.Code
			kb.TextSize = 11
			kb.Text = "None"
			kb.BorderSizePixel = 0
			kb.AutoButtonColor = false
			kb.Parent = row
			local kbSt = addStroke(kb)
			bindPressBounce(kb, kbSt)

			state.bindBtns[be[1]] = kb
			kb.MouseButton1Click:Connect(function()
				if state.listeningBtn then
					state.listeningBtn.Text = state.binds[state.listeningId] and state.binds[state.listeningId].Name or "None"
				end
				state.listeningId = be[1]
				state.listeningBtn = kb
				kb.Text = "..."
			end)
			table.insert(bindRowsByMode[be[3] or "any"], { row = row, parent = targetParent })
		end

		local function layoutBindRows(inGame)
			local curYByParent = {
				[bindList] = 28,
				[bindRightList] = 28,
			}
			for _, entry in ipairs(bindRowsByMode.any) do
				entry.row.Visible = true
				local y = curYByParent[entry.parent] or 28
				entry.row.Position = UDim2.fromOffset(6, y)
				curYByParent[entry.parent] = y + 34
			end
			for _, entry in ipairs(bindRowsByMode.ingame) do
				entry.row.Visible = inGame
				if inGame then
					local y = curYByParent[entry.parent] or 28
					entry.row.Position = UDim2.fromOffset(6, y)
					curYByParent[entry.parent] = y + 34
				end
			end
			for _, entry in ipairs(bindRowsByMode.lobby) do
				entry.row.Visible = not inGame
				if not inGame then
					local y = curYByParent[entry.parent] or 28
					entry.row.Position = UDim2.fromOffset(6, y)
					curYByParent[entry.parent] = y + 34
				end
			end
		end
		table.insert(state.contextCallbacks, layoutBindRows)
	end

	local function syncBindBtns()
		for id, b in pairs(state.bindBtns) do
			local kc = state.binds[id]
			b.Text = kc and kc.Name or "None"
		end
	end

	function fns.syncContextVisibility(force)
		local inGame = fns.isInGame()
		if not force and state.lastInGameState == inGame then
			return
		end
		state.lastInGameState = inGame
		for _, fn in ipairs(state.contextCallbacks) do
			fn(inGame)
		end
	end

	fns.syncContextVisibility(true)

	-- Tab bar
	do
		local tabDefs = {
			{ "Main", 8, 56, mainPage },
			{ "Fun", 68, 52, funPage },
			{ "Skins", 124, 60, skinsPage },
			{ "Teleports", 188, 78, tpPage },
			{ "Keybinds", 270, 76, bindsPage },
		}
		local function animatePageIn(page)
			page.Position = UDim2.fromOffset(14, bodyTop)
			TweenService:Create(page, tTabSlide, { Position = UDim2.fromOffset(0, bodyTop) }):Play()
		end

		local function switchTab(tabName)
			fns.syncContextVisibility(false)
			if tabName ~= "Teleports" and state.dropOpen and setDropOpen then
				setDropOpen(false)
			end
			if tabName ~= "Main" and state.floorItemDropOpen and setFloorItemDropOpen then
				setFloorItemDropOpen(false)
			end
			if tabName ~= "Fun" then
				if state.itemDropOpen and setItemDropOpen then
					setItemDropOpen(false)
				end
				if state.slotDropOpen and setSlotDropOpen then
					setSlotDropOpen(false)
				end
				if state.slotItemDropOpen and setSlotItemDropOpen then
					setSlotItemDropOpen(false)
				end
				if state.voteDropOpen and setVoteDropOpen then
					setVoteDropOpen(false)
				end
			end
			if tabName ~= "Skins" then
				if state.twistedDropOpen and setTwistedDropOpen then
					setTwistedDropOpen(false)
				end
				if state.fakeSkinDropOpen and setFakeSkinDropOpen then
					setFakeSkinDropOpen(false)
				end
				if state.titleDropOpen and setTitleDropOpen then
					setTitleDropOpen(false)
				end
			end
			if tabName == "Main" and rebuildFloorItemDropdown then
				rebuildFloorItemDropdown()
			elseif tabName == "Fun" then
				if refreshItemDropdown then
					refreshItemDropdown()
				end
				if refreshSlotItemDropdown then
					refreshSlotItemDropdown()
				end
			elseif tabName == "Skins" then
				if rebuildFakeSkinDropdown then
					rebuildFakeSkinDropdown()
				end
				if rebuildTitleDropdown then
					rebuildTitleDropdown()
				end
			elseif tabName == "Teleports" and rebuildTpDropdown then
				rebuildTpDropdown()
			end
			for _, td in ipairs(tabDefs) do
				local isTarget = td[1] == tabName
				td[4].Visible = isTarget
				if isTarget then
					animatePageIn(td[4])
				end
			end
		end

		for _, td in ipairs(tabDefs) do
			local t = Instance.new("TextButton")
			t.Size = UDim2.fromOffset(td[3], tabH)
			t.Position = UDim2.fromOffset(td[2], 0)
			t.BorderSizePixel = 0
			t.AutoButtonColor = false
			t.Font = Enum.Font.Code
			t.TextSize = 12
			t.Text = td[1]
			t.BackgroundColor3 = td[1] == "Main" and boxDark or Color3.fromRGB(18, 20, 25)
			t.BackgroundTransparency = td[1] == "Main" and 0.15 or 0.5
			t.TextColor3 = td[1] == "Main" and cyan or textLight
			t.ZIndex = 13
			t.Parent = tabBar

			t.MouseEnter:Connect(function()
				if t.TextColor3 ~= cyan then
					TweenService:Create(t, tFast, { BackgroundTransparency = 0.28, TextColor3 = cyan }):Play()
				end
			end)
			t.MouseLeave:Connect(function()
				local isSelected = activeTabBar.Position.X.Offset == td[2]
				TweenService:Create(t, tFast, {
					BackgroundTransparency = isSelected and 0.15 or 0.5,
					TextColor3 = isSelected and cyan or textLight,
				}):Play()
			end)

			t.MouseButton1Click:Connect(function()
				TweenService:Create(activeTabBar, tTabSlide, {
					Position = UDim2.fromOffset(td[2], tabH - 2),
					Size = UDim2.fromOffset(td[3], 2),
				}):Play()
				for _, child in ipairs(tabBar:GetChildren()) do
					if child:IsA("TextButton") then
						local isSel = child.Text == td[1]
						TweenService:Create(child, tFast, {
							BackgroundColor3 = isSel and boxDark or Color3.fromRGB(18, 20, 25),
							BackgroundTransparency = isSel and 0.15 or 0.5,
							TextColor3 = isSel and cyan or textLight,
						}):Play()
					end
				end
				switchTab(td[1])
			end)
		end
	end

	-- Dragging
	do
		local dragging = false
		local dragOrigin = Vector2.zero
		local winOrigin = win.Position
		top.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragOrigin = inp.Position
				winOrigin = win.Position
				TweenService:Create(outerStroke, tFast, { Color = cyan }):Play()
				inp.Changed:Connect(function()
					if inp.UserInputState == Enum.UserInputState.End then
						dragging = false
						TweenService:Create(outerStroke, tFast, { Color = borderGray }):Play()
					end
				end)
			end
		end)
		UserInputService.InputChanged:Connect(function(inp)
			if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
				local d = inp.Position - dragOrigin
				win.Position = UDim2.new(winOrigin.X.Scale, winOrigin.X.Offset + d.X, winOrigin.Y.Scale, winOrigin.Y.Offset + d.Y)
			end
		end)
	end

	local mini, open = false, false
	local collapsedH = hh + 1

	local function cleanupScript()
		if state.destroyed then
			return
		end
		state.destroyed = true
		fns.clearFakeTitleEnforcer()
		fns.restoreNameTagOverrides(lp.Character)
		fns.restoreAllSlotOverrides()
		if state.no2022MaterialsEnabled then
			fns.setNo2022Materials(false)
		end
		fns.restoreHeadTexture(lp.Character)
		if state.votingEnabled then
			fns.setVotingState(false)
		end
		if state.finishedMachinesEnabled then
			fns.setNumberInfoState("GeneratorsCompleted", false, state.finishedMachinesVal, "finished")
		end
		if state.neededMachinesEnabled then
			fns.setNumberInfoState("RequiredGenerators", false, state.neededMachinesVal, "needed")
		end
		fns.restoreWalkSpeed(lp.Character and lp.Character:FindFirstChildOfClass("Humanoid"))
		fns.applyFullbright(false)
		fns.clearFakeItems()
		fns.clearAllEsps()
		if workspace.CurrentCamera then
			workspace.CurrentCamera.FieldOfView = origFov
		end
		if state.spinConn then
			state.spinConn:Disconnect()
		end
		if state.loopConn then
			state.loopConn:Disconnect()
		end
		if gui and gui.Parent then
			gui:Destroy()
		end
	end

	local function setMini(v)
		if state.destroyed then
			return
		end
		mini = v
		minB.Text = mini and "+" or "_"
		if mini then
			if state.dropOpen and setDropOpen then setDropOpen(false) end
			if state.floorItemDropOpen and setFloorItemDropOpen then setFloorItemDropOpen(false) end
			if state.itemDropOpen and setItemDropOpen then setItemDropOpen(false) end
			if state.slotDropOpen and setSlotDropOpen then setSlotDropOpen(false) end
			if state.slotItemDropOpen and setSlotItemDropOpen then setSlotItemDropOpen(false) end
			if state.voteDropOpen and setVoteDropOpen then setVoteDropOpen(false) end
			if state.twistedDropOpen and setTwistedDropOpen then setTwistedDropOpen(false) end
			if state.fakeSkinDropOpen and setFakeSkinDropOpen then setFakeSkinDropOpen(false) end
			if state.titleDropOpen and setTitleDropOpen then setTitleDropOpen(false) end
		end
		TweenService:Create(win, tPanel, { Size = UDim2.fromOffset(w, mini and collapsedH or fullH) }):Play()
		TweenService:Create(topLine, tFast, { BackgroundTransparency = mini and 1 or 0.35 }):Play()
		TweenService:Create(tabLine, tFast, { BackgroundTransparency = mini and 1 or 0.2 }):Play()
	end

	local function setOpen(v)
		if state.destroyed then
			return
		end
		open = v
		if open then
			fns.syncContextVisibility(false)
			win.Visible = true
			win.Size = UDim2.fromOffset(w, math.floor(fullH * 0.65))
			win.BackgroundTransparency = 1
			winScale.Scale = 0.94
			bgImg.ImageTransparency = 1
			outerStroke.Transparency = 1
			TweenService:Create(win, tPanel, { Size = UDim2.fromOffset(w, mini and collapsedH or fullH), BackgroundTransparency = 0.14 }):Play()
			TweenService:Create(winScale, tPop, { Scale = 1 }):Play()
			TweenService:Create(bgImg, tPanel, { ImageTransparency = 0.9 }):Play()
			TweenService:Create(outerStroke, tPanel, { Transparency = 0 }):Play()
		else
			if state.dropOpen and setDropOpen then setDropOpen(false) end
			if state.floorItemDropOpen and setFloorItemDropOpen then setFloorItemDropOpen(false) end
			if state.itemDropOpen and setItemDropOpen then setItemDropOpen(false) end
			if state.slotDropOpen and setSlotDropOpen then setSlotDropOpen(false) end
			if state.slotItemDropOpen and setSlotItemDropOpen then setSlotItemDropOpen(false) end
			if state.voteDropOpen and setVoteDropOpen then setVoteDropOpen(false) end
			if state.twistedDropOpen and setTwistedDropOpen then setTwistedDropOpen(false) end
			if state.fakeSkinDropOpen and setFakeSkinDropOpen then setFakeSkinDropOpen(false) end
			if state.titleDropOpen and setTitleDropOpen then setTitleDropOpen(false) end
			local tw = TweenService:Create(win, tPanel, { Size = UDim2.fromOffset(w, 0), BackgroundTransparency = 1 })
			TweenService:Create(winScale, tSnappy, { Scale = 0.95 }):Play()
			TweenService:Create(bgImg, tFast, { ImageTransparency = 1 }):Play()
			TweenService:Create(outerStroke, tPanel, { Transparency = 1 }):Play()
			tw:Play()
			tw.Completed:Connect(function()
				if not open and not state.destroyed then
					win.Visible = false
					winScale.Scale = 1
				end
			end)
		end
	end
	state.setOpen = setOpen

	minB.MouseButton1Click:Connect(function()
		setMini(not mini)
	end)
	clsB.MouseButton1Click:Connect(cleanupScript)

	UserInputService.InputBegan:Connect(function(inp, gp)
		if state.destroyed then
			return
		end
		if state.listeningId then
			if inp.UserInputType == Enum.UserInputType.Keyboard then
				state.binds[state.listeningId] = (inp.KeyCode == Enum.KeyCode.Backspace or inp.KeyCode == Enum.KeyCode.Escape) and nil or inp.KeyCode
				state.listeningId, state.listeningBtn = nil, nil
				syncBindBtns()
			end
			return
		end
		if gp then
			return
		end
		if inp.KeyCode == Enum.KeyCode.G then
			setOpen(not open)
			return
		end
		for id, kc in pairs(state.binds) do
			if kc == inp.KeyCode and ctx.actionMap[id] then
				ctx.actionMap[id]()
			end
		end
	end)
end
