local W, C = workspace, Color3.fromRGB
local SSS, RS, SG = game.ServerScriptService, game.ReplicatedStorage, game.StarterGui

local function mk(c, p, r)
	local i = Instance.new(c)
	for k, v in p do i[k] = v end
	i.Parent = r
	return i
end

for _, p in {{W,"Craft"},{W,"Resources"},{SSS,"CraftServer"},{SSS,"CraftRes"},{SSS,"CraftMake"},{SSS,"WorldSpawner"},{RS,"Craft"},{SG,"CraftGui"}} do
	local o = p[1]:FindFirstChild(p[2])
	if o then o:Destroy() end
end

local F = mk("Folder", {Name = "Craft"}, W)
local sp = W:FindFirstChildOfClass("SpawnLocation")
local c = sp and sp.Position or Vector3.zero
local hit = W:Raycast(Vector3.new(c.X, c.Y + 300, c.Z - 14), Vector3.new(0, -600, 0))
local o = hit and hit.Position or Vector3.new(c.X, c.Y - 3, c.Z - 14)

local b = mk("Model", {Name = "Workbench"}, F)
local function B(size, x, y, z, color, mat, name)
	return mk("Part", {Name = name or "Part", Size = size, Position = o + Vector3.new(x, y, z),
		Color = color, Material = mat or Enum.Material.Wood, Anchored = true}, b)
end
for _, s in {-1, 1} do
	for _, t in {-1, 1} do B(Vector3.new(.7, 3, .7), 3 * s, 1.5, 1.5 * t, C(190, 120, 70)) end
end
B(Vector3.new(6.4, .3, 3.4), 0, 1, 0, C(205, 150, 100))
local top = B(Vector3.new(7.6, .6, 4.4), 0, 3.3, 0, C(255, 205, 140), nil, "Top")
B(Vector3.new(7.7, .1, 1.4), 0, 3.65, 0, C(255, 140, 180), Enum.Material.Fabric)
B(Vector3.new(2, 1, 1.2), -2, 4.2, 0, C(230, 90, 90), Enum.Material.SmoothPlastic)
B(Vector3.new(1.2, 1.2, 1.2), 2, 4.3, 0, C(120, 190, 255), Enum.Material.SmoothPlastic)

local bb = mk("BillboardGui", {Size = UDim2.fromOffset(160, 40), StudsOffset = Vector3.new(0, 3.5, 0)}, top)
mk("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "🔨 Верстак",
	TextScaled = true, Font = Enum.Font.FredokaOne, TextColor3 = C(255, 255, 255), TextStrokeTransparency = .3}, bb)
mk("ProximityPrompt", {Name = "Prompt", HoldDuration = 3, KeyboardKeyCode = Enum.KeyCode.E,
	ActionText = "Открыть верстак", ObjectText = "Верстак", MaxActivationDistance = 10, RequiresLineOfSight = false}, top)

mk("RemoteEvent", {Name = "Craft"}, RS)
mk("Script", {Name = "CraftMake", Source = [==[
local F = workspace:WaitForChild("Craft")
local R = game.ReplicatedStorage:WaitForChild("Craft")
local C = Color3.fromRGB
local COST = {Log = 3, Stone = 2}
local campfires = Instance.new("Folder")
campfires.Name = "Campfires"
campfires.Parent = F

local function part(parent, shape, size, cf, color, mat, collide)
	local p = Instance.new("Part")
	p.Shape, p.Size, p.CFrame = shape, size, cf
	p.Color, p.Material = color, mat
	p.Anchored, p.CanCollide = true, collide
	p.Parent = parent
	return p
end

local function campfire(g)
	local m = Instance.new("Model")
	m.Name = "Campfire"
	for i = 0, 7 do
		local a = i * math.pi / 4
		local gr = 130 + (i % 2) * 25
		part(m, Enum.PartType.Block, Vector3.new(1, .7, .9),
			CFrame.new(g + Vector3.new(math.cos(a) * 2, .3, math.sin(a) * 2)) * CFrame.Angles(0, -a, 0),
			C(gr, gr, gr + 10), Enum.Material.Slate, true)
	end
	for i = 0, 2 do
		part(m, Enum.PartType.Cylinder, Vector3.new(3.4, .8, .8),
			CFrame.new(g + Vector3.new(0, .5 + i * .3, 0)) * CFrame.Angles(0, i * math.pi / 3, 0),
			C(110, 70, 40), Enum.Material.Wood, false)
	end
	local f = part(m, Enum.PartType.Block, Vector3.one, CFrame.new(g + Vector3.new(0, 1.2, 0)),
		C(255, 150, 60), Enum.Material.Neon, false)
	f.Transparency = 1
	local fire = Instance.new("Fire")
	fire.Size, fire.Heat, fire.Parent = 6, 8, f
	local l = Instance.new("PointLight")
	l.Range, l.Brightness, l.Color, l.Parent = 18, 2, C(255, 150, 60), f
	m.Parent = campfires
end

local function give(p)
	local T = Instance.new("Tool")
	T.Name, T.ToolTip, T.CanBeDropped = "🔥 Костёр", "Кликни, чтобы поставить", false
	local h = Instance.new("Part")
	h.Name, h.Shape, h.Size = "Handle", Enum.PartType.Cylinder, Vector3.new(2.4, .8, .8)
	h.Color, h.Material, h.Parent = C(110, 70, 40), Enum.Material.Wood, T
	Instance.new("Fire", h).Size = 3

	T.Activated:Connect(function()
		local ch = p.Character
		local root = ch and ch:FindFirstChild("HumanoidRootPart")
		if not root then return end
		local rp = RaycastParams.new()
		rp.FilterDescendantsInstances = {ch, campfires, workspace:FindFirstChild("Resources")}
		local from = root.Position + root.CFrame.LookVector * 6 + Vector3.new(0, 2, 0)
		local hit = workspace:Raycast(from, Vector3.new(0, -30, 0), rp)
		if not hit or hit.Normal.Y < .5 then return end
		campfire(hit.Position)
		T:Destroy()
	end)
	T.Parent = p.Backpack
end

R.OnServerEvent:Connect(function(p)
	for k, n in COST do
		if (p:GetAttribute(k) or 0) < n then return end
	end
	for k, n in COST do
		p:SetAttribute(k, p:GetAttribute(k) - n)
	end
	give(p)
end)
]==]}, SSS)

mk("Script", {Name = "WorldSpawner", Source = [==[
local TREES, ROCKS = 6, 5
local LOGS   = {2, 3}
local STONES = {1, 1}
local HITS, RESPAWN = 3, 10
local RMIN, RMAX = 25, 90
local HEIGHT = 8

local C = Color3.fromRGB
local BALL = Enum.PartType.Ball
local folder = Instance.new("Folder")
folder.Name = "Resources"
folder.Parent = workspace

local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
local center = spawn and spawn.Position or Vector3.zero
local baseY = spawn and (spawn.Position.Y - spawn.Size.Y / 2) or 0

local rp = RaycastParams.new()
rp.FilterDescendantsInstances = {folder}

local function part(parent, shape, size, cf, color, mat)
	local p = Instance.new("Part")
	p.Shape, p.Size, p.CFrame = shape, size, cf
	p.Color, p.Material = color, mat
	p.Anchored = true
	p.Parent = parent
	return p
end

local function findSpot(taken)
	for _ = 1, 40 do
		local a, r = math.random() * math.pi * 2, math.random(RMIN, RMAX)
		local x, z = center.X + math.cos(a) * r, center.Z + math.sin(a) * r
		local hit = workspace:Raycast(Vector3.new(x, center.Y + 300, z), Vector3.new(0, -600, 0), rp)
		if hit and hit.Normal.Y > .92 and hit.Material ~= Enum.Material.Water
			and math.abs(hit.Position.Y - baseY) < HEIGHT then
			local free = true
			for _, t in taken do
				if (t - hit.Position).Magnitude < 10 then free = false break end
			end
			if free then return hit.Position end
		end
	end
end

local function makeTree(pos)
	local s = .8 + math.random() * .5
	local m = Instance.new("Model")
	m.Name = "Tree"
	part(m, Enum.PartType.Cylinder, Vector3.new(9 * s, 2.2 * s, 2.2 * s),
		CFrame.new(pos + Vector3.new(0, 4.5 * s, 0)) * CFrame.Angles(0, 0, math.pi / 2),
		C(120, 80, 50), Enum.Material.Wood)
	local leaf = Enum.Material.LeafyGrass
	part(m, BALL, Vector3.one * 9 * s, CFrame.new(pos + Vector3.new(0, 11 * s, 0)), C(80, 185, 95), leaf)
	part(m, BALL, Vector3.one * 6 * s, CFrame.new(pos + Vector3.new(3 * s, 9 * s, s)), C(95, 200, 105), leaf)
	part(m, BALL, Vector3.one * 5.5 * s, CFrame.new(pos + Vector3.new(-2.5 * s, 14 * s, -s)), C(70, 170, 85), leaf)
	return m
end

local function makeRock(pos)
	local s = .8 + math.random() * .6
	local base = CFrame.new(pos) * CFrame.Angles(0, math.random() * 6.28, 0)
	local m = Instance.new("Model")
	m.Name = "Rock"
	local slate = Enum.Material.Slate
	part(m, BALL, Vector3.new(5 * s, 3.5 * s, 4.5 * s), base * CFrame.new(0, s, 0), C(140, 140, 150), slate)
	part(m, BALL, Vector3.new(2.5 * s, 2 * s, 2.5 * s), base * CFrame.new(2.6 * s, .5 * s, s), C(120, 120, 130), slate)
	part(m, BALL, Vector3.new(1.8 * s, 1.4 * s, 1.8 * s), base * CFrame.new(-2.4 * s, .3 * s, -1.2 * s), C(155, 155, 165), slate)
	return m
end

local function setup(m, res, range)
	local base, hits = m:GetPivot(), 0
	local cd = Instance.new("ClickDetector")
	cd.MaxActivationDistance = 25
	cd.Parent = m
	m.Parent = folder
	cd.MouseClick:Connect(function(plr)
		hits += 1
		m:PivotTo(base * CFrame.Angles(math.rad(math.random(-4, 4)), 0, math.rad(math.random(-4, 4))))
		task.delay(.1, function() if m.Parent then m:PivotTo(base) end end)
		if hits < HITS then return end
		hits = 0
		m:PivotTo(base)
		plr:SetAttribute(res, (plr:GetAttribute(res) or 0) + math.random(range[1], range[2]))
		m.Parent = nil
		task.delay(RESPAWN, function() m.Parent = folder end)
	end)
end

local taken = {}
local function spawnMany(n, maker, res, range)
	for _ = 1, n do
		local pos = findSpot(taken)
		if pos then
			table.insert(taken, pos)
			setup(maker(pos), res, range)
		end
	end
end

spawnMany(TREES, makeTree, "Log", LOGS)
spawnMany(ROCKS, makeRock, "Stone", STONES)
]==]}, SSS)

local g = mk("ScreenGui", {Name = "CraftGui", ResetOnSpawn = false}, SG)
local function L(cls, p, r)
	p.Font, p.TextScaled, p.TextColor3 = Enum.Font.FredokaOne, true, C(90, 50, 30)
	p.BackgroundColor3 = p.BackgroundColor3 or C(255, 214, 160)
	local i = mk(cls, p, r)
	mk("UICorner", {CornerRadius = UDim.new(0, 12)}, i)
	return i
end
L("TextLabel", {Name = "Inv", Size = UDim2.fromOffset(260, 40), Position = UDim2.fromOffset(10, 10)}, g)
local m = mk("Frame", {Name = "Menu", Size = UDim2.fromOffset(320, 190), Position = UDim2.new(.5, -160, .5, -95),
	BackgroundColor3 = C(255, 235, 205), Visible = false}, g)
mk("UICorner", {CornerRadius = UDim.new(0, 16)}, m)
L("TextLabel", {Text = "🔨 Верстак", Size = UDim2.new(.9, 0, 0, 42), Position = UDim2.new(.05, 0, 0, 8),
	BackgroundTransparency = 1}, m)
L("TextButton", {Name = "Craft", Text = "🔥 Костёр (3🪵 + 2🪨)", Size = UDim2.new(.9, 0, 0, 55),
	Position = UDim2.new(.05, 0, 0, 60), BackgroundColor3 = C(255, 170, 90)}, m)
L("TextButton", {Name = "Close", Text = "Закрыть", Size = UDim2.new(.9, 0, 0, 45),
	Position = UDim2.new(.05, 0, 0, 128), BackgroundColor3 = C(240, 130, 130)}, m)

mk("LocalScript", {Name = "CraftClient", Source = [==[
local P, g = game.Players.LocalPlayer, script.Parent
local function count(k) return P:GetAttribute(k) or 0 end
local function refresh()
	g.Inv.Text = "🪵 Бревна: " .. count("Log") .. "   🪨 Камни: " .. count("Stone")
end
P.AttributeChanged:Connect(refresh)
refresh()

local btn = g.Menu.Craft
local label = btn.Text
btn.Activated:Connect(function()
	if count("Log") < 3 or count("Stone") < 2 then
		btn.Text = "Не хватает ресурсов!"
		task.delay(1.2, function() btn.Text = label end)
		return
	end
	game.ReplicatedStorage.Craft:FireServer()
end)
g.Menu.Close.Activated:Connect(function() g.Menu.Visible = false end)

workspace:WaitForChild("Craft"):WaitForChild("Workbench"):WaitForChild("Top")
	:WaitForChild("Prompt").Triggered:Connect(function() g.Menu.Visible = true end)
]==]}, g)
