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
	local dotSize = 28 -- matches the visual stroke width of the loading circle
	local dotSpacing = 244

	local dotHolder = Instance.new("Frame")
	dotHolder.AnchorPoint = Vector2.new(0.5, 0.5)
	dotHolder.Size = UDim2.fromOffset(dotSpacing + dotSize, dotSize)
	dotHolder.Position = UDim2.new(0.5, 0, 0.5, centerYOffset)
	dotHolder.BackgroundTransparency = 1
	dotHolder.BorderSizePixel = 0
	dotHolder.ZIndex = 203
	dotHolder.Parent = loader

	local function makeDot(xPos)
		local dot = Instance.new("Frame")
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		dot.Size = UDim2.fromOffset(dotSize, dotSize)
		dot.Position = UDim2.fromOffset(xPos, dotSize * 0.5)
		dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		dot.BackgroundTransparency = 1
		dot.BorderSizePixel = 0
		dot.ZIndex = 203
		dot.Parent = dotHolder

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = dot

		local scale = Instance.new("UIScale")
		scale.Scale = 0.25
		scale.Parent = dot

		return dot, scale
	end

	local dot1, dot1Scale = makeDot(dotSize * 0.5)
	local dot2, dot2Scale = makeDot(dotSize * 0.5 + dotSpacing)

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

	local function flashDot(dot, dotScale)
		dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		dot.BackgroundTransparency = 0
		dotScale.Scale = 0.35

		TweenService:Create(dotScale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1,
		}):Play()

		local fadeTween = TweenService:Create(dot, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundColor3 = cyan,
		})
		fadeTween:Play()
		return fadeTween
	end

	task.spawn(function()
		-- 1. Darken the screen to 0.5 transparency
		local darkenTween = TweenService:Create(loader, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 0.5,
		})
		darkenTween:Play()
		pcall(function()
			chime:Play()
		end)
		darkenTween.Completed:Wait()

		if state.destroyed then
			cleanupChime()
			return
		end

		-- 2. First cyan circle forms and flashes white -> cyan
		flashDot(dot1, dot1Scale)

		-- 3. Second cyan circle appears 0.7s after the first one and flashes white -> cyan
		task.wait(0.7)
		if state.destroyed then
			cleanupChime()
			return
		end
		local dot2Fade = flashDot(dot2, dot2Scale)
		dot2Fade.Completed:Wait()

		task.wait(0.15)
		if state.destroyed then
			cleanupChime()
			return
		end

		-- Fade out the two-dot line right as the loader appears
		TweenService:Create(dot1, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1,
		}):Play()
		TweenService:Create(dot2, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1,
		}):Play()

		-- 4. Loading ring, glow, icon, and text appear
		glowRing.BackgroundTransparency = 0.94
		TweenService:Create(glowRing, TweenInfo.new(0.75, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(268, 268),
			BackgroundTransparency = 0.98,
		}):Play()

		loadIcon.ImageTransparency = 0
		loadScale.Scale = 0.2
		TweenService:Create(loadScale, tBack, { Scale = 1 }):Play()

		task.wait(0.12)
		if state.destroyed then
			cleanupChime()
			return
		end
		loadTxt.Position = UDim2.fromOffset(0, txtH)
		loadTxt.TextTransparency = 0
		TweenService:Create(loadTxt, tOut, { Position = UDim2.fromOffset(0, 0) }):Play()

		task.wait(0.12)
		if state.destroyed then
			cleanupChime()
			return
		end
		TweenService:Create(loadCircle, tOut, { ImageTransparency = 0 }):Play()

		local spinConn = RunService.RenderStepped:Connect(function(dt)
			if state.destroyed then
				return
			end
			loadCircle.Rotation = (loadCircle.Rotation + (dt * 240)) % 360
		end)
		state.spinConn = spinConn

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
