--[[
Reconstructed by https://discord.gg/PGaRTA9GcW. 
Some parts are still partially reconstructed or remain as pseudocode: partTracer, parts of NoScope and HideBody, some Melee Aura and Lighting / Visual FX logic, and a few parts of Silent Aim / ESP.
]]

local clonerefSafe = cloneref or function(value)
	return value
end

clonerefSafe(game:GetService("HttpService"))
local LocalPlayer = clonerefSafe(game:GetService("Players")).LocalPlayer
local requestFunc = request or http_request or (syn and syn.request) or (http and http.request)
local UILibNotifications

local function validRequest()
	if not requestFunc then
		return false
	end
	if debug.info(requestFunc, "s") ~= "[C]" then
		return false
	end
	if iscclosure and not iscclosure(requestFunc) then
		return false
	end
	if islclosure and islclosure(requestFunc) then
		return false
	end
	return true
end

if not validRequest() then
	LocalPlayer:Kick("Security Violation")
	return
end

if #tostring(game.PlaceId) < 3 then
	LocalPlayer:Kick("retard")
	return
end

local statusUrl = "https://e-z.tools/p/raw/aymh5ry5hu1alu1s0"

local function sendRequest(requestData)
	if validRequest() then
		return requestFunc(requestData)
	end
	LocalPlayer:Kick("Tamper Detected")
	return nil
end

local function validStatusUrl(url)
	return type(url) == "string" and url:sub(1, #statusUrl) == statusUrl
end

local function checkStatus(url)
	if not validStatusUrl(url) then
		task.wait(0.2)
		LocalPlayer:Kick("INVALID SOURCE URL")
		return false
	end

	local requestUrl = url .. "?t=" .. tostring(os.time())
	local success, response = pcall(function()
		return sendRequest({
			Url = requestUrl,
			Method = "GET",
			Headers = {
				["Cache-Control"] = "no-cache, no-store, must-revalidate",
				Pragma = "no-cache"
			}
		})
	end)

	if not (success and response) then
		task.wait(0.2)
		LocalPlayer:Kick("Network request failed")
		return false
	end

	local statusCode = response.StatusCode or 200
	local body = response.Body
	if statusCode ~= 200 or type(body) ~= "string" then
		task.wait(0.2)
		LocalPlayer:Kick("whatever retard " .. tostring(statusCode))
		return false
	end

	local value = body:gsub("[%s\r\n]", "")
	if value == "false" then
		task.wait(0.2)
		LocalPlayer:Kick("stop")
		return false
	end
	if value == "true" then
		return true
	end

	task.wait(0.2)
	LocalPlayer:Kick("LOLOLOOLO OOLLLolololo")
	return false
end

local function statusCheckLoop()
	repeat
		task.wait(5)
	until not checkStatus(statusUrl)
end

--[[
if checkStatus(statusUrl) then
	task.spawn(statusCheckLoop)
	print("yes nigga")
	print("loaded")
end 
]]

print("remove ur parents")
if not game:IsLoaded() then
	game.Loaded:Wait()
end

if getgc then
	local function patchKick()
		local patched = 0
		for _, object in pairs(getgc(true)) do
			if typeof(object) == "table" and (rawget(object, "indexInstance") or rawget(object, "newindexInstance") or rawget(object, "newIndexInstance")) then
				rawset(object, "tvk", {
					"kick",
					function()
						return task.wait(9000000000)
					end
				})
				patched += 1
			end
		end
		return patched >= 1
	end

	for attempt = 1, 10 do
		if patchKick() then
			break
		end
		if attempt == 10 then
			task.delay(4, function()
				if UILibNotifications then
					UILibNotifications:Create({ Name = "discord.gg/shieldgang", LifeTime = 6 })
				end
			end)
			break
		end
		task.wait(0.5)
	end
end

task.wait(5)

local libraryUrl = "https://raw.githubusercontent.com/veracrypter/storage/refs/heads/main/library/v6"
local libraryLoaded, librarySource = pcall(function()
	return game:HttpGet(libraryUrl)
end)

if not (libraryLoaded and type(librarySource) == "string" and librarySource ~= "") then
	libraryLoaded, librarySource = pcall(function()
		return game:HttpGet("https://raw.githubusercontent.com/eradicator2/priv13-criminality/refs/heads/main/library.txt")
	end)
end

if not (libraryLoaded and type(librarySource) == "string" and librarySource ~= "") then
	warn("ui library wont load idk why")
	return
end

local libraryChunk, loadError = loadstring(librarySource)
if not libraryChunk then
	warn("ui library wont load idk why")
	return
end

local ui
ui, UILibNotifications = libraryChunk()

local TweenService = (game:GetService("TweenService"))
local CoreGui = (game:GetService("CoreGui"))
local format = string.format
local new = Instance.new
local notificationPositions = {
	Middle = UDim2.new(0.445, 0, 0.7, 0),
	MiddleRight = UDim2.new(0.85, 0, 0.7, 0),
	MiddleLeft = UDim2.new(0.01, 0, 0.7, 0),
	Top = UDim2.new(0.445, 0, 0.007, 0),
	TopLeft = UDim2.new(0.06, 0, 0.001, 0),
	TopRight = UDim2.new(0.8, 0, 0.001, 0)
}

local function parentGui(gui)
	if syn and syn.protect_gui then
		syn.protect_gui(gui)
		gui.Parent = CoreGui
	elseif gethui then
		gui.Parent = gethui()
	else
		gui.Parent = CoreGui
	end
end

local function create(className, properties)
	local object = Instance.new(className)
	for property, value in pairs(properties) do
		object[property] = value
	end
	return object
end

local function fadeText(label, done)
	local tween = TweenService:Create(
		label,
		TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
		{ TextTransparency = 1, TextStrokeTransparency = 1 }
	)
	tween.Completed:Connect(done)
	tween:Play()
end

local Notifications = {}

function Notifications.new(settings)
	assert(settings, "missing argument #1 in function notifications.new(settings)")
	assert(typeof(settings) == "table", format("expected table for argument #1 in function notifications.new(settings), got %s", typeof(settings)))
	local self = {
		ui = { notificationsFrame = nil, notificationsFrame_UIListLayout = nil }
	}
	for key, value in pairs(settings) do
		self[key] = value
	end
	return setmetatable(self, { __index = Notifications })
end

function Notifications:SetNotificationLifetime(seconds)
	assert(seconds, "missing argument #1 in function SetNotificationLifetime(number)")
	assert(typeof(seconds) == "number", format("expected number for argument #1 in function SetNotificationLifetime, got %s", typeof(seconds)))
	self.NotificationLifetime = seconds
end

function Notifications:SetTextColor(color)
	assert(color, "missing argument #1 in function SetTextColor(Color3)")
	assert(typeof(color) == "Color3", format("expected Color3 for argument #1 in function SetTextColor3, got %s", typeof(color)))
	self.TextColor = color
end

function Notifications:SetTextSize(size)
	assert(size, "missing argument #1 in function SetTextSize(number)")
	assert(typeof(size) == "number", format("expected number for argument #1 in function SetTextSize, got %s", typeof(size)))
	self.TextSize = size
end

function Notifications:SetTextStrokeTransparency(transparency)
	assert(transparency, "missing argument #1 in function SetTextStrokeTransparency(number)")
	assert(typeof(transparency) == "number", format("expected number for argument #1 in function SetTextStrokeTransparency, got %s", typeof(transparency)))
	self.TextStrokeTransparency = transparency
end

function Notifications:SetTextStrokeColor(color)
	assert(color, "missing argument #1 in function SetTextStrokeColor(Color3)")
	assert(typeof(color) == "Color3", format("expected Color3 for argument #1 in function SetTextStrokeColor, got %s", typeof(color)))
	self.TextStrokeColor = color
end

function Notifications:SetTextFont(font)
	assert(font, "missing argument #1 in function SetTextFont(Font)")
	assert(typeof(font) == "string" or typeof(font) == "EnumItem")
	self.TextFont = typeof(font) == "EnumItem" and font or Enum.Font[font]
end

function Notifications:SetTextFontFace(fontFace)
	self.TextFontFace = fontFace
end

function Notifications:BuildNotificationUI()
	local env = getgenv()
	if env.notifications_screenGui then
		env.notifications_screenGui:Destroy()
	end
	local screenGui = create("ScreenGui", { ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
	env.notifications_screenGui = screenGui
	parentGui(screenGui)
	self.ui.notificationsFrame = create("Frame", {
		Name = "notificationsFrame",
		Parent = screenGui,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		Position = notificationPositions[self.NotificationPosition],
		Size = UDim2.new(0, 236, 0, 215)
	})
	self.ui.notificationsFrame_UIListLayout = create("UIListLayout", {
		Name = "notificationsFrame_UIListLayout",
		Parent = self.ui.notificationsFrame,
		Padding = UDim.new(0, 1),
		SortOrder = Enum.SortOrder.LayoutOrder
	})
end

function Notifications:Notify(text)
	local label = create("TextLabel", {
		Name = "notification",
		Parent = self.ui.notificationsFrame,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 14),
		Text = text,
		Font = self.TextFont,
		TextColor3 = self.TextColor,
		TextSize = self.TextSize,
		TextStrokeColor3 = self.TextStrokeColor,
		TextStrokeTransparency = self.TextStrokeTransparency,
		TextXAlignment = Enum.TextXAlignment.Center
	})
	if self.TextFontFace then
		label.FontFace = self.TextFontFace
	end
	task.delay(self.NotificationLifetime, function()
		fadeText(label, function()
			label:Destroy()
		end)
	end)
end

local notifications = Notifications.new({ NotificationPosition = "Middle" })
notifications:SetNotificationLifetime(1.5)
notifications:SetTextColor(Color3.fromRGB(255, 255, 255))
notifications:SetTextSize(12)
notifications:SetTextStrokeColor(Color3.new(0, 0, 0))
notifications:SetTextStrokeTransparency(0)
notifications:SetTextFont("SourceSansBold")
notifications:BuildNotificationUI()
task.wait(0.1)
if notifications.ui and notifications.ui.notificationsFrame then
	local notificationsFrame = notifications.ui.notificationsFrame
	notificationsFrame.AnchorPoint = (Vector2.new(0.5, 1))
	notificationsFrame.Position = (UDim2.new(0.5, 0, 0.85, 0))
	notificationsFrame.Size = (UDim2.new(0, 600, 0, 200))
	notificationsFrame.ClipsDescendants = true
end
local hitLog = { On = false, LastLogTime = 0, MinInterval = 0.15, Method = "Middle" }
local Players = (game:GetService("Players"))
local ReplicatedStorage = (game:GetService("ReplicatedStorage"))
local RunService = (game:GetService("RunService"))
local UserInputService = (game:GetService("UserInputService"))
local Stats = (game:GetService("Stats"))
local LocalPlayer = Players.LocalPlayer
local CurrentCamera = workspace.CurrentCamera
local supportedPlaces = { [8343259840] = true, [15169310267] = true, [15169303036] = true }
local placeAllowed = supportedPlaces[game.PlaceId]
local playerList
local hitSoundConn = nil
if not placeAllowed then
	LocalPlayer:Kick("poshel nahui")
	return
end
local friends = {}

local function isFriend(player)
	if player == LocalPlayer then
		return false
	end
	if friends[player.UserId] ~= nil then
		return friends[player.UserId]
	end

	local function checkFriend()
		return LocalPlayer:IsFriendsWith(player.UserId)
	end

	local result, success
	success, result = pcall(checkFriend)
	if not success then
		return false
	end
	friends[player.UserId] = result
	return result
end

local function getPriority(player)
	if playerList and playerList.Players then
		local entry = playerList.Players[player.Name]
		if entry and entry.Priority then
			return entry.Priority.Text
		end
	end
	return "Neutral"
end

local rage = {
	Enabled = false,
	FovLimit = true,
	ShowFov = true,
	TargetLine = false,
	TargetLineColor = Color3.fromRGB(255, 0, 0),
	TargetLineObj = nil,
	TargetLineConn = nil,
	FovRadius = 150,
	FovColor = Color3.new(1, 1, 1),
	FireRate = 50,
	CheckDowned = false,
	CheckTeam = false,
	LockedEnemyTarget = nil,
	FovCircle = nil,
	FovUpdateConn = nil,
	TPHit = false,
	TPHitPrevFovLimit = nil,
	TPHitReturnDelay = 0.15,
	TPHitInterval = 0.5,
	SkyboxBullet = false,
	SkyboxBulletMode = "Left+Right",
	SkyboxBulletHeight = 12,
	SkyboxBulletOffset = 6,
	SkyboxBulletInterval = 0.01,
	SkyboxBulletSide = 1,
	SkyboxBulletRandomOffset = Vector3.new(0, 0, 0),
	SkyboxBulletLastSwitch = 0,
	SkyboxBulletPrevFovLimit = nil,
	SkyboxBulletCustomRight = 0,
	SkyboxBulletCustomHeight = 12,
	SkyboxBulletCustomForward = 0,
	SkyboxBulletSavedCFrame = nil,
	NoFallDamage = false,
	NoFallDamageMethod = "Block Remote",
	NoFallDamageFF = nil,
	NoFallDamageCharConn = nil,
	SphereMode = "Fibonacci",
	SphereRadius = 19,
	CheckDead = true
}
local tracers = {
	On = false,
	Col = Color3.fromRGB(230, 160, 70),
	Thick = 0.1,
	Life = 2,
	Type = "Beam",
	Trans = 0.7,
	Mat = "ForceField",
	SmoothFade = false,
	FadeSpeed = 1,
	Active = {},
	CurTex = "DNA",
	CustomTex = "rbxassetid://7071778278",
	Conns = {}
}
local tracerStyles = {
	Obelus = {
	Tex = "rbxassetid://2382169232",
	Len = 5,
	Spd = 0,
	Mode = "Stretch",
	Segs = 1,
	W0 = 0.3,
	W1 = 0.3
},
	Lightning = {
	Tex = "rbxassetid://7151778302",
	Len = 1,
	Spd = 1,
	Mode = "Stretch",
	Segs = 10,
	W0 = 1.2,
	W1 = 1.2
},
	DNA = {
	Tex = "rbxassetid://7071778278",
	Len = 12,
	Spd = 1,
	Mode = "Wrap",
	Segs = 1,
	W0 = 0.6,
	W1 = 0.6
},
	Straight = {
	Tex = "rbxassetid://4595131819",
	Len = 5,
	Spd = 0,
	Mode = "Stretch",
	Segs = 1,
	W0 = 0.3,
	W1 = 0.3
},
	Taser = {
	Tex = "rbxassetid://446111271",
	Len = 8,
	Spd = 1,
	Mode = "Stretch",
	Segs = 6,
	W0 = 0.8,
	W1 = 0.8
},
	Edge = {
	Tex = "rbxassetid://9149045341",
	Len = 6,
	Spd = 1,
	Mode = "Stretch",
	Segs = 1,
	W0 = 0.6,
	W1 = 0.6
},
	Energy = {
	Tex = "rbxassetid://6091341618",
	Len = 10,
	Spd = 1,
	Mode = "Wrap",
	Segs = 4,
	W0 = 0.9,
	W1 = 0.9
}
}
local hitSounds = {
	Rust = "rbxassetid://5043539486",
	CODE200 = "rbxassetid://98545664405431",
	Minecraft = "rbxassetid://7151570575",
	Neverlose = "rbxassetid://6607204501",
	Gamesense = "rbxassetid://5633695679",
	Bonk = "rbxassetid://3765689841",
	Bat = "rbxassetid://3333907347",
	["Laser Beam"] = "rbxassetid://130791043",
	Fatality = "rbxassetid://6607142036",
	Bow = "rbxassetid://93158957747276",
	koch = "rbxassetid://126832876895392",
	golda = "rbxassetid://72129857868180",
	agpa1 = "rbxassetid://136193374775854",
	agpa2 = "rbxassetid://104673402060812"
}
local hitSound = { On = true, SoundId = "rbxassetid://5043539486", Vol = 1, Method = "Hit Check" }
local hitSoundConn = nil
local hitSoundPlayer = Instance.new("Sound")
hitSoundPlayer.Volume = hitSound.Vol
hitSoundPlayer.SoundId = hitSound.SoundId
hitSoundPlayer.Parent = workspace

local function playHitSound()
	if not hitSound.On then
		return
	end

	local function playSound()
		hitSoundPlayer:Play()
	end

	pcall(playSound)
end

local function hookHitSound()
	local function watchHitSounds()
		local function getPlayerGui()
			return LocalPlayer:WaitForChild("PlayerGui", 5)
		end

		local result, success
		success, result = pcall(getPlayerGui)
		if not (success and result) then
			return
		end

		local function getCoreGui()
			return result:WaitForChild("CoreGUI", 5)
		end

		local coreGui, success
		success, coreGui = pcall(getCoreGui)
		if not (success and coreGui) then
			return
		end

		local function onHitmarker(sound)
			if sound.Name ~= "HitmarkerSound" then
				return
			end
			if not sound:IsA("Sound") then
				return
			end
			if hitSound.Method == "ID Swap" then
				if hitSound.On then
					sound.SoundId = hitSound.SoundId
					sound.Volume = hitSound.Vol
					sound.SoundGroup = nil
				end
			elseif hitSound.Method == "Hit Check" and hitSound.On then
				sound.Volume = 0
				playHitSound()
			end
		end

		for _, descendant in ipairs(coreGui:GetDescendants()) do
			onHitmarker(descendant)
		end
		if not hitSoundConn then
			hitSoundConn = coreGui.DescendantAdded:Connect(onHitmarker)
		end
	end

	task.spawn(watchHitSounds)
end

local function updateHitSound()
	hitSoundPlayer.SoundId = hitSound.SoundId
	hitSoundPlayer.Volume = hitSound.Vol
	hookHitSound()
end

local function getMuzzle(tool)
	if not tool then
		return nil
	end
	for _, name in ipairs({ "Muzzle", "Flash", "FirePoint", "Handle", "WeaponHandle" }) do
		local object = tool:FindFirstChild(name, true)
		if object then
			if object:IsA("BasePart") then
				return object
			end
			if object.Parent and object.Parent:IsA("BasePart") then
				return object.Parent
			end
		end
	end
	return tool:FindFirstChildWhichIsA("BasePart", true)
end

local function beamTracer(from, to, color)
	if not (tracers.On and from and to) then
		return nil
	end

	local beam
	local fromAttachment
	local toAttachment
	local ok = pcall(function()
		local parent = workspace:FindFirstChild("Terrain") or workspace
		fromAttachment = Instance.new("Attachment")
		toAttachment = Instance.new("Attachment")
		fromAttachment.Position = from
		toAttachment.Position = to
		fromAttachment.Parent = parent
		toAttachment.Parent = parent

		beam = Instance.new("Beam")
		beam.Attachment0 = fromAttachment
		beam.Attachment1 = toAttachment
		beam.Color = ColorSequence.new(color)

		local style = tracerStyles[tracers.CurTex] or tracerStyles.Classic
		beam.Width0 = style.W0 or tracers.Thick
		beam.Width1 = style.W1 or tracers.Thick * 0.5
		beam.Texture = tracers.CurTex == "Custom" and tracers.CustomTex or style.Tex
		beam.TextureLength = style.Len
		beam.TextureSpeed = style.Spd
		beam.TextureMode = Enum.TextureMode[style.Mode] or Enum.TextureMode.Wrap
		if style.Segs then
			beam.Segments = style.Segs
		end
		beam.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, tracers.Trans * 0.5),
			NumberSequenceKeypoint.new(0.5, tracers.Trans),
			NumberSequenceKeypoint.new(1, 1)
		})
		beam.FaceCamera = true
		beam.LightEmission = 0.5
		beam.LightInfluence = 0.1
		beam.Parent = parent
	end)

	if not ok then
		if beam then beam:Destroy() end
		if fromAttachment then fromAttachment:Destroy() end
		if toAttachment then toAttachment:Destroy() end
		return nil
	end

	local index = #tracers.Active + 1
	tracers.Active[index] = {
		Beam = beam,
		Atts = { fromAttachment, toAttachment },
		Created = tick(),
		Type = "Beam"
	}
	return index
end

local function lineTracer(from, to, color)
	if not (tracers.On and from and to and Drawing) then
		return nil
	end

	local line
	local ok = pcall(function()
		line = Drawing.new("Line")
		line.Visible = true
		line.From = Vector2.new(from.X, from.Y)
		line.To = Vector2.new(to.X, to.Y)
		line.Color = color
		line.Thickness = math.floor(tracers.Thick * 10)
		line.Transparency = tracers.Trans
		line.ZIndex = 999
	end)
	if not ok then
		return nil
	end

	local index = #tracers.Active + 1
	tracers.Active[index] = { Line = line, Created = tick(), Type = "Line" }
	return index
end

local function astralTracer(from, to, color)
	if not (tracers.On and from and to) then
		return nil
	end

	local created
	local ok = pcall(function()
		local delta = to - from
		local distance = delta.Magnitude
		local part = Instance.new("Part")
		part.Name = "RapidSting"
		part.Size = Vector3.new(distance, 0.1, 0.1)
		part.CFrame = CFrame.lookAt(from + delta * 0.5, to) * CFrame.Angles(0, math.rad(90), 0)
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Massless = true
		part.Transparency = 1
		part.Parent = workspace

		local transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1)
		})
		local size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1.5),
			NumberSequenceKeypoint.new(0.5, 1),
			NumberSequenceKeypoint.new(1, 0)
		})
		local squash = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.5),
			NumberSequenceKeypoint.new(1, 0)
		})

		local function makeParticle(name, texture)
			local particle = Instance.new("ParticleEmitter")
			particle.Name = name
			particle.Brightness = 2
			particle.Color = ColorSequence.new(color)
			particle.LightEmission = 1
			particle.LightInfluence = 0
			particle.Orientation = Enum.ParticleOrientation.VelocityParallel
			particle.Size = size
			particle.Squash = squash
			particle.Texture = texture
			particle.Transparency = transparency
			particle.ZOffset = 0
			particle.EmissionDirection = Enum.NormalId.Back
			particle.Enabled = true
			particle.Lifetime = NumberRange.new(0.3, 0.3)
			particle.Rate = 10
			particle.Rotation = NumberRange.new(90, 90)
			particle.RotSpeed = NumberRange.new(0, 0)
			particle.Speed = NumberRange.new(40, 40)
			particle.SpreadAngle = Vector2.new(0, 0)
			particle.Shape = Enum.ParticleEmitterShape.Box
			particle.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
			particle.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
			particle.Drag = 2
			particle.LockedToPart = false
			particle:SetAttribute("EmitCount", 1)
			particle.Parent = part
			particle:Emit(math.ceil(distance / 2))
			particle.Enabled = false
			return particle
		end

		local slash1 = makeParticle("MainSlash1", "http://www.roblox.com/asset/?id=6820821916")
		local slash2 = makeParticle("MainSlash2", "http://www.roblox.com/asset/?id=12684715885")
		local weld = Instance.new("Motor6D")
		weld.Name = "Weld"
		weld.C0 = CFrame.new(-distance * 0.5 - 0.023, 0, -6.5)
		weld.C1 = CFrame.new(0, 0, 0)
		weld.Part1 = part
		weld.MaxVelocity = 0
		weld.Parent = part

		local index = #tracers.Active + 1
		tracers.Active[index] = {
			Part = part,
			Atts = { slash1, slash2, weld },
			Created = tick(),
			Type = "Astralix"
		}
		created = index
	end)

	if ok then
		return created
	end
	return nil
end

local function partTracer(from, to, color)
	if not (tracers.On and from and to) then
		return nil
	end

	local delta = to - from
	local distance = delta.Magnitude
	if distance <= 0.001 then
		return nil
	end

	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CastShadow = false
	part.Massless = true
	part.Material = Enum.Material[tracers.Mat] or Enum.Material.ForceField
	part.Color = color
	part.Transparency = tracers.Trans
	part.Size = Vector3.new(tracers.Thick, tracers.Thick, distance)
	part.CFrame = CFrame.lookAt(from + delta * 0.5, to)
	part.Parent = workspace

	local index = #tracers.Active + 1
	tracers.Active[index] = { Part = part, Created = tick(), Type = "Part" }
	return index
end

local function drawTracer(from, to, color)
	if not tracers.On then
		return nil
	end
	if not (from and to) then
		return nil
	end
	if tracers.CurTex == "Astralix" then
		return astralTracer(from, to, color)
	end
	if tracers.Type == "Beam" then
		return beamTracer(from, to, color)
	end
	if tracers.Type == "Line" and Drawing then
		return lineTracer(from, to, color)
	end
	if tracers.Type == "Part" then
		return partTracer(from, to, color)
	end
	return nil
end

local function clearTracers()
	for beam, entry in pairs(tracers.Active) do
		local tracerEntry = entry

		local function removeTracer()
			if tracerEntry.Beam then
				tracerEntry.Beam:Destroy()
			elseif tracerEntry.Line then
				tracerEntry.Line:Remove()
			elseif tracerEntry.Part then
				tracerEntry.Part:Destroy()
			end
			if tracerEntry.Atts then
				for _, item in ipairs(tracerEntry.Atts) do
					if item and item.Parent then
						item:Destroy()
					end
				end
			end
		end

		pcall(removeTracer)
		tracers.Active[beam] = nil
	end
	tracers.Active = {}
end

local function hookTracers()
	local Events2 = (ReplicatedStorage:FindFirstChild("Events2"))
	if Events2 then
		local Visualize = (Events2:FindFirstChild("Visualize"))
		if Visualize then
			local function onVisualize(_, _, _, tool, _, origin, directions)
				if not (tracers.On and directions ~= nil) then
					return
				end
				local character = LocalPlayer.character
				if not character then
					return
				end
				if character:FindFirstChildOfClass("Tool") ~= tool then
					return
				end
				local position = (getMuzzle(tool))
				position = position and position.Position or origin
				for _, direction in pairs(directions) do
					local ray = Ray.new(position, direction * 1000)
					local ignoreList = { CurrentCamera, character, tool }
					local hitPart, hitPosition = workspace:FindPartOnRayWithIgnoreList(ray, ignoreList)
					hitPosition = hitPart and hitPosition or position + direction * 500
					drawTracer(position, hitPosition, tracers.Col)
				end
			end

			local visualizeConnection = (Visualize.Event:Connect(onVisualize))
			table.insert(tracers.Conns, visualizeConnection)
		end
	end
	local Events = (ReplicatedStorage:FindFirstChild("Events"))
	if Events then
		local GNX_S = (Events:FindFirstChild("GNX_S"))
		if GNX_S then
			local function onGunShot(_, _, tool, _, origin, directions, _)
				if not (tracers.On and directions) then
					return
				end
				local character = LocalPlayer.character
				if not character then
					return
				end
				if character:FindFirstChildOfClass("Tool") ~= tool then
					return
				end
				local position = (getMuzzle(tool))
				position = position and position.Position or origin
				for _, direction in pairs(directions) do
					local ray = Ray.new(position, direction * 1000)
					local ignoreList = { CurrentCamera, character, tool }
					local hitPart, hitPosition = workspace:FindPartOnRayWithIgnoreList(ray, ignoreList)
					hitPosition = hitPart and hitPosition or position + direction * 500
					drawTracer(position, hitPosition, tracers.Col)
				end
			end

			local gunShotConnection = (GNX_S.OnClientEvent:Connect(onGunShot))
			table.insert(tracers.Conns, gunShotConnection)
		end
	end
end

local function removeTracer(entry)
	if entry.Beam then
		entry.Beam:Destroy()
	elseif entry.Line then
		entry.Line:Remove()
	elseif entry.Part then
		entry.Part:Destroy()
	end
	if entry.Atts then
		for _, object in ipairs(entry.Atts) do
			if object and object.Parent then
				object:Destroy()
			end
		end
	end
end

local function fadeTracer(entry, alpha)
	local transparency = tracers.Trans + (1 - tracers.Trans) * alpha
	if entry.Beam then
		entry.Beam.Color = ColorSequence.new(tracers.Col)
		entry.Beam.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, math.clamp(transparency * 0.5, 0, 1)),
			NumberSequenceKeypoint.new(0.5, math.clamp(transparency, 0, 1)),
			NumberSequenceKeypoint.new(1, 1)
		})
	elseif entry.Line then
		entry.Line.Color = tracers.Col
		entry.Line.Transparency = math.clamp(1 - alpha, 0, 1)
	elseif entry.Part then
		entry.Part.Color = tracers.Col
		entry.Part.Transparency = math.clamp(transparency, 0, 1)
	elseif entry.Type == "Astralix" and entry.Atts then
		for _, object in ipairs(entry.Atts) do
			if object and object:IsA("ParticleEmitter") then
				object.Color = ColorSequence.new(tracers.Col)
				object.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, math.clamp(transparency, 0, 1)),
					NumberSequenceKeypoint.new(1, 1)
				})
			end
		end
	end
end

local function updateTracers()
	local now = tick()
	for index, entry in pairs(tracers.Active) do
		local age = now - entry.Created
		if tracers.SmoothFade then
			if age >= tracers.Life + tracers.FadeSpeed then
				pcall(removeTracer, entry)
				tracers.Active[index] = nil
			elseif age >= tracers.Life then
				local alpha = math.clamp((age - tracers.Life) / math.max(tracers.FadeSpeed, 0.001), 0, 1)
				pcall(fadeTracer, entry, alpha)
			end
		elseif age >= tracers.Life then
			pcall(removeTracer, entry)
			tracers.Active[index] = nil
		end
	end
end

local function setTracers(enabled)
	tracers.On = enabled
	clearTracers()
	for _, connection in ipairs(tracers.Conns) do
		if connection then
			connection:Disconnect()
		end
	end
	tracers.Conns = {}
	if not enabled then
		return
	end
	pcall(hookTracers)
	table.insert(tracers.Conns, RunService.RenderStepped:Connect(updateTracers))
	table.insert(tracers.Conns, LocalPlayer.CharacterAdded:Connect(function()
		if tracers.On then
			clearTracers()
			task.wait(1)
			pcall(hookTracers)
		end
	end))
	table.insert(tracers.Conns, LocalPlayer.CharacterRemoving:Connect(function()
		if tracers.On then
			clearTracers()
		end
	end))
end

ui.WatermarkText = "discord.gg/shieldgang | {build} | FPS: {fps} | Ping: {ping}"
ui.WatermarkIsDev = false
ui.WatermarkUpdating = false
local Window = ui.Window
local windowOptions = { Name = "discord.gg/shieldgang", Size = UDim2.new(0, 455, 0, 730) }
local window = (Window(ui, windowOptions))
local PetPanel = ui.PetPanel
local petPanelOptions = { Enabled = true, AnchorWindow = window, Side = "Left", Gap = 8, AlignY = "Top" }
local panelImages = (table.create(18))
panelImages[1] = "https://r2.e-z.host/679dd696-e8cf-4c6c-a895-1a9cb7560b69/szyb54glrozg5wmnaf.jpg"
panelImages[2] = "https://r2.e-z.host/679dd696-e8cf-4c6c-a895-1a9cb7560b69/ia3y9emvvuwwh4lp6n.jpg"
panelImages[3] = "https://r2.e-z.host/679dd696-e8cf-4c6c-a895-1a9cb7560b69/5no35s1ilaaubf21dy.jpg"
panelImages[4] = "https://r2.e-z.host/679dd696-e8cf-4c6c-a895-1a9cb7560b69/vt1xbbxr9si29jpx63.jpg"
panelImages[5] = "https://r2.e-z.host/679dd696-e8cf-4c6c-a895-1a9cb7560b69/hqxdvyc5uyc18s4hji.png"
panelImages[6] = "https://r2.e-z.host/679dd696-e8cf-4c6c-a895-1a9cb7560b69/6pgg5orls0oupfnfp9.jpg"
panelImages[7] = "https://r2.e-z.host/679dd696-e8cf-4c6c-a895-1a9cb7560b69/g35fk5qkwyobvhorgm.png"
panelImages[8] = "https://r2.e-z.host/679dd696-e8cf-4c6c-a895-1a9cb7560b69/fkuyge9y6ijtcniu4m.png"
panelImages[9] = "https://r2.e-z.host/679dd696-e8cf-4c6c-a895-1a9cb7560b69/kgr7qzz431mmhdn77s.png"
panelImages[10] = "https://r2.e-z.host/679dd696-e8cf-4c6c-a895-1a9cb7560b69/04z3e32u7r1urxzdab.jpg"
panelImages[11] = "https://r2.e-z.host/679dd696-e8cf-4c6c-a895-1a9cb7560b69/pe3q961nw9g18fhrhw.png"
panelImages[12] = "https://r2.e-z.host/679dd696-e8cf-4c6c-a895-1a9cb7560b69/4by7wc36jsv52fjewv.jpg"
panelImages[13] = "https://r2.e-z.host/679dd696-e8cf-4c6c-a895-1a9cb7560b69/t4gwvheua3osev6z6p.png"
panelImages[14] = "https://r2.e-z.host/679dd696-e8cf-4c6c-a895-1a9cb7560b69/iuwolustju7cpkv4cr.png"
panelImages[15] = "https://r2.e-z.host/679dd696-e8cf-4c6c-a895-1a9cb7560b69/tjd9x7bw4y5qatlkrx.jpg"
panelImages[16] = "https://r2.e-z.host/679dd696-e8cf-4c6c-a895-1a9cb7560b69/u6sd71obrlgghwrqwk.jpg"
panelImages[17] = "https://r2.e-z.host/679dd696-e8cf-4c6c-a895-1a9cb7560b69/nhux5jodyfuwizg9fr.png"
panelImages[18] = "https://r2.e-z.host/679dd696-e8cf-4c6c-a895-1a9cb7560b69/p4ry02r6c4jcjphe41.jpg"
petPanelOptions.Images = panelImages
PetPanel(ui, petPanelOptions)

local function notify(title, message, lifetime)
	local list = UILibNotifications
	local data = { Name = title .. ": " .. message, LifeTime = lifetime }
	list:Create(data)
end

local updateLog = { Enabled = true, Title = "discord.gg/shieldgang" }
local updateEntries = {
	"discord.gg/shieldgang",
	"discord.gg/shieldgang",
	"discord.gg/shieldgang",
	"discord.gg/shieldgang"
}
updateLog.Entries = updateEntries
if updateLog.Enabled then
	local UpdateLog = ui.UpdateLog
	local updateLogData = {
		Title = updateLog.Title,
		Entries = updateLog.Entries,
		AnchorWindow = window,
		Side = "Right",
		Gap = 8,
		AlignY = "Top"
	}
	UpdateLog(ui, updateLogData)
end
local Tab = window.Tab
local rageTab = { Name = "Rage" }
local rageTab = (Tab(window, rageTab))
local legitTab = { Name = "Legit" }
local legitTab = (window:Tab(legitTab))
local visualsTab = { Name = "Visuals" }
local visualsTab = (window:Tab(visualsTab))
local worldTab = { Name = "World" }
local worldTab = (window:Tab(worldTab))
local miscTab = { Name = "Misc" }
local miscTab = (window:Tab(miscTab))
local playersTab = { Name = "Players" }
local playersTab = (window:Tab(playersTab))
local Workspace
if clonerefSafe then
	Workspace = (clonerefSafe(game:GetService("Workspace")))
else
	Workspace = clonerefSafe
end
if not Workspace then
	Workspace = (game:GetService("Workspace"))
end
local RenderService
if clonerefSafe then
	RenderService = (clonerefSafe(game:GetService("RunService")))
else
	RenderService = clonerefSafe
end
if not RenderService then
	RenderService = (game:GetService("RunService"))
end
local HttpService
if clonerefSafe then
	HttpService = (clonerefSafe(game:GetService("HttpService")))
else
	HttpService = clonerefSafe
end
if not HttpService then
	HttpService = (game:GetService("HttpService"))
end
local PlayersService
if clonerefSafe then
	PlayersService = (clonerefSafe(game:GetService("Players")))
else
	PlayersService = clonerefSafe
end
if not PlayersService then
	PlayersService = (game:GetService("Players"))
end
local newVector2 = Vector2.new
local newUDim2 = UDim2.new
local fromOffset = UDim2.fromOffset
local fromRGB = Color3.fromRGB
local fromHex = Color3.fromHex
local fromHSV = Color3.fromHSV
local newColorSequence = ColorSequence.new
local newColorKeypoint = ColorSequenceKeypoint.new
local EspCamera = Workspace.CurrentCamera
local esp = {
	Enabled = false,
	Names = false,
	Name_Color = { Color = fromRGB(255, 255, 255) },
	Skeleton = false,
	Skeleton_Outline = true,
	Skeleton_Color = { Color = fromRGB(255, 255, 255) },
	Headdot = false,
	Headdot_Outline = true,
	Headdot_Color = { Color = fromRGB(255, 255, 255) },
	Headdot_Size = 1,
	Name_Mode = "Both",
	Boxes = false,
	Box_Type = "Corner",
	Box_Color = { Color = fromRGB(255, 255, 255) },
	Box_Gradient = false,
	Box_Gradient_Color = { Color = fromRGB(128, 128, 128) },
	Healthbar = false,
	Healthbar_Mode = "Dynamic",
	Health_Text = false,
	Health_Text_Color = { Color = fromRGB(0, 255, 0) },
	Health_High = { Color = fromRGB(0, 255, 0) },
	Health_Low = { Color = fromRGB(255, 0, 0) },
	Healthbar_Gradient = false,
	Healthbar_Gradient_Color = { Color = fromRGB(255, 0, 0) },
	Distance = false,
	Weapon = false,
	Distance_Color = { Color = fromRGB(255, 255, 255) },
	Weapon_Color = { Color = fromRGB(100, 149, 237) },
	Max_Distance = 1000,
	Enemy_Color = { Color = fromRGB(255, 255, 255) },
	Friendly_Color = { Color = fromRGB(0, 200, 80) },
	Armorbar = false,
	Armorbar_Mode = "Dynamic",
	Armor_Color = { Color = fromRGB(100, 149, 237) },
	Armor_High = { Color = fromRGB(100, 149, 237) },
	Armor_Low = { Color = fromRGB(200, 80, 80) },
	Armor_Text = false,
	Armor_Text_Color = { Color = fromRGB(100, 149, 237) },
	Crouching = false,
	Crouch_Color = { Color = fromRGB(255, 255, 255) },
	Downed = false,
	Downed_Color = { Color = fromRGB(255, 0, 0) },
	ForceField = false,
	ForceField_Color = { Color = fromRGB(64, 224, 208) },
	Reloadbar = false,
	Reload_Color = { Color = fromRGB(255, 255, 255) },
	Level = false,
	Level_Color = { Color = fromRGB(255, 255, 255) },
	CombatZone = false,
	CombatZone_Color = { Color = fromRGB(255, 80, 80) },
	ESPScaleText = false,
	Smooth_Fade_OOR = false,
	Smooth_Fade_Dead = false
}
local fontHttpService = HttpService

function Register_Font(name, weight, style, file)
	if not (isfile and writefile and getcustomasset) then
		return nil
	end

	if not isfile(file.Id) then
		writefile(file.Id, file.Font)
	end

	local descriptorPath = name .. ".font"
	if isfile(descriptorPath) then
		delfile(descriptorPath)
	end

	local descriptor = {
		name = name,
		faces = {
			{
				name = "Normal",
				weight = weight,
				style = style,
				assetId = getcustomasset(file.Id)
			}
		}
	}
	writefile(descriptorPath, fontHttpService:JSONEncode(descriptor))
	return getcustomasset(descriptorPath)
end

local function decodeBase64(value)
	if crypt then
		if crypt.base64 and crypt.base64.decode then
			return crypt.base64.decode(value)
		end
		if crypt.base64decode then
			return crypt.base64decode(value)
		end
	end
	if base64decode then
		return base64decode(value)
	end
	if base64_decode then
		return base64_decode(value)
	end
	return value
end

local fontFile = {
	Id = "AstraMinecraftia.ttf",
	Font = decodeBase64("AAEAAAANAIAAAwBQRFNJRwAAAAEAAQX0AAAACEdERUYDBAAkAAEF/AAAAChPUy8y1NZFSAAAANwAAABgY21hcNZo3swAAQp8AAAIOGdhc3AAAAADAAEF7AAAAAhnbHlmEGqBuwAAGjgAANTQaGVhZAZHGCYAAPpgAAAANmhoZWERQQ7WAAAZ9AAAACRobXR4Ywj7gAAA+pgAAAtUbG9jYQEl1TwAAO8IAAALWG1heHAC4wA8AAAaGAAAACBuYW1lomnC7QABBiQAAARWcG9zdN5ON9IAAAE8AAAYuAADBGEBkAAFAAQDAAMAAAABgAMAAwAAAAMAAEwBMgAAAAAEAAAAAAAAAKAAAL9AAGB7AAAAAAAAAABGU1RSAEAAIPsCCQADAAAACoD9wAAAAf8AAAAAB4AJAAAAACAAAQACAAAAAAAAAJgATAAAAAAAAAAAAAAAAAAAAAAAAAAAAtUAAAABAAIAAwAEAAUABgAHAAgACQAKAAsADAANAA4ADwAQABEAEgATABQAFQAWABcAGAAZABoAGwAcAB0AHgAfACAAIQAiACMAJAAlACYAJwAoACkAKgArACwALQAuAC8AMAAxADIAMwA0ADUANgA3ADgAOQA6ADsAPAA9AD4APwBAAEEAQgBDAEQARQBGAEcASABJAEoASwBMAE0ATgBPAFAAUQBSAFMAVABVAFYAVwBYAFkAWgBbAFwAXQBeAF8AYABhAKMAhACFAL0AlgDoAIYAjgCLAJ0AqQCkAIoA2gCDAJMA8gDzAI0AlwCIAMMA3gDxAJ4AqgD1APQA9gCiAK0AyQDHAK4AYgBjAJAAZADLAGUAyADKAM8AzADNAM4A6QBmANMA0ADRAK8AZwDwAJEA1gDUANUAaADrAO0AiQBqAGkAawBtAGwAbgCgAG8AcQBwAHIAcwB1AHQAdgB3AOoAeAB6AHkAewB9AHwAuAChAH8AfgCAAIEA7ADuALoBAgEDAQQBBQEGAQcA/QD+AQgBCQEKAQsA/wEAAQwBDQEOAQEBDwEQAREBEgETARQBFQEWARcBGAEZARoA+AD5ARsBHAEdAR4BHwEgASEBIgEjASQBJQEmAScBKAEpASoA+gDXASsBLAEtAS4BLwEwATEBMgEzATQBNQE2ATcBOAE5AOIA4wE6ATsBPAE9AT4BPwFAAUEBQgFDAUQBRQFGAUcBSACwALEBSQFKAUsBTAFNAU4BTwFQAVEBUgD7APwA5ADlAVMBVAFVAVYBVwFYAVkBWgFbAVwBXQFeAV8BYAFhAWIBYwFkAWUBZgFnAWgAuwFpAWoBawFsAOYA5wFtAW4BbwFwAKYBcQFyAXMBdAF1AXYBdwF4AXkBegF7AXwBfQF+AX8BgAGBAYIBgwGEAYUBhgGHAYgBiQGKANgA4QGLAYwBjQDbANwA3QDgANkA3wGOAY8BkAGRAZIBkwGUAZUBlgGXAZgBmQGaAZsBnAGdAZ4BnwGgAaEBogGjAaQBpQGmAacBqAGpAaoBqwGsAa0BrgGvAbABsQGyAJ8BswG0AbUBtgG3AbgBuQG6AbsBvAG9Ab4BvwHAAcEBwgHDAcQBxQHGAccByACbAckBygHLAcwBzQHOAc8B0AHRAdIB0wHUAdUB1gHXAdgB2QHaAdsB3AHdAd4B3wHgAeEB4gHjAeQB5QHmAecB6AHpAeoB6wHsAe0B7gHvAfAB8QHyAfMB9AH1AfYB9wH4AfkB+gH7AfwB/QH+Af8CAAIBAgICAwIEAgUCBgIHAggCCQIKAgsCDAINAg4CDwIQAhECEgITAhQCFQIWAhcCGAIZAhoCGwIcAh0CHgIfAiACIQIiAiMCJAIlAiYCJwIoAikCKgIrAiwCLQIuAi8CMAIxAjICMwI0AjUCNgI3AjgCOQI6AjsCPAI9Aj4CPwJAAkECQgJDAkQCRQJGAkcCSAJJAkoCSwJMAk0CTgJPAlACUQJSAlMCVAJVAlYCVwJYAlkCWgJbAlwCXQJeAl8CYAJhAmICYwJkAmUCZgJnAmgCaQJqAmsCbAJtAm4CbwJwAnECcgJzAnQCdQJ2AncCeAJ5AnoCewJ8An0CfgJ/AoACgQKCAoMChAKFAoYChwKIAokCigC2ALcAxAKLALQAtQDFAowAggDCAIcCjQCrAMYCjgKPApACkQC+AL8AvAKSApMClAKVApYClwKYApkCmgKbApwCnQKeAp8CoAKhAqICowKkAqUCpgKnAqgCqQKqAqsCrAKtAq4CrwKwAIwCsQKyArMCtAK1ArYCtwK4ArkCugK7ArwCvQK+Ar8CwALBAsICwwLEAsUCxgLHAsgCyQLKAssAqAClAJIAnALMAKcAjwCUAJUCzQLOAs8C0ALRAtIC0wLUAtUC1gLXAtgC2QLaAtsC3ALdAt4AwADBB0FtYWNyb24HYW1hY3JvbgZBYnJldmUGYWJyZXZlB0FvZ29uZWsHYW9nb25lawtDY2lyY3VtZmxleAtjY2lyY3VtZmxleARDZG90BGNkb3QGRGNhcm9uBmRjYXJvbgZEY3JvYXQHRW1hY3JvbgdlbWFjcm9uBkVicmV2ZQZlYnJldmUERWRvdARlZG90B0VvZ29uZWsHZW9nb25lawZFY2Fyb24GZWNhcm9uC0djaXJjdW1mbGV4C2djaXJjdW1mbGV4BEdkb3QEZ2RvdAhHY2VkaWxsYQhnY2VkaWxsYQtIY2lyY3VtZmxleAtoY2lyY3VtZmxleARIYmFyBGhiYXIGSXRpbGRlBml0aWxkZQdJbWFjcm9uB2ltYWNyb24GSWJyZXZlBmlicmV2ZQdJb2dvbmVrB2lvZ29uZWsCSUoCaWoLSmNpcmN1bWZsZXgLamNpcmN1bWZsZXgIS2NlZGlsbGEIa2NlZGlsbGEMa2dyZWVubGFuZGljBkxhY3V0ZQZsYWN1dGUITGNlZGlsbGEIbGNlZGlsbGEGTGNhcm9uBmxjYXJvbgRMZG90BGxkb3QGTmFjdXRlBm5hY3V0ZQhOY2VkaWxsYQhuY2VkaWxsYQZOY2Fyb24GbmNhcm9uC25hcG9zdHJvcGhlA0VuZwNlbmcHT21hY3JvbgdvbWFjcm9uBk9icmV2ZQZvYnJldmUJT2RibGFjdXRlCW9kYmxhY3V0ZQZSYWN1dGUGcmFjdXRlCFJjZWRpbGxhCHJjZWRpbGxhBlJjYXJvbgZyY2Fyb24GU2FjdXRlBnNhY3V0ZQtTY2lyY3VtZmxleAtzY2lyY3VtZmxleAhUY2VkaWxsYQh0Y2VkaWxsYQZUY2Fyb24GdGNhcm9uBFRiYXIEdGJhcgZVdGlsZGUGdXRpbGRlB1VtYWNyb24HdW1hY3JvbgZVYnJldmUGdWJyZXZlBVVyaW5nBXVyaW5nCVVkYmxhY3V0ZQl1ZGJsYWN1dGUHVW9nb25lawd1b2dvbmVrC1djaXJjdW1mbGV4C3djaXJjdW1mbGV4C1ljaXJjdW1mbGV4C3ljaXJjdW1mbGV4BlphY3V0ZQZ6YWN1dGUEWmRvdAR6ZG90BWxvbmdzB0J0b3BiYXIHYnRvcGJhcgVTY2h3YQdac3Ryb2tlB3pzdHJva2UDRXpoB0dzdHJva2UHZ3N0cm9rZQZHY2Fyb24GZ2Nhcm9uBktjYXJvbgZrY2Fyb24HT29nb25lawdvb2dvbmVrCEV6aGNhcm9uCGV6aGNhcm9uCkFyaW5nYWN1dGUKYXJpbmdhY3V0ZQdBRWFjdXRlB2FlYWN1dGULT3NsYXNoYWN1dGULb3NsYXNoYWN1dGUMU2NvbW1hYWNjZW50DHNjb21tYWFjY2VudAtUY29tbWFiZWxvdwt0Y29tbWFiZWxvdwhkb3RsZXNzagVzY2h3YQNlemgQZmlyc3R0b25lY2hpbmVzZRFzZWNvbmR0b25lY2hpbmVzZRFmb3VydGh0b25lY2hpbmVzZRBudW1lcmFsc2lnbmdyZWVrFW51bWVyYWxzaWdubG93ZXJncmVlaw1xdWVzdGlvbmdyZWVrBXRvbm9zDmRpYWx5dGlrYXRvbm9zCkFscGhhdG9ub3MJYW5vdGVsZWlhDEVwc2lsb250b25vcwhFdGF0b25vcwlJb3RhdG9ub3MMT21pY3JvbnRvbm9zDFVwc2lsb250b25vcwpPbWVnYXRvbm9zEWlvdGFkaWVyZXNpc3Rvbm9zBUFscGhhBEJldGEFR2FtbWEKRGVsdGFncmVlawdFcHNpbG9uBFpldGEDRXRhBVRoZXRhBElvdGEFS2FwcGEGTGFtYmRhAk11Ak51AlhpB09taWNyb24CUGkDUmhvBVNpZ21hA1RhdQdVcHNpbG9uA1BoaQNDaGkDUHNpDElvdGFkaWVyZXNpcw9VcHNpbG9uZGllcmVzaXMKYWxwaGF0b25vcwxlcHNpbG9udG9ub3MIZXRhdG9ub3MJaW90YXRvbm9zFHVwc2lsb25kaWVyZXNpc3Rvbm9zBWFscGhhBGJldGEFZ2FtbWEFZGVsdGEHZXBzaWxvbgR6ZXRhA2V0YQV0aGV0YQRpb3RhBWthcHBhBmxhbWJkYQdtdWdyZWVrAm51AnhpB29taWNyb24DcmhvBnNpZ21hMQVzaWdtYQN0YXUHdXBzaWxvbgNwaGkDY2hpA3BzaQVvbWVnYQxpb3RhZGllcmVzaXMPdXBzaWxvbmRpZXJlc2lzDG9taWNyb250b25vcwx1cHNpbG9udG9ub3MKb21lZ2F0b25vcwd1bmkwM0Q3B3VuaTA0MDAJYWZpaTEwMDIzCWFmaWkxMDA1MQlhZmlpMTAwNTIJYWZpaTEwMDUzCWFmaWkxMDA1NAlhZmlpMTAwNTUJYWZpaTEwMDU2CWFmaWkxMDA1NwlhZmlpMTAwNTgJYWZpaTEwMDU5CWFmaWkxMDA2MAlhZmlpMTAwNjEHdW5pMDQwRAlhZmlpMTAwNjIJYWZpaTEwMTQ1CUFjeXJpbGxpYwlhZmlpMTAwMTgJYWZpaTEwMDE5CWFmaWkxMDAyMAlhZmlpMTAwMjEJYWZpaTEwMDIyCWFmaWkxMDAyNAlhZmlpMTAwMjUJYWZpaTEwMDI2CWFmaWkxMDAyNwlhZmlpMTAwMjgJYWZpaTEwMDI5CWFmaWkxMDAzMAlhZmlpMTAwMzEJYWZpaTEwMDMyCWFmaWkxMDAzMwlhZmlpMTAwMzQJYWZpaTEwMDM1CWFmaWkxMDAzNglhZmlpMTAwMzcJYWZpaTEwMDM4CWFmaWkxMDAzOQlhZmlpMTAwNDAJYWZpaTEwMDQxCWFmaWkxMDA0MglhZmlpMTAwNDMJYWZpaTEwMDQ0CWFmaWkxMDA0NQlhZmlpMTAwNDYJYWZpaTEwMDQ3CWFmaWkxMDA0OAlhZmlpMTAwNDkJYWN5cmlsbGljCWFmaWkxMDA2NglhZmlpMTAwNjcJYWZpaTEwMDY4CWFmaWkxMDA2OQlhZmlpMTAwNzAJYWZpaTEwMDcyCWFmaWkxMDA3MwlhZmlpMTAwNzQJYWZpaTEwMDc1CWFmaWkxMDA3NglhZmlpMTAwNzcJYWZpaTEwMDc4CWFmaWkxMDA3OQlhZmlpMTAwODAJYWZpaTEwMDgxCWFmaWkxMDA4MglhZmlpMTAwODMJYWZpaTEwMDg0CWFmaWkxMDA4NQlhZmlpMTAwODYJYWZpaTEwMDg3CWFmaWkxMDA4OAlhZmlpMTAwODkJYWZpaTEwMDkwCWFmaWkxMDA5MQlhZmlpMTAwOTIJYWZpaTEwMDkzCWFmaWkxMDA5NAlhZmlpMTAwOTUJYWZpaTEwMDk2CWFmaWkxMDA5Nwd1bmkwNDUwCWFmaWkxMDA3MQlhZmlpMTAwOTkJYWZpaTEwMTAwCWFmaWkxMDEwMQlhZmlpMTAxMDIJYWZpaTEwMTAzCWFmaWkxMDEwNAlhZmlpMTAxMDUJYWZpaTEwMTA2CWFmaWkxMDEwNwlhZmlpMTAxMDgJYWZpaTEwMTA5B3VuaTA0NUQJYWZpaTEwMTEwCWFmaWkxMDE5MwlhZmlpMTAxNDYJYWZpaTEwMTk0CWFmaWkxMDE0NwlhZmlpMTAxOTUJYWZpaTEwMTQ4CWFmaWkxMDE5Ngd1bmkwNDhBB3VuaTA0OEIHdW5pMDQ4Qwd1bmkwNDhEB3VuaTA0OEUHdW5pMDQ4RglhZmlpMTAwNTAJYWZpaTEwMDk4EUdoZXN0cm9rZWN5cmlsbGljEWdoZXN0cm9rZWN5cmlsbGljFFpoZWRlc2NlbmRlcmN5cmlsbGljFHpoZWRlc2NlbmRlcmN5cmlsbGljE1plZGVzY2VuZGVyY3lyaWxsaWMTemVkZXNjZW5kZXJjeXJpbGxpYxNLYWRlc2NlbmRlcmN5cmlsbGljE2thZGVzY2VuZGVyY3lyaWxsaWMYS2F2ZXJ0aWNhbHN0cm9rZWN5cmlsbGljGGthdmVydGljYWxzdHJva2VjeXJpbGxpYxFLYWJhc2hraXJjeXJpbGxpYxFrYWJhc2hraXJjeXJpbGxpYxNFbmRlc2NlbmRlcmN5cmlsbGljE2VuZGVzY2VuZGVyY3lyaWxsaWMTRXNkZXNjZW5kZXJjeXJpbGxpYxNlc2Rlc2NlbmRlcmN5cmlsbGljEVVzdHJhaWdodGN5cmlsbGljEXVzdHJhaWdodGN5cmlsbGljF1VzdHJhaWdodHN0cm9rZWN5cmlsbGljF3VzdHJhaWdodHN0cm9rZWN5cmlsbGljE0hhZGVzY2VuZGVyY3lyaWxsaWMTaGFkZXNjZW5kZXJjeXJpbGxpYxRDaGVkZXNjZW5kZXJjeXJpbGxpYxRjaGVkZXNjZW5kZXJjeXJpbGxpYxlDaGV2ZXJ0aWNhbHN0cm9rZWN5cmlsbGljGWNoZXZlcnRpY2Fsc3Ryb2tlY3lyaWxsaWMMU2hoYWN5cmlsbGljDHNoaGFjeXJpbGxpYxBwYWxvY2hrYWN5cmlsbGljEFpoZWJyZXZlY3lyaWxsaWMQemhlYnJldmVjeXJpbGxpYwd1bmkwNEM1B3VuaTA0QzYORW5ob29rY3lyaWxsaWMOZW5ob29rY3lyaWxsaWMHdW5pMDRDOQd1bmkwNENBB3VuaTA0Q0QHdW5pMDRDRQd1bmkwNENGEUFkaWVyZXNpc2N5cmlsbGljEWFkaWVyZXNpc2N5cmlsbGljC0FpZWN5cmlsbGljC2FpZWN5cmlsbGljDVNjaHdhY3lyaWxsaWMJYWZpaTEwODQ2D0ltYWNyb25jeXJpbGxpYw9pbWFjcm9uY3lyaWxsaWMRSWRpZXJlc2lzY3lyaWxsaWMRaWRpZXJlc2lzY3lyaWxsaWMRT2RpZXJlc2lzY3lyaWxsaWMRb2RpZXJlc2lzY3lyaWxsaWMPT2JhcnJlZGN5cmlsbGljD29iYXJyZWRjeXJpbGxpYwd1bmkwNEVDB3VuaTA0RUQPVW1hY3JvbmN5cmlsbGljD3VtYWNyb25jeXJpbGxpYxFVZGllcmVzaXNjeXJpbGxpYxF1ZGllcmVzaXNjeXJpbGxpYwZXZ3JhdmUGd2dyYXZlBldhY3V0ZQZ3YWN1dGUJV2RpZXJlc2lzCXdkaWVyZXNpcwd1bmkxRTlFBllncmF2ZQZ5Z3JhdmURcXVvdGVsZWZ0cmV2ZXJzZWQHdW5pMjAxRgd1bmkyMDIzBm1pbnV0ZQZzZWNvbmQNcHJpbWVyZXZlcnNlZAd1bmkyMDM2DHplcm9zdXBlcmlvcgd1bmkyMDcxDGZvdXJzdXBlcmlvcgxmaXZlc3VwZXJpb3ILc2l4c3VwZXJpb3INc2V2ZW5zdXBlcmlvcg1laWdodHN1cGVyaW9yDG5pbmVzdXBlcmlvcgx6ZXJvaW5mZXJpb3ILb25laW5mZXJpb3ILdHdvaW5mZXJpb3INdGhyZWVpbmZlcmlvcgxmb3VyaW5mZXJpb3IMZml2ZWluZmVyaW9yC3NpeGluZmVyaW9yDXNldmVuaW5mZXJpb3INZWlnaHRpbmZlcmlvcgxuaW5laW5mZXJpb3IDd29uBEV1cm8HdW5pMjBBRQd1bmkyMEIxB3VuaTIwQjQHdW5pMjBCOAd1bmkyMEI5B3VuaTIwQkEJYWZpaTYxMjQ4CWFmaWk2MTI4OQlhZmlpNjEzNTIHdW5pMjExNwd1bmkyMTIwCWVzdGltYXRlZAd1bmkyMTUwB3VuaTIxNTEHdW5pMjE1MghvbmV0aGlyZAl0d290aGlyZHMHdW5pMjE1NQd1bmkyMTU2B3VuaTIxNTcHdW5pMjE1OAd1bmkyMTU5B3VuaTIxNUEJb25lZWlnaHRoDHRocmVlZWlnaHRocwtmaXZlZWlnaHRocwxzZXZlbmVpZ2h0aHMJYXJyb3dsZWZ0B2Fycm93dXAKYXJyb3dyaWdodAlhcnJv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wMDAwMABgP6AwAGA/oDAwMDAwMDAwAAAAAQAAAPAA8AJwAADAAkADQARAAARETMRFTUhETMRATUzFSU1MxXAAkDA/cDA/oDABIADAP0AwMADAPxABIDAwMDAwAAABAAAA8ADwAnAAAMACQANABEAABERMxEVNSERMxEBNTMVNTUzFcACQMD9wMDABIADAP0AwMADAPxABIDAwMDAwAAAAAAFAAADwAPACcAAAwAJAA0AEQAVAAARETMRFTUhETMRATUzFTM1MxUlNTMVwAJAwP0AwMDA/oDABIADAP0AwMADAPxABIDAwMDAwMDAAAAAAAQAAAPAA8AJAAADAAkADQARAAARETMRFTUhETMRATUzFTM1MxXAAkDA/QDAwMAEgAMA/QDAwAMA/EAEgMDAwMAAAAAABQAAAwADwAnAAAMABwAPABMAFwAAETUhFQERMxEBNSE1IREzEQE1MxU1NTMVAwD9AMACQP3AAkDA/cDAwAMAwMACQAJA/cD+gMDAAkD8QASAwMDAwMAAAAMAAAMAA8AJAAADAAcAEwAAAREzEQE1IRUBETMRMxUjFSEVIREDAMD9wAGA/QDAwMACQP3ABUABgP6AAYDAwPxABgD9wMDAwP6AAAADAAADAAPAB4AAAwAHAA8AABE1IRUBETMRATUhNSERMxEDAP0AwAJA/cACQMADAMDAAkACQP3A/oDAwAJA/EAAAwAAA8ADwAqAAAsADwATAAARETMVITUzESMRIRERNSEVATUhFcACQMDA/cACQP3AAkADwASAwMD7gAMA/QAEgMDAAYDAwAAABAAAA8ADwAkAAAMADQARABUAABE1MxUVNSE1ITUhNTMRATUhFQE1IRXAAkD9wAJAwP0AAkD9wAJABIDAwMDAwMDA/QADAMDAAYDAwAAAAAACAAADwAPACoAACwATAAARETMVITUzESMRIRERETMVMzUzEcACQMDA/cDAwMADwASAwMD7gAMA/QAEgAJAwMD9wAAAAAQAAAPAA8AJwAADAA0AEQAZAAARNTMVFTUhNSE1ITUzEQE1IRUBETMVMzUzEcACQP3AAkDA/QACQP3AwMDABIDAwMDAwMDA/QADAMDAAYABgMDA/oAAAAADAAACQAPACQAABQARABUAAAERMxUzFQERMxUhNTMRIxEhERE1IRUCQMDA/EDAAkDAwP3AAkAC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AAAAAAADAAADAAPAB4AABwALAA8AABERMxEhFSERAREzEQE1IRXAAkD9wAJAwP0AAkADAAPA/oDA/oACQAGA/oABgMDAAAAAAAQAAAMAA8AHgAADAAcACwAPAAABETMRATUhFSURMxERNSEVAwDA/QACQP0AwAMAAwABgP6AAYDAwMABgP6AAYDAwAAAAwAAA8ADwAeAAAMABwAPAAATNSEVJREzESERITUhFSMRwAGA/cDAAYD+gAMAwAPAwMDAAkD9wAJAwMD9wAAAAAEAAAPAA8AHgAAHAAABESE1IRUhEQGA/oADwP6AA8ADAMDA/QAAAAADAAADwAPAB4AAAwAHAAsAABM1IRUlETMRIREzEcACQP0AwAJAwAPAwMDAAwD9AAMA/QAAAwAAAwADwAeAAAMABwAVAAABETMRIREzERMRIzUzESEVIxEzFSMRAwDA/EDAwMDAAYDAwMAFQAGA/oACQP3A/cABgMACQMD+gMD+gAAAAAAJAAADAAPAB4AAAwAHAAsADwATABcAGwAfACMAABERMxEhETMRATUzFTM1MxUlNTMVJTUzFTM1MxUlNTMVITUzFcACQMD9AMDAwP6AwP6AwMDA/QDAAkDAAwABgP6AAYD+gAGAwMDAwMDAwMDAwMDAwMDAwMAAAAADAAADAAPAB4AAAwAPABMAABERMxETESM1MxEzETMVIxETETMRwMDAwMDAwMDABUACQP3A/cABgMACQP3AwP6AAkACQP3AAAAFAAADwAPAB4AAAwAHAAsADwATAAATNTMVMzUzFSURMxEhETMRIREzEcDAwMD+gMD9wMACQMADwMDAwMDAAYD+gAMA/QADAP0AAAAAAwAAA8ACQAkAAAMABwALAAATETMRATUzFTM1MxXAwP6AwMDAA8ADwPxABIDAwMDAAAAAAAUAAAPAA8AJAAADAAcACwAPABMAABM1IRUlETMRIREzEQE1MxUzNTMVwAJA/QDAAkDA/QDAwMADwMDAwAMA/QADAP0AA8DAwMDAAAAEAAADwAPAB4AAAwAHAAsADwAAEzUhFSURMxEhETMRATUhFcACQP0AwAJAwP0AAkADwMDAwAJA/cACQP3AAkDAwAAAAAQAAAPAA8AJwAADAAcACwAPAAATNSEVJREzESERMxEBETMRwAJA/QDAAkDA/cDAA8DAwMADAP0AAwD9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AADDrAAAxEAAAMTIAADFYAAAxggAAMacAADHOAAAx9gAAMhwAADIyAAAySAAAMl4AADJ1AAAyjwAAMqoAADLDAAAy2QAAMvIAADMJAAAzMwAAM0YAADNdAAAzdwAAM4MAADOPAAAzqgAAM7sAADPRAAAz5wAAM+4AADP4AAA0AwAANBUAADQhAAA0NQAANFIAADRhAAA0eQAANI0AADSYAAA0pwAANLoAADTLAAA03AAANPMAADUBAAA1DwAANSEAADU0AABAAAAAgAANpQQ/l8PPPUACwYAAAAAANA0HEwAAAAA0DOsHP6AAkAIQAqAAAAACAACAAEAAAAAAYAAAAAAAAABgAAAAYAAAAGAAAADAAAABIAAAASAAAAEgAAABIAAAAGAAAADwAAAA8AAAAPAAAAEgAAAAYAAAASAAAABgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAABgAAAAYAAAAPAAAAEgAAAA8AAAASAAAAFQAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAADAAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAADAAAABIAAAAMAAAAEgAAABIAAAAJAAAAEgAAABIAAAASAAAAEgAAABIAAAAPAAAAEgAAABIAAAAGAAAAEgAAAA8AAAAJAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAAAwAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAAPAAAABgAAAA8AAAAVAAAABgAAAA8AAAASAAAAEgAAABIAAAAGAAAAEgAAAA8AAwAYAAAADAAAAA8AAAAPAAAAGAAAABIAAAAMAAAAEgAAAAwAAAAMAAAACQAAABIAAAASAAAABgAAAAwAAwAMAAAADAAAAA8AAAAbAAAAGwAAABsAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAHgAAABIAAAASAAAAEgAAABIAAAASAAAADAAAAAwAAAAMAAAADAAAABUAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAAPAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAAeAAAAEgAAABIAAAASAAAAEgAAABIAAAAGA/0ACQAAAAkD/QAJA/0AEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABgAAAAVAAAAFQAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABUAAAAPA/0ADwP9AAwAAAAJA/0ADAAAAAkD/QAMAAAACQAAAAwAAAAGAAAAHgAAABgAAAASAAAAFQAAABIAAAAPAAAADwAAABIAAAAJAAAAEgAAAAkAAAASAAAADAAAABIAAAAMAAAAFQAAAAwAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAAYAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAAeAAAAHgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAAAwAAAASAAAAEgAAABIAAAAMAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAAPAAAAEgAAAA8AAAASAAAAEgAAABIAAAASAAAAEgAAABUAAAAVAAAAEgAAABIAAAASAAAADwAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAAB4AAAAeAAAAEgAAABIAAAASAAAAEgAAABIAAAAMAAAAEgAAABIAAAASAAAADAAAAAwAAAAMAAAACQAAAAkAAAAMAAAACQADAAwAAAAJAAAAEgAAAA8AAAAJAAAACQAAAAYAAAAGAAAAEgAAABgAAAAGAAAAGAAAABgAAAASAAAAGAAAABgAAAAYAAAADwP9ABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAADAAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAAAwAAAASAAAAEgAAABIAAAASAAAABgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAADwAAAAYAAAAPAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAADAAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAAVAAAAEgAAABIAAAASAAAADAAAAAwAAAASAAAAHgAAAB4AAAAVAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAAVAAAAEgAAABIAAAAVAAAAFQAAABgAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAAA8AAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAAYAAAAEgAAABUAAAASAAAAEgAAABUAAAASAAAAFQAAAA8AAAASAAAAEgAAABIAAAASAAAAEgAAABUAAAASAAAAEgAAABIAAAAGAAAADAAAABIAAAAbAAAAGwAAABUAAAAPAAAAEgAAABIAAAASAAAAFQAAABUAAAASAAAAEgAAABIAAAASAAAAFQAAABUAAAAVAAAAEgAAABIAAAASAAAAEgAAABIAAAAVAAAAFQAAABUAAAAVAAAAEgAAABIAAAAVAAAADwAAABIAAAASAAAAFQAAABIAAAAVAAAAFQAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABUAAAAVAAAAFQAAABUAAAASAAAAEgAAABIAAAASAAAABgAAABIAAAASAAAAFQAAABUAAAASAAAAEgAAABUAAAAVAAAAFQAAABIAAAAGAAAAEgAAABIAAAAeAAAAHgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAAJAAAACQAAAAkAAAAJAAAADwAAAA8AAAAPAAAADwAAAAwAAAAMAAAACQAAAAwAAAASAAAAGAAAAAwAAAASAAAADAAAABIAAAAJAAAACQAAAAwD+gAMAAAABgAAAAwAAAAMAAAADAAAAAwAAAAMAAAADAAAAAwAAAAMAAAADAAAAAwAAAAMAAAADAAAAAwAAAAMAAAADAAAAAwAAAASAAAAEgAAABIAAAASAAAAEgAAABIAAAASAAAAEgAAABgAAAAPAAAAGwAAABgAAAAYAAAAGAAAABUAAAAbAAAAGwAAACQAAAAbAAAAGwAAABsAAAAbAAAAGwAAABsAAAAbAAAAGwAAABsAAAAbAAAAGwAAABsAAAAYAAAAGAAAABgAAAAYAAAAGAAAABUAAwAYAAAAGAAAABgAAAAYAAAAGAAAABIAAAAbAAAAGAAAABIAAAASAAAAFQAAABIAAAAVAAAAFQAAAAwAAAAMAAAAEgAAABIAAAAPAAAADwAAABUAAAAVAAAAEgAAABUAAAAPAAAAFQAAABUAAAAPAAAADwAAABIAAAAJAAAACQAAABUAAAAYAAAAAAQAB//8AAgAAAAEAAAAAAAEAAAAOAAAAGAAgAAAAAgABAAEC1AABAAQAAAACAAAAAQAAAAEAAAAAABoBPgABAAAAAAAAABsAAAABAAAAAAABAAsAGwABAAAAAAACAAcAJgABAAAAAAADAA8ALQABAAAAAAAEAA8APAABAAAAAAAFAAsASwABAAAAAAAGABMAVgABAAAAAAAIABYAaQABAAAAAAAJAAwAfwABAAAAAAALABYAiwABAAAAAAAMABYAoQABAAAAAAANACgAtwABAAAAAAATACkA3wADAAEECQAAADYBCAADAAEECQABABYBPgADAAEECQACAA4BVAADAAEECQADAB4BYgADAAEECQAEAB4BgAADAAEECQAFABYBngADAAEECQAGACYBtAADAAEECQAIACwB2gADAAEECQAJABgCBgADAAEECQALACwCHgADAAEECQAMACwCSgADAAEECQANAFACdgADAAEECQATAFICxkNvcHlyaWdodCBBbmRyZXcgVHlsZXIgMjAxNE1pbmVjcmFmdGlhUmVndWxhck1pbmVjcmFmdGlhIDIuME1pbmVjcmFmdGlhIDIuMFZlcnNpb24gMi4wTWluZWNyYWZ0aWEtUmVndWxhcmh0dHA6Ly9hbmRyZXd0eWxlci5uZXRBbmRyZXcgVHlsZXJodHRwOi8vYW5kcmV3dHlsZXIubmV0aHR0cDovL2FuZHJld3R5bGVyLm5ldENyZWF0aXZlIENvbW1vbnMgQXR0cmlidXRpb24gU2hhcmUgQWxpa2VGaXZlIGJpZyBxdWFja2luZyB6ZXBoeXJzIGpvbHQgbXkgd2F4IGJlZABDAG8AcAB5AHIAaQBnAGgAdAAgAEEAbgBkAHIAZQB3ACAAVAB5AGwAZQByACAAMgAwADEANABNAGkAbgBlAGMAcgBhAGYAdABpAGEAUgBlAGcAdQBsAGEAcgBNAGkAbgBlAGMAcgBhAGYAdABpAGEAIAAyAC4AMABNAGkAbgBlAGMAcgBhAGYAdABpAGEAIAAyAC4AMABWAGUAcgBzAGkAbwBuACAAMgAuADAATQBpAG4AZQBjAHIAYQBmAHQAaQBhAC0AUgBlAGcAdQBsAGEAcgBoAHQAdABwADoALwAvAGEAbgBkAHIAZQB3AHQAeQBsAGUAcgAuAG4AZQB0AEEAbgBkAHIAZQB3ACAAVAB5AGwAZQByAGgAdAB0AHAAOgAvAC8AYQBuAGQAcgBlAHcAdAB5AGwAZQByAC4AbgBlAHQAaAB0AHQAcAA6AC8ALwBhAG4AZAByAGUAdwB0AHkAbABlAHIALgBuAGUAdABDAHIAZQBhAHQAaQB2AGUAIABDAG8AbQBtAG8AbgBzACAAQQB0AHQAcgBpAGIAdQB0AGkAbwBuACAAUwBoAGEAcgBlACAAQQBsAGkAawBlAEYAaQB2AGUAIABiAGkAZwAgAHEAdQBhAGMAawBpAG4AZwAgAHoAZQBwAGgAeQByAHMAIABqAG8AbAB0ACAAbQB5ACAAdwBhAHgAIABiAGUAZAAAAAAAAwAAAAMAAAAeAAEAAAAAAyYAAwABAAAFMAAAAAQDCAAAAK4AgAAGAC4AfgCsAX8BgwGPAZIBtwHrAe8B/wIbAjcCWQKSAscCywLdA3UDfgOKA4wDoQPOA9cEXwRjBHUEkwSdBKMEqwSzBLsEwgTKBM8E1QTZBOkE8R6FHp4e8yAjICYgMCAzIDYgOiBEIHEgeSCJIKkgrCCuILEgtCC6IQUhEyEXISAhIiEuIV4hmSIGIhoiHiIrIjQiSCJgImUloSWzJbclyyXPJkAmQiZrJm8n6fsC//8AAAAgAKEArgGCAY8BkgG1AeQB7gH6AhgCNwJZApICxgLJAtgDdAN+A4QDjAOOA6MD1wQABGIEcgSKBJYEoASqBK4EtgTABMUEzQTSBNgE4gTsHoAenh7yIBggJiAwIDIgNSA5IEQgcCB0IIAgqSCsIK4gsSC0ILghBSETIRYhICEiIS4hUCGQIgUiGiIeIisiNCJIImAiZCWgJbIltiXLJc8mQCZCJmkmbSfo+wH////j/8H/wP++AAAAAP+P/2P/Yf9X/z8AAAAAAAD+mP6X/ov99QAA/egAAP3m/eUAAP21/bP9pf2R/Y/9jf2H/YX9g/1//X39e/15/Xf9b/1t498AAON04lAAAAAA4kTiQ+JBAADiDeIL4gUAAAAAAAAAAAAA4dwAAAAA4YMAAAAAAADhTuEd4LIAAAAAAAAAAAAAAADgW90h3RHdDwAAAAAAAAAA3GLcYdrpB9IAAQAAAAAAAAAAAKYApgAAAAAAAAAAAAAAnACcAJwAAAAAAAAAAACUAAAAkgAAAAAAjgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAbAAAAAAAaABoAAAAAAAAAGIAAAAAAAAAXABcAFwAXABcAAAAWgBaAAAAWABYAFgAAAAAAAAAUgBSAFIAUgBSAFIAAAAAAAAAAABKAEoASgBKAAAAAAAAAAAAAAFCAUMBWwFcAV0BawFzAbQCZQJ0AnUCfAKPApACkQKSApMClwKYApsCnAKdArkCugK7ArwCvQK+AscCyALJAsoABgIKAAAAAAEAAAEAAAAAAAAAAAAAAAAAAAABAAIAAAAAAAAAAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAAAAAAADAAQABQAGAAcACAAJAAoACwAMAA0ADgAPABAAEQASABMAFAAVABYAFwAYABkAGgAbABwAHQAeAB8AIAAhACIAIwAkACUAJgAnACgAKQAqACsALAAtAC4ALwAwADEAMgAzADQANQA2ADcAOAA5ADoAOwA8AD0APgA/AEAAQQBCAEMARABFAEYARwBIAEkASgBLAEwATQBOAE8AUABRAFIAUwBUAFUAVgBXAFgAWQBaAFsAXABdAF4AXwBgAGEAAACEAIUAhwCJAJEAlgCcAKEAoACiAKQAowClAKcAqQCoAKoAqwCtAKwArgCvALEAswCyALQAtgC1ALoAuQC7ALwCcABwAGMAZABoAnIAdgCfAG4AagKcAHQAaQK+AIYAmAK6AHECvwLAAGYAdQAAAAAAAAGlArsAawB6AY4ApgC4AH8AYgBtArkBQwK9ArgAbAB7AnQAAACAAIMAlQESARMAAAAAAmwCbQJoAmkAtwAAAL8BOAJ8ApACegJ7AtMC1AJxAHcCagJuAnUAggCKAIEAiwCIAI0AjgCPAIwAkwCUAAAAkgCaAJsAmQDxAV4BZwBvAWMBZAFlAHgBaAFmAV8ABAMIAAAArgCAAAYALgB+AKwBfwGDAY8BkgG3AesB7wH/AhsCNwJZApICxwLLAt0DdQN+A4oDjAOhA84D1wRfBGMEdQSTBJ0EowSrBLMEuwTCBMoEzwTVBNkE6QTxHoUenh7zICMgJiAwIDMgNiA6IEQgcSB5IIkgqSCsIK4gsSC0ILohBSETIRchICEiIS4hXiGZIgYiGiIeIisiNCJIImAiZSWhJbMltyXLJc8mQCZCJmsmbyfp+wL//wAAACAAoQCuAYIBjwGSAbUB5AHuAfoCGAI3AlkCkgLGAskC2AN0A34DhAOMA44DowPXBAAEYgRyBIoElgSgBKoErgS2BMAExQTNBNIE2ATiBOwegB6eHvIgGCAmIDAgMiA1IDkgRCBwIHQggCCpIKwgriCxILQguCEFIRMhFiEgISIhLiFQIZAiBSIaIh4iKyI0IkgiYCJkJaAlsiW2JcslzyZAJkImaSZtJ+j7Af///+P/wf/A/74AAAAA/4//Y/9h/1f/PwAAAAAAAP6Y/pf+i/31AAD96AAA/eb95QAA/bX9s/2l/ZH9j/2N/Yf9hf2D/X/9ff17/Xn9d/1v/W3j3wAA43TiUAAAAADiROJD4kEAAOIN4gviBQAAAAAAAAAAAADh3AAAAADhgwAAAAAAAOFO4R3gsgAAAAAAAAAAAAAAAOBb3SHdEd0PAAAAAAAAAADcYtxh2ukH0gABAAAAAAAAAAAApgCmAAAAAAAAAAAAAACcAJwAnAAAAAAAAAAAAJQAAACSAAAAAACOAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABsAAAAAABoAGgAAAAAAAAAYgAAAAAAAABcAFwAXABcAFwAAABaAFoAAABYAFgAWAAAAAAAAABSAFIAUgBSAFIAUgAAAAAAAAAAAEoASgBKAEoAAAAAAAAAAAAAAUIBQwFbAVwBXQFrAXMBtAJlAnQCdQJ8Ao8CkAKRApICkwKXApgCmwKcAp0CuQK6ArsCvAK9Ar4CxwLIAskCyg==")
}
local customFontAsset = (Register_Font("AstraMinecraftia!", 400, "Normal", fontFile))
local fonts = { main = Font.new(customFontAsset, Enum.FontWeight.Regular, Enum.FontStyle.Normal) }
notifications:SetTextFontFace(fonts.main)

local function ensureGradient(value, BoxGradient)
	if not BoxGradient then
		BoxGradient = "BoxGradient"
	end
	local FindFirstChild = (value:FindFirstChild(BoxGradient))
	if not FindFirstChild then
		FindFirstChild = (Instance.new("UIGradient"))
		FindFirstChild.Name = BoxGradient
		FindFirstChild.Parent = value
	end
	return FindFirstChild
end

local function formatPlayerName(player)
	if esp.Name_Mode == "DisplayName" then
		return player.DisplayName
	end
	if esp.Name_Mode == "Username" then
		return "@" .. player.Name
	end
	return string.format("%s (@%s)", player.DisplayName, player.Name)
end

local guiParent = gethui and gethui() or game:GetService("CoreGui")
local espController = {
	players = {}
}
espController.screengui = (Instance.new("ScreenGui", guiParent))
espController.cache = (Instance.new("ScreenGui", guiParent))
espController.connections = {}
espController.screengui.IgnoreGuiInset = true
espController.screengui.DisplayOrder = -1
espController.screengui.Name = "\0"
espController.cache.Enabled = false

function espController:get_screen_pos(worldPosition)
	local screenPosition, onScreen = EspCamera:WorldToViewportPoint(worldPosition)
	return screenPosition, onScreen
end

function espController:box_solve(rootPart)
	if not rootPart then
		return nil, nil, nil
	end
	local cameraCFrame = EspCamera.CFrame
	local position = rootPart.Position
	local upVector = rootPart.CFrame.UpVector
	local distance = (position - cameraCFrame.Position).Magnitude
	local topPoint, onScreen = EspCamera:WorldToViewportPoint(position + upVector * 1.8)
	local bottomPoint = EspCamera:WorldToViewportPoint(position - upVector * 2.5)
	local width = math.max(math.floor(math.abs(topPoint.X - bottomPoint.X)), 3)
	local height = math.max(math.floor(math.max(math.abs(bottomPoint.Y - topPoint.Y), width / 2)), 3)
	local size = Vector2.new(math.floor(math.max(height / 1.5, width)), height)
	local screenPosition = Vector2.new(
		math.floor(topPoint.X * 0.5 + bottomPoint.X * 0.5 - size.X * 0.5),
		math.floor(math.min(topPoint.Y, bottomPoint.Y))
	)
	return size, screenPosition, onScreen, distance
end

function espController.create(_, className, properties)
	local object = Instance.new(className)
	for property, value in pairs(properties) do
		object[property] = value
	end
	return object
end

function espController:get_boxy_skeleton(character)
	local lines = {}
	local function add(a, b)
		if a and b then
			lines[#lines + 1] = { a.Position, b.Position }
		end
	end

	local upperTorso = character:FindFirstChild("UpperTorso")
	if upperTorso then
		local head = character:FindFirstChild("Head")
		local lowerTorso = character:FindFirstChild("LowerTorso")
		local leftUpperArm = character:FindFirstChild("LeftUpperArm")
		local rightUpperArm = character:FindFirstChild("RightUpperArm")
		local leftHand = character:FindFirstChild("LeftHand")
		local rightHand = character:FindFirstChild("RightHand")
		local leftUpperLeg = character:FindFirstChild("LeftUpperLeg")
		local rightUpperLeg = character:FindFirstChild("RightUpperLeg")
		local leftFoot = character:FindFirstChild("LeftFoot")
		local rightFoot = character:FindFirstChild("RightFoot")
		add(head, upperTorso)
		add(upperTorso, lowerTorso)
		add(upperTorso, leftUpperArm)
		add(leftUpperArm, leftHand)
		add(upperTorso, rightUpperArm)
		add(rightUpperArm, rightHand)
		add(lowerTorso, leftUpperLeg)
		add(leftUpperLeg, leftFoot)
		add(lowerTorso, rightUpperLeg)
		add(rightUpperLeg, rightFoot)
		return lines
	end

	local head = character:FindFirstChild("Head")
	local torso = character:FindFirstChild("Torso")
	local leftArm = character:FindFirstChild("Left Arm")
	local rightArm = character:FindFirstChild("Right Arm")
	local leftLeg = character:FindFirstChild("Left Leg")
	local rightLeg = character:FindFirstChild("Right Leg")
	if not (head and torso and leftArm and rightArm and leftLeg and rightLeg) then
		return lines
	end
	local top = torso.CFrame * CFrame.new(0, torso.Size.Y / 2, 0)
	local bottom = torso.CFrame * CFrame.new(0, -torso.Size.Y / 2, 0)
	local leftShoulder = torso.CFrame * CFrame.new(-torso.Size.X / 2 - leftArm.Size.X / 2, torso.Size.Y / 2, 0)
	local rightShoulder = torso.CFrame * CFrame.new(torso.Size.X / 2 + rightArm.Size.X / 2, torso.Size.Y / 2, 0)
	local leftHip = torso.CFrame * CFrame.new(-torso.Size.X / 4, -torso.Size.Y / 2, 0)
	local rightHip = torso.CFrame * CFrame.new(torso.Size.X / 4, -torso.Size.Y / 2, 0)
	lines[#lines + 1] = { top.Position, bottom.Position }
	lines[#lines + 1] = { top.Position, leftShoulder.Position }
	lines[#lines + 1] = { top.Position, rightShoulder.Position }
	lines[#lines + 1] = { leftShoulder.Position, (leftArm.CFrame * CFrame.new(0, -leftArm.Size.Y / 2, 0)).Position }
	lines[#lines + 1] = { rightShoulder.Position, (rightArm.CFrame * CFrame.new(0, -rightArm.Size.Y / 2, 0)).Position }
	lines[#lines + 1] = { bottom.Position, leftHip.Position }
	lines[#lines + 1] = { bottom.Position, rightHip.Position }
	lines[#lines + 1] = { leftHip.Position, (leftLeg.CFrame * CFrame.new(0, -leftLeg.Size.Y / 2, 0)).Position }
	lines[#lines + 1] = { rightHip.Position, (rightLeg.CFrame * CFrame.new(0, -rightLeg.Size.Y / 2, 0)).Position }
	return lines
end

function espController:create_object(player)
	local Name = player.Name
	local sourceData = {
		objects = {}
	}
	local currentData = { character = nil, humanoid = nil }
	sourceData.info = currentData
	sourceData.drawings = {}
	sourceData.skeleton = {}
	espController[Name] = sourceData
	local espEntry = espController[player.Name]
	if Drawing then
		for _ = 1, 14 do
			local drawingLine = (Drawing.new("Line"))
			drawingLine.Visible = false
			drawingLine.Thickness = 3
			local skeletonOutline = (Drawing.new("Line"))
			skeletonOutline.Visible = false
			skeletonOutline.Thickness = 1
			table.insert(espEntry.drawings, drawingLine)
			table.insert(espEntry.drawings, skeletonOutline)
			local skeleton = espEntry.skeleton
			local options = { out = drawingLine, in_line = skeletonOutline }
			table.insert(skeleton, options)
		end
		espEntry.headdot_out = (Drawing.new("Circle"))
		espEntry.headdot_out.Visible = false
		espEntry.headdot_out.Thickness = 3
		espEntry.headdot_out.Filled = false
		table.insert(espEntry.drawings, espEntry.headdot_out)
		espEntry.headdot = (Drawing.new("Circle"))
		espEntry.headdot.Visible = false
		espEntry.headdot.Thickness = 1
		espEntry.headdot.Filled = false
		table.insert(espEntry.drawings, espEntry.headdot)
	end
	local objects = espEntry.objects
	local holderStyle = {
		Parent = espController.screengui,
		Name = "\0",
		BackgroundTransparency = 1,
		ClipsDescendants = false,
		Position = newUDim2(0, 0, 0, 0),
		BorderColor3 = fromRGB(0, 0, 0),
		Size = newUDim2(0, 0, 0, 0),
		BorderSizePixel = 0,
		BackgroundColor3 = fromRGB(255, 255, 255)
	}
	objects.holder = (espController:create("Frame", holderStyle))
	local savedData = {}
	local Boxes = esp.Boxes
	if Boxes then
		Boxes = not (esp.Box_Type == "Corner")
	end
	Boxes = Boxes and objects.holder or espController.cache
	savedData.Parent = Boxes
	local LineJoinMode = Enum.LineJoinMode
	savedData.LineJoinMode = LineJoinMode.Miter
	objects.box_outline = (espController:create("UIStroke", savedData))
	local nameStyle = {
		FontFace = fonts.main,
		Parent = espController.cache,
		TextColor3 = esp.Name_Color.Color,
		BorderColor3 = fromRGB(0, 0, 0),
		Text = formatPlayerName(player),
		Name = "\0",
		TextStrokeTransparency = 0,
		AnchorPoint = newVector2(0, 1),
		Size = newUDim2(1, 0, 0, 0),
		BackgroundTransparency = 1,
		Position = newUDim2(0, 0, 0, -5),
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.Y,
		TextSize = 10
	}
	objects.name = (espController:create("TextLabel", nameStyle))
	local forceFieldStyle = {
		FontFace = fonts.main,
		Parent = objects.holder,
		TextColor3 = fromRGB(0, 140, 255),
		BorderColor3 = fromRGB(0, 0, 0),
		Text = "FF",
		Name = "\0",
		TextStrokeTransparency = 0,
		AnchorPoint = newVector2(0, 0),
		Size = newUDim2(0, 0, 0, 0),
		BackgroundTransparency = 1,
		Position = newUDim2(1, 6, 0, 0),
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.XY,
		TextSize = 10,
		Visible = false
	}
	objects.ff_text = (espController:create("TextLabel", forceFieldStyle))
	local downedStyle = {
		FontFace = fonts.main,
		Parent = objects.holder,
		TextColor3 = fromRGB(255, 0, 0),
		BorderColor3 = fromRGB(0, 0, 0),
		Text = "D",
		Name = "\0",
		TextStrokeTransparency = 0,
		AnchorPoint = newVector2(0, 0),
		Size = newUDim2(0, 0, 0, 0),
		BackgroundTransparency = 1,
		Position = newUDim2(1, 6, 0, 0),
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.XY,
		TextSize = 10,
		Visible = false
	}
	objects.downed_text = (espController:create("TextLabel", downedStyle))
	local combatZoneStyle = {
		FontFace = fonts.main,
		Parent = objects.holder,
		TextColor3 = esp.CombatZone_Color.Color,
		BorderColor3 = fromRGB(0, 0, 0),
		Text = "⚔CZ",
		Name = "\0",
		TextStrokeTransparency = 0,
		AnchorPoint = newVector2(0, 0),
		Size = newUDim2(0, 0, 0, 0),
		BackgroundTransparency = 1,
		Position = newUDim2(1, 6, 0, 0),
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.XY,
		TextSize = 10,
		Visible = false
	}
	objects.combat_zone_text = (espController:create("TextLabel", combatZoneStyle))
	local levelStyle = {
		FontFace = fonts.main,
		Parent = objects.holder,
		TextColor3 = esp.Level_Color.Color,
		BorderColor3 = fromRGB(0, 0, 0),
		Text = "L0",
		Name = "\0",
		TextStrokeTransparency = 0,
		AnchorPoint = newVector2(0, 0),
		Size = newUDim2(0, 0, 0, 0),
		BackgroundTransparency = 1,
		Position = newUDim2(1, 6, 0, 0),
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.XY,
		TextSize = 10,
		Visible = false
	}
	objects.level_text = (espController:create("TextLabel", levelStyle))
	local entryData = {}
	local boxParent = esp.Boxes
	if boxParent then
		boxParent = not (esp.Box_Type == "Corner")
	end
	boxParent = boxParent and objects.holder or espController.cache
	entryData.Parent = boxParent
	entryData.Name = "\0"
	entryData.BackgroundTransparency = 1
	entryData.Position = (newUDim2(0, 1, 0, 1))
	entryData.BorderColor3 = (fromRGB(0, 0, 0))
	entryData.Size = (newUDim2(1, -2, 1, -2))
	entryData.BorderSizePixel = 0
	entryData.BackgroundColor3 = (fromRGB(255, 255, 255))
	objects.box_handler = (espController:create("Frame", entryData))
	local drawData = {
		Color = fromRGB(255, 255, 255),
		LineJoinMode = Enum.LineJoinMode.Miter,
		Name = "\0",
		Parent = objects.box_handler
	}
	objects.box_color = (espController:create("UIStroke", drawData))
	local boxInnerStyle = {
		Parent = objects.box_handler,
		Name = "\0",
		BackgroundTransparency = 1,
		Position = newUDim2(0, 1, 0, 1),
		BorderColor3 = fromRGB(0, 0, 0),
		Size = newUDim2(1, -2, 1, -2),
		BorderSizePixel = 0,
		BackgroundColor3 = fromRGB(255, 255, 255)
	}
	objects.outline = (espController:create("Frame", boxInnerStyle))
	local objectData = { Parent = objects.outline, LineJoinMode = Enum.LineJoinMode.Miter }
	espController:create("UIStroke", objectData)
	local playerData = { Visible = true, BorderColor3 = fromRGB(0, 0, 0) }
	local cornerParent = esp.Boxes
	if cornerParent then
		cornerParent = esp.Box_Type == "Corner"
	end
	cornerParent = cornerParent and objects.holder or espController.cache
	playerData.Parent = cornerParent
	playerData.BackgroundTransparency = 1
	playerData.Position = (newUDim2(0, -1, 0, 2))
	playerData.Name = "\0"
	local refresh = newUDim2
	playerData.Size = (refresh(1, 0, 1, 0))
	playerData.BorderSizePixel = 0
	playerData.BackgroundColor3 = (fromRGB(255, 255, 255))
	objects.corners = (espController:create("Frame", playerData))
	local style = {
		Parent = objects.corners,
		Name = "line",
		Position = newUDim2(0, 0, 0, -2),
		BorderColor3 = fromRGB(0, 0, 0),
		Size = newUDim2(0.4, 0, 0, 3),
		BorderSizePixel = 0,
		BackgroundColor3 = fromRGB(0, 0, 0)
	}
	objects["1"] = (espController:create("Frame", style))
	local lookup = {
		Parent = objects["1"],
		Position = newUDim2(0, 1, 0, 1),
		BorderColor3 = fromRGB(0, 0, 0),
		Size = newUDim2(1, -2, 1, -2),
		BorderSizePixel = 0,
		BackgroundColor3 = esp.Box_Color.Color
	}
	espController:create("Frame", lookup)
	local layout = {
		Parent = objects.corners,
		Name = "line",
		Position = newUDim2(0, 0, 0, 1),
		BorderColor3 = fromRGB(0, 0, 0),
		Size = newUDim2(0, 3, 0.25, 0),
		BorderSizePixel = 0,
		BackgroundColor3 = fromRGB(0, 0, 0)
	}
	objects["2"] = (espController:create("Frame", layout))
	local topLeftVerticalFill = {
		Parent = objects["2"],
		Position = newUDim2(0, 1, 0, -2),
		BorderColor3 = fromRGB(0, 0, 0),
		Size = newUDim2(1, -2, 1, 1),
		BorderSizePixel = 0,
		BackgroundColor3 = esp.Box_Color.Color
	}
	espController:create("Frame", topLeftVerticalFill)
	local metadata = {
		AnchorPoint = newVector2(1, 0),
		Parent = objects.corners,
		Name = "line",
		Position = newUDim2(1, 0, 0, -2),
		BorderColor3 = fromRGB(0, 0, 0),
		Size = newUDim2(0.4, 0, 0, 3),
		BorderSizePixel = 0,
		BackgroundColor3 = fromRGB(0, 0, 0)
	}
	objects["3"] = (espController:create("Frame", metadata))
	local topRightHorizontalFill = {
		Parent = objects["3"],
		Position = newUDim2(0, 1, 0, 1),
		BorderColor3 = fromRGB(0, 0, 0),
		Size = newUDim2(1, -2, 1, -2),
		BorderSizePixel = 0,
		BackgroundColor3 = esp.Box_Color.Color
	}
	espController:create("Frame", topRightHorizontalFill)
	local profile = {
		AnchorPoint = newVector2(1, 0),
		Parent = objects.corners,
		Name = "line",
		Position = newUDim2(1, 0, 0, 1),
		BorderColor3 = fromRGB(0, 0, 0),
		Size = newUDim2(0, 3, 0.25, 0),
		BorderSizePixel = 0,
		BackgroundColor3 = fromRGB(0, 0, 0)
	}
	objects["4"] = (espController:create("Frame", profile))
	local topRightVerticalFill = {
		Parent = objects["4"],
		Position = newUDim2(0, 1, 0, -2),
		BorderColor3 = fromRGB(0, 0, 0),
		Size = newUDim2(1, -2, 1, 1),
		BorderSizePixel = 0,
		BackgroundColor3 = esp.Box_Color.Color
	}
	espController:create("Frame", topRightVerticalFill)
	local snapshot = {
		AnchorPoint = newVector2(0, 1),
		Parent = objects.corners,
		Name = "line",
		Position = newUDim2(0, 0, 1, -2),
		BorderColor3 = fromRGB(0, 0, 0),
		Size = newUDim2(0.4, 0, 0, 3),
		BorderSizePixel = 0,
		BackgroundColor3 = fromRGB(0, 0, 0)
	}
	objects["5"] = (espController:create("Frame", snapshot))
	local bottomLeftHorizontalFill = {
		Parent = objects["5"],
		Position = newUDim2(0, 1, 0, 1),
		BorderColor3 = fromRGB(0, 0, 0),
		Size = newUDim2(1, -2, 1, -2),
		BorderSizePixel = 0,
		BackgroundColor3 = esp.Box_Color.Color
	}
	espController:create("Frame", bottomLeftHorizontalFill)
	local values = {
		BorderColor3 = fromRGB(0, 0, 0),
		Rotation = 180,
		Parent = objects.corners,
		Name = "line",
		Position = newUDim2(0, 0, 1, -5),
		AnchorPoint = newVector2(0, 1),
		Size = newUDim2(0, 3, 0.25, 0),
		BorderSizePixel = 0,
		BackgroundColor3 = fromRGB(0, 0, 0)
	}
	objects["6"] = (espController:create("Frame", values))
	local bottomLeftVerticalFill = {
		Parent = objects["6"],
		Position = newUDim2(0, 1, 0, -2),
		BorderColor3 = fromRGB(0, 0, 0),
		Size = newUDim2(1, -2, 1, 1),
		BorderSizePixel = 0,
		BackgroundColor3 = esp.Box_Color.Color
	}
	espController:create("Frame", bottomLeftVerticalFill)
	local payload = {
		AnchorPoint = newVector2(1, 1),
		Parent = objects.corners,
		Name = "line",
		Position = newUDim2(1, 0, 1, -2),
		BorderColor3 = fromRGB(0, 0, 0),
		Size = newUDim2(0.4, 0, 0, 3),
		BorderSizePixel = 0,
		BackgroundColor3 = fromRGB(0, 0, 0)
	}
	objects["7"] = (espController:create("Frame", payload))
	local bottomRightHorizontalFill = {
		Parent = objects["7"],
		Position = newUDim2(0, 1, 0, 1),
		BorderColor3 = fromRGB(0, 0, 0),
		Size = newUDim2(1, -2, 1, -2),
		BorderSizePixel = 0,
		BackgroundColor3 = esp.Box_Color.Color
	}
	espController:create("Frame", bottomRightHorizontalFill)
	local record = {
		BorderColor3 = fromRGB(0, 0, 0),
		Rotation = 180,
		Parent = objects.corners,
		Name = "line",
		Position = newUDim2(1, 0, 1, -5),
		AnchorPoint = newVector2(1, 1),
		Size = newUDim2(0, 3, 0.25, 0),
		BorderSizePixel = 0,
		BackgroundColor3 = fromRGB(0, 0, 0)
	}
	objects["7"] = (espController:create("Frame", record))
	local bottomRightVerticalFill = {
		Parent = objects["7"],
		Position = newUDim2(0, 1, 0, -2),
		BorderColor3 = fromRGB(0, 0, 0),
		Size = newUDim2(1, -2, 1, 1),
		BorderSizePixel = 0,
		BackgroundColor3 = esp.Box_Color.Color
	}
	espController:create("Frame", bottomRightVerticalFill)
	local context = { AnchorPoint = newVector2(1, 0) }
	local Healthbar = esp.Healthbar
	Healthbar = Healthbar and objects.holder or espController.cache
	context.Parent = Healthbar
	context.Name = "\0"
	context.Position = (newUDim2(0, -1, 0, -1))
	context.BorderColor3 = (fromRGB(0, 0, 0))
	context.Size = (newUDim2(0, 4, 1, 2))
	context.BorderSizePixel = 0
	context.BackgroundColor3 = (fromRGB(0, 0, 0))
	objects.healthbar_holder = (espController:create("Frame", context))
	local config = {
		Parent = objects.healthbar_holder,
		Name = "\0",
		Position = newUDim2(0, 1, 0, 1),
		BorderColor3 = fromRGB(0, 0, 0),
		Size = newUDim2(1, -2, 1, -2),
		BorderSizePixel = 0,
		BackgroundColor3 = fromRGB(255, 255, 255)
	}
	objects.healthbar = (espController:create("Frame", config))
	local stateData = {
		FontFace = fonts.main,
		Parent = espController.cache,
		TextColor3 = esp.Health_High.Color,
		BorderColor3 = fromRGB(0, 0, 0),
		Text = "100"
	}
	stateData.Name = "\0"
	stateData.TextStrokeTransparency = 0
	stateData.AnchorPoint = (newVector2(1, 0))
	stateData.Size = (newUDim2(0, 0, 0, 0))
	stateData.BackgroundTransparency = 1
	local healthTextPosition = esp.Healthbar
	healthTextPosition = healthTextPosition and newUDim2(0, -7, 0, -1) or newUDim2(0, 0, 0, -1)
	stateData.Position = healthTextPosition
	stateData.BorderSizePixel = 0
	stateData.AutomaticSize = Enum.AutomaticSize.XY
	stateData.TextSize = 10
	objects.health_text = (espController:create("TextLabel", stateData))
	local armorTextStyle = {
		FontFace = fonts.main,
		Parent = espController.cache,
		TextColor3 = esp.Armor_Color.Color,
		BorderColor3 = fromRGB(0, 0, 0),
		Text = "0",
		Name = "\0",
		TextStrokeTransparency = 0,
		AnchorPoint = newVector2(0, 0),
		Size = newUDim2(0, 0, 0, 0),
		BackgroundTransparency = 1,
		Position = newUDim2(1, 6, 0, 0),
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.XY,
		TextSize = 10,
		Visible = false
	}
	objects.armor_text = (espController:create("TextLabel", armorTextStyle))
	local details = {
		FontFace = fonts.main,
		TextColor3 = esp.Distance_Color.Color,
		BorderColor3 = fromRGB(0, 0, 0),
		Text = "127st"
	}
	local Distance = esp.Distance
	Distance = Distance and objects.holder or espController.cache
	details.Parent = Distance
	details.TextStrokeTransparency = 0
	details.Name = "\0"
	details.Size = (newUDim2(1, 0, 0, 0))
	details.BackgroundTransparency = 1
	details.Position = (newUDim2(0, 0, 1, 5))
	details.BorderSizePixel = 0
	details.AutomaticSize = Enum.AutomaticSize.Y
	details.TextSize = 10
	objects.distance = (espController:create("TextLabel", details))
	local weaponTextStyle = {
		FontFace = fonts.main,
		TextColor3 = esp.Weapon_Color.Color,
		BorderColor3 = fromRGB(0, 0, 0),
		Text = "ak-47",
		Parent = espController.cache,
		TextStrokeTransparency = 0,
		Name = "\0",
		Size = newUDim2(1, 0, 0, 0),
		BackgroundTransparency = 1,
		Position = newUDim2(0, 0, 1, 19),
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.Y,
		TextSize = 10
	}
	objects.weapon = (espController:create("TextLabel", weaponTextStyle))
	local settings = {
		AnchorPoint = newVector2(0, 0),
		Parent = espController.cache,
		Name = "\0",
		Position = newUDim2(1, 1, 0, -1),
		BorderColor3 = fromRGB(0, 0, 0),
		Size = newUDim2(0, 4, 1, 2),
		BorderSizePixel = 0,
		BackgroundColor3 = fromRGB(0, 0, 0)
	}
	objects.armorbar_holder = (espController:create("Frame", settings))
	local data = {
		Parent = objects.armorbar_holder,
		Name = "\0",
		Position = newUDim2(0, 1, 0, 1),
		BorderColor3 = fromRGB(0, 0, 0),
		Size = newUDim2(1, -2, 1, -2),
		BorderSizePixel = 0,
		BackgroundColor3 = esp.Armor_Color.Color
	}
	objects.armorbar = (espController:create("Frame", data))
	local crouchTextStyle = {
		FontFace = fonts.main,
		Parent = espController.cache,
		TextColor3 = esp.Crouch_Color.Color,
		BorderColor3 = fromRGB(0, 0, 0),
		Text = "C",
		Name = "\0",
		TextStrokeTransparency = 0,
		AnchorPoint = newVector2(0, 0),
		Size = newUDim2(0, 0, 0, 0),
		BackgroundTransparency = 1,
		Position = newUDim2(1, 6, 0, 0),
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.XY,
		TextSize = 10,
		Visible = false
	}
	objects.crouch_text = (espController:create("TextLabel", crouchTextStyle))
	local properties = {
		Parent = espController.cache,
		Name = "\0",
		Position = newUDim2(0, 0, 1, 1),
		BorderColor3 = fromRGB(0, 0, 0),
		Size = newUDim2(1, 0, 0, 4),
		BorderSizePixel = 0,
		BackgroundColor3 = fromRGB(0, 0, 0)
	}
	objects.reloadbar_holder = (espController:create("Frame", properties))
	local options = {
		Parent = objects.reloadbar_holder,
		Name = "\0",
		Position = newUDim2(0, 0, 0, 1),
		BorderColor3 = fromRGB(0, 0, 0)
	}
	local update = newUDim2
	options.Size = (update(1, 0, 1, -2))
	options.BorderSizePixel = 0
	local Color = esp.Reload_Color.Color
	options.BackgroundColor3 = Color
	objects.reloadbar = (espController:create("Frame", options))
	local reloadTextStyle = {
		FontFace = fonts.main,
		Parent = espController.cache,
		TextColor3 = esp.Reload_Color.Color,
		BorderColor3 = fromRGB(0, 0, 0),
		Text = "1.0s",
		Name = "\0",
		TextStrokeTransparency = 0,
		AnchorPoint = newVector2(0, 0.5),
		Size = newUDim2(0, 0, 0, 0),
		BackgroundTransparency = 1,
		Position = newUDim2(1, 4, 1, 3),
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.XY,
		TextSize = 10
	}
	objects.reload_text = (espController:create("TextLabel", reloadTextStyle))
	espEntry._hp_target = 100
	espEntry._hp_display = 100
	espEntry._hp_max = 100
	espEntry._armor_target = 0
	espEntry._armor_display = 0

	function espEntry.health_changed(value)
		local humanoid = espEntry.info.humanoid
		espEntry._hp_target = value
		local number
		number = 0 < humanoid.MaxHealth
		number = number and humanoid.MaxHealth or 100
		espEntry._hp_max = number
		if not esp.Healthbar then
			return
		end
		if esp.Health_Text then
			objects.health_text.Parent = objects.holder
			objects.health_text.AnchorPoint = (newVector2(1, 0))
		else
			objects.health_text.Parent = espController.cache
		end
	end

	function espEntry.tool_added(tool)
		if not (tool and tool:IsA("Tool")) then
			return
		end
		objects.weapon.Text = tool.Name:gsub("[%[%]]", "")
	end

	function espEntry.refresh_offsets()
		local y = 5
		if objects.distance.Parent == objects.holder then
			y += 5
		end
		if objects.weapon.Parent == objects.holder then
			objects.weapon.Position = newUDim2(0, 0, 1, y)
		end
	end

	function espEntry.update_health_text_offset()
		if not esp.Healthbar then
			objects.health_text.Position = (newUDim2(0, 0, 0, -1))
			return
		end
		local position = -2
		if esp.Healthbar then
			position = position - 5
		end
		objects.health_text.Position = (newUDim2(0, position, 0, -1))
	end

	function espEntry.armor_changed()
		local charStats = (ReplicatedStorage:FindFirstChild("CharStats"))
		if charStats then
			charStats = (charStats:FindFirstChild(player.Name))
		end
		if not charStats then
			objects.armorbar_holder.Parent = espController.cache
			objects.armor_text.Visible = false
			espEntry.update_health_text_offset()
			return
		end
		local armorHP = (charStats:FindFirstChild("ArmorHP"))
		local bodyArmor
		if armorHP then
			bodyArmor = (armorHP:FindFirstChild("Body"))
		else
			bodyArmor = armorHP
		end
		if armorHP then
			armorHP = (armorHP:FindFirstChild("Head"))
		end
		bodyArmor = bodyArmor and bodyArmor.Value or 0
		armorHP = armorHP and armorHP.Value or 0
		if bodyArmor <= 0 and armorHP <= 0 then
			objects.armorbar_holder.Parent = espController.cache
			objects.armor_text.Visible = false
			espEntry.update_health_text_offset()
			return
		end
		if not esp.Armorbar then
			objects.armorbar_holder.Parent = espController.cache
			objects.armor_text.Visible = false
			espEntry.update_health_text_offset()
			return
		end
		objects.armorbar_holder.Parent = objects.holder
		if objects.armor_text.Parent ~= objects.holder then
			objects.armor_text.Parent = objects.holder
		end
		espEntry.update_health_text_offset()
		local result = (bodyArmor + armorHP) / 2
		local current = (math.clamp(result / 100, 0, 1))
		espEntry._armor_mult = current
		espEntry._armor_target = result
		if esp.Armor_Text then
			objects.armor_text.AnchorPoint = (newVector2(0, 0))
			objects.armor_text.Visible = true
		else
			objects.armor_text.Visible = false
		end
	end

	function espEntry.refresh_descendants()
		local character = player.Character
		if not character then
			character = (player.CharacterAdded:Wait())
		end
		local Humanoid = (character:WaitForChild("Humanoid"))
		local HumanoidRootPart = (character:WaitForChild("HumanoidRootPart"))
		espEntry.info.character = character
		espEntry.info.humanoid = Humanoid
		espEntry.info.rootpart = HumanoidRootPart
		espEntry._leaderstats = nil
		Humanoid.HealthChanged:Connect(espEntry.health_changed)
		character.ChildAdded:Connect(espEntry.tool_added)
		character.ChildRemoved:Connect(espEntry.tool_added)
		espEntry.health_changed(Humanoid.Health)
		local FindFirstChildOfClass = (character:FindFirstChildOfClass("Tool"))
		if FindFirstChildOfClass then
			espEntry.tool_added(FindFirstChildOfClass)
		end
	end

	local function refreshCharacterParts()
		espEntry.refresh_descendants()
	end

	task.spawn(refreshCharacterParts)
	player.CharacterAdded:Connect(espEntry.refresh_descendants)
end

function espController:remove_object(value)
	local espEntry = espController[value.Name]
	if not espEntry then
		return
	end
	local objects = espEntry.objects
	local items = espEntry.drawings
	if not items then
		items = {}
	end
	for _, item in ipairs(items) do
		if item.Remove then
			item:Remove()
		end
	end
	if objects and objects.holder then
		objects.holder:Destroy()
	end
	espController[value.Name] = nil
end

function espController.refresh_elements()
	for _, player in ipairs(PlayersService:GetPlayers()) do
		if player ~= PlayersService.LocalPlayer then
			local entry = espController[player.Name]
			local objects = entry and entry.objects
			if objects then
				objects.holder.Parent = esp.Enabled and espController.screengui or espController.cache
				objects.name.Parent = esp.Names and objects.holder or espController.cache

				local priority = getPriority(player)
				if priority == "Priority" or priority == "Enemy" then
					objects.name.TextColor3 = esp.Enemy_Color.Color
				elseif priority == "Friendly" then
					objects.name.TextColor3 = esp.Friendly_Color.Color
				else
					objects.name.TextColor3 = esp.Name_Color.Color
				end

				objects.name.Text = formatPlayerName(player)
				objects.distance.TextColor3 = esp.Distance_Color.Color
				objects.box_color.Color = esp.Box_Color.Color

				local cornerBox = esp.Box_Type == "Corner"
				if esp.Boxes then
					objects.corners.Parent = cornerBox and objects.holder or espController.cache
					objects.box_handler.Parent = cornerBox and espController.cache or objects.holder
					objects.box_outline.Parent = cornerBox and espController.cache or objects.holder
				else
					objects.corners.Parent = espController.cache
					objects.box_handler.Parent = espController.cache
					objects.box_outline.Parent = espController.cache
				end

				local boxGradient = ColorSequence.new({
					ColorSequenceKeypoint.new(0, esp.Box_Color.Color),
					ColorSequenceKeypoint.new(1, esp.Box_Gradient_Color.Color)
				})
				local fillGradient = ensureGradient(objects.box_color, "BoxGradient")
				fillGradient.Enabled = esp.Box_Gradient
				fillGradient.Rotation = 90
				fillGradient.Color = boxGradient
				for _, corner in ipairs(objects.corners:GetChildren()) do
					corner.Frame.BackgroundColor3 = esp.Box_Color.Color
					local cornerGradient = ensureGradient(corner.Frame, "BoxGradient")
					cornerGradient.Enabled = esp.Box_Gradient
					cornerGradient.Rotation = 90
					cornerGradient.Color = boxGradient
				end

				objects.healthbar_holder.Parent = esp.Healthbar and objects.holder or espController.cache
				if not esp.Healthbar then
					objects.health_text.Parent = esp.Health_Text and objects.holder or espController.cache
					objects.health_text.AnchorPoint = Vector2.new(1, 0)
					objects.health_text.Position = UDim2.new(0, -2, 0, -1)
				end
				if entry.health_changed and entry.info.humanoid then
					entry.health_changed(entry.info.humanoid.Health)
				end
				objects.armorbar_holder.Position = UDim2.new(1, 2, 0, -1)
				if entry.armor_changed then
					entry.armor_changed()
				elseif entry.update_health_text_offset then
					entry.update_health_text_offset()
				end

				objects.crouch_text.TextColor3 = esp.Crouch_Color.Color
				if not esp.Crouching then
					objects.crouch_text.Parent = espController.cache
				end
				objects.weapon.TextColor3 = esp.Weapon_Color.Color
				objects.weapon.Position = esp.Distance and UDim2.new(0, 0, 1, 19) or UDim2.new(0, 0, 1, 5)
				objects.distance.Parent = esp.Distance and objects.holder or espController.cache
			end
		end
	end
end

local reloadTimes = {
	Beretta = 2.25,
	["G-17"] = 2.25,
	["TEC-9"] = 3,
	M1911 = 2.5,
	["FNP-45"] = 2.25,
	Deagle = 3,
	Magnum = 3,
	["G-18"] = 2.25,
	Hawkeye = 3,
	["FM 1911"] = 2.5,
	Uzi = 3,
	["MAC-10"] = 3,
	MP7 = 3,
	["UMP 45"] = 3.25,
	["Tommy Gun"] = 4,
	MP5 = 3.25,
	["Sawn-Off"] = 2.5,
	["Super-Shorty"] = 1,
	["Ithaca-37"] = 1.25,
	["AKS-74U"] = 3.5,
	M4A1 = 3,
	["SCAR-H"] = 3.5,
	AKM = 3.85,
	SKS = 4,
	["FN-FAL"] = 3.5,
	M60 = 8,
	Scout = 4.5,
	Mare = 0.6,
	BFG = 4.5,
	["Firework Launcher"] = 4,
	M320 = 3.5,
	RPG = 6,
	["Ray Gun"] = 3,
	["Ray Gun V2"] = 3,
	Musket = 7
}
local settingsList = {
	"ff_text",
	"downed_text",
	"crouch_text",
	"level_text",
	"combat_zone_text"
}
local espPlayersCache = {}
local playersDirty = true
local lastEspRender = 0

PlayersService.PlayerAdded:Connect(function()
	playersDirty = true
end)

PlayersService.PlayerRemoving:Connect(function()
	playersDirty = true
end)

local function updatePlayerEsp(value)
	if not esp.Enabled then
		return
	end
	local fadeSpeed = 4 * value
	for _, player in ipairs(espPlayersCache) do
		local current, secondaryColor, Lerp, found, health, healthColor, output
		local data = espController[player.Name]
		if data then
			local objects = data.objects
			if objects and objects.holder then
				if not (data._hp_display == nil or data._hp_target == nil) then
					if data._hp_display ~= data._hp_target then
						data._hp_display = data._hp_display + (data._hp_target - data._hp_display) * math.min(fadeSpeed, 1)
						if math.abs(data._hp_display - data._hp_target) < 0.05 then
							data._hp_display = data._hp_target
						end
					end
					local _hp_max = data._hp_max
					if not _hp_max then
						_hp_max = 100
					end
					output = 0 < _hp_max
					output = output and data._hp_display / _hp_max or 0
					local size = (math.clamp(output, 0, 1))
					local Healthbar_Mode = esp.Healthbar_Mode
					local healthHighColor = esp.Health_High.Color
					local healthLowColor = esp.Health_Low.Color
					if Healthbar_Mode == "Static" then
						healthColor = healthHighColor
					elseif Healthbar_Mode == "Dynamic" then
						healthColor = (healthLowColor:Lerp(healthHighColor, size))
					else
						healthColor = (fromRGB(255, 255, 255))
					end
					if esp.Healthbar then
						local healthbar = objects.healthbar
						local primaryColor = (UDim2.new(1, -2, size, -2))
						local position = (UDim2.new(0, 1, 1 - size, 1))
						if healthbar.Size ~= primaryColor then
							healthbar.Size = primaryColor
						end
						if healthbar.Position ~= position then
							healthbar.Position = position
						end
						if healthbar.BackgroundColor3 ~= healthColor then
							healthbar.BackgroundColor3 = healthColor
						end
						local color = (ensureGradient(healthbar, "HealthGradient"))
						if Healthbar_Mode == "Gradient" then
							if not color.Enabled then
								color.Enabled = true
							end
							if color.Rotation ~= 270 then
								color.Rotation = 270
							end
							local makeColorSequence = newColorSequence
							local baseColor = (table.create(2))
							newColorKeypoint(0, healthLowColor)
							newColorKeypoint(size, healthHighColor:Lerp(healthLowColor, 1 - size))
							local update = newColorKeypoint
							color.Color = (makeColorSequence(baseColor))
							local Parent = color.Parent
							update(1, healthHighColor)
							if Parent ~= healthbar then
								color.Parent = healthbar
							end
						else
							if color.Enabled then
								color.Enabled = false
							end
							if color.Parent ~= nil then
								color.Parent = nil
							end
						end
					end
					if Healthbar_Mode == "Static" then
						health = esp.Health_Text_Color.Color
					else
						health = (healthLowColor:Lerp(healthHighColor, size))
					end
					local healthText = objects.health_text
					found = 9999 < math.floor(data._hp_display)
					found = found and "inf" or tostring(math.floor(data._hp_display))
					if healthText.Text ~= found then
						healthText.Text = found
					end
					if healthText.TextColor3 ~= health then
						healthText.TextColor3 = health
					end
					if esp.Healthbar then
						local healthTextPosition = (UDim2.new(0, -7, 1 - size, -1))
						if healthText.Position ~= healthTextPosition then
							healthText.Position = healthTextPosition
						end
					else
						local healthTextPosition = (UDim2.new(0, 0, 0, -1))
						if healthText.Position ~= healthTextPosition then
							healthText.Position = healthTextPosition
						end
					end
				end
				if not (data._armor_display == nil or data._armor_target == nil) then
					if data._armor_display ~= data._armor_target then
						data._armor_display = data._armor_display + (data._armor_target - data._armor_display) * math.min(fadeSpeed, 1)
						if math.abs(data._armor_display - data._armor_target) < 0.05 then
							data._armor_display = data._armor_target
						end
					end
					local _armor_display = data._armor_display
					local armorRatio = (math.clamp(_armor_display / 100, 0, 1))
					local armorMode = esp.Armorbar_Mode
					local armorHighColor = esp.Armor_High.Color
					local armorLowColor = esp.Armor_Low.Color
					if armorMode == "Static" then
						Lerp = armorHighColor
					elseif armorMode == "Dynamic" then
						Lerp = (armorLowColor:Lerp(armorHighColor, armorRatio))
					else
						Lerp = (fromRGB(255, 255, 255))
					end
					if armorMode == "Static" then
						secondaryColor = esp.Armor_Text_Color.Color
					else
						secondaryColor = (armorLowColor:Lerp(armorHighColor, armorRatio))
					end
					local armorbar = objects.armorbar
					if esp.Armorbar and objects.armorbar_holder.Parent == objects.holder then
						local primaryColor = (UDim2.new(1, -2, armorRatio, -2))
						local armorBarPosition = (UDim2.new(0, 1, 1 - armorRatio, 1))
						if armorbar.Size ~= primaryColor then
							armorbar.Size = primaryColor
						end
						if armorbar.Position ~= armorBarPosition then
							armorbar.Position = armorBarPosition
						end
						if armorbar.BackgroundColor3 ~= Lerp then
							armorbar.BackgroundColor3 = Lerp
						end
						local baseColor = (ensureGradient(armorbar, "ArmorGradient"))
						if armorMode == "Gradient" then
							if not baseColor.Enabled then
								baseColor.Enabled = true
							end
							if baseColor.Rotation ~= 270 then
								baseColor.Rotation = 270
							end
							local refresh = newColorSequence
							local color = (table.create(2))
							newColorKeypoint(0, armorLowColor)
							newColorKeypoint(armorRatio, armorHighColor:Lerp(armorLowColor, 1 - armorRatio))
							local update = newColorKeypoint
							baseColor.Color = (refresh(color))
							local gradientParent = baseColor.Parent
							update(1, armorHighColor)
							if gradientParent ~= armorbar then
								baseColor.Parent = armorbar
							end
						else
							if baseColor.Enabled then
								baseColor.Enabled = false
							end
							if baseColor.Parent ~= nil then
								baseColor.Parent = nil
							end
						end
					end
					local armor_text = objects.armor_text
					current = 9999 < math.floor(_armor_display)
					current = current and "inf" or tostring(math.floor(_armor_display))
					if armor_text.Text ~= current then
						armor_text.Text = current
					end
					if armor_text.TextColor3 ~= secondaryColor then
						armor_text.TextColor3 = secondaryColor
					end
					if esp.Armorbar and objects.armorbar_holder.Parent == objects.holder then
						local armorTextPosition = (UDim2.new(1, 5, 1 - armorRatio, 0))
						if armor_text.Position ~= armorTextPosition then
							armor_text.Position = armorTextPosition
						end
					else
						local armorTextPosition = (UDim2.new(1, 5, 0, 0))
						if armor_text.Position ~= armorTextPosition then
							armor_text.Position = armorTextPosition
						end
					end
				end
			end
		end
	end
end

espController.render_connection = (RenderService.RenderStepped:Connect(updatePlayerEsp))
local defaultEspRefresh = 0.011764705882352941
local reloadStopWindow = 0.6
local labelGap = 2

local function renderEsp(...)
	if not esp.Enabled then
		return
	end
	local result = (tick())
	if esp.Limit_ESP_FPS then
		local ESP_FPS_Value = esp.ESP_FPS_Value
		if not ESP_FPS_Value then
			ESP_FPS_Value = 80
		end
		if ESP_FPS_Value < 144 and result - lastEspRender < 1 / ESP_FPS_Value then
			return
		end
	end
	lastEspRender = result
	if playersDirty then
		espPlayersCache = (PlayersService:GetPlayers())
		playersDirty = false
	end
	local CharStats = (ReplicatedStorage:FindFirstChild("CharStats"))
	local Characters = (workspace:FindFirstChild("Characters"))
	for _, player in ipairs(espPlayersCache) do
		local healthRatio, isReloading, distanceOffset, currentTool, crouchValue, downedValue
		local espEntry = espController[player.Name]
		if espEntry then
			local ESP_Refresh_Rate = esp.ESP_Refresh_Rate
			ESP_Refresh_Rate = ESP_Refresh_Rate and 1 / esp.ESP_Refresh_Rate or defaultEspRefresh
			local _last_refresh = espEntry._last_refresh
			if not _last_refresh then
				_last_refresh = 0
			end
			if not (result - _last_refresh < ESP_Refresh_Rate) then
				espEntry._last_refresh = result
				local character = espEntry.info.character
				local humanoid = espEntry.info.humanoid
				if character and humanoid then
					local ui = espEntry.objects
					if ui then
						local holder = ui.holder
						local RootPart = humanoid.RootPart
						if RootPart then
							local found, flag, settings, details
							details, settings, flag, found = espController:box_solve(RootPart)
							if not flag then
								flag = false
							end
							local number = 0
							local hideImmediately = false
							if humanoid.Health <= 0 then
								if esp.Smooth_Fade_Dead then
									number = 1
								else
									hideImmediately = true
								end
							elseif esp.Max_Distance and esp.Max_Distance < found then
								if esp.Smooth_Fade_OOR then
									number = 1
								else
									hideImmediately = true
								end
							end
							if hideImmediately then
								flag = false
								espEntry._fadeAmount = 1
								if holder.Visible then
									holder.Visible = false
								end
							else
								local _fadeAmount = espEntry._fadeAmount
								if not _fadeAmount then
									_fadeAmount = 0
								end
								espEntry._fadeAmount = _fadeAmount
								local _last_tick = espEntry._last_tick
								if not _last_tick then
									_last_tick = result
								end
								local current = (math.clamp(result - _last_tick, 0, 0.1))
								espEntry._last_tick = result
								espEntry._fadeAmount = (math.clamp(
									espEntry._fadeAmount + (number - espEntry._fadeAmount) * current * 8,
									0,
									1
								))
								if math.abs(espEntry._fadeAmount - number) < 0.01 then
									espEntry._fadeAmount = number
								end
								if 0.99 <= espEntry._fadeAmount then
									if holder.Visible then
										holder.Visible = false
									end
									flag = false
								elseif holder.Visible ~= flag then
									holder.Visible = flag
								end
							end
							if espEntry._lastAppliedFade ~= espEntry._fadeAmount then
								espEntry._lastAppliedFade = espEntry._fadeAmount
								for result, item in pairs(espEntry.objects) do
									if item:IsA("TextLabel") then
										item.TextTransparency = espEntry._fadeAmount
										item.TextStrokeTransparency = espEntry._fadeAmount
									elseif item:IsA("UIStroke") then
										item.Transparency = espEntry._fadeAmount
									elseif item:IsA("Frame") then
										if result == "healthbar" or result == "healthbar_holder" or
											(result == "armorbar" or result == "armorbar_holder") or
											(result == "reloadbar" or result == "reloadbar_holder") then
											item.BackgroundTransparency = espEntry._fadeAmount
										elseif result == "corners" then
											for _, child in ipairs(item:GetChildren()) do
												child.BackgroundTransparency = espEntry._fadeAmount
											end
										end
									end
								end
							end
							local Skeleton = esp.Skeleton
							local Skeleton_Outline = esp.Skeleton_Outline
							if espEntry.skeleton then
								if Skeleton then
									Skeleton = flag
								end
								Skeleton = Skeleton and espController:get_boxy_skeleton(character) or {}
								for skeletonIndex, item in ipairs(espEntry.skeleton) do
									local point = Skeleton[skeletonIndex]
									if point then
										local firstOnScreen, firstPoint
										firstPoint, firstOnScreen = espController:get_screen_pos(point[1])
										local secondOnScreen, secondPoint
										secondPoint, secondOnScreen = espController:get_screen_pos(point[2])
										if firstOnScreen or secondOnScreen then
											item.in_line.Visible = true
											item.in_line.From = (Vector2.new(firstPoint.X, firstPoint.Y))
											item.in_line.To = (Vector2.new(secondPoint.X, secondPoint.Y))
											item.in_line.Color = esp.Skeleton_Color.Color
											local in_line = item.in_line
											local fadeAmount = espEntry._fadeAmount
											if not fadeAmount then
												fadeAmount = 0
											end
											in_line.Transparency = 1 - fadeAmount
											if Skeleton_Outline then
												item.out.Visible = true
												item.out.From = (Vector2.new(firstPoint.X, firstPoint.Y))
												item.out.To = (Vector2.new(secondPoint.X, secondPoint.Y))
												item.out.Color = (Color3.new(0, 0, 0))
												local out = item.out
												local fadeAmount = espEntry._fadeAmount
												if not fadeAmount then
													fadeAmount = 0
												end
												out.Transparency = 1 - fadeAmount
											else
												item.out.Visible = false
											end
										else
											item.in_line.Visible = false
											item.out.Visible = false
										end
									else
										item.in_line.Visible = false
										item.out.Visible = false
									end
								end
							end
							local Headdot = esp.Headdot
							if espEntry.headdot and espEntry.headdot_out then
								if Headdot and flag then
									local head = (character:FindFirstChild("Head"))
									if head then
										local headOnScreen, headPosition
										headPosition, headOnScreen = espController:get_screen_pos(head.Position)
										if headOnScreen then
											local headDistance = (EspCamera.CFrame.Position - head.Position).Magnitude
											local Headdot_Size = esp.Headdot_Size
											if not Headdot_Size then
												Headdot_Size = 1
											end
											local color = 800 / headDistance * Headdot_Size
											espEntry.headdot.Visible = true
											espEntry.headdot.Position = (Vector2.new(headPosition.X, headPosition.Y))
											espEntry.headdot.Radius = color
											local headdot = espEntry.headdot
											local Headdot_Color = esp.Headdot_Color
											Headdot_Color = Headdot_Color and
												esp.Headdot_Color.Color or Color3.new(1, 1, 1)
											headdot.Color = Headdot_Color
											local headDot = espEntry.headdot
											local fadeAmount = espEntry._fadeAmount
											if not fadeAmount then
												fadeAmount = 0
											end
											headDot.Transparency = 1 - fadeAmount
											if esp.Headdot_Outline then
												espEntry.headdot_out.Visible = true
												espEntry.headdot_out.Position = (Vector2.new(headPosition.X, headPosition.Y))
												espEntry.headdot_out.Radius = color
												espEntry.headdot_out.Color = (Color3.new(0, 0, 0))
												local headdot_out = espEntry.headdot_out
												local fadeAmount = espEntry._fadeAmount
												if not fadeAmount then
													fadeAmount = 0
												end
												headdot_out.Transparency = 1 - fadeAmount
											else
												espEntry.headdot_out.Visible = false
											end
										else
											espEntry.headdot.Visible = false
											espEntry.headdot_out.Visible = false
										end
									else
										espEntry.headdot.Visible = false
										espEntry.headdot_out.Visible = false
									end
								else
									espEntry.headdot.Visible = false
									espEntry.headdot_out.Visible = false
								end
							end
							if flag then
								local baseColor = (getPriority(character))
								local nameColor = nil
								if baseColor == "Enemy" then
									nameColor = esp.Enemy_Color.Color
								elseif baseColor == "Friendly" then
									nameColor = esp.Friendly_Color.Color
								end
								local nameLabel = ui.name
								if not nameColor then
									nameColor = esp.Name_Color.Color
								end
								nameLabel.TextColor3 = nameColor
								ui.box_color.Color = esp.Box_Color.Color
								ui.distance.TextColor3 = esp.Distance_Color.Color
								local ForceField = esp.ForceField
								if ForceField then
									ForceField = not (character:FindFirstChildOfClass("ForceField") == nil)
								end
								if ui.ff_text.Visible ~= ForceField then
									ui.ff_text.Visible = ForceField
								end
								if ForceField then
									ui.ff_text.TextColor3 = esp.ForceField_Color.Color
								end
								if CharStats then
									downedValue = (CharStats:FindFirstChild(character.Name))
								else
									downedValue = CharStats
								end
								if downedValue then
									downedValue = (downedValue:FindFirstChild("Downed"))
								end
								local Downed = esp.Downed
								if Downed then
									Downed = not (downedValue == nil)
								end
								if Downed then
									Downed = downedValue.Value == true
								end
								if ui.downed_text.Visible ~= Downed then
									ui.downed_text.Visible = Downed
								end
								if Downed then
									ui.downed_text.TextColor3 = esp.Downed_Color.Color
								end
								local combat_zone_text = ui.combat_zone_text
								local CombatZone = esp.CombatZone
								if CombatZone then
									CombatZone = not (getgenv().CurrentZones == nil)
								end
								if CombatZone then
									CombatZone = not (next(getgenv().CurrentZones) == nil)
								end
								local Visible = combat_zone_text.Visible
								local combatZoneEnabled = esp.CombatZone
								if combatZoneEnabled then
									combatZoneEnabled = CombatZone
								end
								if Visible ~= combatZoneEnabled then
									local combatZoneEnabled = esp.CombatZone
									if combatZoneEnabled then
										combatZoneEnabled = CombatZone
									end
									combat_zone_text.Visible = combatZoneEnabled
								end
								if esp.CombatZone and CombatZone then
									combat_zone_text.TextColor3 = esp.CombatZone_Color.Color
								end
								if not espEntry._leaderstats then
									espEntry._leaderstats = (character:FindFirstChild("leaderstats"))
								end
								local level = espEntry._leaderstats
								if level then
									level = (espEntry._leaderstats:FindFirstChild("Level"))
								end
								ui.playersDirty.TextColor3 = esp.Level_Color.Color
								local Level = esp.Level
								if Level then
									Level = not (level == nil)
								end
								if ui.playersDirty.Visible ~= Level then
									ui.playersDirty.Visible = Level
								end
								if Level then
									local text = "L" .. tostring(level.Value)
									if ui.playersDirty.Text ~= text then
										ui.playersDirty.Text = text
									end
								end
								if espEntry.armor_changed then
									espEntry.armor_changed()
								end
								if CharStats then
									crouchValue = (CharStats:FindFirstChild(character.Name))
								else
									crouchValue = CharStats
								end
								if crouchValue then
									crouchValue = (crouchValue:FindFirstChild("Crouching"))
								end
								local Crouching = esp.Crouching
								if Crouching then
									Crouching = not (crouchValue == nil)
								end
								if Crouching then
									Crouching = crouchValue.Value == true
								end
								local crouch_text = ui.crouch_text
								if Crouching then
									if crouch_text.Parent ~= holder then
										crouch_text.Parent = holder
									end
									if not crouch_text.Visible then
										crouch_text.Visible = true
									end
								else
									if crouch_text.Parent ~= espController.cache then
										crouch_text.Parent = espController.cache
									end
									if crouch_text.Visible then
										crouch_text.Visible = false
									end
								end
								if Characters then
									currentTool = (Characters:FindFirstChild(character.Name))
								else
									currentTool = Characters
								end
								if currentTool then
									currentTool = (currentTool:FindFirstChildOfClass("Tool"))
								end
								local Weapon = esp.Weapon
								if Weapon then
									Weapon = not (currentTool == nil)
								end
								local weaponLabel = ui.weapon
								if Weapon then
									if weaponLabel.Parent ~= holder then
										weaponLabel.Parent = holder
									end
									local weaponText = "[" .. currentTool.Name:lower() .. "]"
									if weaponLabel.Text ~= weaponText then
										weaponLabel.Text = weaponText
									end
								elseif weaponLabel.Parent ~= espController.cache then
									weaponLabel.Parent = espController.cache
								end
								local distanceLabel = ui.distance
								distanceOffset = distanceLabel.Parent == holder
								if distanceOffset then
									distanceOffset = 0 < distanceLabel.TextBounds.Y
								end
								distanceOffset = distanceOffset and distanceLabel.TextBounds.Y + 2 or 0
								local weaponPos = (newUDim2(0, 0, 1, 5 + distanceOffset))
								if weaponLabel.Position ~= weaponPos then
									weaponLabel.Position = weaponPos
								end
								local reloading = nil
								if currentTool then
									reloading = (currentTool:FindFirstChild("Reloading"))
									if not reloading then
										reloading = (currentTool:FindFirstChild("Values"))
										if reloading then
											reloading = (reloading:FindFirstChild("Reloading"))
										end
									end
								end
								isReloading = not (reloading == nil)
								if isReloading then
									isReloading = reloading.Value == true
								end
								local keepReloadUi = false
								if esp.Reloadbar and isReloading then
									local timestamp = (tick())
									if not espEntry.reload_active then
										espEntry.reload_active = true
										espEntry.reload_start = timestamp
										espEntry.reload_tool_name = currentTool.Name
									end
									local result = timestamp - espEntry.reload_start
									local reload_known = reloadTimes[espEntry.reload_tool_name]
									if not reload_known then
										reload_known = espEntry.reload_known
										if reload_known then
											reload_known = espEntry.reload_known[espEntry.reload_tool_name]
										end
									end
									local reloadbar_holder = ui.reloadbar_holder
									local reload_text = ui.reload_text
									if reloadbar_holder.Parent ~= holder then
										reloadbar_holder.Parent = holder
									end
									if reload_text.Parent ~= holder then
										reload_text.Parent = holder
									end
									local reloadColor = esp.Reload_Color.Color
									ui.reloadbar.BackgroundColor3 = reloadColor
									reload_text.TextColor3 = reloadColor
									if reload_known and 0.3 <= reload_known then
										local color = (math.clamp(reload_known - result, 0, reload_known))
										ui.reloadbar.Size = (UDim2.new(color / reload_known, 0, 1, -2))
										local size = (string.format("%.1fs", color))
										if reload_text.Text ~= size then
											reload_text.Text = size
										end
									else
										ui.reloadbar.Size = (UDim2.new(1, 0, 1, -2))
										local reloadTextValue = (string.format("%.1fs", result))
										if reload_text.Text ~= reloadTextValue then
											reload_text.Text = reloadTextValue
										end
									end
								else
									if espEntry.reload_active then
										local timestamp = tick() - espEntry.reload_start
										local knownReloadTime = reloadTimes[espEntry.reload_tool_name]
										if not knownReloadTime then
											knownReloadTime = espEntry.reload_known
											if knownReloadTime then
												knownReloadTime = espEntry.reload_known[espEntry.reload_tool_name]
											end
										end
										if knownReloadTime and timestamp < knownReloadTime - 0.15 then
											espEntry.reload_interrupted = true
											espEntry.reload_interrupted_at = (tick())
										elseif 0.3 <= timestamp and not reloadTimes[espEntry.reload_tool_name] then
											local result = espEntry.reload_known
											if not result then
												result = {}
											end
											espEntry.reload_known = result
											espEntry.reload_known[espEntry.reload_tool_name] = timestamp
										end
										espEntry.reload_active = false
									end
									local reloadBarHolder = ui.reloadbar_holder
									local reloadText = ui.reload_text
									if espEntry.reload_interrupted then
										local timestamp = (tick())
										local reload_interrupted_at = espEntry.reload_interrupted_at
										if not reload_interrupted_at then
											reload_interrupted_at = 0
										end
										if timestamp - reload_interrupted_at < reloadStopWindow then
											if reloadBarHolder.Parent ~= holder then
												reloadBarHolder.Parent = holder
											end
											if reloadText.Parent ~= holder then
												reloadText.Parent = holder
											end
											local color = (Color3.fromRGB(220, 50, 50))
											ui.reloadbar.BackgroundColor3 = color
											reloadText.TextColor3 = color
											ui.reloadbar.Size = (UDim2.new(0, 0, 1, -2))
											if reloadText.Text == "stopped" then
												keepReloadUi = true
											else
												reloadText.Text = "stopped"
												keepReloadUi = true
											end
										end
									end
									if not keepReloadUi then
										if espEntry.reload_interrupted then
											espEntry.reload_interrupted = false
										end
										if reloadBarHolder.Parent ~= espController.cache then
											reloadBarHolder.Parent = espController.cache
										end
										if reloadText.Parent ~= espController.cache then
											reloadText.Parent = espController.cache
										end
									end
								end
								local rightOffset = 0
								local armorText = ui.armor_text
								local _armor_mult = espEntry._armor_mult
								if not _armor_mult then
									_armor_mult = 0
								end
								if armorText and armorText.Visible and
									(armorText.Parent == holder and 0.8 < _armor_mult) then
									rightOffset = armorText.TextBounds.Y + labelGap
								end
								local current = settingsList
								for labelIndex = 1, #current do
									local label = ui[settingsList[labelIndex]]
									if label.Visible then
										local labelPos = (newUDim2(1, 6, 0, rightOffset))
										if label.Position ~= labelPos then
											label.Position = labelPos
										end
										rightOffset = rightOffset + label.TextBounds.Y + labelGap
									end
								end
								local holderPos = (fromOffset(settings.X, settings.Y))
								local entries = (fromOffset(details.X, details.Y))
								if holder.Position ~= holderPos then
									holder.Position = holderPos
								end
								if holder.Size ~= entries then
									holder.Size = entries
								end
								if esp.ESPScaleText then
									local items = (math.floor(math.clamp(10 - found / 200 * 3, 7, 10)))
									local list = (table.create(11))
									list[1] = "name"
									list[2] = "distance"
									list[3] = "weapon"
									list[4] = "health_text"
									list[5] = "armor_text"
									list[6] = "ff_text"
									list[7] = "downed_text"
									list[8] = "crouch_text"
									list[9] = "level_text"
									list[10] = "combat_zone_text"
									list[11] = "reload_text"
									for _, item in ipairs(list) do
										local crouchValue = ui[item]
										if crouchValue and crouchValue.TextSize ~= items then
											crouchValue.TextSize = items
										end
									end
								end
								if esp.Health_Text and esp.Healthbar and
									ui.health_text.Parent == holder then
									local result = details.Y
									local healthFraction = espEntry.info.humanoid
									if healthFraction then
										healthRatio = 0 < healthFraction.MaxHealth
										healthRatio = healthRatio and
											healthFraction.Health / healthFraction.MaxHealth or 0
										healthFraction = (math.clamp(healthRatio, 0, 1))
									end
									if not healthFraction then
										healthFraction = 1
									end
									local healthTextY = (math.max(0, (1 - healthFraction) * result))
									ui.health_text.Position = (newUDim2(0, -7, 0, healthTextY))
								end
								if esp.Armor_Text and ui.armor_text.Visible and
									ui.armor_text.Parent == holder then
									local result = details.Y
									local armorFraction = espEntry._armor_mult
									if not armorFraction then
										armorFraction = 1
									end
									if 0.8 < armorFraction then
										ui.armor_text.AnchorPoint = (newVector2(0, 0))
										ui.armor_text.Position = (newUDim2(1, 6, 0, 0))
									else
										local armorTextY = (math.max(0, (1 - armorFraction) * result))
										ui.armor_text.AnchorPoint = (newVector2(0, 0))
										ui.armor_text.Position = (newUDim2(1, 6, 0, armorTextY))
									end
								end
								local distanceLabel = ui.distance
								local result = tostring(math.round(found)) .. "st"
								if distanceLabel.Text ~= result then
									distanceLabel.Text = result
								end
							end
						elseif holder.Visible then
							holder.Visible = false
						end
					end
				end
			end
		end
	end
end

espController.connection = (RenderService.Stepped:Connect(renderEsp))
function espController.unload()
	for _, result in ipairs(PlayersService:GetPlayers()) do
		espController:remove_object(result)
	end
	espController.connection:Disconnect()
	espController.player_added:Disconnect()
	espController.player_removed:Disconnect()
	espController.cache:Destroy()
	espController.screengui:Destroy()
	espController = nil
end

if esp.Enabled then
	for _, player in PlayersService:GetPlayers() do
		if player ~= PlayersService.LocalPlayer then
			espController:create_object(player)
		end
	end
end

local function onEspPlayerAdded(...)
	local result = ...
	if esp.Enabled then
		espController:create_object(result)
		espController.refresh_elements()
	end
end

espController.player_added = (PlayersService.PlayerAdded:Connect(onEspPlayerAdded))

local function onEspPlayerRemoved(player)
	espController:remove_object(player)
end

espController.player_removed = (PlayersService.PlayerRemoving:Connect(onEspPlayerRemoved))
if esp.Enabled then
	espController.refresh_elements()
end
local safeEsp = {
	SafeEnabled = false,
	RegEnabled = false,
	ShowBox = true,
	ShowName = true,
	ShowDist = true,
	ShowBroken = true,
	NormalColor = { Color = fromRGB(255, 255, 255) },
	BrokenColor = { Color = fromRGB(255, 0, 0) },
	NameColor = { Color = fromRGB(255, 255, 255) },
	DistColor = { Color = fromRGB(255, 255, 255) },
	MaxDist = 500
}
local espPlayers = PlayersService
local espRunService = RenderService
local cloneRef = clonerefSafe

local function setupFeatures(...)
	local rageSection = rageTab:Section({ Name = "Combat", Side = "Left" })
	local tracerSection = rageTab:Section({ Name = "Bullet Tracers", Side = "Right" })
	local aimbotSection = legitTab:Section({ Name = "Aimbot", Side = "Right" })
	local aimbot = {
		Enabled = false,
		Active = false,
		SelectedMethod = "Mouse",
		TargetParts = { "Head" },
		DownedCheck = false,
		DeadCheck = true,
		FFCheck = true,
		SwitchDelay = 1.25,
		MaxDistance = 500,
		HitChance = 45,
		FOVColor = Color3.fromRGB(255, 0, 0),
		Methods = {
			Mouse = {
				SmoothX = 5, SmoothY = 5, FOV = 40, FOVVis = false,
				PredictX = 0, PredictY = 0, AutoPred = false,
				VisCheck = true, Sort = "distance", Sticky = false, Easing = "linear"
			},
			Camera = {
				SmoothX = 50, SmoothY = 50, FOV = 40, FOVVis = false,
				PredictX = 0, PredictY = 0, AutoPred = false,
				VisCheck = true, Sort = "distance", Sticky = false, Easing = "linear"
			}
		}
	}

	local function loadAimbotMethod(value)
		local result = aimbot.Methods[value]
		local ConfigFlags = ui.ConfigFlags

		local function syncAimbotControls()
			if ConfigFlags.aim_sx then
				ConfigFlags.aim_sx(result.SmoothX)
			end
			if ConfigFlags.aim_sy then
				ConfigFlags.aim_sy(result.SmoothY)
			end
			if ConfigFlags.aim_fov then
				ConfigFlags.aim_fov(result.FOV)
			end
			if ConfigFlags.aim_fvis then
				ConfigFlags.aim_fvis(result.FOVVis)
			end
			if ConfigFlags.aim_predx then
				ConfigFlags.aim_predx(result.PredictX)
			end
			if ConfigFlags.aim_predy then
				ConfigFlags.aim_predy(result.PredictY)
			end
			if ConfigFlags.aim_apred then
				ConfigFlags.aim_apred(result.AutoPred)
			end
			if ConfigFlags.aim_vis then
				ConfigFlags.aim_vis(result.VisCheck)
			end
			if ConfigFlags.aim_sort then
				ConfigFlags.aim_sort(result.Sort)
			end
			if ConfigFlags.aim_sticky then
				ConfigFlags.aim_sticky(result.Sticky)
			end
			if ConfigFlags.aim_ease then
				ConfigFlags.aim_ease(result.Easing)
			end
		end

		pcall(syncAimbotControls)
	end

	local function getPing()
		return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() / 1000
	end

	local trajectoryModule

	local function findTrajectoryModule()
		task.wait(3)
		if not getgc then
			return
		end
		for _, candidate in pairs(getgc(true)) do
			if type(candidate) == "table" and type(rawget(candidate, "trajectory")) == "function" and
				type(rawget(candidate, "spring")) == "function" then
				trajectoryModule = candidate
				return
			end
		end
	end

	task.spawn(findTrajectoryModule)

	local function getGunConfig()
		local character = LocalPlayer.Character
		local tool = character and character:FindFirstChildOfClass("Tool")
		if not tool then
			return nil
		end
		local configModule = tool:FindFirstChild("Config") or tool:FindFirstChild("BulletConfig")
		if not configModule then
			return nil
		end
		local success, config = pcall(require, configModule)
		return success and type(config) == "table" and config or nil
	end

	local function getBulletSpeed()
		local config = getGunConfig()
		local velocity = config and config.BulletSettings and config.BulletSettings.Velocity
		return velocity and velocity * 1.5 or 400
	end

	local function getBulletGravity()
		local config = getGunConfig()
		local acceleration = config and config.BulletSettings and config.BulletSettings.Acceleration
		if typeof(acceleration) == "Vector3" then
			return acceleration.Y
		end
		return -workspace.Gravity * 0.5
	end

	local function predictBulletPosition(part)
		local origin = CurrentCamera.CFrame.Position
		local targetPosition = part.Position
		local targetVelocity = part.Velocity
		local ping = getPing()
		local bulletSpeed = getBulletSpeed()
		local gravity = getBulletGravity()
		local predictedPosition = targetPosition + targetVelocity * ping
	
		if trajectoryModule and type(trajectoryModule.trajectory) == "function" then
			local success, direction, travelTime = pcall(
				trajectoryModule.trajectory,
				origin.X,
				origin.Y,
				origin.Z,
				predictedPosition.X,
				predictedPosition.Y,
				predictedPosition.Z,
				targetVelocity.X,
				targetVelocity.Y,
				targetVelocity.Z,
				bulletSpeed
			)
			if success and typeof(direction) == "Vector3" and travelTime == travelTime then
				return origin + direction.Unit * 1000 + Vector3.new(0, 0.5 * math.abs(gravity) * travelTime * travelTime, 0)
			end
		end
	
		local travelTime = (predictedPosition - origin).Magnitude / bulletSpeed
		for _ = 1, 4 do
			predictedPosition = targetPosition + targetVelocity * travelTime
			travelTime = (predictedPosition - origin).Magnitude / bulletSpeed
		end
		return predictedPosition + Vector3.new(0, 0.5 * math.abs(gravity) * travelTime * travelTime, 0)
	end

	local function getAimTargets(method, fovRadius)
		local targets = {}
		local mousePosition = UserInputService:GetMouseLocation()
		local localCharacter = LocalPlayer.Character
		local localRoot = localCharacter and localCharacter:FindFirstChild("HumanoidRootPart")
		if not localRoot then
			return nil, nil
		end
	
		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= LocalPlayer and player.Character then
				local character = player.Character
				local humanoid = character:FindFirstChildOfClass("Humanoid")
				if humanoid and humanoid.Health > 0 and not (aimbot.FFCheck and character:FindFirstChildOfClass("ForceField")) then
					local downed = false
					if aimbot.DownedCheck then
						local charStats = ReplicatedStorage:FindFirstChild("CharStats")
						charStats = charStats and charStats:FindFirstChild(player.Name)
						local downedValue = charStats and charStats:FindFirstChild("Downed")
						downed = downedValue and downedValue.Value == true or false
					end
	
					if not downed then
						local bestPart
						local bestFov = fovRadius
						for _, partName in pairs(aimbot.TargetParts) do
							local part = character:FindFirstChild(partName)
							if part then
								local visible = true
								if method.VisCheck then
									local ray = Ray.new(CurrentCamera.CFrame.Position, (part.Position - CurrentCamera.CFrame.Position).Unit * 1000)
									local hit = workspace:FindPartOnRayWithIgnoreList(ray, { LocalPlayer.Character, character })
									visible = hit == nil
								end
	
								if visible then
									local screenPoint, onScreen = CurrentCamera:WorldToViewportPoint(part.Position)
									if onScreen then
										local fovDistance = (mousePosition - Vector2.new(screenPoint.X, screenPoint.Y)).Magnitude
										if fovDistance < bestFov then
											bestPart = part
											bestFov = fovDistance
										end
									end
								end
							end
						end
	
						if bestPart then
							local worldDistance = (localRoot.Position - bestPart.Position).Magnitude
							if aimbot.MaxDistance <= 0 or worldDistance <= aimbot.MaxDistance then
								targets[#targets + 1] = {
									plr = player,
									part = bestPart,
									fovDist = bestFov,
									worldDist = worldDistance,
									hp = humanoid.Health
								}
							end
						end
					end
				end
			end
		end
	
		if #targets == 0 then
			return nil, nil
		end
	
		table.sort(targets, function(a, b)
			if method.Sort == "fov" then
				return a.fovDist < b.fovDist
			elseif method.Sort == "health" then
				return a.hp < b.hp
			end
			return a.worldDist < b.worldDist
		end)
	
		return targets[1].plr, targets[1].part
	end

	local lockedAimPlayer
	local lockedAimPart
	local lastAimSwitch = 0
	local easing = {
		linear = function(alpha) return alpha end,
		easein = function(alpha) return alpha * alpha end,
		easeout = function(alpha) return 1 - (1 - alpha) * (1 - alpha) end,
		smoothstep = function(alpha) return alpha * alpha * (3 - 2 * alpha) end
	}
	local aimFovCircle

	local function createAimFov()
		if aimFovCircle then
			return
		end
		aimFovCircle = Drawing.new("Circle")
		aimFovCircle.Thickness = 1
		aimFovCircle.NumSides = 30
		aimFovCircle.Color = Color3.new(1, 0, 0)
		aimFovCircle.Visible = false
	end

	local function updateAimbot()
		if not aimbot.Enabled then
			if aimFovCircle then
				aimFovCircle.Visible = false
			end
			return
		end

		createAimFov()
		local mousePosition = UserInputService:GetMouseLocation()
		local method = aimbot.Methods[aimbot.SelectedMethod]
		aimFovCircle.Visible = aimbot.Enabled and method.FOVVis
		aimFovCircle.Color = aimbot.FOVColor
		aimFovCircle.Position = mousePosition
		aimFovCircle.Radius = method.FOV

		if not (aimbot.Enabled and aimbot.Active) then
			lockedAimPlayer = nil
			lockedAimPart = nil
			return
		end

		if not (method.Sticky and lockedAimPlayer) then
			local player, part = getAimTargets(method, method.FOV)
			if player == lockedAimPlayer then
				lockedAimPart = part
			else
				local now = tick()
				local canSwitch = true
				if aimbot.SwitchDelay and aimbot.SwitchDelay > 0 and lockedAimPlayer and now - lastAimSwitch < aimbot.SwitchDelay then
					local oldCharacter = lockedAimPlayer.Character
					local oldHumanoid = oldCharacter and oldCharacter:FindFirstChildOfClass("Humanoid")
					canSwitch = not (oldHumanoid and oldHumanoid.Health > 0)
				end
				if canSwitch then
					lockedAimPlayer = player
					lockedAimPart = part
					if player then
						lastAimSwitch = now
					end
				end
			end
		end

		if not (lockedAimPlayer and lockedAimPart) then
			return
		end

		local targetPosition = lockedAimPart.Position
		if method.AutoPred then
			targetPosition = predictBulletPosition(lockedAimPart)
		else
			local velocity = lockedAimPart.Velocity
			local predictX = method.PredictX or 0
			local predictY = method.PredictY or 0
			if predictX ~= 0 or predictY ~= 0 then
				local horizontal = Vector3.new(velocity.X, 0, velocity.Z)
				local direction = horizontal.Magnitude > 0.01 and horizontal.Unit or Vector3.new(0, 0, 0)
				targetPosition += direction * predictX + Vector3.new(0, velocity.Y > 0 and predictY or -predictY, 0)
			end
		end

		if aimbot.SelectedMethod == "Mouse" then
			local screenPoint, onScreen = CurrentCamera:WorldToViewportPoint(targetPosition)
			if onScreen then
				local delta = Vector2.new(screenPoint.X, screenPoint.Y) - mousePosition
				local ease = easing[method.Easing] or easing.linear
				local factor = ease(math.clamp(delta.Magnitude / method.FOV, 0, 1))
				if mousemoverel then
					mousemoverel(
						delta.X * math.clamp(method.SmoothX / 100, 0.01, 1) * factor,
						delta.Y * math.clamp(method.SmoothY / 100, 0.01, 1) * factor
					)
				end
			end
		else
			local desired = CFrame.new(CurrentCamera.CFrame.Position, targetPosition)
			local pitch, yaw = CurrentCamera.CFrame:ToOrientation()
			local targetPitch, targetYaw = desired:ToOrientation()
			CurrentCamera.CFrame = CFrame.new(CurrentCamera.CFrame.Position) * CFrame.fromOrientation(
				pitch + (targetPitch - pitch) * math.pow(1 - method.SmoothY / 105, 3),
				yaw + (targetYaw - yaw) * math.pow(1 - method.SmoothX / 105, 3),
				0
			)
		end
	end

	RunService.Heartbeat:Connect(updateAimbot)
	local aimbotToggle = aimbotSection:Toggle({
		Name = "Enabled",
		Flag = "ab_en",
		Callback = function(enabled)
			aimbot.Enabled = enabled
		end
	})

	aimbotToggle:Keybind({
		Flag = "ab_kb",
		Default = Enum.UserInputType.MouseButton2,
		Mode = "Hold",
		Callback = function(active)
			aimbot.Active = active
		end
	})

	aimbotSection:Dropdown({
		Name = "Target Parts",
		Options = { "Head", "Torso", "HumanoidRootPart", "Left Arm", "Right Arm", "Left Leg", "Right Leg" },
		Default = { "Head" },
		Multi = true,
		Flag = "ab_parts",
		Callback = function(parts)
			aimbot.TargetParts = parts
		end
	})

	aimbotSection:Dropdown({
		Name = "Method to Edit",
		Options = { "Mouse", "Camera" },
		Default = "Mouse",
		Flag = "method_selector",
		Callback = function(methodName)
			aimbot.SelectedMethod = methodName
			loadAimbotMethod(methodName)
		end
	})

	aimbotSection:Slider({
		Name = "Smooth X",
		Min = 1,
		Max = 100,
		Default = 5,
		Flag = "aim_sx",
		Callback = function(value)
			aimbot.Methods[aimbot.SelectedMethod].SmoothX = value
		end
	})

	aimbotSection:Slider({
		Name = "Smooth Y",
		Min = 1,
		Max = 100,
		Default = 5,
		Flag = "aim_sy",
		Callback = function(value)
			aimbot.Methods[aimbot.SelectedMethod].SmoothY = value
		end
	})

	local showAimbotFov = aimbotSection:Toggle({
		Name = "Show FOV",
		Flag = "aim_fvis",
		Default = false,
		Callback = function(enabled)
			aimbot.Methods[aimbot.SelectedMethod].FOVVis = enabled
		end
	})

	showAimbotFov:Colorpicker({
		Name = "FOV Color",
		Flag = "aim_fov_color",
		Color = Color3.fromRGB(255, 0, 0),
		Alpha = 0,
		Callback = function(color)
			aimbot.FOVColor = color
		end
	})

	aimbotSection:Slider({
		Name = "FOV",
		Min = 1,
		Max = 600,
		Default = 40,
		Decimal = 1,
		Suffix = "\176",
		Flag = "aim_fov",
		Callback = function(value)
			aimbot.Methods[aimbot.SelectedMethod].FOV = value
		end
	})

	aimbotSection:Slider({
		Name = "Switch Delay",
		Flag = "aim_switch_delay",
		Min = 0,
		Max = 3000,
		Default = 1250,
		Decimal = 1,
		Suffix = "ms",
		Callback = function(value)
			aimbot.SwitchDelay = value / 1000
		end
	})

	aimbotSection:Slider({
		Name = "Max Distance",
		Flag = "aim_max_dist",
		Min = 0,
		Max = 4000,
		Default = 500,
		Decimal = 1,
		Suffix = "m",
		Callback = function(value)
			aimbot.MaxDistance = value
		end
	})

	aimbotSection:Slider({
		Name = "Predict X",
		Flag = "aim_predx",
		Min = 0,
		Max = 50,
		Default = 0,
		Decimal = 0.1,
		Suffix = "st",
		Callback = function(value)
			aimbot.Methods[aimbot.SelectedMethod].PredictX = value
		end
	})

	aimbotSection:Slider({
		Name = "Predict Y",
		Flag = "aim_predy",
		Min = 0,
		Max = 50,
		Default = 0,
		Decimal = 0.1,
		Suffix = "st",
		Callback = function(value)
			aimbot.Methods[aimbot.SelectedMethod].PredictY = value
		end
	})

	aimbotSection:Toggle({
		Name = "Auto Prediction",
		Flag = "aim_apred",
		Callback = function(enabled)
			aimbot.Methods[aimbot.SelectedMethod].AutoPred = enabled
		end
	})

	aimbotSection:Toggle({
		Name = "Visible Check",
		Flag = "aim_vis",
		Callback = function(enabled)
			aimbot.Methods[aimbot.SelectedMethod].VisCheck = enabled
		end
	})

	aimbotSection:Toggle({
		Name = "Downed Check",
		Flag = "aim_downed",
		Callback = function(enabled)
			aimbot.DownedCheck = enabled
		end
	})

	aimbotSection:Toggle({
		Name = "Dead Check",
		Flag = "aim_dead",
		Default = false,
		Callback = function(enabled)
			aimbot.DeadCheck = enabled
		end
	})

	aimbotSection:Toggle({
		Name = "Force Shield Check",
		Flag = "aim_ffcheck",
		Default = false,
		Callback = function(enabled)
			aimbot.FFCheck = enabled
		end
	})

	aimbotSection:Dropdown({
		Name = "Sort Mode",
		Options = { "distance", "fov", "health" },
		Default = "distance",
		Flag = "aim_sort",
		Callback = function(mode)
			aimbot.Methods[aimbot.SelectedMethod].Sort = mode
		end
	})

	aimbotSection:Dropdown({
		Name = "Easing",
		Options = { "linear", "easein", "easeout", "smoothstep" },
		Default = "linear",
		Flag = "aim_ease",
		Callback = function(mode)
			aimbot.Methods[aimbot.SelectedMethod].Easing = mode
		end
	})

	aimbotSection:Toggle({
		Name = "Sticky Aim",
		Flag = "aim_sticky",
		Callback = function(enabled)
			aimbot.Methods[aimbot.SelectedMethod].Sticky = enabled
		end
	})

	loadAimbotMethod("Mouse")
	local noScopeGlint = {
		Enabled = false,
		Conn = nil,
		Hidden = {}
	}

	local function hideWeaponLights(character)
		if not character then
			return
		end
		local equippedTool = character:FindFirstChildOfClass("Tool")
		if not equippedTool then
			return
		end
		for _, object in ipairs(equippedTool:GetDescendants()) do
			if (object:IsA("SpotLight") or object:IsA("SurfaceLight") or object:IsA("PointLight")) and
				noScopeGlint.Hidden[object] == nil then
				noScopeGlint.Hidden[object] = object.Enabled
				object.Enabled = false
			end
		end
	end

	local function restoreScopeGlint()
		for light, enabled in pairs(noScopeGlint.Hidden) do
			local function restoreLight()
				light.Enabled = enabled
			end
			pcall(restoreLight)
		end
		noScopeGlint.Hidden = {}
	end

	local function enableNoScopeGlint()
		if noScopeGlint.Enabled then
			return
		end
		noScopeGlint.Enabled = true
		noScopeGlint.Hidden = {}

		local function watchScopeGlint(character)
			if not character then
				return
			end
			hideWeaponLights(character)

			local function onToolAdded(child)
				if not noScopeGlint.Enabled then
					return
				end
				if child:IsA("Tool") then
					task.wait(0.1)
					hideWeaponLights(character)
				end
			end

			character.ChildAdded:Connect(onToolAdded)

			local function onScopeDescendantAdded(object)
				if not noScopeGlint.Enabled then
					return
				end
				if object:IsA("SpotLight") or object:IsA("SurfaceLight") or object:IsA("PointLight") then
					task.wait()
					if noScopeGlint.Hidden[object] == nil then
						noScopeGlint.Hidden[object] = object.Enabled
						object.Enabled = false
					end
				end
			end

			character.DescendantAdded:Connect(onScopeDescendantAdded)
		end

		watchScopeGlint(LocalPlayer.Character)

		local function onScopeCharacterAdded(character)
			if not noScopeGlint.Enabled then
				return
			end
			noScopeGlint.Hidden = {}
			task.wait(1)
			watchScopeGlint(character)
		end

		noScopeGlint.Conn = LocalPlayer.CharacterAdded:Connect(onScopeCharacterAdded)
	end

	local function disableNoScopeGlint()
		if not noScopeGlint.Enabled then
			return
		end
		noScopeGlint.Enabled = false
		if noScopeGlint.Conn then
			noScopeGlint.Conn:Disconnect()
			noScopeGlint.Conn = nil
		end
		restoreScopeGlint()
	end

	local chams = {
		MasterEnabled = false,
		Enabled = false,
		Color = Color3.fromRGB(255, 255, 255),
		TargetColor = Color3.fromRGB(255, 255, 255),
		Alpha = 0.3,
		TargetAlpha = 0.3,
		LerpSpeed = 0.01,
		GlowEnabled = false,
		GlowSize = 1.75,
		ShadingEnabled = false,
		InlineShade = "Default",
		OutlineShade = "Default"
	}
	local chamsPlayers = {}
	local visibleChams = {
		MasterEnabled = false,
		Enabled = false,
		Color = Color3.fromRGB(255, 165, 0),
		TargetColor = Color3.fromRGB(255, 165, 0),
		Alpha = 0.3,
		TargetAlpha = 0.3,
		LerpSpeed = 0.01,
		GlowEnabled = false,
		GlowSize = 1.75,
		ShadingEnabled = false,
		InlineShade = "Default",
		OutlineShade = "Default"
	}
	local visibleChamsPlayers = {}

	local function getChamsColor()
		return chams.Color
	end

	local function removeChams(playerName)
		local data = chamsPlayers[playerName]
		if not data then
			return
		end
		if data.folder and data.folder.Parent then
			data.folder:Destroy()
		end
		local list = data.conns
		if not list then
			list = {}
		end
		for _, item in ipairs(list) do
			local connection = item

			local function disconnectChamsConnection()
				connection:Disconnect()
			end

			pcall(disconnectChamsConnection)
		end
		chamsPlayers[playerName] = nil
	end

	local function removeVisibleChams(playerName)
		local data = visibleChamsPlayers[playerName]
		if not data then
			return
		end
		if data.folder and data.folder.Parent then
			data.folder:Destroy()
		end
		local list = data.conns
		if not list then
			list = {}
		end
		for _, item in ipairs(list) do
			local connection = item

			local function disconnectVisibleChamsConnection()
				connection:Disconnect()
			end

			pcall(disconnectVisibleChamsConnection)
		end
		visibleChamsPlayers[playerName] = nil
	end

	local applyVisibleChams = nil

	local function applyChams(player)
		if not (player and player ~= LocalPlayer) then
			return
		end
		local playerName = player.Name
		removeChams(playerName)
		local character = player.Character
				if not character then
			return
		end

		local function waitChamsCharacter()
			local humanoidRootPart = (character:WaitForChild("HumanoidRootPart", 8))
			if humanoidRootPart then
				humanoidRootPart = (character:WaitForChild("Humanoid", 8))
			end
			return humanoidRootPart
		end

		local result, success
		success, result = pcall(waitChamsCharacter)
		if not (success and result) then
			return
		end
		task.wait(0.1)
		if player.Character ~= character then
			return
		end
		character = player.Character
		if not (character and character:FindFirstChildOfClass("Humanoid")) then
			return
		end
		local folder = (Instance.new("Folder"))
		folder.Name = playerName .. "_CHAMS"
		folder.Parent = (game:GetService("CoreGui"))
		local data = {
			folder = folder,
			conns = {},
			inners = {},
			outers = {}
		}
		chamsPlayers[playerName] = data
		local chamColor = (getChamsColor())
		for _, child in ipairs(character:GetChildren()) do
			if child:IsA("BasePart") and child.Name ~= "HumanoidRootPart" then
				local innerAdornment = (Instance.new("BoxHandleAdornment"))
				innerAdornment.Name = playerName .. "_in"
				innerAdornment.Parent = folder
				innerAdornment.Adornee = child
				innerAdornment.AlwaysOnTop = true
				innerAdornment.ZIndex = 1
				innerAdornment.Size = child.Size + Vector3.new(-0.1, -0.1, -0.1)
				innerAdornment.Color3 = chamColor
				innerAdornment.Transparency = chams.Alpha
				table.insert(data.inners, innerAdornment)
				local outerAdornment = (Instance.new("BoxHandleAdornment"))
				outerAdornment.Name = playerName .. "_out"
				outerAdornment.Parent = folder
				outerAdornment.Adornee = child
				outerAdornment.AlwaysOnTop = chams.GlowEnabled
				outerAdornment.ZIndex = -1
				outerAdornment.Size = child.Size + Vector3.new(0.1, 0.1, 0.1)
				outerAdornment.Color3 = chamColor
				local GlowEnabled = chams.GlowEnabled
				GlowEnabled = GlowEnabled and chams.Alpha / chams.GlowSize or chams.Alpha
				outerAdornment.Transparency = GlowEnabled
				table.insert(data.outers, outerAdornment)
			end
		end
	end

	applyVisibleChams = function(player)
		if not (player and player ~= LocalPlayer) then
			return
		end
		local playerName = player.Name
		removeVisibleChams(playerName)
		local character = player.Character
				if not character then
			return
		end

		local function waitVisibleChamsCharacter()
			local humanoidRootPart = (character:WaitForChild("HumanoidRootPart", 8))
			if humanoidRootPart then
				humanoidRootPart = (character:WaitForChild("Humanoid", 8))
			end
			return humanoidRootPart
		end

		local result, success
		success, result = pcall(waitVisibleChamsCharacter)
		if not (success and result) then
			return
		end
		task.wait(0.1)
		if player.Character ~= character then
			return
		end
		character = player.Character
		if not (character and character:FindFirstChildOfClass("Humanoid")) then
			return
		end
		local folder = (Instance.new("Folder"))
		folder.Name = playerName .. "_CHAMS2"
		folder.Parent = (game:GetService("CoreGui"))
		local visibleEntry = {
			folder = folder,
			conns = {},
			inners = {},
			outers = {}
		}
		visibleChamsPlayers[playerName] = visibleEntry
		local chamColor = visibleChams.Color
		for _, child in ipairs(character:GetChildren()) do
			if child:IsA("BasePart") and child.Name ~= "HumanoidRootPart" then
				local innerAdornment = (Instance.new("BoxHandleAdornment"))
				innerAdornment.Name = playerName .. "_in"
				innerAdornment.Parent = folder
				innerAdornment.Adornee = child
				innerAdornment.AlwaysOnTop = false
				innerAdornment.ZIndex = 1
				innerAdornment.Size = child.Size + Vector3.new(0, 0, 0)
				innerAdornment.Color3 = chamColor
				innerAdornment.Transparency = visibleChams.Alpha
				table.insert(visibleEntry.inners, innerAdornment)
				local outerAdornment = (Instance.new("BoxHandleAdornment"))
				outerAdornment.Name = playerName .. "_out"
				outerAdornment.Parent = folder
				outerAdornment.Adornee = child
				outerAdornment.AlwaysOnTop = false
				outerAdornment.ZIndex = 1
				outerAdornment.Size = child.Size + Vector3.new(0.2, 0.2, 0.2)
				outerAdornment.Color3 = chamColor
				local outerTransparency = visibleChams.GlowEnabled
				outerTransparency = outerTransparency and visibleChams.Alpha / visibleChams.GlowSize or visibleChams.Alpha
				outerAdornment.Transparency = outerTransparency
				table.insert(visibleEntry.outers, outerAdornment)
			end
		end

		local function watchVisibleChamsCharacter(rootPart)
			local function rebuildVisibleChams()
				local function waitVisibleCharacter()
					rootPart:WaitForChild("HumanoidRootPart", 8)
					rootPart:WaitForChild("Humanoid", 8)
				end

				if not pcall(waitVisibleCharacter) then
					return
				end
				task.wait(0.15)
				if visibleChams.Enabled then
					applyVisibleChams(player)
				end
			end

			task.spawn(rebuildVisibleChams)
		end

		local characterConnection = (player.CharacterAdded:Connect(watchVisibleChamsCharacter))
		table.insert(visibleEntry.conns, characterConnection)
	end

	local function refreshChams()
		for _, player in ipairs(espPlayers:GetPlayers()) do
			if player ~= LocalPlayer then
				task.spawn(applyChams, player)
			end
		end
	end

	local function clearChams()
		for result, _ in pairs(chamsPlayers) do
			removeChams(result)
		end
	end

	local function refreshVisibleChams()
		for _, player in ipairs(espPlayers:GetPlayers()) do
			if player ~= LocalPlayer then
				task.spawn(applyVisibleChams, player)
			end
		end
	end

	local function clearVisibleChams()
		for color, _ in pairs(visibleChamsPlayers) do
			removeVisibleChams(color)
		end
	end

	local highlightChams = {
		Enabled = false,
		FillColor = Color3.fromRGB(100, 255, 100),
		FillTarget = Color3.fromRGB(100, 255, 100),
		OutlineColor = Color3.fromRGB(255, 255, 255),
		OutlineTarget = Color3.fromRGB(255, 255, 255),
		FillAlpha = 0.5,
		FillTargetAlpha = 0.5,
		OutlineAlpha = 0,
		OutlineTargetAlpha = 0,
		LerpSpeed = 0.01
	}
	local highlightPlayers = {}
	local visibleHighlightChams = {
		Enabled = false,
		FillColor = Color3.fromRGB(255, 100, 100),
		FillTarget = Color3.fromRGB(255, 100, 100),
		OutlineColor = Color3.fromRGB(255, 255, 255),
		OutlineTarget = Color3.fromRGB(255, 255, 255),
		FillAlpha = 0.5,
		FillTargetAlpha = 0.5,
		OutlineAlpha = 0,
		OutlineTargetAlpha = 0,
		LerpSpeed = 0.01
	}
	local visibleHighlightPlayers = {}

	local function removeHighlights(...)
		local result = ...
		local connection = highlightPlayers[result]
		if connection then
			if connection.hl then
				connection.hl:Destroy()
			end
			if connection.conn then
				connection.conn:Disconnect()
			end
			highlightPlayers[result] = nil
		end
		local visibleEntry = visibleHighlightPlayers[result]
		if visibleEntry then
			if visibleEntry.hl then
				visibleEntry.hl:Destroy()
			end
			if visibleEntry.conn then
				visibleEntry.conn:Disconnect()
			end
			visibleHighlightPlayers[result] = nil
		end
	end

	local addHighlight

	addHighlight = function(player)
		if not (player and player ~= LocalPlayer) then
			return
		end
		local playerName = player.Name
		local existingEntry = highlightPlayers[playerName]
		if existingEntry then
			if existingEntry.hl then
				existingEntry.hl:Destroy()
			end
			if existingEntry.conn then
				existingEntry.conn:Disconnect()
			end
			highlightPlayers[playerName] = nil
		end
		local character = player.Character
		if not character then
			return
		end
		local highlight = (Instance.new("Highlight"))
		highlight.Name = "HChams_" .. playerName
		highlight.Adornee = character
		highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		highlight.FillColor = highlightChams.FillColor
		highlight.FillTransparency = highlightChams.FillAlpha
		highlight.OutlineColor = highlightChams.OutlineColor
		highlight.OutlineTransparency = highlightChams.OutlineAlpha
		highlight.Parent = espController.cache
		local highlightEntry = { hl = highlight, conn = nil }
		highlightPlayers[playerName] = highlightEntry

		local function rebuildHighlight()
			task.wait(0.2)
			if highlightChams.Enabled then
				addHighlight(player)
			end
		end

		highlightEntry.conn = (player.CharacterAdded:Connect(rebuildHighlight))
	end

	local addVisibleHighlight

	addVisibleHighlight = function(player)
		if not (player and player ~= LocalPlayer) then
			return
		end
		local playerName = player.Name
		local existingEntry = visibleHighlightPlayers[playerName]
		if existingEntry then
			if existingEntry.hl then
				existingEntry.hl:Destroy()
			end
			if existingEntry.conn then
				existingEntry.conn:Disconnect()
			end
			visibleHighlightPlayers[playerName] = nil
		end
		local character = player.Character
		if not character then
			return
		end
		local visibleHighlight = (Instance.new("Highlight"))
		visibleHighlight.Name = "HChams2_" .. playerName
		visibleHighlight.Adornee = character
		visibleHighlight.DepthMode = Enum.HighlightDepthMode.Occluded
		visibleHighlight.FillColor = visibleHighlightChams.FillColor
		visibleHighlight.FillTransparency = visibleHighlightChams.FillAlpha
		visibleHighlight.OutlineColor = visibleHighlightChams.OutlineColor
		visibleHighlight.OutlineTransparency = visibleHighlightChams.OutlineAlpha
		visibleHighlight.Parent = espController.cache
		local visibleEntry = { hl = visibleHighlight, conn = nil }
		visibleHighlightPlayers[playerName] = visibleEntry

		local function rebuildVisibleHighlight()
			task.wait(0.2)
			if visibleHighlightChams.Enabled then
				addVisibleHighlight(player)
			end
		end

		visibleEntry.conn = (player.CharacterAdded:Connect(rebuildVisibleHighlight))
	end

	local function refreshHighlights()
		for _, player in ipairs(espPlayers:GetPlayers()) do
			if player ~= LocalPlayer then
				task.spawn(addHighlight, player)
			end
		end
	end

	local function clearHighlights()
		for result, _ in pairs(highlightPlayers) do
			local connection = highlightPlayers[result]
			if connection.hl then
				connection.hl:Destroy()
			end
			if connection.conn then
				connection.conn:Disconnect()
			end
			highlightPlayers[result] = nil
		end
	end

	local function refreshVisibleHighlights()
		for _, player in ipairs(espPlayers:GetPlayers()) do
			if player ~= LocalPlayer then
				task.spawn(addVisibleHighlight, player)
			end
		end
	end

	local function clearVisibleHighlights()
		for player, connection in pairs(visibleHighlightPlayers) do
			if connection.hl then
				connection.hl:Destroy()
			end
			if connection.conn then
				connection.conn:Disconnect()
			end
			visibleHighlightPlayers[player] = nil
		end
	end

	local highlightLoopConnection = nil

	local function chamsFade(playerName, deltaTime, state)
		local fadeTarget = 0
		local fadeOutOfRange = esp.fadeOutOfRange
		local fadeDead = esp.fadeDead
		local localRoot = LocalPlayer.Character
		if localRoot then
			localRoot = (LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
		end
		if fadeOutOfRange or fadeDead then
			local targetPlayer = (espPlayers:FindFirstChild(playerName))
			if targetPlayer and targetPlayer.Character then
				local targetRoot = (targetPlayer.Character:FindFirstChild("HumanoidRootPart"))
				local targetHumanoid = (targetPlayer.Character:FindFirstChild("Humanoid"))
				if fadeDead and targetHumanoid and targetHumanoid.Health <= 0 then
					fadeTarget = 1
				elseif fadeOutOfRange and targetRoot and (localRoot and esp.Max_Distance) and
					esp.Max_Distance < (targetRoot.Position - localRoot.Position).Magnitude then
					fadeTarget = 1
				end
			else
				fadeTarget = 1
			end
		end
		local fadeAmount = state.fadeAmount
		if not fadeAmount then
			fadeAmount = 0
		end
		state.fadeAmount = fadeAmount
		if fadeOutOfRange or fadeDead then
			state.fadeAmount = (math.clamp(
				state.fadeAmount + (fadeTarget - state.fadeAmount) * deltaTime * 5,
				0,
				1
			))
			if math.abs(state.fadeAmount - fadeTarget) < 0.01 then
				state.fadeAmount = fadeTarget
			end
		else
			state.fadeAmount = 0
		end
		return state.fadeAmount
	end

	local function startHighlightLoop()
		if highlightLoopConnection then
			return
		end
	
		local function updateHighlightChams(value)
			if not chams.MasterEnabled then
				for _, item in pairs(highlightPlayers) do
					if item.hl then
						item.hl.Enabled = false
					end
				end
				for _, item in pairs(visibleHighlightPlayers) do
					if item.hl then
						item.hl.Enabled = false
					end
				end
				return
			end
			if highlightChams.Enabled then
				local result = (math.clamp(value / highlightChams.LerpSpeed, 0, 1))
				highlightChams.FillColor = (highlightChams.FillColor:Lerp(highlightChams.FillTarget, result))
				highlightChams.OutlineColor = (highlightChams.OutlineColor:Lerp(highlightChams.OutlineTarget, result))
				highlightChams.FillAlpha = highlightChams.FillAlpha + (highlightChams.FillTargetAlpha - highlightChams.FillAlpha) * result
				highlightChams.OutlineAlpha = highlightChams.OutlineAlpha + (highlightChams.OutlineTargetAlpha - highlightChams.OutlineAlpha) * result
				for player, item in pairs(highlightPlayers) do
					if item.hl then
						local fade = chamsFade(player, value, item)
						if fade >= 0.99 then
							item.hl.Enabled = false
						else
							item.hl.Enabled = true
							item.hl.FillColor = highlightChams.FillColor
							item.hl.FillTransparency = highlightChams.FillAlpha
							item.hl.OutlineColor = highlightChams.OutlineColor
							item.hl.OutlineTransparency = highlightChams.OutlineAlpha + fade * (1 - highlightChams.OutlineAlpha)
						end
					end
				end
			else
				for _, item in pairs(highlightPlayers) do
					if item.hl then
						item.hl.Enabled = false
					end
				end
			end
			if visibleHighlightChams.Enabled then
				local current = (math.clamp(value / visibleHighlightChams.LerpSpeed, 0, 1))
				visibleHighlightChams.FillColor = (visibleHighlightChams.FillColor:Lerp(visibleHighlightChams.FillTarget, current))
				visibleHighlightChams.OutlineColor = (visibleHighlightChams.OutlineColor:Lerp(visibleHighlightChams.OutlineTarget, current))
				visibleHighlightChams.FillAlpha = visibleHighlightChams.FillAlpha + (visibleHighlightChams.FillTargetAlpha - visibleHighlightChams.FillAlpha) * current
				visibleHighlightChams.OutlineAlpha = visibleHighlightChams.OutlineAlpha + (visibleHighlightChams.OutlineTargetAlpha - visibleHighlightChams.OutlineAlpha) * current
				for players, item in pairs(visibleHighlightPlayers) do
					if item.hl then
						local result = (chamsFade(players, value, item))
						if 0.99 <= result then
							item.hl.Enabled = false
						else
							item.hl.Enabled = true
							item.hl.FillColor = visibleHighlightChams.FillColor
							item.hl.FillTransparency = visibleHighlightChams.FillAlpha + result * (1 - visibleHighlightChams.FillAlpha)
							item.hl.OutlineColor = visibleHighlightChams.OutlineColor
							item.hl.OutlineTransparency = visibleHighlightChams.OutlineAlpha + result * (1 - visibleHighlightChams.OutlineAlpha)
						end
					end
				end
			else
				for _, item in pairs(visibleHighlightPlayers) do
					if item.hl then
						item.hl.Enabled = false
					end
				end
			end
		end
	
		highlightLoopConnection = (espRunService.RenderStepped:Connect(updateHighlightChams))
	end

	local boxChamsConnection = nil

	local function startBoxChamsLoop()
		if boxChamsConnection then
			return
		end

		local function updateBoxChams(deltaTime)
			if not (chams.Enabled or visibleChams.Enabled) then
				return
			end

			if not chams.MasterEnabled then
				for _, entry in pairs(chamsPlayers) do
					if entry.folder and entry.folder.Parent then
						for _, inner in ipairs(entry.inners) do
							inner.Visible = false
						end
						for _, outer in ipairs(entry.outers) do
							outer.Visible = false
						end
					end
				end
				for _, entry in pairs(visibleChamsPlayers) do
					if entry.folder and entry.folder.Parent then
						for _, inner in ipairs(entry.inners) do
							inner.Visible = false
						end
						for _, outer in ipairs(entry.outers) do
							outer.Visible = false
						end
					end
				end
				return
			end

			local chamsLerp = math.clamp(deltaTime / chams.LerpSpeed, 0, 1)
			chams.Color = chams.Color:Lerp(chams.TargetColor, chamsLerp)
			chams.Alpha = chams.Alpha + (chams.TargetAlpha - chams.Alpha) * chamsLerp

			local visibleLerp = math.clamp(deltaTime / visibleChams.LerpSpeed, 0, 1)
			visibleChams.Color = visibleChams.Color:Lerp(visibleChams.TargetColor, visibleLerp)
			visibleChams.Alpha = visibleChams.Alpha + (visibleChams.TargetAlpha - visibleChams.Alpha) * visibleLerp

			if chams.Enabled then
				local innerColor = chams.Color
				local innerAlpha = chams.Alpha
				local glowEnabled = chams.GlowEnabled
				local outerAlpha = glowEnabled and chams.Alpha / chams.GlowSize or chams.Alpha
				local innerShading = chams.ShadingEnabled and chams.InlineShade or "Default"
				local outerShading = chams.ShadingEnabled and chams.OutlineShade or "Default"

				for playerName, entry in pairs(chamsPlayers) do
					if entry.folder and entry.folder.Parent then
						local firstInner = entry.inners and entry.inners[1]
						if firstInner and not (firstInner.Parent and firstInner.Adornee and firstInner.Adornee.Parent) then
							local player = espPlayers:FindFirstChild(playerName)
							if player then
								task.spawn(applyChams, player)
							end
						else
							local fade = chamsFade(playerName, deltaTime, entry)
							local visible = fade < 0.99
							for _, inner in ipairs(entry.inners) do
								inner.Visible = visible
								inner.Color3 = innerColor
								inner.Transparency = innerAlpha + fade * (1 - innerAlpha)
								inner.Shading = innerShading
							end
							for _, outer in ipairs(entry.outers) do
								outer.Visible = visible and glowEnabled
								if outer.Visible and outer.Adornee then
									local glowSize = chams.GlowSize
									outer.Size = outer.Adornee.Size + Vector3.new(0.1 * glowSize, 0.1 * glowSize, 0.1 * glowSize)
								end
								outer.Color3 = innerColor
								outer.AlwaysOnTop = glowEnabled
								outer.Transparency = outerAlpha + fade * (1 - outerAlpha)
								outer.Shading = outerShading
							end
						end
					else
						local player = espPlayers:FindFirstChild(playerName)
						if player then
							task.spawn(applyChams, player)
						end
					end
				end
			end

			if visibleChams.Enabled then
				local innerColor = visibleChams.Color
				local innerAlpha = visibleChams.Alpha
				local glowEnabled = visibleChams.GlowEnabled
				local outerAlpha = glowEnabled and math.max(0, visibleChams.Alpha / visibleChams.GlowSize) or visibleChams.Alpha
				local innerShading = visibleChams.ShadingEnabled and visibleChams.InlineShade or "Default"
				local outerShading = visibleChams.ShadingEnabled and visibleChams.OutlineShade or "Default"

				for playerName, entry in pairs(visibleChamsPlayers) do
					if entry.folder and entry.folder.Parent then
						local firstInner = entry.inners and entry.inners[1]
						if firstInner and not (firstInner.Parent and firstInner.Adornee and firstInner.Adornee.Parent) then
							local player = espPlayers:FindFirstChild(playerName)
							if player then
								task.spawn(applyVisibleChams, player)
							end
						else
							local fade = chamsFade(playerName, deltaTime, entry)
							local visible = fade < 0.99
							for _, inner in ipairs(entry.inners) do
								inner.Visible = visible
								inner.Color3 = innerColor
								inner.Transparency = innerAlpha + fade * (1 - innerAlpha)
								inner.Shading = innerShading
							end
							for _, outer in ipairs(entry.outers) do
								outer.Visible = visible and glowEnabled
								if outer.Visible and outer.Adornee then
									local glowSize = visibleChams.GlowSize
									outer.Size = outer.Adornee.Size + Vector3.new(0.1 * glowSize, 0.1 * glowSize, 0.1 * glowSize)
								end
								outer.Color3 = innerColor
								outer.AlwaysOnTop = false
								outer.Transparency = outerAlpha + fade * (1 - outerAlpha)
								outer.Shading = outerShading
							end
						end
					else
						local player = espPlayers:FindFirstChild(playerName)
						if player then
							task.spawn(applyVisibleChams, player)
						end
					end
				end
			end
		end

		boxChamsConnection = espRunService.RenderStepped:Connect(updateBoxChams)
	end

	local function stopBoxChamsLoop()
		if boxChamsConnection then
			boxChamsConnection:Disconnect()
			boxChamsConnection = nil
		end
	end

	local function onChamsPlayerRemoving(player)
		removeChams(player.Name)
		removeVisibleChams(player.Name)
		removeHighlights(player.Name)
	end

	espPlayers.PlayerRemoving:Connect(onChamsPlayerRemoving)

	local function bindChamsPlayer(player)
		local function onChamsCharacter(rootPart)
			local function refreshChamsForCharacter()
				local function waitChamsReady()
					rootPart:WaitForChild("HumanoidRootPart", 8)
					rootPart:WaitForChild("Humanoid", 8)
				end

				if not pcall(waitChamsReady) then
					return
				end
				task.wait(0.15)
				if chams.Enabled then
					applyChams(player)
				end
				if visibleChams.Enabled then
					applyVisibleChams(player)
				end
				if highlightChams.Enabled then
					addHighlight(player)
				end
				if visibleHighlightChams.Enabled then
					addVisibleHighlight(player)
				end
			end

			task.spawn(refreshChamsForCharacter)
		end

		player.CharacterAdded:Connect(onChamsCharacter)
		if player.Character then
			onChamsCharacter(player.Character)
		end
	end

	espPlayers.PlayerAdded:Connect(bindChamsPlayer)
	for _, player in ipairs(espPlayers:GetPlayers()) do
		bindChamsPlayer(player)
	end
	local HideBody, spreadPatches
	local meleeAuraEnabled = false
	local meleeAuraConnection
	local espControls = visualsTab:Section({ Name = "Visuals", Side = "Left" })
	local chamsControls = visualsTab:Section({ Name = "Chams", Side = "Right" })
	local miscControls = miscTab:Section({ Name = "Misc", Side = "Left" })

	local function meleeHit(targetCharacter)
		if not (targetCharacter and targetCharacter:FindFirstChild("Head")) then
			return
		end
		local eventsFolder = (ReplicatedStorage:FindFirstChild("Events"))
		local meleeInvoke
		if eventsFolder then
			meleeInvoke = (eventsFolder:FindFirstChild("XMHH.2"))
		else
			meleeInvoke = eventsFolder
		end
		local meleeHitRemote
		if eventsFolder then
			meleeHitRemote = (eventsFolder:FindFirstChild("XMHH2.2"))
		end
		if not (meleeInvoke and meleeHitRemote) then
			return
		end
		local data = { "??", (tick()) }
		local tool = LocalPlayer.Character
		if tool then
			tool = (LocalPlayer.Character:FindFirstChildOfClass("Tool"))
		end
		data[3] = tool
		data[4] = "43TRFWX"
		data[5] = "Normal"
		data[6] = (tick())
		data[7] = true
		local attackToken = (meleeInvoke:InvokeServer(unpack(data)))
		task.wait(0.3)
		local tool = LocalPlayer.Character
		if tool then
			tool = (LocalPlayer.Character:FindFirstChildOfClass("Tool"))
		end
		if tool then
			local weaponHandle = (tool:FindFirstChild("WeaponHandle"))
			if not weaponHandle then
				weaponHandle = (tool:FindFirstChild("Handle"))
			end
			if not weaponHandle then
				weaponHandle = (LocalPlayer.Character:FindFirstChild("Right Arm"))
			end
			if weaponHandle and targetCharacter:FindFirstChild("Head") then
				local options = {
					"??",
					tick(),
					tool,
					"2389ZFX34",
					attackToken,
					false,
					weaponHandle,
					targetCharacter:FindFirstChild("Head"),
					targetCharacter,
					LocalPlayer.Character:FindFirstChild("HumanoidRootPart").Position,
					targetCharacter:FindFirstChild("Head").Position
				}
				meleeHitRemote:FireServer(unpack(options))
			end
		end
	end

	local meleeRange = 20

	local function startMeleeAuraLoop()
		local function meleeAuraStep()
			if not meleeAuraEnabled then
				return
			end
			local localRoot = LocalPlayer.Character
			if localRoot then
				localRoot = (localRoot:FindFirstChild("HumanoidRootPart"))
			end
			local targetHumanoid, targetRoot
			if localRoot then
				for _, player in ipairs(Players:GetPlayers()) do
					if player ~= LocalPlayer then
						local targetCharacter = player.Character
						if targetCharacter then
							targetRoot = (targetCharacter:FindFirstChild("HumanoidRootPart"))
						else
							targetRoot = targetCharacter
						end
						if targetCharacter then
							targetHumanoid = (targetCharacter:FindFirstChildOfClass("Humanoid"))
						else
							targetHumanoid = targetCharacter
						end
						if targetRoot and targetHumanoid and
							((localRoot.Position - targetRoot.Position).Magnitude < meleeRange and
								15 < targetHumanoid.Health) and
							not targetCharacter:FindFirstChildOfClass("ForceField") then
							meleeHit(targetCharacter)
						end
					end
				end
			end
		end

		return RunService.RenderStepped:Connect(meleeAuraStep)
	end

	local function enableMeleeAura()
		if meleeAuraEnabled then
			return
		end
		meleeAuraEnabled = true
		meleeAuraConnection = startMeleeAuraLoop()
	end

	local function disableMeleeAura()
		if not meleeAuraEnabled then
			return
		end
		meleeAuraEnabled = false
		if meleeAuraConnection then
			meleeAuraConnection:Disconnect()
			meleeAuraConnection = nil
		end
	end
	local meleeAuraToggle = { Name = "Melee Aura", Flag = "MiscMeleeAura", Default = false }

	function meleeAuraToggle.Callback(enabled)
		if enabled then
			enableMeleeAura()
		else
			disableMeleeAura()
		end
	end

	miscControls:Toggle(meleeAuraToggle)
	local finishAura = { Enabled = false, Connection = nil, Range = 7 }

	local function hasEnemyPriority()
		if not (playerList and playerList.Players) then
			return false
		end
		for _, item in pairs(playerList.Players) do
			if item.Priority and item.Priority.Text == "Enemy" then
				return true
			end
		end
		return false
	end

	local function allowedFinishTarget(player, enemyOnly)
		local priority = getPriority(player)
		if enemyOnly then
			return priority == "Enemy"
		end
		return priority ~= "Friendly"
	end

	local function enableFinishAura()
		if finishAura.Enabled then
			return
		end
		finishAura.Enabled = true

		local function finishAuraStep()
			if not finishAura.Enabled then
				return
			end
			local character = LocalPlayer.Character
			local rootPart = character and character:FindFirstChild("HumanoidRootPart")
			local tool = character and character:FindFirstChildOfClass("Tool")
			if not (rootPart and tool) then
				return
			end
			local events = ReplicatedStorage:FindFirstChild("Events")
			local meleeInvoke = events and events:FindFirstChild("XMHH.2")
			local meleeHitRemote = events and events:FindFirstChild("XMHH2.2")
			if not (meleeInvoke and meleeHitRemote) then
				return
			end
			local enemyOnly = hasEnemyPriority()
			for _, player in ipairs(Players:GetPlayers()) do
				if player ~= LocalPlayer and allowedFinishTarget(player, enemyOnly) then
					local targetCharacter = player.Character
					local targetRoot = targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart")
					local targetHead = targetCharacter and targetCharacter:FindFirstChild("Head")
					local targetHumanoid = targetCharacter and targetCharacter:FindFirstChildOfClass("Humanoid")
					local charStats = ReplicatedStorage:FindFirstChild("CharStats")
					local playerStats = charStats and charStats:FindFirstChild(player.Name)
					local downed = playerStats and playerStats:FindFirstChild("Downed")
					if targetRoot and targetHead and targetHumanoid and downed and
						(rootPart.Position - targetRoot.Position).Magnitude <= finishAura.Range and
						targetHumanoid.Health > 0 and downed.Value == true then
						local attackToken = meleeInvoke:InvokeServer("🍞", tick(), tool, "EXECQX")
						task.wait(0.25)
						meleeHitRemote:FireServer(
							"🍞",
							tick(),
							tool,
							"2389ZFX34",
							attackToken,
							false,
							character:FindFirstChild("Right Leg"),
							targetHead,
							targetCharacter,
							targetHead.Position,
							targetHead.Position
						)
					end
				end
			end
		end

		finishAura.Connection = (RunService.RenderStepped:Connect(finishAuraStep))
	end

	local function disableFinishAura()
		if not finishAura.Enabled then
			return
		end
		finishAura.Enabled = false
		if finishAura.Connection then
			finishAura.Connection:Disconnect()
			finishAura.Connection = nil
		end
	end
	local noScopeGlintToggle = { Name = "No Scope Glint", Flag = "aim_noscope_glint", Default = false }

	function noScopeGlintToggle.Callback(enabled)
		if enabled then
			enableNoScopeGlint()
		else
			disableNoScopeGlint()
		end
	end

	miscControls:Toggle(noScopeGlintToggle)
	local finishAuraToggle = { Name = "Finish Aura", Flag = "MiscFinishAura", Default = false }

	function finishAuraToggle.Callback(enabled)
		if enabled then
			enableFinishAura()
		else
			disableFinishAura()
		end
	end

	miscControls:Toggle(finishAuraToggle)
	local noBobbing = { Enabled = false, Conn = nil, ConfigTable = nil, Scanned = false }

	local function scanCameraBobbing(...)
		if noBobbing.Scanned then
			return
		end
		noBobbing.Scanned = true
		if not (getgc and isreadonly) then
			return
		end
		for _, item in pairs(getgc(true)) do
			if type(item) == "table" and not isreadonly(item) and
				not (rawget(item, "CameraBobbing") == nil and rawget(item, "Bobbing") == nil) then
				noBobbing.ConfigTable = item
				break
			end
		end
	end

	local function enableNoBobbing()
		scanCameraBobbing()
		local ConfigTable = noBobbing.ConfigTable
		if not ConfigTable then
			return
		end
		if rawget(ConfigTable, "CameraBobbing") ~= nil then
			ConfigTable.CameraBobbing = false
		end
		if rawget(ConfigTable, "Bobbing") ~= nil then
			ConfigTable.Bobbing = false
		end
		if noBobbing.Conn then
			noBobbing.Conn:Disconnect()
			noBobbing.Conn = nil
		end

		local function keepNoBobbing()
			if not noBobbing.Enabled then
				return
			end
			if rawget(ConfigTable, "CameraBobbing") ~= nil then
				ConfigTable.CameraBobbing = false
			end
			if rawget(ConfigTable, "Bobbing") ~= nil then
				ConfigTable.Bobbing = false
			end
		end

		noBobbing.Conn = (RunService.Heartbeat:Connect(keepNoBobbing))
	end

	local function disableNoBobbing()
		if noBobbing.Conn then
			noBobbing.Conn:Disconnect()
			noBobbing.Conn = nil
		end
	end

	spreadPatches = {}
	local noSpread = { Enabled = false }

	local function updateNoSpread()
		if not (getgc and debug and debug.getupvalues and debug.setupvalue) then
			return
		end
		if noSpread.Enabled then
			local configs = {}
			for _, item in pairs(getgc(true)) do
				if type(item) == "table" and rawget(item, "EquipTime") then
					local spread = rawget(item, "Spread")
					local recoil = rawget(item, "Recoil")
					if type(spread) == "number" and spread > 0 and type(recoil) == "number" and recoil > 0 then
						table.insert(configs, { Spread = spread, Recoil = recoil })
					end
				end
			end
			for _, closure in pairs(getgc(true)) do
				if type(closure) == "function" then
					local ok, upvalues = pcall(debug.getupvalues, closure)
					if ok and type(upvalues) == "table" then
						for index, value in pairs(upvalues) do
							if type(value) == "number" then
								for _, config in ipairs(configs) do
									if value == config.Spread then
										table.insert(spreadPatches, { closure = closure, index = index, original = value })
										pcall(debug.setupvalue, closure, index, 0)
										break
									end
								end
							end
						end
					end
				end
			end
		else
			for _, patch in ipairs(spreadPatches) do
				pcall(debug.setupvalue, patch.closure, patch.index, patch.original)
			end
			spreadPatches = {}
		end
	end

	local maxZoom = { Enabled = false, Value = 128, Conn = nil }

	local function updateMaxZoom()
		if maxZoom.Enabled then
			if not maxZoom.Conn then
				local function keepMaxZoom()
					if LocalPlayer.CameraMaxZoomDistance ~= maxZoom.Value then
						LocalPlayer.CameraMaxZoomDistance = maxZoom.Value
					end
				end

				maxZoom.Conn = (RunService.Heartbeat:Connect(keepMaxZoom))
			end
		elseif maxZoom.Conn then
			maxZoom.Conn:Disconnect()
			maxZoom.Conn = nil
		end
	end

	local customZoomToggle = {
		Name = "Custom Max Zoom",
		Flag = "MiscCustomMaxZoom",
		Default = false,
		Callback = function(enabled)
			maxZoom.Enabled = enabled
			updateMaxZoom()
		end
	}
	miscControls:Toggle(customZoomToggle)

	local maxZoomSlider = {
		Name = "Max Zoom Distance",
		Flag = "MiscCustomMaxZoomValue",
		Min = 10,
		Max = 10000,
		Default = 128,
		Callback = function(value)
			maxZoom.Value = value
			if maxZoom.Enabled then
				LocalPlayer.CameraMaxZoomDistance = value
			end
		end
	}
	miscControls:Slider(maxZoomSlider)

	miscControls:Toggle({
		Name = "No Spread",
		Flag = "MiscNoSpreadUpv",
		Default = false,
		Callback = function(enabled)
			noSpread.Enabled = enabled
			updateNoSpread()
		end
	})

	miscControls:Toggle({
		Name = "No Camera Bobbing",
		Flag = "MiscNoShakeCam",
		Default = false,
		Callback = function(enabled)
			noBobbing.Enabled = enabled
			if enabled then
				enableNoBobbing()
			else
				disableNoBobbing()
			end
		end
	})

	local function clearFallField()
		if rage.NoFallDamageFF then
			local function destroyFallField()
				rage.NoFallDamageFF:Destroy()
			end

			pcall(destroyFallField)
			rage.NoFallDamageFF = nil
		end
	end

	local function addFallField(character)
		clearFallField()
		if not character then
			return
		end
		local forceField = (Instance.new("ForceField"))
		forceField.Visible = false
		forceField.Parent = character
		rage.NoFallDamageFF = forceField
	end

	local function keepFallField()
		if not (rage.NoFallDamage and rage.NoFallDamageMethod == "ForceField") then
			return
		end
		local character = LocalPlayer.Character
		if character then
			local forceField = (character:FindFirstChildOfClass("ForceField"))
			if not (forceField and forceField == rage.NoFallDamageFF) then
				addFallField(character)
			end
			return
		end
	end

	RunService.Heartbeat:Connect(keepFallField)

	local fallHook = nil

	local function hookFallDamage()
		if fallHook then
			return
		end
		if not (hookmetamethod and getnamecallmethod) then
			return
		end
	
		local function installFallHook()
			local events = (ReplicatedStorage:FindFirstChild("Events"))
			local __RZDONL
			if events then
				__RZDONL = (events:FindFirstChild("__RZDONL"))
			else
				__RZDONL = events
			end
			if not (__RZDONL or not events) then
				__RZDONL = (events:WaitForChild("__RZDONL", 10))
			end
			if not __RZDONL then
				return
			end
			local remote = __RZDONL
			if fallHook then
				return
			end
		
			local function fallNamecall(self, ...)
				if getnamecallmethod() == "FireServer" and self == remote then
					local args = { ... }
					if rage.NoFallDamage and rage.NoFallDamageMethod == "Block Remote" and (args[1] == "FlllD" or args[1] == "FllH") then
						return
					end
				end
				return fallHook(self, ...)
			end
		
			fallHook = hookmetamethod(game, "__namecall", fallNamecall)
		end
	
		task.spawn(installFallHook)
	end
	local noFallDamageToggle = { Name = "No Fall Damage", Flag = "MiscNoFallDamage", Default = false }

	function noFallDamageToggle.Callback(enabled)
		rage.NoFallDamage = enabled
		hookFallDamage()
		if enabled and rage.NoFallDamageMethod == "ForceField" then
			addFallField(LocalPlayer.Character)
			if rage.NoFallDamageCharConn then
				rage.NoFallDamageCharConn:Disconnect()
			end
	
			local function onFallCharacterAdded(character)
				if rage.NoFallDamage and rage.NoFallDamageMethod == "ForceField" then
					addFallField(character)
				end
			end
	
			rage.NoFallDamageCharConn = (LocalPlayer.CharacterAdded:Connect(onFallCharacterAdded))
		else
			clearFallField()
			if rage.NoFallDamageCharConn then
				rage.NoFallDamageCharConn:Disconnect()
				rage.NoFallDamageCharConn = nil
			end
		end
	end

	miscControls:Toggle(noFallDamageToggle)
	local methodDropdown = { Name = "Method", Flag = "MiscNoFallDamageMethod" }
	local fallMethods = (table.create(2))
	fallMethods[1] = "Block Remote"
	fallMethods[2] = "ForceField"
	methodDropdown.Options = fallMethods
	methodDropdown.Default = "Block Remote"
	methodDropdown.Multi = false

	function methodDropdown.Callback(mode)
		rage.NoFallDamageMethod = mode
		if rage.NoFallDamage then
			hookFallDamage()
		end
		if not rage.NoFallDamage then
			return
		end
		if mode == "ForceField" then
			addFallField(LocalPlayer.Character)
			if rage.NoFallDamageCharConn then
				rage.NoFallDamageCharConn:Disconnect()
			end

			local function onFallMethodCharacterAdded(character)
				if rage.NoFallDamage and rage.NoFallDamageMethod == "ForceField" then
					addFallField(character)
				end
			end

			rage.NoFallDamageCharConn = (LocalPlayer.CharacterAdded:Connect(onFallMethodCharacterAdded))
		else
			clearFallField()
			if rage.NoFallDamageCharConn then
				rage.NoFallDamageCharConn:Disconnect()
				rage.NoFallDamageCharConn = nil
			end
		end
	end

	miscControls:Dropdown(methodDropdown)
	local spectateState = { Enabled = false, Connection = nil, Subject = nil }

	local function closestEnemy()
		local localRoot = LocalPlayer.Character
		if localRoot then
			localRoot = (localRoot:FindFirstChild("HumanoidRootPart"))
		end
		if not localRoot then
			return nil
		end
		local closestPlayer, closestDistance
		for _, player in ipairs(Players:GetPlayers()) do
			if not (player == LocalPlayer or getPriority(player) ~= "Enemy") then
				local targetRoot = player.Character
				if targetRoot then
					targetRoot = (targetRoot:FindFirstChild("HumanoidRootPart"))
				end
				if targetRoot then
					local distance = (localRoot.Position - targetRoot.Position).Magnitude
					if not (closestDistance and not (distance < closestDistance)) then
						closestPlayer = player
						closestDistance = distance
					end
				end
			end
		end
		return closestPlayer
	end

	local movementControls = miscTab:Section({ Name = "Movement", Side = "Right" })
	local movementData = movementControls
	local levelData = {
		TPWalkOn = false,
		TPWalkSpeed = 16,
		TPWalkConn = nil,
		SpeedOn = false,
		SpeedMethod = "CFrame",
		SpeedValue = 16,
		SpeedConn = nil
	}

	local function getMoveDirection()
		local cameraCFrame = CurrentCamera.CFrame
		local distance = (Vector3.new(cameraCFrame.LookVector.X, 0, cameraCFrame.LookVector.Z))
		if distance.Magnitude == 0 then
			distance = (Vector3.new(0, 0, -1))
		end
		local forwardDirection = distance.forwardDirection
		local rightDirection = Vector3.new(cameraCFrame.RightVector.X, 0, cameraCFrame.RightVector.Z).forwardDirection
		local vector = (Vector3.new())
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then
			vector = vector + forwardDirection
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then
			vector = vector - forwardDirection
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then
			vector = vector + rightDirection
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then
			vector = vector - rightDirection
		end
		return vector
	end
	local tpWalkToggle = { Name = "TPWalk", Flag = "MiscTPWalk", Default = false }

	function tpWalkToggle.Callback(enabled)
		levelData.TPWalkOn = enabled
		if levelData.TPWalkConn then
			levelData.TPWalkConn:Disconnect()
			levelData.TPWalkConn = nil
		end
		if enabled then
			local function tpWalkStep(rootPart)
				local humanoid = LocalPlayer.Character
				local rootPart
				if humanoid then
					rootPart = (humanoid:FindFirstChild("HumanoidRootPart"))
				else
					rootPart = humanoid
				end
				if humanoid then
					humanoid = (humanoid:FindFirstChildOfClass("Humanoid"))
				end
				if not (rootPart and humanoid) then
					return
				end
				local MoveDirection = humanoid.MoveDirection
				if 0 < MoveDirection.Magnitude then
					rootPart.CFrame = rootPart.CFrame + MoveDirection.forwardDirection * levelData.TPWalkSpeed * rootPart
				end
			end
	
			levelData.TPWalkConn = (RunService.RenderStepped:Connect(tpWalkStep))
		end
	end

	movementControls:Toggle(tpWalkToggle)
	local tpWalkSpeedSlider = {
		Name = "TPWalk Speed",
		Flag = "MiscTPWalkSpeed",
		Min = 1,
		Max = 200,
		Default = 16,
		Decimal = 1,
		Suffix = "st/s"
	}

	function tpWalkSpeedSlider.Callback(value)
		levelData.TPWalkSpeed = value
	end

	movementControls:Slider(tpWalkSpeedSlider)
	local speedToggle = { Name = "Speed", Flag = "MiscSpeed", Default = false }

	function speedToggle.Callback(enabled)
		levelData.SpeedOn = enabled
		if levelData.SpeedConn then
			levelData.SpeedConn:Disconnect()
			levelData.SpeedConn = nil
		end
		if enabled then
			local function speedStep(rootPart)
				local humanoidRootPart = LocalPlayer.Character
				if humanoidRootPart then
					humanoidRootPart = (humanoidRootPart:FindFirstChild("HumanoidRootPart"))
				end
				if not humanoidRootPart then
					return
				end
				local moveDirection = (getMoveDirection())
				local distance
				distance = 0 < moveDirection.Magnitude
				if distance then
					moveDirection = moveDirection.forwardDirection
				end
				if levelData.SpeedMethod == "Velocity" then
					local vector = moveDirection * levelData.SpeedValue
					local AssemblyLinearVelocity = humanoidRootPart.AssemblyLinearVelocity
					humanoidRootPart.AssemblyLinearVelocity = (Vector3.new(
						vector.X,
						AssemblyLinearVelocity.Y,
						vector.Z
					))
				elseif distance then
					humanoidRootPart.CFrame = humanoidRootPart.CFrame + moveDirection * levelData.SpeedValue * rootPart
				end
			end
	
			levelData.SpeedConn = (RunService.RenderStepped:Connect(speedStep))
		end
	end

	movementControls:Toggle(speedToggle)
	local speedMethodDropdown = { Name = "Method", Flag = "MiscSpeedMethod" }
	local movementMethods = (table.create(2))
	movementMethods[1] = "CFrame"
	movementMethods[2] = "Velocity"
	speedMethodDropdown.Options = movementMethods
	speedMethodDropdown.Default = "CFrame"
	speedMethodDropdown.Multi = false

	function speedMethodDropdown.Callback(mode)
		levelData.SpeedMethod = mode
	end

	movementControls:Dropdown(speedMethodDropdown)
	local speedValueSlider = {
		Name = "Speed Value",
		Flag = "MiscSpeedValue",
		Min = 1,
		Max = 200,
		Default = 16,
		Decimal = 1,
		Suffix = "st/s"
	}

	function speedValueSlider.Callback(value)
		levelData.SpeedValue = value
	end

	movementControls:Slider(speedValueSlider)
	local fly = { On = false, Conn = nil, Speed = 50, Mode = "Normal" }

	local function updateFlyRoot(remote)
		local events = (ReplicatedStorage:FindFirstChild("Events"))
		if events then
			events = (events:FindFirstChild("__RZDONL"))
		end
		if fly.On then
			if fly.Conn then
				fly.Conn:Disconnect()
			end
			local remote = events

			local function flyStep()
				if not (fly.On and remote and remote.Parent) then
					if fly.Conn then
						fly.Conn:Disconnect()
					end
					return
				end
				local cframe = (Vector3.new(0, 0, 0))
				if UserInputService:IsKeyDown(Enum.KeyCode.W) then
					cframe = cframe + CurrentCamera.CFrame.LookVector * fly.Speed
				end
				if UserInputService:IsKeyDown(Enum.KeyCode.S) then
					cframe = cframe - CurrentCamera.CFrame.LookVector * fly.Speed
				end
				if UserInputService:IsKeyDown(Enum.KeyCode.A) then
					cframe = cframe - CurrentCamera.CFrame.RightVector * fly.Speed
				end
				if UserInputService:IsKeyDown(Enum.KeyCode.D) then
					cframe = cframe + CurrentCamera.CFrame.RightVector * fly.Speed
				end
				remote.Velocity = cframe
				if fly.Mode == "Bypass" and remote then
					remote:FireServer("__---r", Vector3.new(0, 0, 0), remote.CFrame, false)
				end
			end

			fly.Conn = (RunService.RenderStepped:Connect(flyStep))
			task.spawn(flyStep)
		elseif remote then
			remote.Velocity = (Vector3.new(0, 0, 0))
		end
	end

	local function enableFly()
		fly.On = true
		local character = LocalPlayer.Character
		local rootPart = character and character:FindFirstChild("HumanoidRootPart")
		if rootPart then
			updateFlyRoot(rootPart)
		end
	end

	local function disableFly()
		fly.On = false
		local humanoidRootPart = LocalPlayer.Character
		if humanoidRootPart then
			humanoidRootPart = (humanoidRootPart:FindFirstChild("HumanoidRootPart"))
		end
		updateFlyRoot(humanoidRootPart)
	end
	local flyToggle = { Name = "Fly", Flag = "MiscFly", Default = false }

	function flyToggle.Callback(enabled)
		if enabled then
			enableFly()
		else
			disableFly()
		end
	end

	local flyControl = movementControls:Toggle(flyToggle)
	local flyKeyKeybind = { Flag = "MiscFlyKey", Default = false, Mode = "Toggle" }

	function flyKeyKeybind.Callback(active)
		flyControl.Set(active)
	end

	flyControl:Keybind(flyKeyKeybind)
	local flyModeDropdown = { Name = "Fly Mode", Flag = "MiscFlyMode" }
	local flyModes = (table.create(2))
	flyModes[1] = "Normal"
	flyModes[2] = "Bypass"
	flyModeDropdown.Options = flyModes
	flyModeDropdown.Default = "Normal"
	flyModeDropdown.Multi = false

	function flyModeDropdown.Callback(mode)
		fly.Mode = mode
	end

	movementControls:Dropdown(flyModeDropdown)
	local flySpeedSlider = {
		Name = "Fly Speed",
		Flag = "MiscFlySpeed",
		Min = 10,
		Max = 200,
		Default = 50,
		Decimal = 1,
		Suffix = "st/s"
	}

	function flySpeedSlider.Callback(speed)
		fly.Speed = speed
	end

	movementControls:Slider(flySpeedSlider)

	local function setupBhop()
		local bhop = { Bhop = false, CSBhop = false, NoCD = false, MaxSpeed = 100, Conn = nil }
		local lastVelocity = Vector3.zero

		local function updateBhop()
			if not (bhop.Bhop or bhop.NoCD or bhop.CSBhop) then
				if bhop.Conn then
					bhop.Conn:Disconnect()
					bhop.Conn = nil
				end
				return
			end
			if bhop.Conn then
				return
			end

			local function bhopStep(deltaTime)
				local character = LocalPlayer.Character
				local humanoid = character and character:FindFirstChildOfClass("Humanoid")
				local rootPart = character and character:FindFirstChild("HumanoidRootPart")
				if not (humanoid and rootPart) then
					return
				end
				if bhop.NoCD then
					humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
				end
				local state = humanoid:GetState()
				local airborne = state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Jumping
				if (bhop.Bhop or bhop.CSBhop) and UserInputService:IsKeyDown(Enum.KeyCode.Space) and
					not airborne and state ~= Enum.HumanoidStateType.FallingDown then
					humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
					humanoid.Jump = true
					if bhop.CSBhop then
						rootPart.AssemblyLinearVelocity = Vector3.new(
							lastVelocity.X,
							rootPart.AssemblyLinearVelocity.Y,
							lastVelocity.Z
						)
					end
					airborne = true
				end

				if bhop.CSBhop and airborne then
					local camera = workspace.CurrentCamera
					local lookVector = camera.CFrame.LookVector
					local rightVector = camera.CFrame.RightVector
					local wishVector = Vector3.zero
					local forward = UserInputService:IsKeyDown(Enum.KeyCode.W)
					local backward = UserInputService:IsKeyDown(Enum.KeyCode.S)
					local left = UserInputService:IsKeyDown(Enum.KeyCode.A)
					local right = UserInputService:IsKeyDown(Enum.KeyCode.D)
					if forward then wishVector += lookVector end
					if backward then wishVector -= lookVector end
					if left then wishVector -= rightVector end
					if right then wishVector += rightVector end
					if not (forward or backward) and (left or right) then
						wishVector += lookVector * 0.15
					end

					local flatWish = Vector3.new(wishVector.X, 0, wishVector.Z)
					local wishDirection = flatWish.Magnitude > 0.01 and flatWish.Unit or Vector3.zero
					local velocity = rootPart.AssemblyLinearVelocity
					if not (velocity.X == velocity.X and velocity.Y == velocity.Y and velocity.Z == velocity.Z) then
						rootPart.AssemblyLinearVelocity = Vector3.zero
						velocity = Vector3.zero
					end
					if not (lastVelocity.X == lastVelocity.X and lastVelocity.Y == lastVelocity.Y and lastVelocity.Z == lastVelocity.Z) then
						lastVelocity = Vector3.zero
					end

					local horizontalVelocity = Vector3.new(velocity.X, 0, velocity.Z)
					local previousHorizontal = Vector3.new(lastVelocity.X, 0, lastVelocity.Z)
					if (horizontalVelocity - previousHorizontal).Magnitude > 2 then
						previousHorizontal = horizontalVelocity
					end
					if wishDirection.Magnitude > 0 then
						local speedGain = 3.5 - previousHorizontal:Dot(wishDirection)
						if speedGain > 0 then
							local acceleration = math.min(700 * deltaTime, speedGain)
							previousHorizontal += wishDirection * acceleration
						end
					end
					if previousHorizontal.Magnitude > bhop.MaxSpeed then
						previousHorizontal = previousHorizontal.Unit * bhop.MaxSpeed
					end
					rootPart.AssemblyLinearVelocity = Vector3.new(previousHorizontal.X, velocity.Y, previousHorizontal.Z)
					lastVelocity = rootPart.AssemblyLinearVelocity
				else
					lastVelocity = rootPart.AssemblyLinearVelocity
				end
			end

			bhop.Conn = RunService.Heartbeat:Connect(bhopStep)
		end

		local bunnyHopToggle = { Name = "Bunny Hop", Flag = "MiscBhop", Default = false }
		function bunnyHopToggle.Callback(enabled)
			bhop.Bhop = enabled
			updateBhop()
		end
		movementData:Toggle(bunnyHopToggle)

		local csgoStrafesRealToggle = { Name = "csgo strafes ( real )", Flag = "MiscCSBhop", Default = false }
		function csgoStrafesRealToggle.Callback(enabled)
			bhop.CSBhop = enabled
			updateBhop()
		end
		movementData:Toggle(csgoStrafesRealToggle)

		local bhopMaxSpeedSlider = {
			Name = "Bhop Max Speed",
			Flag = "MiscBhopMaxSpeed",
			Min = 16,
			Max = 300,
			Default = 100,
			Suffix = "st/s"
		}
		function bhopMaxSpeedSlider.Callback(value)
			bhop.MaxSpeed = value
		end
		movementData:Slider(bhopMaxSpeedSlider)

		local noJumpCooldownToggle = { Name = "No Jump Cooldown", Flag = "MiscNoJumpCD", Default = false }
		function noJumpCooldownToggle.Callback(enabled)
			bhop.NoCD = enabled
			updateBhop()
		end
		movementData:Toggle(noJumpCooldownToggle)
	end

	setupBhop()
	local otherControls = miscTab:Section({ Name = "Other", Side = "Left" })
	local hideBody = { Enabled = false, Conn = nil, Track = nil, VerticalOffset = -2.6 }

	local function setCharacterAlpha(character, alpha)
		if not character then
			return
		end
		for _, descendant in ipairs(character:GetDescendants()) do
			if descendant:IsA("BasePart") or descendant:IsA("Decal") then
				descendant.LocalTransparencyModifier = alpha
			end
		end
	end

	local function enableHideBody()
		hideBody.Enabled = true
		local character = LocalPlayer.Character
		if not character then
			return
		end
		local humanoid = (character:FindFirstChild("Humanoid"))
		if not humanoid then
			humanoid = (character:WaitForChild("Humanoid", 3))
		end
		if not humanoid then
			return
		end
		setCharacterAlpha(character, 1)
		if hideBody.Track then
			local function stopHideBody()
				hideBody.Track:Stop()
				hideBody.Track:Destroy()
			end

			pcall(stopHideBody)
			hideBody.Track = nil
		end
		local animation = (Instance.new("Animation"))
		animation.AnimationId = "rbxassetid://282574440"
		hideBody.Track = (humanoid:LoadAnimation(animation))
		hideBody.Track.Looped = true
		hideBody.Track.Priority = Enum.AnimationPriority.Action4
		hideBody.Track:Play(0.1, 1, 0)
		if hideBody.Conn then
			hideBody.Conn:Disconnect()
		end

		local function keepHidden()
			if not hideBody.Enabled then
				return
			end
			local character = LocalPlayer.Character
			local rootPart = character and character:FindFirstChild("HumanoidRootPart")
			if not (rootPart and hideBody.Track) then
				return
			end
			local savedCFrame = rootPart.CFrame
			local savedVelocity = rootPart.AssemblyLinearVelocity
			hideBody.Track.TimePosition = 1.755
			rootPart.CFrame = rootPart.CFrame + Vector3.new(0, hideBody.VerticalOffset, 0)
			RunService.RenderStepped:Wait()
			character = LocalPlayer.Character
			rootPart = character and character:FindFirstChild("HumanoidRootPart")
			if rootPart then
				rootPart.CFrame = savedCFrame
				rootPart.AssemblyLinearVelocity = savedVelocity
			end
			if hideBody.Enabled then
				setCharacterAlpha(character, 1)
			end
		end

		hideBody.Conn = (RunService.Heartbeat:Connect(keepHidden))
	end

	local function disableHideBody()
		hideBody.Enabled = false
		if hideBody.Track then
			pcall(function()
				hideBody.Track:Stop()
				hideBody.Track:Destroy()
			end)
			hideBody.Track = nil
		end
		if hideBody.Conn then
			hideBody.Conn:Disconnect()
			hideBody.Conn = nil
		end
		if not spectateState.Enabled then
			setCharacterAlpha(LocalPlayer.Character, 0)
		end
	end

	local function createInvisController()
		local player = LocalPlayer
		local runService = RunService
		local starterGui = game:GetService("StarterGui")
		local character
		local humanoid
		local root
		local track
		local active = false
		local supportedRig = false
	
		local animation = Instance.new("Animation")
		animation.AnimationId = "rbxassetid://215384594"
	
		local function refreshCharacter()
			character = player.Character
			humanoid = character and character:FindFirstChildOfClass("Humanoid") or nil
			root = character and character:FindFirstChild("HumanoidRootPart") or nil
			supportedRig = humanoid ~= nil and humanoid.RigType == Enum.HumanoidRigType.R6
		end
	
		local function stopTrack()
			if track then
				pcall(function() track:Stop() end)
				track = nil
			end
		end
	
		local function loadTrack()
			stopTrack()
			if not humanoid then
				return
			end
			local ok, loaded = pcall(function()
				return humanoid:LoadAnimation(animation)
			end)
			if ok then
				track = loaded
				track.Priority = Enum.AnimationPriority.Action4
			end
		end
	
		local function disable()
			if not active then
				return
			end
			active = false
			stopTrack()
			if humanoid then
				workspace.CurrentCamera.CameraSubject = humanoid
			end
			if character then
				for _, part in pairs(character:GetDescendants()) do
					if part:IsA("BasePart") and part.Transparency == 0.5 then
						part.Transparency = 0
					end
				end
			end
		end
	
		local function enable()
			if active then
				return
			end
			refreshCharacter()
			if not (character and humanoid and root and supportedRig) then
				pcall(function()
					starterGui:SetCore("SendNotification", {
						Title = "Невидимость НЕ РАБОТАЕТ",
						Text = "Требуется R6 аватар",
						Duration = 5
					})
				end)
				return
			end
			active = true
			workspace.CurrentCamera.CameraSubject = root
			loadTrack()
		end
	
		player.CharacterAdded:Connect(function(newCharacter)
			stopTrack()
			local newHumanoid = newCharacter:WaitForChild("Humanoid", 5)
			if newHumanoid then
				newHumanoid.Died:Connect(function()
					if active then disable() end
				end)
			end
			task.wait()
			refreshCharacter()
			if active and not supportedRig then
				disable()
			elseif active and root then
				workspace.CurrentCamera.CameraSubject = root
				loadTrack()
			end
		end)
	
		player.CharacterRemoving:Connect(stopTrack)
		refreshCharacter()
		if humanoid then
			humanoid.Died:Connect(function()
				if active then disable() end
			end)
		end
	
		runService.Heartbeat:Connect(function(dt)
			if not active then
				if character then
					for _, part in pairs(character:GetDescendants()) do
						if part:IsA("BasePart") and part.Transparency == 0.5 then
							part.Transparency = 0
						end
					end
				end
				return
			end
	
			refreshCharacter()
			if not (character and humanoid and root and supportedRig and humanoid.Health > 0) then
				return
			end
	
			if humanoid.MoveDirection.Magnitude > 0 then
				root.CFrame += humanoid.MoveDirection * 12 * dt
			end
	
			local savedCFrame = root.CFrame
			local savedOffset = humanoid.CameraOffset
			local _, yaw = workspace.CurrentCamera.CFrame:ToOrientation()
			root.CFrame = CFrame.new(root.Position) * CFrame.fromOrientation(0, yaw, 0) * CFrame.Angles(math.rad(90), 0, 0)
			humanoid.CameraOffset = Vector3.new(0, 1.44, 0)
	
			if not track then
				loadTrack()
			end
			if track then
				pcall(function()
					if not track.IsPlaying then
						track:Play()
						track:AdjustSpeed(0)
					end
					track.TimePosition = 0.3
				end)
			end
	
			runService.RenderStepped:Wait()
			if humanoid and humanoid:IsDescendantOf(workspace) then
				humanoid.CameraOffset = savedOffset
			end
			if root and root:IsDescendantOf(workspace) then
				root.CFrame = savedCFrame
			end
			if track then
				pcall(function() track:Stop() end)
			end
	
			if root and root:IsDescendantOf(workspace) then
				local look = workspace.CurrentCamera.CFrame.LookVector
				local flat = Vector3.new(look.X, 0, look.Z)
				if flat.Magnitude > 0.1 then
					root.CFrame = CFrame.new(root.Position, root.Position + flat.Unit)
				end
			end
			for _, part in pairs(character:GetDescendants()) do
				if part:IsA("BasePart") and part.Transparency ~= 1 then
					part.Transparency = 0.5
				end
			end
		end)
	
		return {
			Enable = enable,
			Disable = disable,
			IsActive = function() return active end
		}
	end

	HideBody = "HideBody"
	local invisController = createInvisController()

	local function setInvisible(value)
		if HideBody == "Anim" then
			if value then
				invisController.Enable()
			else
				invisController.Disable()
			end
		elseif value then
			enableHideBody()
		else
			disableHideBody()
		end
	end
	local invisibleToggle = { Name = "Invisible", Flag = "MiscInvisible", Default = false, Callback = nil }
	local invisibilityControl = otherControls:Toggle(invisibleToggle)
	local invisibleKeyKeybind = { Flag = "MiscInvisibleKey", Default = false, Mode = "Toggle" }

	function invisibleKeyKeybind.Callback(active)
		invisibilityControl.Set(active)
	end

	invisibilityControl:Keybind(invisibleKeyKeybind)
	local invisibilityMethodDropdown = { Name = "Method", Flag = "MiscInvisMethod" }
	local invisibilityMethods = (table.create(2))
	invisibilityMethods[1] = "HideBody"
	invisibilityMethods[2] = "Anim"
	invisibilityMethodDropdown.Options = invisibilityMethods
	invisibilityMethodDropdown.Default = "HideBody"

	function invisibilityMethodDropdown.Callback(mode)
		local MiscInvisible = ui.Flags.MiscInvisible
		if MiscInvisible then
			setInvisible(false)
		end
		HideBody = mode
		if MiscInvisible then
			setInvisible(true)
		end
	end

	otherControls:Dropdown(invisibilityMethodDropdown)

	local function watchInvisibleCharacter(humanoid)
		if not humanoid then
			return
		end
		local humanoid = (humanoid:WaitForChild("Humanoid", 5))
		if humanoid then
			humanoid.Died:Connect(disableHideBody)
		end
	end

	if LocalPlayer.Character then
		watchInvisibleCharacter(LocalPlayer.Character)
	end

	local function onInvisibleCharacterAdded(character)
		watchInvisibleCharacter(character)
		if hideBody.Enabled then
			if not character then
				return
			end
			task.wait(3)
			enableHideBody()
		end
	end

	LocalPlayer.CharacterAdded:Connect(onInvisibleCharacterAdded)
	LocalPlayer.CharacterRemoving:Connect(disableHideBody)

	local function resetSpectateCamera()
		local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			CurrentCamera.CameraSubject = humanoid
		end
		spectateState.Subject = nil
	end

	local function hideLocalCharacter(hidden)
		if hidden then
			setCharacterAlpha(LocalPlayer.Character, 1)
		elseif not hideBody.Enabled then
			setCharacterAlpha(LocalPlayer.Character, 0)
		end
	end

	local function enableSpectate()
		if spectateState.Enabled then
			return
		end
		spectateState.Enabled = true
		hideLocalCharacter(true)
		spectateState.Connection = RunService.RenderStepped:Connect(function()
			if not spectateState.Enabled then
				return
			end
			hideLocalCharacter(true)
			local player = closestEnemy()
			local humanoid = player and player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				if spectateState.Subject ~= humanoid then
					CurrentCamera.CameraSubject = humanoid
					spectateState.Subject = humanoid
				end
			elseif spectateState.Subject then
				resetSpectateCamera()
			end
		end)
	end

	local function disableSpectate()
		if not spectateState.Enabled then
			return
		end
		spectateState.Enabled = false
		if spectateState.Connection then
			spectateState.Connection:Disconnect()
			spectateState.Connection = nil
		end
		resetSpectateCamera()
		hideLocalCharacter(false)
	end

	local spectateControl = miscControls:Toggle({
		Name = "Spectate Target",
		Flag = "MiscSpectateTarget",
		Default = false,
		Callback = function(enabled)
			if enabled then
				enableSpectate()
			else
				disableSpectate()
			end
		end
	})
	spectateControl:Keybind({
		Flag = "MiscSpectateTargetKey",
		Default = false,
		Mode = "Toggle",
		Callback = function(active)
			spectateControl.Set(active)
		end
	})

	local instantPickupEnabled = false
	local function setPromptsInstant()
		for _, prompt in pairs(workspace:GetDescendants()) do
			if prompt:IsA("ProximityPrompt") then
				prompt.HoldDuration = 0
			end
		end
	end

	local function enableInstantPickup()
		instantPickupEnabled = true
		setPromptsInstant()
	end

	local function disableInstantPickup()
		instantPickupEnabled = false
	end

	game:GetService("ProximityPromptService").PromptButtonHoldBegan:Connect(function(prompt)
		if instantPickupEnabled then
			prompt.HoldDuration = 0
		end
	end)

	otherControls:Toggle({
		Name = "Instant Pickup",
		Flag = "MiscInstantPickup",
		Default = false,
		Callback = function(enabled)
			if enabled then
				enableInstantPickup()
			else
				disableInstantPickup()
			end
		end
	})

	local stamina = { Enabled = false, Hook = nil, CharConn = nil }

	local function patchStamina()
		if getrenv then
			if hookfunction and debug and debug.getupvalue then
				local function installStaminaPatch()
					local S_Get = getrenv()._G.S_Get
					local result = (debug.getupvalue(S_Get, 1))

					local function applyInfiniteStamina()
						return 100, 100
					end

					stamina.Hook = (hookfunction(result, applyInfiniteStamina))
				end

				pcall(installStaminaPatch)
				return
			end
		end
	end

	local infinityStaminaOptions = { Name = "Infinity Stamina", Flag = "MiscInfStamina", Default = false }

	function infinityStaminaOptions.Callback(value)
		stamina.Enabled = value
		if value then
			patchStamina()
			if stamina.CharConn then
				stamina.CharConn:Disconnect()
			end

			local function onStaminaCharacterAdded()
				if stamina.Enabled then
					task.wait(1)
					patchStamina()
				end
			end

			stamina.CharConn = (LocalPlayer.CharacterAdded:Connect(onStaminaCharacterAdded))
		else
			if stamina.CharConn then
				stamina.CharConn:Disconnect()
				stamina.CharConn = nil
			end
			if stamina.Hook then
				local function restoreStamina()
					local staminaGetter = getrenv()._G.S_Get
					local result = (debug.getupvalue(staminaGetter, 1))
					hookfunction(result, stamina.Hook)
				end

				pcall(restoreStamina)
				stamina.Hook = nil
			end
		end
	end

	otherControls:Toggle(infinityStaminaOptions)
	local noclipParts = {}
	local noclipToggle = { Name = "Noclip", Flag = "MiscNoclip", Default = false }

	function noclipToggle.Callback(enabled)
		if update then
			update:Disconnect()
			update = nil
		end
		if enabled then
			local function noclipStep()
				local character = LocalPlayer.Character
				if not character then
					return
				end
				local humanoid = (character:FindFirstChildOfClass("Humanoid"))
				if not (humanoid and 15 < humanoid.Health) then
					return
				end
				for _, descendant in ipairs(character:GetDescendants()) do
					if descendant:IsA("BasePart") and descendant.CanCollide == true then
						descendant.CanCollide = false
						noclipParts[descendant] = true
					end
				end
			end
	
			update = (RunService.RenderStepped:Connect(noclipStep))
		else
			for data, _ in pairs(noclipParts) do
				if data and data.Parent then
					data.CanCollide = true
				end
			end
			noclipParts = {}
		end
	end

	local noclipControl = (otherControls:Toggle(noclipToggle))
	local noclipKeyKeybind = { Flag = "MiscNoclipKey", Default = false, Mode = "Toggle" }

	function noclipKeyKeybind.Callback(active)
		noclipControl.Set(active)
	end

	noclipControl:Keybind(noclipKeyKeybind)
	local lockpick = { Enabled = false }

	local function fixlockpick(gui)
		for _, descendant in ipairs(gui:GetDescendants()) do
			if descendant:IsA("ImageLabel") and descendant.Name == "Bar" and
				descendant.Parent.Name ~= "Attempts" then
				local size = descendant
				local Size = descendant.Size

				local function updateLockpickBar()
					if lockpick.Enabled then
						size.Size = (UDim2.new(0, 280, 0, 280))
					else
						size.Size = Size
					end
				end

				RunService.RenderStepped:Connect(updateLockpickBar)
			end
		end
	end
	local noFailLockpickToggle = { Name = "No Fail Lockpick", Flag = "MiscNoFailLockpick", Default = false }

	function noFailLockpickToggle.Callback(enabled)
		lockpick.Enabled = enabled

		local function onLockpickGui(gui)
			if gui:IsA("ScreenGui") then
				if gui.Name == "LockpickGUI" then
					fixlockpick(gui)
				end
			end
		end

		LocalPlayer.PlayerGui.ChildAdded:Connect(onLockpickGui)
	end

	otherControls:Toggle(noFailLockpickToggle)
	local autoPickup = { Enabled = false, Conn = nil }
	local autoPickupMoneyToggle = { Name = "Auto Pickup Money", Flag = "MiscAutoPickupMoney", Default = false }

	function autoPickupMoneyToggle.Callback(enabled)
		autoPickup.Enabled = enabled
		if autoPickup.Conn then
			autoPickup.Conn:Disconnect()
			autoPickup.Conn = nil
		end
		if not enabled then
			return
		end

		local pickupRemote = ReplicatedStorage.Events:FindFirstChild("CZDPZUS")
		local filter = workspace:FindFirstChild("Filter")
		local spawnedBread = filter and filter:FindFirstChild("SpawnedBread")
		if not (pickupRemote and spawnedBread) then
			return
		end

		local canPickup = true
		local lastPickup = tick()

		local function autoPickupStep()
			if not autoPickup.Enabled then
				return
			end
			local character = LocalPlayer.Character
			local rootPart = character and character:FindFirstChild("HumanoidRootPart")
			if not rootPart then
				return
			end
			if not canPickup then
				if tick() - lastPickup < 1 then
					return
				end
				canPickup = true
				lastPickup = tick()
			end

			local nearest
			local nearestDistance = 5
			for _, bread in pairs(spawnedBread:GetChildren()) do
				local distance = (rootPart.Position - bread.Position).Magnitude
				if distance < nearestDistance then
					nearest = bread
					nearestDistance = distance
				end
			end
			if nearest and canPickup then
				pickupRemote:FireServer(nearest)
				canPickup = false
				lastPickup = tick()
			end
		end

		autoPickup.Conn = RunService.RenderStepped:Connect(autoPickupStep)
	end

	otherControls:Toggle(autoPickupMoneyToggle)
	local noBarriersToggle = { Name = "No Barriers", Flag = "MiscNoBarriers", Default = false }

	function noBarriersToggle.Callback(enabled)
		local filter = (workspace:FindFirstChild("Filter"))
		if filter then
			filter = (workspace.Filter:FindFirstChild("Parts"))
		end
		if filter then
			filter = (workspace.Filter.Parts:FindFirstChild("F_Parts"))
		end
		if not filter then
			return
		end
		for _, descendant in ipairs(filter:GetDescendants()) do
			if descendant:IsA("Part") or descendant:IsA("MeshPart") then
				descendant.CanTouch = not enabled
			end
		end
	end

	otherControls:Toggle(noBarriersToggle)
	local autoRefill = {
		Enabled = false,
		Conn = nil,
		LastRefill = 0,
		MaxStored = {},
		MaxCurrent = {}
	}
	local autoRefillAmmoToggle = { Name = "Auto Refill Ammo", Flag = "MiscAutoRefillAmmo", Default = false }
	local autoRefillAmmoOptions = { Name = "Auto refill ammo", Description = "Simply but helpful" }
	autoRefillAmmoToggle.ToolTip = autoRefillAmmoOptions

	function autoRefillAmmoToggle.Callback(enabled)
		autoRefill.Enabled = enabled
		if autoRefill.Conn then
			autoRefill.Conn:Disconnect()
			autoRefill.Conn = nil
		end
		if not enabled then
			return
		end
	
		local function autoRefillStep()
			if not autoRefill.Enabled or tick() - autoRefill.LastRefill < 0.5 then
				return
			end

			local character = LocalPlayer.Character
			local rootPart = character and character:FindFirstChild("HumanoidRootPart")
			local tool = character and character:FindFirstChildOfClass("Tool")
			if not (rootPart and tool) then
				return
			end

			local toolName = tool.Name

			local function getAmmoText()
				local gunGui = LocalPlayer.PlayerGui:FindFirstChild("GunGUI")
				local frame = gunGui and gunGui:FindFirstChild("Frame")
				local main = frame and frame:FindFirstChild("Main")
				if not main then
					return nil, nil
				end

				local currentLabel = main:FindFirstChild("Current")
				local storedLabel = main:FindFirstChild("Stored")
				local currentAmmo = currentLabel and tonumber(tostring(currentLabel.Text):match("%-?%d+"))
				local storedAmmo = storedLabel and tonumber(tostring(storedLabel.Text):match("%-?%d+"))
				return currentAmmo, storedAmmo
			end

			local ok, currentAmmo, storedAmmo = pcall(getAmmoText)
			if ok and (currentAmmo or storedAmmo) then
				local needsRefill = false
				if currentAmmo then
					local maxCurrent = autoRefill.MaxCurrent[toolName]
					if maxCurrent and maxCurrent >= currentAmmo then
						needsRefill = maxCurrent - currentAmmo >= 1
					else
						autoRefill.MaxCurrent[toolName] = currentAmmo
					end
				end
				if storedAmmo then
					local maxStored = autoRefill.MaxStored[toolName]
					if maxStored and maxStored >= storedAmmo then
						if maxStored - storedAmmo >= 1 then
							needsRefill = true
						end
					else
						autoRefill.MaxStored[toolName] = storedAmmo
					end
				end
				if not needsRefill then
					return
				end
			end

			local BYZERSPROTEC = ReplicatedStorage.Events:FindFirstChild("BYZERSPROTEC")
			local SSHPRMTE1 = ReplicatedStorage.Events:FindFirstChild("SSHPRMTE1")
			if not (BYZERSPROTEC and SSHPRMTE1) then
				return
			end

			local map = workspace:FindFirstChild("Map")
			local shops = map and map:FindFirstChild("Shopz")
			if not shops then
				return
			end

			local nearestShop
			local nearestDistance = 15
			for _, shop in ipairs(shops:GetChildren()) do
				local mainPart = shop:FindFirstChild("MainPart")
				if mainPart then
					local distance = (rootPart.Position - mainPart.Position).Magnitude
					if distance < nearestDistance then
						local storeType = "IllegalStore"
						if shop.Name:lower():find("armor") or shop.Name:lower():find("legal") then
							storeType = "LegalStore"
						end
						nearestShop = {
							name = storeType,
							main_part = mainPart,
							dist = distance,
							folder = shop.Name
						}
						nearestDistance = distance
					end
				end
			end

			if not nearestShop then
				return
			end

			pcall(function()
				BYZERSPROTEC:FireServer()
				SSHPRMTE1:InvokeServer(
					nearestShop.name,
					"Guns",
					toolName,
					nearestShop.main_part,
					"ResupplyAmmo",
					true
				)
				autoRefill.LastRefill = tick()
				task.wait(0.1)
				local backpackTool = LocalPlayer.Backpack:FindFirstChild(toolName)
				local humanoid = character:FindFirstChild("Humanoid")
				if backpackTool and humanoid then
					humanoid:EquipTool(backpackTool)
				end
			end)
		end

		autoRefill.Conn = (RunService.Heartbeat:Connect(autoRefillStep))
	end

	otherControls:Toggle(autoRefillAmmoToggle)
	local autoBuy = { Enabled = false, Conn = nil, Item = "Beretta", LastBuy = 0 }
	local autoBuyItemDropdown = { Name = "Auto Buy Item", Flag = "MiscAutoBuyItem" }
	autoBuyItemDropdown.Options = { "Beretta", "TEC-9" }
	autoBuyItemDropdown.Default = "Beretta"
	autoBuyItemDropdown.Multi = false
	local autoBuyOptions = { Name = "Auto buy", Description = "Simple good for HvH" }
	autoBuyItemDropdown.ToolTip = autoBuyOptions

	function autoBuyItemDropdown.Callback(itemName)
		autoBuy.Item = itemName
	end

	otherControls:Dropdown(autoBuyItemDropdown)
	local autoBuyToggle = { Name = "Auto Buy", Flag = "MiscAutoBuy", Default = false }

	function autoBuyToggle.Callback(...)
		local result = ...
		autoBuy.Enabled = result
		if autoBuy.Conn then
			autoBuy.Conn:Disconnect()
			autoBuy.Conn = nil
		end
		if not result then
			return
		end
	
		local function autoBuyStep()
			if not autoBuy.Enabled or tick() - autoBuy.LastBuy < 1 then
				return
			end

			local character = LocalPlayer.Character
			local rootPart = character and character:FindFirstChild("HumanoidRootPart")
			if not rootPart then
				return
			end

			local SSHPRMTE1 = ReplicatedStorage.Events:FindFirstChild("SSHPRMTE1")
			if not SSHPRMTE1 then
				return
			end

			local map = workspace:FindFirstChild("Map")
			local shops = map and map:FindFirstChild("Shopz")
			if not shops then
				return
			end

			local nearestPart
			local nearestDistance = 15
			for _, shop in ipairs(shops:GetChildren()) do
				local mainPart = shop:FindFirstChild("MainPart")
				if mainPart then
					local distance = (rootPart.Position - mainPart.Position).Magnitude
					if distance < nearestDistance then
						nearestPart = mainPart
						nearestDistance = distance
					end
				end
			end

			if not nearestPart then
				return
			end

			local itemName = autoBuy.Item
			local categories = { "Melees", "Guns", "Throwables", "Misc" }
			local stores = { "IllegalStore", "LegalStore" }
			local bought = false
			for _, storeName in ipairs(stores) do
				for _, category in ipairs(categories) do
					local ok = pcall(function()
						return SSHPRMTE1:InvokeServer(storeName, category, itemName, nearestPart)
					end)
					if ok then
						bought = true
						break
					end
				end
				if bought then
					break
				end
			end
			autoBuy.LastBuy = tick()
		end

		autoBuy.Conn = (RunService.Heartbeat:Connect(autoBuyStep))
	end

	otherControls:Toggle(autoBuyToggle)
	local autoAllowance = { Enabled = false, Conn = nil }

	local function findATM(maxDistance)
		local character = LocalPlayer.Character
		local rootPart = character and character:FindFirstChild("HumanoidRootPart")
		local map = workspace:FindFirstChild("Map")
		local atms = map and map:FindFirstChild("ATMz")
		if not (rootPart and atms) then
			return nil
		end
		local nearest
		local nearestDistance = maxDistance or math.huge
		for _, atm in ipairs(atms:GetChildren()) do
			local mainPart = atm:FindFirstChild("MainPart")
			if mainPart then
				local distance = (rootPart.Position - mainPart.Position).Magnitude
				if distance < nearestDistance then
					nearest = mainPart
					nearestDistance = distance
				end
			end
		end
		return nearest
	end
	local autoClaimAllowanceToggle = { Name = "Auto Claim Allowance", Flag = "MiscAutoClaimAllowance", Default = false }

	function autoClaimAllowanceToggle.Callback(enabled)
		autoAllowance.Enabled = enabled
		if autoAllowance.Conn then
			autoAllowance.Conn:Disconnect()
			autoAllowance.Conn = nil
		end
		if not enabled then
			return
		end
	
		local function claimAllowance()
			if not autoAllowance.Enabled then
				return
			end
			local allowanceValue = (ReplicatedStorage:FindFirstChild("PlayerbaseData2"))
			if allowanceValue then
				allowanceValue = (allowanceValue:FindFirstChild(LocalPlayer.Name))
			end
			if allowanceValue then
				allowanceValue = (allowanceValue:FindFirstChild("NextAllowance"))
			end
			if not (allowanceValue and allowanceValue.Value == 0) then
				return
			end
			local remote = (findATM(math.huge))
			if remote then
				ReplicatedStorage.Events.CLMZALOW:InvokeServer(remote)
			end
		end
	
		autoAllowance.Conn = (RunService.Heartbeat:Connect(claimAllowance))
	end

	otherControls:Toggle(autoClaimAllowanceToggle)
	local autoBlock = {
		Enabled = false,
		Blocking = false,
		LastTrigger = 0,
		BlockCache = {},
		Conn = nil
	}

	local function getMeleeRemote()
		local events = (ReplicatedStorage:FindFirstChild("Events"))
		if events then
			events = (events:FindFirstChild("XMHH.2"))
		end
		return events
	end

	local function getServerTick()
		local values = (ReplicatedStorage:FindFirstChild("Values"))
		if values then
			values = (values:FindFirstChild("ServerTick"))
		end
		return values
	end

	local function endBlock(...)
		local tool = ...
		local meleeRemote = (getMeleeRemote())
		local serverTick = (getServerTick())
		if meleeRemote and serverTick then
			local function sendEndBlock()
				meleeRemote:InvokeServer("🍞", math.floor(serverTick.Value - 81919), tool, "BZLZSTI2")
			end

			pcall(sendEndBlock)
		end
		autoBlock.Blocking = false
	end

	local function enableAutoBlock()
		if autoBlock.Conn then
			autoBlock.Conn:Disconnect()
		end
	
		local function autoBlockStep(...)
			if not autoBlock.Enabled then
				return
			end
			local character = LocalPlayer.Character
			local rootPart
			if character then
				rootPart = (character:FindFirstChild("HumanoidRootPart"))
			else
				rootPart = character
			end
			local equippedTool
			if character then
				equippedTool = (character:FindFirstChildOfClass("Tool"))
			else
				equippedTool = character
			end
			if not (equippedTool and rootPart) then
				if autoBlock.Blocking then
					endBlock(nil)
				end
				return
			end
			local result = autoBlock.BlockCache[equippedTool]
			local canBlock = result
			if result == nil then
				canBlock = false
				local result = equippedTool
		
				local function readBlockConfig()
					local config = (require(result:FindFirstChild("Config")))
					if config and config.BlockSettings and config.BlockSettings.Enabled then
						canBlock = true
					end
				end
		
				pcall(readBlockConfig)
				if not (canBlock or not equippedTool:FindFirstChild("AnimsFolder") or
					not equippedTool.AnimsFolder:FindFirstChild("BlockStart")) then
					canBlock = true
				end
				if equippedTool:GetAttribute("CanBlock") == false then
					canBlock = false
				end
				autoBlock.BlockCache[equippedTool] = canBlock
			end
			canBlock = autoBlock.BlockCache
			canBlock = canBlock[equippedTool]
			if not canBlock then
				canBlock = autoBlock.Blocking
				if canBlock then
					canBlock = endBlock
					canBlock(equippedTool)
				end
				return
			end
			local shouldBlock = false
			for _, player in ipairs(Players:GetPlayers()) do
				if not (player == LocalPlayer or not player.Character or
					not (player.Character:FindFirstChild("HumanoidRootPart") and
						(player.Character.HumanoidRootPart.Position - rootPart.Position).Magnitude <= 15)) then
					local enemyTool = (player.Character:FindFirstChildOfClass("Tool"))
					if enemyTool and
						not enemyTool:GetAttribute("Unblockable") and
						not enemyTool:GetAttribute("IgnoreBlock") then
						local flag = false
						local Values = (enemyTool:FindFirstChild("Values"))
						if Values then
							if Values:FindFirstChild("Slashing1") and Values.Slashing1.Value or
								Values:FindFirstChild("Attacking") and Values.Attacking.Value then
								flag = true
							else
								for _, child in ipairs(Values:GetChildren()) do
									if child.Name:find("Slashing") and child.Value == true then
										flag = true
										break
									end
								end
							end
						end
						if not flag then
							local enemyHumanoid = (player.Character:FindFirstChildOfClass("Humanoid"))
							if enemyHumanoid then
								for _, item in ipairs(enemyHumanoid:GetPlayingAnimationTracks()) do
									local lower = (item.Name:lower())
									if lower:find("slash") or lower:find("swing") or
										(lower:find("attack") or lower:find("lunge")) or lower:find("heavy") then
										flag = true
										break
									end
								end
							end
						end
						if flag then
							shouldBlock = true
							break
						end
					end
				end
			end
			if shouldBlock then
				autoBlock.LastTrigger = (tick())
				if not autoBlock.Blocking then
					autoBlock.Blocking = true
					local blockTool = equippedTool
		
					local function blockLoop()
						local remote = (getMeleeRemote())
						local serverTick = (getServerTick())
						local tool = blockTool
						while autoBlock.Blocking and autoBlock.Enabled and
							(character and tool.Parent == character) do
							if remote and serverTick then
								local function sendBlock()
									remote:InvokeServer(
										"🍞",
										math.floor(serverTick.Value - 81919),
										tool,
										"BLSTAX1"
									)
								end
		
								pcall(sendBlock)
							end
							task.wait(0.1)
							if 0.2 < tick() - autoBlock.LastTrigger then
								break
							end
						end
						if autoBlock.Blocking then
							endBlock(tool)
						end
					end
		
					task.spawn(blockLoop)
				end
			elseif autoBlock.Blocking and 0.2 < tick() - autoBlock.LastTrigger then
				endBlock(equippedTool)
			end
		end
	
		autoBlock.Conn = (RunService.Heartbeat:Connect(autoBlockStep))
	end

	local function disableAutoBlock()
		autoBlock.Enabled = false
		if autoBlock.Conn then
			autoBlock.Conn:Disconnect()
			autoBlock.Conn = nil
		end
		local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
		if autoBlock.Blocking then
			endBlock(tool)
		end
		autoBlock.BlockCache = {}
	end
	local autoBlockToggle = { Name = "Auto Block", Flag = "MiscAutoBlock", Default = false }

	function autoBlockToggle.Callback(enabled)
		if enabled then
			autoBlock.Enabled = true
			enableAutoBlock()
		else
			disableAutoBlock()
		end
	end

	otherControls:Toggle(autoBlockToggle)
	local securityControls = miscTab:Section({ Name = "Security", Side = "Right" })
	local nameSpoof = {
		Enabled = false,
		FakeName = LocalPlayer.Name,
		FakeDisplay = LocalPlayer.DisplayName,
		Conns = {}
	}

	local function getFakeDisplayName()
		return nameSpoof.FakeDisplay
	end

	local function getFakeName()
		return nameSpoof.FakeName
	end

	local function watchNameText(object)
		if not (object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox")) then
			return
		end

		local function replaceNameText()
			local text = object.Text
			if text == "" then
				return
			end
			local fakeDisplay = getFakeDisplayName()
			local fakeName = getFakeName()
			local displayName = LocalPlayer.DisplayName
			local playerName = LocalPlayer.Name
			if text:find(fakeDisplay, 1, true) then
				return
			end
			if text:find(displayName, 1, true) then
				text = text:gsub(displayName, fakeDisplay)
			end
			if text:find(playerName, 1, true) then
				text = text:gsub(playerName, fakeName)
			end
			if text ~= object.Text then
				object.Text = text
			end
		end

		replaceNameText()
		local textConnection = (object:GetPropertyChangedSignal("Text"):Connect(replaceNameText))
		table.insert(nameSpoof.Conns, textConnection)
	end

	local function watchBillboardName(...)
		local list = ...
		for _, descendant in ipairs(list:GetDescendants()) do
			if descendant:IsA("TextLabel") then
				local result = descendant
				local current = (getFakeDisplayName())
	
				local function keepBillboardName()
					if result.Text ~= current then
						result.Text = current
					end
				end
	
				keepBillboardName()
				local billboardConnection = (descendant:GetPropertyChangedSignal("Text"):Connect(keepBillboardName))
				table.insert(nameSpoof.Conns, billboardConnection)
			end
		end
	
		local function onBillboardLabel(object)
			if object:IsA("TextLabel") then
				object.Text = (getFakeDisplayName())
	
				local function keepNewBillboardLabel()
					if object.Text ~= getFakeDisplayName() then
						object.Text = (getFakeDisplayName())
					end
				end
	
				local labelConnection = (object:GetPropertyChangedSignal("Text"):Connect(keepNewBillboardLabel))
				table.insert(nameSpoof.Conns, labelConnection)
			end
		end
	
		local billboardAddedConnection = (list.DescendantAdded:Connect(onBillboardLabel))
		table.insert(nameSpoof.Conns, billboardAddedConnection)
	end

	local function watchCharacterDisplayName(character)
		local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5)
		if humanoid then
			local function keepDisplayName()
				local fakeDisplay = getFakeDisplayName()
				if humanoid.DisplayName ~= fakeDisplay then
					humanoid.DisplayName = fakeDisplay
				end
			end
			keepDisplayName()
			local connection = humanoid:GetPropertyChangedSignal("DisplayName"):Connect(keepDisplayName)
			table.insert(nameSpoof.Conns, connection)
		end
		task.wait(0.3)
		for _, billboard in ipairs(character:GetDescendants()) do
			if billboard:IsA("BillboardGui") then
				watchBillboardName(billboard)
			end
		end
	end

	local function enableNameSpoof()
		nameSpoof.Enabled = true
		for _, descendant in ipairs(LocalPlayer.PlayerGui:GetDescendants()) do
			watchNameText(descendant)
		end
		local playerGuiConnection = (LocalPlayer.PlayerGui.DescendantAdded:Connect(watchNameText))
		table.insert(nameSpoof.Conns, playerGuiConnection)

		local function watchCoreGuiNames()
			local coreGui = (game:GetService("CoreGui"))
			for _, descendant in ipairs(coreGui:GetDescendants()) do
				watchNameText(descendant)
			end
			local coreGuiConnection = (coreGui.DescendantAdded:Connect(watchNameText))
			table.insert(nameSpoof.Conns, coreGuiConnection)
		end

		pcall(watchCoreGuiNames)
		if LocalPlayer.Character then
			watchCharacterDisplayName(LocalPlayer.Character)
		end

		local function onNameSpoofCharacter(character)
			if not nameSpoof.Enabled then
				return
			end
			task.wait(0.5)
			watchCharacterDisplayName(character)
		end

		local characterConnection = (LocalPlayer.CharacterAdded:Connect(onNameSpoofCharacter))
		table.insert(nameSpoof.Conns, characterConnection)

		local function watchWorldNameTags()
			for _, billboard in ipairs(workspace:GetDescendants()) do
				if billboard:IsA("BillboardGui") then
					for _, label in ipairs(billboard:GetDescendants()) do
						if label:IsA("TextLabel") then
							local text = label.Text
							if text:find(LocalPlayer.Name, 1, true) or text:find(LocalPlayer.DisplayName, 1, true) then
								watchBillboardName(billboard)
								break
							end
						end
					end
				end
			end

			local function onWorldBillboardAdded(object)
				if not object:IsA("BillboardGui") then
					return
				end
				task.wait(0.3)
				for _, label in ipairs(object:GetDescendants()) do
					if label:IsA("TextLabel") then
						local text = label.Text
						if text:find(LocalPlayer.Name, 1, true) or text:find(LocalPlayer.DisplayName, 1, true) then
							watchBillboardName(object)
							break
						end
					end
				end
			end

			table.insert(nameSpoof.Conns, workspace.DescendantAdded:Connect(onWorldBillboardAdded))
		end

		pcall(watchWorldNameTags)

		local function installChatNameSpoof()
			local TextChatService = (game:GetService("TextChatService"))
			if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
				function TextChatService.OnIncomingMessage(player)
					local textChatMessageProperties = (Instance.new("TextChatMessageProperties"))
					if player.TextSource and player.TextSource.UserId == LocalPlayer.UserId then
						textChatMessageProperties.PrefixText = (getFakeDisplayName())
					end
					return textChatMessageProperties
				end
			end
		end

		pcall(installChatNameSpoof)
	end

	local function disableNameSpoof()
		nameSpoof.Enabled = false
		for _, connection in ipairs(nameSpoof.Conns) do
			local connection = connection
	
			local function disconnectSpoofConnection()
				connection:Disconnect()
			end
	
			pcall(disconnectSpoofConnection)
		end
		nameSpoof.Conns = {}
	
		local function restoreHumanoidDisplayName()
			local character = LocalPlayer.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				humanoid.DisplayName = LocalPlayer.DisplayName
			end
		end
	
		pcall(restoreHumanoidDisplayName)
	
		local function restoreChatName()
			local textChatService = (game:GetService("TextChatService"))
			if textChatService.ChatVersion == Enum.ChatVersion.TextChatService then
				textChatService.OnIncomingMessage = nil
			end
		end
	
		pcall(restoreChatName)
	end
	local publicNameSpoofToggle = { Name = "Public Name Spoof", Flag = "SecPublicNameSpoof", Default = false }

	function publicNameSpoofToggle.Callback(enabled)
		if enabled then
			enableNameSpoof()
		else
			disableNameSpoof()
		end
	end

	securityControls:Toggle(publicNameSpoofToggle)
	local Textbox = securityControls.Textbox
	local fakeNameTextbox = {
		Name = "Fake Name",
		Flag = "SecPublicFakeName",
		PlaceHolder = LocalPlayer.Name,
		Default = LocalPlayer.Name
	}

	function fakeNameTextbox.Callback(text)
		nameSpoof.FakeName = text ~= "" and text or LocalPlayer.Name
	end

	Textbox(securityControls, fakeNameTextbox)
	local fakeDisplayNameTextbox = {
		Name = "Fake Display Name",
		Flag = "SecPublicFakeDisplay",
		PlaceHolder = LocalPlayer.DisplayName,
		Default = LocalPlayer.DisplayName
	}

	function fakeDisplayNameTextbox.Callback(text)
		nameSpoof.FakeDisplay = text ~= "" and text or LocalPlayer.DisplayName
	end

	securityControls:Textbox(fakeDisplayNameTextbox)

	local function bindSpoofProperty(key, getObject, propertyName, getSpoofValue, state)
		if state[key] then
			state[key]:Disconnect()
			state[key] = nil
		end
		state[key .. "_active"] = true
		state[key .. "_get"] = getObject
		state[key .. "_prop"] = propertyName

		local function saveOriginalProperty()
			if state[key .. "_orig"] ~= nil then
				return
			end
			local function readOriginalProperty()
				local object = getObject()
				if object then
					state[key .. "_orig"] = object[propertyName]
				end
			end
			pcall(readOriginalProperty)
		end

		local function applySpoofProperty()
			local function setSpoofProperty()
				local object = getObject()
				if not object then
					return
				end
				if state[key .. "_orig"] == nil then
					state[key .. "_orig"] = object[propertyName]
				end
				local spoofedValue = getSpoofValue()
				if object[propertyName] ~= spoofedValue then
					object[propertyName] = spoofedValue
				end
			end
			pcall(setSpoofProperty)
		end

		saveOriginalProperty()
		applySpoofProperty()

		local function bindSpoofSignal()
			local object = getObject()
			if object then
				state[key] = object:GetPropertyChangedSignal(propertyName):Connect(applySpoofProperty)
			end
		end

		pcall(bindSpoofSignal)

		local function keepSpoofProperty()
			while state[key .. "_active"] do
				task.wait(0.5)
				if not state[key .. "_active"] then
					break
				end
				applySpoofProperty()
				if not state[key] then
					local function rebindSpoofSignal()
						local object = getObject()
						if object then
							state[key] = object:GetPropertyChangedSignal(propertyName):Connect(applySpoofProperty)
						end
					end
					pcall(rebindSpoofSignal)
				end
			end
		end

		task.spawn(keepSpoofProperty)
	end

	local function clearSpoofProperty(key, state)
		state[key .. "_active"] = nil
		if state[key] then
			state[key]:Disconnect()
			state[key] = nil
		end
		local getObject = state[key .. "_get"]
		local propertyName = state[key .. "_prop"]
		local originalValue = state[key .. "_orig"]
		if getObject and propertyName and originalValue ~= nil then
			local function restoreSpoofProperty()
				local object = getObject()
				if object then
					object[propertyName] = originalValue
				end
			end

			pcall(restoreSpoofProperty)
		end
		state[key .. "_orig"] = nil
		state[key .. "_get"] = nil
		state[key .. "_prop"] = nil
	end

	local rageData = {}
	local aimData = { Enabled = false, Text = "99999 / 99999 XP" }
	local spoofXPBarToggle = { Name = "Spoof XP Bar", Flag = "SecSpoofXP", Default = false }

	function spoofXPBarToggle.Callback(enabled)
		aimData.Enabled = enabled
		if enabled then
			local function getXpLabel()
				local coreGUI = (LocalPlayer.PlayerGui:FindFirstChild("CoreGUI"))
				if coreGUI then
					coreGUI = (LocalPlayer.PlayerGui.CoreGUI:FindFirstChild("LevelFrame"))
				end
				if coreGUI then
					coreGUI = (LocalPlayer.PlayerGui.CoreGUI.LevelFrame:FindFirstChild("Bar"))
				end
				if coreGUI then
					coreGUI = (LocalPlayer.PlayerGui.CoreGUI.LevelFrame.Bar:FindFirstChild("Stat"))
				end
				return coreGUI
			end
	
			local function getFakeXpText()
				return aimData.Text
			end
	
			bindSpoofProperty("xp", getXpLabel, "Text", getFakeXpText, rageData)
		else
			clearSpoofProperty("xp", rageData)
		end
	end

	securityControls:Toggle(spoofXPBarToggle)
	local xpTextTextbox = {
		Name = "XP Text",
		Flag = "SecSpoofXPText",
		PlaceHolder = "99999 / 99999 XP",
		Default = "99999 / 99999 XP"
	}

	function xpTextTextbox.Callback(text)
		aimData.Text = text
	end

	securityControls:Textbox(xpTextTextbox)
	local chamsData = { Enabled = false, Text = "999" }
	local spoofLevelHUDToggle = { Name = "Spoof Level HUD", Flag = "SecSpoofLevelHUD", Default = false }

	function spoofLevelHUDToggle.Callback(enabled)
		chamsData.Enabled = enabled
		if enabled then
			local function getLevelLabel()
				local coreGUI = (LocalPlayer.PlayerGui:FindFirstChild("CoreGUI"))
				if coreGUI then
					coreGUI = (LocalPlayer.PlayerGui.CoreGUI:FindFirstChild("LevelFrame"))
				end
				if coreGUI then
					coreGUI = (LocalPlayer.PlayerGui.CoreGUI.LevelFrame:FindFirstChild("LevelBox"))
				end
				if coreGUI then
					coreGUI = (LocalPlayer.PlayerGui.CoreGUI.LevelFrame.LevelBox:FindFirstChild("LevelNumber"))
				end
				return coreGUI
			end
	
			local function getFakeLevelText()
				return chamsData.Text
			end
	
			bindSpoofProperty("lvl_hud", getLevelLabel, "Text", getFakeLevelText, rageData)
		else
			clearSpoofProperty("lvl_hud", rageData)
		end
	end

	securityControls:Toggle(spoofLevelHUDToggle)
	local levelTextTextbox = {
		Name = "Level Text",
		Flag = "SecSpoofLevelHUDText",
		PlaceHolder = "999",
		Default = "999"
	}

	function levelTextTextbox.Callback(text)
		chamsData.Text = text
	end

	securityControls:Textbox(levelTextTextbox)
	local fogData = { Enabled = false, Value = 999, conn = nil }

	local function getLeaderboardLevel()
		local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
		return leaderstats and leaderstats:FindFirstChild("Level")
	end

	local function spoofLeaderboardLevel()
		local result = (getLeaderboardLevel())
		if not result then
			return
		end
	
		local function setLeaderboardLevel()
			result.Value = fogData.Value
		end
	
		pcall(setLeaderboardLevel)
	end

	local function enableLeaderboardSpoof()
		spoofLeaderboardLevel()
		local result = (getLeaderboardLevel())
		if result then
			local function keepLeaderboardLevel()
				if fogData.Enabled then
					task.defer(spoofLeaderboardLevel)
				end
			end
	
			fogData.conn = (result:GetPropertyChangedSignal("Value"):Connect(keepLeaderboardLevel))
		end
	end

	local function disableLeaderboardSpoof()
		if fogData.conn then
			fogData.conn:Disconnect()
			fogData.conn = nil
		end
	end
	local leaderboardLevelToggle = { Name = "Leaderboard Level", Flag = "SecLBLevel", Default = false }

	function leaderboardLevelToggle.Callback(enabled)
		fogData.Enabled = enabled
		if enabled then
			enableLeaderboardSpoof()
		else
			disableLeaderboardSpoof()
		end
	end

	securityControls:Toggle(leaderboardLevelToggle)
	local levelValueTextbox = {
		Name = "Level Value",
		Flag = "SecLBLevelValue",
		PlaceHolder = "999",
		Default = "999"
	}

	function levelValueTextbox.Callback(text)
		local result = (tonumber(text))
		if result then
			fogData.Value = (math.floor(result))
			if fogData.Enabled then
				spoofLeaderboardLevel()
			end
		end
	end

	securityControls:Textbox(levelValueTextbox)
	playerList = (playersTab:PlayerList({}))

	local function refreshPlayerList()
		local data = {}
		for _, settings in Players:GetPlayers() do
			data[settings.Name] = true
			if not playerList.Players[settings.Name] then
				playerList.AddPlayer(settings)
			end
		end
		for result, item in pairs(playerList.Players) do
			if not data[result] then
				if item.Background then
					item.Background:Destroy()
				end
				playerList.Players[result] = nil
			end
		end
	end

	local function addPlayerListEntry(player)
		if not playerList.Players[player.Name] then
			playerList.AddPlayer(player)
		end
	end

	Players.PlayerAdded:Connect(addPlayerListEntry)

	local function removePlayerListEntry(player)
		local data = playerList.Players[player.Name]
		if data then
			if data.Background then
				data.Background:Destroy()
			end
			playerList.Players[player.Name] = nil
		end
	end

	Players.PlayerRemoving:Connect(removePlayerListEntry)
	if playerList.Items and playerList.Items.Refresh then
		playerList.Items.Refresh.MouseButton1Click:Connect(refreshPlayerList)
	end

	local function setRageEnabled(enabled)
		rage.Enabled = enabled
		local eventFolder = ReplicatedStorage:FindFirstChild("Events")
		local gunRemote = eventFolder and eventFolder:FindFirstChild("GNX_S")
		local hitRemote = eventFolder and eventFolder:FindFirstChild("ZFKLF__H")
		if rage.Enabled and not (gunRemote and hitRemote) then
			rage.Enabled = false
			notify("Rage Bot", "Required remotes not found, cannot enable", 3)
			return
		end
		if rage.Enabled then
			if rage.FovCircle then
				rage.FovCircle:Remove()
			end
			if rage.TargetLineObj then
				rage.TargetLineObj:Remove()
			end
			rage.TargetLineObj = (Drawing.new("Line"))
			rage.TargetLineObj.Thickness = 1
			local TargetLineObj = rage.TargetLineObj
			local TargetLineColor = rage.TargetLineColor
			TargetLineObj.Color = TargetLineColor
			rage.FovCircle = (Drawing.new("Circle"))
			rage.FovCircle.Thickness = 1
			rage.FovCircle.Filled = false
			local FovCircle = rage.FovCircle
			local ShowFov = rage.ShowFov
			ShowFov = ShowFov and rage.FovLimit or false
			FovCircle.Visible = ShowFov
			rage.FovCircle.NumSides = 64
			rage.FovCircle.Radius = rage.FovRadius or 150
			rage.FovCircle.Color = rage.FovColor or Color3.new(1, 1, 1)
			local mousePosition = UserInputService:GetMouseLocation()
			rage.FovCircle.Position = Vector2.new(mousePosition.X, mousePosition.Y)
			if rage.FovUpdateConn then
				rage.FovUpdateConn:Disconnect()
			end

			local function updateRageFov()
				local circle = rage.FovCircle
				if not circle then
					return
				end
				local mousePosition = UserInputService:GetMouseLocation()
				circle.Position = Vector2.new(mousePosition.X, mousePosition.Y)
				circle.Radius = rage.FovRadius or 150
				circle.Color = rage.FovColor or Color3.new(1, 1, 1)
				circle.Visible = rage.ShowFov and rage.FovLimit or false
			end

			rage.FovUpdateConn = (RunService.RenderStepped:Connect(updateRageFov))

			local function randomString(value)
				local text = ""
				for _ = 1, value do
					text = text .. string.char(math.random(97, 122))
				end
				return text
			end

			local function hasEnemyPriority()
				if not (playerList and playerList.Players) then
					return false
				end
				for _, item in pairs(playerList.Players) do
					if item.Priority and item.Priority.Text == "Enemy" then
						return true
					end
				end
				return false
			end

			local function pickRageTarget()
				local character = LocalPlayer.Character
				local localRoot = character and character:FindFirstChild("HumanoidRootPart")
				if not localRoot then
					return nil
				end

				local mousePosition = UserInputService:GetMouseLocation()

				local function rageTargetValid(player)
					local targetCharacter = player.Character
					local humanoid = targetCharacter and targetCharacter:FindFirstChildOfClass("Humanoid")
					if not humanoid then
						return false
					end
					if rage.CheckDead and humanoid.Health <= 0 then
						return false
					end
					if targetCharacter:FindFirstChildOfClass("ForceField") then
						return false
					end
					if rage.CheckDowned then
						local charStats = ReplicatedStorage:FindFirstChild("CharStats")
						local playerStats = charStats and charStats:FindFirstChild(player.Name)
						local downed = playerStats and playerStats:FindFirstChild("Downed")
						if downed and downed.Value == true then
							return false
						end
					end
					return true
				end

				if hasEnemyPriority() then
					local lockedTarget = rage.LockedEnemyTarget
					if lockedTarget and lockedTarget.Parent and Players:FindFirstChild(lockedTarget.Name) == lockedTarget and
						getPriority(lockedTarget) == "Enemy" and rageTargetValid(lockedTarget) then
						return lockedTarget
					end

					rage.LockedEnemyTarget = nil
					local targets = {}
					for _, player in ipairs(Players:GetPlayers()) do
						if player ~= LocalPlayer and getPriority(player) == "Enemy" then
							local targetCharacter = player.Character
							local root = targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart")
							local head = targetCharacter and targetCharacter:FindFirstChild("Head")
							if root and head then
								local screenPoint, onScreen = CurrentCamera:WorldToViewportPoint(head.Position)
								targets[#targets + 1] = {
									player = player,
									hittable = rageTargetValid(player),
									on = onScreen,
									scrDist = onScreen and (Vector2.new(screenPoint.X, screenPoint.Y) - mousePosition).Magnitude or math.huge,
									worldDist = (localRoot.Position - root.Position).Magnitude
								}
							end
						end
					end

					table.sort(targets, function(a, b)
						local aRank = not a.hittable and 2 or (a.on and 0 or 1)
						local bRank = not b.hittable and 2 or (b.on and 0 or 1)
						if aRank == bRank then
							return a.worldDist < b.worldDist
						end
						return aRank < bRank
					end)

					for _, target in ipairs(targets) do
						if target.hittable then
							rage.LockedEnemyTarget = target.player
							return target.player
						end
					end
					return nil
				end

				rage.LockedEnemyTarget = nil
				local bestTarget
				local bestScreenDistance = math.huge
				for _, player in ipairs(Players:GetPlayers()) do
					if player ~= LocalPlayer and rageTargetValid(player) and getPriority(player) ~= "Friendly" then
						local targetCharacter = player.Character
						local root = targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart")
						local head = targetCharacter and targetCharacter:FindFirstChild("Head")
						if root and head and (not rage.CheckTeam or LocalPlayer.Team ~= player.Team) then
							local screenPoint, onScreen = CurrentCamera:WorldToViewportPoint(head.Position)
							if onScreen then
								local screenDistance = (Vector2.new(screenPoint.X, screenPoint.Y) - mousePosition).Magnitude
								local inFov = not rage.FovLimit or screenDistance <= (rage.FovRadius or 150)
								if inFov and screenDistance < bestScreenDistance then
									bestTarget = player
									bestScreenDistance = screenDistance
								end
							end
						end
					end
				end
				return bestTarget
			end

			local function randomSpherePoints(count, radius)
				local points = {}
				for index = 1, count do
					local distance = radius * math.random() ^ (1 / 3)
					local z = math.random() * 2 - 1
					local planar = distance * math.sqrt(1 - z * z)
					local angle = math.random() * math.pi * 2
					points[index] = Vector3.new(planar * math.cos(angle), planar * math.sin(angle), distance * z)
				end
				return points
			end
			local function cardinalSpherePoints(count, radius)
				local directions = {
					Vector3.new(0, 1, 0),
					Vector3.new(0, -1, 0),
					Vector3.new(0, 0, 1),
					Vector3.new(0, 0, -1),
					Vector3.new(1, 0, 0),
					Vector3.new(-1, 0, 0)
				}
				local points = {}
				for index = 1, count do
					points[index] = directions[(index - 1) % #directions + 1] * radius
				end
				return points
			end

			local function hammersleySpherePoints(count, radius)
				local points = { Vector3.new(0, 0, 0) }
				for index = 1, count do
					local fraction = 0
					local weight = 0.5
					local bits = index
					while bits > 0 do
						if bits % 2 == 1 then
							fraction += weight
						end
						bits = math.floor(bits / 2)
						weight *= 0.5
					end
					local azimuth = math.pi * 2 * fraction
					local polar = math.acos(1 - 2 * (index / count))
					local sinPolar = math.sin(polar)
					points[#points + 1] = Vector3.new(
						radius * sinPolar * math.cos(azimuth),
						radius * math.cos(polar),
						radius * sinPolar * math.sin(azimuth)
					)
				end
				return points
			end

			local function fibonacciSpherePoints(radius, count)
				local points = {}
				local goldenRatio = (1 + math.sqrt(5)) / 2
				for index = 0, count - 1 do
					local polar = math.acos(1 - 2 * (index / count))
					local azimuth = math.pi * 2 * goldenRatio * index
					local sinPolar = math.sin(polar)
					points[#points + 1] = Vector3.new(
						sinPolar * math.cos(azimuth) * radius,
						sinPolar * math.sin(azimuth) * radius,
						math.cos(polar) * radius
					)
				end
				return points
			end

			local function orderedFibonacciSpherePoints(radius)
				local goldenRatio = (1 + math.sqrt(5)) * 0.5
				local twoPi = math.pi * 2
				local upper = {}
				for index = 0, 18 do
					local y = 1 - (index + 0.5) / 19
					local ringRadius = math.sqrt(1 - y * y)
					local angle = twoPi * index / goldenRatio
					upper[#upper + 1] = {
						pos = Vector3.new(
							ringRadius * math.cos(angle) * radius,
							y * radius,
							ringRadius * math.sin(angle) * radius
						),
						r = ringRadius
					}
				end
				table.sort(upper, function(a, b)
					return a.r < b.r
				end)

				local points = { Vector3.new(0, 0, 0), Vector3.new(0, radius, 0) }
				for _, point in ipairs(upper) do
					points[#points + 1] = point.pos
				end

				local lower = {}
				for index = 0, 18 do
					local y = -(1 - (index + 0.5) / 19)
					local ringRadius = math.sqrt(1 - y * y)
					local angle = twoPi * index / goldenRatio
					lower[#lower + 1] = {
						pos = Vector3.new(
							ringRadius * math.cos(angle) * radius,
							y * radius,
							ringRadius * math.sin(angle) * radius
						),
						r = ringRadius
					}
				end
				table.sort(lower, function(a, b)
					return a.r < b.r
				end)
				points[#points + 1] = Vector3.new(0, -radius, 0)
				for _, point in ipairs(lower) do
					points[#points + 1] = point.pos
				end
				return points
			end

			local function buildSphereOffsets()
				local radius = math.clamp(rage.SphereRadius or 19, 1, 19)
				if rage.SphereMode == "Vector" then
					local points = {}
					for _ = 1, 19 do
						points[#points + 1] = Vector3.new(
							math.random(-18, 18),
							math.random(-18, 18),
							math.random(-18, 18)
						)
					end
					return points
				end
				if rage.SphereMode == "Random" then
					local points = { Vector3.new(0, 0, 0), Vector3.new(0, radius, 0) }
					for _, point in ipairs(randomSpherePoints(19, radius)) do
						points[#points + 1] = point
					end
					return points
				end
				if rage.SphereMode == "Cardinals" then
					local points = { Vector3.new(0, 0, 0), Vector3.new(0, radius, 0) }
					for _, point in ipairs(cardinalSpherePoints(19, radius)) do
						points[#points + 1] = point
					end
					return points
				end
				if rage.SphereMode == "Hammersley" then
					return hammersleySpherePoints(19, radius)
				end
				return orderedFibonacciSpherePoints(radius)
			end

			local function lineClear(fromPosition, toPosition, ignore)
				local direction = toPosition - fromPosition
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = ignore
				params.IgnoreWater = true
				return workspace:Raycast(fromPosition, direction, params) == nil
			end

			local function raycastShot(origin, direction)
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = { CurrentCamera, LocalPlayer.Character }
				params.IgnoreWater = true
				return workspace:Raycast(origin, direction, params)
			end

			local function tpHitLoop()
				while rage.Enabled do
					if rage.TPHit then
						local target = pickRageTarget()
						local character = LocalPlayer.Character
						local rootPart = character and character:FindFirstChild("HumanoidRootPart")
						if target and target.Character and rootPart then
							local targetRoot = target.Character:FindFirstChild("HumanoidRootPart")
							if targetRoot and not target.Character:FindFirstChildOfClass("ForceField") then
								rootPart.CFrame = CFrame.new(targetRoot.Position - targetRoot.CFrame.LookVector * 3, targetRoot.Position)
							end
						end
					end
					RunService.RenderStepped:Wait()
				end
			end

			task.spawn(tpHitLoop)

			local function skyboxBulletLoop()
				local side, offset
				while rage.Enabled do
					if rage.SkyboxBullet then
						local target = (pickRageTarget())
						local localRoot = LocalPlayer.Character
						if localRoot then
							localRoot = (localRoot:FindFirstChild("HumanoidRootPart"))
						end
						if target and target.Character and localRoot then
							local targetRoot = (target.Character:FindFirstChild("HumanoidRootPart"))
							if targetRoot and
								not target.Character:FindFirstChildOfClass("ForceField") then
								local targetForward = targetRoot.CFrame.LookVector
								local targetRight = targetRoot.CFrame.RightVector
								if rage.SkyboxBulletMode == "Custom" then
									offset = targetRight * rage.SkyboxBulletCustomRight + Vector3.new(0, rage.SkyboxBulletCustomHeight, 0) + targetForward * rage.SkyboxBulletCustomForward
								elseif rage.SkyboxBulletMode == "Random" then
									local now = (tick())
									if rage.SkyboxBulletInterval <= now - rage.SkyboxBulletLastSwitch then
										rage.SkyboxBulletLastSwitch = now
										rage.randomOffset = (Vector3.new(
											math.random(-100, 100) / 100,
											math.random(-100, 100) / 100,
											math.random(-100, 100) / 100
										))
									end
									local height = rage.height
									local sideOffset = rage.sideOffset
									local randomOffset = rage.randomOffset
									offset = targetRight * sideOffset * randomOffset.X + targetForward * sideOffset * randomOffset.Z + Vector3.new(
										0,
										height * (0.5 + randomOffset.Y * 0.5),
										0
									)
								else
									local now = (tick())
									if rage.SkyboxBulletInterval <= now - rage.SkyboxBulletLastSwitch then
										rage.SkyboxBulletLastSwitch = now
										side = math.random(0, 1) == 0
										side = side and -1 or 1
										rage.SkyboxBulletSide = side
									end
									local height = rage.height
									offset = targetRight * rage.sideOffset * rage.SkyboxBulletSide + Vector3.new(0, height * 0.5, 0)
								end
								localRoot.CFrame = (CFrame.new(
									targetRoot.Position + offset,
									targetRoot.Position
								))
							end
						end
						RunService.RenderStepped:Wait()
					else
						RunService.RenderStepped:Wait()
					end
				end
			end

			task.spawn(skyboxBulletLoop)
			local function rageLoop()
				while rage.Enabled do
					local target = pickRageTarget()
					local targetCharacter = target and target.Character
					local head = targetCharacter and targetCharacter:FindFirstChild("Head")
					local targetHumanoid = targetCharacter and targetCharacter:FindFirstChildOfClass("Humanoid")
					local character = LocalPlayer.Character
					local rootPart = character and character:FindFirstChild("HumanoidRootPart")
					local tool = character and character:FindFirstChildOfClass("Tool")
					local values = tool and tool:FindFirstChild("Values")
					local ammo = values and values:FindFirstChild("SERVER_Ammo")
					local storedAmmo = values and values:FindFirstChild("SERVER_StoredAmmo")

					if head and targetHumanoid and rootPart and tool and values and tool:FindFirstChild("Hitmarker") and ammo and storedAmmo and ammo.Value > 0 and (not rage.CheckDead or targetHumanoid.Health > 0) then
						local targetParts = {}
						for _, partName in ipairs({ "Head", "UpperTorso", "HumanoidRootPart", "Torso" }) do
							local part = targetCharacter:FindFirstChild(partName)
							if part then
								targetParts[#targetParts + 1] = part
							end
						end

						local offsets
						if rage.SphereMode == "Femboy Fibonacci" then
							local radius = math.clamp(rage.SphereRadius or 19, 1, 19)
							offsets = fibonacciSpherePoints(radius, 40)
							table.insert(offsets, 1, Vector3.new(0, 0, 0))
						else
							offsets = buildSphereOffsets()
						end

						local shotOrigin
						local hitPart
						local shotDirection
						for _, offset in ipairs(offsets) do
							local origin = rootPart.Position + offset
							for _, part in ipairs(targetParts) do
								local direction = part.Position - origin
								local hit = raycastShot(origin, direction)
								if hit and hit.Instance and hit.Instance:IsDescendantOf(targetCharacter) then
									shotOrigin = origin
									hitPart = part
									shotDirection = direction.Unit
									break
								end
							end
							if shotOrigin then
								break
							end
						end

						if shotOrigin and hitPart and shotDirection then
							local shotId = randomString(30) .. 0
							local now = tick()
							gunRemote:FireServer(now, shotId, tool, "FDS9I83", shotOrigin, { shotDirection }, false)
							if tracers.On then
								drawTracer(shotOrigin, hitPart.Position, tracers.Col)
							end
							local fireRate = rage.FireRate or 50
							task.wait((1 - fireRate / 100) * 0.2)
							hitRemote:FireServer("🧈", tool, shotId, 1, head, rage.SphereMode == "Femboy Fibonacci", shotDirection * 1000)
							ReplicatedStorage.Events.GNX_R:FireServer(tick(), "KLWE89U0", tool)
							if hitLog.On and hitLog.MinInterval <= tick() - hitLog.LastLogTime then
								hitLog.LastLogTime = tick()
								local message = string.format(
									"[%s] hit %s | HP: %d | Dist: %dst",
									"Body",
									target.Name,
									math.max(targetHumanoid.Health, 0),
									math.round((rootPart.Position - head.Position).Magnitude)
								)
								if hitLog.Method == "Library" then
									notify("Hit Log", message, 2)
								else
									notifications:Notify(message)
								end
							end
						end
					end
					RunService.RenderStepped:Wait()
				end
			end

			task.spawn(rageLoop)
			local TargetLineConn = rage.TargetLineConn
			if TargetLineConn then
				rage.TargetLineConn:Disconnect()
			end

			local function updateTargetLine()
				if rage.TargetLine and rage.TargetLineObj then
					local target = (pickRageTarget())
					if target and target.Character and
						target.Character:FindFirstChild("HumanoidRootPart") then
						local onScreen, screenPoint
						screenPoint, onScreen = CurrentCamera:WorldToViewportPoint(target.Character.HumanoidRootPart.Position)
						if onScreen then
							local mousePosition = (UserInputService:GetMouseLocation())
							rage.TargetLineObj.From = (Vector2.new(mousePosition.X, mousePosition.Y))
							rage.TargetLineObj.To = (Vector2.new(screenPoint.X, screenPoint.Y))
							local line = rage.TargetLineObj
							local lineColor = rage.TargetLineColor
							if not lineColor then
								lineColor = (Color3.new(1, 0, 0))
							end
							line.Color = lineColor
							rage.TargetLineObj.Visible = true
						else
							rage.TargetLineObj.Visible = false
						end
					else
						rage.TargetLineObj.Visible = false
					end
				elseif rage.TargetLineObj then
					rage.TargetLineObj.Visible = false
				end
			end

			rage.TargetLineConn = (RunService.RenderStepped:Connect(updateTargetLine))
			notify("Rage Bot", "Rage Bot enabled", 2)
		else
			if rage.FovUpdateConn then
				rage.FovUpdateConn:Disconnect()
				rage.FovUpdateConn = nil
			end
			if rage.FovCircle then
				rage.FovCircle:Remove()
				rage.FovCircle = nil
			end
			if rage.TargetLineConn then
				rage.TargetLineConn:Disconnect()
				rage.TargetLineConn = nil
			end
			if rage.TargetLineObj then
				rage.TargetLineObj:Remove()
				rage.TargetLineObj = nil
			end
			local character = LocalPlayer.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				CurrentCamera.CameraSubject = humanoid
			end
			notify("Rage Bot", "Rage Bot disabled", 2)
		end
	end

	local rageToggle = rageSection:Toggle({
		Name = "Enable Rage Bot discord.gg/shieldgang",
		Flag = "RageBotToggle",
		Default = false,
		ToolTip = { Name = "Rage Bot", Description = "Automatically shoots at enemies in FOV" },
		Callback = setRageEnabled
	})
	rageToggle:Keybind({
		Flag = "RageBotKey",
		Default = false,
		Mode = "Toggle",
		Callback = function(active)
			rageToggle.Set(active)
		end
	})

	rageSection:Dropdown({
		Name = "Sphere Algorithm",
		Flag = "RageSphereMode",
		Options = { "Fibonacci", "Random", "Cardinals", "Vector", "Hammersley" },
		Default = "Fibonacci",
		Multi = false,
		Callback = function(mode)
			rage.SphereMode = mode
		end
	})

	rageSection:Slider({
		Name = "Sphere Radius discord.gg/shieldgang",
		Flag = "RageSphereRadius",
		Min = 1,
		Max = 19,
		Default = 19,
		Decimal = 1,
		Suffix = "st",
		Callback = function(value)
			rage.SphereRadius = value
		end
	})

	rageSection:Slider({
		Name = "Fire Rate discord.gg/shieldgang",
		Flag = "RageFireRate",
		Min = 0,
		Max = 100,
		Default = 50,
		Decimal = 1,
		Suffix = "%",
		Callback = function(value)
			rage.FireRate = value
		end
	})

	local fovLimitControl
	fovLimitControl = rageSection:Toggle({
		Name = "FOV Limit",
		Flag = "RageFovLimit",
		Default = false,
		Callback = function(enabled)
			rage.FovLimit = enabled
			if rage.FovCircle then
				rage.FovCircle.Visible = rage.ShowFov and enabled
			end
		end
	})

	rageSection:Slider({
		Name = "FOV Radius",
		Flag = "RageFovRadius",
		Min = 10,
		Max = 600,
		Default = 150,
		Decimal = 1,
		Suffix = "px",
		Callback = function(value)
			rage.FovRadius = value
			if rage.FovCircle then
				rage.FovCircle.Radius = value
			end
		end
	})

	local showFovControl = rageSection:Toggle({
		Name = "Show FOV circle",
		Flag = "RageShowFov",
		Default = false,
		Callback = function(enabled)
			rage.ShowFov = enabled
		end
	})
	showFovControl:Colorpicker({
		Name = "FOV Color",
		Flag = "RageFovColor",
		Color = Color3.new(1, 1, 1),
		Alpha = 0,
		Callback = function(color)
			rage.FovColor = color
			if rage.FovCircle then
				rage.FovCircle.Color = color
			end
		end
	})

	local targetLineControl = rageSection:Toggle({
		Name = "Target Line",
		Flag = "RageTargetLine",
		Default = false,
		Callback = function(enabled)
			rage.TargetLine = enabled
		end
	})
	targetLineControl:Colorpicker({
		Name = "Target Line Color",
		Flag = "RageTargetLineColor",
		Color = Color3.new(1, 0, 0),
		Alpha = 0,
		Callback = function(color)
			rage.TargetLineColor = color
			if rage.TargetLineObj then
				rage.TargetLineObj.Color = color
			end
		end
	})

	rageSection:Toggle({
		Name = "Check downed",
		Flag = "RageCheckDowned",
		Default = false,
		Callback = function(enabled)
			rage.CheckDowned = enabled
		end
	})
	rageSection:Toggle({
		Name = "Check dead",
		Flag = "RageCheckDead",
		Default = false,
		Callback = function(enabled)
			rage.CheckDead = enabled
		end
	})
	rageSection:Toggle({
		Name = "Check team",
		Flag = "RageCheckTeam",
		Default = false,
		Callback = function(enabled)
			rage.CheckTeam = enabled
		end
	})
	rageSection:Toggle({
		Name = "TP Hit",
		Flag = "RageTPHit",
		Default = false,
		Callback = function(enabled)
			rage.TPHit = enabled
			if enabled then
				rage.TPHitPrevFovLimit = rage.FovLimit
				rage.FovLimit = false
				if fovLimitControl then
					fovLimitControl.Set(false)
				end
			elseif rage.TPHitPrevFovLimit ~= nil then
				rage.FovLimit = rage.TPHitPrevFovLimit
				if fovLimitControl then
					fovLimitControl.Set(rage.TPHitPrevFovLimit)
				end
				rage.TPHitPrevFovLimit = nil
			end
		end
	})
	rageSection:Toggle({
		Name = "Skybox Bullet",
		Flag = "RageSkyboxBullet",
		Default = false,
		Callback = function(enabled)
			rage.SkyboxBullet = enabled
			if enabled then
				local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
				if root then
					rage.SkyboxBulletSavedCFrame = root.CFrame
				end
				rage.SkyboxBulletPrevFovLimit = rage.FovLimit
				rage.FovLimit = false
				if fovLimitControl then
					fovLimitControl.Set(false)
				end
			else
				local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
				if root and rage.SkyboxBulletSavedCFrame then
					root.CFrame = rage.SkyboxBulletSavedCFrame
				end
				rage.SkyboxBulletSavedCFrame = nil
				if rage.SkyboxBulletPrevFovLimit ~= nil then
					rage.FovLimit = rage.SkyboxBulletPrevFovLimit
					if fovLimitControl then
						fovLimitControl.Set(rage.SkyboxBulletPrevFovLimit)
					end
					rage.SkyboxBulletPrevFovLimit = nil
				end
			end
		end
	})

	local skyboxHeightControl
	local skyboxOffsetControl
	local skyboxSpeedControl
	local customRightControl
	local customHeightControl
	local customForwardControl

	local function showSkyboxOption(control, visible)
		if control and control.Items and control.Items.Slider then
			control.Items.Slider.Visible = visible
		end
	end

	local function refreshSkyboxOptions()
		local custom = rage.SkyboxBulletMode == "Custom"
		showSkyboxOption(skyboxHeightControl, not custom)
		showSkyboxOption(skyboxOffsetControl, not custom)
		showSkyboxOption(skyboxSpeedControl, not custom)
		showSkyboxOption(customRightControl, custom)
		showSkyboxOption(customHeightControl, custom)
		showSkyboxOption(customForwardControl, custom)
	end

	rageSection:Dropdown({
		Name = "Skybox Location",
		Flag = "RageSkyboxLocation",
		Options = { "Left+Right", "Random", "Custom" },
		Default = "Left+Right",
		Multi = false,
		Callback = function(mode)
			rage.SkyboxBulletMode = mode
			refreshSkyboxOptions()
		end
	})
	skyboxHeightControl = rageSection:Slider({
		Name = "Skybox Height",
		Flag = "RageSkyboxHeight",
		Min = 4,
		Max = 30,
		Default = 12,
		Decimal = 1,
		Suffix = "st",
		Callback = function(value)
			rage.SkyboxBulletHeight = value
		end
	})
	skyboxOffsetControl = rageSection:Slider({
		Name = "Skybox Offset",
		Flag = "RageSkyboxOffset",
		Min = 2,
		Max = 15,
		Default = 6,
		Decimal = 1,
		Suffix = "st",
		Callback = function(value)
			rage.SkyboxBulletOffset = value
		end
	})
	skyboxSpeedControl = rageSection:Slider({
		Name = "Skybox Switch Speed",
		Flag = "RageSkyboxInterval",
		Min = 0.01,
		Max = 0.3,
		Default = 0.01,
		Decimal = 0.01,
		Suffix = "s",
		Callback = function(value)
			rage.SkyboxBulletInterval = value
		end
	})
	customRightControl = rageSection:Slider({
		Name = "Skybox Custom Right",
		Flag = "RageSkyboxCustomRight",
		Min = -30,
		Max = 30,
		Default = 0,
		Decimal = 1,
		Suffix = "st",
		Callback = function(value)
			rage.SkyboxBulletCustomRight = value
		end
	})
	customHeightControl = rageSection:Slider({
		Name = "Skybox Custom Height",
		Flag = "RageSkyboxCustomHeight",
		Min = -30,
		Max = 30,
		Default = 12,
		Decimal = 1,
		Suffix = "st",
		Callback = function(value)
			rage.SkyboxBulletCustomHeight = value
		end
	})
	customForwardControl = rageSection:Slider({
		Name = "Skybox Custom Forward",
		Flag = "RageSkyboxCustomForward",
		Min = -30,
		Max = 30,
		Default = 0,
		Decimal = 1,
		Suffix = "st",
		Callback = function(value)
			rage.SkyboxBulletCustomForward = value
		end
	})
	refreshSkyboxOptions()

	local hitSoundControls = rageTab:Section({ Name = "Hit Sounds & Logs", Side = "Right" })
	hitSoundControls:Toggle({
		Name = "Enable hitsounds",
		Flag = "RageSoundsToggle",
		Default = false,
		Callback = function(enabled)
			hitSound.On = enabled
			if enabled then
				updateHitSound()
			end
		end
	})
	hitSoundControls:Dropdown({
		Name = "Hitsound Method",
		Flag = "RageSoundMethod",
		Options = { "Hit Check", "ID Swap" },
		Default = "Hit Check",
		Multi = false,
		Callback = function(method)
			hitSound.Method = method
			updateHitSound()
		end
	})
	hitSoundControls:Toggle({
		Name = "Hit Log",
		Flag = "RageHitLogToggle",
		Default = false,
		Callback = function(enabled)
			hitLog.On = enabled
		end
	})
	hitSoundControls:Dropdown({
		Name = "Hit Log Method",
		Flag = "RageHitLogMethod",
		Options = { "Middle", "Library" },
		Default = "Middle",
		Multi = false,
		Callback = function(method)
			hitLog.Method = method
		end
	})
	hitSoundControls:Dropdown({
		Name = "Sound type",
		Flag = "RageSoundType",
		Options = { "Rust", "CODE200", "Minecraft", "Neverlose", "Gamesense", "Bonk", "Bat", "Laser Beam", "Fatality", "Bow", "koch", "golda", "agpa1", "agpa2" },
		Default = "Rust",
		Multi = false,
		Callback = function(name)
			hitSound.SoundId = hitSounds[name] or hitSounds.Rust
			updateHitSound()
		end
	})
	hitSoundControls:Slider({
		Name = "Volume",
		Flag = "RageSoundVolume",
		Min = 0,
		Max = 10,
		Default = 1,
		Decimal = 1,
		Suffix = "",
		Callback = function(value)
			hitSound.Vol = value
			updateHitSound()
		end
	})
	local previewHitsoundControl
	previewHitsoundControl = hitSoundControls:Toggle({
		Name = "Preview Hitsound",
		Flag = "RagePreviewHitsound",
		Default = false,
		Callback = function(enabled)
			if enabled then
				playHitSound()
				task.delay(0.1, function()
					if previewHitsoundControl then
						previewHitsoundControl.Set(false)
					end
				end)
			end
		end
	})

	local methods = {
		"Head",
		"Torso",
		"Left Arm",
		"Right Arm",
		"Left Leg",
		"Right Leg"
	}
	local silentAim = {
		Enabled = false,
		Method = "Raycast",
		HitPart = "Head",
		HitChance = 100,
		WallCheck = true,
		CheckDown = false,
		DeadCheck = true,
		CheckForceShield = true,
		CheckFriendly = false,
		FOVRadius = 150,
		DrawFOV = true,
		FOVCenterOnly = false,
		FOVFilled = false,
		FOVColor = Color3.fromRGB(255, 255, 255),
		FOVFillColor = Color3.fromRGB(175, 86, 86),
		target = nil,
		RandomPart = false,
		SwitchDelay = 0,
		_lastSwitchTime = 0,
		_lastTargetPlayer = nil,
		MaxDistance = 4000
	}
	local silentFovOutline = Drawing.new("Circle")
	silentFovOutline.Visible = false
	silentFovOutline.Filled = false
	silentFovOutline.Thickness = 1
	silentFovOutline.NumSides = 64
	silentFovOutline.Radius = silentAim.FOVRadius
	silentFovOutline.Color = silentAim.FOVColor
	silentFovOutline.ZIndex = 10

	local silentFovFill = Drawing.new("Circle")
	silentFovFill.Visible = false
	silentFovFill.Filled = true
	silentFovFill.Thickness = 1
	silentFovFill.NumSides = 64
	silentFovFill.Radius = silentAim.FOVRadius
	silentFovFill.Color = silentAim.FOVFillColor
	silentFovFill.Transparency = 0.85
	silentFovFill.ZIndex = 9

	local function getSilentFovCenter()
		if silentAim.FOVCenterOnly then
			return Vector2.new(CurrentCamera.ViewportSize.X * 0.5, CurrentCamera.ViewportSize.Y * 0.5)
		end
		return UserInputService:GetMouseLocation()
	end

	local function updateSilentFov()
		local center = getSilentFovCenter()
		silentFovOutline.Position = center
		silentFovOutline.Radius = silentAim.FOVRadius
		silentFovOutline.Color = silentAim.FOVColor
		silentFovOutline.Visible = silentAim.Enabled and silentAim.DrawFOV
		silentFovFill.Position = center
		silentFovFill.Radius = silentAim.FOVRadius
		silentFovFill.Color = silentAim.FOVFillColor
		silentFovFill.Visible = silentAim.Enabled and silentAim.FOVFilled
	end
	RunService.RenderStepped:Connect(updateSilentFov)

	local function invalidSilentTarget(player)
		if not player or player == LocalPlayer then
			return true
		end
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not character or not humanoid or humanoid.Health <= 0 then
			return true
		end
		if silentAim.DeadCheck and humanoid.Health <= 0 then
			return true
		end
		if silentAim.CheckForceShield and character:FindFirstChildOfClass("ForceField") then
			return true
		end
		if silentAim.CheckDown then
			local stats = ReplicatedStorage:FindFirstChild("CharStats")
			stats = stats and stats:FindFirstChild(player.Name)
			local downed = stats and stats:FindFirstChild("Downed")
			if downed and downed.Value == true then
				return true
			end
		end
		return silentAim.CheckFriendly and isFriend(player) or false
	end

	local function silentVisible(part)
		if not silentAim.WallCheck then
			return true
		end
		local character = LocalPlayer.Character
		if not character or not part then
			return false
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { character, CurrentCamera, part.Parent }
		params.IgnoreWater = true
		return workspace:Raycast(CurrentCamera.CFrame.Position, part.Position - CurrentCamera.CFrame.Position, params) == nil
	end

	local function getSilentPart(character)
		if silentAim.RandomPart then
			local available = {}
			for _, name in ipairs(methods) do
				local part = character:FindFirstChild(name)
				if part then
					available[#available + 1] = part
				end
			end
			return #available > 0 and available[math.random(1, #available)] or nil
		end
		local part = character:FindFirstChild(silentAim.HitPart)
		if part then
			return part
		end
		for _, name in ipairs(methods) do
			part = character:FindFirstChild(name)
			if part then
				return part
			end
		end
	end

	local function updateSilentTarget()
		if not silentAim.Enabled then
			silentAim.target = nil
			return
		end
		local center = getSilentFovCenter()
		local bestPart
		local bestPlayer
		local bestDistance = math.huge
		local localRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

		for _, player in ipairs(Players:GetPlayers()) do
			if not invalidSilentTarget(player) then
				local character = player.Character
				local enemyRoot = character and character:FindFirstChild("HumanoidRootPart")
				local inRange = true
				if silentAim.MaxDistance > 0 and localRoot then
					inRange = enemyRoot ~= nil and (localRoot.Position - enemyRoot.Position).Magnitude <= silentAim.MaxDistance
				end
				if inRange then
					local part = getSilentPart(character)
					if part then
						local screen, visible = CurrentCamera:WorldToViewportPoint(part.Position)
						if visible then
							local distance = (Vector2.new(screen.X, screen.Y) - center).Magnitude
							if distance <= silentAim.FOVRadius and distance < bestDistance and silentVisible(part) then
								bestPart = part
								bestPlayer = player
								bestDistance = distance
							end
						end
					end
				end
			end
		end

		if bestPlayer == silentAim._lastTargetPlayer then
			silentAim.target = bestPart
			return
		end
		local now = tick()
		if silentAim.SwitchDelay > 0 and silentAim._lastTargetPlayer and now - silentAim._lastSwitchTime < silentAim.SwitchDelay then
			local oldCharacter = silentAim._lastTargetPlayer.Character
			local oldPart = oldCharacter and oldCharacter:FindFirstChild(silentAim.HitPart)
			if oldPart and oldPart.Parent then
				silentAim.target = oldPart
				return
			end
		end
		silentAim.target = bestPart
		if bestPlayer ~= silentAim._lastTargetPlayer then
			silentAim._lastTargetPlayer = bestPlayer
			silentAim._lastSwitchTime = now
		end
	end
	RunService.Heartbeat:Connect(updateSilentTarget)

	local silentHookInstalled = false
	local oldSilentNamecall
	local function hookSilentRaycast()
		if silentHookInstalled or not (hookmetamethod and newcclosure and getnamecallmethod) then
			return
		end
		silentHookInstalled = true
		oldSilentNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
			local args = { ... }
			local canRedirect = silentAim.Enabled
				and silentAim.Method == "Raycast"
				and silentAim.target
				and math.random(1, 100) <= silentAim.HitChance
				and self == workspace
				and args[1]
				and typeof(args[1]) == "Vector3"
				and getnamecallmethod() == "Raycast"
			local callerAllowed = true
			if checkcaller then
				callerAllowed = not checkcaller()
			end
			if canRedirect and callerAllowed then
				args[2] = (silentAim.target.Position - args[1]).Unit * 9999
				return oldSilentNamecall(self, table.unpack(args))
			end
			return oldSilentNamecall(self, ...)
		end))
	end

	local visualizeEvent = ReplicatedStorage:FindFirstChild("Events2")
	visualizeEvent = visualizeEvent and visualizeEvent:FindFirstChild("Visualize")
	local silentHitRemote = ReplicatedStorage:FindFirstChild("Events")
	silentHitRemote = silentHitRemote and silentHitRemote:FindFirstChild("ZFKLF__H")
	if visualizeEvent and visualizeEvent.Event and silentHitRemote then
		local function onSilentVisualize(_, shotId, _, tool, _, origin, directions)
			if not (silentAim.Enabled and tool) then
				return
			end
			local character = LocalPlayer.Character
			if not (character and not character:FindFirstChildOfClass("ForceField")) then
				return
			end
			if character:FindFirstChildOfClass("Tool") ~= tool then
				return
			end
			local target = silentAim.target
			if not (target and target.Parent) then
				return
			end
			if typeof(origin) ~= "Vector3" then
				origin = (tool:FindFirstChild("WeaponHandle", true))
				if not origin then
					origin = (tool:FindFirstChild("Handle", true))
				end
				if origin then
					local FirePoint = (origin:FindFirstChild("FirePoint", true))
					if FirePoint then
						origin = FirePoint
					else
						origin = (origin:FindFirstChild("Muzzle", true))
					end
				end
				if origin then
					local object = (origin:IsA("Attachment"))
					if object then
						object = origin.WorldPosition
					end
					if object then
						origin = object
					else
						origin = origin.Position
					end
				end
				if not origin then
					origin = CurrentCamera.CFrame.Position
				end
			end
			local result, current
			if silentAim.Method == "Raycast" then
				if silentAim.HitChance < math.random(1, 100) then
					return
				end
				current = type(directions) == "table"
				current = current and math.max(1, #directions) or 1
				local direction = CFrame.new(origin, target.Position).LookVector
				task.wait()
				for number = 1, current do
					local result = number
		
					local function sendRaycastSilentHit()
						silentHitRemote:FireServer(
							utf8.char(129480),
							tool,
							shotId,
							result,
							target,
							target.Position,
							direction
						)
					end
		
					pcall(sendRaycastSilentHit)
				end
				local Hitmarker = (tool:FindFirstChild("Hitmarker"))
				if Hitmarker and Hitmarker:IsA("BindableEvent") then
					Hitmarker:Fire(target)
				end
			elseif silentAim.Method == "Remote" then
				if silentAim.HitChance < math.random(1, 100) then
					return
				end
				result = type(directions) == "table"
				result = result and math.clamp(#directions, 1, 100) or 1
				local direction = CFrame.new(origin, target.Position).LookVector
				local hitPosition = target.Position
				local data = {}
				for shotIndex = 1, result do
					local options = { index = shotIndex, dir = direction, pos = hitPosition }
					table.insert(data, options)
				end
				task.wait(0.005)
				for _, item in ipairs(data) do
					local result = item
		
					local function sendRemoteSilentHit()
						silentHitRemote:FireServer(
							"🧈",
							tool,
							shotId,
							result.index,
							target,
							result.pos,
							result.dir
						)
					end
		
					pcall(sendRemoteSilentHit)
				end
				local hitmarker = (tool:FindFirstChild("Hitmarker"))
				if hitmarker and hitmarker:IsA("BindableEvent") then
					hitmarker:Fire(target)
				end
			end
		end

		visualizeEvent.Event:Connect(onSilentVisualize)
	end
	local silentAimControls = legitTab:Section({ Name = "Silent Aim", Side = "Left" })
	local enableSilentAimToggle = { Name = "Enable Silent Aim", Flag = "SAEnabled", Default = false }

	function enableSilentAimToggle.Callback(enabled)
		if enabled and silentAim.Method == "Raycast" and not hookmetamethod then
			local data = UILibNotifications
			local warningData = {
				Name = "Silent Aim: Raycast method requires hookmetamethod which your executor doesn't support. Switch to Remote.",
				LifeTime = 5
			}
			data:Create(warningData)
		end
		silentAim.Enabled = enabled
		if enabled then
			hookSilentRaycast()
		end
		if not enabled then
			silentAim.target = nil
		end
		local state = enabled and "enabled" or "disabled"
		notify("Silent Aim", state, 2)
	end

	silentAimControls:Toggle(enableSilentAimToggle)
	local silentMethodDropdown = { Name = "Method", Flag = "SAMethod" }
	local silentMethods = (table.create(2))
	silentMethods[1] = "Raycast"
	silentMethods[2] = "Remote"
	silentMethodDropdown.Options = silentMethods
	local defaultMethod = hookmetamethod
	defaultMethod = defaultMethod and "Raycast" or "Remote"
	silentMethodDropdown.Default = defaultMethod
	silentMethodDropdown.Multi = false

	function silentMethodDropdown.Callback(mode)
		silentAim.Method = mode
		if mode == "Raycast" and not hookmetamethod then
			local data = UILibNotifications
			local warningData = {
				Name = "Silent Aim: Raycast won't work on your executor, use Remote instead",
				LifeTime = 5
			}
			data:Create(warningData)
		end
		notify("Silent Aim", "Method: " .. mode, 2)
	end

	silentAimControls:Dropdown(silentMethodDropdown)
	local targetBoneDropdown = { Name = "Target Bone", Flag = "SATargetBone" }
	local targetBones = (table.create(7))
	targetBones[1] = "Random"
	targetBones[2] = "Head"
	targetBones[3] = "Torso"
	targetBones[4] = "Left Arm"
	targetBones[5] = "Right Arm"
	targetBones[6] = "Left Leg"
	targetBones[7] = "Right Leg"
	targetBoneDropdown.Options = targetBones
	targetBoneDropdown.Default = "Head"
	targetBoneDropdown.Multi = false

	function targetBoneDropdown.Callback(mode)
		if mode == "Random" then
			silentAim.RandomPart = true
		else
			silentAim.RandomPart = false
			silentAim.HitPart = mode
		end
	end

	silentAimControls:Dropdown(targetBoneDropdown)
	local switchDelaySlider = {
		Name = "Switch Delay",
		Flag = "SASwitchDelay",
		Min = 0,
		Max = 3000,
		Default = 0,
		Decimal = 1,
		Suffix = "ms"
	}

	function switchDelaySlider.Callback(value)
		silentAim.SwitchDelay = value / 1000
	end

	silentAimControls:Slider(switchDelaySlider)
	local silentFovSlider = {
		Name = "FOV",
		Flag = "SAFovRadius",
		Min = 1,
		Max = 600,
		Default = 40,
		Decimal = 1,
		Suffix = "\176"
	}

	function silentFovSlider.Callback(value)
		silentAim.FOVRadius = value
	end

	silentAimControls:Slider(silentFovSlider)
	local silentDistanceSlider = {
		Name = "Max Distance",
		Flag = "SAMaxDistance",
		Min = 0,
		Max = 4000,
		Default = 500,
		Decimal = 1,
		Suffix = "m"
	}

	function silentDistanceSlider.Callback(value)
		silentAim.MaxDistance = value
	end

	silentAimControls:Slider(silentDistanceSlider)
	local hitChanceSlider = {
		Name = "Hit Chance",
		Flag = "SAHitChance",
		Min = 1,
		Max = 100,
		Default = 45,
		Suffix = "%"
	}

	function hitChanceSlider.Callback(...)
		local result = ...
		silentAim.HitChance = (math.floor(result))
	end

	silentAimControls:Slider(hitChanceSlider)
	local showFOVCircleToggle = { Name = "Show FOV Circle", Flag = "SAShowFov", Default = false }

	function showFOVCircleToggle.Callback(enabled)
		silentAim.DrawFOV = enabled
	end

	local fovToggle = (silentAimControls:Toggle(showFOVCircleToggle))
	local silentFovColor = { Name = "FOV Color", Flag = "SAFovColor", Color = Color3.new(1, 1, 1), Alpha = 0 }

	function silentFovColor.Callback(color)
		silentAim.FOVColor = color
	end

	fovToggle:Colorpicker(silentFovColor)
	local wallCheckToggle = { Name = "Wall Check", Flag = "SAWallCheck", Default = false }

	function wallCheckToggle.Callback(enabled)
		silentAim.WallCheck = enabled
	end

	silentAimControls:Toggle(wallCheckToggle)
	local checkDownedToggle = { Name = "Check Downed", Flag = "SACheckDowned", Default = false }

	function checkDownedToggle.Callback(enabled)
		silentAim.CheckDown = enabled
	end

	silentAimControls:Toggle(checkDownedToggle)
	local silentDeadCheckToggle = { Name = "Dead Check", Flag = "SADeadCheck", Default = false }

	function silentDeadCheckToggle.Callback(enabled)
		silentAim.DeadCheck = enabled
	end

	silentAimControls:Toggle(silentDeadCheckToggle)
	local silentForceFieldToggle = { Name = "Force Shield Check", Flag = "SAFFCheck", Default = false }

	function silentForceFieldToggle.Callback(enabled)
		silentAim.CheckForceShield = enabled
	end

	silentAimControls:Toggle(silentForceFieldToggle)
	local checkFriendlyToggle = { Name = "Check Friendly", Flag = "SACheckFriendly", Default = false }

	function checkFriendlyToggle.Callback(enabled)
		silentAim.CheckFriendly = enabled
	end

	silentAimControls:Toggle(checkFriendlyToggle)
	local adjustmentControls = legitTab:Section({ Name = "Gun Adjustment", Side = "Left" })
	local gunRecoil = {
		Enabled = false,
		Mode = "No Recoil",
		ReducePct = 100,
		weapons = {},
		originals = {},
		connections = {},
		CFHook = nil
	}

	local function scanWeapons()
		gunRecoil.weapons = {}
		if not getgc then
			return
		end
		for _, item in pairs(getgc(true)) do
			if type(item) == "table" and rawget(item, "EquipTime") then
				table.insert(gunRecoil.weapons, item)
				if not gunRecoil.originals[item] then
					local originals = gunRecoil.originals
					local data = {
						Recoil = item.Recoil,
						CameraRecoilingEnabled = item.CameraRecoilingEnabled,
						AngleX_Min = item.AngleX_Min,
						AngleX_Max = item.AngleX_Max,
						AngleY_Min = item.AngleY_Min,
						AngleY_Max = item.AngleY_Max,
						AngleZ_Min = item.AngleZ_Min,
						AngleZ_Max = item.AngleZ_Max,
						Spread = item.Spread
					}
					originals[item] = data
				end
			end
		end
	end

	local function applyRecoil()
		scanWeapons()
		for _, weaponConfig in ipairs(gunRecoil.weapons) do
			pcall(function()
				if gunRecoil.Mode == "No Recoil" then
					weaponConfig.Recoil = 0
					weaponConfig.CameraRecoilingEnabled = false
					weaponConfig.AngleX_Min = 0
					weaponConfig.AngleX_Max = 0
					weaponConfig.AngleY_Min = 0
					weaponConfig.AngleY_Max = 0
					weaponConfig.AngleZ_Min = 0
					weaponConfig.AngleZ_Max = 0
					weaponConfig.Spread = 0
				elseif gunRecoil.Mode == "Reduce Recoil" then
					local original = gunRecoil.originals[weaponConfig]
					if original then
						local multiplier = (100 - gunRecoil.ReducePct) / 100
						weaponConfig.Recoil = (original.Recoil or 0) * multiplier
						weaponConfig.AngleX_Min = (original.AngleX_Min or 0) * multiplier
						weaponConfig.AngleX_Max = (original.AngleX_Max or 0) * multiplier
						weaponConfig.AngleY_Min = (original.AngleY_Min or 0) * multiplier
						weaponConfig.AngleY_Max = (original.AngleY_Max or 0) * multiplier
						weaponConfig.AngleZ_Min = (original.AngleZ_Min or 0) * multiplier
						weaponConfig.AngleZ_Max = (original.AngleZ_Max or 0) * multiplier
						weaponConfig.Spread = (original.Spread or 0) * multiplier
						weaponConfig.CameraRecoilingEnabled = multiplier > 0.01
					end
				end
			end)
		end
	end

	local function restoreRecoil()
		for weaponConfig, original in pairs(gunRecoil.originals) do
			pcall(function()
				weaponConfig.Recoil = original.Recoil
				weaponConfig.CameraRecoilingEnabled = original.CameraRecoilingEnabled
				weaponConfig.AngleX_Min = original.AngleX_Min
				weaponConfig.AngleX_Max = original.AngleX_Max
				weaponConfig.AngleY_Min = original.AngleY_Min
				weaponConfig.AngleY_Max = original.AngleY_Max
				weaponConfig.AngleZ_Min = original.AngleZ_Min
				weaponConfig.AngleZ_Max = original.AngleZ_Max
				weaponConfig.Spread = original.Spread
			end)
		end
	end

	local function watchGun(character)
		for _, child in ipairs(character:GetChildren()) do
			if child:IsA("Tool") and gunRecoil.Enabled then
				task.wait(0.15)
				applyRecoil()
			end
		end

		local function onGunChildAdded(...)
			local child = ...
			if child:IsA("Tool") and gunRecoil.Enabled then
				task.wait(0.15)
				applyRecoil()
			end
		end

		table.insert(gunRecoil.connections, character.ChildAdded:Connect(onGunChildAdded))
		local humanoid = (character:WaitForChild("Humanoid", 3))
		if humanoid then
			local function onGunDied()
				if gunRecoil.Enabled then
					task.wait(2)
					applyRecoil()
				end
			end

			table.insert(gunRecoil.connections, humanoid.Died:Connect(onGunDied))
		end
	end

	local function onGunCharacterAdded(character)
		task.wait(0.5)
		watchGun(character)
	end

	table.insert(gunRecoil.connections, LocalPlayer.CharacterAdded:Connect(onGunCharacterAdded))
	if LocalPlayer.Character then
		watchGun(LocalPlayer.Character)
	end

	local function hookRecoil()
		if gunRecoil.CFHook then
			return
		end
		if not (hookmetamethod and checkcaller) then
			return
		end
		local hookMeta = hookmetamethod

		local function recoilHook(object, property, value)
			if checkcaller() then
				return gunRecoil.CFHook(object, property, value)
			end
			if gunRecoil.Enabled and gunRecoil.Mode == "No Recoil" and object == CurrentCamera and
				(property == "CoordinateFrame" or property == "coordinateFrame") then
				return gunRecoil.CFHook(object, property, CurrentCamera.CFrame)
			end
			return gunRecoil.CFHook(object, property, value)
		end

		gunRecoil.CFHook = (hookMeta(game, "__newindex", newcclosure(recoilHook)))
	end

	local recoilControls = legitTab:Section({ Name = "Reduce Settings", Side = "Left" })
	recoilControls.Items.Section.Visible = false
	local noRecoilToggle = { Name = "No Recoil", Flag = "GunNoRecoil", Default = false }

	function noRecoilToggle.Callback(enabled)
		gunRecoil.Enabled = enabled
		if enabled then
			applyRecoil()
			if gunRecoil.Mode == "No Recoil" then
				hookRecoil()
			end
		else
			restoreRecoil()
		end
	end

	adjustmentControls:Toggle(noRecoilToggle)
	local modeDropdown = { Name = "Mode", Flag = "GunNoRecoilMode" }
	local recoilModes = (table.create(2))
	recoilModes[1] = "No Recoil"
	recoilModes[2] = "Reduce Recoil"
	modeDropdown.Options = recoilModes
	modeDropdown.Default = "No Recoil"
	modeDropdown.Multi = false

	function modeDropdown.Callback(mode)
		gunRecoil.Mode = mode
		recoilControls.Items.Section.Visible = mode == "Reduce Recoil"
		if gunRecoil.Enabled then
			applyRecoil()
		end
		if mode == "No Recoil" then
			hookRecoil()
		end
	end

	adjustmentControls:Dropdown(modeDropdown)
	local reduceSlider = {
		Name = "Reduce %",
		Flag = "GunReducePct",
		Min = 0,
		Max = 100,
		Default = 100,
		Decimal = 1,
		Suffix = "%"
	}

	function reduceSlider.Callback(value)
		gunRecoil.ReducePct = value
		if gunRecoil.Enabled and gunRecoil.Mode == "Reduce Recoil" then
			applyRecoil()
		end
	end

	recoilControls:Slider(reduceSlider)
	local enableBulletBeamToggle = { Name = "Enable Bullet Beam", Flag = "BulletBeamToggle", Default = false }

	function enableBulletBeamToggle.Callback(enabled)
		setTracers(enabled)
	end

	local tracerToggle = (tracerSection:Toggle(enableBulletBeamToggle))
	local beamColor = {
		Name = "Beam Color",
		Flag = "BBColor",
		Color = Color3.fromRGB(230, 160, 70),
		Alpha = 0.7
	}

	function beamColor.Callback(color, alpha)
		tracers.Col = color
		if alpha then
			tracers.Trans = alpha
		end
	end

	tracerToggle:Colorpicker(beamColor)
	local textureDropdown = { Name = "Texture", Flag = "BBTexture" }
	local tracerTextures = (table.create(7))
	tracerTextures[1] = "Obelus"
	tracerTextures[2] = "Lightning"
	tracerTextures[3] = "DNA"
	tracerTextures[4] = "Straight"
	tracerTextures[5] = "Taser"
	tracerTextures[6] = "Edge"
	tracerTextures[7] = "Energy"
	textureDropdown.Options = tracerTextures
	textureDropdown.Default = "DNA"
	textureDropdown.Multi = false

	function textureDropdown.Callback(mode)
		tracers.CurTex = mode
	end

	tracerSection:Dropdown(textureDropdown)
	local typeDropdown = { Name = "Type", Flag = "BBType" }
	local beam = (table.create(3))
	beam[1] = "Beam"
	beam[2] = "Line"
	beam[3] = "Part"
	typeDropdown.Options = beam
	typeDropdown.Default = "Beam"
	typeDropdown.Multi = false

	function typeDropdown.Callback(mode)
		tracers.Type = mode
	end

	tracerSection:Dropdown(typeDropdown)
	local thicknessSlider = {
		Name = "Thickness",
		Flag = "BBThickness",
		Min = 0.01,
		Max = 5,
		Default = 0.1,
		Decimal = 0.01,
		Suffix = ""
	}

	function thicknessSlider.Callback(value)
		tracers.Thick = value
	end

	tracerSection:Slider(thicknessSlider)
	local lifetimeSlider = {
		Name = "Lifetime",
		Flag = "BBLife",
		Min = 0.1,
		Max = 10,
		Default = 2,
		Decimal = 0.1,
		Suffix = "s"
	}

	function lifetimeSlider.Callback(value)
		tracers.Life = value
	end

	tracerSection:Slider(lifetimeSlider)
	local transparencySlider = {
		Name = "Transparency",
		Flag = "BBTransparency",
		Min = 0,
		Max = 1,
		Default = 0.7,
		Decimal = 0.01,
		Suffix = ""
	}

	function transparencySlider.Callback(...)
		local list = ...
		tracers.Trans = list
	end

	tracerSection:Slider(transparencySlider)
	local materialPartDropdown = { Name = "Material (Part)", Flag = "BBPartMaterial" }
	local tracerMaterials = (table.create(4))
	tracerMaterials[1] = "ForceField"
	tracerMaterials[2] = "Neon"
	tracerMaterials[3] = "SmoothPlastic"
	tracerMaterials[4] = "Glass"
	materialPartDropdown.Options = tracerMaterials
	materialPartDropdown.Default = "ForceField"
	materialPartDropdown.Multi = false

	function materialPartDropdown.Callback(mode)
		tracers.Mat = mode
	end

	tracerSection:Dropdown(materialPartDropdown)
	local smoothFadeToggle = { Name = "Smooth Fade", Flag = "BBSmoothFade", Default = false }

	function smoothFadeToggle.Callback(enabled)
		tracers.SmoothFade = enabled
	end

	tracerSection:Toggle(smoothFadeToggle)
	local fadeSpeedSlider = { Name = "Fade Speed", Flag = "BBFadeSpeed", Min = 0.1, Max = 5, Default = 1, Decimal = 1, Suffix = "s" }

	function fadeSpeedSlider.Callback(value)
		local number = (tonumber(value))
		if not number then
			number = 1
		end
		tracers.FadeSpeed = number
	end

	tracerSection:Slider(fadeSpeedSlider)
	local localControls = worldTab:Section({ Name = "Local", Side = "Right" })
	local cameraSettings = {
		CustomFovEnabled = false,
		CustomFovValue = 90,
		DisableOnAim = true,
		SmoothTransition = true,
		Smoothness = 10,
		ZoomEnabled = false,
		ZoomMultiplier = 1,
		_zoomActive = false,
		_aimDownConn = nil,
		_currentInternalFov = 70,
		_isForcing = false,
		_savedGameFov = 70
	}

	local function startFovLoop()
		if cameraSettings._aimDownConn then
			return
		end
		cameraSettings._currentInternalFov = CurrentCamera.FieldOfView
		cameraSettings._aimDownConn = RunService.RenderStepped:Connect(function(deltaTime)
			local targetFov
			local shouldForce = false
			if cameraSettings._zoomActive then
				targetFov = 20 / cameraSettings.ZoomMultiplier
				shouldForce = true
			elseif cameraSettings.CustomFovEnabled then
				local aimingDownSights = false
				if cameraSettings.DisableOnAim then
					local character = LocalPlayer.Character
					local tool = character and character:FindFirstChildOfClass("Tool")
					local values = tool and tool:FindFirstChild("Values")
					local aimDown = values and values:FindFirstChild("AimDown")
					aimingDownSights = aimDown and aimDown.Value == true or false
				end
				if not aimingDownSights then
					targetFov = cameraSettings.CustomFovValue
					shouldForce = true
				end
			end
	
			if shouldForce then
				if not cameraSettings._isForcing then
					cameraSettings._savedGameFov = CurrentCamera.FieldOfView
					cameraSettings._isForcing = true
				end
			else
				local character = LocalPlayer.Character
				local tool = character and character:FindFirstChildOfClass("Tool")
				local values = tool and tool:FindFirstChild("Values")
				local aimDown = values and values:FindFirstChild("AimDown")
				if aimDown and aimDown.Value == true then
					cameraSettings._isForcing = false
					cameraSettings._currentInternalFov = CurrentCamera.FieldOfView
					return
				end
				if not cameraSettings._isForcing then
					cameraSettings._currentInternalFov = CurrentCamera.FieldOfView
					return
				end
				if math.abs(cameraSettings._currentInternalFov - cameraSettings._savedGameFov) <= 0.5 then
					cameraSettings._isForcing = false
					cameraSettings._currentInternalFov = CurrentCamera.FieldOfView
					return
				end
				targetFov = cameraSettings._savedGameFov
			end
	
			if targetFov then
				if cameraSettings.SmoothTransition then
					local speed = math.clamp(21 - cameraSettings.Smoothness, 1, 20)
					local difference = targetFov - cameraSettings._currentInternalFov
					if math.abs(difference) > 0.05 then
						cameraSettings._currentInternalFov += difference * math.min(deltaTime * speed * 1.5, 1)
					else
						cameraSettings._currentInternalFov = targetFov
					end
				else
					cameraSettings._currentInternalFov = targetFov
				end
				CurrentCamera.FieldOfView = cameraSettings._currentInternalFov
			end
		end)
	end

	local function setCustomFov(enabled)
		cameraSettings.CustomFovEnabled = enabled
		startFovLoop()
	end

	local function setZoom(active)
		cameraSettings._zoomActive = active
		startFovLoop()
	end
	local customCameraFOVToggle = { Name = "Custom Camera FOV", Flag = "LocalCustomFov", Default = false }

	function customCameraFOVToggle.Callback(...)
		local result = ...
		setCustomFov(result)
	end

	localControls:Toggle(customCameraFOVToggle)
	local disableOnAimToggle = { Name = "Disable On Aim", Flag = "LocalFovDisableOnAim", Default = false }

	function disableOnAimToggle.Callback(enabled)
		cameraSettings.DisableOnAim = enabled
	end

	localControls:Toggle(disableOnAimToggle)
	local smoothFOVTransitionToggle = { Name = "Smooth FOV Transition", Flag = "LocalFovSmooth", Default = false }

	function smoothFOVTransitionToggle.Callback(enabled)
		cameraSettings.SmoothTransition = enabled
	end

	localControls:Toggle(smoothFOVTransitionToggle)
	local transitionSpeedSlider = {
		Name = "Transition Speed",
		Flag = "LocalFovSmoothnessValue",
		Min = 1,
		Max = 20,
		Default = 10,
		Decimal = 1
	}

	function transitionSpeedSlider.Callback(value)
		cameraSettings.Smoothness = value
	end

	localControls:Slider(transitionSpeedSlider)
	local cameraFovSlider = {
		Name = "FOV",
		Flag = "LocalFovValue",
		Min = 50,
		Max = 120,
		Default = 90,
		Decimal = 1,
		Suffix = "\176"
	}

	function cameraFovSlider.Callback(value)
		cameraSettings.CustomFovValue = value
	end

	localControls:Slider(cameraFovSlider)
	local zoomToggle = { Name = "Zoom", Flag = "LocalZoom", Default = false }

	function zoomToggle.Callback(enabled)
		setZoom(enabled)
	end

	local zoomControl = localControls:Toggle(zoomToggle)
	local zoomKeyKeybind = { Flag = "LocalZoomKey", Default = false, Mode = "Hold" }

	function zoomKeyKeybind.Callback(active)
		zoomControl.Set(active)
	end

	zoomControl:Keybind(zoomKeyKeybind)
	local zoomMultiplierSlider = {
		Name = "Zoom Multiplier",
		Flag = "LocalZoomMultiplier",
		Min = 1,
		Max = 20,
		Default = 1,
		Decimal = 0.1,
		Suffix = "x"
	}

	function zoomMultiplierSlider.Callback(value)
		cameraSettings.ZoomMultiplier = value
	end

	localControls:Slider(zoomMultiplierSlider)

	local function onCharacterAdded()
		task.wait(1)
		startFovLoop()
	end

	LocalPlayer.CharacterAdded:Connect(onCharacterAdded)

	local function setupViewModel()
		local section = worldTab:Section({ Name = "Custom ViewModel", Side = "Right" })
		local viewModel = {
			Enabled = false,
			SelectedState = "Default",
			Speed = 0.3,
			States = {
				Default = { X = 0, Y = 0, Z = 0, Pitch = 0, Yaw = 0, Roll = 0 },
				Aiming = { X = 0, Y = 0, Z = 0, Pitch = 0, Yaw = 0, Roll = 0 }
			},
			Current = { X = 0, Y = 0, Z = 0, Pitch = 0, Yaw = 0, Roll = 0 }
		}
		local controls = {}
		local savedPivot
	
		section:Toggle({
			Name = "Enable Custom ViewModel",
			Flag = "VM_Enabled",
			Default = false,
			Callback = function(enabled)
				viewModel.Enabled = enabled
			end
		})
	
		section:Dropdown({
			Name = "State",
			Flag = "VM_State",
			Options = { "Default", "Aiming" },
			Default = "Default",
			Multi = false,
			Callback = function(stateName)
				viewModel.SelectedState = stateName
				local state = viewModel.States[stateName]
				if controls.X then
					controls.X.Set(state.X)
					controls.Y.Set(state.Y)
					controls.Z.Set(state.Z)
					controls.Pitch.Set(state.Pitch)
					controls.Yaw.Set(state.Yaw)
					controls.Roll.Set(state.Roll)
				end
			end
		})
	
		local function addSlider(name, flag, min, max, decimal, key)
			controls[key] = section:Slider({
				Name = name,
				Flag = flag,
				Min = min,
				Max = max,
				Default = 0,
				Decimal = decimal,
				Callback = function(value)
					viewModel.States[viewModel.SelectedState][key] = value
				end
			})
		end
	
		addSlider("Offset X", "VM_X", -5, 5, 0.1, "X")
		addSlider("Offset Y", "VM_Y", -5, 5, 0.1, "Y")
		addSlider("Offset Z", "VM_Z", -5, 5, 0.1, "Z")
		addSlider("Pitch", "VM_Pitch", -180, 180, 1, "Pitch")
		addSlider("Yaw", "VM_Yaw", -180, 180, 1, "Yaw")
		addSlider("Roll", "VM_Roll", -180, 180, 1, "Roll")
	
		local function restoreViewModel()
			if savedPivot then
				local model = workspace.CurrentCamera:FindFirstChild("ViewModel")
				if model then
					model:PivotTo(savedPivot)
				end
				savedPivot = nil
			end
		end
	
		RunService:BindToRenderStep("Antigravity_ViewModel_Restore", 100, restoreViewModel)
	
		local function updateViewModel(deltaTime)
			if not viewModel.Enabled then
				savedPivot = nil
				return
			end
	
			local character = LocalPlayer.Character
			local equipped = character and character:FindFirstChildOfClass("Tool")
			local aimDown = equipped and equipped:FindFirstChild("Values")
			aimDown = aimDown and aimDown:FindFirstChild("AimDown")
			local target = aimDown and aimDown.Value and viewModel.States.Aiming or viewModel.States.Default
			local blend = viewModel.Speed > 0 and 1 - math.pow(0.001, deltaTime / viewModel.Speed) or 1
	
			for _, key in ipairs({ "X", "Y", "Z", "Pitch", "Yaw", "Roll" }) do
				viewModel.Current[key] += (target[key] - viewModel.Current[key]) * blend
			end
	
			local model = workspace.CurrentCamera:FindFirstChild("ViewModel")
			if not model then
				return
			end
	
			savedPivot = model:GetPivot()
			local cameraCFrame = workspace.CurrentCamera.CFrame
			local offset = CFrame.new(viewModel.Current.X, viewModel.Current.Y, viewModel.Current.Z) * CFrame.Angles(
				math.rad(viewModel.Current.Pitch),
				math.rad(viewModel.Current.Yaw),
				math.rad(viewModel.Current.Roll)
			)
			model:PivotTo(cameraCFrame * offset * cameraCFrame:ToObjectSpace(savedPivot))
		end
	
		RunService:BindToRenderStep("Antigravity_ViewModel_Custom", 3000, updateViewModel)
	end

	setupViewModel()

	local function setupPlayerEspControls()
		local playerEspSection = espControls
		local chamsControlsSection = chamsControls
		local data = playerEspSection
		local enableToggle = { Name = "Enable", Flag = "ESPEnabled", Default = false }
	
		function enableToggle.Callback(enabled)
			esp.Enabled = enabled
			if enabled then
				for _, data in espPlayers:GetPlayers() do
					if not (data == espPlayers.LocalPlayer or espController[data.Name]) then
						espController:create_object(data)
					end
				end
			end
			espController.refresh_elements()
		end
	
		data:Toggle(enableToggle)
		local soundData = playerEspSection
		local namesToggle = { Name = "Names", Flag = "ESPNames", Default = false }
	
		function namesToggle.Callback(enabled)
			esp.Names = enabled
			espController.refresh_elements()
		end
	
		local localColor = (soundData:Toggle(namesToggle))
		local nameColor = {
			Name = "Name Color",
			Flag = "ESPNameColor",
			Color = Color3.fromRGB(255, 255, 255),
			Alpha = 0
		}
	
		function nameColor.Callback(color)
			esp.Name_Color.Color = color
			espController.refresh_elements()
		end
	
		localColor:Colorpicker(nameColor)
		local list = playerEspSection
		local nameDisplayDropdown = { Name = "Name Display", Flag = "ESPNameMode" }
		local lines = (table.create(3))
		lines[1] = "Both"
		lines[2] = "DisplayName"
		lines[3] = "Username"
		nameDisplayDropdown.Options = lines
		nameDisplayDropdown.Default = "DisplayName"
		nameDisplayDropdown.Multi = false
	
		function nameDisplayDropdown.Callback(mode)
			esp.Name_Mode = mode
			espController.refresh_elements()
		end
	
		list:Dropdown(nameDisplayDropdown)
		local effectData = playerEspSection
		local boxesToggle = { Name = "Boxes", Flag = "ESPNames", Default = false }
	
		function boxesToggle.Callback(enabled)
			esp.Boxes = enabled
			espController.refresh_elements()
		end
	
		local fogColorValue = (effectData:Toggle(boxesToggle))
		local boxColor = {
			Name = "Box Color",
			Flag = "ESPBoxColor",
			Color = Color3.fromRGB(255, 255, 255),
			Alpha = 0
		}
	
		function boxColor.Callback(color)
			esp.Box_Color.Color = color
			espController.refresh_elements()
		end
	
		fogColorValue:Colorpicker(boxColor)
		local worldData = playerEspSection
		local boxGradientToggle = { Name = "Box Gradient", Flag = "ESPBoxGradient", Default = false }
	
		function boxGradientToggle.Callback(enabled)
			esp.Box_Gradient = enabled
			espController.refresh_elements()
		end
	
		local ambientColorValue = (worldData:Toggle(boxGradientToggle))
		local boxGradientColor = {
			Name = "Box Gradient Color",
			Flag = "ESPBoxGradientColor",
			Color = Color3.fromRGB(128, 128, 128),
			Alpha = 0
		}
	
		function boxGradientColor.Callback(color)
			esp.Box_Gradient_Color.Color = color
			espController.refresh_elements()
		end
	
		ambientColorValue:Colorpicker(boxGradientColor)
		local drawings = playerEspSection
		local boxTypeDropdown = { Name = "Box Type", Flag = "ESPBoxType" }
		local results = (table.create(2))
		results[1] = "Corner"
		results[2] = "Normal"
		boxTypeDropdown.Options = results
		boxTypeDropdown.Default = "Normal"
		boxTypeDropdown.Multi = false
	
		function boxTypeDropdown.Callback(mode)
			esp.Box_Type = mode
			espController.refresh_elements()
		end
	
		drawings:Dropdown(boxTypeDropdown)
		local screenData = chamsControlsSection
		local enabledToggle = { Name = "Enabled", Flag = "ChamsAllEnabled", Default = false }
	
		function enabledToggle.Callback(enabled)
			chams.MasterEnabled = enabled
			visibleChams.MasterEnabled = enabled
			if enabled and (chams.Enabled or visibleChams.Enabled) then
				startBoxChamsLoop()
			end
			if enabled and (highlightChams.Enabled or visibleHighlightChams.Enabled) then
				startHighlightLoop()
			end
		end
	
		screenData:Toggle(enabledToggle)
		local characterData = chamsControlsSection
		local chamsToggle = { Name = "Chams", Flag = "ChamsEnabled", Default = false }
	
		function chamsToggle.Callback(enabled)
			chams.Enabled = enabled
			if enabled then
				refreshChams()
				startBoxChamsLoop()
			else
				clearChams()
				if not visibleChams.Enabled then
					stopBoxChamsLoop()
				end
			end
		end
	
		local glowColor = (characterData:Toggle(chamsToggle))
		local color = {
			Name = "Chams Color",
			Flag = "ChamsColor",
			Color = Color3.fromRGB(255, 255, 255),
			Alpha = 0.3
		}
	
		function color.Callback(baseColor, value)
			chams.TargetColor = baseColor
			chams.TargetAlpha = value
			if not chams.Enabled then
				chams.Color = baseColor
				chams.Alpha = value
			end
		end
	
		glowColor:Colorpicker(color)
		local weaponData = chamsControlsSection
		local glowToggle = { Name = "Chams Glow", Flag = "ChamsGlowEnabled", Default = false }
	
		function glowToggle.Callback(enabled)
			chams.GlowEnabled = enabled
			if enabled then
				refreshChams()
			end
		end
	
		weaponData:Toggle(glowToggle)
		local partData = chamsControlsSection
		local glowSizeSlider = {
			Name = "Chams Glow Size",
			Flag = "ChamsGlowSize",
			Min = 1,
			Max = 2.5,
			Default = 1.75,
			Decimal = 0.01
		}
	
		function glowSizeSlider.Callback(value)
			chams.GlowSize = value
		end
	
		partData:Slider(glowSizeSlider)
		local modelData = chamsControlsSection
		local shadingToggle = { Name = "Chams Shading", Flag = "ChamsShadingEnabled", Default = false }
	
		function shadingToggle.Callback(enabled)
			chams.ShadingEnabled = enabled
	
			local function applyChamsShading()
				if setfflag then
					local setFlag = setfflag
					local True = enabled
					if True then
						True = "True"
					end
					setFlag("AdornShadingAPI", True)
				end
			end
	
			pcall(applyChamsShading)
		end
	
		modelData:Toggle(shadingToggle)
		local targets = chamsControlsSection
		local inlineShadeDropdown = { Name = "Chams Inline Shade", Flag = "ChamsInlineShade" }
		local tools = (table.create(3))
		tools[1] = "Default"
		tools[2] = "XRay"
		tools[3] = "XRayShaded"
		inlineShadeDropdown.Options = tools
		inlineShadeDropdown.Default = "Default"
	
		function inlineShadeDropdown.Callback(mode)
			chams.InlineShade = mode
		end
	
		targets:Dropdown(inlineShadeDropdown)
		local children = chamsControlsSection
		local outlineShadeDropdown = { Name = "Chams Outline Shade", Flag = "ChamsOutlineShade" }
		local records = (table.create(4))
		records[1] = "Default"
		records[2] = "Shaded"
		records[3] = "XRay"
		records[4] = "XRayShaded"
		outlineShadeDropdown.Options = records
		outlineShadeDropdown.Default = "Default"
	
		function outlineShadeDropdown.Callback(mode)
			chams.OutlineShade = mode
		end
	
		children:Dropdown(outlineShadeDropdown)
		local controlData = chamsControlsSection
		local visibleChamsToggle = { Name = "Visible Chams", Flag = "Chams2Enabled", Default = false }
	
		function visibleChamsToggle.Callback(enabled)
			visibleChams.Enabled = enabled
			if enabled then
				refreshVisibleChams()
				startBoxChamsLoop()
			else
				clearVisibleChams()
				if not chams.Enabled then
					stopBoxChamsLoop()
				end
			end
		end
	
		local chamColor = (controlData:Toggle(visibleChamsToggle))
		local visibleChamsColor = {
			Name = "Visible Chams Color",
			Flag = "Chams2Color",
			Color = Color3.fromRGB(255, 165, 0),
			Alpha = 0.3
		}
	
		function visibleChamsColor.Callback(color, value)
			visibleChams.TargetColor = color
			visibleChams.TargetAlpha = value
			if not visibleChams.Enabled then
				visibleChams.Color = color
				visibleChams.Alpha = value
			end
		end
	
		chamColor:Colorpicker(visibleChamsColor)
		local sectionData = chamsControlsSection
		local visibleChamsGlowToggle = { Name = "Visible Chams Glow", Flag = "Chams2GlowEnabled", Default = false }
	
		function visibleChamsGlowToggle.Callback(enabled)
			visibleChams.GlowEnabled = enabled
			if enabled then
				refreshVisibleChams()
			end
		end
	
		sectionData:Toggle(visibleChamsGlowToggle)
		local uiData = chamsControlsSection
		visibleChamsGlowToggle.Name = "Visible Chams Glow Size"
		visibleChamsGlowToggle.Flag = "Chams2GlowSize"
		visibleChamsGlowToggle.Min = 1
		visibleChamsGlowToggle.Max = 2.5
		visibleChamsGlowToggle.Default = 1.75
		visibleChamsGlowToggle.Decimal = 0.01
	
		function visibleChamsGlowToggle.Callback(enabled)
			visibleChams.GlowSize = enabled
		end
	
		uiData:Slider(visibleChamsGlowToggle)
		local renderData = chamsControlsSection
		local visibleChamsShadingToggle = {
			Name = "Visible Chams Shading",
			Flag = "Chams2ShadingEnabled",
			Default = false
		}
	
		function visibleChamsShadingToggle.Callback(enabled)
			visibleChams.ShadingEnabled = enabled
	
			local function applyVisibleChamsShading()
				if setfflag then
					local setFlag = setfflag
					local result = enabled
					result = result and "True" or "False"
					setFlag("AdornShadingAPI", result)
				end
			end
	
			pcall(applyVisibleChamsShading)
		end
	
		renderData:Toggle(visibleChamsShadingToggle)
		local choices = chamsControlsSection
		local visibleChamsInlineShadeDropdown = { Name = "Visible Chams Inline Shade", Flag = "Chams2InlineShade" }
		local segments = (table.create(2))
		segments[1] = "Default"
		segments[2] = "Shaded"
		visibleChamsInlineShadeDropdown.Options = segments
		visibleChamsInlineShadeDropdown.Default = "Default"
	
		function visibleChamsInlineShadeDropdown.Callback(mode)
			visibleChams.InlineShade = mode
		end
	
		choices:Dropdown(visibleChamsInlineShadeDropdown)
		local points = chamsControlsSection
		local visibleChamsOutlineShadeDropdown = { Name = "Visible Chams Outline Shade", Flag = "Chams2OutlineShade" }
		local connections = (table.create(2))
		connections[1] = "Default"
		connections[2] = "Shaded"
		visibleChamsOutlineShadeDropdown.Options = connections
		visibleChamsOutlineShadeDropdown.Default = "Default"
	
		function visibleChamsOutlineShadeDropdown.Callback(mode)
			visibleChams.OutlineShade = mode
		end
	
		points:Dropdown(visibleChamsOutlineShadeDropdown)
		local highlight = chamsControlsSection
		local highlightChamsToggle = { Name = "Highlight Chams", Flag = "HChamsEnabled", Default = false }
	
		function highlightChamsToggle.Callback(enabled)
			highlightChams.Enabled = enabled
			if enabled then
				if visibleHighlightChams.Enabled then
					local configFlags = ui.ConfigFlags
					if configFlags and configFlags.HChams2Enabled then
						configFlags.HChams2Enabled(false)
					end
				end
				refreshHighlights()
				startHighlightLoop()
			else
				clearHighlights()
			end
		end
	
		local beamColorValue = (highlight:Toggle(highlightChamsToggle))
		local fillColor = {
			Name = "Fill Color",
			Flag = "HChamsFillColor",
			Color = Color3.fromRGB(100, 255, 100),
			Alpha = 0.5
		}
	
		function fillColor.Callback(value, newValue)
			highlightChams.FillTarget = value
			highlightChams.FillColor = value
			if newValue ~= nil then
				highlightChams.FillTargetAlpha = newValue
				highlightChams.FillAlpha = newValue
			end
		end
	
		beamColorValue:Colorpicker(fillColor)
		local targetData = chamsControlsSection
		local outlineToggle = { Name = "Outline", Flag = "HChamsOutlineToggle", Default = false }
	
		function outlineToggle.Callback(enabled)
			if enabled then
				local _savedOutlineAlpha = highlightChams._savedOutlineAlpha
				if not _savedOutlineAlpha then
					_savedOutlineAlpha = 0
				end
				highlightChams.OutlineTargetAlpha = _savedOutlineAlpha
				highlightChams.OutlineAlpha = 0
			else
				highlightChams.OutlineTargetAlpha = 1
				highlightChams.OutlineAlpha = 1
			end
		end
	
		local brokenColor = (targetData:Toggle(outlineToggle))
		local outlineColor = {
			Name = "Outline Color",
			Flag = "HChamsOutlineColor",
			Color = Color3.fromRGB(255, 255, 255),
			Alpha = 0
		}
	
		function outlineColor.Callback(value, newValue)
			highlightChams.OutlineTarget = value
			highlightChams.OutlineColor = value
			if newValue ~= nil then
				highlightChams._savedOutlineAlpha = newValue
				if ui.Flags.HChamsOutlineToggle then
					highlightChams.OutlineTargetAlpha = newValue
					highlightChams.OutlineAlpha = newValue
				end
			end
		end
	
		brokenColor:Colorpicker(outlineColor)
		local visibleHighlightSection = chamsControlsSection
		local visibleHighlightChamsToggle = { Name = "Visible Highlight Chams", Flag = "HChams2Enabled", Default = false }
	
		function visibleHighlightChamsToggle.Callback(enabled)
			visibleHighlightChams.Enabled = enabled
			if enabled then
				if highlightChams.Enabled then
					local configFlags = ui.ConfigFlags
					if configFlags and configFlags.HChamsEnabled then
						configFlags.HChamsEnabled(false)
					end
				end
				refreshVisibleHighlights()
				startHighlightLoop()
			else
				clearVisibleHighlights()
			end
		end
	
		local safeColor = (visibleHighlightSection:Toggle(visibleHighlightChamsToggle))
		local visibleFillColor = {
			Name = "Fill Color",
			Flag = "HChams2FillColor",
			Color = Color3.fromRGB(255, 100, 100),
			Alpha = 0.5
		}
	
		function visibleFillColor.Callback(color, alpha)
			visibleHighlightChams.FillTarget = color
			visibleHighlightChams.FillColor = color
			if alpha ~= nil then
				visibleHighlightChams.FillTargetAlpha = alpha
				visibleHighlightChams.FillAlpha = alpha
			end
		end
	
		safeColor:Colorpicker(visibleFillColor)
		local sourceData = chamsControlsSection
		local visibleOutlineToggle = { Name = "Visible Outline", Flag = "HChams2OutlineToggle", Default = false }
	
		function visibleOutlineToggle.Callback(enabled)
			if enabled then
				local savedOutlineAlpha = visibleHighlightChams._savedOutlineAlpha or 0
				visibleHighlightChams.OutlineTargetAlpha = savedOutlineAlpha
				visibleHighlightChams.OutlineAlpha = savedOutlineAlpha
			else
				visibleHighlightChams.OutlineTargetAlpha = 1
				visibleHighlightChams.OutlineAlpha = 1
			end
		end
	
		local zoneColor = (sourceData:Toggle(visibleOutlineToggle))
		local visibleOutlineColor = {
			Name = "Outline Color",
			Flag = "HChams2OutlineColor",
			Color = Color3.fromRGB(255, 255, 255),
			Alpha = 0
		}
	
		function visibleOutlineColor.Callback(value, newValue)
			visibleHighlightChams.OutlineTarget = value
			visibleHighlightChams.OutlineColor = value
			if newValue then
				visibleHighlightChams._savedOutlineAlpha = newValue
				if ui.Flags.HChams2OutlineToggle then
					visibleHighlightChams.OutlineTargetAlpha = newValue
					visibleHighlightChams.OutlineAlpha = newValue
				end
			end
		end
	
		zoneColor:Colorpicker(visibleOutlineColor)
		local currentData = playerEspSection
		local healthbarToggle = { Name = "Healthbar", Flag = "ESPHealthbar", Default = false }
	
		function healthbarToggle.Callback(enabled)
			esp.Healthbar = enabled
			espController.refresh_elements()
		end
	
		local headColor = (currentData:Toggle(healthbarToggle))
		local healthHighColor = {
			Name = "Health High Color",
			Flag = "ESPHealthHigh",
			Color = Color3.fromRGB(0, 255, 0),
			Alpha = 0,
			LayoutOrder = 1
		}
	
		function healthHighColor.Callback(color)
			esp.Health_High.Color = color
			espController.refresh_elements()
		end
	
		headColor:Colorpicker(healthHighColor)
		local healthLowColor = {
			Name = "Health Low Color",
			Flag = "ESPHealthLow",
			Color = Color3.fromRGB(255, 0, 0),
			Alpha = 0,
			LayoutOrder = 2
		}
	
		function healthLowColor.Callback(color)
			esp.Health_Low.Color = color
			espController.refresh_elements()
		end
	
		headColor:Colorpicker(healthLowColor)
		local controls = playerEspSection
		local healthbarModeDropdown = { Name = "Healthbar Mode", Flag = "ESPHealthbarMode" }
		local parts = (table.create(3))
		parts[1] = "Static"
		parts[2] = "Dynamic"
		parts[3] = "Gradient"
		healthbarModeDropdown.Options = parts
		healthbarModeDropdown.Default = "Dynamic"
		healthbarModeDropdown.Multi = false
	
		function healthbarModeDropdown.Callback(mode)
			esp.Healthbar_Mode = mode
			espController.refresh_elements()
		end
	
		controls:Dropdown(healthbarModeDropdown)
		local savedData = playerEspSection
		local healthTextToggle = { Name = "Health Text", Flag = "ESPHealthText", Default = false }
	
		function healthTextToggle.Callback(enabled)
			esp.Health_Text = enabled
			espController.refresh_elements()
		end
	
		local boxColor = (savedData:Toggle(healthTextToggle))
		local healthTextColor = {
			Name = "Health Text Color",
			Flag = "ESPHealthTextColor",
			Color = Color3.fromRGB(0, 255, 0),
			Alpha = 0
		}
	
		function healthTextColor.Callback(color)
			esp.Health_Text_Color.Color = color
			espController.refresh_elements()
		end
	
		boxColor:Colorpicker(healthTextColor)
		local entryData = playerEspSection
		local armorBarToggle = { Name = "Armor Bar", Flag = "ESPArmorbar", Default = false }
	
		function armorBarToggle.Callback(enabled)
			esp.Armorbar = enabled
			espController.refresh_elements()
		end
	
		local nameColor = (entryData:Toggle(armorBarToggle))
		local armorHighColor = {
			Name = "Armor High Color",
			Flag = "ESPArmorHighColor",
			Color = Color3.fromRGB(100, 149, 237),
			Alpha = 0
		}
	
		function armorHighColor.Callback(color)
			esp.Armor_High.Color = color
			espController.refresh_elements()
		end
	
		nameColor:Colorpicker(armorHighColor)
		local armorLowColor = {
			Name = "Armor Low Color",
			Flag = "ESPArmorLowColor",
			Color = Color3.fromRGB(200, 80, 80),
			Alpha = 0
		}
	
		function armorLowColor.Callback(color)
			esp.Armor_Low.Color = color
			espController.refresh_elements()
		end
	
		nameColor:Colorpicker(armorLowColor)
		local players = playerEspSection
		local armorbarModeDropdown = { Name = "Armorbar Mode", Flag = "ESPArmorbarMode" }
		local entries = (table.create(3))
		entries[1] = "Static"
		entries[2] = "Dynamic"
		entries[3] = "Gradient"
		armorbarModeDropdown.Options = entries
		armorbarModeDropdown.Default = "Dynamic"
		armorbarModeDropdown.Multi = false
	
		function armorbarModeDropdown.Callback(mode)
			esp.Armorbar_Mode = mode
			espController.refresh_elements()
		end
	
		players:Dropdown(armorbarModeDropdown)
		local drawData = playerEspSection
		local armorTextToggle = { Name = "Armor Text", Flag = "ESPArmorText", Default = false }
	
		function armorTextToggle.Callback(enabled)
			esp.Armor_Text = enabled
			espController.refresh_elements()
		end
	
		local armorColor = (drawData:Toggle(armorTextToggle))
		local armorTextColor = {
			Name = "Armor Text Color",
			Flag = "ESPArmorTextColor",
			Color = Color3.fromRGB(100, 149, 237),
			Alpha = 0
		}
	
		function armorTextColor.Callback(color)
			esp.Armor_Text_Color.Color = color
			espController.refresh_elements()
		end
	
		armorColor:Colorpicker(armorTextColor)
		local objectData = playerEspSection
		local reloadBarToggle = { Name = "Reload Bar", Flag = "ESPReloadbar", Default = false }
	
		function reloadBarToggle.Callback(enabled)
			esp.Reloadbar = enabled
			espController.refresh_elements()
		end
	
		local healthColor = (objectData:Toggle(reloadBarToggle))
		local reloadColor = {
			Name = "Reload Color",
			Flag = "ESPReloadColor",
			Color = Color3.fromRGB(255, 255, 255),
			Alpha = 0
		}
	
		function reloadColor.Callback(color)
			esp.Reload_Color.Color = color
		end
	
		healthColor:Colorpicker(reloadColor)
		local playerData = playerEspSection
		local distanceToggle = { Name = "Distance", Flag = "ESPDistance", Default = false }
	
		function distanceToggle.Callback(enabled)
			esp.Distance = enabled
			espController.refresh_elements()
		end
	
		local hiddenColor = (playerData:Toggle(distanceToggle))
		local distanceColor = {
			Name = "Distance Color",
			Flag = "ESPDistanceColor",
			Color = Color3.fromRGB(255, 255, 255),
			Alpha = 0
		}
	
		function distanceColor.Callback(color)
			esp.Distance_Color.Color = color
			espController.refresh_elements()
		end
	
		hiddenColor:Colorpicker(distanceColor)
		local style = playerEspSection
		local distanceSlider = {
			Name = "Distance",
			Flag = "ESPMaxDistance",
			Min = 50,
			Max = 5000,
			Default = 1000,
			Decimal = 1,
			Suffix = "st"
		}
	
		function distanceSlider.Callback(value)
			esp.Max_Distance = value
		end
	
		style:Slider(distanceSlider)
		local layout = playerEspSection
		local limitESPFPSToggle = { Name = "Limit ESP FPS", Flag = "ESPLimitFPS", Default = false }
	
		function limitESPFPSToggle.Callback(enabled)
			esp.Limit_ESP_FPS = enabled
		end
	
		layout:Toggle(limitESPFPSToggle)
		local metadata = playerEspSection
		local fpsValueSlider = {
			Name = "ESP FPS Value",
			Flag = "ESPFPSValue",
			Min = 10,
			Max = 144,
			Default = 80
		}
	
		function fpsValueSlider.Callback(...)
			local result = ...
			esp.ESP_FPS_Value = result
		end
	
		metadata:Slider(fpsValueSlider)
		local profile = playerEspSection
		local smoothFadeOORToggle = { Name = "Smooth Fade OOR", Flag = "ESPSmoothFadeOOR", Default = false }
	
		function smoothFadeOORToggle.Callback(enabled)
			esp.Smooth_Fade_OOR = enabled
		end
	
		profile:Toggle(smoothFadeOORToggle)
		local snapshot = playerEspSection
		local smoothFadeDeadToggle = { Name = "Smooth Fade Dead", Flag = "ESPSmoothFadeDead", Default = false }
	
		function smoothFadeDeadToggle.Callback(enabled)
			esp.Smooth_Fade_Dead = enabled
		end
	
		snapshot:Toggle(smoothFadeDeadToggle)
		local cache = playerEspSection
		local skeletonToggle = { Name = "Skeleton", Flag = "ESPSkeleton", Default = false }
	
		function skeletonToggle.Callback(enabled)
			esp.Skeleton = enabled
		end
	
		local visibleColor = (cache:Toggle(skeletonToggle))
		local skeletonColor = {
			Name = "Skeleton Color",
			Flag = "ESPSkeletonColor",
			Color = Color3.fromRGB(255, 255, 255),
			Alpha = 0
		}
	
		function skeletonColor.Callback(color)
			esp.Skeleton_Color.Color = color
		end
	
		visibleColor:Colorpicker(skeletonColor)
		local values = playerEspSection
		local skeletonOutlineToggle = { Name = "Skeleton Outline", Flag = "ESPSkeletonOutline", Default = false }
	
		function skeletonOutlineToggle.Callback(enabled)
			esp.Skeleton_Outline = enabled
		end
	
		values:Toggle(skeletonOutlineToggle)
		local payload = playerEspSection
		local headdotToggle = { Name = "Headdot", Flag = "ESPHeaddot", Default = false }
	
		function headdotToggle.Callback(enabled)
			esp.Headdot = enabled
		end
	
		local displayColor = (payload:Toggle(headdotToggle))
		local headdotColor = {
			Name = "Headdot Color",
			Flag = "ESPHeaddotColor",
			Color = Color3.fromRGB(255, 255, 255),
			Alpha = 0
		}
	
		function headdotColor.Callback(color)
			esp.Headdot_Color = { Color = color }
			espController.refresh_elements()
		end
	
		displayColor:Colorpicker(headdotColor)
		local record = playerEspSection
		local headdotOutlineToggle = { Name = "Headdot Outline", Flag = "ESPHeaddotOutline", Default = false }
	
		function headdotOutlineToggle.Callback(enabled)
			esp.Headdot_Outline = enabled
		end
	
		record:Toggle(headdotOutlineToggle)
		local context = playerEspSection
		local headdotSizeSlider = {
			Name = "Headdot Size",
			Flag = "ESPHeaddotSize",
			Min = 0.1,
			Max = 5,
			Default = 1,
			Decimal = 1
		}
	
		function headdotSizeSlider.Callback(value)
			esp.Headdot_Size = value
		end
	
		context:Slider(headdotSizeSlider)
		local info = playerEspSection
		local weaponToggle = { Name = "Weapon", Flag = "ESPWeapon", Default = false }
	
		function weaponToggle.Callback(enabled)
			esp.Weapon = enabled
			espController.refresh_elements()
		end
	
		local targetColor = (info:Toggle(weaponToggle))
		local weaponColor = {
			Name = "Weapon Color",
			Flag = "ESPWeaponColor",
			Color = Color3.fromRGB(100, 149, 237),
			Alpha = 0
		}
	
		function weaponColor.Callback(color)
			esp.Weapon_Color.Color = color
			espController.refresh_elements()
		end
	
		targetColor:Colorpicker(weaponColor)
		local properties = playerEspSection
		local Label = properties.Label
		local enemyColorOptions = { Name = "Enemy Color" }
		local currentColor = (Label(properties, enemyColorOptions))
		local enemyColor = {
			Name = "Enemy Color",
			Flag = "ESPEnemyColor2",
			Color = fromRGB(255, 255, 255),
			Alpha = 0
		}
	
		function enemyColor.Callback(color)
			esp.Enemy_Color.Color = color
			espController.refresh_elements()
		end
	
		currentColor:Colorpicker(enemyColor)
		local friendlyLabel = playerEspSection:Label({ Name = "Friendly Color" })
		local friendlyColor = {
			Name = "Friendly Color",
			Flag = "ESPFriendlyColor2",
			Color = fromRGB(0, 200, 80),
			Alpha = 0
		}

		function friendlyColor.Callback(color)
			esp.Friendly_Color.Color = color
			espController.refresh_elements()
		end

		friendlyLabel:Colorpicker(friendlyColor)
		local crouchToggle = { Name = "Crouch", Flag = "ESPCrouching", Default = false }

		function crouchToggle.Callback(enabled)
			esp.Crouching = enabled
			espController.refresh_elements()
		end

		local crouchControl = playerEspSection:Toggle(crouchToggle)
		local crouchColor = {
			Name = "Crouch Color",
			Flag = "ESPCrouchColor",
			Color = Color3.fromRGB(255, 255, 255),
			Alpha = 0
		}

		function crouchColor.Callback(color)
			esp.Crouch_Color.Color = color
			espController.refresh_elements()
		end

		crouchControl:Colorpicker(crouchColor)

		local stateData = playerEspSection
		local downedToggle = { Name = "Downed", Flag = "ESPDowned", Default = false }
	
		function downedToggle.Callback(enabled)
			esp.Downed = enabled
			espController.refresh_elements()
		end
	
		local fillColor = (stateData:Toggle(downedToggle))
		local downedColor = {
			Name = "Downed Color",
			Flag = "ESPDownedColor",
			Color = Color3.fromRGB(255, 0, 0),
			Alpha = 0
		}
	
		function downedColor.Callback(color)
			esp.Downed_Color.Color = color
			espController.refresh_elements()
		end
	
		fillColor:Colorpicker(downedColor)
		local details = playerEspSection
		local forceFieldToggle = { Name = "ForceField", Flag = "ESPForceField", Default = false }
	
		function forceFieldToggle.Callback(enabled)
			esp.ForceField = enabled
			espController.refresh_elements()
		end
	
		local secondaryColor = (details:Toggle(forceFieldToggle))
		local forceFieldColor = {
			Name = "ForceField Color",
			Flag = "ESPForceFieldColor",
			Color = Color3.fromRGB(100, 149, 237),
			Alpha = 0
		}
	
		function forceFieldColor.Callback(color)
			esp.ForceField_Color.Color = color
			espController.refresh_elements()
		end
	
		secondaryColor:Colorpicker(forceFieldColor)
		local settings = playerEspSection
		local levelToggle = { Name = "Level", Flag = "ESPLevel", Default = false }
	
		function levelToggle.Callback(enabled)
			esp.Level = enabled
			espController.refresh_elements()
		end
	
		local primaryColor = (settings:Toggle(levelToggle))
		local levelColor = {
			Name = "Level Color",
			Flag = "ESPLevelColor",
			Color = Color3.fromRGB(255, 255, 255),
			Alpha = 0
		}
	
		function levelColor.Callback(color)
			esp.Level_Color.Color = color
			espController.refresh_elements()
		end
	
		primaryColor:Colorpicker(levelColor)
		local data = playerEspSection
		local combatZoneToggle = { Name = "Combat Zone", Flag = "ESPCombatZone", Default = false }
	
		function combatZoneToggle.Callback(enabled)
			esp.CombatZone = enabled
			if enabled and not getgenv().CurrentZones then
				getgenv().CurrentZones = {}
			end
			if enabled then
				if not getgenv()._cz_esp_conn then
					local events = (ReplicatedStorage:FindFirstChild("Events"))
					if events then
						events = (events:FindFirstChild("CombatZone"))
					end
					if events then
						local function onCombatZone(value, _, Unknown)
							if not Unknown then
								Unknown = "Unknown"
							end
							if value == "Leaving" then
								if getgenv().CurrentZones then
									getgenv().CurrentZones[Unknown] = nil
								end
							else
								local result = (getgenv())
								local current = getgenv().CurrentZones
								if not current then
									current = {}
								end
								result.CurrentZones = current
								getgenv().CurrentZones[Unknown] = (tick())
							end
						end
	
						getgenv()._cz_esp_conn = (events.OnClientEvent:Connect(onCombatZone))
					end
				end
			else
				if getgenv()._cz_esp_conn then
					getgenv()._cz_esp_conn:Disconnect()
					getgenv()._cz_esp_conn = nil
				end
				getgenv().CurrentZones = {}
			end
			espController.refresh_elements()
		end
	
		local baseColor = (data:Toggle(combatZoneToggle))
		local combatZoneColor = {
			Name = "Combat Zone Color",
			Flag = "ESPCombatZoneColor",
			Color = Color3.fromRGB(255, 80, 80),
			Alpha = 0
		}
	
		function combatZoneColor.Callback(color)
			esp.CombatZone_Color.Color = color
			espController.refresh_elements()
		end
	
		baseColor:Colorpicker(combatZoneColor)
		local items = playerEspSection
		local scaleTextByDistanceToggle = { Name = "Scale Text by Distance", Flag = "ESPScaleText", Default = false }
	
		function scaleTextByDistanceToggle.Callback(enabled)
			esp.ESPScaleText = enabled
			if not enabled then
				for _, player in ipairs(espPlayers:GetPlayers()) do
					local list = espController[player.Name]
					if list and list.objects then
						local options = (table.create(11))
						options[1] = "name"
						options[2] = "distance"
						options[3] = "weapon"
						options[4] = "health_text"
						options[5] = "armor_text"
						options[6] = "ff_text"
						options[7] = "downed_text"
						options[8] = "crouch_text"
						options[9] = "level_text"
						options[10] = "combat_zone_text"
						options[11] = "reload_text"
						for _, item in ipairs(options) do
							local result = list.objects[item]
							if result then
								result.TextSize = 10
							end
						end
					end
				end
			end
		end
	
		items:Toggle(scaleTextByDistanceToggle)
	end

	setupPlayerEspControls()

	local function setupSafeEsp()
		local list = visualsTab
		local safeSection = { Name = "Safe", Side = "Right" }
		local entries = (list:Section(safeSection))
		local items = { "SmallSafe", "MediumSafe", "Register" }
		local safeEntries = {}
		local renderConnection
		local addedConnection
		local removingConnection
	
		local function isSafeOrRegister(value)
			for _, item in ipairs(items) do
				if value:find(item) then
					return true
				end
			end
			return false
		end
	
		local function safeEspEnabledForName(name)
			if name:find("Register") then
				return safeEsp.RegEnabled
			end
			return safeEsp.SafeEnabled
		end
	
		local function safeEspEnabled()
			local result = safeEsp.SafeEnabled
			if not result then
				result = safeEsp.RegEnabled
			end
			return result
		end
	
		local function getSafePart(model)
			local parts = model:FindFirstChild("Parts")
			if parts then
				local part = parts:FindFirstChildWhichIsA("BasePart")
				if part then
					return part
				end
			end
			return model:FindFirstChildWhichIsA("BasePart")
		end
	
		local function isBrokenSafe(safe)
			local values = safe:FindFirstChild("Values")
			local brokenValue = values and values:FindFirstChild("Broken")
			return brokenValue ~= nil and brokenValue.Value == true
		end
	
		local function safeLabel(safe)
			local name = safe.Name
			if name:find("MediumSafe") then
				return "MedSafe"
			end
			if name:find("SmallSafe") then
				return "SmSafe"
			end
			if name:find("Register") then
				return "Reg"
			end
			return name:sub(1, 8)
		end
	
		function espController:box_solve_part(part)
	if not part then
		return nil, nil, nil, nil
	end
	local size = part.Size
	local partCFrame = part.CFrame
	local halfX = size.X / 2
	local halfY = size.Y / 2
	local halfZ = size.Z / 2
	local corners = {
		partCFrame * Vector3.new(halfX, halfY, halfZ),
		partCFrame * Vector3.new(-halfX, halfY, halfZ),
		partCFrame * Vector3.new(halfX, halfY, -halfZ),
		partCFrame * Vector3.new(-halfX, halfY, -halfZ),
		partCFrame * Vector3.new(halfX, -halfY, halfZ),
		partCFrame * Vector3.new(-halfX, -halfY, halfZ),
		partCFrame * Vector3.new(halfX, -halfY, -halfZ),
		partCFrame * Vector3.new(-halfX, -halfY, -halfZ)
	}
	local minX = math.huge
	local minY = math.huge
	local maxX = -math.huge
	local maxY = -math.huge
	local onScreen = false
	for _, corner in ipairs(corners) do
		local screenPosition, visible = self:get_screen_pos(corner)
		if visible then
			onScreen = true
			minX = math.min(minX, screenPosition.X)
			minY = math.min(minY, screenPosition.Y)
			maxX = math.max(maxX, screenPosition.X)
			maxY = math.max(maxY, screenPosition.Y)
		end
	end
	if not onScreen then
		return nil, nil, nil, nil
	end
	local boxSize = Vector2.new(
		math.max(math.floor(maxX - minX), 6),
		math.max(math.floor(maxY - minY), 6)
	)
	local boxPosition = Vector2.new(math.floor(minX), math.floor(minY))
	local distance = (part.Position - EspCamera.CFrame.Position).Magnitude
	return boxSize, boxPosition, true, distance
end
	
		local function addSafeEsp(value)
			if safeEntries[value] then
				return
			end
			local normalColor = safeEsp.NormalColor.Color
			local objects = {}
			local style = {
				Parent = espController.cache,
				Name = "\0",
				BackgroundTransparency = 1,
				Position = newUDim2(0, 0, 0, 0),
				BorderColor3 = fromRGB(0, 0, 0),
				Size = newUDim2(0, 0, 0, 0),
				BorderSizePixel = 0,
				BackgroundColor3 = fromRGB(255, 255, 255)
			}
			objects.holder = (espController:create("Frame", style))
			local info = {}
			local boxParent = safeEsp.boxParent
			boxParent = boxParent and objects.holder or espController.cache
			info.Parent = boxParent
			info.Name = "\0"
			info.BackgroundTransparency = 1
			info.Position = (newUDim2(0, 1, 0, 1))
			info.BorderColor3 = (fromRGB(0, 0, 0))
			info.Size = (newUDim2(1, -2, 1, -2))
			info.BorderSizePixel = 0
			info.BackgroundColor3 = (fromRGB(255, 255, 255))
			objects.box_handler = (espController:create("Frame", info))
			local config = {}
			local outlineParent = safeEsp.boxParent
			outlineParent = outlineParent and objects.holder or espController.cache
			config.Parent = outlineParent
			config.LineJoinMode = Enum.Miter
			objects.box_outline = (espController:create("UIStroke", config))
			local stateData = {
				Color = normalColor,
				LineJoinMode = Enum.LineJoinMode.Miter,
				Name = "\0",
				Parent = objects.box_handler
			}
			objects.box_color = (espController:create("UIStroke", stateData))
			local innerStyle = {
				Parent = objects.box_handler,
				Name = "\0",
				BackgroundTransparency = 1,
				Position = newUDim2(0, 1, 0, 1),
				BorderColor3 = fromRGB(0, 0, 0),
				Size = newUDim2(1, -2, 1, -2),
				BorderSizePixel = 0,
				BackgroundColor3 = fromRGB(255, 255, 255)
			}
			objects.box_inner = (espController:create("Frame", innerStyle))
			local details = { Parent = objects.box_inner, LineJoinMode = Enum.LineJoinMode.Miter }
			espController:create("UIStroke", details)
			local settings = { FontFace = fonts.main }
			local ShowName = safeEsp.ShowName
			ShowName = ShowName and objects.holder or espController.cache
			settings.Parent = ShowName
			settings.TextColor3 = safeEsp.NameColor.Color
			settings.BorderColor3 = (fromRGB(0, 0, 0))
			settings.Text = (safeLabel(value))
			settings.Name = "\0"
			settings.TextStrokeTransparency = 0
			settings.AnchorPoint = (newVector2(0, 1))
			settings.Size = (newUDim2(1, 0, 0, 0))
			settings.BackgroundTransparency = 1
			settings.Position = (newUDim2(0, 0, 0, -5))
			settings.BorderSizePixel = 0
			settings.AutomaticSize = Enum.AutomaticSize.Y
			settings.TextSize = 10
			objects.name = (espController:create("TextLabel", settings))
			local properties = {
				FontFace = fonts.main,
				TextColor3 = safeEsp.DistColor.Color,
				BorderColor3 = fromRGB(0, 0, 0),
				Text = ""
			}
			local ShowDist = safeEsp.ShowDist
			ShowDist = ShowDist and objects.holder or espController.cache
			properties.Parent = ShowDist
			properties.TextStrokeTransparency = 0
			properties.Name = "\0"
			properties.Size = (newUDim2(1, 0, 0, 0))
			properties.BackgroundTransparency = 1
			properties.Position = (newUDim2(0, 0, 1, 5))
			properties.BorderSizePixel = 0
			properties.AutomaticSize = Enum.AutomaticSize.Y
			properties.TextSize = 10
			objects.distance = (espController:create("TextLabel", properties))
			local brokenStyle = {
				FontFace = fonts.main,
				Parent = objects.holder,
				TextColor3 = fromRGB(255, 80, 80),
				BorderColor3 = fromRGB(0, 0, 0),
				Text = "[BROKEN]",
				Name = "\0",
				TextStrokeTransparency = 0,
				AnchorPoint = newVector2(0, 0),
				Size = newUDim2(1, 0, 0, 0),
				BackgroundTransparency = 1,
				Position = newUDim2(0, 0, 1, 15),
				BorderSizePixel = 0,
				AutomaticSize = Enum.AutomaticSize.Y,
				TextSize = 10,
				Visible = false
			}
			objects.broken = (espController:create("TextLabel", brokenStyle))
			local options = { objects = objects, part = getSafePart(value) }
			safeEntries[value] = options
		end
	
		local function removeSafeEsp(model)
			local entry = safeEntries[model]
			if not entry then
				return
			end
			local holder = entry.objects and entry.objects.holder
			if holder then
				pcall(function()
					holder:Destroy()
				end)
			end
			safeEntries[model] = nil
		end
	
		local function scanSafes()
			for _, descendant in ipairs(workspace:GetDescendants()) do
				if descendant:IsA("Model") and isSafeOrRegister(descendant.Name) and not safeEntries[descendant] then
					addSafeEsp(descendant)
				end
			end
		end
	
		local function refreshSafeEsp()
			for _, item in pairs(safeEntries) do
				local objects = item.objects
				local normalColor = safeEsp.NormalColor.Color
				objects.name.TextColor3 = safeEsp.NameColor.Color
				objects.distance.TextColor3 = safeEsp.DistColor.Color
				objects.box_color.Color = normalColor
				local nameLabel = objects.name
				local nameParent = safeEsp.ShowName
				nameParent = nameParent and objects.holder or espController.cache
				nameLabel.Parent = nameParent
				local distanceLabel = objects.distance
				local distanceParent = safeEsp.ShowDist
				distanceParent = distanceParent and objects.holder or espController.cache
				distanceLabel.Parent = distanceParent
				local boxFrame = objects.box_handler
				local boxParent = safeEsp.boxParent
				boxParent = boxParent and objects.holder or espController.cache
				boxFrame.Parent = boxParent
				local boxOutline = objects.box_outline
				local outlineParent = safeEsp.boxParent
				outlineParent = outlineParent and objects.holder or espController.cache
				boxOutline.Parent = outlineParent
			end
		end
	
		local function startSafeEsp()
			scanSafes()
	
			local function onSafeAdded(object)
				if object:IsA("Model") and isSafeOrRegister(object.Name) and not safeEntries[object] then
					task.spawn(addSafeEsp, object)
				end
			end
	
			addedConnection = (workspace.DescendantAdded:Connect(onSafeAdded))
	
			local function onSafeRemoving(value)
				if safeEntries[value] then
					removeSafeEsp(value)
				end
			end
	
			removingConnection = (workspace.DescendantRemoving:Connect(onSafeRemoving))
	
			local function updateSafeEsp()
				if not safeEspEnabled() then
					return
				end
				local localRoot = LocalPlayer.Character
				if localRoot then
					localRoot = (localRoot:FindFirstChild("HumanoidRootPart"))
				end
				local safeColor, distance
				for safe, entry in pairs(safeEntries) do
					if safe.Parent then
						local objects = entry.objects
						local holder = objects.holder
						if safeEspEnabledForName(safe.Name) then
							local part = entry.part
							if not part then
								part = getSafePart(safe)
							end
							entry.part = part
							if part then
								if localRoot then
									distance = (localRoot.Position - part.Position).Magnitude
								else
									distance = localRoot
								end
								if not distance then
									distance = 0
								end
								if safeEsp.MaxDist < distance then
									holder.Visible = false
								else
									local flag, position, data
									data, position, flag = espController:box_solve_part(part)
									if not flag then
										flag = false
									end
									if holder.Visible ~= flag then
										holder.Visible = flag
									end
									if flag then
										if holder.Parent ~= espController.screengui then
											holder.Parent = espController.screengui
										end
										holder.Position = (fromOffset(position.X, position.Y))
										holder.Size = (fromOffset(data.X, data.Y))
										local isBroken = isBrokenSafe(safe)
										local safeColor = isBroken and safeEsp.BrokenColor.Color or safeEsp.NormalColor.Color
										objects.name.TextColor3 = safeColor
										objects.box_color.Color = safeColor
										objects.broken.Visible = isBroken and safeEsp.ShowBroken
										objects.distance.Text = math.round(distance) .. "st"
									end
								end
							else
								holder.Visible = false
							end
						else
							holder.Visible = false
						end
					else
						removeSafeEsp(safe)
					end
				end
			end
	
			renderConnection = (espRunService.RenderStepped:Connect(updateSafeEsp))
		end
	
		local function stopSafeEsp()
			if renderConnection then
				renderConnection:Disconnect()
				renderConnection = nil
			end
			if addedConnection then
				addedConnection:Disconnect()
				addedConnection = nil
			end
			if removingConnection then
				removingConnection:Disconnect()
				removingConnection = nil
			end
			local models = {}
			for model in pairs(safeEntries) do
				models[#models + 1] = model
			end
			for _, model in ipairs(models) do
				removeSafeEsp(model)
			end
		end
	
		local function refreshSafeEspState()
			if safeEspEnabled() then
				if not renderConnection then
					startSafeEsp()
				end
			elseif renderConnection then
				stopSafeEsp()
			end
		end
		local safeToggle = { Name = "Safe", Flag = "SafeESPEnabled", Default = false }
	
		function safeToggle.Callback(enabled)
			safeEsp.SafeEnabled = enabled
			refreshSafeEspState()
		end
	
		entries:Toggle(safeToggle)
		local regToggle = { Name = "Reg", Flag = "RegESPEnabled", Default = false }
	
		function regToggle.Callback(enabled)
			safeEsp.RegEnabled = enabled
			refreshSafeEspState()
		end
	
		entries:Toggle(regToggle)
		local boxToggle = { Name = "Box", Flag = "SafeRegESPBox", Default = false }
	
		function boxToggle.Callback(enabled)
			safeEsp.boxParent = enabled
			for _, entry in pairs(safeEntries) do
				local objects = entry.objects
				local parent = enabled and objects.holder or espController.cache
				objects.box_handler.Parent = parent
				objects.box_outline.Parent = parent
			end
		end
	
		local color = (entries:Toggle(boxToggle))
		local boxColor = {
			Name = "Box Color",
			Flag = "SafeRegESPColor",
			Color = fromRGB(255, 255, 255),
			Alpha = 0
		}
	
		function boxColor.Callback(color)
			safeEsp.NormalColor.Color = color
			refreshSafeEsp()
		end
	
		color:Colorpicker(boxColor)
		local nameToggle = { Name = "Name", Flag = "SafeRegESPName", Default = false }
	
		function nameToggle.Callback(enabled)
			safeEsp.ShowName = enabled
			for _, entry in pairs(safeEntries) do
				entry.objects.name.Parent = enabled and entry.objects.holder or espController.cache
			end
		end
	
		local baseColor = (entries:Toggle(nameToggle))
		local nameColor = {
			Name = "Name Color",
			Flag = "SafeRegESPNameColor",
			Color = fromRGB(255, 255, 255),
			Alpha = 0
		}
	
		function nameColor.Callback(...)
			local color = ...
			safeEsp.NameColor.Color = color
			for _, item in pairs(safeEntries) do
				item.objects.name.TextColor3 = color
			end
		end
	
		baseColor:Colorpicker(nameColor)
		local distanceToggle = { Name = "Distance", Flag = "SafeRegESPDistToggle", Default = false }
	
		function distanceToggle.Callback(enabled)
			safeEsp.ShowDist = enabled
			for _, entry in pairs(safeEntries) do
				entry.objects.distance.Parent = enabled and entry.objects.holder or espController.cache
			end
		end
	
		local primaryColor = (entries:Toggle(distanceToggle))
		local distanceColor = {
			Name = "Distance Color",
			Flag = "SafeRegESPDistColor",
			Color = fromRGB(255, 255, 255),
			Alpha = 0
		}
	
		function distanceColor.Callback(color)
			safeEsp.DistColor.Color = color
			for _, item in pairs(safeEntries) do
				item.objects.distance.TextColor3 = color
			end
		end
	
		primaryColor:Colorpicker(distanceColor)
		local brokenTagToggle = { Name = "Broken Tag", Flag = "SafeRegESPBrokenToggle", Default = false }
	
		function brokenTagToggle.Callback(enabled)
			safeEsp.ShowBroken = enabled
		end
	
		local baseColor = (entries:Toggle(brokenTagToggle))
		local brokenColor = {
			Name = "Broken Color",
			Flag = "SafeRegESPBroken",
			Color = fromRGB(255, 0, 0),
			Alpha = 0
		}
	
		function brokenColor.Callback(color)
			safeEsp.BrokenColor.Color = color
		end
	
		baseColor:Colorpicker(brokenColor)
		local maxDistanceSlider = {
			Name = "Max Distance",
			Flag = "SafeRegESPMaxDist",
			Min = 50,
			Max = 2000,
			Default = 500,
			Decimal = 1,
			Suffix = "st"
		}
	
		function maxDistanceSlider.Callback(value)
			safeEsp.MaxDist = value
		end
	
		entries:Slider(maxDistanceSlider)
	end

	setupSafeEsp()

	local function setupWorldFeatures()
		local worldControls = worldTab:Section({ Name = "World", Side = "Left" })
		local visualFxControls = worldTab:Section({ Name = "Visual FX", Side = "Left" })

		local function setupGrenadeTrajectory()
			local grenadeControls = miscTab:Section({ Name = "Grenade Trajectory", Side = "Left" })
			if not game:IsLoaded() then
				game.Loaded:Wait()
			end
			local world = workspace
			local httpService = (game:GetService("HttpService"))
			game:GetService("PhysicsService")
			local character = LocalPlayer
			local GetMouse = (character:GetMouse())
			local grenadeConfig = {
				DEFAULT_THROW_SPEED = 150,
				EFFECTIVE_GRAVITY_SCALE = 0.55,
				DEFAULT_FUSE_TIME = 2.5,
				MAX_PREDICT_TIME = 6,
				UNTIL_SLOW_MAX_TIME = 8,
				SIMULATION_DT = 0.011111111111111112,
				MAX_BOUNCES = 6,
				MAX_POINTS = 220,
				MIN_SPEED = 1.25,
				BASE_MIN_RESTITUTION = 0.012,
				BASE_MAX_RESTITUTION = 0.24,
				BASE_MIN_TANGENT_DAMPING = 0.45,
				BASE_MAX_TANGENT_DAMPING = 0.92,
				LOW_SPEED_RESTITUTION_CUTOFF = 22,
				LOW_SPEED_RESTITUTION_MULT = 0.35,
				THROW_DELAY_SAFETY = 0.55,
				PREVIEW_UPDATE_INTERVAL = 0.03333333333333333,
				PREVIEW_COLOR = Color3.fromRGB(255, 60, 60),
				PREVIEW_TRANSPARENCY = 0.15,
				PREVIEW_THICKNESS = 0.11,
				FIRST_PERSON_START_OFFSET = 0.35,
				CAMERA_NEAR_CLIP_DISTANCE = 1.4,
				LIVE_COLOR = Color3.fromRGB(255, 170, 120),
				LIVE_TRANSPARENCY = 0.2,
				LIVE_THICKNESS = 0.1,
				LIVE_SAMPLE_DT = 0.016666666666666666,
				LIVE_TTL = 0.55,
				MAX_LIVE_TIME = 6,
				FLIGHT_MIN_START_SPEED = 8
			}

			local function makeGrenadeId(value)
				local function generateGuid()
					return httpService:GenerateGUID(false)
				end

				local result, success
				success, result = pcall(generateGuid)
				if success and type(result) == "string" then
					return string.format(
						"%s%s",
						value,
						string.sub(string.gsub(result, "%-", ""), 1, 12)
					)
				end
				return string.format("%s%d", value, math.random(100000, 999999))
			end

			local Debris = (world:FindFirstChild("Debris"))
			if not Debris then
				Debris = world
			end
			local runTag = makeGrenadeId("r_")
			for _, child in ipairs(Debris:GetChildren()) do
				if child:IsA("BasePart") and child:GetAttribute("gt_line") == true then
					child:Destroy()
				end
			end

			local function getLocalCharacter()
				return character.Character
			end

			local function getCharacterHead(character)
				if character then
					return character:FindFirstChild("Head")
				end
				return nil
			end

			local function getAimPoint()
				local vector = (rawget(_G, "GetMousePoint"))
				if type(vector) == "function" then
					local result, success
					success, result = pcall(vector)
					if success and typeof(result) == "Vector3" then
						return result
					end
				end
				if GetMouse and GetMouse.Hit then
					return GetMouse.Hit.Position
				end
				local camera = world.CurrentCamera
				if camera then
					return camera.CFrame.Position + camera.CFrame.LookVector * 500
				end
				return Vector3.zero
			end

			local function isThrowableTool(tool)
				if not (tool and tool:IsA("Tool")) then
					return false
				end
				local handle = tool:FindFirstChild("Handle")
				local rightGrip = tool:FindFirstChild("RightGrip")
				local hasPart = (handle and handle:IsA("BasePart")) or (rightGrip and rightGrip:IsA("BasePart"))
				if not hasPart then
					return false
				end
				local event = tool:FindFirstChild("Event")
				if not (event and event:IsA("RemoteEvent")) then
					return false
				end
				local pin = tool:FindFirstChild("PinPulled")
				if not (pin and pin:IsA("BoolValue")) then
					return false
				end
				return tool:FindFirstChild("AnimsFolder") ~= nil
			end

			local function getGripPart(tool)
				local handle = (tool:FindFirstChild("Handle"))
				if handle and handle:IsA("BasePart") then
					return handle
				end
				local rightGrip = (tool:FindFirstChild("RightGrip"))
				if rightGrip and rightGrip:IsA("BasePart") then
					return rightGrip
				end
				return nil
			end

			local function findServerScript(list)
				for _, child in ipairs(list:GetChildren()) do
					if child:IsA("Script") and
						string.find(string.lower(child.Name), "server", 1, true) then
						return child
					end
				end
				return nil
			end

			local function readScriptSource(value)
				if not value then
					return nil
				end
			
				local function getValue()
					return value.Source
				end
			
				local result, success
				success, result = pcall(getValue)
				if success then
					if type(result) == "string" and 0 < #result then
						return result
					end
				end
				return nil
			end

			local function parseGrenadeSettings(value)
				local data = {}
				local result = (string.find(value, "local Settings%s*=%s*{"))
				if not result then
					return data
				end
				local nextValue = (string.find(value, "{", result, true))
				if not nextValue then
					return data
				end
				local number = 0
				local response = nextValue - 1
				local foundEnd = false
				while true do
					response = response + 1
					if not (response <= #value) then
						break
					end
					local result = (string.sub(value, response, response))
					if result == "{" then
						number = number + 1
					elseif result == "}" then
						number = number - 1
						if number == 0 then
							foundEnd = true
							break
						end
					end
				end
				if not foundEnd then
					response = nil
				end
				if not response then
					return data
				end
				local candidate = (string.sub(value, nextValue + 1, response - 1))
				for output, selected in string.gmatch(candidate, "([%a_][%w_]*)%s*=%s*([^;\n,]+)") do
					local found = (string.gsub(selected, "%-%-.*", ""))
					local current = (string.gsub(found, "%s+", ""))
					local result = (tonumber(current))
					if result then
						data[output] = result
					end
				end
				return data
			end

			local function resolveSettingValue(value, newValue)
				if not value then
					return nil
				end
			
				local function replaceSettingReference(value)
					local result = newValue[value]
					result = result and tostring(result) or "0"
					return result
				end
			
				local result = (string.gsub(value, "Settings%.([%a_][%w_]*)", replaceSettingReference))
				local response = (string.gsub(result, "%s+", ""))
				if response == "" then
					return nil
				end
				local candidate = (tonumber(response))
				if candidate then
					return candidate
				end
				local found, output, selected
				selected, output, found = string.match(response, "^(%-?[%d%.]+)([%+%-%*/])(%-?[%d%.]+)$")
				local current = (tonumber(selected))
				local result = (tonumber(found))
				if not (current and result and output) then
					return nil
				end
				if output == "+" then
					return current + result
				end
				if output == "-" then
					return current - result
				end
				if output == "*" then
					return current * result
				end
				if output ~= "/" then
					return nil
				end
				local flag
				flag = not (result == 0)
				flag = flag and current / result or nil
				return flag
			end

			local function analyzeToolProfile(tool)
				local profile = {
					mode = "fallback",
					throwSpeed = grenadeConfig.DEFAULT_THROW_SPEED,
					maxPredictTime = grenadeConfig.MAX_PREDICT_TIME,
					throwFuse = grenadeConfig.DEFAULT_FUSE_TIME,
					pullFuse = nil,
					minFlight = 0,
					stopSpeed = nil,
					touchFuseDelay = nil,
					explodeOnTouch = false
				}
				local result = (getGripPart(tool))
				if tool:FindFirstChild("Lighter") then
					profile.explodeOnTouch = true
				end
				local throwSoundId = nil
				local hasX = false
				local hasClickDetector = false
				local hasBounceOne = false
				local hasBounce = false
				local bounce, bounceOne, clickDetector, x
				if result then
					x = not (result:FindFirstChild("X") == nil)
					clickDetector = not (result:FindFirstChild("ClickDetector") == nil)
					bounceOne = not (result:FindFirstChild("Bounce1") == nil)
					bounce = not (result:FindFirstChild("Bounce") == nil)
					if result:FindFirstChild("ExtinguishS") or result:FindFirstChild("FireIdle") or
						(result:FindFirstChild("Spark") or result:FindFirstChild("CanForce")) then
						profile.explodeOnTouch = true
					end
					local Throw = (result:FindFirstChild("Throw"))
					throwSoundId = nil
					hasX = x
					hasClickDetector = clickDetector
					hasBounceOne = bounceOne
					hasBounce = bounce
					if Throw then
						throwSoundId = nil
						hasX = x
						hasClickDetector = clickDetector
						hasBounceOne = bounceOne
						hasBounce = bounce
						if Throw:IsA("Sound") then
							local sound = (tostring(Throw.SoundId))
							throwSoundId = sound
							hasX = x
							hasClickDetector = clickDetector
							hasBounceOne = bounceOne
							hasBounce = bounce
							if string.find(sound, "1657151608", 1, true) then
								profile.explodeOnTouch = true
								throwSoundId = sound
								hasX = x
								hasClickDetector = clickDetector
								hasBounceOne = bounceOne
								hasBounce = bounce
							end
						end
					end
				end
			
				local function cleanupProfile()
					if profile.explodeOnTouch then
						profile.mode = "fixed_after_pull"
						local fuseTime = (tool:FindFirstChild("Lighter"))
						fuseTime = fuseTime and 5 or 7
						profile.pullFuse = fuseTime
						local maxTime = (tool:FindFirstChild("Lighter"))
						maxTime = maxTime and 3.5 or 6.25
						profile.maxPredictTime = maxTime
						return
					end
					if hasBounceOne then
						profile.mode = "fixed_after_throw"
						if hasX or hasClickDetector then
							profile.throwFuse = 2.5
							profile.maxPredictTime = 2.5
						else
							profile.throwFuse = 1.8 + grenadeConfig.THROW_DELAY_SAFETY
							profile.maxPredictTime = 1.8 + grenadeConfig.THROW_DELAY_SAFETY
						end
						return
					end
					if hasBounce then
						if throwSoundId and string.find(throwSoundId, "360521794", 1, true) then
							profile.mode = "until_slow"
							profile.minFlight = 0.75
							profile.stopSpeed = 4
							profile.maxPredictTime = 4.8
						else
							profile.mode = "fixed_after_throw"
							profile.throwFuse = 1.8 + grenadeConfig.THROW_DELAY_SAFETY
							profile.maxPredictTime = 1.8 + grenadeConfig.THROW_DELAY_SAFETY
						end
					end
				end
			
				local cframe = (readScriptSource((findServerScript(tool))))
				if not cframe then
					cleanupProfile()
					return profile
				end
				local settings = (parseGrenadeSettings(cframe))
				if settings.VELOCITY then
					profile.throwSpeed = settings.VELOCITY
				end
				if string.find(cframe, "Explode(Handle.CFrame,true)", 1, true) or
					string.find(cframe, "Explode(Handle.CFrame,\"Water\")", 1, true) or
					string.find(cframe, "Explode(\"Water\")", 1, true) then
					profile.explodeOnTouch = true
				end
				if string.find(cframe, "delay(Settings.ExplodeTime - Settings.PullTime", 1, true) and settings.ExplodeTime then
					profile.mode = "fixed_after_pull"
					profile.pullFuse = settings.ExplodeTime
					profile.maxPredictTime = (math.max(0.2, settings.ExplodeTime))
					return profile
				end
				if string.find(cframe, "function DoTimer()", 1, true) and settings.ExplodeTime then
					profile.mode = "fixed_after_throw"
					profile.throwFuse = settings.ExplodeTime
					profile.maxPredictTime = (math.max(0.2, settings.ExplodeTime))
					return profile
				end
				local nextValue = (string.match(
					cframe,
					"fastWait%(([^%)]+)%)%s*[\r\n]+%s*repeat%s+fastWait"
				))
				local response = (tonumber(string.match(
					cframe,
					"until%s+Handle%.Velocity%.Magnitude%s*<=%s*([%d%.]+)"
				)))
				local candidate = (resolveSettingValue(nextValue, settings))
				local selected
				if response and candidate then
					profile.mode = "until_slow"
					profile.minFlight = (math.max(0, candidate))
					profile.stopSpeed = response
					selected = response <= 3
					selected = selected and 5.1 or 4.6
					profile.maxPredictTime = selected
					return profile
				end
				local found, output
				for current, _ in string.gmatch(cframe, "delay%(([^,]+),%s*function%s*%(") do
					local result = (resolveSettingValue(current, settings))
					if result and 0 < result then
						if not (found and not (found < result)) then
							found = result
						end
						if not (output and not (result < output)) then
							output = result
						end
					end
				end
				if found then
					profile.mode = "fixed_after_throw"
					profile.throwFuse = found + grenadeConfig.THROW_DELAY_SAFETY
					profile.maxPredictTime = (math.max(0.2, found + grenadeConfig.THROW_DELAY_SAFETY))
					if output and output < found then
						profile.touchFuseDelay = output
					end
				else
					cleanupProfile()
				end
				return profile
			end

			getgenv()._GT_CONFIG = grenadeConfig
			getgenv()._GT_getCharacter = getLocalCharacter
			getgenv()._GT_getHead = getCharacterHead
			getgenv()._GT_getAimPoint = getAimPoint
			getgenv()._GT_isThrowableTool = isThrowableTool
			getgenv()._GT_getGripPart = getGripPart
			getgenv()._GT_analyzeToolProfile = analyzeToolProfile
			getgenv()._GT_randomName = makeGrenadeId
			getgenv()._GT_runTag = runTag
			getgenv()._GT_rootParent = Debris
			getgenv()._GT_previewParent = Debris
			getgenv()._GT_liveParent = Debris
			getgenv()._GT_Section = grenadeControls
		end

		setupGrenadeTrajectory()

		local function setupTrajectoryRenderer()
			local runService = RunService
			local world = workspace
			local physicsService = (game:GetService("PhysicsService"))
			local player = LocalPlayer
			player:GetMouse()
			local trajectoryEnabled = true
			local _GT_CONFIG = getgenv()._GT_CONFIG
			local _GT_getCharacter = getgenv()._GT_getCharacter
			local _GT_getHead = getgenv()._GT_getHead
			local _GT_getAimPoint = getgenv()._GT_getAimPoint
			local _GT_isThrowableTool = getgenv()._GT_isThrowableTool
			local _GT_getGripPart = getgenv()._GT_getGripPart
			local _GT_analyzeToolProfile = getgenv()._GT_analyzeToolProfile
			local _GT_randomName = getgenv()._GT_randomName
			local _GT_runTag = getgenv()._GT_runTag
			local _GT_previewParent = getgenv()._GT_previewParent
			local _GT_liveParent = getgenv()._GT_liveParent
			local _GT_Section = getgenv()._GT_Section
		
			local function isFirstPerson(head)
				local camera = world.CurrentCamera
				if not (camera and head) then
					return false
				end
				local firstPerson
				firstPerson = (camera.CFrame.Position - head.Position).Magnitude <= 1.1
				return firstPerson
			end
		
			local function getThrowParams(value, newValue)
				local data = value.profile
				if not data then
					data = {}
				end
				local result = data.maxPredictTime
				if not result then
					result = _GT_CONFIG.MAX_PREDICT_TIME
				end
				local minFlight = 0
				local stopSpeed = nil
				local touchFuseDelay = data.touchFuseDelay
				local found
				found = data.explodeOnTouch == true
				if data.mode == "fixed_after_throw" then
					local current = data.throwFuse
					if not current then
						current = _GT_CONFIG.DEFAULT_FUSE_TIME
					end
					result = (math.max(0.05, current))
				elseif data.mode == "fixed_after_pull" then
					local pinPulledAt = value.pinPulledAt
					pinPulledAt = pinPulledAt and newValue - value.pinPulledAt or 0
					local current = data.pullFuse
					if not current then
						current = _GT_CONFIG.DEFAULT_FUSE_TIME
					end
					result = (math.max(0.05, current - pinPulledAt))
				elseif data.mode == "until_slow" then
					minFlight = data.minFlight
					if not minFlight then
						minFlight = 0
					end
					stopSpeed = data.stopSpeed
					result = data.maxPredictTime
					if not result then
						result = _GT_CONFIG.UNTIL_SLOW_MAX_TIME
					end
				end
				local timerValue = value.timerValue
				if timerValue and 0 < timerValue then
					if value.timerIsCountdown then
						result = (math.min(result, math.max(0.05, timerValue)))
					elseif data.mode == "fallback" then
						result = (math.min(result, timerValue))
					end
				end
				return result, minFlight, stopSpeed, touchFuseDelay, found
			end
		
		
			local function raycastGrenade(parent, color, transparency)
				local part = (Instance.new("Part"))
				part.Name = (_GT_randomName("s_"))
				part.Anchored = true
				part.CanCollide = false
				part.CanQuery = false
				part.CanTouch = false
				part.CastShadow = false
				part.Material = Enum.Material.Neon
				part.Color = color
				part.Transparency = transparency
				part.Size = (Vector3.new(0.08, 0.08, 0.08))
				part:SetAttribute("gt_line", true)
				part:SetAttribute("gt_run", _GT_runTag)
				part.Parent = parent
				return part
			end
		
			local function clearSegments(value)
				for number = 1, #value do
					if value[number] then
						value[number]:Destroy()
					end
				end
				table.clear(value)
			end
		
		
			local function updateSegment(segment, fromPosition, toPosition, thickness, color, transparency)
				local length = (toPosition - fromPosition).Magnitude
				if length < 0.001 then
					segment.Transparency = 1
					return
				end
				segment.Color = color
				segment.Transparency = transparency
				segment.Size = (Vector3.new(thickness, thickness, length))
				segment.CFrame = (CFrame.lookAt((fromPosition + toPosition) * 0.5, toPosition))
			end
		
			local function renderTrajectory(points, segments, parent, color, transparency, thickness, hideNearCamera)
				local segmentCount = math.max(0, #points - 1)
				local firstVisible = 1
				local camera = hideNearCamera and world.CurrentCamera or nil
				if camera then
					local cameraPosition = camera.CFrame.Position
					while firstVisible < #points and (points[firstVisible] - cameraPosition).Magnitude <= _GT_CONFIG.CAMERA_NEAR_CLIP_DISTANCE do
						firstVisible += 1
					end
				end
		
				for index = 1, segmentCount do
					local segment = segments[index]
					if segment then
						if segment.Parent ~= parent then
							segment.Parent = parent
						end
					else
						segment = raycastGrenade(parent, color, transparency)
						segments[index] = segment
					end
		
					if index < firstVisible then
						segment.Parent = nil
					else
						updateSegment(segment, points[index], points[index + 1], thickness, color, transparency)
					end
				end
		
				for index = segmentCount + 1, #segments do
					if segments[index] then
						segments[index].Parent = nil
					end
				end
			end
		
		
			local function buildRaycastParams(ignoreObject)
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.IgnoreWater = false
				pcall(function()
					params.RespectCanCollide = true
				end)
				local collisionGroup = rawget(_G, "CG_NCC")
				if type(collisionGroup) == "string" and collisionGroup ~= "" then
					local assigned = pcall(function()
						params.CollisionGroup = collisionGroup
					end)
					if not assigned then
						local ok, groups = pcall(function()
							return physicsService:GetRegisteredCollisionGroups()
						end)
						if ok and type(groups) == "table" then
							for _, group in ipairs(groups) do
								if group and group.name == collisionGroup then
									pcall(function()
										params.CollisionGroup = collisionGroup
									end)
									break
								end
							end
						end
					end
				end
				local ignore = {}
				local character = _GT_getCharacter()
				if character then
					table.insert(ignore, character)
				end
				local characters = world:FindFirstChild("Characters")
				if characters then
					table.insert(ignore, characters)
				end
				if ignoreObject then
					table.insert(ignore, ignoreObject)
				end
				params.FilterDescendantsInstances = ignore
				return params
			end
		
			local function castGrenade(origin, radius, direction, params)
				if typeof(world.Spherecast) == "function" then
					return world:Spherecast(origin, radius, direction, params)
				end
				return world:Raycast(origin, direction, params)
			end
		
			local function appendPoint(points, point)
				local lastPoint = points[#points]
				if not lastPoint then
					points[1] = point
					return
				end
				if (lastPoint - point).Magnitude <= 0.01 then
					points[#points] = point
					return
				end
				table.insert(points, point)
			end
		
			local function predictGrenadePath(tool, state, now)
				local head = (_GT_getHead((_GT_getCharacter())))
				if not head then
					return {}
				end
				local currentPosition = head.Position
				local aimVector = _GT_getAimPoint() - currentPosition
				if aimVector.Magnitude < 0.001 then
					return {}
				end
				local throwDirection = aimVector.Unit
				local startPosition
				if isFirstPerson(head) then
					startPosition = currentPosition + throwDirection * _GT_CONFIG.FIRST_PERSON_START_OFFSET
				else
					startPosition = currentPosition
				end
				local handle = state.handle
				if not (handle and handle.Parent) then
					return {}
				end
				local hitbox = (handle:FindFirstChild("HB"))
				local collisionPart
				if hitbox then
					collisionPart = (hitbox:IsA("BasePart"))
				else
					collisionPart = hitbox
				end
				collisionPart = collisionPart and hitbox or handle
				local radius = math.max(collisionPart.Size.X, collisionPart.Size.Y, collisionPart.Size.Z) * 0.5
				local raycastParams = (buildRaycastParams(tool))
				local profile = state.profile
				if not profile then
					profile = {}
				end
				local throwSpeed = state.learnedSpeed
				if not throwSpeed then
					throwSpeed = profile.throwSpeed
				end
				if not throwSpeed then
					throwSpeed = _GT_CONFIG.DEFAULT_THROW_SPEED
				end
				local gravityAcceleration = (Vector3.new(
					0,
					-world.Gravity * _GT_CONFIG.EFFECTIVE_GRAVITY_SCALE,
					0
				))
				local explodeOnTouch, touchFuseDelay, stopSpeed, minFlight, maxPredictTime
				maxPredictTime, minFlight, stopSpeed, touchFuseDelay, explodeOnTouch = getThrowParams(state, now)
				local endTime = (math.min(maxPredictTime, _GT_CONFIG.UNTIL_SLOW_MAX_TIME))
				local points = (table.create(1))
				points[1] = startPosition
				local velocity = throwDirection * throwSpeed
				local elapsedTime = 0
				local bounceCount = 0
				local stopSimulation = false
				local restitution, tangentDamping, hitFraction
				while elapsedTime < endTime and #points < _GT_CONFIG.MAX_POINTS do
					local stepTime = (math.min(_GT_CONFIG.SIMULATION_DT, endTime - elapsedTime))
					local displacement = velocity * stepTime + 0.5 * gravityAcceleration * stepTime * stepTime
					local hitResult = (castGrenade(currentPosition, radius, displacement, raycastParams))
					if hitResult and hitResult.Instance and
						not (hitResult.Instance == world.Terrain or hitResult.Instance.CanCollide) then
						hitResult = nil
					end
					if hitResult then
						local displacementLength = displacement.Magnitude
						hitFraction = 1e-05 < displacementLength
						hitFraction = hitFraction and
							math.clamp(
								(hitResult.Position - currentPosition).Magnitude / displacementLength,
								0,
								1
							) or 1
						local impactTime = stepTime * hitFraction
						local hitPosition = hitResult.Position + hitResult.Normal * radius
						appendPoint(points, hitPosition)
						local impactVelocity = velocity + gravityAcceleration * impactTime
						local normalSpeed = (impactVelocity:Dot(hitResult.Normal))
						local normalVelocity = hitResult.Normal * normalSpeed
						if normalSpeed < 0 then
							local surfaceFriction = state.surfaceFriction
							if not surfaceFriction then
								surfaceFriction = 2
							end
							local surfaceElasticity = state.surfaceElasticity
							if not surfaceElasticity then
								surfaceElasticity = 0
							end
							local verticalNormal = (math.abs(hitResult.Normal:Dot(Vector3.yAxis)))
							local baseTangentDamping = (math.clamp(
								1 - surfaceFriction * 0.15,
								_GT_CONFIG.BASE_MIN_TANGENT_DAMPING,
								_GT_CONFIG.BASE_MAX_TANGENT_DAMPING
							))
							local bounceRestitution = (math.clamp(
								_GT_CONFIG.BASE_MIN_RESTITUTION + surfaceElasticity * 0.85,
								_GT_CONFIG.BASE_MIN_RESTITUTION,
								_GT_CONFIG.BASE_MAX_RESTITUTION
							))
							if 0.75 < verticalNormal then
								tangentDamping = baseTangentDamping * 0.9
								restitution = bounceRestitution * 0.62
							elseif verticalNormal < 0.35 then
								tangentDamping = baseTangentDamping * 0.78
								restitution = bounceRestitution * 0.5
							else
								tangentDamping = baseTangentDamping * 0.84
								restitution = bounceRestitution * 0.75
							end
							if impactVelocity.Magnitude <= _GT_CONFIG.LOW_SPEED_RESTITUTION_CUTOFF then
								restitution = restitution * _GT_CONFIG.LOW_SPEED_RESTITUTION_MULT
							end
							velocity = (impactVelocity - normalVelocity) * tangentDamping - normalVelocity * restitution
						else
							local surfaceFriction = state.surfaceFriction
							if not surfaceFriction then
								surfaceFriction = 2
							end
							velocity = impactVelocity * math.clamp(
								1 - surfaceFriction * 0.15,
								_GT_CONFIG.BASE_MIN_TANGENT_DAMPING,
								_GT_CONFIG.BASE_MAX_TANGENT_DAMPING
							)
						end
						currentPosition = hitPosition + hitResult.Normal * 0.02
						if explodeOnTouch then
														stopSimulation = true
						else
							if touchFuseDelay then
								local detonationTime = elapsedTime + impactTime + touchFuseDelay
								if detonationTime < endTime then
									endTime = detonationTime
								end
							end
							bounceCount = bounceCount + 1
							if _GT_CONFIG.MAX_BOUNCES <= bounceCount then
								stopSimulation = true
							end
						end
					else
						currentPosition = currentPosition + displacement
						velocity = velocity + gravityAcceleration * stepTime
						appendPoint(points, currentPosition)
					end
					if stopSimulation then
						break
					end
					if velocity.Magnitude <= _GT_CONFIG.MIN_SPEED or
						stopSpeed and minFlight <= elapsedTime and velocity.Magnitude <= stopSpeed then
						break
					end
					elapsedTime = elapsedTime + stepTime
				end
				return points
			end
		
			local trackedTools = {}
			local previewSegments = {}
			local liveGrenades = {}
			local liveByPart = {}
			local currentThrowable = nil
			local lastPreviewUpdate = 0
			local trajectoryConnection = nil
		
			local function trackThrowableTool(tool)
				if trackedTools[tool] or not _GT_isThrowableTool(tool) then
					return
				end
		
				local pin = tool:FindFirstChild("PinPulled")
				local timer = pin and pin:FindFirstChild("Timer") or nil
				local handle = _GT_getGripPart(tool)
				local hitbox = handle and handle:FindFirstChild("HB") or nil
				local physicalPart = hitbox and hitbox:IsA("BasePart") and hitbox or handle
				local friction = 2
				local elasticity = 0
				if physicalPart and physicalPart:IsA("BasePart") and physicalPart.CustomPhysicalProperties then
					friction = physicalPart.CustomPhysicalProperties.Friction
					elasticity = physicalPart.CustomPhysicalProperties.Elasticity
				end
		
				local timerValue = timer and timer:IsA("NumberValue") and timer.Value or nil
				local pinValue = pin and pin.Value or false
				local state = {
					tool = tool,
					handle = handle,
					pin = pin,
					timerObj = timer,
					timerValue = timerValue,
					lastTimerValue = timerValue,
					timerIsCountdown = false,
					lastPin = pinValue,
					pinPulledAt = pinValue and os.clock() or nil,
					flightStarted = false,
					profile = _GT_analyzeToolProfile(tool),
					surfaceFriction = friction,
					surfaceElasticity = elasticity,
					learnedSpeed = nil
				}
				if state.profile and state.profile.throwSpeed then
					state.learnedSpeed = state.profile.throwSpeed
				end
				trackedTools[tool] = state
			end
		
			local function startLiveGrenade(state)
				local handle = state.handle
				if not (handle and handle:IsA("BasePart") and not liveByPart[handle]) then
					return
				end
				local now = os.clock()
				local live = {
					part = handle,
					points = { { pos = handle.Position, time = now } },
					segments = {},
					lastSample = now,
					startedAt = now
				}
				liveByPart[handle] = live
				liveGrenades[#liveGrenades + 1] = live
		
				local speed = handle.AssemblyLinearVelocity.Magnitude
				if speed > 40 then
					local baseSpeed = state.profile and state.profile.throwSpeed or _GT_CONFIG.DEFAULT_THROW_SPEED
					state.learnedSpeed = math.clamp(speed, baseSpeed * 0.85, baseSpeed * 1.2)
				end
			end
		
			local function removeLiveGrenade(index)
				local live = liveGrenades[index]
				if not live then
					return
				end
				liveByPart[live.part] = nil
				clearSegments(live.segments)
				table.remove(liveGrenades, index)
			end
		
			local function positionsFromPath(path)
				local positions = table.create(#path)
				for index = 1, #path do
					positions[index] = path[index].pos
				end
				return positions
			end
		
			local function getEquippedThrowable()
				local character = _GT_getCharacter()
				if not character then
					return nil
				end
				for _, tool in ipairs(character:GetChildren()) do
					if tool:IsA("Tool") and trackedTools[tool] then
						return tool
					end
				end
				return nil
			end
		
			local function scanThrowableTools()
				local backpack = player:FindFirstChildOfClass("Backpack")
				if backpack then
					for _, tool in ipairs(backpack:GetChildren()) do
						trackThrowableTool(tool)
					end
				end
				local character = _GT_getCharacter()
				if character then
					for _, tool in ipairs(character:GetChildren()) do
						trackThrowableTool(tool)
					end
				end
			end
		
			local function grenadeStep()
				if not trajectoryEnabled then
					return
				end
		
				local now = os.clock()
				scanThrowableTools()
				local character = _GT_getCharacter()
		
				for tool, state in pairs(trackedTools) do
					if not tool:IsDescendantOf(game) then
						trackedTools[tool] = nil
						if currentThrowable == tool then
							currentThrowable = nil
							clearSegments(previewSegments)
						end
					else
						if state.pin and state.pin.Parent and state.pin.Value ~= state.lastPin then
							state.lastPin = state.pin.Value
							if state.pin.Value then
								state.pinPulledAt = now
							else
								state.pinPulledAt = nil
								state.flightStarted = false
								state.timerIsCountdown = false
							end
						end
		
						if state.pin and state.pin.Parent and not state.timerObj then
							local timer = state.pin:FindFirstChild("Timer")
							if timer and timer:IsA("NumberValue") then
								state.timerObj = timer
							end
						end
						if state.timerObj and state.timerObj.Parent and state.timerObj:IsA("NumberValue") then
							state.timerValue = state.timerObj.Value
							if state.lastTimerValue and state.timerObj.Value < state.lastTimerValue then
								state.timerIsCountdown = true
							end
							state.lastTimerValue = state.timerObj.Value
						end
		
						local handle = state.handle
						if handle and handle.Parent then
							if character and handle:IsDescendantOf(character) then
								state.flightStarted = false
							elseif not state.flightStarted and handle.AssemblyLinearVelocity.Magnitude > _GT_CONFIG.FLIGHT_MIN_START_SPEED then
								state.flightStarted = true
								startLiveGrenade(state)
							end
						end
					end
				end
		
				local equipped = getEquippedThrowable()
				if equipped ~= currentThrowable then
					currentThrowable = equipped
					lastPreviewUpdate = 0
				end
		
				if currentThrowable and trackedTools[currentThrowable] then
					if now - lastPreviewUpdate >= _GT_CONFIG.PREVIEW_UPDATE_INTERVAL then
						local points = predictGrenadePath(currentThrowable, trackedTools[currentThrowable], now)
						renderTrajectory(points, previewSegments, _GT_previewParent, _GT_CONFIG.PREVIEW_COLOR, _GT_CONFIG.PREVIEW_TRANSPARENCY, _GT_CONFIG.PREVIEW_THICKNESS, true)
						lastPreviewUpdate = now
					end
				else
					clearSegments(previewSegments)
				end
		
				for index = #liveGrenades, 1, -1 do
					local live = liveGrenades[index]
					local part = live.part
					if not (part and part.Parent) or now - live.startedAt > _GT_CONFIG.MAX_LIVE_TIME then
						removeLiveGrenade(index)
					elseif now - live.lastSample >= _GT_CONFIG.LIVE_SAMPLE_DT then
						live.lastSample = now
						local lastPoint = live.points[#live.points]
						if not lastPoint or (lastPoint.pos - part.Position).Magnitude > 0.01 then
							live.points[#live.points + 1] = { pos = part.Position, time = now }
						end
						while #live.points > 2 and now - live.points[1].time > _GT_CONFIG.LIVE_TTL do
							table.remove(live.points, 1)
						end
						renderTrajectory(positionsFromPath(live.points), live.segments, _GT_liveParent, _GT_CONFIG.LIVE_COLOR, _GT_CONFIG.LIVE_TRANSPARENCY, _GT_CONFIG.LIVE_THICKNESS, false)
					end
				end
			end
		
			local function startGrenadeTrajectory()
				if not trajectoryConnection then
					trajectoryConnection = runService.RenderStepped:Connect(grenadeStep)
				end
			end
			local enabledToggle = { Name = "Enabled", Flag = "GrenadeTrajectoryEnabled", Default = false }
		
			function enabledToggle.Callback(enabled)
				trajectoryEnabled = enabled
				if enabled then
					startGrenadeTrajectory()
				end
				if not enabled then
					renderTrajectory(
						{},
						previewSegments,
						nil,
						_GT_CONFIG.PREVIEW_COLOR,
						_GT_CONFIG.PREVIEW_TRANSPARENCY,
						_GT_CONFIG.PREVIEW_THICKNESS,
						true
					)
					local result = #liveGrenades - -1
					while true do
						result = result + -1
						if not (1 <= result) then
							break
						end
						removeLiveGrenade(result)
					end
				end
			end
		
			local baseColor = (_GT_Section:Toggle(enabledToggle))
			local previewColor = {
				Name = "Preview Color",
				Flag = "GrenadeTrajectoryPreviewColor",
				Color = _GT_CONFIG.PREVIEW_COLOR,
				Alpha = _GT_CONFIG.PREVIEW_TRANSPARENCY
			}
		
			function previewColor.Callback(color, alpha)
				_GT_CONFIG.PREVIEW_COLOR = color
				if alpha ~= nil then
					_GT_CONFIG.PREVIEW_TRANSPARENCY = alpha
				end
			end
		
			baseColor:Colorpicker(previewColor)
			local liveColor = {
				Name = "Live Color",
				Flag = "GrenadeTrajectoryLiveColor",
				Color = _GT_CONFIG.LIVE_COLOR,
				Alpha = _GT_CONFIG.LIVE_TRANSPARENCY
			}
		
			function liveColor.Callback(value, newValue)
				_GT_CONFIG.LIVE_COLOR = value
				if newValue then
					_GT_CONFIG.LIVE_TRANSPARENCY = newValue
				end
			end
		
			_GT_Section:Colorpicker(liveColor)
			local lineThicknessSlider = {
				Name = "Line Thickness",
				Flag = "GrenadeTrajectoryThickness",
				Min = 0.02,
				Max = 0.4,
				Default = _GT_CONFIG.PREVIEW_THICKNESS,
				Decimal = 0.02
			}
		
			function lineThicknessSlider.Callback(value)
				_GT_CONFIG.PREVIEW_THICKNESS = value
				_GT_CONFIG.LIVE_THICKNESS = value
			end
		
			_GT_Section:Slider(lineThicknessSlider)
			local predictionTimeSlider = {
				Name = "Prediction Time",
				Flag = "GrenadeTrajectoryPredictTime",
				Min = 1,
				Max = 8,
				Default = _GT_CONFIG.MAX_PREDICT_TIME,
				Decimal = 1
			}
		
			function predictionTimeSlider.Callback(value)
				_GT_CONFIG.MAX_PREDICT_TIME = value
				_GT_CONFIG.UNTIL_SLOW_MAX_TIME = (math.max(value, _GT_CONFIG.UNTIL_SLOW_MAX_TIME))
			end
		
			_GT_Section:Slider(predictionTimeSlider)
			trajectoryEnabled = false
		end

		setupTrajectoryRenderer()
		getgenv()._GT_CONFIG = nil
		getgenv()._GT_getCharacter = nil
		getgenv()._GT_getHead = nil
		getgenv()._GT_getAimPoint = nil
		getgenv()._GT_isThrowableTool = nil
		getgenv()._GT_getGripPart = nil
		getgenv()._GT_analyzeToolProfile = nil
		getgenv()._GT_randomName = nil
		getgenv()._GT_runTag = nil
		getgenv()._GT_rootParent = nil
		getgenv()._GT_previewParent = nil
		getgenv()._GT_liveParent = nil
		getgenv()._GT_Section = nil

		local function setupLighting()
			local Lighting = game:GetService("Lighting")
			local original = {}
			local bindings = {}

			local function saveLighting()
				if original.saved then
					return
				end
				original.saved = true
				original.ClockTime = Lighting.ClockTime
				original.Brightness = Lighting.Brightness
				original.GlobalShadows = Lighting.GlobalShadows
				original.Ambient = Lighting.Ambient
				original.OutdoorAmbient = Lighting.OutdoorAmbient
				original.ColorShift_Top = Lighting.ColorShift_Top
				original.ColorShift_Bottom = Lighting.ColorShift_Bottom
				original.ExposureCompensation = Lighting.ExposureCompensation
			end

			local function bindLighting(name, callback)
				if bindings[name] then
					bindings[name]:Disconnect()
					bindings[name] = nil
				end
				local property = name:match("^([^_]+)")
				local ok, signal = pcall(Lighting.GetPropertyChangedSignal, Lighting, property)
				if ok and signal then
					bindings[name] = signal:Connect(callback)
				end
			end

			local function unbindLighting(name)
				if bindings[name] then
					bindings[name]:Disconnect()
					bindings[name] = nil
				end
			end

			local fullbright = { Enabled = false }

			local function keepClockTime()
				if fullbright.Enabled then
					Lighting.ClockTime = 14
				end
			end

			local function keepBrightness()
				if fullbright.Enabled then
					Lighting.Brightness = 5
				end
			end

			local function keepShadowsOff()
				if fullbright.Enabled then
					Lighting.GlobalShadows = false
				end
			end

			local function keepAmbient()
				if fullbright.Enabled then
					Lighting.Ambient = Color3.fromRGB(178, 178, 178)
				end
			end

			local function enableFullbright()
				saveLighting()
				Lighting.ClockTime = 14
				Lighting.Brightness = 5
				Lighting.GlobalShadows = false
				Lighting.Ambient = Color3.fromRGB(178, 178, 178)
				for _, child in ipairs(Lighting:GetChildren()) do
					if child:IsA("PostEffect") then
						pcall(function()
							child.Enabled = false
						end)
					end
				end
				bindLighting("ClockTime_fb", keepClockTime)
				bindLighting("Brightness_fb", keepBrightness)
				bindLighting("GlobalShadows_fb", keepShadowsOff)
				bindLighting("Ambient_fb", keepAmbient)
			end

			local function disableFullbright()
				unbindLighting("ClockTime_fb")
				unbindLighting("Brightness_fb")
				unbindLighting("GlobalShadows_fb")
				unbindLighting("Ambient_fb")
				if original.ClockTime ~= nil then Lighting.ClockTime = original.ClockTime end
				if original.Brightness ~= nil then Lighting.Brightness = original.Brightness end
				if original.GlobalShadows ~= nil then Lighting.GlobalShadows = original.GlobalShadows end
				if original.Ambient ~= nil then Lighting.Ambient = original.Ambient end
				for _, child in ipairs(Lighting:GetChildren()) do
					if child:IsA("PostEffect") then
						pcall(function()
							child.Enabled = true
						end)
					end
				end
			end

			worldControls:Toggle({
				Name = "Fullbright",
				Flag = "WorldFullbright",
				Default = false,
				Callback = function(enabled)
					fullbright.Enabled = enabled
					if enabled then
						enableFullbright()
					else
						disableFullbright()
					end
				end
			})

			local ambience = {
				Enabled = false,
				Top = Color3.fromRGB(128, 128, 128),
				Bot = Color3.fromRGB(80, 80, 80)
			}

			local function keepCustomAmbient()
				if ambience.Enabled then Lighting.Ambient = ambience.Top end
			end

			local function keepCustomOutdoorAmbient()
				if ambience.Enabled then Lighting.OutdoorAmbient = ambience.Bot end
			end

			local ambienceControl = worldControls:Toggle({
				Name = "Custom Ambience",
				Flag = "WorldCustomAmbience",
				Default = false,
				Callback = function(enabled)
					ambience.Enabled = enabled
					if enabled then
						saveLighting()
						Lighting.Ambient = ambience.Top
						Lighting.OutdoorAmbient = ambience.Bot
						bindLighting("Ambient_ca", keepCustomAmbient)
						bindLighting("OutdoorAmbient_ca", keepCustomOutdoorAmbient)
					else
						unbindLighting("Ambient_ca")
						unbindLighting("OutdoorAmbient_ca")
						if original.Ambient then Lighting.Ambient = original.Ambient end
						if original.OutdoorAmbient then Lighting.OutdoorAmbient = original.OutdoorAmbient end
					end
				end
			})

			ambienceControl:Colorpicker({
				Name = "Ambient Color",
				Flag = "WorldAmbienceTop",
				Color = Color3.fromRGB(128, 128, 128),
				Alpha = 0,
				LayoutOrder = 1,
				Callback = function(color)
					ambience.Top = color
					if ambience.Enabled then Lighting.Ambient = color end
				end
			})

			ambienceControl:Colorpicker({
				Name = "Outdoor Ambient",
				Flag = "WorldAmbienceBot",
				Color = Color3.fromRGB(80, 80, 80),
				Alpha = 0,
				LayoutOrder = 2,
				Callback = function(color)
					ambience.Bot = color
					if ambience.Enabled then Lighting.OutdoorAmbient = color end
				end
			})

			local colorshift = {
				Enabled = false,
				Top = Color3.fromRGB(255, 255, 255),
				Bot = Color3.fromRGB(128, 128, 128)
			}

			local colorshiftControl = worldControls:Toggle({
				Name = "Custom Colorshift",
				Flag = "WorldColorshift",
				Default = false,
				Callback = function(enabled)
					colorshift.Enabled = enabled
					if enabled then
						Lighting.ColorShift_Top = colorshift.Top
						Lighting.ColorShift_Bottom = colorshift.Bot
					else
						if original.ColorShift_Top then Lighting.ColorShift_Top = original.ColorShift_Top end
						if original.ColorShift_Bottom then Lighting.ColorShift_Bottom = original.ColorShift_Bottom end
					end
				end
			})

			colorshiftControl:Colorpicker({
				Name = "Shift Top",
				Flag = "WorldShiftTop",
				Color = Color3.fromRGB(255, 255, 255),
				Alpha = 0,
				LayoutOrder = 1,
				Callback = function(color)
					colorshift.Top = color
					if colorshift.Enabled then Lighting.ColorShift_Top = color end
				end
			})

			colorshiftControl:Colorpicker({
				Name = "Shift Bottom",
				Flag = "WorldShiftBot",
				Color = Color3.fromRGB(128, 128, 128),
				Alpha = 0,
				LayoutOrder = 2,
				Callback = function(color)
					colorshift.Bot = color
					if colorshift.Enabled then Lighting.ColorShift_Bottom = color end
				end
			})

			local exposure = { Enabled = false, Amount = -0.08 }
			worldControls:Toggle({
				Name = "Custom Exposure",
				Flag = "WorldExposure",
				Default = false,
				Callback = function(enabled)
					exposure.Enabled = enabled
					if enabled then
						Lighting.ExposureCompensation = exposure.Amount
					elseif original.ExposureCompensation ~= nil then
						Lighting.ExposureCompensation = original.ExposureCompensation
					end
				end
			})

			worldControls:Slider({
				Name = "Exposure Amount",
				Flag = "WorldExposureAmt",
				Min = -5,
				Max = 5,
				Default = -0.08,
				Decimal = 0.01,
				Suffix = "%",
				Callback = function(value)
					exposure.Amount = value
					if exposure.Enabled then Lighting.ExposureCompensation = value end
				end
			})

			local customTime = { Enabled = false, Time = 13 }
			RunService.RenderStepped:Connect(function()
				if customTime.Enabled then Lighting.ClockTime = customTime.Time end
			end)

			worldControls:Toggle({
				Name = "Custom Time",
				Flag = "WorldCustomTime",
				Default = false,
				Callback = function(enabled)
					customTime.Enabled = enabled
					if enabled then
						saveLighting()
						Lighting.ClockTime = customTime.Time
					elseif original.ClockTime ~= nil then
						Lighting.ClockTime = original.ClockTime
					end
				end
			})

			worldControls:Slider({
				Name = "Time",
				Flag = "WorldTime",
				Min = 0,
				Max = 24,
				Default = 13,
				Decimal = 0.1,
				Suffix = "hr",
				Callback = function(value)
					customTime.Time = value
					if customTime.Enabled then Lighting.ClockTime = value end
				end
			})

			worldControls:Toggle({
				Name = "No Shadows",
				Flag = "WorldShadows",
				Default = false,
				Callback = function(enabled)
					Lighting.GlobalShadows = not enabled
				end
			})

			local bloomEnabled = false
			local bloomIntensity = 56
			local bloomSize = 4.1
			local bloomThreshold = 90.2
			local bloomEffect

			local function getBloom()
				if bloomEffect and bloomEffect.Parent then
					return bloomEffect
				end
				bloomEffect = Lighting:FindFirstChildWhichIsA("BloomEffect")
				if not bloomEffect then
					bloomEffect = Instance.new("BloomEffect")
					bloomEffect.Name = "CustomBloom"
					bloomEffect.Enabled = false
					bloomEffect.Parent = Lighting
				end
				return bloomEffect
			end

			visualFxControls:Toggle({
				Name = "Bloom",
				Flag = "WorldBloom",
				Default = false,
				Callback = function(enabled)
					bloomEnabled = enabled
					local bloom = getBloom()
					bloom.Enabled = enabled
					if enabled then
						bloom.Intensity = bloomIntensity
						bloom.Size = bloomSize
						bloom.Threshold = bloomThreshold
					end
				end
			})

			visualFxControls:Slider({
				Name = "Bloom Intensity",
				Flag = "WorldBloomIntensity",
				Min = 0,
				Max = 100,
				Default = 56,
				Decimal = 1,
				Callback = function(value)
					bloomIntensity = value
					if bloomEnabled then getBloom().Intensity = value end
				end
			})

			visualFxControls:Slider({
				Name = "Bloom Size",
				Flag = "WorldBloomSize",
				Min = 0,
				Max = 56,
				Default = 4.1,
				Decimal = 0.1,
				Callback = function(value)
					bloomSize = value
					if bloomEnabled then getBloom().Size = value end
				end
			})

			visualFxControls:Slider({
				Name = "Bloom Threshold",
				Flag = "WorldBloomThreshold",
				Min = 0,
				Max = 100,
				Default = 90.2,
				Decimal = 0.1,
				Callback = function(value)
					bloomThreshold = value
					if bloomEnabled then getBloom().Threshold = value end
				end
			})

			local customLightTech = false
			visualFxControls:Toggle({
				Name = "Custom Light Tech",
				Flag = "WorldLightTechEnabled",
				Default = false,
				Callback = function(enabled)
					customLightTech = enabled
				end
			})

			visualFxControls:Dropdown({
				Name = "Lighting Technology",
				Flag = "WorldLightTech",
				Options = { "Compatibility", "ShadowMap", "Future", "Voxel" },
				Default = "Future",
				Multi = false,
				Callback = function(value)
					if customLightTech then
						pcall(function()
							Lighting.Technology = Enum.Technology[value]
						end)
					end
				end
			})

			local skyboxes = {
				Default = {
					SkyboxLf = "rbxassetid://148943339",
					SkyboxBk = "rbxassetid://148943390",
					SkyboxDn = "rbxassetid://148943362",
					SkyboxFt = "rbxassetid://148943404",
					SkyboxRt = "rbxassetid://148943379",
					SkyboxUp = "rbxassetid://148943410"
				},
				Nebula = {
					SkyboxLf = "rbxassetid://159454286",
					SkyboxBk = "rbxassetid://159454299",
					SkyboxDn = "rbxassetid://159454296",
					SkyboxFt = "rbxassetid://159454293",
					SkyboxRt = "rbxassetid://159454300",
					SkyboxUp = "rbxassetid://159454288"
				},
				["Blue Nebula"] = {
					SkyboxBk = "rbxassetid://79187608916257",
					SkyboxDn = "rbxassetid://79187608916257",
					SkyboxFt = "rbxassetid://135345543970829",
					SkyboxLf = "rbxassetid://130684897818024",
					SkyboxRt = "rbxassetid://134117814265945",
					SkyboxUp = "rbxassetid://128019898265074"
				},
				["Setting Hills"] = {
					SkyboxLf = "rbxassetid://264909758",
					SkyboxBk = "rbxassetid://264908339",
					SkyboxDn = "rbxassetid://264907909",
					SkyboxFt = "rbxassetid://264909420",
					SkyboxRt = "rbxassetid://264908886",
					SkyboxUp = "rbxassetid://264907379"
				},
				["Blue Aurora"] = {
					SkyboxBk = "rbxassetid://12064107",
					SkyboxDn = "rbxassetid://12064152",
					SkyboxFt = "rbxassetid://12064121",
					SkyboxLf = "rbxassetid://12063984",
					SkyboxRt = "rbxassetid://12064115",
					SkyboxUp = "rbxassetid://12064131"
				},
				["Red Aurora"] = {
					SkyboxBk = "rbxassetid://401664839",
					SkyboxDn = "rbxassetid://401664862",
					SkyboxFt = "rbxassetid://401664960",
					SkyboxLf = "rbxassetid://401664881",
					SkyboxRt = "rbxassetid://401664901",
					SkyboxUp = "rbxassetid://401664936"
				},
				["Pink Vision"] = {
					SkyboxBk = "rbxassetid://6593929026",
					SkyboxDn = "rbxassetid://6593930140",
					SkyboxFt = "rbxassetid://6593931249",
					SkyboxLf = "rbxassetid://6593932587",
					SkyboxRt = "rbxassetid://6593933789",
					SkyboxUp = "rbxassetid://6593935319"
				},
				Twilight = {
					SkyboxBk = "rbxassetid://570557514",
					SkyboxDn = "rbxassetid://570557775",
					SkyboxFt = "rbxassetid://570557559",
					SkyboxLf = "rbxassetid://570557620",
					SkyboxRt = "rbxassetid://570557672",
					SkyboxUp = "rbxassetid://570557727"
				},
				Distopia = {
					SkyboxBk = "rbxassetid://2240134413",
					SkyboxDn = "rbxassetid://2240136039",
					SkyboxFt = "rbxassetid://2240130790",
					SkyboxLf = "rbxassetid://2240133550",
					SkyboxRt = "rbxassetid://2240132643",
					SkyboxUp = "rbxassetid://2240135222"
				},
				Peaceful = {
					SkyboxBk = "rbxassetid://73252679982122",
					SkyboxDn = "rbxassetid://101074061181553",
					SkyboxFt = "rbxassetid://112572775732134",
					SkyboxLf = "rbxassetid://126931573973019",
					SkyboxRt = "rbxassetid://135908172504233",
					SkyboxUp = "rbxassetid://124514468649717"
				}
			}
			local sky
			local skyEnabled = false
			local selectedSkybox = "Peaceful"

			local function applySkybox(name)
				local skybox = skyboxes[name]
				if not skybox then return end
				if not (sky and sky.Parent) then
					sky = Instance.new("Sky")
					sky.Parent = Lighting
				end
				for property, value in pairs(skybox) do
					pcall(function()
						sky[property] = value
					end)
				end
			end

			local function removeSkybox()
				if sky then
					sky:Destroy()
					sky = nil
				end
			end

			visualFxControls:Toggle({
				Name = "Custom Skybox",
				Flag = "WorldSkyboxEnabled",
				Default = false,
				Callback = function(enabled)
					skyEnabled = enabled
					if enabled then applySkybox(selectedSkybox) else removeSkybox() end
				end
			})

			visualFxControls:Dropdown({
				Name = "Skybox",
				Flag = "WorldSkyboxSelect",
				Options = { "Default", "Nebula", "Blue Nebula", "Setting Hills", "Blue Aurora", "Red Aurora", "Pink Vision", "Twilight", "Distopia", "Peaceful" },
				Default = "Peaceful",
				Multi = false,
				Callback = function(value)
					selectedSkybox = value
					if skyEnabled then applySkybox(value) end
				end
			})

			local fogEnabled = false
			local fogDensity = 0.3
			local fogOffset = 0
			local fogColor = Color3.fromRGB(192, 192, 192)
			local fogDecay = Color3.fromRGB(106, 127, 153)
			local fogGlare = 0
			local fogHaze = 10
			local customFog
			local originalAtmosphere = Lighting:FindFirstChildOfClass("Atmosphere")

			local function getFog()
				if customFog and customFog.Parent then return customFog end
				customFog = Instance.new("Atmosphere")
				customFog.Name = "CustomFog"
				customFog.Parent = Lighting
				return customFog
			end

			local function applyFog()
				local fog = getFog()
				fog.Density = fogDensity
				fog.Offset = fogOffset
				fog.Color = fogColor
				fog.Decay = fogDecay
				fog.Glare = fogGlare
				fog.Haze = fogHaze
			end

			local function removeFog()
				if customFog and customFog.Parent then
					customFog:Destroy()
					customFog = nil
				end
			end

			local fogControls = worldTab:Section({ Name = "Fog", Side = "Right" })
			local fogControl = fogControls:Toggle({
				Name = "Custom Fog",
				Flag = "WorldFogEnabled",
				Default = false,
				Callback = function(enabled)
					fogEnabled = enabled
					if enabled then
						if originalAtmosphere and originalAtmosphere.Parent then
							originalAtmosphere.Parent = nil
						end
						applyFog()
					else
						removeFog()
						if originalAtmosphere then originalAtmosphere.Parent = Lighting end
					end
				end
			})

			fogControl:Colorpicker({
				Name = "Fog Color",
				Flag = "WorldFogColor",
				Color = Color3.fromRGB(192, 192, 192),
				Alpha = 0,
				Callback = function(color)
					fogColor = color
					if fogEnabled then applyFog() end
				end
			})

			fogControls:Colorpicker({
				Name = "Fog Decay",
				Flag = "WorldFogDecay",
				Color = Color3.fromRGB(106, 127, 153),
				Alpha = 0,
				Callback = function(color)
					fogDecay = color
					if fogEnabled then applyFog() end
				end
			})

			fogControls:Slider({
				Name = "Density",
				Flag = "WorldFogDensity",
				Min = 0,
				Max = 1,
				Default = 0.3,
				Decimal = 0.01,
				Callback = function(value)
					fogDensity = value
					if fogEnabled then applyFog() end
				end
			})

			fogControls:Slider({
				Name = "Offset",
				Flag = "WorldFogOffset",
				Min = 0,
				Max = 1,
				Default = 0,
				Decimal = 0.01,
				Callback = function(value)
					fogOffset = value
					if fogEnabled then applyFog() end
				end
			})

			fogControls:Slider({
				Name = "Haze",
				Flag = "WorldFogHaze",
				Min = 0,
				Max = 10,
				Default = 10,
				Decimal = 0.1,
				Callback = function(value)
					fogHaze = value
					if fogEnabled then applyFog() end
				end
			})

			fogControls:Slider({
				Name = "Glare",
				Flag = "WorldFogGlare",
				Min = 0,
				Max = 10,
				Default = 0,
				Decimal = 0.1,
				Callback = function(value)
					fogGlare = value
					if fogEnabled then applyFog() end
				end
			})
		end

		setupLighting()
	end

	setupWorldFeatures()

	local function setupGunChams()
		local secondaryColor = worldTab
		local chamsSection = { Name = "Gun Chams", Side = "Left" }
		local primaryColor = (secondaryColor:Section(chamsSection))
		local gunChams = {
			Enabled = false,
			Color = Color3.fromRGB(100, 149, 237),
			TargetColor = Color3.fromRGB(100, 149, 237),
			Alpha = 0,
			TargetAlpha = 0,
			Material = "Neon",
			NoTexture = true,
			Mode = "Material",
			HighlightOutlineColor = Color3.fromRGB(255, 255, 255),
			HighlightOutlineAlpha = 0,
			HighlightInstance = nil,
			originals = {},
			conn = nil,
			charConn = nil,
			toolConn = nil,
			tweenConn = nil,
			SkipTransparencyThreshold = 0.99,
			ColorLerpSpeed = 0.12
		}
		local list = (table.create(9))
		list[1] = "Neon"
		list[2] = "ForceField"
		list[3] = "Glass"
		list[4] = "SmoothPlastic"
		list[5] = "Plastic"
		list[6] = "Metal"
		list[7] = "DiamondPlate"
		list[8] = "Foil"
		list[9] = "Ice"
	
		local function getGunParts(object)
			local data = {}
			if object:IsA("BasePart") or object:IsA("MeshPart") or object:IsA("SpecialMesh") then
				table.insert(data, object)
			end
			for _, descendant in ipairs(object:GetDescendants()) do
				if descendant:IsA("BasePart") or descendant:IsA("MeshPart") or descendant:IsA("SpecialMesh") then
					table.insert(data, descendant)
				end
			end
			return data
		end
	
		local function rememberGunPart(part)
			if gunChams.originals[part] then
				return
			end

			local originalTransparency
			local skipTransparency = false
			if part:IsA("BasePart") or part:IsA("MeshPart") then
				originalTransparency = part.Transparency
				skipTransparency = originalTransparency >= gunChams.SkipTransparencyThreshold
			end

			local textureId
			if part:IsA("MeshPart") then
				textureId = part.TextureID
			elseif part:IsA("SpecialMesh") then
				textureId = part.TextureId
			end

			gunChams.originals[part] = {
				Color = part:IsA("BasePart") and part.Color or nil,
				BrickColor = part:IsA("BasePart") and part.BrickColor or nil,
				Material = part:IsA("BasePart") and part.Material or nil,
				TextureID = textureId,
				Transparency = originalTransparency,
				SkipTransparency = skipTransparency
			}
		end


		local function applyPartChams(part, forceInvisible)
			rememberGunPart(part)
			local original = gunChams.originals[part]

			pcall(function()
				if part:IsA("BasePart") or part:IsA("MeshPart") then
					part.Color = gunChams.Color
					part.Material = Enum.Material[gunChams.Material] or Enum.Material.Neon
					if not (original and original.SkipTransparency) then
						part.Transparency = forceInvisible and 1 or gunChams.Alpha
					end
				end
				if gunChams.NoTexture then
					if part:IsA("MeshPart") then
						part.TextureID = ""
					elseif part:IsA("SpecialMesh") then
						part.TextureId = ""
					end
				end
			end)
		end


		local function updateGunTween()
			if gunChams.tweenConn then
				gunChams.tweenConn:Disconnect()
			end
			gunChams.tweenConn = RunService.RenderStepped:Connect(function(deltaTime)
				if not gunChams.Enabled then
					return
				end
				local speed = math.clamp(deltaTime / math.max(gunChams.ColorLerpSpeed, 0.001), 0, 1)
				gunChams.Color = gunChams.Color:Lerp(gunChams.TargetColor, speed)
				gunChams.Alpha = gunChams.Alpha + (gunChams.TargetAlpha - gunChams.Alpha) * speed
			end)
		end
	
		local function disconnectGunTween()
			if gunChams.tweenConn then
				gunChams.tweenConn:Disconnect()
				gunChams.tweenConn = nil
			end
		end
	
		local function restoreGunPart(part)
			local original = gunChams.originals[part]
			if not original then
				return
			end

			pcall(function()
				if part:IsA("BasePart") or part:IsA("MeshPart") then
					if original.Color then
						part.Color = original.Color
					end
					if original.Material then
						part.Material = original.Material
					end
					if original.Transparency ~= nil and not original.SkipTransparency then
						part.Transparency = original.Transparency
					end
				end
				if original.TextureID then
					if part:IsA("MeshPart") then
						part.TextureID = original.TextureID
					elseif part:IsA("SpecialMesh") then
						part.TextureId = original.TextureID
					end
				end
			end)
			gunChams.originals[part] = nil
		end


		local function getGunModels()
			local models = {}
			local character = LocalPlayer.Character
			if not character then
				return models
			end

			local equippedTools = {}
			for _, child in ipairs(character:GetChildren()) do
				if child:IsA("Tool") then
					models[#models + 1] = { root = child, forceInvisible = false }
					equippedTools[child.Name] = true
				end
			end

			local displayItems = character:FindFirstChild("DisplayItems")
			if displayItems then
				for _, displayItem in ipairs(displayItems:GetChildren()) do
					local parts = displayItem:FindFirstChild("Parts")
					if parts then
						for _, partFolder in ipairs(parts:GetChildren()) do
							local model = partFolder:FindFirstChild("Model")
							if model then
								local handle = model:FindFirstChild("Handle") or model:FindFirstChildWhichIsA("BasePart")
								if handle then
									models[#models + 1] = {
										root = handle.Parent or handle,
										forceInvisible = equippedTools[displayItem.Name] == true
									}
								end
							end
						end
					end
				end
			end
			return models
		end


		local function restoreGunChams()
			for result, _ in pairs(gunChams.originals) do
				restoreGunPart(result)
			end
			gunChams.originals = {}
		end
	
		local function applyGunChams()
			local models = getGunModels()
			if gunChams.Mode == "Material" and gunChams.Enabled then
				for _, item in ipairs(models) do
					for _, part in ipairs(getGunParts(item.root)) do
						applyPartChams(part, item.forceInvisible)
					end
				end
			else
				restoreGunChams()
			end

			if gunChams.Mode == "Highlight" and gunChams.Enabled then
				if gunChams.HighlightInstance and not gunChams.HighlightInstance.Parent then
					pcall(function()
						gunChams.HighlightInstance:Destroy()
					end)
					gunChams.HighlightInstance = nil
				end
				if not gunChams.HighlightInstance then
					gunChams.HighlightInstance = Instance.new("Highlight")
					gunChams.HighlightInstance.Name = "GunHighlight"
				end

				local gunHighlight = gunChams.HighlightInstance
				gunHighlight.FillColor = gunChams.Color
				gunHighlight.FillTransparency = gunChams.Alpha
				gunHighlight.OutlineColor = gunChams.HighlightOutlineColor
				gunHighlight.OutlineTransparency = gunChams.HighlightOutlineAlpha
				gunHighlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop

				local viewModel = workspace.CurrentCamera:FindFirstChild("ViewModel")
				viewModel = viewModel and viewModel:FindFirstChild("Tool") or nil
				local adornee = viewModel or (models[1] and models[1].root)
				if adornee then
					pcall(function()
						gunHighlight.Adornee = adornee
						gunHighlight.Parent = adornee
					end)
				end
			elseif gunChams.HighlightInstance then
				pcall(function()
					gunChams.HighlightInstance:Destroy()
				end)
				gunChams.HighlightInstance = nil
			end
		end


		local function enableGunChams()
			applyGunChams()
			updateGunTween()
	
			local function gunChamsStep()
				if not gunChams.Enabled then
					return
				end
				applyGunChams()
			end
	
			gunChams.conn = (RunService.RenderStepped:Connect(gunChamsStep))
	
			local function onGunChamsCharacter()
				task.wait(1)
				if gunChams.Enabled then
					applyGunChams()
				end
			end
	
			gunChams.charConn = (LocalPlayer.CharacterAdded:Connect(onGunChamsCharacter))
		end
	
		local function disableGunChams()
			if gunChams.conn then
				gunChams.conn:Disconnect()
				gunChams.conn = nil
			end
			if gunChams.charConn then
				gunChams.charConn:Disconnect()
				gunChams.charConn = nil
			end
			disconnectGunTween()
			if gunChams.HighlightInstance then
				gunChams.HighlightInstance:Destroy()
				gunChams.HighlightInstance = nil
			end
			restoreGunChams()
		end
	
		local data = nil
		local makeToggle = primaryColor.Toggle
		local enabledSettings = { Name = "Enabled", Flag = "GunChamsEnabled", Default = false }
	
		function enabledSettings.Callback(enabled)
			gunChams.Enabled = enabled
			if enabled then
				enableGunChams()
			else
				disableGunChams()
			end
		end
	
		local enabledToggle = (makeToggle(primaryColor, enabledSettings))
		local color = {
			Name = "Color",
			Flag = "GunChamsColor",
			Color = Color3.fromRGB(100, 149, 237),
			Alpha = 0
		}
	
	
		function color.Callback(chamColor, alpha)
			gunChams.TargetColor = chamColor
			gunChams.Color = chamColor
			if alpha ~= nil then
				gunChams.TargetAlpha = alpha
				gunChams.Alpha = alpha
			end
			if gunChams.Enabled then
				applyGunChams()
			end
		end
	
		enabledToggle:Colorpicker(color)
		local modeDropdown = { Name = "Mode", Flag = "GunChamsMode" }
		local modes = (table.create(2))
		modes[1] = "Material"
		modes[2] = "Highlight"
		modeDropdown.Options = modes
		modeDropdown.Default = "Material"
		modeDropdown.Multi = false
	
		function modeDropdown.Callback(mode)
			gunChams.Mode = mode
			if data and data.Items and data.Items.Section then
				data.Items.Section.Visible = mode == "Highlight"
			end
			if gunChams.Enabled then
				applyGunChams()
			end
		end
	
		primaryColor:Dropdown(modeDropdown)
		local materialDropdown = {
			Name = "Material",
			Flag = "GunChamsMaterial",
			Options = list,
			Default = "Neon",
			Multi = false
		}
	
		function materialDropdown.Callback(mode)
			gunChams.Material = mode
			if gunChams.Enabled then
				applyGunChams()
			end
		end
	
		primaryColor:Dropdown(materialDropdown)
		local highlight = worldTab
		local highlightSettingsSection = { Name = "Gun Highlight Settings", Side = "Left" }
		data = (highlight:Section(highlightSettingsSection))
		data.Items.Section.Visible = false
		local update = data.Toggle
		local outlineOptions = { Name = "Outline", Flag = "GunChamsHLOutline", Default = false }
	
		function outlineOptions.Callback(value)
			if value then
				local savedOutlineAlpha = gunChams._savedOutlineAlpha
				if not savedOutlineAlpha then
					savedOutlineAlpha = 0
				end
				gunChams.HighlightOutlineAlpha = savedOutlineAlpha
			else
				gunChams.HighlightOutlineAlpha = 1
			end
			if gunChams.Enabled then
				applyGunChams()
			end
		end
	
		local color = (update(data, outlineOptions))
		local outlineColor = {
			Name = "Outline Color",
			Flag = "GunChamsHighlightOutline",
			Color = Color3.fromRGB(255, 255, 255),
			Alpha = 0
		}
	
		function outlineColor.Callback(color, alpha)
			gunChams.HighlightOutlineColor = color
			if alpha then
				gunChams._savedOutlineAlpha = alpha
				if ui.Flags.GunChamsHLOutline then
					gunChams.HighlightOutlineAlpha = alpha
				end
			end
			if gunChams.Enabled then
				applyGunChams()
			end
		end
	
		color:Colorpicker(outlineColor)
	end

	setupGunChams()

	local function setupArmChams(...)
		local armControls = worldTab:Section({ Name = "Arms", Side = "Left" })
		local materials = {
			"Neon",
			"ForceField",
			"Glass",
			"SmoothPlastic",
			"Plastic",
			"Metal",
			"DiamondPlate",
			"Foil",
			"Ice"
		}
		local arms = {
			Left = {
				Enabled = false,
				Color = Color3.fromRGB(255, 200, 150),
				TargetColor = Color3.fromRGB(255, 200, 150),
				Alpha = 0,
				TargetAlpha = 0,
				Material = "SmoothPlastic",
				origColor = nil,
				origMat = nil,
				origAlpha = nil,
				partName = "Left Arm"
			},
			Right = {
				Enabled = false,
				Color = Color3.fromRGB(255, 200, 150),
				TargetColor = Color3.fromRGB(255, 200, 150),
				Alpha = 0,
				TargetAlpha = 0,
				Material = "SmoothPlastic",
				origColor = nil,
				origMat = nil,
				origAlpha = nil,
				partName = "Right Arm"
			}
		}
		local armConnection = nil

		local function findArmPart(armState)
			local viewModel = workspace.CurrentCamera:FindFirstChild("ViewModel")
			if viewModel then
				local viewModelArm = viewModel:FindFirstChild(armState.partName)
				if viewModelArm then
					return viewModelArm, false
				end
			end
			local character = LocalPlayer.Character
			if character then
				local characterArm = character:FindFirstChild(armState.partName)
				if characterArm then
					return characterArm, true
				end
			end
			return nil, false
		end

		local function isThirdPerson()
			local character = LocalPlayer.Character
			local rootPart = character and character:FindFirstChild("HumanoidRootPart")
			if not rootPart then
				return false
			end
			return (workspace.CurrentCamera.CFrame.Position - rootPart.Position).Magnitude > 3
		end

		local function applyArmChams(armState)
			local part = findArmPart(armState)
			if not part then
				return
			end
			pcall(function()
				if armState.origColor == nil then
					armState.origColor = part.Color
					armState.origMat = part.Material
					armState.origAlpha = part.Transparency
				end
				part.Color = armState.Color
				part.Material = Enum.Material[armState.Material] or Enum.Material.SmoothPlastic
				part.Transparency = armState.Alpha
			end)
		end

		local function restoreArmChams(armState)
			local viewModel = workspace.CurrentCamera:FindFirstChild("ViewModel")
			if viewModel then
				local viewModelArm = viewModel:FindFirstChild(armState.partName)
				if viewModelArm then
					pcall(function()
						viewModelArm.Color = armState.origVMColor or viewModelArm.Color
						viewModelArm.Material = armState.origVMMat or viewModelArm.Material
						viewModelArm.Transparency = armState.origVMAlpha ~= nil and armState.origVMAlpha or viewModelArm.Transparency
						viewModelArm.LocalTransparencyModifier = 0
					end)
				end
			end
			local character = LocalPlayer.Character
			if character then
				local characterArm = character:FindFirstChild(armState.partName)
				if characterArm then
					pcall(function()
						characterArm.Color = armState.origCharColor or characterArm.Color
						characterArm.Material = armState.origCharMat or characterArm.Material
						characterArm.Transparency = armState.origCharAlpha ~= nil and armState.origCharAlpha or characterArm.Transparency
						characterArm.LocalTransparencyModifier = 0
					end)
				end
			end
			armState.origVMColor = nil
			armState.origVMMat = nil
			armState.origVMAlpha = nil
			armState.origCharColor = nil
			armState.origCharMat = nil
			armState.origCharAlpha = nil
		end

		local function refreshArms()
			local thirdPerson = isThirdPerson()
			for _, armState in pairs(arms) do
				if armState.Enabled then
					local viewModel = workspace.CurrentCamera:FindFirstChild("ViewModel")
					local viewModelArm = viewModel and viewModel:FindFirstChild(armState.partName)
					if viewModelArm then
						pcall(function()
							if armState.origVMColor == nil then
								armState.origVMColor = viewModelArm.Color
								armState.origVMMat = viewModelArm.Material
								armState.origVMAlpha = viewModelArm.Transparency
							end
							viewModelArm.LocalTransparencyModifier = thirdPerson and 1 or 0
							if thirdPerson then
								viewModelArm.Color = armState.origVMColor
								viewModelArm.Material = armState.origVMMat
								viewModelArm.Transparency = armState.origVMAlpha
							else
								viewModelArm.Color = armState.Color
								viewModelArm.Material = Enum.Material[armState.Material] or Enum.Material.SmoothPlastic
								viewModelArm.Transparency = armState.Alpha
							end
						end)
					end

					local character = LocalPlayer.Character
					local characterArm = character and character:FindFirstChild(armState.partName)
					if characterArm then
						pcall(function()
							if armState.origCharColor == nil then
								armState.origCharColor = characterArm.Color
								armState.origCharMat = characterArm.Material
								armState.origCharAlpha = characterArm.Transparency
							end
							characterArm.LocalTransparencyModifier = thirdPerson and 0 or 1
							if thirdPerson then
								characterArm.Color = armState.Color
								characterArm.Material = Enum.Material[armState.Material] or Enum.Material.SmoothPlastic
								characterArm.Transparency = armState.Alpha
							else
								characterArm.Color = armState.origCharColor
								characterArm.Material = armState.origCharMat
								characterArm.Transparency = armState.origCharAlpha
							end
						end)
					end
				end
			end
		end

		local function startArmLoop()
			if not armConnection then
				armConnection = RunService.RenderStepped:Connect(refreshArms)
			end
		end

		local function stopArmLoop()
			if not arms.Left.Enabled and not arms.Right.Enabled and armConnection then
				armConnection:Disconnect()
				armConnection = nil
			end
		end

		local leftArmSettings = { Name = "Left Arm", Flag = "ArmsLeftEnabled", Default = false }
		function leftArmSettings.Callback(enabled)
			arms.Left.Enabled = enabled
			if enabled then
				startArmLoop()
			else
				restoreArmChams(arms.Left)
				stopArmLoop()
			end
		end

		local leftArmControl = armControls:Toggle(leftArmSettings)
		local leftArmColor = {
			Name = "Left Arm Color",
			Flag = "ArmsLeftColor",
			Color = Color3.fromRGB(255, 200, 150),
			Alpha = 0
		}
		function leftArmColor.Callback(color, alpha)
			arms.Left.TargetColor = color
			arms.Left.Color = color
			if alpha ~= nil then
				arms.Left.TargetAlpha = alpha
				arms.Left.Alpha = alpha
			end
			if arms.Left.Enabled then
				applyArmChams(arms.Left)
			end
		end
		leftArmControl:Colorpicker(leftArmColor)

		local leftArmMaterialDropdown = {
			Name = "Left Arm Material",
			Flag = "ArmsLeftMaterial",
			Options = materials,
			Default = "SmoothPlastic",
			Multi = false
		}
		function leftArmMaterialDropdown.Callback(mode)
			arms.Left.Material = mode
			if arms.Left.Enabled then
				applyArmChams(arms.Left)
			end
		end
		armControls:Dropdown(leftArmMaterialDropdown)

		local rightArmSettings = { Name = "Right Arm", Flag = "ArmsRightEnabled", Default = false }
		function rightArmSettings.Callback(enabled)
			arms.Right.Enabled = enabled
			if enabled then
				startArmLoop()
			else
				restoreArmChams(arms.Right)
				stopArmLoop()
			end
		end

		local rightArmControl = armControls:Toggle(rightArmSettings)
		local rightArmColor = {
			Name = "Right Arm Color",
			Flag = "ArmsRightColor",
			Color = Color3.fromRGB(255, 200, 150),
			Alpha = 0
		}
		function rightArmColor.Callback(color, alpha)
			arms.Right.TargetColor = color
			arms.Right.Color = color
			if alpha ~= nil then
				arms.Right.TargetAlpha = alpha
				arms.Right.Alpha = alpha
			end
			if arms.Right.Enabled then
				applyArmChams(arms.Right)
			end
		end
		rightArmControl:Colorpicker(rightArmColor)

		local rightArmMaterialDropdown = {
			Name = "Right Arm Material",
			Flag = "ArmsRightMaterial",
			Options = materials,
			Default = "SmoothPlastic",
			Multi = false
		}
		function rightArmMaterialDropdown.Callback(mode)
			arms.Right.Material = mode
			if arms.Right.Enabled then
				applyArmChams(arms.Right)
			end
		end
		armControls:Dropdown(rightArmMaterialDropdown)
	end

	setupArmChams()
	ui:Configs(window)
	local loadedMessage = { Name = "Loaded! discord.gg/shieldgang loaded successfully", LifeTime = 5 }
	UILibNotifications:Create(loadedMessage)
end

setupFeatures()
