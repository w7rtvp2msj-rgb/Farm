-- my_farm.lua  (โครงสคริปต์ ยังใช้ไม่ได้จนกว่าจะเติม REMOTES จาก log)
-- ลำดับ: รับของ -> ใส่โค้ด -> เข้าด่าน 1 Normal -> วางตัว 10% -> อัปตัว -> Replay -> วนซ้ำ

repeat task.wait() until game:IsLoaded()
task.wait(10)

local RS = game:GetService("ReplicatedStorage")

--------------------------------------------------------------------
-- 1) เติมจาก remote_log.txt  (ชื่อ remote + ค่าที่ส่ง)
--    path = เส้นทางใน game เช่น "ReplicatedStorage.Remotes.RedeemCode"
--    args = ฟังก์ชันคืนตารางค่าที่ต้องส่ง
--------------------------------------------------------------------
local REMOTES = {
	claim   = { { path = nil, args = function() return {} end } },   -- รับของ (ใส่ได้หลายตัว)
	code    = { path = nil, args = function(code) return { code } end },
	join    = { path = nil, args = function() return {} end },       -- เข้าด่านสตอรี่ 1 Normal
	place   = { path = nil, args = function(unit, cframe) return { unit, cframe } end },
	upgrade = { path = nil, args = function(unitObj) return { unitObj } end },
	replay  = { path = nil, args = function() return {} end },
}

local CODES = {
	"CELESTIALCOMPASSU21", "SUMMERCOMEBACK", "AACOMEBACK", "APRILFOOLS",
	"MILLIONFAVES", "2BILLIONAA", "2MILLIONFAVES", "NIGHTMAREARENA", "SORRY4SHUTDOWN",
}
local PLACE_PERCENT = 0.10 -- วางตัวที่ 10% ของเส้นทางมอน

--------------------------------------------------------------------
local function find(path)
	if not path then return nil end
	local obj = game
	for part in path:gsub("^game%.", ""):gmatch("[^%.]+") do
		obj = obj and obj:FindFirstChild(part)
	end
	return obj
end

local function fire(def, ...)
	local r = find(def.path)
	if not r then warn("[Farm] ยังไม่ได้ตั้ง/ไม่เจอ remote:", tostring(def.path)) return false end
	local args = def.args(...)
	local ok, res = pcall(function()
		if r:IsA("RemoteFunction") then return r:InvokeServer(table.unpack(args)) end
		r:FireServer(table.unpack(args))
	end)
	if not ok then warn("[Farm] error:", res) end
	return ok, res
end

-- ตำแหน่งที่ X% ของเส้นทางมอน (ต้องเติม: เกมเก็บจุดเส้นทางไว้ที่ไหน)
local function pointOnPath(percent)
	local path = workspace:FindFirstChild("Path") -- TODO: แก้ตามที่เกมใช้จริง
	if not path then return nil end
	local pts = path:GetChildren()
	table.sort(pts, function(a, b) return tonumber(a.Name) < tonumber(b.Name) end)
	if #pts == 0 then return nil end
	local i = math.clamp(math.floor(#pts * percent) + 1, 1, #pts)
	return pts[i].CFrame
end

--------------------------------------------------------------------
local codesDone = false

local function step_claim()
	for _, def in ipairs(REMOTES.claim) do fire(def) task.wait(0.5) end
end

local function step_codes()
	if codesDone then return end
	for _, c in ipairs(CODES) do fire(REMOTES.code, c) task.wait(1.5) end
	codesDone = true
end

local function step_join() fire(REMOTES.join) end

local function step_place()
	local cf = pointOnPath(PLACE_PERCENT)
	if not cf then warn("[Farm] หาเส้นทางไม่เจอ ยังวางตัวไม่ได้") return end
	-- TODO: วนวางตามชื่อตัวใน hotbar ที่ log จับได้
	-- fire(REMOTES.place, "UnitName", cf)
end

local function step_upgrade()
	-- TODO: วนอัปตัวที่วางไว้ ตามที่ log จับได้
end

local function step_replay() fire(REMOTES.replay) end

--------------------------------------------------------------------
-- วนไปเรื่อยๆ
while true do
	step_claim()
	step_codes()
	step_join()
	task.wait(20)       -- รอโหลดด่าน (TODO: เปลี่ยนเป็นเช็คว่าเข้าด่านแล้วจริง)
	step_place()
	step_upgrade()
	task.wait(60)       -- รอจบด่าน (TODO: เช็คหน้าจอผลลัพธ์แทน)
	step_replay()
	task.wait(5)
end
