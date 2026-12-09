repeat task.wait() until game:IsLoaded()

if not (hookmetamethod and getnamecallmethod and checkcaller) then
	warn("[Logger] executor นี้ไม่รองรับ hookmetamethod/getnamecallmethod/checkcaller ใช้ไม่ได้")
	return
end

local FILE = "remote_log.txt"
local canWrite = (writefile and appendfile) and true or false
if canWrite then pcall(writefile, FILE, "") end

local IGNORE = { "ping", "heartbeat", "mouse", "camera", "move" }

local function ignored(name)
	name = name:lower()
	for _, w in ipairs(IGNORE) do
		if name:find(w) then return true end
	end
	return false
end

local function ser(v, depth)
	depth = depth or 0
	local t = typeof(v)
	if t == "string" then return string.format("%q", v) end
	if t == "table" then
		if depth > 2 then return "{...}" end
		local parts, n = {}, 0
		for k, x in pairs(v) do
			n += 1
			if n > 12 then table.insert(parts, "...") break end
			table.insert(parts, "[" .. ser(k, depth + 1) .. "]=" .. ser(x, depth + 1))
		end
		return "{" .. table.concat(parts, ", ") .. "}"
	end
	if t == "Instance" then return "Instance<" .. v:GetFullName() .. ">" end
	return tostring(v)
end

local last = {}
local old
old = hookmetamethod(game, "__namecall", function(self, ...)
	local method = getnamecallmethod()
	if (method == "FireServer" or method == "InvokeServer") and not checkcaller() then
		pcall(function()
			local path = self:GetFullName()
			if not ignored(self.Name) then
				local args = table.pack(...)
				local parts = {}
				for i = 1, args.n do parts[i] = ser(args[i]) end
				local line = method .. " " .. path .. " (" .. table.concat(parts, ", ") .. ")"
				if last[path] ~= line then
					last[path] = line
					print("[Logger] " .. line)
					if canWrite then appendfile(FILE, line .. "\n") end
				end
			end
		end)
	end
	return old(self, ...)
end)

print("[Logger] พร้อมแล้ว ทำสิ่งที่ต้องการในเกมเอง 1 รอบ แล้วส่ง log มา")
