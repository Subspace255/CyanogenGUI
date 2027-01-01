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
	local baseFov = ctx.origFov or 70

	local gui = state.gui
	if not gui then
		return
	end

	-- Instant sound on script run
	local introSound = Instance.new("Sound")
	introSound.Name = "CyanogenIntroSound"
	introSound.SoundId = "rbxassetid://81626816825077"
	introSound.Volume = 0.75
	introSound.Parent = SoundService or gui
	pcall(function()
		introSound:Play()
	end)

	local function cleanupSound()
		if introSound and introSound.Parent then
			pcall(function()
				introSound:Stop()
			end)
			introSound:Destroy()
		end
	end

	local function restoreFov()
		local cam = workspace.CurrentCamera
		if cam then
			cam.FieldOfView = state.fovEnabled and state.fovVal or baseFov
		end
	end

	local loader = Instance.new("Frame")
	loader.Size = UDim2.fromScale(1, 1)
	loader.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	loader.BackgroundTransparency = 1
	loader.BorderSizePixel = 0
	loader.ZIndex = 200
	loader.Parent = gui

	local flashOverlay = Instance.new("Frame")
	flashOverlay.Size = UDim2.fromScale(1, 1)
	flashOverlay.BackgroundColor3 = cyan
	flashOverlay.BackgroundTransparency = 1
	flashOverlay.BorderSizePixel = 0
	flashOverlay.ZIndex = 204
	flashOverlay.Parent = loader

	local ringSize = 220
	local ringHolder = Instance.new("Frame")
	ringHolder.AnchorPoint = Vector2.new(0.5, 0.5)
	ringHolder.Size = UDim2.fromOffset(ringSize, ringSize)
	ringHolder.Position = UDim2.new(0.5, 0, 0.5, -24)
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
	loadScale.Scale = 0.35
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

	task.spawn(function()
		-- 1. Zoom FOV in + darken screen for ~1s
		local cam = workspace.CurrentCamera
		local zoomedFov = math.clamp(baseFov - 22, 25, baseFov)
		local zoomInfo = TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

		TweenService:Create(loader, zoomInfo, { BackgroundTransparency = 0.08 }):Play()
		if cam then
			TweenService:Create(cam, zoomInfo, { FieldOfView = zoomedFov }):Play()
		end

		task.wait(0.85)
		if state.destroyed then
			restoreFov()
			cleanupSound()
			return
		end

		-- 2. Flash screen cyan
		flashOverlay.BackgroundTransparency = 0.15
		TweenService:Create(flashOverlay, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1,
		}):Play()
		TweenService:Create(loader, tOut, { BackgroundTransparency = 0.25 }):Play()

		-- 3. Icon, loading circle, and text appear together
		loadIcon.ImageTransparency = 0
		loadScale.Scale = 0.35
		TweenService:Create(loadScale, tBack, { Scale = 1 }):Play()

		TweenService:Create(loadCircle, tOut, { ImageTransparency = 0 }):Play()

		loadTxt.Position = UDim2.fromOffset(0, txtH)
		loadTxt.TextTransparency = 0
		TweenService:Create(loadTxt, tOut, { Position = UDim2.fromOffset(0, 0) }):Play()

		-- Restore FOV smoothly as the splash settles
		if cam then
			TweenService:Create(cam, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				FieldOfView = state.fovEnabled and state.fovVal or baseFov,
			}):Play()
		end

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
			restoreFov()
			cleanupSound()
			return
		end

		-- 4. Fade out loader and reveal main window
		TweenService:Create(loader, tOut, { BackgroundTransparency = 1 }):Play()
		TweenService:Create(loadIcon, tOut, { ImageTransparency = 1 }):Play()
		TweenService:Create(loadScale, tOut, { Scale = 0.8 }):Play()
		TweenService:Create(loadTxt, tOut, { Position = UDim2.fromOffset(0, txtH), TextTransparency = 1 }):Play()
		local circleFade = TweenService:Create(loadCircle, tOut, { ImageTransparency = 1 })
		circleFade:Play()
		circleFade.Completed:Wait()

		if spinConn then
			spinConn:Disconnect()
		end
		restoreFov()
		if loader and loader.Parent then
			loader:Destroy()
		end
		task.delay(2.0, cleanupSound)
		if state.setOpen then
			state.setOpen(true)
		end
	end)
end
