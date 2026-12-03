-- Volt Executor - full source.
-- Upload THIS file somewhere that gives a RAW link (GitHub, Gist, Pastebin), then use VoltLoader.lua.
-- (You can also run it directly, but a huge paste may get cut off in some executors.)

local Players, UIS, RunService, HttpService, TeleportService, LogService, Workspace, lp, VERSION, DEX_URL, IY_URL, W, H, TITLE_H, NAV_H
local STATUS_H, BODY_Y, BODY_H, PAD, CW, FOLDER, SCRIPTS_DIR, WORKSPACE_FILE, SLOTS, THEMES, ACCENTS, GOTHAM, GOTHAM_B, GOTHAM_K, FONT_FAMILIES
local EDITOR_FONTS, SIZE_MULT, SIZE_NAMES, CORNER_NAMES, CORNER_FACTOR, HUB_COUNTS, FILTER_NAMES, FIT_NAMES, TOGGLE_KEYS, START_PAGES, DEFAULTS, settings, C, clampSettings, applyThemeColors
local conns, connect, new, round, stroke, tween, accentHooks, hook, acc, nextOrder, isPress, isMove, compile, getAsset, lastNetError
local fetch, fetchBinary, esc, hashStr, ensureDir, ensureFolder, readJson, writeJson, debouncer, saveSettings, execName, logoAsset, makeLogo, highlight
do
-- Volt Executor UI v5
-- Tabs: Editor / Hub / Home / Console (Executor + Output) / Settings
-- 22 themes, custom background image, editor with syntax highlighting, ScriptBlox hub with images.
-- Mouse + touch. Re-running replaces the old window.

Players = game:GetService("Players")
UIS = game:GetService("UserInputService")
local TweenService    = game:GetService("TweenService")
RunService = game:GetService("RunService")
HttpService = game:GetService("HttpService")
TeleportService = game:GetService("TeleportService")
LogService = game:GetService("LogService")
Workspace = game:GetService("Workspace")
lp = Players.LocalPlayer

VERSION = "2.0"
DEX_URL = "https://scriptblox.com/raw/Universal-Script-Dex-PlusPlus-Decompiler-Fix-206651"
IY_URL = "https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"

-- layout
W, H = 580, 320
TITLE_H, NAV_H, STATUS_H = 28, 30, 22
BODY_Y = TITLE_H + NAV_H
BODY_H = H - BODY_Y - STATUS_H
PAD = 10
CW = W - PAD * 2

FOLDER = "VoltUI"
SCRIPTS_DIR = FOLDER .. "/scripts"
local SETTINGS_FILE = FOLDER .. "/settings.json"
WORKSPACE_FILE = FOLDER .. "/workspace.json"

-- Volt logo (128px PNG). Written to VoltUI/logo.png at startup when the executor allows file access.
local LOGO_B64 = [[
iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAMAAAD04JH5AAAAkFBMVEX///////7+/v79/f37+/vy8vK9vb2Hd62JZuKMYPWJX/SK
X+9/YcmKXfaLXfSKXfSLXfKMW/OIXPJrVp1WRnxCNV8yJVEdHR4cGSAZGRkZGBkXGhsYGBgXGRQYFx0XFxgZFxcXFxcWFxcXFxUa
FCUVFBoWFhYVFBQSEhIQERcREREREQsVDiIPDQ8KCQ0GBQekpa9PAAAGXElEQVR42u2ZbXOqOhSFKSIFAoLyYlMTIoQXtaj//9/d
ldDa9px7p3rmRGbuyEw/1A/m6V57rb1DrWrix3oAPAAeAA+AB8AD4AHwAPg/Awghed0KKcVUADXn7Us5HYDE+UXRy2oyANk2WdNP
VQEhqpchywY6EYAQgu+LsNhV9SQuEBCga8J0kN0kNhSl5OWQeVlLJ8oBIcsh97yifa0mqgDvi9BPh00pJwLYNqnv5fuNmEgCONCL
w6LcTDQLWFt4SyjwspFTACCDmjRYevnby4bfH6Cu2wYCrPywkWU5QQUwBOFAEvnZniOO7g4gS6EcuIq9YscrzsV9ATB7RTmkZLVC
CyINubwrAAaflLzNvdVyRbI9rcrqrhIIzjEDIACJkwUUYPfeCQEg+OuQeqvFAgps77+UyrqmcCBZLBPE8E/9ZwBAlBssIWS1XPph
IbjBCkguyvq3A6Qo2yYkJABANmxMAlQd57L+fQmAAISQJNYtaBCA0bLnr+2vn9Z8BweSJFEx3AlpDqA7lnkzsF9sVsu+CVX5fQIF
tq/mXNCt82MeFntRdVh+L70utAOT5WIRYBczCECP+XzdhF7WtDXmHW6AYwNs1QxKkojEftqUjBvrAXp+trJz5nlpMaAX5TjxhI5A
BRCoQQgAUz3Aqs613VMRRkGYD+WrYIzi2ZRNiuOTxSJCCHTs50n8pwBQwHGc/JSRFYEM+xfKNYBaQiIUAABpK/VeZAKg6+jp2Zpb
z+ciDALiQwaKGURf0AA4PYqjZeTlu21VXXX+nwB067nlzOZrTP0oWBHIIDcvZYMGWJA4iiLEcNNvr/2+2wHoKbNmtmM9n1ToIHdJ
2rSUwoFkkcR4EMP7rTkARk+u5Vgzy0XTBckSVSdhMRyVAxcLnJ8kXvG2FeYAdlDAfnqa2dk5J8slSVBzL8MWCAtGCdEx/CbNASgF
HMvCj3tqQj8hgR9BCY/4sGCMEI49KCC3BgFcDWA789GJvh/FJAgCP4jRgugDDxltrAc6dljP7ZmlSzA6MVGdjx/VfwCISTrQtjT1
nrBTMezYGsDWTkzUsag+mlE98UrtYhgQxiQ4uJYuADSw0nOhpk+iAWINkESIYdkaA1AxPJ5vKSceEf+rBVHu00+0QDS2TFTSlARa
gfF8+2mGgZB70D25AMQEClB2wzfeBsAQw/Y7gHbiuVEDIb48AUKgvekrrRs9mM/GFtQaYCCcMAJJcDl/hV2sNgrgWp8AT6MTCYk+
AJIlQmBjDkDH8EUBlEA70U8uAMtl2HBmDkAPQusLgIPVrMAe+gGAK/HApUGAo/u1ACoK3L16GXBxAbbh6yPgZgB6KDAILetbDfIz
nDhaMFEvJVhTSmMA5/RbAcaBcGpSX5UgwjhWMbwx14Ts4P4KoNpwn41dgOsAdjFeG7MhPRaO/T4HbMex7bELtBPVOpxgG0YL1saa
8HMQqtJbzvtQdnmbjQC4kB14WRoD6Lovg9B13wlmsxwlwC6mFZBS3GaCGwB0DOvj9VKOy8HHaoaZqFYzFQL0xuNvAVh/DkLkz4me
M52KjjMv9ljQ4wDLccsqYwCsRwzPPqbgiaEiBWRw9GqmnLjC/YB3nTGAzxhW1tuxrlrvdkoG9etbToh6M2kWYGxBOFAJoD8aZdAD
IUQKFbtGGJNADULb/gi/93+FsfVZyTBz+32GXazhpTmASwyrZbhnn+HUP8OVyole3rJXZkwC+hHD6s0AvSzplPZKBvc8pNgE6NYY
gI5h+/06sr6cwpi6rBausz4V2AQoNQfwHsNwYPc7XO/CiU3JOTUogV4GZxDgSH+7LfWHfN3X3CAAYtixvzvgm0VejxLHc2YOYIxh
CNB3/5K2sqK4DaIDuCGA9/uIiv3jf/w3XOhXprIykwNQQHWAijxa/eXnOoCzGjtqBv31868C0PcRGGC+PkwCwDBzLMe6zKAJAI56
8LtHA+dfA0B3hfKAWgImAlAhMLeNCHBdE/buGIHdNAD67bztflkC7g2g3s5/WQLuDaC24RmWAEPn/wjQqfuI5VI2FYDygD2HAGwi
AH0fgQBdNRGAuo+4XWfs/J8Bzq5THGk1FQA7rJ30vK4mA0ALumdWTQbAWOcWJzodAGI4O5lzwBUV6Aujf/4VPdCbtOBVQVRNWwHz
zwPgAfAAeAA8AB4AD4DpAQ4TP/8AHGzNAQzvgxcAAAAASUVORK5CYII=
]]

-- ---------- themes ----------
SLOTS = { "bg", "editor", "surface", "surface2", "surface3", "border", "track", "text", "sub", "dim", "accent" }

local function c255(x) return math.clamp(math.floor(x + 0.5), 0, 255) end
local function shade(rgb, d) return Color3.fromRGB(c255(rgb[1] + d), c255(rgb[2] + d), c255(rgb[3] + d)) end
local function mix(a, b, t)
	return Color3.fromRGB(c255(a[1] + (b[1] - a[1]) * t), c255(a[2] + (b[2] - a[2]) * t), c255(a[3] + (b[3] - a[3]) * t))
end

-- name, background rgb, accent rgb, (optional) text rgb
local THEME_DEFS = {
	{ "Volt Purple", { 13, 11, 20 },  { 138, 93, 246 } },
	{ "Amethyst",    { 18, 14, 28 },  { 178, 125, 255 } },
	{ "Royal",       { 12, 10, 30 },  { 110, 80, 255 } },
	{ "Orchid",      { 24, 12, 30 },  { 214, 100, 240 } },
	{ "Midnight",    { 10, 14, 26 },  { 88, 130, 255 } },
	{ "Ocean",       { 8, 18, 24 },   { 30, 190, 210 } },
	{ "Ice",         { 12, 18, 28 },  { 140, 205, 255 } },
	{ "Forest",      { 10, 20, 14 },  { 60, 200, 120 } },
	{ "Matcha",      { 16, 20, 12 },  { 150, 205, 100 } },
	{ "Cyber",       { 6, 12, 8 },    { 0, 235, 120 }, { 205, 255, 225 } },
	{ "Gold",        { 20, 17, 10 },  { 240, 190, 60 } },
	{ "Sunset",      { 24, 14, 12 },  { 255, 140, 60 } },
	{ "Crimson",     { 22, 10, 12 },  { 230, 60, 70 } },
	{ "Rose",        { 26, 14, 18 },  { 244, 143, 177 } },
	{ "Sakura",      { 24, 16, 22 },  { 255, 175, 205 } },
	{ "Nord",        { 46, 52, 64 },  { 136, 192, 208 } },
	{ "Dracula",     { 40, 42, 54 },  { 189, 147, 249 } },
	{ "Gruvbox",     { 40, 40, 40 },  { 250, 189, 47 } },
	{ "Slate",       { 30, 34, 42 },  { 120, 160, 220 } },
	{ "Mocha",       { 30, 22, 20 },  { 210, 150, 110 } },
	{ "Graphite",    { 18, 18, 21 },  { 170, 170, 182 } },
	{ "AMOLED",      { 0, 0, 0 },     { 160, 130, 255 } },
}

local function buildTheme(def)
	local bg, ac = def[2], def[3]
	local text = def[4] or { 236, 236, 246 }
	local th = {
		name = def[1],
		bg = shade(bg, 0), editor = shade(bg, 3), surface = shade(bg, 8), surface2 = shade(bg, 16),
		surface3 = shade(bg, 27), border = shade(bg, 37), track = shade(bg, 48),
		text = Color3.fromRGB(text[1], text[2], text[3]),
		sub = mix(text, bg, 0.42), dim = mix(text, bg, 0.66),
		accent = Color3.fromRGB(ac[1], ac[2], ac[3]),
	}
	-- every slot must be a unique color (the theme switcher maps old slots to new ones by value)
	local seen = {}
	for _, k in ipairs(SLOTS) do
		local c = th[k]
		local r, g, b = c255(c.R * 255), c255(c.G * 255), c255(c.B * 255)
		local guard = 0
		while seen[r .. "," .. g .. "," .. b] and guard < 30 do
			b = math.min(255, b + 1)
			guard += 1
		end
		seen[r .. "," .. g .. "," .. b] = true
		th[k] = Color3.fromRGB(r, g, b)
	end
	return th
end

THEMES = {}
for i, d in ipairs(THEME_DEFS) do THEMES[i] = buildTheme(d) end

ACCENTS = {
	{ "Purple", Color3.fromRGB(138, 93, 246) },
	{ "Blue",   Color3.fromRGB(88, 130, 255) },
	{ "Green",  Color3.fromRGB(50, 200, 120) },
	{ "Red",    Color3.fromRGB(236, 70, 84) },
	{ "Orange", Color3.fromRGB(255, 150, 60) },
	{ "Cyan",   Color3.fromRGB(40, 190, 230) },
	{ "Pink",   Color3.fromRGB(255, 100, 170) },
	{ "Yellow", Color3.fromRGB(250, 205, 70) },
}

-- fonts: role "r" regular, "b" bold, "k" black. Missing enum names fall back to Gotham.
local function enumFont(name, fallback)
	local ok, f = pcall(function() return Enum.Font[name] end)
	if ok and f then return f end
	return fallback
end
GOTHAM, GOTHAM_B, GOTHAM_K = Enum.Font.Gotham, Enum.Font.GothamBold, Enum.Font.GothamBlack
FONT_FAMILIES = {
	{ "Gotham", GOTHAM, GOTHAM_B, GOTHAM_K },
	{ "Source Sans", enumFont("SourceSans", GOTHAM), enumFont("SourceSansBold", GOTHAM_B), enumFont("SourceSansBold", GOTHAM_K) },
	{ "Ubuntu", enumFont("Ubuntu", GOTHAM), enumFont("Ubuntu", GOTHAM_B), enumFont("Ubuntu", GOTHAM_K) },
	{ "Roboto", enumFont("Roboto", GOTHAM), enumFont("Roboto", GOTHAM_B), enumFont("Roboto", GOTHAM_K) },
	{ "Nunito", enumFont("Nunito", GOTHAM), enumFont("Nunito", GOTHAM_B), enumFont("Nunito", GOTHAM_K) },
	{ "Arial", enumFont("Arial", GOTHAM), enumFont("ArialBold", GOTHAM_B), enumFont("ArialBold", GOTHAM_K) },
	{ "Titillium", enumFont("TitilliumWeb", GOTHAM), enumFont("TitilliumWeb", GOTHAM_B), enumFont("TitilliumWeb", GOTHAM_K) },
	{ "Jura", enumFont("Jura", GOTHAM), enumFont("Jura", GOTHAM_B), enumFont("Jura", GOTHAM_K) },
}
EDITOR_FONTS = {
	{ "Code", Enum.Font.Code },
	{ "Roboto Mono", enumFont("RobotoMono", Enum.Font.Code) },
	{ "Source Sans", enumFont("SourceSans", Enum.Font.Code) },
}

-- option lists used by the settings
SIZE_MULT = { 0.75, 0.9, 1.1 }
SIZE_NAMES = { "Small", "Medium", "Large" }
CORNER_NAMES = { "Rounded", "Soft", "Sharp" }
CORNER_FACTOR = { 1, 0.5, 0 }
HUB_COUNTS = { 5, 10, 15, 20 }
FILTER_NAMES = { "All messages", "Warnings + errors", "Errors only" }
FIT_NAMES = { "Fill", "Fit", "Stretch" }
TOGGLE_KEYS = { "RightShift", "RightControl", "Insert", "Delete", "Home", "End", "Backquote" }
START_PAGES = { "Editor", "Search", "Home", "Console", "Settings" }

-- ---------- settings ----------
DEFAULTS = {
	-- appearance
	theme = 1, accentOverride = 1, size = 2, opacity = 1, corners = 1, uiFont = 1,
	animations = true, windowBorder = true, showVersion = true,
	-- background
	bgEnabled = true, bgUrl = "", bgStrength = 0.55, bgPanel = 0.35, bgFit = 1,
	-- editor
	highlight = true, lineNumbers = true, wordWrap = false, restoreTabs = true, confirmClose = true,
	cursorInfo = true, hlLimit = 12000, fontSize = 12, editorFont = 1,
	-- execute
	clearOnExecute = false, execTime = true, spawnThread = true, hideOnExecute = false,
	-- hub
	thumbs = true, autoLoadHub = true, hubResults = 4, hideKey = false, hidePaid = false,
	verifiedOnly = false, confirmHub = false,
	-- console
	captureOutput = true, timestamps = true, newestFirst = true, maxLines = 150, outFilter = 1,
	consoleFontSize = 11,
	-- interface
	toasts = true, toastTime = 3, toastMax = 3, floatBtn = true, toggleKey = 1, lockWindow = false,
	rememberPos = true, posX = 0, posY = 0, startMinimized = false, startPage = 1, statsBar = true,
	-- game
	fpsUnlock = false, fpsCap = 240, antiAfk = false,
}
settings = {}
for k, v in pairs(DEFAULTS) do settings[k] = v end

C = { good = Color3.fromRGB(80, 214, 140), bad = Color3.fromRGB(255, 92, 104), warn = Color3.fromRGB(255, 190, 80) }

function clampSettings()
	settings.theme = math.clamp(math.floor(settings.theme), 1, #THEMES)
	settings.accentOverride = math.clamp(math.floor(settings.accentOverride), 1, #ACCENTS + 1)
	settings.size = math.clamp(math.floor(settings.size), 1, #SIZE_MULT)
	settings.corners = math.clamp(math.floor(settings.corners), 1, #CORNER_FACTOR)
	settings.uiFont = math.clamp(math.floor(settings.uiFont), 1, #FONT_FAMILIES)
	settings.editorFont = math.clamp(math.floor(settings.editorFont), 1, #EDITOR_FONTS)
	settings.hubResults = math.clamp(math.floor(settings.hubResults), 1, #HUB_COUNTS)
	settings.outFilter = math.clamp(math.floor(settings.outFilter), 1, #FILTER_NAMES)
	settings.bgFit = math.clamp(math.floor(settings.bgFit), 1, #FIT_NAMES)
	settings.toggleKey = math.clamp(math.floor(settings.toggleKey), 1, #TOGGLE_KEYS)
	settings.startPage = math.clamp(math.floor(settings.startPage), 1, #START_PAGES)
	settings.opacity = math.clamp(settings.opacity, 0.5, 1)
	settings.bgStrength = math.clamp(settings.bgStrength, 0.1, 1)
	settings.bgPanel = math.clamp(settings.bgPanel, 0, 0.9)
	settings.fontSize = math.clamp(math.floor(settings.fontSize), 10, 20)
	settings.consoleFontSize = math.clamp(math.floor(settings.consoleFontSize), 9, 16)
	settings.hlLimit = math.clamp(math.floor(settings.hlLimit), 2000, 30000)
	settings.maxLines = math.clamp(math.floor(settings.maxLines), 50, 500)
	settings.toastTime = math.clamp(settings.toastTime, 1, 8)
	settings.toastMax = math.clamp(math.floor(settings.toastMax), 1, 5)
	settings.fpsCap = math.clamp(math.floor(settings.fpsCap), 30, 500)
end

function applyThemeColors()
	local th = THEMES[settings.theme] or THEMES[1]
	for _, k in ipairs(SLOTS) do C[k] = th[k] end
	if settings.accentOverride > 1 then C.accent = ACCENTS[settings.accentOverride - 1][2] end
end

-- ---------- helpers ----------
conns = {}
function connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(conns, c)
	return c
end

function new(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do inst[k] = v end
	inst.Parent = parent
	return inst
end

function round(inst, r)
	new("UICorner", { CornerRadius = UDim.new(0, r or 6) }, inst)
end

function stroke(inst, color, transparency, thickness)
	return new("UIStroke", {
		Color = color or C.border,
		Transparency = transparency or 0,
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, inst)
end

function tween(inst, t, props)
	TweenService:Create(inst, TweenInfo.new(settings.animations and t or 0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

-- accent-colored things register here so accent/theme changes recolor them live
accentHooks = {}
function hook(fn)
	table.insert(accentHooks, fn)
	fn()
end
function acc(inst, prop)
	hook(function() if inst.Parent then inst[prop] = C.accent end end)
	return inst
end

local orderCounters = {}
function nextOrder(parent)
	orderCounters[parent] = (orderCounters[parent] or 0) + 1
	return orderCounters[parent]
end

function isPress(i)
	return i.UserInputType == Enum.UserInputType.MouseButton1
		or i.UserInputType == Enum.UserInputType.Touch
end
function isMove(i)
	return i.UserInputType == Enum.UserInputType.MouseMovement
		or i.UserInputType == Enum.UserInputType.Touch
end

function compile(src)
	if type(loadstring) ~= "function" then
		return nil, "loadstring is not available in this executor"
	end
	return loadstring(src)
end

local req = request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)
getAsset = getcustomasset or getsynasset

local BROWSER_HEADERS = {
	["User-Agent"] = "Mozilla/5.0 (Linux; Android 13; Pixel 7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0 Mobile Safari/537.36",
	["Accept"] = "application/json, image/*, text/plain, */*",
	["Referer"] = "https://scriptblox.com/",
}
lastNetError = ""

-- one place for every download: the executor's request() first (browser-like headers),
-- then game:HttpGet. lastNetError explains the failure when it returns nil.
local function httpRequest(url)
	local errs = {}
	if type(req) == "function" then
		local ok, r = pcall(req, { Url = url, Method = "GET", Headers = BROWSER_HEADERS })
		if ok and type(r) == "table" then
			local code = r.StatusCode
			if (code == nil or code == 200) and type(r.Body) == "string" and #r.Body > 0 then
				lastNetError = ""
				return r.Body
			end
			errs[#errs + 1] = "HTTP " .. tostring(code or "?")
		elseif not ok then
			errs[#errs + 1] = "request: " .. string.sub(tostring(r), 1, 60)
		end
	end
	local ok, res = pcall(function() return game:HttpGet(url) end)
	if ok and type(res) == "string" and #res > 0 then
		lastNetError = ""
		return res
	end
	if not ok then errs[#errs + 1] = string.sub(tostring(res), 1, 80) end
	lastNetError = table.concat(errs, " | ")
	return nil
end
function fetch(url) return httpRequest(url) end
function fetchBinary(url) return httpRequest(url) end

function esc(s)
	return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

function hashStr(s)
	local h = 5381
	for i = 1, #s do h = (h * 33 + s:byte(i)) % 4294967296 end
	return string.format("%08x", h)
end

function ensureDir(path)
	pcall(function()
		if isfolder and makefolder and not isfolder(path) then makefolder(path) end
	end)
end
function ensureFolder() ensureDir(FOLDER) end

function readJson(path)
	local ok, data = pcall(function()
		if type(readfile) == "function" and type(isfile) == "function" and isfile(path) then
			return HttpService:JSONDecode(readfile(path))
		end
	end)
	if ok then return data end
	return nil
end

function writeJson(path, tbl)
	if type(writefile) ~= "function" then return false end
	ensureFolder()
	return (pcall(function() writefile(path, HttpService:JSONEncode(tbl)) end))
end

function debouncer(delay, fn)
	local token = 0
	return function()
		token += 1
		local t = token
		task.delay(delay, function() if t == token then fn() end end)
	end
end

-- load saved settings, then pick the theme colors
do
	local d = readJson(SETTINGS_FILE)
	if type(d) == "table" then
		for k, v in pairs(d) do
			if DEFAULTS[k] ~= nil and type(v) == type(DEFAULTS[k]) then settings[k] = v end
		end
	end
	clampSettings()
	applyThemeColors()
end
saveSettings = debouncer(0.6, function() writeJson(SETTINGS_FILE, settings) end)

execName = "Unknown executor"
pcall(function()
	if type(identifyexecutor) == "function" then
		local n, v = identifyexecutor()
		if n then execName = tostring(n) .. (v and (" " .. tostring(v)) or "") end
	end
end)

-- base64 -> bytes (for the embedded logo)
local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function b64decode(s)
	s = s:gsub("%s", "")
	local lookup = {}
	for i = 1, #B64 do lookup[B64:byte(i)] = i - 1 end
	local out = {}
	for i = 1, #s, 4 do
		local c1, c2, c3, c4 = s:byte(i, i + 3)
		local v1, v2, v3, v4 = lookup[c1], lookup[c2], lookup[c3], lookup[c4]
		if not (v1 and v2) then break end
		local n = bit32.lshift(v1, 18) + bit32.lshift(v2, 12) + bit32.lshift(v3 or 0, 6) + (v4 or 0)
		out[#out + 1] = string.char(bit32.band(bit32.rshift(n, 16), 255))
		if v3 then out[#out + 1] = string.char(bit32.band(bit32.rshift(n, 8), 255)) end
		if v4 then out[#out + 1] = string.char(bit32.band(n, 255)) end
	end
	return table.concat(out)
end

-- (declared above) logoAsset
do
	if type(writefile) == "function" and type(getAsset) == "function" then
		ensureFolder()
		local path = FOLDER .. "/logo.png"
		local ok = pcall(function() writefile(path, b64decode(LOGO_B64)) end)
		if ok then
			local ok2, a = pcall(getAsset, path)
			if ok2 and a then logoAsset = a end
		end
	end
end

-- logo image, or a tinted "V" tile when the executor can't load custom images
function makeLogo(parent, size, pos, corner)
	if logoAsset then
		local img = new("ImageLabel", {
			Size = size,
			Position = pos,
			BackgroundColor3 = Color3.fromRGB(23, 23, 23),
			BorderSizePixel = 0,
			Image = logoAsset,
			ScaleType = Enum.ScaleType.Fit,
		}, parent)
		img:SetAttribute("NoTheme", true)
		round(img, corner)
		return img
	end
	local f = new("Frame", { Size = size, Position = pos, BorderSizePixel = 0 }, parent)
	acc(f, "BackgroundColor3")
	round(f, corner)
	new("TextLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = "V",
		Font = Enum.Font.GothamBlack,
		TextSize = 14,
		TextColor3 = Color3.new(1, 1, 1),
	}, f)
	return f
end

-- ---------- syntax highlighting ----------
local function hex(c)
	return string.format("#%02x%02x%02x",
		math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end
local SYN = {
	keyword = hex(Color3.fromRGB(199, 146, 234)),
	builtin = hex(Color3.fromRGB(130, 170, 255)),
	string  = hex(Color3.fromRGB(195, 232, 141)),
	number  = hex(Color3.fromRGB(247, 140, 108)),
	comment = hex(Color3.fromRGB(92, 99, 112)),
}
local function toSet(list)
	local s = {}
	for _, k in ipairs(list) do s[k] = true end
	return s
end
local KEYWORDS = toSet({
	"and", "break", "do", "else", "elseif", "end", "false", "for", "function", "goto", "if", "in",
	"local", "nil", "not", "or", "repeat", "return", "then", "true", "until", "while", "continue",
})
local BUILTINS = toSet({
	"game", "workspace", "script", "print", "warn", "error", "pcall", "xpcall", "loadstring", "require",
	"pairs", "ipairs", "next", "select", "type", "typeof", "tostring", "tonumber", "setmetatable",
	"getmetatable", "rawget", "rawset", "task", "string", "table", "math", "os", "coroutine", "Instance",
	"Vector3", "Vector2", "CFrame", "Color3", "UDim2", "UDim", "Enum", "getgenv", "getrenv", "Drawing",
	"wait", "spawn", "delay", "tick", "shared", "_G",
})

function highlight(src)
	local out, buf = {}, {}
	local function flush()
		if #buf > 0 then
			out[#out + 1] = esc(table.concat(buf))
			buf = {}
		end
	end
	local function colored(text, color)
		flush()
		out[#out + 1] = '<font color="' .. color .. '">' .. esc(text) .. "</font>"
	end

	local i, len = 1, #src
	while i <= len do
		local c = src:sub(i, i)
		if c == "-" and src:sub(i + 1, i + 1) == "-" then
			local lvl = src:match("^%-%-%[(=*)%[", i)
			local e
			if lvl then
				local _, ce = src:find("]" .. lvl .. "]", i, true)
				e = ce or len
			else
				local nl = src:find("\n", i, true)
				e = nl and (nl - 1) or len
			end
			colored(src:sub(i, e), SYN.comment)
			i = e + 1
		elseif c == '"' or c == "'" then
			local j = i + 1
			while j <= len do
				local d = src:sub(j, j)
				if d == "\\" then
					j += 2
				elseif d == c then
					break
				elseif d == "\n" then
					j -= 1
					break
				else
					j += 1
				end
			end
			if j > len then j = len end
			colored(src:sub(i, j), SYN.string)
			i = j + 1
		elseif c == "[" and src:match("^%[(=*)%[", i) then
			local lvl = src:match("^%[(=*)%[", i)
			local _, ce = src:find("]" .. lvl .. "]", i, true)
			local e = ce or len
			colored(src:sub(i, e), SYN.string)
			i = e + 1
		elseif c:match("%d") then
			local s, e = src:find("^0[xX]%x+", i)
			if not s then s, e = src:find("^%d+%.?%d*[eE]?[%+%-]?%d*", i) end
			colored(src:sub(i, e), SYN.number)
			i = e + 1
		elseif c:match("[%a_]") then
			local _, e = src:find("^[%a_][%w_]*", i)
			local word = src:sub(i, e)
			local prev = src:sub(i - 1, i - 1)
			if KEYWORDS[word] then
				colored(word, SYN.keyword)
			elseif BUILTINS[word] and prev ~= "." and prev ~= ":" then
				colored(word, SYN.builtin)
			else
				buf[#buf + 1] = word
			end
			i = e + 1
		else
			buf[#buf + 1] = c
			i += 1
		end
	end
	flush()
	return table.concat(out)
end


end

local gui, cam, vp, fitScale, root, rootStroke, uiScale, bgImage, makeDraggable, verChip, closeBtn, maxBtn, minBtn, navBar, body
local statusBar, statsLabel, setStatus, execEntries, outEntries, consolePlain, execLabel, execScroll, outLabel, outScroll, renderConsole, log, addOutput, runSource, makeButton
local button, label, sectionHeader, ensureHubLoaded, refreshHome, showPage, addPage
do
-- ---------- root gui ----------
local function candidateHosts()
	local list = {}
	if type(gethui) == "function" then
		local ok, h = pcall(gethui)
		if ok and h then list[#list + 1] = h end
	end
	local ok, cg = pcall(function() return game:GetService("CoreGui") end)
	if ok and cg then list[#list + 1] = cg end
	local pg = lp:FindFirstChildOfClass("PlayerGui")
	if pg then list[#list + 1] = pg end
	return list
end
local hosts = candidateHosts()
for _, h in ipairs(hosts) do
	pcall(function()
		local old = h:FindFirstChild("VoltExecutor")
		if old then old:Destroy() end
	end)
end

gui = new("ScreenGui", {
	Name = "VoltExecutor",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 999,
	IgnoreGuiInset = true,
}, nil)
local attached = false
for _, h in ipairs(hosts) do
	local ok = pcall(function() gui.Parent = h end)
	if ok and gui.Parent ~= nil then
		attached = true
		break
	end
end
if not attached then error("Volt couldn't attach its window to the game (no usable GUI container)") end

cam = Workspace.CurrentCamera
vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
if vp.X < 300 or vp.Y < 200 then vp = Vector2.new(1280, 720) end
function fitScale(m)
	return math.max(0.4, math.min(m, (vp.X - 16) / W, (vp.Y - 16) / H))
end

root = new("Frame", {
	Name = "Window",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, settings.rememberPos and settings.posX or 0, 0.5, settings.rememberPos and settings.posY or 0),
	Size = UDim2.new(0, W, 0, H),
	BackgroundColor3 = C.bg,
	BorderSizePixel = 0,
	Active = true,
}, gui)
round(root, 10)
rootStroke = stroke(root, C.accent, 0.7)
acc(rootStroke, "Color")
uiScale = new("UIScale", { Scale = fitScale(SIZE_MULT[settings.size]) }, root)

-- custom background image (set up in Settings > Background)
bgImage = new("ImageLabel", {
	Name = "Background",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Image = "",
	ScaleType = Enum.ScaleType.Crop,
	ImageTransparency = 0.45,
	Visible = false,
	ZIndex = 0,
}, root)
round(bgImage, 10)

-- drag helper (title bar drags the window, floating button drags itself)
function makeDraggable(handle, target, onTap, onEnd, isLocked)
	local dragging, startInput, startPos = false, nil, nil
	connect(handle.InputBegan, function(i)
		if isPress(i) and not (isLocked and isLocked()) then
			dragging = true
			startInput = i.Position
			startPos = target.Position
		end
	end)
	connect(UIS.InputChanged, function(i)
		if dragging and isMove(i) then
			local d = i.Position - startInput
			target.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + d.X,
				startPos.Y.Scale, startPos.Y.Offset + d.Y
			)
		end
	end)
	connect(UIS.InputEnded, function(i)
		if dragging and isPress(i) then
			dragging = false
			if onTap and (i.Position - startInput).Magnitude < 6 then onTap() end
			if onEnd then onEnd() end
		end
	end)
end

-- ---------- title bar ----------
local topbar = new("Frame", {
	Name = "topbar",
	Size = UDim2.new(1, 0, 0, TITLE_H),
	BackgroundColor3 = C.surface,
	BorderSizePixel = 0,
}, root)
round(topbar, 10)
new("Frame", {
	Position = UDim2.new(0, 0, 1, -10),
	Size = UDim2.new(1, 0, 0, 10),
	BackgroundColor3 = C.surface,
	BorderSizePixel = 0,
}, topbar)

makeLogo(topbar, UDim2.new(0, 20, 0, 20), UDim2.new(0, 8, 0, 4), 5)
new("TextLabel", {
	Position = UDim2.new(0, 34, 0, 0),
	Size = UDim2.new(0, 44, 1, 0),
	BackgroundTransparency = 1,
	Text = "VOLT",
	Font = Enum.Font.GothamBlack,
	TextSize = 14,
	TextColor3 = C.text,
	TextXAlignment = Enum.TextXAlignment.Left,
}, topbar)
verChip = new("TextLabel", {
	Position = UDim2.new(0, 80, 0.5, -8),
	Size = UDim2.new(0, 32, 0, 16),
	BackgroundColor3 = C.surface2,
	BorderSizePixel = 0,
	Text = "v" .. VERSION,
	Font = Enum.Font.GothamBold,
	TextSize = 10,
	TextColor3 = C.sub,
}, topbar)
round(verChip, 8)

local function winButton(text, xFromRight, hoverColor)
	local b = new("TextButton", {
		Position = UDim2.new(1, -xFromRight, 0.5, -10),
		Size = UDim2.new(0, 28, 0, 20),
		BackgroundColor3 = hoverColor or C.surface3,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = text,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = C.sub,
	}, topbar)
	round(b, 5)
	b.MouseEnter:Connect(function() tween(b, 0.12, { BackgroundTransparency = 0, TextColor3 = C.text }) end)
	b.MouseLeave:Connect(function() tween(b, 0.12, { BackgroundTransparency = 1, TextColor3 = C.sub }) end)
	return b
end
closeBtn = winButton("x", 34, C.bad)
maxBtn = winButton("+", 66)
minBtn = winButton("-", 98)

local saveWindowPos = debouncer(0.5, function()
	settings.posX = root.Position.X.Offset
	settings.posY = root.Position.Y.Offset
	saveSettings()
end)
makeDraggable(topbar, root, nil, function()
	if settings.rememberPos then saveWindowPos() end
end, function() return settings.lockWindow end)

-- ---------- nav bar (top tabs) ----------
navBar = new("Frame", {
	Position = UDim2.new(0, 0, 0, TITLE_H),
	Size = UDim2.new(1, 0, 0, NAV_H),
	BackgroundColor3 = C.surface,
	BorderSizePixel = 0,
}, root)
new("Frame", {
	Position = UDim2.new(0, 0, 1, -1),
	Size = UDim2.new(1, 0, 0, 1),
	BackgroundColor3 = C.border,
	BorderSizePixel = 0,
}, navBar)
local navIndicator = new("Frame", {
	Position = UDim2.new(0, PAD + 10, 1, -2),
	Size = UDim2.new(0, 58, 0, 2),
	BorderSizePixel = 0,
}, navBar)
acc(navIndicator, "BackgroundColor3")
round(navIndicator, 1)

body = new("Frame", {
	Position = UDim2.new(0, 0, 0, BODY_Y),
	Size = UDim2.new(1, 0, 0, BODY_H),
	BackgroundTransparency = 1,
}, root)

-- ---------- status bar ----------
statusBar = new("Frame", {
	Position = UDim2.new(0, 0, 1, -STATUS_H),
	Size = UDim2.new(1, 0, 0, STATUS_H),
	BackgroundColor3 = C.surface,
	BorderSizePixel = 0,
}, root)
round(statusBar, 10)
new("Frame", {
	Size = UDim2.new(1, 0, 0, 10),
	BackgroundColor3 = C.surface,
	BorderSizePixel = 0,
}, statusBar)
new("Frame", {
	Size = UDim2.new(1, 0, 0, 1),
	BackgroundColor3 = C.border,
	BorderSizePixel = 0,
}, statusBar)

local statusDot = new("Frame", {
	Position = UDim2.new(0, PAD, 0.5, -3),
	Size = UDim2.new(0, 6, 0, 6),
	BackgroundColor3 = C.good,
	BorderSizePixel = 0,
}, statusBar)
round(statusDot, 3)
local statusText = new("TextLabel", {
	Position = UDim2.new(0, PAD + 12, 0, 0),
	Size = UDim2.new(0, 250, 1, 0),
	BackgroundTransparency = 1,
	Text = "Ready",
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextColor3 = C.sub,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, statusBar)
statsLabel = new("TextLabel", {
	Position = UDim2.new(1, -PAD - 280, 0, 0),
	Size = UDim2.new(0, 280, 1, 0),
	BackgroundTransparency = 1,
	Text = "",
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextColor3 = C.dim,
	TextXAlignment = Enum.TextXAlignment.Right,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, statusBar)

local frames, lastT = 0, os.clock()
connect(RunService.RenderStepped, function()
	frames += 1
	local now = os.clock()
	if now - lastT >= 0.5 then
		statsLabel.Text = string.format("FPS %d   |   %s   |   Place %s",
			math.floor(frames / (now - lastT) + 0.5), execName, tostring(game.PlaceId))
		frames, lastT = 0, now
	end
end)

-- ---------- toasts ----------
local toastHost = new("Frame", {
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -PAD, 1, -STATUS_H - 8),
	Size = UDim2.new(0, 250, 0, 170),
	BackgroundTransparency = 1,
	ZIndex = 50,
}, root)
new("UIListLayout", {
	Padding = UDim.new(0, 6),
	SortOrder = Enum.SortOrder.LayoutOrder,
	HorizontalAlignment = Enum.HorizontalAlignment.Right,
	VerticalAlignment = Enum.VerticalAlignment.Bottom,
}, toastHost)

local toastCount = 0
local function toast(msg, kind)
	if not settings.toasts then return end
	toastCount += 1
	local color = (kind == "err" and C.bad) or (kind == "ok" and C.good) or C.accent

	local live = {}
	for _, ch in ipairs(toastHost:GetChildren()) do
		if ch:IsA("Frame") then table.insert(live, ch) end
	end
	while #live >= settings.toastMax do
		table.remove(live, 1):Destroy()
	end

	local t = new("Frame", {
		Size = UDim2.new(0, 250, 0, 34),
		BackgroundColor3 = C.surface2,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = toastCount,
	}, toastHost)
	round(t, 8)
	local st = stroke(t, C.border, 1)
	local bar = new("Frame", {
		Position = UDim2.new(0, 6, 0, 6),
		Size = UDim2.new(0, 3, 1, -12),
		BackgroundColor3 = color,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, t)
	round(bar, 2)
	local txt = new("TextLabel", {
		Position = UDim2.new(0, 16, 0, 0),
		Size = UDim2.new(1, -22, 1, 0),
		BackgroundTransparency = 1,
		Text = tostring(msg),
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = C.text,
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, t)

	tween(t, 0.2, { BackgroundTransparency = 0 })
	tween(st, 0.2, { Transparency = 0.3 })
	tween(bar, 0.2, { BackgroundTransparency = 0 })
	tween(txt, 0.2, { TextTransparency = 0 })

	task.delay(settings.toastTime, function()
		if not t.Parent then return end
		tween(t, 0.25, { BackgroundTransparency = 1 })
		tween(st, 0.25, { Transparency = 1 })
		tween(bar, 0.25, { BackgroundTransparency = 1 })
		tween(txt, 0.25, { TextTransparency = 1 })
		task.delay(0.3, function() if t.Parent then t:Destroy() end end)
	end)
end

-- ---------- status + the two consoles ----------
function setStatus(text, kind)
	statusText.Text = tostring(text)
	statusDot.BackgroundColor3 = (kind == "err" and C.bad) or (kind == "busy" and C.warn) or C.good
end

execEntries, outEntries = {}, {}
consolePlain = { exec = "", out = "" }
-- (declared above) execLabel, execScroll, outLabel, outScroll
local renderQueued = { exec = false, out = false }

function renderConsole(which)
	local list = (which == "exec") and execEntries or outEntries
	local lbl = (which == "exec") and execLabel or outLabel
	local scr = (which == "exec") and execScroll or outScroll
	if not lbl then return end
	local rich, plain = {}, {}
	local minLevel = (which == "out") and settings.outFilter or 1
	for i = #list, 1, -1 do
		local e = list[i]
		if e.level >= minLevel then
			local ts = settings.timestamps and ('<font color="#5a5a78">' .. e.t .. "</font>  ") or ""
			rich[#rich + 1] = ts .. '<font color="' .. e.color .. '">' .. esc(e.text) .. "</font>"
			plain[#plain + 1] = (settings.timestamps and (e.t .. "  ") or "") .. e.text
			if #rich >= settings.maxLines then break end
		end
	end
	if not settings.newestFirst then
		local n = #rich
		for a = 1, math.floor(n / 2) do
			rich[a], rich[n - a + 1] = rich[n - a + 1], rich[a]
			plain[a], plain[n - a + 1] = plain[n - a + 1], plain[a]
		end
	end
	lbl.Text = table.concat(rich, "\n")
	consolePlain[which] = table.concat(plain, "\n")
	if settings.newestFirst then
		scr.CanvasPosition = Vector2.new(0, 0)
	else
		task.defer(function()
			if scr.Parent then scr.CanvasPosition = Vector2.new(0, math.max(0, scr.AbsoluteCanvasSize.Y)) end
		end)
	end
end

local function queueRender(which)
	if renderQueued[which] then return end
	renderQueued[which] = true
	task.delay(0.1, function()
		renderQueued[which] = false
		renderConsole(which)
	end)
end

local function addEntry(which, text, color, level)
	local list = (which == "exec") and execEntries or outEntries
	list[#list + 1] = { t = os.date("%H:%M:%S"), text = string.sub(tostring(text), 1, 400), color = color, level = level }
	if #list > 500 then table.remove(list, 1) end
	queueRender(which)
end

-- Executor console: everything Volt does (runs, errors, saves, downloads)
function log(msg, kind)
	msg = tostring(msg)
	local color = (kind == "err" and "#ff5c68") or (kind == "ok" and "#50d68c") or "#9a9ab8"
	addEntry("exec", msg, color, kind == "err" and 3 or 1)
	setStatus(msg, kind)
	if kind then toast(msg, kind) end
end

-- Output console: Roblox's own output (print / warn / error) via LogService
function addOutput(msg, mtype)
	local color, level = "#d0d0e2", 1
	if mtype == Enum.MessageType.MessageWarning then
		color, level = "#ffbe50", 2
	elseif mtype == Enum.MessageType.MessageError then
		color, level = "#ff5c68", 3
	elseif mtype == Enum.MessageType.MessageInfo then
		color = "#5aa0ff"
	end
	addEntry("out", msg, color, level)
end

function runSource(name, src)
	local fn, err = compile(src)
	if not fn then return log(name .. ": " .. tostring(err), "err") end
	if settings.clearOnExecute then
		table.clear(execEntries)
		renderConsole("exec")
	end
	setStatus("Executing " .. name .. "...", "busy")
	local function go()
		local t0 = os.clock()
		local ok, e = pcall(fn)
		local ms = math.floor((os.clock() - t0) * 1000 + 0.5)
		if ok then
			log(name .. " executed" .. (settings.execTime and (" in " .. ms .. " ms") or ""), "ok")
			if settings.hideOnExecute and settings.floatBtn then root.Visible = false end
		else
			log(name .. ": " .. tostring(e), "err")
		end
	end
	if settings.spawnThread then task.spawn(go) else go() end
end

-- ---------- UI building blocks ----------
-- variants: "primary" (accent), "secondary", "danger"
function makeButton(parent, text, pos, size, variant)
	variant = variant or "secondary"
	local primary = (variant == "primary")
	local b = new("TextButton", {
		Position = pos,
		Size = size,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = text,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = primary and Color3.new(1, 1, 1) or (variant == "danger" and C.bad or C.text),
	}, parent)
	round(b, 6)
	if not primary then stroke(b, C.border, 0.3) end
	local function base() return primary and C.accent or C.surface2 end
	local function hov() return primary and C.accent:Lerp(Color3.new(1, 1, 1), 0.18) or C.surface3 end
	local over = false
	b.MouseEnter:Connect(function() over = true; tween(b, 0.12, { BackgroundColor3 = hov() }) end)
	b.MouseLeave:Connect(function() over = false; tween(b, 0.12, { BackgroundColor3 = base() }) end)
	hook(function() if b.Parent then b.BackgroundColor3 = over and hov() or base() end end)
	return b
end

function button(parent, text, x, y, w, h, variant)
	return makeButton(parent, text, UDim2.new(0, x, 0, y), UDim2.new(0, w, 0, h), variant)
end

function label(parent, text, x, y, w, h, size, color, font, align)
	return new("TextLabel", {
		Position = UDim2.new(0, x, 0, y),
		Size = UDim2.new(0, w, 0, h),
		BackgroundTransparency = 1,
		Text = text,
		Font = font or Enum.Font.GothamBold,
		TextSize = size or 12,
		TextColor3 = color or C.sub,
		TextXAlignment = align or Enum.TextXAlignment.Left,
	}, parent)
end

function sectionHeader(parent, text)
	return new("TextLabel", {
		Size = UDim2.new(1, -8, 0, 16),
		BackgroundTransparency = 1,
		Text = text,
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		TextColor3 = C.dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = nextOrder(parent),
	}, parent)
end

-- ---------- pages ----------
local pages, navItems = {}, {}
local currentPage = "Editor"
-- (declared above) ensureHubLoaded, refreshHome
local NAV_W = 84

local function refreshNav()
	for n, it in pairs(navItems) do
		it.btn.TextColor3 = (n == currentPage) and C.text or C.sub
	end
end

function showPage(name)
	currentPage = name
	for n, p in pairs(pages) do p.Visible = (n == name) end
	refreshNav()
	local it = navItems[name]
	if it then
		tween(navIndicator, 0.18, {
			Position = UDim2.new(0, it.x + 10, 1, -2),
			Size = UDim2.new(0, NAV_W - 20, 0, 2),
		})
	end
	if name == "Search" and ensureHubLoaded then ensureHubLoaded() end
	if name == "Home" and refreshHome then refreshHome() end
end

function addPage(name, order, scrolling)
	local x = PAD + (order - 1) * (NAV_W + 4)
	local b = new("TextButton", {
		Position = UDim2.new(0, x, 0, 0),
		Size = UDim2.new(0, NAV_W, 0, NAV_H - 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = name,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = C.sub,
	}, navBar)
	b.MouseEnter:Connect(function() if currentPage ~= name then tween(b, 0.12, { TextColor3 = C.text }) end end)
	b.MouseLeave:Connect(function() if currentPage ~= name then tween(b, 0.12, { TextColor3 = C.sub }) end end)
	navItems[name] = { btn = b, x = x }

	local page
	if scrolling then
		page = new("ScrollingFrame", {
			Position = UDim2.new(0, PAD, 0, 6),
			Size = UDim2.new(0, CW, 0, BODY_H - 12),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Visible = false,
		}, body)
		acc(page, "ScrollBarImageColor3")
		new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, page)
	else
		page = new("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Visible = false,
		}, body)
	end
	pages[name] = page
	connect(b.MouseButton1Click, function() showPage(name) end)
	return page
end


end

local infoLabel, applyEditorFonts, applyEditorLayout, applyHighlight, saveWorkspaceNow, newScriptTab, fsOK
do
-- ======================================================
-- EDITOR PAGE
-- ======================================================
local editorPage = addPage("Editor", 1, false)

local tabStrip = new("ScrollingFrame", {
	Position = UDim2.new(0, PAD, 0, 6),
	Size = UDim2.new(0, CW, 0, 24),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 0,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.X,
	ScrollingDirection = Enum.ScrollingDirection.X,
}, editorPage)
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	Padding = UDim.new(0, 4),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, tabStrip)

local editorFrame = new("ScrollingFrame", {
	Name = "scriptbox",
	Position = UDim2.new(0, PAD, 0, 34),
	Size = UDim2.new(0, CW, 0, 164),
	BackgroundColor3 = C.editor,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.XY,
	ScrollingDirection = Enum.ScrollingDirection.XY,
}, editorPage)
acc(editorFrame, "ScrollBarImageColor3")
round(editorFrame, 6)
stroke(editorFrame, C.border, 0.2)

local EDITOR_FONT = EDITOR_FONTS[settings.editorFont][2]

local gutter = new("TextLabel", {
	Size = UDim2.new(0, 32, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	Text = "1",
	Font = EDITOR_FONT,
	TextSize = settings.fontSize,
	TextColor3 = C.dim,
	TextXAlignment = Enum.TextXAlignment.Right,
	TextYAlignment = Enum.TextYAlignment.Top,
}, editorFrame)
new("UIPadding", { PaddingTop = UDim.new(0, 5), PaddingRight = UDim.new(0, 6) }, gutter)

-- highlighted copy of the text, drawn behind the (invisible-text) TextBox
local hlLabel = new("TextLabel", {
	Position = UDim2.new(0, 38, 0, 0),
	Size = UDim2.new(0, 0, 0, 0),
	AutomaticSize = Enum.AutomaticSize.XY,
	BackgroundTransparency = 1,
	RichText = true,
	TextWrapped = false,
	Text = "",
	Font = EDITOR_FONT,
	TextSize = settings.fontSize,
	TextColor3 = C.text,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Visible = false,
	ZIndex = 1,
}, editorFrame)
new("UIPadding", { PaddingTop = UDim.new(0, 5) }, hlLabel)

local box = new("TextBox", {
	Position = UDim2.new(0, 38, 0, 0),
	Size = UDim2.new(1, -42, 0, 160),
	AutomaticSize = Enum.AutomaticSize.XY,
	BackgroundTransparency = 1,
	MultiLine = true,
	ClearTextOnFocus = false,
	TextWrapped = false,
	Text = "",
	PlaceholderText = "-- paste a script here, or pick one from Search",
	PlaceholderColor3 = C.dim,
	Font = EDITOR_FONT,
	TextSize = settings.fontSize,
	TextColor3 = C.text,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	ZIndex = 2,
}, editorFrame)
new("UIPadding", { PaddingTop = UDim.new(0, 5) }, box)

-- (declared above) infoLabel

local function updateHighlight()
	local txt = box.Text
	if settings.highlight and #txt <= settings.hlLimit then
		hlLabel.Text = highlight(txt)
		hlLabel.Visible = true
		box.TextTransparency = 1
	else
		hlLabel.Visible = false
		box.TextTransparency = 0
	end
end

local function updateInfo()
	if not infoLabel then return end
	local txt = box.Text
	local lines = select(2, txt:gsub("\n", "")) + 1
	local pos = box.CursorPosition
	if pos and pos > 0 and #txt <= 200000 then
		local before = txt:sub(1, pos - 1)
		local line = select(2, before:gsub("\n", "")) + 1
		local lastNl = before:match(".*()\n")
		local col = pos - (lastNl or 0)
		infoLabel.Text = string.format("Ln %d, Col %d  |  %d lines", line, col, lines)
	else
		infoLabel.Text = string.format("%d lines  |  %d chars", lines, #txt)
	end
end

-- editor / console fonts and sizes (settings)
function applyEditorFonts()
	local f = EDITOR_FONTS[settings.editorFont][2]
	box.Font, hlLabel.Font, gutter.Font = f, f, f
	box.TextSize, hlLabel.TextSize, gutter.TextSize = settings.fontSize, settings.fontSize, settings.fontSize
	for _, l in ipairs({ execLabel, outLabel }) do
		if l then
			l.Font = f
			l.TextSize = settings.consoleFontSize
		end
	end
end

-- line numbers + word wrap
function applyEditorLayout()
	local showGutter = settings.lineNumbers and not settings.wordWrap
	gutter.Visible = showGutter
	local x = showGutter and 38 or 8
	local wrap = settings.wordWrap
	box.Position = UDim2.new(0, x, 0, 0)
	hlLabel.Position = UDim2.new(0, x, 0, 0)
	box.TextWrapped = wrap
	hlLabel.TextWrapped = wrap
	if wrap then
		box.AutomaticSize = Enum.AutomaticSize.Y
		box.Size = UDim2.new(1, -(x + 6), 0, 160)
		hlLabel.AutomaticSize = Enum.AutomaticSize.Y
		hlLabel.Size = UDim2.new(1, -(x + 6), 0, 0)
		editorFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
		editorFrame.ScrollingDirection = Enum.ScrollingDirection.Y
	else
		box.AutomaticSize = Enum.AutomaticSize.XY
		box.Size = UDim2.new(1, -(x + 4), 0, 160)
		hlLabel.AutomaticSize = Enum.AutomaticSize.XY
		hlLabel.Size = UDim2.new(0, 0, 0, 0)
		editorFrame.AutomaticCanvasSize = Enum.AutomaticSize.XY
		editorFrame.ScrollingDirection = Enum.ScrollingDirection.XY
	end
end

function applyHighlight() updateHighlight() end

-- ---------- script tabs (restored between sessions) ----------
local scriptTabs = { { name = "Script 1", text = "", saved = "" } }
local currentTab, tabCounter = 1, 1
local renderTabs

function saveWorkspaceNow()
	if not settings.restoreTabs then return end
	local out = {}
	for i, s in ipairs(scriptTabs) do
		out[i] = { name = s.name, text = (i == currentTab) and box.Text or s.text, saved = s.saved }
	end
	writeJson(WORKSPACE_FILE, { tabs = out, current = currentTab })
end
local saveWorkspace = debouncer(1, saveWorkspaceNow)

if settings.restoreTabs then
	local d = readJson(WORKSPACE_FILE)
	if type(d) == "table" and type(d.tabs) == "table" and #d.tabs > 0 then
		local restored = {}
		for _, s in ipairs(d.tabs) do
			if type(s) == "table" and type(s.name) == "string" and type(s.text) == "string" then
				table.insert(restored, {
					name = s.name,
					text = s.text,
					saved = (type(s.saved) == "string") and s.saved or s.text,
				})
			end
		end
		if #restored > 0 then
			scriptTabs = restored
			currentTab = math.clamp(math.floor(tonumber(d.current) or 1), 1, #restored)
			tabCounter = #restored
		end
	end
end

local function switchTab(i)
	scriptTabs[currentTab].text = box.Text
	currentTab = i
	box.Text = scriptTabs[i].text
	renderTabs()
	saveWorkspace()
end

function newScriptTab(name, text)
	scriptTabs[currentTab].text = box.Text
	tabCounter += 1
	text = text or ""
	table.insert(scriptTabs, { name = name or ("Script " .. tabCounter), text = text, saved = text })
	currentTab = #scriptTabs
	box.Text = text
	renderTabs()
	saveWorkspace()
	task.defer(function()
		tabStrip.CanvasPosition = Vector2.new(tabStrip.AbsoluteCanvasSize.X, 0)
	end)
end

local function closeScriptTab(i)
	local t = scriptTabs[i]
	local dirty = (i == currentTab and box.Text or t.text) ~= t.saved
	if dirty and settings.confirmClose and not t.confirmClose then
		t.confirmClose = true
		renderTabs()
		task.delay(2.5, function()
			if t.confirmClose then
				t.confirmClose = false
				renderTabs()
			end
		end)
		return
	end
	if #scriptTabs == 1 then
		t.text, t.saved, t.confirmClose = "", "", false
		box.Text = ""
		renderTabs()
		saveWorkspace()
		return
	end
	scriptTabs[currentTab].text = box.Text
	table.remove(scriptTabs, i)
	if currentTab > #scriptTabs then
		currentTab = #scriptTabs
	elseif i < currentTab then
		currentTab -= 1
	end
	box.Text = scriptTabs[currentTab].text
	renderTabs()
	saveWorkspace()
end

function renderTabs()
	for _, ch in ipairs(tabStrip:GetChildren()) do
		if ch:IsA("GuiObject") then ch:Destroy() end
	end
	for i, t in ipairs(scriptTabs) do
		local active = (i == currentTab)
		local dirty = t.text ~= t.saved
		local tb = new("TextButton", {
			Size = UDim2.new(0, 116, 1, 0),
			BackgroundColor3 = active and C.surface3 or C.surface2,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = t.renaming and "" or t.name,
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			TextColor3 = active and C.text or C.sub,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			LayoutOrder = i,
		}, tabStrip)
		round(tb, 6)
		new("UIPadding", {
			PaddingLeft = UDim.new(0, dirty and 18 or 9),
			PaddingRight = UDim.new(0, 24),
		}, tb)
		if active then
			local line = new("Frame", {
				Position = UDim2.new(0, 6, 1, -2),
				Size = UDim2.new(1, -12, 0, 2),
				BorderSizePixel = 0,
			}, tb)
			acc(line, "BackgroundColor3")
		end
		if dirty then
			local dot = new("Frame", {
				Position = UDim2.new(0, 7, 0.5, -3),
				Size = UDim2.new(0, 6, 0, 6),
				BackgroundColor3 = C.warn,
				BorderSizePixel = 0,
			}, tb)
			round(dot, 3)
		end

		local x = new("TextButton", {
			Position = UDim2.new(1, -22, 0.5, -9),
			Size = UDim2.new(0, 18, 0, 18),
			BackgroundTransparency = 1,
			Text = t.confirmClose and "?" or "x",
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextColor3 = t.confirmClose and C.bad or C.dim,
		}, tb)

		if t.renaming and active then
			local rb = new("TextBox", {
				Position = UDim2.new(0, 4, 0, 3),
				Size = UDim2.new(1, -30, 1, -6),
				BackgroundColor3 = C.editor,
				BorderSizePixel = 0,
				Text = t.name,
				ClearTextOnFocus = false,
				Font = Enum.Font.GothamBold,
				TextSize = 11,
				TextColor3 = C.text,
				TextXAlignment = Enum.TextXAlignment.Left,
			}, tb)
			round(rb, 4)
			task.defer(function() if rb.Parent then rb:CaptureFocus() end end)
			rb.FocusLost:Connect(function()
				local n = rb.Text:gsub("^%s+", ""):gsub("%s+$", "")
				if n ~= "" then t.name = string.sub(n, 1, 20) end
				t.renaming = false
				renderTabs()
				saveWorkspace()
			end)
		end

		tb.MouseButton1Click:Connect(function()
			if i ~= currentTab then
				switchTab(i)
			elseif not t.renaming then
				t.renaming = true -- tap the active tab again to rename it
				renderTabs()
			end
		end)
		x.MouseButton1Click:Connect(function() closeScriptTab(i) end)
	end

	local plus = new("TextButton", {
		Size = UDim2.new(0, 26, 1, 0),
		BackgroundColor3 = C.surface2,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "+",
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = C.text,
		LayoutOrder = 9999,
	}, tabStrip)
	round(plus, 6)
	plus.MouseButton1Click:Connect(function() newScriptTab() end)
end
hook(renderTabs)

-- editor text changes: gutter, highlight, info, dirty marker, workspace autosave
connect(box:GetPropertyChangedSignal("Text"), function()
	local n = select(2, box.Text:gsub("\n", "")) + 1
	local nums = table.create(n)
	for i = 1, n do nums[i] = i end
	gutter.Text = table.concat(nums, "\n")
	updateHighlight()
	updateInfo()

	local t = scriptTabs[currentTab]
	if t and t.text ~= box.Text then
		local wasDirty = t.text ~= t.saved
		t.text = box.Text
		if wasDirty ~= (t.text ~= t.saved) then renderTabs() end
		saveWorkspace()
	end
end)
connect(box:GetPropertyChangedSignal("CursorPosition"), updateInfo)

-- ---------- toolbar ----------
local TB_Y = BODY_H - 36
local execBtn  = button(editorPage, "Execute", PAD, TB_Y, 96, 30, "primary")
local clearBtn = button(editorPage, "Clear", PAD + 102, TB_Y, 62, 30)
local pasteBtn = button(editorPage, "Paste", PAD + 170, TB_Y, 62, 30)
local copyBtn  = button(editorPage, "Copy", PAD + 238, TB_Y, 62, 30)
local saveBtn  = button(editorPage, "Save", PAD + 306, TB_Y, 62, 30)
local openBtn  = button(editorPage, "Open", PAD + 374, TB_Y, 62, 30)
infoLabel = label(editorPage, "", PAD + 444, TB_Y, CW - 444, 30, 11, C.dim, Enum.Font.Gotham, Enum.TextXAlignment.Right)

fsOK = type(writefile) == "function" and type(readfile) == "function"
	and type(listfiles) == "function" and type(delfile) == "function" and type(isfile) == "function"

local function safeName(s)
	s = tostring(s):gsub("[^%w%-_ ]", ""):gsub("^%s+", ""):gsub("%s+$", "")
	if s == "" then s = "script" end
	return s
end

local function executeCurrent()
	if box.Text:gsub("%s", "") == "" then return log("Nothing to execute", "err") end
	runSource(scriptTabs[currentTab].name, box.Text)
end

local function saveCurrent()
	if not fsOK then return log("Saving needs file functions your executor doesn't have", "err") end
	local t = scriptTabs[currentTab]
	t.text = box.Text
	local name = safeName(t.name)
	ensureFolder()
	ensureDir(SCRIPTS_DIR)
	local ok = pcall(writefile, SCRIPTS_DIR .. "/" .. name .. ".lua", t.text)
	if ok then
		t.saved = t.text
		renderTabs()
		saveWorkspace()
		log("Saved " .. name .. ".lua", "ok")
	else
		log("Could not save the script", "err")
	end
end

connect(execBtn.MouseButton1Click, executeCurrent)
connect(saveBtn.MouseButton1Click, saveCurrent)
connect(openBtn.MouseButton1Click, function() showPage("Home") end)

connect(clearBtn.MouseButton1Click, function()
	box.Text = ""
	setStatus("Editor cleared")
end)

connect(copyBtn.MouseButton1Click, function()
	if type(setclipboard) ~= "function" then
		return log("setclipboard not supported by your executor", "err")
	end
	setclipboard(box.Text)
	log("Copied to clipboard", "ok")
end)

connect(pasteBtn.MouseButton1Click, function()
	if type(getclipboard) ~= "function" then
		return log("No getclipboard here - long-press the editor and paste", "err")
	end
	local ok, clip = pcall(getclipboard)
	if ok and type(clip) == "string" then
		box.Text = clip
		log("Pasted", "ok")
	else
		log("Could not read clipboard", "err")
	end
end)

-- keyboard shortcuts: F5 = execute, Ctrl+S = save
local function shortcut(i)
	if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
	if i.KeyCode == Enum.KeyCode.F5 then
		executeCurrent()
	elseif i.KeyCode == Enum.KeyCode.S
		and (UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.RightControl)) then
		saveCurrent()
	end
end
connect(box.InputBegan, shortcut)
connect(UIS.InputBegan, function(i, processed)
	if not processed then shortcut(i) end
end)

-- initial editor state
box.Text = scriptTabs[currentTab].text
applyEditorLayout()
applyEditorFonts()
updateHighlight()
updateInfo()


end

local makeSlider, makeSwitch, makeCycle, buttonRow, imgCache, imgKind, searchId
do
-- ======================================================
-- reusable setting rows
-- ======================================================
-- opts: title, min, max, default, fmt(value)->string, onChange(value)
function makeSlider(parent, opts)
	local row = new("Frame", {
		Size = UDim2.new(1, -6, 0, 50),
		BackgroundColor3 = C.surface,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(parent),
	}, parent)
	round(row, 8)
	stroke(row, C.border, 0.3)
	label(row, opts.title, 12, 5, 260, 18, 12, C.text)
	local valueLabel = label(row, "", 200, 5, 100, 18, 11, C.sub, Enum.Font.Gotham, Enum.TextXAlignment.Right)
	valueLabel.Position = UDim2.new(0, 200, 0, 5)
	valueLabel.Size = UDim2.new(1, -212, 0, 18)

	local state = { value = opts.default }
	local hit = new("Frame", {
		Position = UDim2.new(0, 12, 0, 26),
		Size = UDim2.new(1, -24, 0, 20),
		BackgroundTransparency = 1,
		Active = true,
	}, row)
	local track = new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 0, 5),
		BackgroundColor3 = C.track,
		BorderSizePixel = 0,
	}, hit)
	round(track, 3)
	local fill = new("Frame", { Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0 }, track)
	round(fill, 3)

	local function render()
		local r = math.clamp((state.value - opts.min) / (opts.max - opts.min), 0, 1)
		fill.Size = UDim2.new(r, 0, 1, 0)
		valueLabel.Text = opts.fmt and opts.fmt(state.value) or tostring(math.floor(state.value + 0.5))
		fill.BackgroundColor3 = C.accent
	end
	hook(render)

	local function setFromX(x)
		local r = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		state.value = opts.min + (opts.max - opts.min) * r
		render()
		opts.onChange(state.value)
	end

	local dragging = false
	connect(hit.InputBegan, function(i)
		if isPress(i) then dragging = true; setFromX(i.Position.X) end
	end)
	connect(UIS.InputChanged, function(i)
		if dragging and isMove(i) then setFromX(i.Position.X) end
	end)
	connect(UIS.InputEnded, function(i)
		if isPress(i) then dragging = false end
	end)

	return { set = function(v) state.value = v; render() end }
end

function makeSwitch(parent, title, desc, default, onChange)
	local row = new("Frame", {
		Size = UDim2.new(1, -6, 0, 42),
		BackgroundColor3 = C.surface,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(parent),
	}, parent)
	round(row, 8)
	stroke(row, C.border, 0.3)
	label(row, title, 12, 4, 400, 16, 12, C.text)
	label(row, desc, 12, 21, 440, 14, 10, C.sub, Enum.Font.Gotham)
	local sw = new("TextButton", {
		Position = UDim2.new(1, -58, 0.5, -9),
		Size = UDim2.new(0, 46, 0, 18),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		TextColor3 = C.text,
	}, row)
	round(sw, 9)
	local on = default
	local function render()
		sw.Text = on and "ON" or "OFF"
		sw.BackgroundColor3 = on and C.accent or C.track
	end
	hook(render)
	connect(sw.MouseButton1Click, function()
		on = not on
		render()
		onChange(on)
	end)
	return { set = function(v) on = v; render() end }
end

-- tap to cycle through options
function makeCycle(parent, title, desc, options, index, onChange)
	local row = new("Frame", {
		Size = UDim2.new(1, -6, 0, 42),
		BackgroundColor3 = C.surface,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(parent),
	}, parent)
	round(row, 8)
	stroke(row, C.border, 0.3)
	label(row, title, 12, 4, 340, 16, 12, C.text)
	label(row, desc, 12, 21, 340, 14, 10, C.sub, Enum.Font.Gotham)
	local btn = makeButton(row, "", UDim2.new(1, -140, 0.5, -11), UDim2.new(0, 130, 0, 22))
	local function render() btn.Text = tostring(options[index]) end
	connect(btn.MouseButton1Click, function()
		index = index % #options + 1
		render()
		onChange(index)
	end)
	render()
	return { set = function(i) index = i; render() end }
end

-- a row of plain buttons: defs = { {text, fn}, ... }
function buttonRow(parent, defs)
	local row = new("Frame", {
		Size = UDim2.new(1, -6, 0, 32),
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(parent),
	}, parent)
	for i, d in ipairs(defs) do
		local b = button(row, d[1], (i - 1) * 172, 1, 164, 30)
		connect(b.MouseButton1Click, d[2])
	end
end

-- ======================================================
-- SEARCH PAGE (ScriptBlox, pinned IY + Dex, image cards, page arrows)
-- ======================================================
local searchPage = addPage("Search", 2, false)

local searchBox = new("TextBox", {
	Position = UDim2.new(0, PAD, 0, 6),
	Size = UDim2.new(0, CW - 78, 0, 26),
	BackgroundColor3 = C.surface,
	BorderSizePixel = 0,
	Text = "",
	PlaceholderText = "Search ScriptBlox by script or game name...",
	PlaceholderColor3 = C.dim,
	ClearTextOnFocus = false,
	Font = Enum.Font.Gotham,
	TextSize = 12,
	TextColor3 = C.text,
	TextXAlignment = Enum.TextXAlignment.Left,
}, searchPage)
round(searchBox, 6)
stroke(searchBox, C.border, 0.2)
new("UIPadding", { PaddingLeft = UDim.new(0, 10) }, searchBox)

local searchBtn = button(searchPage, "Search", PAD + CW - 70, 6, 70, 26, "primary")

local hubInfo = label(searchPage, "", PAD, 36, CW - 124, 14, 10, C.dim, Enum.Font.GothamBold)

-- page arrows: [<]  1 / 10  [>]
local pagerX = PAD + CW - 112
local prevBtn = button(searchPage, "<", pagerX, 34, 26, 18)
local pageLabel = label(searchPage, "1", pagerX + 28, 34, 56, 18, 11, C.sub, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
local nextBtn = button(searchPage, ">", pagerX + 86, 34, 26, 18)

local grid = new("ScrollingFrame", {
	Position = UDim2.new(0, PAD, 0, 56),
	Size = UDim2.new(0, CW, 0, BODY_H - 60),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, searchPage)
acc(grid, "ScrollBarImageColor3")
new("UIGridLayout", {
	CellSize = UDim2.new(0, 134, 0, 142),
	CellPadding = UDim2.new(0, 8, 0, 8),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, grid)

-- shown instead of the grid when ScriptBlox can't be reached
local errorPanel = new("Frame", {
	Position = UDim2.new(0, PAD, 0, 56),
	Size = UDim2.new(0, CW, 0, BODY_H - 60),
	BackgroundColor3 = C.surface,
	BorderSizePixel = 0,
	Visible = false,
}, searchPage)
round(errorPanel, 8)
stroke(errorPanel, C.border, 0.3)
local errorTitle = label(errorPanel, "Couldn't load scripts", 0, 34, CW, 20, 14, C.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
local errorText = new("TextLabel", {
	Position = UDim2.new(0, 24, 0, 60),
	Size = UDim2.new(1, -48, 0, 62),
	BackgroundTransparency = 1,
	Text = "",
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextColor3 = C.sub,
	TextWrapped = true,
	TextYAlignment = Enum.TextYAlignment.Top,
}, errorPanel)
local retryBtn = button(errorPanel, "Retry", math.floor(CW / 2) - 45, 130, 90, 28, "primary")

local function showHubError(title, detail)
	grid.Visible = false
	errorPanel.Visible = true
	errorTitle.Text = title
	errorText.Text = detail
end
local function hideHubError()
	errorPanel.Visible = false
	grid.Visible = true
end

-- image banner card: [image] / title / game / Run + Edit
local function card(title, sub, order, tile, badge, getSrc)
	local f = new("Frame", {
		BackgroundColor3 = C.surface,
		BorderSizePixel = 0,
		LayoutOrder = order,
	}, grid)
	round(f, 8)
	stroke(f, C.border, 0.3)

	local thumb = new("Frame", {
		Position = UDim2.new(0, 4, 0, 4),
		Size = UDim2.new(1, -8, 0, 71),
		BackgroundColor3 = C.surface3,
		BorderSizePixel = 0,
	}, f)
	round(thumb, 6)
	local letter = new("TextLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = tile,
		Font = Enum.Font.GothamBlack,
		TextSize = 24,
	}, thumb)
	acc(letter, "TextColor3")
	local img = new("ImageLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Crop,
		Visible = false,
		ZIndex = 2,
	}, thumb)
	round(img, 6)
	if badge then
		local bd = new("TextLabel", {
			Position = UDim2.new(0, 4, 0, 4),
			Size = UDim2.new(0, 46, 0, 12),
			BorderSizePixel = 0,
			Text = badge,
			Font = Enum.Font.GothamBold,
			TextSize = 8,
			TextColor3 = Color3.new(1, 1, 1),
			ZIndex = 3,
		}, thumb)
		acc(bd, "BackgroundColor3")
		round(bd, 4)
	end

	new("TextLabel", {
		Position = UDim2.new(0, 6, 0, 78),
		Size = UDim2.new(1, -12, 0, 14),
		BackgroundTransparency = 1,
		Text = title,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, f)
	new("TextLabel", {
		Position = UDim2.new(0, 6, 0, 93),
		Size = UDim2.new(1, -12, 0, 12),
		BackgroundTransparency = 1,
		Text = sub,
		Font = Enum.Font.Gotham,
		TextSize = 10,
		TextColor3 = C.sub,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, f)

	local run = makeButton(f, "Run", UDim2.new(0, 4, 0, 111), UDim2.new(0.5, -6, 0, 25), "primary")
	local edit = makeButton(f, "Edit", UDim2.new(0.5, 2, 0, 111), UDim2.new(0.5, -6, 0, 25))

	local runArmed = false
	run.MouseButton1Click:Connect(function()
		if settings.confirmHub and not runArmed then
			runArmed = true
			run.Text = "Sure?"
			task.delay(3, function()
				if run.Parent then runArmed = false; run.Text = "Run" end
			end)
			return
		end
		runArmed = false
		run.Text = "Run"
		setStatus("Loading " .. title .. "...", "busy")
		task.spawn(function()
			local src = getSrc()
			if not src then return log(title .. ": download failed", "err") end
			runSource(title, src)
		end)
	end)
	edit.MouseButton1Click:Connect(function()
		setStatus("Loading " .. title .. "...", "busy")
		task.spawn(function()
			local src = getSrc()
			if not src then return log(title .. ": download failed", "err") end
			newScriptTab(string.sub(title, 1, 16), src)
			showPage("Editor")
			log("Opened " .. title .. " in the editor", "ok")
		end)
	end)
	return f, img
end

-- pinned (shown first on page 1)
local pinnedCards = {
	(card("Infinite Yield", "Admin commands", 1, "IY", "PINNED", function() return fetch(IY_URL) end)),
	(card("Dex++", "Explorer / decompiler", 2, "D++", "PINNED", function() return fetch(DEX_URL) end)),
}

-- thumbnails: download -> writefile -> getcustomasset
local hasImgFiles = type(writefile) == "function"
	and type(isfile) == "function"
	and type(getAsset) == "function"
imgCache = {}
local warnedNoImg = false

local function absoluteUrl(u)
	if type(u) ~= "string" or u == "" then return nil end
	if u:sub(1, 4) == "http" then return u end
	if u:sub(1, 1) ~= "/" then u = "/" .. u end
	return "https://scriptblox.com" .. u -- e.g. /images/script/<id>.jpg
end

function imgKind(d)
	local b1, b2 = d:byte(1, 2)
	if b1 == 0xFF and b2 == 0xD8 then return "jpg" end
	if b1 == 0x89 and b2 == 0x50 then return "png" end
	if d:sub(1, 4) == "GIF8" then return "gif" end
	if d:sub(1, 4) == "RIFF" and d:sub(9, 12) == "WEBP" then return "webp" end
	return nil
end

local function getThumb(rawUrl)
	local url = absoluteUrl(rawUrl)
	if not url then return nil end
	if imgCache[url] ~= nil then return imgCache[url] or nil end
	ensureFolder()
	local base = FOLDER .. "/img_" .. hashStr(url)
	for _, ext in ipairs({ "jpg", "png" }) do
		if isfile(base .. "." .. ext) then
			local ok, a = pcall(getAsset, base .. "." .. ext)
			if ok and a then imgCache[url] = a; return a end
		end
	end
	local data = fetchBinary(url)
	local kind = data and imgKind(data)
	if kind ~= "jpg" and kind ~= "png" then -- gif / webp can't be shown by Roblox
		imgCache[url] = false
		return nil
	end
	local path = base .. "." .. kind
	if not pcall(writefile, path, data) then imgCache[url] = false; return nil end
	local ok, a = pcall(getAsset, path)
	if ok and a then imgCache[url] = a; return a end
	imgCache[url] = false
	return nil
end

local results = {}
searchId = 0

local function clearResults()
	for _, r in ipairs(results) do r:Destroy() end
	results = {}
end

local function getEntrySource(e)
	if type(e.script) == "string" and #e.script > 0 then return e.script end
	if e.slug then return fetch("https://scriptblox.com/raw/" .. e.slug) end
	return nil
end

-- paging state
local hubMode, hubQuery, hubPageNum = "latest", "", 1
local hubTotal, hubHasNext = nil, false

local function buildUrl()
	local per = HUB_COUNTS[settings.hubResults]
	if hubMode == "search" then
		return "https://scriptblox.com/api/script/search?max=" .. per .. "&page=" .. hubPageNum
			.. "&q=" .. HttpService:UrlEncode(hubQuery)
	end
	return "https://scriptblox.com/api/script/fetch?max=" .. per .. "&page=" .. hubPageNum
end

local function pagerFlags()
	local canPrev = hubPageNum > 1
	local canNext
	if hubTotal then canNext = hubPageNum < hubTotal else canNext = hubHasNext end
	return canPrev, canNext
end

local function updatePager()
	pageLabel.Text = hubTotal and (hubPageNum .. " / " .. hubTotal) or tostring(hubPageNum)
	local canPrev, canNext = pagerFlags()
	prevBtn.TextColor3 = canPrev and C.text or C.dim
	nextBtn.TextColor3 = canNext and C.text or C.dim
	for _, p in ipairs(pinnedCards) do p.Visible = (hubPageNum == 1) end
end

local function loadHubPage()
	searchId += 1
	local id = searchId
	clearResults()
	hideHubError()
	grid.CanvasPosition = Vector2.new(0, 0)
	hubInfo.Text = "LOADING..."
	updatePager()

	task.spawn(function()
		local bodyText = fetch(buildUrl())
		if id ~= searchId then return end
		if not bodyText then
			hubInfo.Text = "REQUEST FAILED."
			showHubError("Couldn't reach ScriptBlox",
				"No reply" .. (lastNetError ~= "" and (" (" .. lastNetError .. ")") or "")
				.. ". Check your connection, or your executor may be blocking web requests.")
			return log("ScriptBlox request failed " .. lastNetError, "err")
		end
		local ok, data = pcall(function() return HttpService:JSONDecode(bodyText) end)
		local result = ok and type(data) == "table" and data.result
		local scripts = result and result.scripts
		if type(scripts) ~= "table" then
			hubInfo.Text = "UNEXPECTED REPLY."
			if bodyText:sub(1, 1) == "<" then
				showHubError("ScriptBlox blocked the request",
					"It answered with a web page instead of data (usually Cloudflare protection). Wait a minute and press Retry.")
			else
				showHubError("ScriptBlox sent something unreadable",
					"The reply wasn't the data Volt expected: " .. string.sub(bodyText, 1, 90))
			end
			return log("Bad response from ScriptBlox", "err")
		end

		hubTotal = tonumber(result.totalPages)
		hubHasNext = #scripts >= HUB_COUNTS[settings.hubResults]
		updatePager()

		if #scripts == 0 then
			hubInfo.Text = (hubPageNum > 1) and "NO MORE RESULTS." or "NO RESULTS."
			return
		end
		hubInfo.Text = (hubMode == "search") and ('RESULTS FOR "' .. string.upper(hubQuery) .. '"') or "LATEST SCRIPTS"

		local pending = {}
		for i, e in ipairs(scripts) do
			local hidden = (settings.hideKey and e.key)
				or (settings.hidePaid and e.scriptType == "paid")
				or (settings.verifiedOnly and not e.verified)
			if not hidden then
				local title = tostring(e.title or "Untitled")
				local g = type(e.game) == "table" and e.game or nil
				local tags = {}
				if e.verified then table.insert(tags, "verified") end
				if e.key then table.insert(tags, "KEY") end
				if e.scriptType == "paid" then table.insert(tags, "paid") end
				local sub = (g and g.name) or "Universal"
				if #tags > 0 then sub = sub .. " | " .. table.concat(tags, ", ") end

				local f, img = card(title, sub, 10 + i, string.upper(string.sub(title, 1, 1)), nil,
					function() return getEntrySource(e) end)
				table.insert(results, f)
				local urls = {}
				for _, u in ipairs(table.pack(e.image or false, e.img or false, e.imageUrl or false, e.thumbnail or false, (g and g.imageUrl) or false, (g and g.image) or false)) do
					if type(u) == "string" and u ~= "" then urls[#urls + 1] = u end
				end
				table.insert(pending, { img = img, urls = urls })
			end
		end
		if #pending == 0 then hubInfo.Text = hubInfo.Text .. "  (ALL HIDDEN BY YOUR FILTERS)" end

		if not settings.thumbs then return end
		if not hasImgFiles then
			if not warnedNoImg then
				warnedNoImg = true
				log("Thumbnails need writefile + getcustomasset (not available here)", "err")
			end
			return
		end

		-- images fill in one by one, silently (a message only appears if none could be downloaded)
		local attempted, shown = 0, 0
		for _, item in ipairs(pending) do
			if id ~= searchId then return end
			for _, u in ipairs(item.urls) do
				attempted += 1
				local asset = getThumb(u)
				if id ~= searchId then return end
				if asset and item.img.Parent then
					item.img.Image = asset
					item.img.Visible = true
					shown += 1
					break
				end
			end
		end
		if attempted > 0 and shown == 0 then
			log("Couldn't download script thumbnails" .. (lastNetError ~= "" and (" (" .. lastNetError .. ")") or ""))
		end
	end)
end

local function search()
	local q = searchBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
	hubPageNum = 1
	if q == "" then
		hubMode, hubQuery = "latest", ""
	else
		hubMode, hubQuery = "search", q
	end
	loadHubPage()
end

local hubLoaded = false
function ensureHubLoaded()
	if hubLoaded then return end
	hubLoaded = true
	if settings.autoLoadHub then
		loadHubPage()
	else
		hubInfo.Text = "SEARCH ABOVE TO BROWSE SCRIPTS"
	end
end

connect(prevBtn.MouseButton1Click, function()
	local canPrev = pagerFlags()
	if canPrev then
		hubPageNum -= 1
		loadHubPage()
	end
end)
connect(nextBtn.MouseButton1Click, function()
	local _, canNext = pagerFlags()
	if canNext then
		hubPageNum += 1
		loadHubPage()
	end
end)
connect(searchBtn.MouseButton1Click, search)
connect(retryBtn.MouseButton1Click, function() loadHubPage() end)
connect(searchBox.FocusLost, function(enter) if enter then search() end end)


end


do
-- ======================================================
-- HOME PAGE (welcome + saved scripts)
-- ======================================================
local homePage = addPage("Home", 3, true)

do
	local row = new("Frame", {
		Size = UDim2.new(1, -6, 0, 56),
		BackgroundColor3 = C.surface,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(homePage),
	}, homePage)
	round(row, 8)
	stroke(row, C.border, 0.3)
	makeLogo(row, UDim2.new(0, 36, 0, 36), UDim2.new(0, 10, 0, 10), 9)
	label(row, "Welcome back, " .. lp.DisplayName, 56, 9, 290, 18, 13, C.text, Enum.Font.GothamBlack)
	label(row, "Volt v" .. VERSION .. "   |   " .. execName, 56, 29, 290, 14, 10, C.sub, Enum.Font.Gotham)
	local newBtn = makeButton(row, "New script", UDim2.new(1, -222, 0.5, -12), UDim2.new(0, 100, 0, 24), "primary")
	local findBtn = makeButton(row, "Search scripts", UDim2.new(1, -116, 0.5, -12), UDim2.new(0, 106, 0, 24))
	connect(newBtn.MouseButton1Click, function()
		newScriptTab()
		showPage("Editor")
	end)
	connect(findBtn.MouseButton1Click, function() showPage("Search") end)
end

sectionHeader(homePage, "SAVED SCRIPTS")
local savedInfo = new("TextLabel", {
	Size = UDim2.new(1, -6, 0, 16),
	BackgroundTransparency = 1,
	Text = "",
	Font = Enum.Font.GothamBold,
	TextSize = 10,
	TextColor3 = C.sub,
	TextXAlignment = Enum.TextXAlignment.Left,
	LayoutOrder = nextOrder(homePage),
}, homePage)

local savedRows = {}

function refreshHome()
	for _, r in ipairs(savedRows) do r:Destroy() end
	savedRows = {}
	if not fsOK then
		savedInfo.Text = "Your executor doesn't support file functions, so saving is unavailable."
		return
	end
	ensureFolder()
	ensureDir(SCRIPTS_DIR)
	local ok, files = pcall(listfiles, SCRIPTS_DIR)
	if not ok or type(files) ~= "table" then
		savedInfo.Text = "Couldn't read the saved scripts folder."
		return
	end
	local list = {}
	for _, p in ipairs(files) do
		local low = p:lower()
		if low:match("%.lua$") or low:match("%.txt$") then table.insert(list, p) end
	end
	table.sort(list)
	if #list == 0 then
		savedInfo.Text = "Nothing saved yet. Write a script in the Editor and press Save."
		return
	end
	savedInfo.Text = #list .. " saved script(s)"

	for i, path in ipairs(list) do
		local file = path:match("([^/\\]+)$") or path
		local display = file:gsub("%.lua$", ""):gsub("%.txt$", "")
		local row = new("Frame", {
			Size = UDim2.new(1, -6, 0, 34),
			BackgroundColor3 = C.surface,
			BorderSizePixel = 0,
			LayoutOrder = 10 + i,
		}, homePage)
		round(row, 8)
		stroke(row, C.border, 0.3)
		new("TextLabel", {
			Position = UDim2.new(0, 12, 0, 0),
			Size = UDim2.new(1, -210, 1, 0),
			BackgroundTransparency = 1,
			Text = display,
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextColor3 = C.text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)

		local run = makeButton(row, "Run", UDim2.new(1, -192, 0.5, -12), UDim2.new(0, 58, 0, 24), "primary")
		local open = makeButton(row, "Edit", UDim2.new(1, -130, 0.5, -12), UDim2.new(0, 58, 0, 24))
		local del = makeButton(row, "Delete", UDim2.new(1, -68, 0.5, -12), UDim2.new(0, 60, 0, 24), "danger")

		local function readSrc()
			local okr, src = pcall(readfile, path)
			if okr and type(src) == "string" then return src end
			log("Could not read " .. display, "err")
			return nil
		end
		run.MouseButton1Click:Connect(function()
			local src = readSrc()
			if src then runSource(display, src) end
		end)
		open.MouseButton1Click:Connect(function()
			local src = readSrc()
			if src then
				newScriptTab(string.sub(display, 1, 16), src)
				showPage("Editor")
				log("Opened " .. display, "ok")
			end
		end)
		local armed = false
		del.MouseButton1Click:Connect(function()
			if not armed then
				armed = true
				del.Text = "Sure?"
				task.delay(3, function()
					if del.Parent then armed = false; del.Text = "Delete" end
				end)
				return
			end
			pcall(delfile, path)
			log("Deleted " .. display, "ok")
			refreshHome()
		end)
		table.insert(savedRows, row)
	end
end

-- ======================================================
-- CONSOLE PAGE: Executor console + Roblox Output console
-- ======================================================
local consolePage = addPage("Console", 4, false)
local PW = math.floor((CW - 8) / 2)

local function makeConsole(x, title, which)
	local panel = new("Frame", {
		Position = UDim2.new(0, x, 0, 6),
		Size = UDim2.new(0, PW, 0, BODY_H - 12),
		BackgroundColor3 = C.surface,
		BorderSizePixel = 0,
	}, consolePage)
	round(panel, 8)
	stroke(panel, C.border, 0.3)

	label(panel, title, 10, 5, 140, 16, 11, C.text)
	local clear = makeButton(panel, "Clear", UDim2.new(1, -94, 0, 4), UDim2.new(0, 42, 0, 18))
	local copy = makeButton(panel, "Copy", UDim2.new(1, -48, 0, 4), UDim2.new(0, 42, 0, 18))
	clear.TextSize, copy.TextSize = 10, 10
	new("Frame", {
		Position = UDim2.new(0, 0, 0, 26),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.border,
		BorderSizePixel = 0,
	}, panel)

	local scr = new("ScrollingFrame", {
		Position = UDim2.new(0, 0, 0, 28),
		Size = UDim2.new(1, 0, 1, -28),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, panel)
	acc(scr, "ScrollBarImageColor3")
	local lbl = new("TextLabel", {
		Position = UDim2.new(0, 8, 0, 4),
		Size = UDim2.new(1, -16, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		RichText = true,
		TextWrapped = true,
		Text = "",
		Font = EDITOR_FONTS[settings.editorFont][2],
		TextSize = settings.consoleFontSize,
		TextColor3 = C.sub,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
	}, scr)

	connect(clear.MouseButton1Click, function()
		table.clear((which == "exec") and execEntries or outEntries)
		renderConsole(which)
	end)
	connect(copy.MouseButton1Click, function()
		if type(setclipboard) ~= "function" then
			return log("setclipboard not supported by your executor", "err")
		end
		setclipboard(consolePlain[which])
		log(title .. " copied to clipboard", "ok")
	end)
	return scr, lbl
end

execScroll, execLabel = makeConsole(PAD, "Executor", "exec")
outScroll, outLabel = makeConsole(PAD + PW + 8, "Output (Roblox)", "out")

-- Roblox output: recent history, then live messages
pcall(function()
	local history = LogService:GetLogHistory()
	for i = math.max(1, #history - 99), #history do
		addOutput(history[i].message, history[i].messageType)
	end
end)
connect(LogService.MessageOut, function(message, mtype)
	if settings.captureOutput then addOutput(message, mtype) end
end)

renderConsole("exec")
renderConsole("out")


end

local settingsPage, float, big, refreshers, appliers, changed, refreshControls, applyScale, considerPanel, bgToken, loadBackground, applyCorner, applyFontTo, applyFps, rerenderConsoles
local applyAll, maxBtnRef, resetAll, exportSettings, importSettings
do
-- ======================================================
-- SETTINGS ENGINE: themes, background, corners, fonts, game utilities
-- ======================================================
settingsPage = addPage("Settings", 5, false)

-- (declared above) float
big = false
refreshers, appliers = {}, {}

function changed(key)
	saveSettings()
	local f = appliers[key]
	if f then f() end
end
function refreshControls()
	for _, f in ipairs(refreshers) do f() end
end

function applyScale(animate)
	local target = fitScale(SIZE_MULT[settings.size] * (big and 1.25 or 1))
	if animate then
		tween(uiScale, 0.2, { Scale = target })
	else
		uiScale.Scale = target
	end
end
local function applyOpacity() root.BackgroundTransparency = 1 - settings.opacity end

-- ---------- themes ----------
-- Switching a theme maps every old theme color on screen to the matching new one (by value).
-- Anything tagged NoTheme (theme previews, the logo) is skipped.
local function themed(d)
	local p = d
	while p and p ~= gui do
		if p:GetAttribute("NoTheme") then return false end
		p = p.Parent
	end
	return true
end

local function remapColor(c, old)
	for _, k in ipairs(SLOTS) do
		if old[k] == c then return C[k] end
	end
	return c
end

local function retheme(old)
	for _, d in ipairs(gui:GetDescendants()) do
		if themed(d) then
			if d:IsA("GuiObject") then
				local nc = remapColor(d.BackgroundColor3, old)
				if nc ~= d.BackgroundColor3 then d.BackgroundColor3 = nc end
			end
			if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
				local nc = remapColor(d.TextColor3, old)
				if nc ~= d.TextColor3 then d.TextColor3 = nc end
			end
			if d:IsA("TextBox") then
				local nc = remapColor(d.PlaceholderColor3, old)
				if nc ~= d.PlaceholderColor3 then d.PlaceholderColor3 = nc end
			end
			if d:IsA("ScrollingFrame") then
				local nc = remapColor(d.ScrollBarImageColor3, old)
				if nc ~= d.ScrollBarImageColor3 then d.ScrollBarImageColor3 = nc end
			end
			if d:IsA("UIStroke") then
				local nc = remapColor(d.Color, old)
				if nc ~= d.Color then d.Color = nc end
			end
		end
	end
end

local function applyTheme()
	local old = {}
	for _, k in ipairs(SLOTS) do old[k] = C[k] end
	applyThemeColors()
	retheme(old)
	for _, h in ipairs(accentHooks) do pcall(h) end
end
appliers.theme = applyTheme
appliers.accentOverride = applyTheme

-- ---------- panel transparency (so a background image shows through) ----------
local panelSet = setmetatable({}, { __mode = "k" })
local panelActive, panelAlpha = false, 0

local function isPanelColor(c)
	return c == C.surface or c == C.surface2 or c == C.editor
end
function considerPanel(d)
	if not panelActive or not d:IsA("GuiObject") then return end
	if not panelSet[d] and d.BackgroundTransparency == 0 and isPanelColor(d.BackgroundColor3) and themed(d) then
		panelSet[d] = true
		d.BackgroundTransparency = panelAlpha
	end
end
local function setPanelAlpha(a)
	panelAlpha = a
	if a > 0 then
		if not panelActive then
			panelActive = true
			for _, d in ipairs(gui:GetDescendants()) do considerPanel(d) end
		end
		for d in pairs(panelSet) do
			if d.Parent then d.BackgroundTransparency = a end
		end
	else
		panelActive = false
		for d in pairs(panelSet) do
			if d.Parent then d.BackgroundTransparency = 0 end
		end
		panelSet = setmetatable({}, { __mode = "k" })
	end
end

-- ---------- background image ----------
local FIT_TYPES = { Enum.ScaleType.Crop, Enum.ScaleType.Fit, Enum.ScaleType.Stretch }

local function applyBgVisual()
	bgImage.ImageTransparency = 1 - settings.bgStrength
	bgImage.ScaleType = FIT_TYPES[settings.bgFit]
	local active = settings.bgEnabled and bgImage.Image ~= ""
	bgImage.Visible = active
	setPanelAlpha(active and settings.bgPanel or 0)
end

bgToken = 0
function loadBackground(src)
	bgToken += 1
	local my = bgToken
	src = tostring(src or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if src == "" then
		bgImage.Image = ""
		applyBgVisual()
		return
	end
	if not (type(writefile) == "function" and type(getAsset) == "function") then
		return log("Background images need writefile + getcustomasset", "err")
	end
	setStatus("Loading background...", "busy")
	task.spawn(function()
		local data
		if src:match("^https?://") then
			data = fetchBinary(src)
		else
			pcall(function()
				if isfile and isfile(src) then data = readfile(src) end
			end)
		end
		if my ~= bgToken then return end
		if not data then return log("Couldn't load that image (check the link or file name)", "err") end
		local kind = imgKind(data)
		if kind == "gif" then return log("Roblox can't display GIFs - use a PNG or JPG instead", "err") end
		if kind == "webp" then return log("Roblox can't display WebP - use a PNG or JPG instead", "err") end
		if kind ~= "jpg" and kind ~= "png" then return log("That isn't a PNG or JPG image", "err") end
		ensureFolder()
		local path = FOLDER .. "/bg_" .. hashStr(src) .. "." .. kind
		if not pcall(writefile, path, data) then return log("Couldn't save the background image", "err") end
		local ok, asset = pcall(getAsset, path)
		if not ok or not asset then return log("Couldn't load the background image", "err") end
		bgImage.Image = asset
		applyBgVisual()
		log("Background applied", "ok")
	end)
end

appliers.bgStrength = applyBgVisual
appliers.bgPanel = applyBgVisual
appliers.bgFit = applyBgVisual
appliers.bgEnabled = function()
	if settings.bgEnabled and bgImage.Image == "" and settings.bgUrl ~= "" then
		loadBackground(settings.bgUrl)
	else
		applyBgVisual()
	end
end

-- ---------- corners ----------
local cornerBase = setmetatable({}, { __mode = "k" })
function applyCorner(u)
	local base = cornerBase[u]
	if not base then
		base = u.CornerRadius.Offset
		cornerBase[u] = base
	end
	if base >= 5 and base <= 8 then -- panels and buttons; window, pills and dots keep their shape
		u.CornerRadius = UDim.new(0, math.floor(base * CORNER_FACTOR[settings.corners] + 0.5))
	end
end
local function applyCorners()
	for _, d in ipairs(gui:GetDescendants()) do
		if d:IsA("UICorner") then applyCorner(d) end
	end
end
appliers.corners = applyCorners

-- ---------- interface font ----------
function applyFontTo(d)
	if not (d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox")) then return end
	local role = d:GetAttribute("fr")
	if not role then
		local f = d.Font
		if f == GOTHAM then role = "r"
		elseif f == GOTHAM_B then role = "b"
		elseif f == GOTHAM_K then role = "k"
		else role = "x" end
		d:SetAttribute("fr", role)
	end
	if role == "x" then return end
	local fam = FONT_FAMILIES[settings.uiFont] or FONT_FAMILIES[1]
	d.Font = (role == "r" and fam[2]) or (role == "b" and fam[3]) or fam[4]
end
local function applyUiFont()
	for _, d in ipairs(gui:GetDescendants()) do applyFontTo(d) end
end
appliers.uiFont = applyUiFont

-- ---------- game utilities ----------
function applyFps()
	if type(setfpscap) ~= "function" then
		if settings.fpsUnlock then
			settings.fpsUnlock = false
			refreshControls()
			log("setfpscap not supported by your executor", "err")
		end
		return
	end
	setfpscap(settings.fpsUnlock and settings.fpsCap or 60)
end

local afkConn
local function applyAntiAfk()
	if afkConn then
		afkConn:Disconnect()
		afkConn = nil
	end
	if settings.antiAfk then
		local ok, vu = pcall(function() return game:GetService("VirtualUser") end)
		if ok and vu then
			afkConn = lp.Idled:Connect(function()
				pcall(function()
					vu:CaptureController()
					vu:ClickButton2(Vector2.new())
				end)
			end)
			table.insert(conns, afkConn)
		end
	end
end

-- ---------- simple appliers ----------
appliers.opacity = applyOpacity
appliers.size = function() applyScale(true) end
appliers.windowBorder = function() rootStroke.Enabled = settings.windowBorder end
appliers.showVersion = function() verChip.Visible = settings.showVersion end
appliers.highlight = applyHighlight
appliers.hlLimit = applyHighlight
appliers.lineNumbers = applyEditorLayout
appliers.wordWrap = applyEditorLayout
appliers.cursorInfo = function() infoLabel.Visible = settings.cursorInfo end
appliers.fontSize = applyEditorFonts
appliers.editorFont = applyEditorFonts
appliers.consoleFontSize = applyEditorFonts
function rerenderConsoles()
	renderConsole("exec")
	renderConsole("out")
end
appliers.timestamps = rerenderConsoles
appliers.newestFirst = rerenderConsoles
appliers.maxLines = rerenderConsoles
appliers.outFilter = rerenderConsoles
appliers.floatBtn = function() if float then float.Visible = settings.floatBtn end end
appliers.statsBar = function() statsLabel.Visible = settings.statsBar end
appliers.fpsUnlock = applyFps
appliers.fpsCap = applyFps
appliers.antiAfk = applyAntiAfk

function applyAll()
	applyScale(false)
	applyOpacity()
	applyCorners()
	applyUiFont()
	rootStroke.Enabled = settings.windowBorder
	verChip.Visible = settings.showVersion
	applyEditorLayout()
	applyEditorFonts()
	applyHighlight()
	infoLabel.Visible = settings.cursorInfo
	statsLabel.Visible = settings.statsBar
	if float then float.Visible = settings.floatBtn end
	rerenderConsoles()
	applyAntiAfk()
end

-- ---------- reset / export / import ----------
-- (declared above) maxBtnRef

function resetAll()
	for k, v in pairs(DEFAULTS) do settings[k] = v end
	big = false
	if maxBtnRef then maxBtnRef.Text = "+" end
	applyTheme()
	applyAll()
	bgToken += 1
	bgImage.Image = ""
	applyBgVisual()
	if type(setfpscap) == "function" then pcall(setfpscap, 60) end
	refreshControls()
	saveSettings()
	log("Settings reset", "ok")
end

function exportSettings()
	if type(setclipboard) ~= "function" then
		return log("setclipboard not supported by your executor", "err")
	end
	setclipboard(HttpService:JSONEncode(settings))
	log("Settings copied to clipboard", "ok")
end

function importSettings()
	if type(getclipboard) ~= "function" then
		return log("getclipboard not supported by your executor", "err")
	end
	local ok, text = pcall(getclipboard)
	local ok2, data = false, nil
	if ok and type(text) == "string" then
		ok2, data = pcall(function() return HttpService:JSONDecode(text) end)
	end
	if not ok2 or type(data) ~= "table" then
		return log("Clipboard doesn't contain exported Volt settings", "err")
	end
	local n = 0
	for k, v in pairs(data) do
		if DEFAULTS[k] ~= nil and type(v) == type(DEFAULTS[k]) then
			settings[k] = v
			n += 1
		end
	end
	clampSettings()
	applyTheme()
	applyAll()
	if settings.bgEnabled and settings.bgUrl ~= "" then
		loadBackground(settings.bgUrl)
	else
		bgImage.Image = ""
		applyBgVisual()
	end
	refreshControls()
	saveSettings()
	log("Imported " .. n .. " settings", "ok")
end


end


do
-- ======================================================
-- SETTINGS PAGE (categories)
-- ======================================================
local CATS = { "Appearance", "Background", "Editor", "Execute", "Search", "Console", "Interface", "Game", "Data" }

local catBar = new("ScrollingFrame", {
	Position = UDim2.new(0, PAD, 0, 6),
	Size = UDim2.new(0, CW, 0, 24),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 0,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.X,
	ScrollingDirection = Enum.ScrollingDirection.X,
}, settingsPage)
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	Padding = UDim.new(0, 4),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, catBar)

local catPages, catChips = {}, {}
local currentCat = "Appearance"

local function refreshCats()
	for n, b in pairs(catChips) do
		local a = (n == currentCat)
		b.BackgroundColor3 = a and C.accent or C.surface2
		b.TextColor3 = a and Color3.new(1, 1, 1) or C.sub
	end
end
hook(refreshCats)

local function showCat(name)
	currentCat = name
	for n, p in pairs(catPages) do p.Visible = (n == name) end
	refreshCats()
end

local function addCat(name, order)
	local chip = new("TextButton", {
		Size = UDim2.new(0, #name * 7 + 22, 1, 0),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = name,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		LayoutOrder = order,
	}, catBar)
	round(chip, 6)
	local page = new("ScrollingFrame", {
		Position = UDim2.new(0, PAD, 0, 34),
		Size = UDim2.new(0, CW, 0, BODY_H - 40),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = false,
	}, settingsPage)
	acc(page, "ScrollBarImageColor3")
	new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, page)
	catPages[name], catChips[name] = page, chip
	connect(chip.MouseButton1Click, function() showCat(name) end)
	return page
end

-- controls bound to a settings key
local function bindSwitch(parent, key, title, desc)
	local s = makeSwitch(parent, title, desc, settings[key], function(on)
		settings[key] = on
		changed(key)
	end)
	table.insert(refreshers, function() s.set(settings[key]) end)
end

local function bindSlider(parent, key, title, min, max, step, fmt)
	local s
	s = makeSlider(parent, {
		title = title, min = min, max = max, default = settings[key], fmt = fmt,
		onChange = function(v)
			if step then
				v = math.floor(v / step + 0.5) * step
				s.set(v)
			end
			settings[key] = v
			changed(key)
		end,
	})
	table.insert(refreshers, function() s.set(settings[key]) end)
end

local function bindCycle(parent, key, title, desc, options)
	local c = makeCycle(parent, title, desc, options, settings[key], function(i)
		settings[key] = i
		changed(key)
	end)
	table.insert(refreshers, function() c.set(settings[key]) end)
end

local function pct(v) return math.floor(v * 100 + 0.5) .. "%" end

-- option name lists
local accentNames = { "Theme default" }
for _, a in ipairs(ACCENTS) do table.insert(accentNames, a[1]) end
local fontNames, editorFontNames, hubCountNames = {}, {}, {}
for _, f in ipairs(FONT_FAMILIES) do table.insert(fontNames, f[1]) end
for _, f in ipairs(EDITOR_FONTS) do table.insert(editorFontNames, f[1]) end
for _, n in ipairs(HUB_COUNTS) do table.insert(hubCountNames, tostring(n)) end

-- ---------- Appearance ----------
local pAppear = addCat("Appearance", 1)
sectionHeader(pAppear, "THEME")

local gallery = new("Frame", {
	Size = UDim2.new(1, -6, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	LayoutOrder = nextOrder(pAppear),
}, pAppear)
gallery:SetAttribute("NoTheme", true)
new("UIGridLayout", {
	CellSize = UDim2.new(0, 132, 0, 38),
	CellPadding = UDim2.new(0, 8, 0, 8),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, gallery)

local themeStrokes = {}
for i, th in ipairs(THEMES) do
	local b = new("TextButton", {
		BackgroundColor3 = th.bg,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = i,
	}, gallery)
	round(b, 8)
	themeStrokes[i] = new("UIStroke", {
		Color = th.border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, b)
	local mini = new("Frame", {
		Position = UDim2.new(0, 5, 0, 5),
		Size = UDim2.new(0, 34, 1, -10),
		BackgroundColor3 = th.surface2,
		BorderSizePixel = 0,
	}, b)
	round(mini, 5)
	local bar = new("Frame", {
		Position = UDim2.new(0, 5, 0, 5),
		Size = UDim2.new(1, -10, 0, 6),
		BackgroundColor3 = th.accent,
		BorderSizePixel = 0,
	}, mini)
	round(bar, 3)
	new("TextLabel", {
		Position = UDim2.new(0, 46, 0, 0),
		Size = UDim2.new(1, -50, 1, 0),
		BackgroundTransparency = 1,
		Text = th.name,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = th.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, b)
	connect(b.MouseButton1Click, function()
		settings.theme = i
		changed("theme")
	end)
end
hook(function()
	for i, st in ipairs(themeStrokes) do
		local sel = (i == settings.theme)
		st.Color = sel and C.accent or THEMES[i].border
		st.Thickness = sel and 2 or 1
	end
end)

sectionHeader(pAppear, "COLORS AND LAYOUT")
bindCycle(pAppear, "accentOverride", "Accent color", "Override the theme's accent color", accentNames)
bindCycle(pAppear, "size", "UI size", "Also shrinks automatically on small screens", SIZE_NAMES)
bindSlider(pAppear, "opacity", "Window opacity", 0.5, 1, nil, pct)
bindCycle(pAppear, "corners", "Corner style", "Rounded, soft or sharp edges", CORNER_NAMES)
bindCycle(pAppear, "uiFont", "Interface font", "Changes the text style across the whole UI", fontNames)
bindSwitch(pAppear, "animations", "Animations", "Hover effects and tab transitions")
bindSwitch(pAppear, "windowBorder", "Window border", "Accent outline around the window")
bindSwitch(pAppear, "showVersion", "Version badge", "Shows the version next to the title")

-- ---------- Background ----------
local pBg = addCat("Background", 2)
sectionHeader(pBg, "CUSTOM BACKGROUND")
bindSwitch(pBg, "bgEnabled", "Use background image", "Shows your image behind the whole UI")

local bgBox
do
	local row = new("Frame", {
		Size = UDim2.new(1, -6, 0, 70),
		BackgroundColor3 = C.surface,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(pBg),
	}, pBg)
	round(row, 8)
	stroke(row, C.border, 0.3)
	label(row, "Image link or file", 12, 4, 300, 16, 12, C.text)
	label(row, "A PNG/JPG link, or a file name in your executor's workspace folder", 12, 20, 460, 14, 10, C.sub, Enum.Font.Gotham)
	bgBox = new("TextBox", {
		Position = UDim2.new(0, 12, 0, 38),
		Size = UDim2.new(1, -24, 0, 24),
		BackgroundColor3 = C.editor,
		BorderSizePixel = 0,
		Text = settings.bgUrl,
		PlaceholderText = "https://example.com/wallpaper.png",
		PlaceholderColor3 = C.dim,
		ClearTextOnFocus = false,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, row)
	round(bgBox, 6)
	stroke(bgBox, C.border, 0.2)
	new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, bgBox)
	table.insert(refreshers, function() bgBox.Text = settings.bgUrl end)
end
buttonRow(pBg, {
	{ "Apply image", function()
		local url = bgBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
		settings.bgUrl = url
		settings.bgEnabled = url ~= ""
		saveSettings()
		refreshControls()
		loadBackground(url)
	end },
	{ "Remove image", function()
		settings.bgUrl = ""
		bgBox.Text = ""
		saveSettings()
		loadBackground("")
	end },
})
new("TextLabel", {
	Size = UDim2.new(1, -6, 0, 28),
	BackgroundTransparency = 1,
	Text = "Roblox can't display GIF or WebP files, so animated backgrounds aren't possible. PNG and JPG work.",
	Font = Enum.Font.Gotham,
	TextSize = 10,
	TextColor3 = C.dim,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	LayoutOrder = nextOrder(pBg),
}, pBg)
bindSlider(pBg, "bgStrength", "Image brightness", 0.1, 1, nil, pct)
bindSlider(pBg, "bgPanel", "Panel transparency", 0, 0.9, nil, pct)
bindCycle(pBg, "bgFit", "Image fit", "How the image fills the window", FIT_NAMES)

-- ---------- Editor ----------
local pEditor = addCat("Editor", 3)
sectionHeader(pEditor, "DISPLAY")
bindSwitch(pEditor, "highlight", "Syntax highlighting", "Colors keywords, strings, numbers and comments")
bindSlider(pEditor, "hlLimit", "Highlight size limit", 2000, 30000, 1000, function(v) return math.floor(v / 1000 + 0.5) .. "k chars" end)
bindSwitch(pEditor, "lineNumbers", "Line numbers", "Shows a number beside every line (off while word wrap is on)")
bindSwitch(pEditor, "wordWrap", "Word wrap", "Wraps long lines instead of scrolling sideways")
bindSwitch(pEditor, "cursorInfo", "Cursor info", "Line, column and line count under the editor")
bindSlider(pEditor, "fontSize", "Editor font size", 10, 20, 1, nil)
bindCycle(pEditor, "editorFont", "Editor font", "Used by the editor and both consoles", editorFontNames)
sectionHeader(pEditor, "TABS")
bindSwitch(pEditor, "restoreTabs", "Restore tabs on launch", "Reopens your script tabs next time")
bindSwitch(pEditor, "confirmClose", "Confirm closing unsaved tabs", "Asks before closing a tab with unsaved changes")

-- ---------- Execute ----------
local pExec = addCat("Execute", 4)
sectionHeader(pExec, "RUNNING SCRIPTS")
bindSwitch(pExec, "spawnThread", "Run in a new thread", "Keeps the UI responsive while a script runs")
bindSwitch(pExec, "execTime", "Show run time", "Adds how long a script took to the Executor console")
bindSwitch(pExec, "clearOnExecute", "Clear Executor console on run", "Starts every run with an empty console")
bindSwitch(pExec, "hideOnExecute", "Hide window after running", "Use the floating logo or your toggle key to bring it back")

-- ---------- Search ----------
local pSearch = addCat("Search", 5)
sectionHeader(pSearch, "SCRIPT SEARCH")
bindSwitch(pSearch, "thumbs", "Script thumbnails", "Shows images on cards (applies to the next page)")
bindSwitch(pSearch, "autoLoadHub", "Load latest scripts on open", "Fills the Search tab as soon as you open it")
bindCycle(pSearch, "hubResults", "Scripts per page", "How many scripts each page loads", hubCountNames)
bindSwitch(pSearch, "hideKey", "Hide key scripts", "Skips scripts that need a key")
bindSwitch(pSearch, "hidePaid", "Hide paid scripts", "Skips paid scripts")
bindSwitch(pSearch, "verifiedOnly", "Verified only", "Only shows verified scripts")
bindSwitch(pSearch, "confirmHub", "Confirm before running", "Asks for a second tap on Run")
buttonRow(pSearch, {
	{ "Clear image cache", function()
		imgCache = {}
		if type(listfiles) ~= "function" or type(delfile) ~= "function" then
			return log("listfiles/delfile not supported by your executor", "err")
		end
		local n = 0
		pcall(function()
			for _, f in ipairs(listfiles(FOLDER)) do
				if f:find("img_", 1, true) then
					pcall(delfile, f)
					n += 1
				end
			end
		end)
		log("Cleared " .. n .. " cached images", "ok")
	end },
})

-- ---------- Console ----------
local pConsole = addCat("Console", 6)
sectionHeader(pConsole, "CONSOLES")
bindSwitch(pConsole, "captureOutput", "Capture Roblox output", "Feeds print, warn and error messages into the Output console")
bindCycle(pConsole, "outFilter", "Output filter", "Which Output messages to show", FILTER_NAMES)
bindSwitch(pConsole, "timestamps", "Timestamps", "Shows the time before every message")
bindSwitch(pConsole, "newestFirst", "Newest first", "Off puts the newest message at the bottom")
bindSlider(pConsole, "maxLines", "Lines shown", 50, 500, 25, nil)
bindSlider(pConsole, "consoleFontSize", "Console font size", 9, 16, 1, nil)
buttonRow(pConsole, {
	{ "Clear both consoles", function()
		table.clear(execEntries)
		table.clear(outEntries)
		rerenderConsoles()
	end },
})

-- ---------- Interface ----------
local pUi = addCat("Interface", 7)
sectionHeader(pUi, "NOTIFICATIONS")
bindSwitch(pUi, "toasts", "Notifications", "Pop-up messages for results and errors")
bindSlider(pUi, "toastTime", "Notification time", 1, 8, 0.5, function(v) return string.format("%.1fs", v) end)
bindSlider(pUi, "toastMax", "Notifications on screen", 1, 5, 1, nil)
sectionHeader(pUi, "WINDOW")
bindSwitch(pUi, "floatBtn", "Floating logo button", "Tap the logo to show or hide the window")
bindCycle(pUi, "toggleKey", "Show / hide key", "Keyboard key that toggles the window", TOGGLE_KEYS)
bindSwitch(pUi, "lockWindow", "Lock window position", "Stops the title bar from dragging")
bindSwitch(pUi, "rememberPos", "Remember window position", "Opens where you left it")
bindSwitch(pUi, "statsBar", "Status bar stats", "FPS, executor and place in the status bar")
sectionHeader(pUi, "STARTUP")
bindCycle(pUi, "startPage", "Start page", "Tab shown when Volt opens", START_PAGES)
bindSwitch(pUi, "startMinimized", "Start minimized", "Opens as just the title bar")

-- ---------- Game ----------
local pGame = addCat("Game", 8)
sectionHeader(pGame, "PERFORMANCE")
bindSwitch(pGame, "fpsUnlock", "Unlock FPS", "Removes the 60 FPS cap (needs setfpscap)")
bindSlider(pGame, "fpsCap", "FPS limit", 30, 500, 10, nil)
sectionHeader(pGame, "UTILITIES")
bindSwitch(pGame, "antiAfk", "Anti-AFK", "Stops Roblox from kicking you for being idle")
buttonRow(pGame, {
	{ "Rejoin server", function()
		log("Rejoining...")
		pcall(function()
			if #Players:GetPlayers() <= 1 then
				TeleportService:Teleport(game.PlaceId, lp)
			else
				TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, lp)
			end
		end)
	end },
})

-- ---------- Data ----------
local pData = addCat("Data", 9)
sectionHeader(pData, "SETTINGS")
buttonRow(pData, {
	{ "Export settings", exportSettings },
	{ "Import settings", importSettings },
})
sectionHeader(pData, "STORAGE")
buttonRow(pData, {
	{ "Forget saved tabs", function()
		if type(delfile) == "function" and type(isfile) == "function" and isfile(WORKSPACE_FILE) then
			pcall(delfile, WORKSPACE_FILE)
		end
		log("Saved tabs forgotten", "ok")
	end },
})
sectionHeader(pData, "RESET")
buttonRow(pData, {
	{ "Reset all settings", resetAll },
})

-- ======================================================
-- window controls
-- ======================================================
float = new("TextButton", {
	Position = UDim2.new(0, 12, 0.5, -20),
	Size = UDim2.new(0, 40, 0, 40),
	BackgroundColor3 = Color3.fromRGB(23, 23, 23),
	BorderSizePixel = 0,
	Text = "",
	AutoButtonColor = false,
	ZIndex = 5,
}, gui)
float:SetAttribute("NoTheme", true)
round(float, 20)
acc(stroke(float, C.accent, 0, 2), "Color")
makeLogo(float, UDim2.new(1, -6, 1, -6), UDim2.new(0, 3, 0, 3), 17)
makeDraggable(float, float, function() root.Visible = not root.Visible end)

connect(UIS.InputBegan, function(i, processed)
	if processed then return end
	local ok, kc = pcall(function() return Enum.KeyCode[TOGGLE_KEYS[settings.toggleKey]] end)
	if ok and kc and i.KeyCode == kc then root.Visible = not root.Visible end
end)

local minimized = false
local function setMinimized(v)
	minimized = v
	navBar.Visible = not v
	body.Visible = not v
	statusBar.Visible = not v
	root.Size = v and UDim2.new(0, W, 0, TITLE_H) or UDim2.new(0, W, 0, H)
end
connect(minBtn.MouseButton1Click, function() setMinimized(not minimized) end)

maxBtnRef = maxBtn
connect(maxBtn.MouseButton1Click, function()
	big = not big
	applyScale(true)
	maxBtn.Text = big and "-" or "+"
end)

connect(closeBtn.MouseButton1Click, function()
	searchId += 1
	bgToken += 1
	saveWorkspaceNow()
	for _, c in ipairs(conns) do c:Disconnect() end
	gui:Destroy()
end)

-- ======================================================
-- start up
-- ======================================================
showCat("Appearance")
applyAll()
if settings.fpsUnlock then applyFps() end
if settings.bgEnabled and settings.bgUrl ~= "" then loadBackground(settings.bgUrl) end

if cam then
	connect(cam:GetPropertyChangedSignal("ViewportSize"), function()
		local v = cam.ViewportSize
		if v.X >= 300 and v.Y >= 200 then
			vp = v
			applyScale(false)
		end
	end)
end

-- anything created from now on picks up the current font, corner style and panel transparency
connect(gui.DescendantAdded, function(d)
	if d:IsA("UICorner") then
		applyCorner(d)
		return
	end
	applyFontTo(d)
	considerPanel(d)
end)

log("Volt ready." .. (logoAsset and "" or "  (logo needs writefile + getcustomasset)"))
showPage(START_PAGES[settings.startPage])
if settings.startMinimized then setMinimized(true) end

end

