-- Volt loader (tiny)
-- 1) Upload VoltExecutor_Source.lua to GitHub / a Gist / Pastebin and copy its RAW link.
-- 2) Paste that link between the quotes on the URL line below, then run this file.
-- A "Volt: loading..." badge appears right away; if anything fails, a red box says why.

local function mk(class, props, parent)
	local i = Instance.new(class)
	for k, v in pairs(props) do i[k] = v end
	i.Parent = parent
	return i
end

local function attach(gui)
	local hosts = {}
	if type(gethui) == "function" then
		local ok, h = pcall(gethui)
		if ok and h then hosts[#hosts + 1] = h end
	end
	local okc, cg = pcall(function() return game:GetService("CoreGui") end)
	if okc and cg then hosts[#hosts + 1] = cg end
	local okp, pg = pcall(function()
		return game:GetService("Players").LocalPlayer:FindFirstChildOfClass("PlayerGui")
	end)
	if okp and pg then hosts[#hosts + 1] = pg end
	for _, h in ipairs(hosts) do
		local ok = pcall(function() gui.Parent = h end)
		if ok and gui.Parent ~= nil then return true end
	end
	return false
end

-- instant feedback: proves the script is running
local boot
pcall(function()
	boot = Instance.new("ScreenGui")
	boot.Name = "VoltBoot"
	boot.ResetOnSpawn = false
	boot.DisplayOrder = 1000
	boot.IgnoreGuiInset = true
	local l = mk("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.new(0, 150, 0, 24),
		BackgroundColor3 = Color3.fromRGB(20, 16, 28),
		BorderSizePixel = 0,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextColor3 = Color3.fromRGB(176, 140, 255),
		Text = "Volt: loading...",
	}, boot)
	mk("UICorner", { CornerRadius = UDim.new(0, 8) }, l)
	attach(boot)
end)
local function clearBoot()
	if boot then pcall(function() boot:Destroy() end) end
end

local function showFatal(title, message)
	message = tostring(message)
	clearBoot()
	pcall(warn, "[Volt] " .. title .. ": " .. message)
	pcall(function()
		local gui = Instance.new("ScreenGui")
		gui.Name = "VoltError"
		gui.ResetOnSpawn = false
		gui.DisplayOrder = 1000
		gui.IgnoreGuiInset = true
		local frame = mk("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.new(0, 440, 0, 230),
			BackgroundColor3 = Color3.fromRGB(20, 16, 28),
			BorderSizePixel = 0,
		}, gui)
		mk("UICorner", { CornerRadius = UDim.new(0, 10) }, frame)
		mk("UIStroke", { Color = Color3.fromRGB(255, 92, 104), Thickness = 2 }, frame)
		local cam = workspace.CurrentCamera
		local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
		if vp.X < 300 or vp.Y < 200 then vp = Vector2.new(1280, 720) end
		mk("UIScale", { Scale = math.max(0.4, math.min(1, (vp.X - 20) / 440, (vp.Y - 20) / 230)) }, frame)
		mk("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 14, 0, 8),
			Size = UDim2.new(1, -28, 0, 22),
			Font = Enum.Font.GothamBold,
			TextSize = 15,
			TextColor3 = Color3.fromRGB(255, 92, 104),
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = "Volt couldn't start - " .. title,
		}, frame)
		mk("TextBox", {
			Position = UDim2.new(0, 14, 0, 36),
			Size = UDim2.new(1, -28, 1, -88),
			BackgroundColor3 = Color3.fromRGB(12, 10, 18),
			BorderSizePixel = 0,
			Font = Enum.Font.Code,
			TextSize = 11,
			TextColor3 = Color3.fromRGB(235, 235, 245),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true,
			MultiLine = true,
			ClearTextOnFocus = false,
			TextEditable = false,
			Text = message,
		}, frame)
		local function btn(text, x)
			local b = mk("TextButton", {
				Position = UDim2.new(1, x, 1, -42),
				Size = UDim2.new(0, 90, 0, 30),
				BackgroundColor3 = Color3.fromRGB(138, 93, 246),
				BorderSizePixel = 0,
				Font = Enum.Font.GothamBold,
				TextSize = 13,
				TextColor3 = Color3.new(1, 1, 1),
				Text = text,
			}, frame)
			mk("UICorner", { CornerRadius = UDim.new(0, 6) }, b)
			return b
		end
		local copyBtn, closeBtn = btn("Copy", -200), btn("Close", -104)
		copyBtn.MouseButton1Click:Connect(function()
			if type(setclipboard) == "function" then
				pcall(setclipboard, message)
				copyBtn.Text = "Copied"
			else
				copyBtn.Text = "No clipboard"
			end
		end)
		closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)
		attach(gui)
	end)
end

local URL = "PASTE_YOUR_RAW_LINK_HERE"

local function download(url)
	local errs = {}
	local req = request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)
	if type(req) == "function" then
		local ok, r = pcall(req, { Url = url, Method = "GET" })
		if ok and type(r) == "table" and (r.StatusCode == nil or r.StatusCode == 200)
			and type(r.Body) == "string" and #r.Body > 0 then
			return r.Body
		end
		errs[#errs + 1] = ok and ("HTTP " .. tostring(type(r) == "table" and r.StatusCode or "?")) or tostring(r)
	end
	local ok, res = pcall(function() return game:HttpGet(url) end)
	if ok and type(res) == "string" and #res > 0 then return res end
	errs[#errs + 1] = tostring(res)
	return nil, table.concat(errs, " | ")
end

if URL:find("PASTE_YOUR", 1, true) then
	return showFatal("no link yet", "Open this loader, paste your RAW link between the quotes on the URL line, then run it again.")
end
local src, derr = download(URL)
if not src then return showFatal("download failed", derr) end
if src:sub(1, 1) == "<" then
	return showFatal("wrong link", "That link returned a web page, not the script. Use the RAW link (GitHub: the Raw button; Pastebin: pastebin.com/raw/...).")
end
if type(loadstring) ~= "function" then
	return showFatal("no loadstring", "This executor does not provide loadstring, which Volt needs in order to start.")
end
local fn, err = loadstring(src, "Volt")
if not fn then return showFatal("compile error", err) end
local ok, e = xpcall(fn, function(m) return debug.traceback(tostring(m), 2) end)
if ok then clearBoot() else showFatal("runtime error", e) end
