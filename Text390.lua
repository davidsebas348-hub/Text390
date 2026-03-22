repeat task.wait() until game:IsLoaded()

local RunService = game:GetService("RunService")
local Enemies = workspace:WaitForChild("Enemies")

--------------------------------------------------
-- TOGGLE
--------------------------------------------------
if _G.NPC_HP_ESP == nil then
	_G.NPC_HP_ESP = false
end

_G.NPC_HP_ESP = not _G.NPC_HP_ESP

if not _G.NPC_HP_CONNS then
	_G.NPC_HP_CONNS = {}
end

--------------------------------------------------
-- COLOR
--------------------------------------------------
local function getColor(name)
	name = string.lower(name)

	if string.find(name, "buffemployee") then
		return Color3.fromRGB(255,140,0)
	elseif string.find(name, "employee") then
		return Color3.fromRGB(255,0,0)
	elseif string.find(name, "manager") then
		return Color3.fromRGB(0,0,0)
	elseif string.find(name, "roach") then
		return Color3.fromRGB(139,69,19)
	else
		return Color3.fromRGB(255,0,0)
	end
end

--------------------------------------------------
-- CREAR
--------------------------------------------------
local function create(NPC)
	if not _G.NPC_HP_ESP then return end

	local root = NPC:FindFirstChild("HumanoidRootPart")
	local hum = NPC:FindFirstChildOfClass("Humanoid")
	if not root or not hum then return end

	if root:FindFirstChild("ESP_HP") then return end

	local bill = Instance.new("BillboardGui")
	bill.Name = "ESP_HP"
	bill.Adornee = root
	bill.Size = UDim2.new(0,100,0,20)
	bill.StudsOffset = Vector3.new(0,-3,0)
	bill.AlwaysOnTop = true

	local txt = Instance.new("TextLabel")
	txt.Size = UDim2.new(1,0,1,0)
	txt.BackgroundTransparency = 1
	txt.TextSize = 14
	txt.Font = Enum.Font.SourceSansBold
	txt.TextColor3 = getColor(NPC.Name)
	txt.TextStrokeTransparency = 0
	txt.TextStrokeColor3 = Color3.new(0,0,0)
	txt.Parent = bill

	bill.Parent = root

	-- 🔥 guardar referencia para loop global
	table.insert(_G.NPC_HP_CONNS, {hum = hum, label = txt})
end

--------------------------------------------------
-- LIMPIAR
--------------------------------------------------
local function removeAll()
	for _,npc in ipairs(Enemies:GetChildren()) do
		local root = npc:FindFirstChild("HumanoidRootPart")
		if root then
			local esp = root:FindFirstChild("ESP_HP")
			if esp then esp:Destroy() end
		end
	end
end

--------------------------------------------------
-- ACTIVAR
--------------------------------------------------
if _G.NPC_HP_ESP then

	for _,v in ipairs(Enemies:GetChildren()) do
		create(v)
	end

	table.insert(_G.NPC_HP_CONNS,
		Enemies.ChildAdded:Connect(function(v)
			task.wait(0.2)
			create(v)
		end)
	)

	-- 🔥 UN SOLO LOOP GLOBAL (no lag)
	table.insert(_G.NPC_HP_CONNS,
		RunService.RenderStepped:Connect(function()
			for _,data in pairs(_G.NPC_HP_CONNS) do
				if typeof(data) == "table" then
					local hum = data.hum
					local txt = data.label

					if hum and hum.Parent and txt then
						txt.Text = "HP: " .. math.floor(hum.Health)
					end
				end
			end
		end)
	)

--------------------------------------------------
-- DESACTIVAR
--------------------------------------------------
else

	for _,c in pairs(_G.NPC_HP_CONNS) do
		pcall(function()
			if typeof(c) == "RBXScriptConnection" then
				c:Disconnect()
			end
		end)
	end

	_G.NPC_HP_CONNS = {}

	removeAll()

end
