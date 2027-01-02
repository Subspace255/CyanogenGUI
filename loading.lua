-- ui/loading.lua
-- Intro/outro splash loader that reveals the main window once complete

return function(ctx)
	local RunService = ctx.services.RunService
	local SoundService = ctx.services.SoundService
	local TweenService = ctx.services.TweenService
	local state = ctx.state
	local cyan = ctx.theme.cyan
	local tBack = ctx.theme.tBack
	local tOut = ctx.theme.tOut

	local gui = state.gui
	if not gui then
		return
	end

	local chime = Instance.new("Sound")
	chime.Name = "GalaxyS6BootChime"
	chime.SoundId = "rbxassetid://72807016719084"
	chime.Volume = 0.65
	chime.RollOffMode = Enum.RollOffMode.Linear
	chime.Parent = SoundService or gui

	local function cleanupChime()
		if chime and chime.Parent then
			pcall(function()
				chime:Stop()
			end)
			chime:Destroy()
		end
	end

	local loader = Instance.new("Frame")
	loader.Size = UDim2.fromScale(1, 1)
	loader.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	loader.BackgroundTransparency = 1
	loader.BorderSizePixel = 0
	loader.ZIndex = 200
	loader.Parent = gui

	local ringSize = 220
	local centerYOffset = -24
	local dotSize = 28
	local dotSpacing = 200

	local lineHolder = Instance.new("Frame")
	lineHolder.AnchorPoint = Vector2.new(0.5, 0.5)
	lineHolder.Size = UDim2.fromOffset(dotSpacing + dotSize, dotSize)
	lineHolder.Position = UDim2.new(0.5, 0, 0.5, centerYOffset)
	lineHolder.BackgroundTransparency = 1
	lineHolder.BorderSizePixel = 0
	lineHolder.ZIndex = 203
	lineHolder.Parent = loader

	local function makeCircle(xCenter)
		local c = Instance.new("Frame")
		c.AnchorPoint = Vector2.new(0.5, 0.5)
		c.Size = UDim2.fromOffset(dotSize, dotSize)
		c.Position = UDim2.fromOffset(xCenter, dotSize * 0.5)
		c.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		c.BackgroundTransparency = 1
		c.BorderSizePixel = 0
		c.ZIndex = 203
		c.Parent = lineHolder

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = c

		local scale = Instance.new("UIScale")
		scale.Scale = 0.2
		scale.Parent = c

		return c, scale
	end

	local circle1, scale1 = makeCircle(dotSize * 0.5)
	local circle2, scale2 = makeCircle(dotSize * 0.5 + dotSpacing)

	local glowRing = Instance.new("Frame")
	glowRing.AnchorPoint = Vector2.new(0.5, 0.5)
	glowRing.Size = UDim2.fromOffset(236, 236)
	glowRing.Position = UDim2.new(0.5, 0, 0.5, centerYOffset)
	glowRing.BackgroundColor3 = cyan
	glowRing.BackgroundTransparency = 1
	glowRing.BorderSizePixel = 0
	glowRing.ZIndex = 200
	glowRing.Parent = loader

	local glowCorner = Instance.new("UICorner")
	glowCorner.CornerRadius = UDim.new(1, 0)
	glowCorner.Parent = glowRing

	local ringHolder = Instance.new("Frame")
	ringHolder.AnchorPoint = Vector2.new(0.5, 0.5)
	ringHolder.Size = UDim2.fromOffset(ringSize, ringSize)
	ringHolder.Position = UDim2.new(0.5, 0, 0.5, centerYOffset)
	ringHolder.BackgroundTransparency = 1
	ringHolder.BorderSizePixel = 0
	ringHolder.ZIndex = 201
	ringHolder.Parent = loader

	local loadCircle = Instance.new("ImageLabel")
	loadCircle.AnchorPoint = Vector2.new(0.5, 0.5)
	loadCircle.Size = UDim2.fromOffset(ringSize, ringSize)
	loadCircle.Position = UDim2.fromScale(0.5, 0.5)
	loadCircle.BackgroundTransparency = 1
	loadCircle.BorderSizePixel = 0
	loadCircle.Image = "rbxassetid://115805508718966"
	loadCircle.ImageColor3 = cyan
	loadCircle.ImageTransparency = 1
	loadCircle.ZIndex = 201
	loadCircle.Parent = ringHolder

	local loadIcon = Instance.new("ImageLabel")
	loadIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	loadIcon.Size = UDim2.fromOffset(ringSize, ringSize)
	loadIcon.Position = UDim2.fromScale(0.5, 0.5)
	loadIcon.BackgroundTransparency = 1
	loadIcon.BorderSizePixel = 0
	loadIcon.Image = "rbxassetid://138439609850112"
	loadIcon.ImageTransparency = 1
	loadIcon.ZIndex = 202
	loadIcon.Parent = ringHolder

	local loadScale = Instance.new("UIScale")
	loadScale.Scale = 0.2
	loadScale.Parent = loadIcon

	local txtH = 48
	local txtMask = Instance.new("Frame")
	txtMask.AnchorPoint = Vector2.new(0.5, 0)
	txtMask.Size = UDim2.fromOffset(320, txtH)
	txtMask.Position = UDim2.new(0.5, 0, 0.5, 96)
	txtMask.BackgroundTransparency = 1
	txtMask.BorderSizePixel = 0
	txtMask.ClipsDescendants = true
	txtMask.ZIndex = 202
	txtMask.Parent = loader

	local loadTxt = Instance.new("TextLabel")
	loadTxt.Size = UDim2.fromScale(1, 1)
	loadTxt.Position = UDim2.fromOffset(0, txtH)
	loadTxt.BackgroundTransparency = 1
	loadTxt.BorderSizePixel = 0
	loadTxt.Text = "Welcome to Cyanogen!"
	loadTxt.TextColor3 = cyan
	loadTxt.TextTransparency = 1
	loadTxt.Font = Enum.Font.Ubuntu
	loadTxt.TextSize = 24
	loadTxt.ZIndex = 202
	loadTxt.Parent = txtMask

	local function flashCircle(c, s)
		c.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		c.BackgroundTransparency = 0
		s.Scale = 0.25

		TweenService:Create(s, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1,
		}):Play()
		TweenService:Create(c, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundColor3 = cyan,
		}):Play()
	end

	task.spawn(function()
		-- Darken screen to 0.5
		local fadeBg = TweenService:Create(loader, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 0.5,
		})
		fadeBg:Play()
		pcall(function()
			chime:Play()
		end)
		fadeBg.Completed:Wait()

		if state.destroyed then
			cleanupChime()
			return
		end

		-- Circle 1 flashes white -> cyan
		flashCircle(circle1, scale1)

		-- Circle 2 appears 0.7s later and flashes white -> cyan
		task.wait(0.7)
		if state.destroyed then
			cleanupChime()
			return
		end
		flashCircle(circle2, scale2)

		-- Loading circle comes in right after the flash
		task.wait(0.35)
		if state.destroyed then
			cleanupChime()
			return
		end

		TweenService:Create(circle1, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1,
		}):Play()
		TweenService:Create(circle2, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1,
		}):Play()

		loadCircle.ImageTransparency = 0
		local spinConn = RunService.RenderStepped:Connect(function(dt)
			if state.destroyed then
				return
			end
			loadCircle.Rotation = (loadCircle.Rotation + (dt * 240)) % 360
		end)
		state.spinConn = spinConn

		glowRing.BackgroundTransparency = 0.94
		TweenService:Create(glowRing, TweenInfo.new(0.75, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(268, 268),
			BackgroundTransparency = 0.98,
		}):Play()

		loadIcon.ImageTransparency = 0
		loadScale.Scale = 0.2
		TweenService:Create(loadScale, tBack, { Scale = 1 }):Play()

		loadTxt.Position = UDim2.fromOffset(0, txtH)
		loadTxt.TextTransparency = 0
		TweenService:Create(loadTxt, tOut, { Position = UDim2.fromOffset(0, 0) }):Play()

		task.wait(1.3)
		if state.destroyed then
			if spinConn then
				spinConn:Disconnect()
			end
			cleanupChime()
			return
		end

		TweenService:Create(loader, tOut, { BackgroundTransparency = 1 }):Play()
		TweenService:Create(glowRing, tOut, { BackgroundTransparency = 1 }):Play()
		TweenService:Create(loadIcon, tOut, { ImageTransparency = 1 }):Play()
		TweenService:Create(loadScale, tOut, { Scale = 0.8 }):Play()
		TweenService:Create(loadTxt, tOut, { Position = UDim2.fromOffset(0, txtH), TextTransparency = 1 }):Play()
		local circleFade = TweenService:Create(loadCircle, tOut, { ImageTransparency = 1 })
		circleFade:Play()
		circleFade.Completed:Wait()

		if spinConn then
			spinConn:Disconnect()
		end
		if loader and loader.Parent then
			loader:Destroy()
		end
		task.delay(2.5, cleanupChime)
		if state.setOpen then
			state.setOpen(true)
		end
	end)
end
