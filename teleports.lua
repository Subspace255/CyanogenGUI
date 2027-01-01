-- modules/teleports.lua
-- Lobby & in-game teleport target resolution and teleport execution

return function(ctx)
	local lp = ctx.lp
	local fns = ctx.fns

	local function resolveTarget(pathList, fallbackPath)
		local function tryPath(pList)
			if not pList or #pList == 0 then
				return nil
			end
			local cur = workspace:FindFirstChild(pList[1])
			for i = 2, #pList do
				if not cur then
					return nil
				end
				cur = cur:FindFirstChild(pList[i]) or cur:FindFirstChild(pList[i], true)
			end
			if not cur then
				return nil
			end
			if cur:IsA("BasePart") then
				return cur.CFrame
			elseif cur:IsA("Attachment") then
				return cur.WorldCFrame
			elseif cur:IsA("Model") then
				return cur:GetPivot()
			end
			local part = cur:FindFirstChildWhichIsA("BasePart", true)
			return part and part.CFrame or nil
		end
		return tryPath(pathList) or tryPath(fallbackPath)
	end

	function fns.doTp(tp)
		local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		if not root or not tp then
			return
		end
		local cf = resolveTarget(tp.path, tp.fallbackPath)
		if not cf then
			return
		end
		root.CFrame = cf + Vector3.new(0, 4, 0)
	end
end
