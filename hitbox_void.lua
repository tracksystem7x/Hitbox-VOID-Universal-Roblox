if getgenv then
	getgenv().VoidPainelSession = (getgenv().VoidPainelSession or 0) + 1
	getgenv().UniversalTargetLockLoaded = true
	getgenv().UniversalTargetLockActive = false
end
local MINHA_SESSAO = getgenv and getgenv().VoidPainelSession or 1

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local StatsService = game:GetService("Stats")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local CF_RETORNO_FIXO = CFrame.new(120.32, 4.25, -51.51) * CFrame.fromEulerAnglesYXZ(0, math.rad(147), 0)

local GrabRemote = (function()
	local ok, rem = pcall(function()
		local pkgs = ReplicatedStorage:WaitForChild("Packages", 5)
		local knit = pkgs and pkgs:WaitForChild("Knit", 5)
		local svcs = knit and knit:WaitForChild("Services", 5)
		local combat = svcs and svcs:WaitForChild("CombatService", 5)
		local rf = combat and combat:WaitForChild("RF", 5)
		return rf and rf:WaitForChild("Grab", 5)
	end)
	return ok and rem or nil
end)()

local EH_HIGHSCHOOL_RP = (game.PlaceId == 112333343527957) or (game.GameId == 10394064134)
if not EH_HIGHSCHOOL_RP then
	local okInfo, info = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId) end)
	if okInfo and info and info.Name then
		local low = string.lower(info.Name)
		if string.find(low, "highschool experience", 1, true) or string.find(low, "high school experience", 1, true) then
			EH_HIGHSCHOOL_RP = true
		end
	end
end

local CFG = {
	KEY_ATALHO = Enum.KeyCode.E,
	KEY_KA = Enum.KeyCode.Q,
	KEY_PAINEL = Enum.KeyCode.J,
	KEY_ESPECIAL = Enum.KeyCode.C,
	KEY_GRAB_NATIVO = Enum.KeyCode.G,
	KEY_CANCEL_PVP = Enum.KeyCode.R,
	JANELA_ESP = 1.2,
	DIST_MAX = EH_HIGHSCHOOL_RP and 20 or 22,
	DIST_GRAB_ASSIST = 85.0,
	GRAB_PUXAR_DIST = 28.0,
	GRAB_JANELA_ALIGN = 0.30,
	GRAB_ATRASO_DISPARO = 0.09,
	ExtendedRange = 5000,
	GrabsPerFrame = 10,
	ParallelThreads = 4,
	MARGEM_TROCA = 9999,
	FIRMEZA_GIRO = 1.0,
	LOCK_SMOOTH_MIN = 0,
	LOCK_SMOOTH_MAX = 100,
	LOCK_SMOOTH_DEF = 25,
	ORBITAR = false,
	DIST_COSTAS = 3.2,
	DIST_MAX_COSTAS = 45,
	DIST_KA = EH_HIGHSCHOOL_RP and 28 or 32,
	MARGEM_KA = 25,
	DELAY_KA_NORM = 0.025,
	RAJADA_KA_NORM = 2,
	DELAY_CLK_NORM = 0.02,
	DELAY_KA_INV = 0.035,
	RAJADA_KA_INV = 2,
	DELAY_CLK_INV = 0.03,
	KA_PULSO = false,
	DUR_PULSO = 0.008,
	AUTOCLICK_JUNTO = true,
	WS_BASE = 16,
	JP_BASE = 50,
	JP_FATOR = 0.08,
	INV_PROF = 4.18,
	COR_PISO = Color3.fromRGB(196, 154, 108),
	SPEED_MIN = 1,
	SPEED_MAX = 200,
	MODOS_SPEED = { "CFrame", "WalkSpeed", "AssemblyVel", "Hybrid (CF+WS)" },
	JUMP_MIN = 1,
	JUMP_MAX = 1000,
	HIT_DEF = 14,
	HIT_MAX = 28,
	HIT_TRANS = 0.85,
	HIT_OFFSET_Y = -0.75,
	COR_HIT = Color3.fromRGB(255, 255, 255),

	ROXO = Color3.fromRGB(116, 46, 232),
	ROXO_NEXUS = Color3.fromRGB(152, 98, 255),
	ROXO_SUAVE = Color3.fromRGB(224, 204, 255),
	CINZA = Color3.fromRGB(22, 18, 36),
	FUNDO_PAINEL = Color3.fromRGB(6, 5, 11),
	FUNDO_CARD = Color3.fromRGB(14, 11, 24),
	FUNDO_TOPO = Color3.fromRGB(16, 10, 28),
	FUNDO_RODAPE = Color3.fromRGB(12, 8, 20),
	ROXO_ON = Color3.fromRGB(112, 38, 224),

	PAINEL_W = 426,
	PAINEL_H = 678,
	POS_PAINEL = UDim2.new(1, -444, 1, -692),
	ESP_MAX_DIST = 350,
}

local S = {
	ativo = false,
	lockOn = true,
	lockSmooth = CFG.LOCK_SMOOTH_DEF,
	pvpLoop = false,
	backCostas = false,
	grabAssist = true,
	spamGrab = false,
	voidGrab = false,
	antiVoid = true,
	grabDist = math.clamp(math.floor((CFG.DIST_GRAB_ASSIST or 85) + 0.5), 1, 100),
	grabPullDist = math.clamp(math.floor((CFG.GRAB_PUXAR_DIST or 28) + 0.5), 1, 100),
	antiRag = EH_HIGHSCHOOL_RP and true or false,
	antiGrab = EH_HIGHSCHOOL_RP and true or false,
	deathTp = false,
	noSlow = false,
	mouseLivre = false,
	ka = false,
	fighting = false,
	noAnim = false,
	fundoAnimado = true,
	inv = false,
	posInv = nil,
	yawInv = 0,
	ancCam = nil,
	cacheParts = {},
	cacheChar = nil,
	hudLosango = true,
	hudStats = true,
	speedOn = false,
	speedVal = 1,
	speedIdx = 1,
	wsOrig = nil,
	jumpOn = false,
	jumpVal = 1,
	jpOrig = nil,
	boostFps = false,
	alvo = nil,
	alvoPvp = nil,
	alvoKa = nil,
	alvoTrava = nil,
	alvoHitProx = nil,
	tKa = 0,
	tClk = 0,
	tScan = 0,
	cacheAlvos = {},
	tJanelaHit = 0,
	tJanelaGrab = 0,
	alvoGrabTravado = nil,
	tSyncCombat = 0,
	hitOn = false,
	hitVis = true,
	hitSize = CFG.HIT_DEF,
	amg = "",
	focus = "",
	backFilt = "",
	tEsp = 0,
	tEspSize = 0,
	espOn = false,
	espName = true,
	espHp = true,
	espBody = true,
}

local snapInv = { transp = {}, partTransp = {}, size = {}, cm = {}, acc = {}, dec = {}, mesh = {}, roupa = {} }
local origRoot, ultEstRoot, marcPlr, animConns, espObjs = {}, {}, {}, {}, {}
local zeroedOutrosRoot = {}
local hitboxCirclePart = nil
local tEsp, tToggleKa, pulsoAte, yawAntes, yawPulso, posMorte, mortaVida, snapGraf, ignHit = 0, 0, 0, nil, nil, nil, false, nil, false
local kaToken = 0
local spamToken = 0
local spamFrameConn = nil
local reverseVoidAtivoFlag = false
local ultimoUsoGrabProprio = 0
local disparandoGrabSintetico = false
local tpGrabToken = 0
local UI = {}

local function estaDigitando()
	local ok, tb = pcall(function() return UserInputService:GetFocusedTextBox() end)
	return ok and tb ~= nil
end

local parentGui = (function()
	local ok, res = pcall(function()
		local t = Instance.new("ScreenGui")
		t.Name = "LockGuiTest"
		t.Parent = CoreGui
		t:Destroy()
		return CoreGui
	end)
	if ok and res then return res end
	return LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5)
end)()

local function resetarPersonagem()
	local ch = LocalPlayer.Character
	if not ch then return end
	local hum = ch:FindFirstChildOfClass("Humanoid")
	pcall(function()
		if hum then
			hum.Health = 0
			hum:ChangeState(Enum.HumanoidStateType.Dead)
		end
		ch:BreakJoints()
	end)
end

local function updInvUI(on)
	if UI.btnInv then
		UI.btnInv.Text = on and "Invisível: ON" or "Invisível: OFF"
		UI.btnInv.BackgroundColor3 = on and CFG.ROXO_ON or CFG.CINZA
	end
end

local function updKaUI(on)
	if UI.btnKa then
		UI.btnKa.Text = on and "Kill Aura (Q): ON" or "Kill Aura (Q): OFF"
		UI.btnKa.BackgroundColor3 = on and CFG.ROXO_ON or CFG.CINZA
	end
	if UI.kaDot then UI.kaDot.BackgroundColor3 = on and Color3.fromRGB(35, 215, 100) or Color3.fromRGB(225, 50, 50) end
	if UI.kaLbl then
		UI.kaLbl.Text = on and "KILL AURA: ON" or "KILL AURA: OFF"
		UI.kaLbl.TextColor3 = on and Color3.fromRGB(95, 245, 140) or Color3.fromRGB(245, 85, 85)
	end
	if UI.kaStr then UI.kaStr.Color = on and Color3.fromRGB(70, 225, 120) or CFG.ROXO end
end

local syncHitMarc

local function limparAlvoTrava()
	S.alvoTrava = nil
	S.alvoKa = nil
	S.alvo = nil
end

local function setKa(on)
	local now = os.clock()
	if (now - tToggleKa) < 0.05 and on ~= S.ka then return end
	tToggleKa = now
	kaToken += 1
	S.ka = not not on
	S.tKa = 0
	if not S.ka then
		S.alvoKa, pulsoAte, yawAntes, yawPulso = nil, 0, nil, nil
		if not S.ativo and not S.pvpLoop then
			S.alvoTrava = nil
		end
	end
	updKaUI(S.ka)
	if syncHitMarc then pcall(syncHitMarc) end
end

local PAL_FIGHT = { "fight", "pvp", "combat", "incombat", "battle", "brawl", "arena", "court", "quadra", "zone", "ragdoll", "safe" }
local function nomeFight(n)
	if not n or n == "" then return false end
	local low = string.lower(n)
	for _, p in ipairs(PAL_FIGHT) do
		if string.find(low, p, 1, true) then return true end
	end
	return false
end

local function libCombate(char, hum)
	if hum then
		pcall(function()
			if hum.Sit then hum.Sit = false end
			if hum.PlatformStand then hum.PlatformStand = false end
			if not S.inv then
				local st = hum:GetState()
				if st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Physics then
					hum:ChangeState(Enum.HumanoidStateType.GettingUp)
				end
			end
		end)
	end
	if char then
		for _, item in ipairs(char:GetChildren()) do
			if item:IsA("Tool") and not item.Enabled then
				pcall(function() item.Enabled = true end)
			end
		end
	end
end

local function updFightUI()
	if UI.btnFight then
		UI.btnFight.Text = S.fighting and "Combate: ON" or "Combate: OFF"
		UI.btnFight.BackgroundColor3 = S.fighting and CFG.ROXO_ON or CFG.CINZA
	end
end

local function updMouseLivreUI()
	if UI.btnMouseLivre then
		UI.btnMouseLivre.Text = S.mouseLivre and "Mouse Livre: ON" or "Mouse Livre: OFF"
		UI.btnMouseLivre.BackgroundColor3 = S.mouseLivre and CFG.ROXO_ON or CFG.CINZA
	end
end

local function aplMouseLivre()
	if not S.mouseLivre then return end
	pcall(function()
		local rmbSegurado = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
		if rmbSegurado then
			if UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCurrentPosition then
				UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
			end
		else
			if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
				UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			end
		end
		if not UserInputService.MouseIconEnabled then
			UserInputService.MouseIconEnabled = true
		end
	end)
end

local function setMouseLivre(on)
	S.mouseLivre = not not on
	updMouseLivreUI()
	if S.mouseLivre then
		aplMouseLivre()
	end
end

local function setFighting(on)
	S.fighting = not not on
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")

	local function aj(c)
		if not c then return end
		for _, d in ipairs(c:GetDescendants()) do
			local ln = string.lower(d.Name or "")
			if d:IsA("BoolValue") and nomeFight(d.Name) then
				pcall(function()
					if string.find(ln, "safe", 1, true) then
						d.Value = not S.fighting
					else
						d.Value = S.fighting
					end
				end)
			elseif d:IsA("StringValue") and nomeFight(d.Name) then
				pcall(function() d.Value = S.fighting and "Fighting" or "" end)
			elseif (d:IsA("NumberValue") or d:IsA("IntValue")) and nomeFight(d.Name) and not string.find(ln, "safe", 1, true) then
				pcall(function() d.Value = S.fighting and 1 or 0 end)
			end
		end
	end

	pcall(function()
		LocalPlayer:SetAttribute("Fighting", S.fighting)
		LocalPlayer:SetAttribute("InCombat", S.fighting)
		LocalPlayer:SetAttribute("Combat", S.fighting)
		if char then
			char:SetAttribute("Fighting", S.fighting)
			char:SetAttribute("InCombat", S.fighting)
			char:SetAttribute("Combat", S.fighting)
		end
	end)

	aj(LocalPlayer)
	aj(char)
	libCombate(char, hum)

	if not S.fighting and hum then
		pcall(function()
			hum.WalkSpeed = math.max(hum.WalkSpeed, CFG.WS_BASE)
			hum.PlatformStand = false
			hum.Sit = false
			hum:ChangeState(Enum.HumanoidStateType.Running)
		end)
	end

	updFightUI()
end

local function syncCombate(now)
	local t = now or os.clock()
	if (t - S.tSyncCombat) < 0.35 then return end
	S.tSyncCombat = t
	local char = LocalPlayer.Character
	libCombate(char, char and char:FindFirstChildOfClass("Humanoid"))
end

local function setOptFps(on)
	S.boostFps = not not on
	if S.boostFps then
		if not snapGraf then snapGraf = { GlobalShadows = Lighting.GlobalShadows } end
		pcall(function()
			Lighting.GlobalShadows = false
			Lighting.EnvironmentSpecularScale = 0
			Lighting.EnvironmentDiffuseScale = 0
			for _, o in ipairs(Lighting:GetChildren()) do
				if o:IsA("PostEffect") or o:IsA("Atmosphere") or o:IsA("Clouds") then o.Enabled = false end
			end
		end)
		pcall(function() if settings and settings().Rendering then settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end end)
		pcall(function()
			local ws = workspace
			if ws.Terrain then
				ws.Terrain.Decoration = false
				ws.Terrain.WaterWaveSize = 0
				ws.Terrain.WaterWaveSpeed = 0
				ws.Terrain.WaterReflectance = 0
				ws.Terrain.WaterTransparency = 1
			end
			for _, d in ipairs(ws:GetDescendants()) do
				if d:IsA("ParticleEmitter") or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles") or d:IsA("Trail") or d:IsA("Beam") then
					d.Enabled = false
				elseif d:IsA("Decal") or d:IsA("Texture") then
					d.Transparency = math.max(d.Transparency, 0.85)
				elseif d:IsA("BasePart") then
					d.CastShadow = false
				end
			end
		end)
		pcall(function() if setfpscap then setfpscap(60) end end)
		pcall(function() if collectgarbage then collectgarbage("collect") end end)
	elseif snapGraf then
		pcall(function()
			Lighting.GlobalShadows = snapGraf.GlobalShadows
			for _, o in ipairs(Lighting:GetChildren()) do
				if o:IsA("PostEffect") or o:IsA("Atmosphere") or o:IsA("Clouds") then o.Enabled = true end
			end
		end)
		pcall(function() if settings and settings().Rendering then settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic end end)
	end
end

local function lerPing()
	local ok, v = pcall(function()
		local net = StatsService and StatsService:FindFirstChild("Network")
		local item = net and net:FindFirstChild("ServerStatsItem")
		local p = item and item:FindFirstChild("Data Ping")
		if p and typeof(p.GetValue) == "function" then return p:GetValue() end
		return nil
	end)
	if ok and typeof(v) == "number" and v >= 0 then return math.floor(v + 0.5) end
	return nil
end

local function criarHud()
	if not parentGui then return end
	local ant = parentGui:FindFirstChild("UniversalLockDiamondHUD")
	if ant then ant:Destroy() end
	local gui = Instance.new("ScreenGui")
	gui.Name = "UniversalLockDiamondHUD"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.Enabled = S.hudLosango
	gui.Parent = parentGui

	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(0, 126, 0, 56)
	holder.Position = UDim2.new(0, 14, 0, 66)
	holder.BackgroundTransparency = 1
	holder.Parent = gui

	local los = Instance.new("Frame")
	los.Size = UDim2.new(0, 22, 0, 22)
	los.Position = UDim2.new(0, 17, 0, 17)
	los.AnchorPoint = Vector2.new(0.5, 0.5)
	los.Rotation = 45
	los.BackgroundColor3 = Color3.fromRGB(220, 45, 45)
	los.BorderSizePixel = 0
	los.Parent = holder
	local st = Instance.new("UIStroke")
	st.Color = Color3.fromRGB(255, 255, 255)
	st.Thickness = 1.5
	st.Transparency = 0.25
	st.Parent = los

	local lblSt = Instance.new("TextLabel")
	lblSt.Size = UDim2.new(0, 64, 0, 22)
	lblSt.Position = UDim2.new(0, 36, 0, 17)
	lblSt.AnchorPoint = Vector2.new(0, 0.5)
	lblSt.BackgroundTransparency = 1
	lblSt.Text = "OFF"
	lblSt.TextColor3 = Color3.fromRGB(235, 65, 65)
	lblSt.TextStrokeTransparency = 0.2
	lblSt.Font = Enum.Font.GothamBold
	lblSt.TextSize = 13
	lblSt.TextXAlignment = Enum.TextXAlignment.Left
	lblSt.Parent = holder

	local stats = Instance.new("TextLabel")
	stats.Size = UDim2.new(1, 0, 0, 18)
	stats.Position = UDim2.new(0, 4, 0, 35)
	stats.BackgroundTransparency = 1
	stats.Text = "FPS: -- | -- MS"
	stats.TextColor3 = Color3.fromRGB(235, 235, 245)
	stats.TextStrokeTransparency = 0.25
	stats.Font = Enum.Font.GothamBold
	stats.TextSize = 11
	stats.TextXAlignment = Enum.TextXAlignment.Left
	stats.Visible = S.hudStats
	stats.Parent = holder

	local badge = Instance.new("Frame")
	badge.Size = UDim2.new(0, 134, 0, 25)
	badge.Position = UDim2.new(0, 14, 0, 126)
	badge.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
	badge.BackgroundTransparency = 0.12
	badge.BorderSizePixel = 0
	badge.Parent = gui
	Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 6)
	local kaStr = Instance.new("UIStroke")
	kaStr.Color = CFG.ROXO
	kaStr.Thickness = 1.4
	kaStr.Parent = badge

	local dot = Instance.new("Frame")
	dot.Size = UDim2.new(0, 10, 0, 10)
	dot.Position = UDim2.new(0, 12, 0.5, 0)
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.BackgroundColor3 = Color3.fromRGB(225, 50, 50)
	dot.BorderSizePixel = 0
	dot.Parent = badge
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

	local kaLbl = Instance.new("TextLabel")
	kaLbl.Size = UDim2.new(1, -26, 1, 0)
	kaLbl.Position = UDim2.new(0, 24, 0, 0)
	kaLbl.BackgroundTransparency = 1
	kaLbl.Text = "KILL AURA: OFF"
	kaLbl.TextColor3 = Color3.fromRGB(245, 85, 85)
	kaLbl.TextStrokeTransparency = 0.15
	kaLbl.Font = Enum.Font.GothamBlack
	kaLbl.TextSize = 11
	kaLbl.TextXAlignment = Enum.TextXAlignment.Left
	kaLbl.Parent = badge

	UI.hudGui, UI.los, UI.lblSt, UI.stats, UI.kaDot, UI.kaLbl, UI.kaStr = gui, los, lblSt, stats, dot, kaLbl, kaStr
	updKaUI(S.ka)
end
criarHud()

local function updLockUI(on)
	if UI.los then UI.los.BackgroundColor3 = on and Color3.fromRGB(35, 205, 95) or Color3.fromRGB(220, 45, 45) end
	if UI.lblSt then
		UI.lblSt.Text = on and "ON" or "OFF"
		UI.lblSt.TextColor3 = on and Color3.fromRGB(70, 235, 120) or Color3.fromRGB(235, 65, 65)
	end
	if UI.btnAuto then
		UI.btnAuto.Text = on and "AutoClick VOID (E): ON" or "AutoClick VOID (E): OFF"
		UI.btnAuto.BackgroundColor3 = on and CFG.ROXO_ON or CFG.CINZA
	end
end

local function setLock(on)
	S.ativo = not not on
	S.tClk = 0
	if not S.ativo then
		S.alvo = nil
		if not S.ka and not S.pvpLoop then S.alvoTrava = nil end
	end
	if getgenv then getgenv().UniversalTargetLockActive = S.ativo end
	updLockUI(S.ativo)
	if syncHitMarc then pcall(syncHitMarc) end
end
if getgenv then getgenv().SetTargetLockUI = updLockUI end
updLockUI(false)

local NOMES_MOV = { "idle", "walk", "run", "jump", "fall", "swim", "climb", "land", "freefall", "running", "walking" }
local PAL_ACAO = { "punch", "hit", "attack", "atk", "combat", "fight", "combo", "grab", "catch", "special", "ult", "skill", "ability", "g_", "kick", "slap" }

local function temPal(txt, list)
	if not txt or txt == "" then return false end
	local low = string.lower(txt)
	for _, p in ipairs(list) do
		if string.find(low, p, 1, true) then return true end
	end
	return false
end

local function ehMov(tr)
	if not tr then return false end
	local okP, pr = pcall(function() return tr.Priority end)
	if okP and pr and (pr == Enum.AnimationPriority.Core or pr == Enum.AnimationPriority.Idle or pr == Enum.AnimationPriority.Movement) then
		local nt = string.lower(tr.Name or "")
		local na = (tr.Animation and string.lower(tr.Animation.Name or "")) or ""
		if not temPal(nt, PAL_ACAO) and not temPal(na, PAL_ACAO) then return true end
	end
	local nt, na = tr.Name or "", (tr.Animation and tr.Animation.Name) or ""
	return (temPal(nt, NOMES_MOV) or temPal(na, NOMES_MOV)) and not temPal(nt, PAL_ACAO) and not temPal(na, PAL_ACAO)
end

local function cortarTrack(tr)
	if not S.noAnim or not tr or ehMov(tr) then return end
	local nt, na = tr.Name or "", (tr.Animation and tr.Animation.Name) or ""
	local okP, pr = pcall(function() return tr.Priority end)
	local ehAct = okP and pr and (pr == Enum.AnimationPriority.Action or pr == Enum.AnimationPriority.Action2 or pr == Enum.AnimationPriority.Action3 or pr == Enum.AnimationPriority.Action4)
	if temPal(nt, PAL_ACAO) or temPal(na, PAL_ACAO) or ehAct or ((os.clock() - tEsp) <= CFG.JANELA_ESP) then
		pcall(function() tr:Stop(0); tr:AdjustWeight(0, 0) end)
	end
end

local function limpAnim()
	for _, c in ipairs(animConns) do pcall(function() c:Disconnect() end) end
	table.clear(animConns)
end

local function checHumAnim(h)
	if not h then return end
	local an = h:FindFirstChildOfClass("Animator")
	if an then for _, tr in ipairs(an:GetPlayingAnimationTracks()) do cortarTrack(tr) end end
	for _, tr in ipairs(h:GetPlayingAnimationTracks()) do cortarTrack(tr) end
end

local function syncNoAnim()
	local ch = LocalPlayer.Character
	if not ch then return end
	local anim = ch:FindFirstChild("Animate")
	if anim and anim:IsA("LocalScript") and anim.Disabled then pcall(function() anim.Disabled = false end) end
	limpAnim()
	local h = ch:FindFirstChildOfClass("Humanoid")
	if S.noAnim then checHumAnim(h) end
	if h then
		local an = h:FindFirstChildOfClass("Animator")
		if an then table.insert(animConns, an.AnimationPlayed:Connect(cortarTrack)) end
		table.insert(animConns, h.AnimationPlayed:Connect(cortarTrack))
	end
end

local function setNoAnim(on)
	S.noAnim = not not on
	if UI.btnNoAnim then
		UI.btnNoAnim.Text = S.noAnim and "No Animation: ON" or "No Animation: OFF"
		UI.btnNoAnim.BackgroundColor3 = S.noAnim and CFG.ROXO_ON or CFG.CINZA
	end
	syncNoAnim()
end

local function getPartsCache(ch)
	if not ch then return {} end
	if S.cacheChar == ch and #S.cacheParts > 0 then return S.cacheParts end
	S.cacheChar = ch
	table.clear(S.cacheParts)
	for _, d in ipairs(ch:GetDescendants()) do
		if d:IsA("Accessory") or d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") or d:IsA("SpecialMesh") or d:IsA("Shirt") or d:IsA("Pants") or d:IsA("ShirtGraphic") or d:IsA("CharacterMesh") then
			table.insert(S.cacheParts, d)
		end
	end
	return S.cacheParts
end

local function destAnc()
	if S.ancCam then pcall(function() S.ancCam:Destroy() end); S.ancCam = nil end
end

local function garAnc()
	if S.ancCam and S.ancCam.Parent then return S.ancCam end
	destAnc()
	local p = Instance.new("Part")
	p.Name = "VoidInvisCamAnchor"
	p.Size = Vector3.new(1, 1, 1)
	p.Transparency = 1
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Parent = workspace
	S.ancCam = p
	return p
end

local function limpSnapInv()
	for _, tb in pairs(snapInv) do table.clear(tb) end
end

local function aplFioInv(ch, on, tam)
	if not ch then return end
	local itens = getPartsCache(ch)
	if on then
		for _, d in ipairs(itens) do
			if d.Parent then
				if d:IsA("Accessory") then
					if snapInv.acc[d] == nil then snapInv.acc[d] = d.Parent end
					if d.Parent ~= nil then pcall(function() d.Parent = nil end) end
				elseif d:IsA("BasePart") then
					if tam then
						if snapInv.size[d] == nil then snapInv.size[d] = d.Size end
						local sz = (d.Name == "HumanoidRootPart") and Vector3.new(0.002, 0.001, 0.002) or Vector3.new(0.001, 0.001, 0.001)
						if d.Size ~= sz then pcall(function() d.Size = sz end) end
					end
					if snapInv.transp[d] == nil then snapInv.transp[d] = d.LocalTransparencyModifier end
					if snapInv.partTransp[d] == nil then snapInv.partTransp[d] = d.Transparency end
					if snapInv.cm[d] == nil then snapInv.cm[d] = { Color = d.Color, Material = d.Material } end
					if d.LocalTransparencyModifier ~= 1 or d.Transparency ~= 1 or d.CastShadow or d.CanCollide then
						pcall(function()
							d.Color = CFG.COR_PISO
							d.Material = Enum.Material.SmoothPlastic
							d.LocalTransparencyModifier = 1
							d.Transparency = 1
							d.CastShadow = false
							d.CanCollide = false
						end)
					end
				elseif d:IsA("SpecialMesh") then
					if snapInv.mesh[d] == nil then snapInv.mesh[d] = d.Scale end
					if d.Scale ~= Vector3.zero then pcall(function() d.Scale = Vector3.zero end) end
				elseif d:IsA("Decal") or d:IsA("Texture") then
					if snapInv.dec[d] == nil then snapInv.dec[d] = d.Transparency end
					if d.Transparency ~= 1 then pcall(function() d.Transparency = 1 end) end
				elseif d:IsA("Shirt") or d:IsA("Pants") or d:IsA("ShirtGraphic") or d:IsA("CharacterMesh") then
					if snapInv.roupa[d] == nil then snapInv.roupa[d] = d.Parent end
					if d.Parent ~= nil then pcall(function() d.Parent = nil end) end
				end
			end
		end
	else
		for a, pr in pairs(snapInv.acc) do if a and pr and pr.Parent then pcall(function() a.Parent = pr end) end end
		for p, v in pairs(snapInv.transp) do if p and p.Parent then pcall(function() p.LocalTransparencyModifier = v end) end end
		for p, v in pairs(snapInv.partTransp) do if p and p.Parent then pcall(function() p.Transparency = v end) end end
		for p, cm in pairs(snapInv.cm) do if p and p.Parent and cm then pcall(function() p.Color = cm.Color; p.Material = cm.Material end) end end
		for p, v in pairs(snapInv.size) do if p and p.Parent then pcall(function() p.Size = v end) end end
		for m, v in pairs(snapInv.mesh) do if m and m.Parent then pcall(function() m.Scale = v end) end end
		for dc, v in pairs(snapInv.dec) do if dc and dc.Parent then pcall(function() dc.Transparency = v end) end end
		for r, pr in pairs(snapInv.roupa) do if r and pr and pr.Parent then pcall(function() r.Parent = pr end) end end
		limpSnapInv()
	end
end

local function syncCamInv(hum, pos)
	local cam = workspace.CurrentCamera
	if not cam then return end
	if S.inv and pos then
		local anc = garAnc()
		local cf = CFrame.new(pos.X, pos.Y + 1.5, pos.Z)
		if anc.CFrame ~= cf then anc.CFrame = cf end
		if cam.CameraType ~= Enum.CameraType.Custom then cam.CameraType = Enum.CameraType.Custom end
		if cam.CameraSubject ~= anc then cam.CameraSubject = anc end
	else
		destAnc()
		if cam.CameraType == Enum.CameraType.Scriptable then cam.CameraType = Enum.CameraType.Custom end
		if hum and cam.CameraSubject ~= hum then cam.CameraSubject = hum end
	end
end

local function getMovePlano()
	if estaDigitando() then return Vector3.zero end
	local dir = Vector3.zero
	local cam = workspace.CurrentCamera
	if cam then
		local f = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
		local r = Vector3.new(cam.CFrame.RightVector.X, 0, cam.CFrame.RightVector.Z)
		f = f.Magnitude > 0.001 and f.Unit or Vector3.new(0, 0, -1)
		r = r.Magnitude > 0.001 and r.Unit or Vector3.new(1, 0, 0)
		if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then dir += f end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) then dir -= f end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then dir += r end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then dir -= r end
	end
	if dir.Magnitude <= 0.01 then
		local ch = LocalPlayer.Character
		local h = ch and ch:FindFirstChildOfClass("Humanoid")
		local md = h and h.MoveDirection or Vector3.zero
		local pl = Vector3.new(md.X, 0, md.Z)
		if pl.Magnitude > 0.01 then dir = pl.Unit end
	end
	return dir.Magnitude > 0.01 and dir.Unit or Vector3.zero
end

local function travarInv(ch, root, hum)
	if not S.inv or not S.posInv or not root or not root.Parent then return end
	local yAb = math.max(S.posInv.Y - CFG.INV_PROF, workspace.FallenPartsDestroyHeight + 25)
	local cf = CFrame.new(S.posInv.X, yAb, S.posInv.Z) * CFrame.fromEulerAnglesYXZ(0, S.yawInv, 0) * CFrame.Angles(math.rad(90), 0, 0)
	pcall(function()
		if hum then
			if hum.Sit then hum.Sit = false end
			if hum.Jump then hum.Jump = false end
			if hum.PlatformStand then hum.PlatformStand = false end
		end
		if root.Anchored then root.Anchored = false end
		if root.CanCollide then root.CanCollide = false end
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		root.RotVelocity = Vector3.zero
		root.CFrame = cf
		if ch then
			for _, pt in ipairs(ch:GetChildren()) do
				if pt:IsA("BasePart") and pt ~= root then
					if pt.CanCollide then pt.CanCollide = false end
					pt.AssemblyLinearVelocity = Vector3.zero
					pt.AssemblyAngularVelocity = Vector3.zero
				end
			end
		end
	end)
end

local function updInv(dt, now)
	local ch = LocalPlayer.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local root = ch and (ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart)
	if not S.inv then syncCamInv(hum, nil); return end
	if not ch or not hum or hum.Health <= 0 or not root then syncCamInv(hum, nil); return end
	if not S.posInv then
		S.posInv = root.Position
		local _, y, _ = root.CFrame:ToEulerAnglesYXZ()
		S.yawInv = y
	end
	if dt and dt > 0 and not estaDigitando() then
		local vh = CFG.WS_BASE + (S.speedOn and math.min(24, math.max(0, S.speedVal - 1)) or 0)
		local p = getMovePlano()
		if p.Magnitude > 0.01 then
			local d = p * (vh * math.clamp(dt, 0.001, 0.05))
			S.posInv = Vector3.new(S.posInv.X + d.X, S.posInv.Y, S.posInv.Z + d.Z)
			S.yawInv = math.atan2(-p.X, -p.Z)
		end
	end
	travarInv(ch, root, hum)
	local t = now or os.clock()
	local aplTam = (t - S.tEspSize) >= 0.35
	if aplTam then S.tEspSize = t end
	aplFioInv(ch, true, aplTam)
	syncCamInv(hum, S.posInv)
end

local function setInv(on)
	S.inv = not not on
	updInvUI(S.inv)
	S.cacheChar, S.tEspSize, S.tKa, S.tClk = nil, 0, 0, 0
	local ch = LocalPlayer.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local root = ch and (ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart)
	if not S.inv then
		destAnc()
		aplFioInv(ch, false, false)
		if root and S.posInv then
			local cf = CFrame.new(S.posInv.X, S.posInv.Y + 1.2, S.posInv.Z) * CFrame.fromEulerAnglesYXZ(0, S.yawInv, 0)
			pcall(function()
				if hum then hum.Sit = false; hum.PlatformStand = false; hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
				root.CanCollide = true
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
				root.CFrame = cf
			end)
		end
		S.posInv = nil
		syncCamInv(hum, nil)
	else
		if root then
			S.posInv = root.Position
			local _, y, _ = root.CFrame:ToEulerAnglesYXZ()
			S.yawInv = y
		end
		aplFioInv(ch, true, true)
		updInv(0.016, os.clock())
	end
end

local function applyExtendedRange()
	local char = LocalPlayer.Character
	if char then
		for _, obj in ipairs(char:GetDescendants()) do
			if obj:IsA("NumberValue") or obj:IsA("IntValue") then
				local low = string.lower(obj.Name or "")
				if string.find(low, "range", 1, true) or string.find(low, "grab", 1, true) then
					pcall(function() obj.Value = CFG.ExtendedRange end)
				end
			end
		end
	end
	pcall(function()
		LocalPlayer:SetAttribute("GrabRange", CFG.ExtendedRange)
		LocalPlayer:SetAttribute("Range", CFG.ExtendedRange)
	end)
end

local function regMorte(ch)
	if mortaVida then return end
	local tc = ch or LocalPlayer.Character
	local r = tc and (tc:FindFirstChild("HumanoidRootPart") or tc.PrimaryPart)
	if r then
		local b = (S.inv and S.posInv) or r.Position
		posMorte = CFrame.new(b.X, b.Y + 3, b.Z)
		mortaVida = true
	end
end

local function monMorte(ch)
	mortaVida = false
	if not ch then return end
	local h = ch:FindFirstChildOfClass("Humanoid") or ch:WaitForChild("Humanoid", 5)
	if h then
		h.Died:Connect(function() regMorte(ch) end)
		h:GetPropertyChangedSignal("Health"):Connect(function() if h.Health <= 0 then regMorte(ch) end end)
	end
end

local function recQueda(nc)
	S.alvo, S.alvoPvp, S.alvoKa, S.alvoTrava, S.alvoGrabTravado, S.alvoHitProx, S.posInv, S.cacheChar = nil, nil, nil, nil, nil, nil, nil, nil
	S.tJanelaGrab = 0
	destAnc()
	limpSnapInv()
	syncCamInv(nc and nc:FindFirstChildOfClass("Humanoid"), nil)
	S.tJanelaHit, pulsoAte, yawAntes, yawPulso, S.wsOrig, S.jpOrig = 0, 0, nil, nil, nil, nil
	updLockUI(S.ativo)
	updKaUI(S.ka)
	updInvUI(S.inv)
	updFightUI()
	updMouseLivreUI()
	task.spawn(function()
		local h = nc:FindFirstChildOfClass("Humanoid") or nc:WaitForChild("Humanoid", 5)
		if h then
			pcall(function()
				if h:GetState() == Enum.HumanoidStateType.Dead or h:GetState() == Enum.HumanoidStateType.Ragdoll then
					h:ChangeState(Enum.HumanoidStateType.GettingUp)
				end
			end)
		end
		local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
		if bp and h then
			task.wait(0.25)
			if not nc:FindFirstChildOfClass("Tool") then
				for _, it in ipairs(bp:GetChildren()) do
					if it:IsA("Tool") then pcall(function() h:EquipTool(it) end); break end
				end
			end
		end
	end)
end

if LocalPlayer.Character then
	monMorte(LocalPlayer.Character)
	applyExtendedRange()
end
LocalPlayer.CharacterAdded:Connect(function(nc)
	local dest = posMorte
	monMorte(nc)
	recQueda(nc)
	task.delay(1, applyExtendedRange)
	if S.deathTp and dest then
		task.spawn(function()
			local r = nc:FindFirstChild("HumanoidRootPart") or nc:WaitForChild("HumanoidRootPart", 5)
			local h = nc:FindFirstChildOfClass("Humanoid") or nc:WaitForChild("Humanoid", 5)
			if r then
				for _ = 1, 8 do
					if not r or not r.Parent then break end
					pcall(function()
						if h and h.Sit then h.Sit = false end
						r.AssemblyLinearVelocity = Vector3.zero
						r.AssemblyAngularVelocity = Vector3.zero
						r.CFrame = dest
					end)
					task.wait(0.03)
				end
			end
		end)
	end
	task.wait(0.2)
	syncNoAnim()
end)

task.spawn(function()
	while true do
		if getgenv and getgenv().VoidPainelSession ~= MINHA_SESSAO then break end
		if S.noAnim and LocalPlayer.Character then
			local ch = LocalPlayer.Character
			local a = ch:FindFirstChild("Animate")
			if a and a:IsA("LocalScript") and a.Disabled then pcall(function() a.Disabled = false end) end
			checHumAnim(ch:FindFirstChildOfClass("Humanoid"))
		end
		task.wait(0.4)
	end
end)

local function getCR(plr)
	local ch = plr and plr.Character
	if not ch then return nil, nil, nil end
	local h = ch:FindFirstChildOfClass("Humanoid")
	if h and h.Health <= 0 then return ch, nil, h end
	return ch, ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart, h
end

local function aplNoSlow()
	if not S.noSlow or S.inv then return end
	local _, _, h = getCR(LocalPlayer)
	if h then pcall(function() if h.WalkSpeed < CFG.WS_BASE then h.WalkSpeed = CFG.WS_BASE end end) end
end

local function aplJump()
	if S.inv then return end
	local _, _, h = getCR(LocalPlayer)
	if not h then return end
	pcall(function()
		if S.jumpOn then
			if S.jpOrig == nil then S.jpOrig = (h.JumpPower and h.JumpPower > 0) and h.JumpPower or CFG.JP_BASE end
			if not h.UseJumpPower then h.UseJumpPower = true end
			local alvo = math.clamp(S.jpOrig * (1 + ((S.jumpVal - 1) * CFG.JP_FATOR)), S.jpOrig, S.jpOrig * 12)
			if math.abs(h.JumpPower - alvo) > 0.05 then h.JumpPower = alvo end
		elseif S.jpOrig ~= nil then
			h.JumpPower = S.jpOrig
			S.jpOrig = nil
		end
	end)
end

local function aplAntiRag()
	if not S.antiRag or S.inv then return end
	local _, r, h = getCR(LocalPlayer)
	if not h then return end
	pcall(function()
		if h.PlatformStand then h.PlatformStand = false end
		local st = h:GetState()
		if st == Enum.HumanoidStateType.Physics or st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Ragdoll then
			h:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
		if r then r.RotVelocity = Vector3.zero end
	end)
end

local function aplAntiGrab()
	if not S.antiGrab or S.inv or reverseVoidAtivoFlag then return end
	if (os.clock() - ultimoUsoGrabProprio) < 0.85 then return end
	local _, r, h = getCR(LocalPlayer)
	if not h then return end
	pcall(function()
		if h.PlatformStand then h.PlatformStand = false end
		local st = h:GetState()
		if st == Enum.HumanoidStateType.Physics or st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Ragdoll then
			h:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
		if r then
			r.RotVelocity = Vector3.zero
			if r.AssemblyLinearVelocity.Magnitude > 140 then r.AssemblyLinearVelocity = Vector3.zero end
		end
	end)
end

local function getDirCf(h)
	if estaDigitando() then return Vector3.zero end
	local d = h and h.MoveDirection or Vector3.zero
	local pl = Vector3.new(d.X, 0, d.Z)
	if pl.Magnitude > 0.01 then return pl.Unit end
	local cam = workspace.CurrentCamera
	if not cam then return Vector3.zero end
	local f = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
	local r = Vector3.new(cam.CFrame.RightVector.X, 0, cam.CFrame.RightVector.Z)
	if f.Magnitude > 0.001 then f = f.Unit end
	if r.Magnitude > 0.001 then r = r.Unit end
	local mv = Vector3.zero
	if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then mv += f end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) then mv -= f end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then mv += r end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then mv -= r end
	return mv.Magnitude > 0.01 and mv.Unit or Vector3.zero
end

local function restWs()
	if S.wsOrig ~= nil then
		local _, _, h = getCR(LocalPlayer)
		if h then pcall(function() h.WalkSpeed = S.wsOrig end) end
		S.wsOrig = nil
	end
end

local function passoCf(r, h, dt)
	if estaDigitando() then return end
	if h and h.Sit then return end
	local d = getDirCf(h)
	if d.Magnitude <= 0.01 then return end
	pcall(function()
		r.AssemblyAngularVelocity = Vector3.zero
		r.CFrame = r.CFrame + (d * (S.speedVal * math.clamp(dt, 0.001, 0.05)))
	end)
end

local function aplSpeed(dt)
	if S.inv or not S.speedOn or estaDigitando() then restWs(); return end
	local _, r, h = getCR(LocalPlayer)
	if not r or not h then return end
	local m = CFG.MODOS_SPEED[S.speedIdx] or "CFrame"
	if m == "CFrame" then
		restWs(); passoCf(r, h, dt)
	elseif m == "WalkSpeed" then
		pcall(function()
			if S.wsOrig == nil then S.wsOrig = (h.WalkSpeed and h.WalkSpeed > 0) and h.WalkSpeed or CFG.WS_BASE end
			local a = math.clamp(S.wsOrig + (S.speedVal - 1), 1, 500)
			if math.abs(h.WalkSpeed - a) > 0.05 then h.WalkSpeed = a end
		end)
	elseif m == "AssemblyVel" then
		restWs()
		if not (h and h.Sit) then
			local d = getDirCf(h)
			if d.Magnitude > 0.01 then
				pcall(function()
					local vh = d * (CFG.WS_BASE + (S.speedVal - 1))
					r.AssemblyLinearVelocity = Vector3.new(vh.X, r.AssemblyLinearVelocity.Y, vh.Z)
				end)
			end
		end
	elseif m == "Hybrid (CF+WS)" then
		pcall(function()
			if S.wsOrig == nil then S.wsOrig = (h.WalkSpeed and h.WalkSpeed > 0) and h.WalkSpeed or CFG.WS_BASE end
			local a = math.clamp(S.wsOrig + (S.speedVal * 0.25), 1, 300)
			if math.abs(h.WalkSpeed - a) > 0.05 then h.WalkSpeed = a end
		end)
		passoCf(r, h, dt)
	end
end

local function splitLista(txt)
	local t = {}
	if not txt or txt:match("^%s*$") then return t end
	for tok in txt:gmatch("[^%s,;|]+") do
		local l = tok:match("^%s*(.-)%s*$"):lower()
		if l ~= "" then table.insert(t, l) end
	end
	return t
end

local function combLista(plr, list)
	if #list == 0 then return false end
	local nu, nd = (plr.Name or ""):lower(), (plr.DisplayName or ""):lower()
	for _, tm in ipairs(list) do
		if (nu ~= "" and nu:find(tm, 1, true)) or (nd ~= "" and nd:find(tm, 1, true)) then return true end
	end
	return false
end

local function ehAmg(plr) return combLista(plr, splitLista(S.amg)) end
local function temFocus() return #splitLista(S.focus) > 0 end
local function ehFocus(plr) local lf = splitLista(S.focus); return #lf == 0 or combLista(plr, lf) end
local function elegivel(plr) return plr and plr ~= LocalPlayer and not ehAmg(plr) and (not temFocus() or ehFocus(plr)) end
local function elegBack(plr)
	if not elegivel(plr) then return false end
	local lb = splitLista(S.backFilt)
	return #lb == 0 or combLista(plr, lb)
end

local function normAng(a)
	while a > math.pi do a -= math.pi * 2 end
	while a < -math.pi do a += math.pi * 2 end
	return a
end

local function getFatorSuavizacaoLock(dt)
	local smoothPct = math.clamp(tonumber(S.lockSmooth) or 0, CFG.LOCK_SMOOTH_MIN, CFG.LOCK_SMOOTH_MAX)
	if smoothPct <= 0 then
		return math.clamp(CFG.FIRMEZA_GIRO, 0.05, 1)
	end
	local tNorm = smoothPct / math.max(CFG.LOCK_SMOOTH_MAX, 1)
	local taxa = (65 * ((1 - tNorm) ^ 2.15)) + 3.2
	local step = math.clamp(1 - math.exp(-taxa * math.clamp(dt or 0.016, 0.001, 0.08)), 0.02, 1)
	return step * math.clamp(CFG.FIRMEZA_GIRO, 0.05, 1)
end

local function maisProxDePos(orig, rMax, extra)
	local bestRoot, bestPlr, md = nil, nil, rMax
	for _, plr in ipairs(Players:GetPlayers()) do
		if elegivel(plr) and (not extra or extra(plr)) then
			local ch, r, h = getCR(plr)
			if ch and r and r.Parent and h and h.Health > 0 then
				local d = (r.Position - orig).Magnitude
				if d <= rMax and d > 0.05 and d < md then
					md = d
					bestRoot = r
					bestPlr = plr
				end
			end
		end
	end
	return bestRoot, bestPlr, md
end

local function maisProx(mr, rMax, extra)
	local best, _, md = maisProxDePos(mr.Position, rMax, extra)
	return best, md
end

local function validarAlvoTravado(plr, orig, rMax)
	if not plr or plr.Parent ~= Players or not elegivel(plr) then
		return nil, nil
	end
	local ch, r, h = getCR(plr)
	if not ch or not r or not r.Parent or not h or h.Health <= 0 then
		return nil, nil
	end
	local d = (r.Position - orig).Magnitude
	local limiteQuebra = rMax + (CFG.MARGEM_KA or 25) + 40
	if d > limiteQuebra or d <= 0.05 then
		return nil, nil
	end
	return r, d
end

local function cancPvp()
	S.alvoPvp, S.alvo, S.alvoTrava, S.alvoKa, S.tJanelaHit = nil, nil, nil, nil, 0
	if syncHitMarc then pcall(syncHitMarc) end
end

local function raioHitReg()
	local r = CFG.DIST_MAX + 12
	return S.hitOn and math.max(r, S.hitSize + 16) or r
end

local function regPvpHit()
	if not S.pvpLoop then return nil end
	local _, mr = getCR(LocalPlayer)
	if not mr then return nil end
	local orig = (S.inv and S.posInv) or mr.Position
	local rh = raioHitReg()

	if S.alvoPvp then
		local rG = validarAlvoTravado(S.alvoPvp, orig, rh)
		if rG then
			S.alvoTrava, S.alvoKa, S.alvo = S.alvoPvp, S.alvoPvp, rG
			return S.alvoPvp
		end
		S.alvoPvp = nil
	end

	local lp = Vector3.new(mr.CFrame.LookVector.X, 0, mr.CFrame.LookVector.Z)
	lp = lp.Magnitude > 0.001 and lp.Unit or Vector3.zero
	local best, ms = nil, math.huge
	for _, plr in ipairs(Players:GetPlayers()) do
		if elegivel(plr) then
			local _, r, h = getCR(plr)
			if r and h and h.Health > 0 then
				local dl = r.Position - orig
				local dist = dl.Magnitude
				if dist <= rh and dist > 0.1 then
					local pen = 0
					if lp.Magnitude > 0.1 then
						local dp = Vector3.new(dl.X, 0, dl.Z)
						if dp.Magnitude > 0.01 then
							local dot = lp:Dot(dp.Unit)
							if dot < 0.05 then pen = (0.05 - dot) * 14 end
						end
					end
					if (dist + pen) < ms then ms = dist + pen; best = plr end
				end
			end
		end
	end
	if best then
		local _, rb = getCR(best)
		S.alvoPvp, S.alvoTrava, S.alvoKa, S.alvo, S.tJanelaHit = best, best, best, rb, 0
		if syncHitMarc then pcall(syncHitMarc) end
	end
	return best
end

local function getPvpAlvo(mr)
	if not S.pvpLoop or not mr then S.alvoPvp = nil; return nil, nil, false end
	local orig = (S.inv and S.posInv) or mr.Position
	local mEx = (S.hitSize * 0.5) + 12
	local lim = raioHitReg() + mEx + 35

	if S.alvoPvp and S.alvoPvp.Parent == Players and elegivel(S.alvoPvp) then
		local ra, da = validarAlvoTravado(S.alvoPvp, orig, lim)
		if ra and da and da > 0.1 then
			S.alvoKa = S.alvoPvp
			S.alvoTrava = S.alvoPvp
			S.alvo = ra
			return ra, S.alvoPvp, true
		end
		S.alvoPvp = nil
		if syncHitMarc then pcall(syncHitMarc) end
	end

	return nil, nil, false
end

local function getAlvoAtivoConsistente(mr, rMax)
	if not mr then return nil, nil end
	local orig = (S.inv and S.posInv) or mr.Position
	if S.pvpLoop then
		local rl, pl, ok = getPvpAlvo(mr)
		if rl and pl and ok then return rl, pl end
		return nil, nil
	end
	local bestR, bestP = maisProxDePos(orig, rMax)
	S.alvoKa = bestP
	S.alvo = bestR
	return bestR, bestP
end

local function getAlvoIsolamentoAtual()
	if S.pvpLoop then
		return S.alvoPvp
	end
	local combAtivo = S.ka or S.ativo
	if not combAtivo then return S.alvoHitProx end
	local _, mr = getCR(LocalPlayer)
	if not mr then return S.alvoHitProx end
	local rMax = math.max(CFG.DIST_KA or 32, CFG.DIST_MAX or 22, S.hitOn and (S.hitSize + 10) or 0)
	local _, plr = getAlvoAtivoConsistente(mr, rMax)
	return plr or S.alvoKa or S.alvoHitProx
end

local function restZeroRoot(part)
	local sv = zeroedOutrosRoot[part]
	if sv and part and part.Parent then
		pcall(function()
			part.Size = sv.Size
			part.CanCollide = sv.CanCollide
		end)
	end
	zeroedOutrosRoot[part] = nil
end

local function aplicarIsolamentoFoco()
	for part in pairs(zeroedOutrosRoot) do
		restZeroRoot(part)
	end
end

local function dispararGrabRemoto()
	if GrabRemote then
		pcall(function()
			if GrabRemote:IsA("RemoteFunction") then
				GrabRemote:InvokeServer()
			elseif GrabRemote:IsA("RemoteEvent") then
				GrabRemote:FireServer()
			end
		end)
	end
end

local function dispararGrabNativo()
	disparandoGrabSintetico = true
	pcall(function()
		VirtualInputManager:SendKeyEvent(true, CFG.KEY_GRAB_NATIVO, false, game)
		task.delay(0.025, function()
			pcall(function()
				VirtualInputManager:SendKeyEvent(false, CFG.KEY_GRAB_NATIVO, false, game)
			end)
		end)
	end)
	pcall(dispararGrabRemoto)
	task.delay(0.08, function()
		disparandoGrabSintetico = false
	end)
end

local function escolherAlvoGrab(mr, rMax, candPreferido)
	local refPos = (S.inv and S.posInv) or mr.Position

	local function validarPlr(plr, ignorarDistancia)
		if not plr or plr.Parent ~= Players or plr == LocalPlayer or ehAmg(plr) then return nil, nil end
		local _, ra, ha = getCR(plr)
		if not ra or not ra.Parent or not ha or ha.Health <= 0 then return nil, nil end
		local d = (ra.Position - refPos).Magnitude
		if (not ignorarDistancia) and d > rMax then return nil, nil end
		if d <= 0.05 then return nil, nil end
		return ra, d
	end

	if S.pvpLoop and S.alvoPvp then
		local ra, d = validarPlr(S.alvoPvp, true)
		if ra then return ra, S.alvoPvp, d end
	end

	if temFocus() then
		local bestR, bestP, bestD = nil, nil, math.huge
		for _, plr in ipairs(Players:GetPlayers()) do
			if ehFocus(plr) then
				local ra, d = validarPlr(plr, true)
				if ra and d < bestD then bestD = d; bestR = ra; bestP = plr end
			end
		end
		if bestR then return bestR, bestP, bestD end
	end

	if S.alvoTrava then
		local ra, d = validarPlr(S.alvoTrava, true)
		if ra then return ra, S.alvoTrava, d end
	end

	if S.alvoHitProx then
		local ra, d = validarPlr(S.alvoHitProx, true)
		if ra then return ra, S.alvoHitProx, d end
	end

	if candPreferido then
		local ra, d = validarPlr(candPreferido, false)
		if ra then return ra, candPreferido, d end
	end

	local bestR, bestP, bestD = nil, nil, math.huge
	for _, plr in ipairs(Players:GetPlayers()) do
		if elegivel(plr) then
			local ra, d = validarPlr(plr, false)
			if ra and d < bestD then bestD = d; bestR = ra; bestP = plr end
		end
	end
	return bestR, bestP, bestD
end

-- Teleporta o personagem na frente do alvo selecionado antes de disparar o grab
local function aplGrabAssist(forcarNovoAlvo, moverPosicao)
	if not S.grabAssist then return false end
	if moverPosicao ~= false and estaDigitando() then return false end
	local ch, mr, hum = getCR(LocalPlayer)
	if not ch or not mr then return false end
	local rMax = math.clamp(S.grabDist or CFG.DIST_GRAB_ASSIST or 85, 1, 100)
	local cand = (not forcarNovoAlvo) and S.alvoGrabTravado or nil
	local alvoRoot, alvoPlr, _ = escolherAlvoGrab(mr, rMax, cand)
	if not alvoRoot or not alvoPlr then
		if forcarNovoAlvo then S.alvoGrabTravado = nil end
		return false
	end
	S.alvoGrabTravado = alvoPlr
	S.alvoTrava = alvoPlr
	if forcarNovoAlvo then
		S.tJanelaGrab = os.clock() + math.max(0.24, CFG.GRAB_JANELA_ALIGN)
	end

	local dx = alvoRoot.Position.X - mr.Position.X
	local dz = alvoRoot.Position.Z - mr.Position.Z
	local yawAlvo = math.atan2(-dx, -dz)

	-- Posição bem colada à frente do alvo selecionado, virado para ele
	local lookAlvo = Vector3.new(alvoRoot.CFrame.LookVector.X, 0, alvoRoot.CFrame.LookVector.Z)
	if lookAlvo.Magnitude < 0.001 then
		lookAlvo = Vector3.new(0, 0, -1)
	else
		lookAlvo = lookAlvo.Unit
	end
	local offsetFrente = math.clamp(S.grabPullDist and (S.grabPullDist * 0.1) or 2.4, 2.0, 3.2)
	local posFrente = alvoRoot.Position + (lookAlvo * offsetFrente)
	local dirParaAlvoX = alvoRoot.Position.X - posFrente.X
	local dirParaAlvoZ = alvoRoot.Position.Z - posFrente.Z
	if (dirParaAlvoX * dirParaAlvoX + dirParaAlvoZ * dirParaAlvoZ) > 0.001 then
		yawAlvo = math.atan2(-dirParaAlvoX, -dirParaAlvoZ)
	end

	pcall(function()
		if S.inv and S.posInv then
			if moverPosicao ~= false then
				S.posInv = Vector3.new(posFrente.X, alvoRoot.Position.Y, posFrente.Z)
			end
			S.yawInv = yawAlvo
			travarInv(ch, mr, hum)
		else
			if hum and hum.Sit then hum.Sit = false end
			if hum and hum.PlatformStand then hum.PlatformStand = false end
			mr.AssemblyLinearVelocity = Vector3.zero
			mr.AssemblyAngularVelocity = Vector3.zero
			mr.RotVelocity = Vector3.zero
			if moverPosicao ~= false then
				mr.CFrame = CFrame.new(posFrente.X, alvoRoot.Position.Y, posFrente.Z) * CFrame.fromEulerAnglesYXZ(0, yawAlvo, 0)
			else
				mr.CFrame = CFrame.new(mr.Position) * CFrame.fromEulerAnglesYXZ(0, yawAlvo, 0)
			end
		end
	end)
	return true
end

local function executarTpEGabComC()
	if not S.grabAssist or estaDigitando() then return end
	tpGrabToken += 1
	local meuToken = tpGrabToken
	tEsp = os.clock()
	ultimoUsoGrabProprio = os.clock() + 0.35

	local achouAlvo = aplGrabAssist(true, true)
	if not achouAlvo then return end

	-- Aguarda passos de física/render para garantir que a nova posição atualize antes do grab
	task.spawn(function()
		local tempoInicio = os.clock()
		local atrasoAlvo = CFG.GRAB_ATRASO_DISPARO or 0.09
		while (os.clock() - tempoInicio) < atrasoAlvo do
			if getgenv and getgenv().VoidPainelSession ~= MINHA_SESSAO then return end
			if meuToken ~= tpGrabToken then return end
			ultimoUsoGrabProprio = os.clock() + 0.25
			aplGrabAssist(false, true)
			RunService.Heartbeat:Wait()
		end
		if getgenv and getgenv().VoidPainelSession ~= MINHA_SESSAO then return end
		if meuToken ~= tpGrabToken then return end
		ultimoUsoGrabProprio = os.clock() + 0.25
		aplGrabAssist(false, true)
		dispararGrabNativo()
	end)
end

-- Deixa o G nativo do jogo passar livremente sem interferência
pcall(function()
	ContextActionService:UnbindAction("VoidGrabInterceptG")
	ContextActionService:UnbindAction("VoidGrabInterceptC")
end)

local function stopSpamGrab()
	S.spamGrab = false
	spamToken += 1
	if spamFrameConn then
		pcall(function() spamFrameConn:Disconnect() end)
		spamFrameConn = nil
	end
	if UI.btnSpamGrab then
		UI.btnSpamGrab.Text = "Spam Grab: OFF"
		UI.btnSpamGrab.BackgroundColor3 = CFG.CINZA
	end
end

local function startSpamGrab()
	if S.spamGrab then return end
	S.spamGrab = true
	spamToken += 1
	local myToken = spamToken
	applyExtendedRange()

	if UI.btnSpamGrab then
		UI.btnSpamGrab.Text = "Spam Grab: ON"
		UI.btnSpamGrab.BackgroundColor3 = CFG.ROXO_ON
	end

	if spamFrameConn then
		pcall(function() spamFrameConn:Disconnect() end)
		spamFrameConn = nil
	end

	spamFrameConn = RunService.RenderStepped:Connect(function()
		if getgenv and getgenv().VoidPainelSession ~= MINHA_SESSAO then
			if spamFrameConn then spamFrameConn:Disconnect(); spamFrameConn = nil end
			return
		end
		if not S.spamGrab or myToken ~= spamToken then
			if spamFrameConn then
				spamFrameConn:Disconnect()
				spamFrameConn = nil
			end
			return
		end
		for _ = 1, (CFG.GrabsPerFrame or 10) do
			task.spawn(dispararGrabRemoto)
		end
	end)

	for _ = 1, (CFG.ParallelThreads or 4) do
		task.spawn(function()
			while S.spamGrab and myToken == spamToken do
				if getgenv and getgenv().VoidPainelSession ~= MINHA_SESSAO then break end
				pcall(dispararGrabRemoto)
				task.wait()
			end
		end)
	end
end

local function setSpamGrab(on)
	if on then
		startSpamGrab()
	else
		stopSpamGrab()
	end
end

local dispararReverseVoid
do
	local CFG_VOID_CLEAN = {
		TECLA_GATILHO = Enum.KeyCode.H,
		VoidY = -160,
		HoldTime = 0.60,
		ReturnHoldTime = 0.14,
		Cooldown = 0.45,
	}

	local executando = false
	local ultimoDisparo = 0
	local noClipCache = {}
	local connLoop = nil

	local function getRootSync(char)
		return char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"))
	end

	local function limparFisica(char, root)
		if char then
			for _, p in ipairs(char:GetDescendants()) do
				if p:IsA("BasePart") then
					pcall(function()
						p.AssemblyLinearVelocity = Vector3.zero
						p.AssemblyAngularVelocity = Vector3.zero
						p.RotVelocity = Vector3.zero
					end)
				end
			end
		end
		if root and root.Parent then
			pcall(function()
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
				root.RotVelocity = Vector3.zero
			end)
		end
	end

	local function aplicarNoClip(char, ativar)
		if not char then return end
		if ativar then
			for _, p in ipairs(char:GetDescendants()) do
				if p:IsA("BasePart") then
					if noClipCache[p] == nil then
						noClipCache[p] = p.CanCollide
					end
					pcall(function() p.CanCollide = false end)
				end
			end
		else
			for p, orig in pairs(noClipCache) do
				if p and p.Parent then
					pcall(function() p.CanCollide = orig end)
				end
				noClipCache[p] = nil
			end
		end
	end

	local function updTriggerUI(disparando)
		S.voidGrab = not not disparando
		if UI.btnVoidGrab then
			UI.btnVoidGrab.Text = disparando and "Void Grab (H): ATIVO" or "Void Grab (H): Gatilho"
			UI.btnVoidGrab.BackgroundColor3 = disparando and CFG.ROXO_ON or CFG.CINZA
		end
	end

	local function desconectarLoop()
		if connLoop then
			pcall(function() connLoop:Disconnect() end)
			connLoop = nil
		end
	end

	local function getAlturaVoidSegura(posAtual)
		local limite = workspace.FallenPartsDestroyHeight
		local yAlvo = CFG_VOID_CLEAN.VoidY
		if typeof(limite) == "number" and limite > -50000 then
			yAlvo = math.max(yAlvo, limite + 40)
		end
		if yAlvo > (posAtual.Y - 90) then
			yAlvo = posAtual.Y - 90
		end
		return yAlvo
	end

	dispararReverseVoid = function()
		if executando then return end
		local agora = os.clock()
		if (agora - ultimoDisparo) < CFG_VOID_CLEAN.Cooldown then return end

		local myChar = LocalPlayer.Character
		local myRoot = getRootSync(myChar)
		local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
		if not myRoot or not myHum or myHum.Health <= 0 then return end

		executando = true
		reverseVoidAtivoFlag = true
		ultimoDisparo = agora
		ultimoUsoGrabProprio = agora
		updTriggerUI(true)

		local origemCF = myRoot.CFrame
		local yVoid = getAlturaVoidSegura(myRoot.Position)
		local voidCF = CFrame.new(myRoot.Position.X, yVoid, myRoot.Position.Z)

		aplicarNoClip(myChar, true)
		limparFisica(myChar, myRoot)

		local fase = "void"
		local fimFase = agora + CFG_VOID_CLEAN.HoldTime

		desconectarLoop()
		connLoop = RunService.Heartbeat:Connect(function()
			if getgenv and getgenv().VoidPainelSession ~= MINHA_SESSAO then
				desconectarLoop()
				aplicarNoClip(myChar, false)
				executando = false
				reverseVoidAtivoFlag = false
				updTriggerUI(false)
				return
			end

			local t = os.clock()
			ultimoUsoGrabProprio = t

			if not myRoot or not myRoot.Parent or LocalPlayer.Character ~= myChar then
				desconectarLoop()
				aplicarNoClip(myChar, false)
				executando = false
				reverseVoidAtivoFlag = false
				updTriggerUI(false)
				return
			end

			if fase == "void" then
				if t >= fimFase then
					fase = "retorno"
					fimFase = t + CFG_VOID_CLEAN.ReturnHoldTime
				else
					pcall(function()
						if myHum.Sit then myHum.Sit = false end
						limparFisica(myChar, myRoot)
						myRoot.CFrame = voidCF
					end)
				end
			else
				pcall(function()
					if myHum.Sit then myHum.Sit = false end
					if myHum.PlatformStand then myHum.PlatformStand = false end
					limparFisica(myChar, myRoot)
					myRoot.CFrame = origemCF
				end)
				if t >= fimFase then
					desconectarLoop()
					pcall(function()
						aplicarNoClip(myChar, false)
						limparFisica(myChar, myRoot)
						myRoot.CFrame = origemCF
						if myHum and myHum.Parent then
							local st = myHum:GetState()
							if st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Physics or st == Enum.HumanoidStateType.Ragdoll then
								myHum:ChangeState(Enum.HumanoidStateType.GettingUp)
							end
						end
					end)
					ultimoUsoGrabProprio = os.clock()
					executando = false
					reverseVoidAtivoFlag = false
					updTriggerUI(false)
				end
			end
		end)
	end

	UserInputService.InputBegan:Connect(function(inp, gp)
		if getgenv and getgenv().VoidPainelSession ~= MINHA_SESSAO then return end
		if gp or estaDigitando() then return end
		if inp.KeyCode == CFG_VOID_CLEAN.TECLA_GATILHO then
			dispararReverseVoid()
		end
	end)

	task.defer(function() updTriggerUI(false) end)
end

do
	local RAIO_LATERAL_MAX = 550
	local Y_TOPO_MAX = 260
	local JANELA_PROTECAO_GRAB_PROPRIO = 1.25

	local function getLimiteYBaixo()
		local limite = workspace.FallenPartsDestroyHeight
		if typeof(limite) == "number" and limite > -50000 then
			return math.max(limite + 55, -75)
		end
		return -75
	end

	local function foraDosLimitesMapa(pos)
		local limiteYBaixo = getLimiteYBaixo()
		if pos.Y <= limiteYBaixo then
			return true
		end
		if pos.Y >= Y_TOPO_MAX then
			return true
		end
		local dx = pos.X - CF_RETORNO_FIXO.Position.X
		local dz = pos.Z - CF_RETORNO_FIXO.Position.Z
		if math.sqrt(dx * dx + dz * dz) >= RAIO_LATERAL_MAX then
			return true
		end
		return false
	end

	local function resgatarParaCoordenadaFixa()
		if getgenv and getgenv().VoidPainelSession ~= MINHA_SESSAO then return end
		if not S.antiVoid or S.inv then return end
		if reverseVoidAtivoFlag then return end
		if (os.clock() - ultimoUsoGrabProprio) < JANELA_PROTECAO_GRAB_PROPRIO then return end

		local _, root, hum = getCR(LocalPlayer)
		if not root or not root.Parent or not hum then return end
		if not foraDosLimitesMapa(root.Position) then return end

		pcall(function()
			if hum.Sit then hum.Sit = false end
			if hum.PlatformStand then hum.PlatformStand = false end
			local st = hum:GetState()
			if st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Physics or st == Enum.HumanoidStateType.Ragdoll then
				hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			root.RotVelocity = Vector3.zero
			root.CFrame = CF_RETORNO_FIXO
		end)
	end

	RunService.RenderStepped:Connect(resgatarParaCoordenadaFixa)
	RunService.Heartbeat:Connect(resgatarParaCoordenadaFixa)
end

local function desviarAmg(mr)
	if not mr or S.inv or (S.pvpLoop and S.alvoPvp) or (S.ativo and S.lockOn) then return end
	local lp = Vector3.new(mr.CFrame.LookVector.X, 0, mr.CFrame.LookVector.Z)
	if lp.Magnitude < 0.001 then return end
	lp = lp.Unit
	local bloq = false
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and ehAmg(plr) then
			local _, ra = getCR(plr)
			if ra then
				local dl = Vector3.new(ra.Position.X - mr.Position.X, 0, ra.Position.Z - mr.Position.Z)
				if dl.Magnitude > 0.1 and dl.Magnitude <= CFG.DIST_MAX and lp:Dot(dl.Unit) > 0.85 then bloq = true; break end
			end
		end
	end
	if not bloq then return end
	local prox = maisProx(mr, CFG.DIST_MAX)
	if not prox then return end
	local dx, dz = prox.Position.X - mr.Position.X, prox.Position.Z - mr.Position.Z
	if (dx * dx + dz * dz) > 0.0025 then
		mr.CFrame = CFrame.new(mr.Position) * CFrame.fromEulerAnglesYXZ(0, math.atan2(-dx, -dz), 0)
	end
end

local function getAlvoKa(mr, rMax)
	if not mr or not S.ka then return nil, nil end
	return getAlvoAtivoConsistente(mr, rMax)
end

local function aplCostas()
	if not S.backCostas or S.inv or estaDigitando() then return end
	local _, mr, h = getCR(LocalPlayer)
	if not mr or (h and h.Sit) then return end
	local ir = maisProx(mr, CFG.DIST_MAX_COSTAS, elegBack)
	if not ir then return end
	local lk = Vector3.new(ir.CFrame.LookVector.X, 0, ir.CFrame.LookVector.Z)
	lk = lk.Magnitude < 0.001 and Vector3.new(0, 0, -1) or lk.Unit
	local pc = ir.Position - (lk * CFG.DIST_COSTAS)
	local pf = Vector3.new(pc.X, mr.Position.Y, pc.Z)
	mr.AssemblyLinearVelocity = Vector3.zero
	mr.AssemblyAngularVelocity = Vector3.zero
	mr.CFrame = CFrame.lookAt(pf, pf + lk)
end

local function temAlvoClk(mr)
	if not mr then return false end
	local raio = CFG.DIST_MAX + (S.inv and 16 or 0)
	if S.hitOn and (S.hitSize + 6) > raio then raio = S.hitSize + 6 end
	local alvoRoot = getAlvoAtivoConsistente(mr, raio)
	return alvoRoot ~= nil
end

local function clkRapido(tokenEsperado)
	if tokenEsperado ~= nil and (not S.ka or tokenEsperado ~= kaToken) then return end
	ignHit = true
	pcall(function()
		local pos = UserInputService:GetMouseLocation()
		VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 1)
		VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 1)
	end)
	ignHit = false
end

local function pulsoAtk(ch, mr, now, atTool, tokenEsperado, alvoRoot, alvoPlr, dt)
	if tokenEsperado ~= nil and (not S.ka or tokenEsperado ~= kaToken) then return end
	local h = ch and ch:FindFirstChildOfClass("Humanoid")
	if S.inv and mr then travarInv(ch, mr, h) end
	if not S.inv then syncCombate(now) end
	if mr and alvoRoot and alvoRoot.Parent and not S.inv then
		local dx, dz = alvoRoot.Position.X - mr.Position.X, alvoRoot.Position.Z - mr.Position.Z
		if (dx * dx + dz * dz) > 0.0025 then
			local _, ya, _ = mr.CFrame:ToEulerAnglesYXZ()
			local fator = getFatorSuavizacaoLock(dt)
			mr.CFrame = CFrame.new(mr.Position) * CFrame.fromEulerAnglesYXZ(0, ya + (normAng(math.atan2(-dx, -dz) - ya) * fator), 0)
		end
	elseif mr and not S.pvpLoop and not S.inv then
		desviarAmg(mr)
	end
	if atTool and ch then
		local tool = ch:FindFirstChildOfClass("Tool")
		if tool and tool.Parent == ch then
			if not tool.Enabled then tool.Enabled = true end
			tool:Activate()
		end
	end
	clkRapido(tokenEsperado)
	if alvoPlr and S.pvpLoop and not S.alvoPvp then
		S.alvoPvp, S.alvoTrava, S.alvoKa, S.alvo = alvoPlr, alvoPlr, alvoPlr, alvoRoot
		if syncHitMarc then pcall(syncHitMarc) end
	end
	if S.inv and mr then travarInv(ch, mr, h) end
end

local function procKa(now, dt)
	if not S.ka then
		S.alvoKa = nil
		return false
	end
	local myKaToken = kaToken
	local delay = S.inv and CFG.DELAY_KA_INV or CFG.DELAY_KA_NORM
	if (now - S.tKa) < delay then
		if S.inv then local c, r, h = getCR(LocalPlayer); if c and r then travarInv(c, r, h) end end
		return S.alvoKa ~= nil
	end
	local ch, mr, h = getCR(LocalPlayer)
	if not ch or not mr then S.alvoKa = nil; return false end
	if S.inv then travarInv(ch, mr, h) end
	local rEf = S.hitOn and math.max(CFG.DIST_KA, S.hitSize + 6) or (CFG.DIST_KA + (S.inv and 16 or 0))
	local alvo, alvoPlr = getAlvoKa(mr, rEf)
	if not alvo or not S.ka or myKaToken ~= kaToken then
		pulsoAte, yawAntes, yawPulso = 0, nil, nil
		if S.inv then travarInv(ch, mr, h) end
		return false
	end
	S.tKa = now
	if CFG.KA_PULSO and not S.inv then
		local _, ya, _ = mr.CFrame:ToEulerAnglesYXZ()
		if yawAntes == nil then yawAntes = ya end
		local dx, dz = alvo.Position.X - mr.Position.X, alvo.Position.Z - mr.Position.Z
		if (dx * dx + dz * dz) > 0.0025 then
			yawPulso = math.atan2(-dx, -dz)
			mr.CFrame = CFrame.new(mr.Position) * CFrame.fromEulerAnglesYXZ(0, yawPulso, 0)
			pulsoAte = now + CFG.DUR_PULSO
		end
	end
	local raj = S.inv and CFG.RAJADA_KA_INV or CFG.RAJADA_KA_NORM
	for i = 1, raj do
		if not S.ka or myKaToken ~= kaToken then break end
		pulsoAtk(ch, mr, now, i == 1, myKaToken, alvo, alvoPlr, dt)
	end
	if S.inv then travarInv(ch, mr, h) end
	return true
end

local function procClk(now, kaAtk, dt)
	if kaAtk then
		if S.inv then local c, r, h = getCR(LocalPlayer); if c and r then travarInv(c, r, h) end end
		return
	end
	local on = S.ativo
	if getgenv and getgenv().UniversalTargetLockActive ~= nil then on = getgenv().UniversalTargetLockActive end
	if not on or not CFG.AUTOCLICK_JUNTO then return end
	local delay = S.inv and CFG.DELAY_CLK_INV or CFG.DELAY_CLK_NORM
	if (now - S.tClk) < delay then return end
	local ch, mr, h = getCR(LocalPlayer)
	if mr and temAlvoClk(mr) then
		local raio = CFG.DIST_MAX + (S.inv and 16 or 0)
		if S.hitOn and (S.hitSize + 6) > raio then raio = S.hitSize + 6 end
		local alvoRoot, alvoPlr = getAlvoAtivoConsistente(mr, raio)
		S.tClk = now
		pulsoAtk(ch, mr, now, true, nil, alvoRoot, alvoPlr, dt)
		if S.inv then travarInv(ch, mr, h) end
	end
end

local function restPulso()
	if not CFG.KA_PULSO or yawAntes == nil or os.clock() < pulsoAte then return end
	local _, mr = getCR(LocalPlayer)
	if mr and yawPulso ~= nil then
		local _, ya, _ = mr.CFrame:ToEulerAnglesYXZ()
		if math.abs(normAng(ya - yawPulso)) < 0.04 then
			mr.CFrame = CFrame.new(mr.Position) * CFrame.fromEulerAnglesYXZ(0, yawAntes, 0)
		end
	end
	yawAntes, yawPulso = nil, nil
end

local function restRoot(p)
	local sv = origRoot[p]
	if sv and p and p.Parent then
		pcall(function()
			p.Size = sv.Size
			p.Transparency = sv.Transparency
			p.CanCollide = sv.CanCollide
		end)
	end
	origRoot[p], ultEstRoot[p] = nil, nil
end

local function expandirRootAlvo(root, tam)
	if not root or not root.Parent then return end
	if not origRoot[root] then
		origRoot[root] = {
			Size = root.Size,
			Transparency = root.Transparency,
			CanCollide = root.CanCollide,
		}
	end
	local novaTam = Vector3.new(tam, tam, tam)
	if ultEstRoot[root] ~= novaTam or root.Size ~= novaTam or root.Transparency ~= 1 or root.CanCollide ~= false then
		pcall(function()
			root.Size = novaTam
			root.Transparency = 1
			root.CanCollide = false
		end)
		ultEstRoot[root] = novaTam
	end
end

local function garantirCirculoHitbox()
	if hitboxCirclePart and hitboxCirclePart.Parent then
		return hitboxCirclePart
	end
	local p = Instance.new("Part")
	p.Name = "VoidProximityWhiteCircleHitbox"
	p.Shape = Enum.PartType.Ball
	p.Material = Enum.Material.SmoothPlastic
	p.Color = CFG.COR_HIT
	p.Transparency = 1
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Size = Vector3.new(S.hitSize, S.hitSize, S.hitSize)
	p.Position = Vector3.new(0, -5000, 0)
	p.Parent = workspace
	hitboxCirclePart = p
	return p
end

local function esconderCirculoHitbox()
	if hitboxCirclePart and hitboxCirclePart.Parent then
		pcall(function()
			hitboxCirclePart.Transparency = 1
			hitboxCirclePart.Position = Vector3.new(0, -5000, 0)
		end)
	end
end

local function limpMarc(plr)
	local m = marcPlr[plr]
	if m and m.tagGui then pcall(function() m.tagGui:Destroy() end) end
	marcPlr[plr] = nil
end

local function garMarc(plr, root)
	local m = marcPlr[plr]
	if m and m.tagGui and m.tagGui.Parent then
		if m.tagGui.Adornee ~= root then m.tagGui.Adornee = root end
		return m
	end
	limpMarc(plr)
	local tg = Instance.new("BillboardGui")
	tg.Name = "AMG_Focus_Indicator"
	tg.Adornee = root
	tg.Size = UDim2.new(0, 16, 0, 16)
	tg.StudsOffset = Vector3.new(0, 3.6, 0)
	tg.AlwaysOnTop = true
	tg.Enabled = false
	tg.Parent = parentGui
	local dt = Instance.new("Frame")
	dt.Size = UDim2.new(0, 10, 0, 10)
	dt.Position = UDim2.new(0.5, 0, 0.5, 0)
	dt.AnchorPoint = Vector2.new(0.5, 0.5)
	dt.Rotation = 45
	dt.BackgroundColor3 = Color3.fromRGB(45, 215, 95)
	dt.BorderSizePixel = 0
	dt.Parent = tg
	Instance.new("UIStroke", dt).Color = Color3.fromRGB(255, 255, 255)
	marcPlr[plr] = { tagGui = tg, tagDot = dt }
	return marcPlr[plr]
end

syncHitMarc = function()
	aplicarIsolamentoFoco()
	S.hitSize = math.clamp(tonumber(S.hitSize) or CFG.HIT_DEF, 4, CFG.HIT_MAX)

	local _, mr = getCR(LocalPlayer)
	local orig = mr and ((S.inv and S.posInv) or mr.Position) or nil
	local raioAprox = math.max(CFG.DIST_MAX or 22, S.hitSize or CFG.HIT_DEF)
	local alvoProxPlr, alvoProxRoot = nil, nil

	if S.pvpLoop then
		if S.alvoPvp and orig then
			local rG = validarAlvoTravado(S.alvoPvp, orig, raioHitReg() + (S.hitSize * 0.5) + 35)
			if rG then
				alvoProxPlr, alvoProxRoot = S.alvoPvp, rG
			else
				S.alvoPvp = nil
			end
		end
	elseif S.hitOn and orig then
		local bestR, bestP = maisProxDePos(orig, raioAprox)
		alvoProxPlr, alvoProxRoot = bestP, bestR
	end
	S.alvoHitProx = alvoProxPlr

	local expandirAtivo = S.pvpLoop or S.hitOn
	local rootsExpandidos = {}
	if expandirAtivo and alvoProxRoot and alvoProxRoot.Parent then
		expandirRootAlvo(alvoProxRoot, S.hitSize)
		rootsExpandidos[alvoProxRoot] = true
	end

	for p in pairs(origRoot) do
		if not rootsExpandidos[p] then
			restRoot(p)
		end
	end

	local mostrarCirculo = S.pvpLoop and (alvoProxRoot ~= nil) or (S.hitOn and (alvoProxRoot ~= nil))
	if mostrarCirculo and alvoProxRoot and alvoProxRoot.Parent then
		local circ = garantirCirculoHitbox()
		local trA = S.hitVis and CFG.HIT_TRANS or 1
		local tam = S.hitSize
		local posBase = alvoProxRoot.Position + Vector3.new(0, CFG.HIT_OFFSET_Y or 0, 0)
		pcall(function()
			circ.Shape = Enum.PartType.Ball
			circ.Material = Enum.Material.SmoothPlastic
			circ.Color = CFG.COR_HIT
			circ.Transparency = trA
			circ.Size = Vector3.new(tam, tam, tam)
			circ.CFrame = CFrame.new(posBase)
		end)
	else
		esconderCirculoHitbox()
	end

	local alvoFocoAtual = getAlvoIsolamentoAtual()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local ch, r = getCR(plr)
			if ch and r then
				local isA = ehAmg(plr)
				local isF = (not isA) and ((alvoFocoAtual == plr) or (not S.pvpLoop and alvoProxPlr == plr) or (temFocus() and ehFocus(plr)))
				local m = garMarc(plr, r)
				if m and m.tagGui and m.tagDot then
					if isA then m.tagGui.Enabled = true; m.tagDot.BackgroundColor3 = Color3.fromRGB(45, 215, 95)
					elseif isF then m.tagGui.Enabled = true; m.tagDot.BackgroundColor3 = Color3.fromRGB(230, 45, 45)
					else m.tagGui.Enabled = false end
				end
			end
		end
	end
	for plr in pairs(marcPlr) do if plr.Parent ~= Players then limpMarc(plr) end end
end

do
	local function corVida(pct)
		local p = math.clamp(pct, 0, 1)
		local v, a, r = Color3.fromRGB(45, 225, 95), Color3.fromRGB(245, 205, 45), Color3.fromRGB(235, 50, 50)
		return p >= 0.5 and a:Lerp(v, (p - 0.5) / 0.5) or r:Lerp(a, p / 0.5)
	end

	local function limpEspPlr(plr)
		local o = espObjs[plr]
		if o then
			if o.bb then pcall(function() o.bb:Destroy() end) end
			if o.hl then pcall(function() o.hl:Destroy() end) end
			espObjs[plr] = nil
		end
	end

	local function limpTodosEsp()
		for plr in pairs(espObjs) do limpEspPlr(plr) end
	end

	local function garEspPlr(plr, ch, ad)
		if not parentGui or not plr or plr == LocalPlayer or not ch or not ad then return nil end
		local o = espObjs[plr]
		if not o then o = {}; espObjs[plr] = o end
		if not o.bb or not o.bb.Parent then
			local bb = Instance.new("BillboardGui")
			bb.Name = "VoidEspTag"
			bb.Size = UDim2.new(0, 168, 0, 40)
			bb.StudsOffset = Vector3.new(0, 2.75, 0)
			bb.AlwaysOnTop = true
			bb.MaxDistance = CFG.ESP_MAX_DIST
			bb.ResetOnSpawn = false
			bb.Parent = parentGui

			local nl = Instance.new("TextLabel")
			nl.Size = UDim2.new(1, 0, 0, 15)
			nl.BackgroundTransparency = 1
			nl.TextColor3 = Color3.fromRGB(255, 255, 255)
			nl.TextStrokeColor3 = Color3.fromRGB(12, 12, 16)
			nl.TextStrokeTransparency = 0.15
			nl.Font = Enum.Font.GothamBold
			nl.TextSize = 12
			nl.Parent = bb

			local hc = Instance.new("Frame")
			hc.Size = UDim2.new(0, 118, 0, 9)
			hc.Position = UDim2.new(0.5, 0, 0, 17)
			hc.AnchorPoint = Vector2.new(0.5, 0)
			hc.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
			hc.BackgroundTransparency = 0.15
			hc.BorderSizePixel = 0
			hc.Parent = bb
			Instance.new("UICorner", hc).CornerRadius = UDim.new(0, 3)
			local hs = Instance.new("UIStroke")
			hs.Color = Color3.fromRGB(255, 255, 255)
			hs.Thickness = 1
			hs.Transparency = 0.55
			hs.Parent = hc

			local hf = Instance.new("Frame")
			hf.Size = UDim2.new(1, -2, 1, -2)
			hf.Position = UDim2.new(0, 1, 0, 1)
			hf.BackgroundColor3 = Color3.fromRGB(45, 225, 95)
			hf.BorderSizePixel = 0
			hf.Parent = hc
			Instance.new("UICorner", hf).CornerRadius = UDim.new(0, 2)

			local ht = Instance.new("TextLabel")
			ht.Size = UDim2.new(1, 0, 0, 11)
			ht.Position = UDim2.new(0, 0, 0, 27)
			ht.BackgroundTransparency = 1
			ht.TextColor3 = Color3.fromRGB(235, 235, 245)
			ht.TextStrokeColor3 = Color3.fromRGB(12, 12, 16)
			ht.TextStrokeTransparency = 0.2
			ht.Font = Enum.Font.GothamBold
			ht.TextSize = 10
			ht.Parent = bb

			o.bb, o.nl, o.hc, o.hf, o.ht = bb, nl, hc, hf, ht
		end
		if o.bb.Adornee ~= ad then o.bb.Adornee = ad end
		if not o.hl or not o.hl.Parent or o.hl.Adornee ~= ch then
			if o.hl then pcall(function() o.hl:Destroy() end) end
			local hl = Instance.new("Highlight")
			hl.Name = "VoidEspBodyHighlight"
			hl.Adornee = ch
			hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			hl.FillTransparency = 0.72
			hl.OutlineTransparency = 0.1
			hl.Parent = parentGui
			o.hl = hl
		end
		return o
	end

	S.syncEsp = function(now)
		if not S.espOn then
			if next(espObjs) ~= nil then limpTodosEsp() end
			return
		end
		local t = now or os.clock()
		if (t - tEsp) < 0.12 then return end
		tEsp = t
		local _, mr = getCR(LocalPlayer)
		local orig = (S.inv and S.posInv) or (mr and mr.Position)

		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then
				local ch = plr.Character
				local h = ch and ch:FindFirstChildOfClass("Humanoid")
				local ad = ch and (ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart)
				local r = ch and (ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart)
				if ch and h and h.Health > 0 and ad and ad.Parent and ((not orig or not r) or ((r.Position - orig).Magnitude <= CFG.ESP_MAX_DIST)) then
					local o = garEspPlr(plr, ch, ad)
					if o then
						local isA = ehAmg(plr)
						local isF = (not isA) and ((S.pvpLoop and S.alvoPvp == plr) or (temFocus() and ehFocus(plr)))
						local corT = isA and Color3.fromRGB(65, 235, 115) or (isF and CFG.ROXO or Color3.fromRGB(245, 245, 255))
						if o.bb then
							o.bb.Enabled = (S.espName or S.espHp)
							o.nl.Visible = S.espName
							if S.espName then
								o.nl.Text = (plr.DisplayName and plr.DisplayName ~= "" and plr.DisplayName ~= plr.Name) and (plr.DisplayName .. " (@" .. plr.Name .. ")") or plr.Name
								o.nl.TextColor3 = corT
							end
							local mHp = math.max(h.MaxHealth or 100, 1)
							local hpA = math.clamp(h.Health or 0, 0, mHp)
							local pct = math.clamp(hpA / mHp, 0, 1)
							local cV = corVida(pct)
							o.hc.Visible = S.espHp
							o.ht.Visible = S.espHp
							if S.espHp then
								o.hf.Size = UDim2.new(math.max(0, pct), -2, 1, -2)
								o.hf.BackgroundColor3 = cV
								o.ht.Text = string.format("%d / %d HP", math.floor(hpA + 0.5), math.floor(mHp + 0.5))
								o.ht.TextColor3 = cV
							end
						end
						if o.hl then
							o.hl.Enabled = S.espBody
							if S.espBody then
								local cC = isA and Color3.fromRGB(55, 225, 110) or (isF and CFG.ROXO or Color3.fromRGB(220, 65, 255))
								o.hl.FillColor, o.hl.OutlineColor = cC, cC
							end
						end
					end
				else
					limpEspPlr(plr)
				end
			end
		end
		for plr in pairs(espObjs) do if plr.Parent ~= Players then limpEspPlr(plr) end end
	end
	S.limpEspPlr = limpEspPlr
end

local function brd(inst, esp, cor, transp)
	local s = Instance.new("UIStroke")
	s.Color = cor or CFG.ROXO
	s.Thickness = esp or 1.0
	s.Transparency = transp or 0.25
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

local function mkCard(p, y, h)
	local c = Instance.new("Frame")
	c.Size = UDim2.new(1, -28, 0, h)
	c.Position = UDim2.new(0, 14, 0, y)
	c.BackgroundColor3 = CFG.FUNDO_CARD
	c.BackgroundTransparency = 0.24
	c.BorderSizePixel = 0
	c.Parent = p
	Instance.new("UICorner", c).CornerRadius = UDim.new(0, 9)
	brd(c, 1.0, CFG.ROXO, 0.36)
	return c
end

local function mkSec(p, titulo, y)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -24, 0, 22)
	row.Position = UDim2.new(0, 12, 0, y)
	row.BackgroundTransparency = 1
	row.Parent = p

	local dot = Instance.new("Frame")
	dot.Size = UDim2.new(0, 6, 0, 6)
	dot.Position = UDim2.new(0, 0, 0.5, 0)
	dot.AnchorPoint = Vector2.new(0, 0.5)
	dot.BackgroundColor3 = CFG.ROXO_NEXUS
	dot.BorderSizePixel = 0
	dot.Parent = row
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -14, 1, 0)
	lbl.Position = UDim2.new(0, 12, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = string.upper(tostring(titulo or ""))
	lbl.TextColor3 = CFG.ROXO_SUAVE
	lbl.TextTransparency = 0
	lbl.TextStrokeTransparency = 1
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row

	local line = Instance.new("Frame")
	line.Size = UDim2.new(1, 0, 0, 1)
	line.Position = UDim2.new(0, 0, 1, -1)
	line.BackgroundColor3 = CFG.ROXO_NEXUS
	line.BackgroundTransparency = 0.65
	line.BorderSizePixel = 0
	line.Parent = row

	return lbl
end

local function mkBtn(p, txt, pos, sz, ts)
	local b = Instance.new("TextButton")
	b.Size, b.Position, b.BackgroundColor3, b.Text = sz, pos, CFG.CINZA, txt
	b.TextColor3, b.Font, b.TextSize, b.BorderSizePixel = Color3.fromRGB(246, 242, 255), Enum.Font.GothamBold, ts or 11, 0
	b.TextStrokeTransparency = 1
	b.AutoButtonColor = false
	b.Parent = p
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	brd(b, 1.0, CFG.ROXO, 0.36)
	return b
end

local function mkBox(p, ph, pos, alt)
	local bx = Instance.new("TextBox")
	bx.Size, bx.Position, bx.BackgroundColor3, bx.Text = UDim2.new(1, -24, 0, alt or 24), pos, CFG.FUNDO_PAINEL, ""
	bx.PlaceholderText, bx.PlaceholderColor3 = ph, Color3.fromRGB(145, 138, 174)
	bx.TextColor3, bx.Font, bx.TextSize, bx.ClearTextOnFocus, bx.BorderSizePixel = Color3.fromRGB(246, 242, 255), Enum.Font.GothamMedium, 11, false, 0
	bx.TextStrokeTransparency = 1
	bx.Parent = p
	Instance.new("UICorner", bx).CornerRadius = UDim.new(0, 7)
	brd(bx, 1.0, CFG.ROXO, 0.36)
	return bx
end

local function formatarRotuloValor(rot, val)
	if rot == "Suavização Lock: " then
		if val <= 0 then
			return rot .. "0% (Instantâneo)"
		end
		return rot .. tostring(val) .. "%"
	end
	return rot .. tostring(val)
end

local function mkSlider(p, rot, y, mn, mx, ini, fn)
	local lbl = Instance.new("TextLabel")
	lbl.Size, lbl.Position, lbl.BackgroundTransparency = UDim2.new(1, -24, 0, 15), UDim2.new(0, 12, 0, y), 1
	lbl.Text, lbl.TextColor3, lbl.Font, lbl.TextSize = formatarRotuloValor(rot, ini), Color3.fromRGB(236, 230, 252), Enum.Font.GothamBold, 11
	lbl.TextStrokeTransparency = 1
	lbl.TextXAlignment, lbl.Parent = Enum.TextXAlignment.Left, p

	local tr = Instance.new("TextButton")
	tr.Size, tr.Position, tr.BackgroundColor3 = UDim2.new(1, -24, 0, 14), UDim2.new(0, 12, 0, y + 17), CFG.CINZA
	tr.Text, tr.AutoButtonColor, tr.BorderSizePixel, tr.Parent = "", false, 0, p
	Instance.new("UICorner", tr).CornerRadius = UDim.new(1, 0)
	brd(tr, 1.0, CFG.ROXO, 0.36)

	local fl = Instance.new("Frame")
	fl.Size, fl.BackgroundColor3, fl.BorderSizePixel, fl.Parent = UDim2.new(0, 0, 1, 0), CFG.ROXO_NEXUS, 0, tr
	Instance.new("UICorner", fl).CornerRadius = UDim.new(1, 0)

	local kb = Instance.new("Frame")
	kb.Size, kb.Position, kb.AnchorPoint = UDim2.new(0, 15, 0, 15), UDim2.new(0, 0, 0.5, 0), Vector2.new(0.5, 0.5)
	kb.BackgroundColor3, kb.BorderSizePixel, kb.Parent = Color3.fromRGB(252, 248, 255), 0, tr
	Instance.new("UICorner", kb).CornerRadius = UDim.new(1, 0)
	brd(kb, 1.1, CFG.ROXO_NEXUS, 0.15)

	local function setV(nv, disp)
		local cl = math.clamp(math.floor(nv + 0.5), mn, mx)
		local pct = math.clamp((cl - mn) / math.max(mx - mn, 1), 0, 1)
		fl.Size = UDim2.new(pct, 0, 1, 0)
		kb.Position = UDim2.new(pct, 0, 0.5, 0)
		lbl.Text = formatarRotuloValor(rot, cl)
		if disp and fn then fn(cl) end
	end
	setV(ini, false)

	return {
		track = tr,
		setValor = function(nv, disp) setV(nv, disp) end,
		setValorPorPosicaoX = function(px)
			local rel = math.clamp((px - tr.AbsolutePosition.X) / math.max(tr.AbsoluteSize.X, 1), 0, 1)
			setV(mn + rel * (mx - mn), true)
		end
	}
end

local function mkScrollPage(parentFrame, canvasHeight)
	local sf = Instance.new("ScrollingFrame")
	sf.Size = UDim2.new(1, 0, 1, 0)
	sf.Position = UDim2.new(0, 0, 0, 0)
	sf.BackgroundTransparency = 1
	sf.BorderSizePixel = 0
	sf.ScrollBarThickness = 5
	sf.ScrollBarImageColor3 = CFG.ROXO_NEXUS
	sf.ScrollBarImageTransparency = 0.22
	sf.ScrollingDirection = Enum.ScrollingDirection.Y
	sf.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
	sf.CanvasSize = UDim2.new(0, 0, 0, canvasHeight or 600)
	sf.ZIndex = 3
	sf.Parent = parentFrame
	return sf
end

local function criarFundoAnimado(parentFrame)
	local bgHolder = Instance.new("Frame")
	bgHolder.Name = "VoidAnimatedBackdrop"
	bgHolder.Size = UDim2.new(1, 0, 1, 0)
	bgHolder.Position = UDim2.new(0, 0, 0, 0)
	bgHolder.BackgroundTransparency = 1
	bgHolder.BorderSizePixel = 0
	bgHolder.ZIndex = 1
	bgHolder.Visible = S.fundoAnimado
	bgHolder.Parent = parentFrame

	local gradBase = Instance.new("UIGradient")
	gradBase.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 8, 34)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(7, 5, 14)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 6, 26)),
	})
	gradBase.Rotation = 135

	local baseFill = Instance.new("Frame")
	baseFill.Size = UDim2.new(1, 0, 1, 0)
	baseFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	baseFill.BackgroundTransparency = 0.35
	baseFill.BorderSizePixel = 0
	baseFill.ZIndex = 1
	baseFill.Parent = bgHolder
	gradBase.Parent = baseFill

	local fumacas = {}
	local wPainel, hPainel = CFG.PAINEL_W, CFG.PAINEL_H
	for i = 1, 5 do
		local wF = math.random(220, 320)
		local hF = math.random(130, 210)
		local f = Instance.new("Frame")
		f.Name = "VoidSmoke_" .. tostring(i)
		f.Size = UDim2.new(0, wF, 0, hF)
		f.Position = UDim2.new(0, math.random(-40, wPainel - 120), 0, math.random(-30, hPainel - 100))
		f.BackgroundColor3 = (i % 2 == 0) and Color3.fromRGB(88, 28, 175) or Color3.fromRGB(36, 14, 72)
		f.BackgroundTransparency = 0.86
		f.BorderSizePixel = 0
		f.ZIndex = 1
		f.Parent = bgHolder
		Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
		table.insert(fumacas, {
			frame = f,
			baseX = f.Position.X.Offset,
			baseY = f.Position.Y.Offset,
			ampX = math.random(18, 42),
			ampY = math.random(14, 34),
			spd = (math.random(35, 75)) / 100,
			fase = math.random() * math.pi * 2,
		})
	end

	local particulas = {}
	for i = 1, 22 do
		local tamP = math.random(3, 7)
		local p = Instance.new("Frame")
		p.Name = "VoidParticle_" .. tostring(i)
		p.Size = UDim2.new(0, tamP, 0, tamP)
		local xIni = math.random(10, wPainel - 16)
		local yIni = math.random(10, hPainel - 16)
		p.Position = UDim2.new(0, xIni, 0, yIni)
		p.BackgroundColor3 = (i % 3 == 0) and Color3.fromRGB(210, 170, 255) or CFG.ROXO_NEXUS
		p.BackgroundTransparency = math.random(25, 65) / 100
		p.BorderSizePixel = 0
		p.ZIndex = 2
		p.Parent = bgHolder
		Instance.new("UICorner", p).CornerRadius = UDim.new(1, 0)
		table.insert(particulas, {
			frame = p,
			x = xIni,
			y = yIni,
			vx = (math.random(-14, 14)) / 10,
			vy = -((math.random(10, 28)) / 10),
			fase = math.random() * math.pi * 2,
		})
	end

	task.spawn(function()
		while bgHolder and bgHolder.Parent do
			if getgenv and getgenv().VoidPainelSession ~= MINHA_SESSAO then break end
			if S.fundoAnimado and bgHolder.Visible then
				local t = os.clock()
				for _, sm in ipairs(fumacas) do
					if sm.frame and sm.frame.Parent then
						local ox = sm.baseX + math.sin(t * sm.spd + sm.fase) * sm.ampX
						local oy = sm.baseY + math.cos(t * (sm.spd * 0.8) + sm.fase) * sm.ampY
						sm.frame.Position = UDim2.new(0, ox, 0, oy)
					end
				end
				for _, pt in ipairs(particulas) do
					if pt.frame and pt.frame.Parent then
						pt.x += pt.vx + math.sin(t * 2.1 + pt.fase) * 0.25
						pt.y += pt.vy
						if pt.y < -12 then
							pt.y = hPainel + 8
							pt.x = math.random(12, wPainel - 16)
						elseif pt.y > (hPainel + 12) then
							pt.y = -8
							pt.x = math.random(12, wPainel - 16)
						end
						if pt.x < 6 then pt.x = wPainel - 10 elseif pt.x > (wPainel - 6) then pt.x = 10 end
						pt.frame.Position = UDim2.new(0, pt.x, 0, pt.y)
						pt.frame.BackgroundTransparency = 0.35 + ((math.sin(t * 3.2 + pt.fase) + 1) * 0.25)
					end
				end
			end
			task.wait(0.03)
		end
	end)

	return bgHolder
end

local function criarPainel()
	if not parentGui then return end
	local ant = parentGui:FindFirstChild("UniversalCombatPanel")
	if ant then ant:Destroy() end

	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.Parent = "UniversalCombatPanel", false, parentGui

	local fr = Instance.new("Frame")
	fr.Size, fr.Position, fr.BackgroundColor3 = UDim2.new(0, CFG.PAINEL_W, 0, CFG.PAINEL_H), CFG.POS_PAINEL, CFG.FUNDO_PAINEL
	fr.BorderSizePixel, fr.Active, fr.ClipsDescendants, fr.Parent = 0, true, true, gui
	Instance.new("UICorner", fr).CornerRadius = UDim.new(0, 14)
	brd(fr, 1.5, CFG.ROXO_NEXUS, 0.20)

	local bgAnimado = criarFundoAnimado(fr)

	local topTrim = Instance.new("Frame")
	topTrim.Size = UDim2.new(1, -40, 0, 2)
	topTrim.Position = UDim2.new(0, 20, 0, 4)
	topTrim.BackgroundColor3 = CFG.ROXO_NEXUS
	topTrim.BackgroundTransparency = 0.35
	topTrim.BorderSizePixel = 0
	topTrim.ZIndex = 3
	topTrim.Parent = fr

	local topBar = Instance.new("Frame")
	topBar.Size = UDim2.new(1, -28, 0, 42)
	topBar.Position = UDim2.new(0, 14, 0, 10)
	topBar.BackgroundColor3 = CFG.FUNDO_TOPO
	topBar.BackgroundTransparency = 0.16
	topBar.BorderSizePixel = 0
	topBar.ZIndex = 3
	topBar.Parent = fr
	Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 10)
	brd(topBar, 1.2, CFG.ROXO_NEXUS, 0.25)

	local accent = Instance.new("Frame")
	accent.Size = UDim2.new(0, 5, 1, -14)
	accent.Position = UDim2.new(0, 11, 0, 7)
	accent.BackgroundColor3 = CFG.ROXO_NEXUS
	accent.BorderSizePixel = 0
	accent.ZIndex = 4
	accent.Parent = topBar
	Instance.new("UICorner", accent).CornerRadius = UDim.new(1, 0)

	local tit = Instance.new("TextLabel")
	tit.Size = UDim2.new(1, EH_HIGHSCHOOL_RP and -84 or -26, 1, 0)
	tit.Position = UDim2.new(0, 22, 0, 0)
	tit.BackgroundTransparency = 1
	tit.Text = "THE VOID PAINEL"
	tit.TextColor3 = Color3.fromRGB(255, 253, 255)
	tit.TextStrokeTransparency = 1
	tit.Font = Enum.Font.GothamBlack
	tit.TextSize = 15
	tit.TextXAlignment = Enum.TextXAlignment.Left
	tit.ZIndex = 4
	tit.Parent = topBar

	if EH_HIGHSCHOOL_RP then
		local tagHs = Instance.new("TextLabel")
		tagHs.Size = UDim2.new(0, 52, 0, 18)
		tagHs.Position = UDim2.new(1, -60, 0.5, 0)
		tagHs.AnchorPoint = Vector2.new(0, 0.5)
		tagHs.BackgroundColor3 = Color3.fromRGB(26, 20, 38)
		tagHs.BackgroundTransparency = 0.25
		tagHs.Text = "HS RP"
		tagHs.TextColor3 = Color3.fromRGB(168, 142, 206)
		tagHs.TextStrokeTransparency = 1
		tagHs.Font = Enum.Font.GothamBold
		tagHs.TextSize = 9
		tagHs.BorderSizePixel = 0
		tagHs.ZIndex = 4
		tagHs.Parent = topBar
		Instance.new("UICorner", tagHs).CornerRadius = UDim.new(0, 5)
		brd(tagHs, 0.8, CFG.ROXO, 0.55)
	end

	local abas = { "Combat", "Move", "Visual", "Misc", "Config" }
	local tBtns, tPags = {}, {}
	local bar = Instance.new("Frame")
	bar.Size, bar.Position, bar.BackgroundTransparency, bar.ZIndex, bar.Parent = UDim2.new(1, -28, 0, 30), UDim2.new(0, 14, 0, 60), 1, 3, fr
	local gapAbas = 6
	local innerW = CFG.PAINEL_W - 28
	local wAba = math.floor((innerW - gapAbas * (#abas - 1)) / #abas)

	local rodapeH = 44
	local topoConteudoY = 98
	local altConteudo = CFG.PAINEL_H - topoConteudoY - rodapeH - 12

	local function selAba(esc)
		for n, pg in pairs(tPags) do
			local on = (n == esc)
			pg.Visible = on
			local b = tBtns[n]
			if b then
				b.BackgroundColor3 = on and CFG.ROXO_ON or CFG.CINZA
				b.TextColor3 = on and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(198, 192, 220)
			end
		end
	end

	for i, n in ipairs(abas) do
		local tb = Instance.new("TextButton")
		tb.Size, tb.Position, tb.BackgroundColor3, tb.Text = UDim2.new(0, wAba, 1, 0), UDim2.new(0, (i - 1) * (wAba + gapAbas), 0, 0), CFG.CINZA, n
		tb.BackgroundTransparency = 0.14
		tb.TextColor3, tb.Font, tb.TextSize, tb.BorderSizePixel, tb.ZIndex, tb.Parent = Color3.fromRGB(236, 232, 248), Enum.Font.GothamBold, 11, 0, 3, bar
		tb.TextStrokeTransparency = 1
		tb.AutoButtonColor = false
		Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 7)
		brd(tb, 1.0, CFG.ROXO, 0.36)

		local pg = Instance.new("Frame")
		pg.Size, pg.Position, pg.BackgroundTransparency, pg.Visible, pg.ZIndex, pg.Parent = UDim2.new(1, 0, 0, altConteudo), UDim2.new(0, 0, 0, topoConteudoY), 1, i == 1, 3, fr
		tBtns[n], tPags[n] = tb, pg
	end
	for n, tb in pairs(tBtns) do tb.MouseButton1Click:Connect(function() selAba(n) end) end

	local pC = mkScrollPage(tPags.Combat, 610)
	local cAtk = mkCard(pC, 2, 178)
	mkSec(cAtk, "ATAQUE E MIRA", 8)
	local bAuto = mkBtn(cAtk, "AutoClick VOID (E): OFF", UDim2.new(0, 12, 0, 35), UDim2.new(1, -24, 0, 27), 11)
	local bLock = mkBtn(cAtk, S.lockOn and "Target Lock: ON" or "Target Lock: OFF", UDim2.new(0, 12, 0, 67), UDim2.new(0.5, -15, 0, 27), 11); bLock.BackgroundColor3 = S.lockOn and CFG.ROXO_ON or CFG.CINZA
	local bPvp = mkBtn(cAtk, S.pvpLoop and "PvP Focus Loop: ON" or "PvP Focus Loop: OFF", UDim2.new(0.5, 3, 0, 67), UDim2.new(0.5, -15, 0, 27), 11); bPvp.BackgroundColor3 = S.pvpLoop and CFG.ROXO_ON or CFG.CINZA
	local bKa = mkBtn(cAtk, S.ka and "Kill Aura (Q): ON" or "Kill Aura (Q): OFF", UDim2.new(0, 12, 0, 99), UDim2.new(0.5, -15, 0, 27), 11); bKa.BackgroundColor3 = S.ka and CFG.ROXO_ON or CFG.CINZA
	local bCost = mkBtn(cAtk, S.backCostas and "Back / Costas: ON" or "Back / Costas: OFF", UDim2.new(0.5, 3, 0, 99), UDim2.new(0.5, -15, 0, 27), 11); bCost.BackgroundColor3 = S.backCostas and CFG.ROXO_ON or CFG.CINZA
	local slLockSmooth = mkSlider(cAtk, "Suavização Lock: ", 131, CFG.LOCK_SMOOTH_MIN, CFG.LOCK_SMOOTH_MAX, S.lockSmooth, function(v) S.lockSmooth = v end)

	local cGrab = mkCard(pC, 190, 192)
	mkSec(cGrab, "GRAB E VOID", 8)
	local bGrabAssist = mkBtn(cGrab, S.grabAssist and "TP + Grab (C): ON" or "TP + Grab (C): OFF", UDim2.new(0, 12, 0, 35), UDim2.new(0.5, -15, 0, 28), 11); bGrabAssist.BackgroundColor3 = S.grabAssist and CFG.ROXO_ON or CFG.CINZA
	local bSpamGrab = mkBtn(cGrab, S.spamGrab and "Spam Grab: ON" or "Spam Grab: OFF", UDim2.new(0.5, 3, 0, 35), UDim2.new(0.5, -15, 0, 28), 11); bSpamGrab.BackgroundColor3 = S.spamGrab and CFG.ROXO_ON or CFG.CINZA
	local bVoidGrab = mkBtn(cGrab, "Void Grab (H): Gatilho", UDim2.new(0, 12, 0, 69), UDim2.new(0.5, -15, 0, 28), 11); bVoidGrab.BackgroundColor3 = CFG.CINZA
	local bAntiVoid = mkBtn(cGrab, S.antiVoid and "Anti-Void: ON" or "Anti-Void: OFF", UDim2.new(0.5, 3, 0, 69), UDim2.new(0.5, -15, 0, 28), 11); bAntiVoid.BackgroundColor3 = S.antiVoid and CFG.ROXO_ON or CFG.CINZA
	local slGrabDist = mkSlider(cGrab, "Alcance Grab: ", 105, 1, 100, S.grabDist, function(v) S.grabDist = v end)
	local slGrabPull = mkSlider(cGrab, "Distância Puxar: ", 147, 1, 100, S.grabPullDist, function(v) S.grabPullDist = v end)

	local cHit = mkCard(pC, 392, 164)
	mkSec(cHit, "HITBOX E ALVOS", 8)
	local bHit = mkBtn(cHit, S.hitOn and "Hitbox: ON" or "Hitbox: OFF", UDim2.new(0, 12, 0, 35), UDim2.new(0.5, -15, 0, 26), 11); bHit.BackgroundColor3 = S.hitOn and CFG.ROXO_ON or CFG.CINZA
	local bVis = mkBtn(cHit, S.hitVis and "Visível: Sim" or "Visível: Não", UDim2.new(0.5, 3, 0, 35), UDim2.new(0.5, -15, 0, 26), 11); bVis.BackgroundColor3 = S.hitVis and CFG.ROXO_ON or CFG.CINZA
	local slSize = mkSlider(cHit, "Tamanho Hitbox: ", 67, 4, CFG.HIT_MAX, S.hitSize, function(v) S.hitSize = v; syncHitMarc() end)
	local bxAmg = mkBox(cHit, "AMG (ex: ana pedro)...", UDim2.new(0, 12, 0, 107), 23)
	local bxFoc = mkBox(cHit, "Focus (ex: alvo1 alvo2)...", UDim2.new(0, 12, 0, 134), 23)

	local cBack = mkCard(pC, 566, 44)
	local bxBck = mkBox(cBack, "Back / Costas (quem puxar)...", UDim2.new(0, 12, 0, 10), 24)

	bxAmg:GetPropertyChangedSignal("Text"):Connect(function()
		S.amg = bxAmg.Text
		if S.alvoTrava and ehAmg(S.alvoTrava) then limparAlvoTrava() end
		if S.alvoPvp and ehAmg(S.alvoPvp) then S.alvoPvp = nil end
		syncHitMarc()
	end)
	bxFoc:GetPropertyChangedSignal("Text"):Connect(function()
		S.focus = bxFoc.Text
		if S.alvoTrava and not elegivel(S.alvoTrava) then limparAlvoTrava() end
		syncHitMarc()
	end)
	bxBck:GetPropertyChangedSignal("Text"):Connect(function() S.backFilt = bxBck.Text end)

	local pM = mkScrollPage(tPags.Move, 292)
	local cSpd = mkCard(pM, 2, 154)
	mkSec(cSpd, "VELOCIDADE DE MOVIMENTO", 8)
	local bSpd = mkBtn(cSpd, S.speedOn and "Speed: ON" or "Speed: OFF", UDim2.new(0, 12, 0, 35), UDim2.new(1, -24, 0, 28), 11); bSpd.BackgroundColor3 = S.speedOn and CFG.ROXO_ON or CFG.CINZA

	local mBox = Instance.new("Frame")
	mBox.Size, mBox.Position, mBox.BackgroundColor3, mBox.BorderSizePixel, mBox.Parent = UDim2.new(1, -24, 0, 30), UDim2.new(0, 12, 0, 69), CFG.FUNDO_PAINEL, 0, cSpd
	Instance.new("UICorner", mBox).CornerRadius = UDim.new(0, 7)
	local mStr = brd(mBox, 1.0, CFG.ROXO, 0.36)
	local bPrev = Instance.new("TextButton"); bPrev.Size, bPrev.Position, bPrev.BackgroundColor3, bPrev.Text = UDim2.new(0, 34, 1, -4), UDim2.new(0, 2, 0, 2), CFG.CINZA, "<"
	bPrev.TextColor3, bPrev.Font, bPrev.TextSize, bPrev.BorderSizePixel, bPrev.Parent = Color3.fromRGB(245, 242, 255), Enum.Font.GothamBlack, 12, 0, mBox; bPrev.TextStrokeTransparency = 1; bPrev.AutoButtonColor = false; Instance.new("UICorner", bPrev).CornerRadius = UDim.new(0, 5)
	local lMod = Instance.new("TextLabel"); lMod.Size, lMod.Position, lMod.BackgroundTransparency = UDim2.new(1, -72, 1, 0), UDim2.new(0, 36, 0, 0), 1
	lMod.Text, lMod.TextColor3, lMod.Font, lMod.TextSize, lMod.Parent = "Modo: " .. (CFG.MODOS_SPEED[S.speedIdx] or "CFrame"), Color3.fromRGB(228, 204, 255), Enum.Font.GothamBold, 11, mBox; lMod.TextStrokeTransparency = 1
	local bNext = Instance.new("TextButton"); bNext.Size, bNext.Position, bNext.BackgroundColor3, bNext.Text = UDim2.new(0, 34, 1, -4), UDim2.new(1, -36, 0, 2), CFG.CINZA, ">"
	bNext.TextColor3, bNext.Font, bNext.TextSize, bNext.BorderSizePixel, bNext.Parent = Color3.fromRGB(245, 242, 255), Enum.Font.GothamBlack, 12, 0, mBox; bNext.TextStrokeTransparency = 1; bNext.AutoButtonColor = false; Instance.new("UICorner", bNext).CornerRadius = UDim.new(0, 5)

	local function updMod()
		lMod.Text = "Modo: " .. (CFG.MODOS_SPEED[S.speedIdx] or "CFrame")
		mStr.Color = S.speedOn and CFG.ROXO_NEXUS or CFG.ROXO
		restWs()
	end
	local function cicMod(d) S.speedIdx = ((S.speedIdx - 1 + d) % #CFG.MODOS_SPEED) + 1; updMod() end
	bPrev.MouseButton1Click:Connect(function() cicMod(-1) end)
	bNext.MouseButton1Click:Connect(function() cicMod(1) end)

	local slSpd = mkSlider(cSpd, "Velocidade Speed: ", 106, CFG.SPEED_MIN, CFG.SPEED_MAX, S.speedVal, function(v) S.speedVal = v end)

	local cJmp = mkCard(pM, 166, 122)
	mkSec(cJmp, "IMPULSO E PULO", 8)
	local bJmp = mkBtn(cJmp, S.jumpOn and "Jump (Multi): ON" or "Jump (Multi): OFF", UDim2.new(0, 12, 0, 35), UDim2.new(1, -24, 0, 28), 11); bJmp.BackgroundColor3 = S.jumpOn and CFG.ROXO_ON or CFG.CINZA
	local slJmp = mkSlider(cJmp, "Potência Jump: ", 70, CFG.JUMP_MIN, CFG.JUMP_MAX, S.jumpVal, function(v) S.jumpVal = v; aplJump() end)

	local pV = mkScrollPage(tPags.Visual, 314)
	local cHud = mkCard(pV, 2, 168)
	mkSec(cHud, "PERSONAGEM", 8)
	local bNa = mkBtn(cHud, S.noAnim and "No Animation: ON" or "No Animation: OFF", UDim2.new(0, 12, 0, 35), UDim2.new(0.5, -15, 0, 28), 11); bNa.BackgroundColor3 = S.noAnim and CFG.ROXO_ON or CFG.CINZA
	local bIv = mkBtn(cHud, S.inv and "Invisível: ON" or "Invisível: OFF", UDim2.new(0.5, 3, 0, 35), UDim2.new(0.5, -15, 0, 28), 11); bIv.BackgroundColor3 = S.inv and CFG.ROXO_ON or CFG.CINZA
	local bHl = mkBtn(cHud, S.hudLosango and "HUD Losango: ON" or "HUD Losango: OFF", UDim2.new(0, 12, 0, 69), UDim2.new(0.5, -15, 0, 28), 11); bHl.BackgroundColor3 = S.hudLosango and CFG.ROXO_ON or CFG.CINZA
	local bHs = mkBtn(cHud, S.hudStats and "FPS / MS: ON" or "FPS / MS: OFF", UDim2.new(0.5, 3, 0, 69), UDim2.new(0.5, -15, 0, 28), 11); bHs.BackgroundColor3 = S.hudStats and CFG.ROXO_ON or CFG.CINZA
	local bBgAnim = mkBtn(cHud, S.fundoAnimado and "Fundo Animado: ON" or "Fundo Animado: OFF", UDim2.new(0, 12, 0, 103), UDim2.new(1, -24, 0, 28), 11); bBgAnim.BackgroundColor3 = S.fundoAnimado and CFG.ROXO_ON or CFG.CINZA

	local cEsp = mkCard(pV, 180, 138)
	mkSec(cEsp, "VOID ESP", 8)
	local bEsp = mkBtn(cEsp, S.espOn and "VOID ESP: ON" or "VOID ESP: OFF", UDim2.new(0, 12, 0, 35), UDim2.new(1, -24, 0, 28), 11); bEsp.BackgroundColor3 = S.espOn and CFG.ROXO_ON or CFG.CINZA
	local bEspN = mkBtn(cEsp, S.espName and "ESP Name: ON" or "ESP Name: OFF", UDim2.new(0, 12, 0, 69), UDim2.new(0.5, -15, 0, 26), 11); bEspN.BackgroundColor3 = S.espName and CFG.ROXO_ON or CFG.CINZA
	local bEspH = mkBtn(cEsp, S.espHp and "ESP Health: ON" or "ESP Health: OFF", UDim2.new(0.5, 3, 0, 69), UDim2.new(0.5, -15, 0, 26), 11); bEspH.BackgroundColor3 = S.espHp and CFG.ROXO_ON or CFG.CINZA
	local bEspB = mkBtn(cEsp, S.espBody and "ESP Body: ON" or "ESP Body: OFF", UDim2.new(0, 12, 0, 101), UDim2.new(1, -24, 0, 26), 11); bEspB.BackgroundColor3 = S.espBody and CFG.ROXO_ON or CFG.CINZA

	local pMisc = mkScrollPage(tPags.Misc, 244)
	local cMiscProt = mkCard(pMisc, 2, 136)
	mkSec(cMiscProt, "PROTEÇÕES VARIADAS", 8)
	local bRag = mkBtn(cMiscProt, S.antiRag and "Anti-Ragdoll: ON" or "Anti-Ragdoll: OFF", UDim2.new(0, 12, 0, 35), UDim2.new(0.5, -15, 0, 28), 11); bRag.BackgroundColor3 = S.antiRag and CFG.ROXO_ON or CFG.CINZA
	local bGrab = mkBtn(cMiscProt, S.antiGrab and "Anti Grab Rag: ON" or "Anti Grab Rag: OFF", UDim2.new(0.5, 3, 0, 35), UDim2.new(0.5, -15, 0, 28), 11); bGrab.BackgroundColor3 = S.antiGrab and CFG.ROXO_ON or CFG.CINZA
	local bDtp = mkBtn(cMiscProt, S.deathTp and "Death TP: ON" or "Death TP: OFF", UDim2.new(0, 12, 0, 69), UDim2.new(0.5, -15, 0, 28), 11); bDtp.BackgroundColor3 = S.deathTp and CFG.ROXO_ON or CFG.CINZA
	local bNs = mkBtn(cMiscProt, S.noSlow and "No Slow: ON" or "No Slow: OFF", UDim2.new(0.5, 3, 0, 69), UDim2.new(0.5, -15, 0, 28), 11); bNs.BackgroundColor3 = S.noSlow and CFG.ROXO_ON or CFG.CINZA

	local cMiscUtil = mkCard(pMisc, 148, 84)
	mkSec(cMiscUtil, "ESTADO E UTILIDADES", 8)
	local bFgt = mkBtn(cMiscUtil, S.fighting and "Combate: ON" or "Combate: OFF", UDim2.new(0, 12, 0, 35), UDim2.new(0.5, -15, 0, 34), 11); bFgt.BackgroundColor3 = S.fighting and CFG.ROXO_ON or CFG.CINZA
	local bMouseLivre = mkBtn(cMiscUtil, S.mouseLivre and "Mouse Livre: ON" or "Mouse Livre: OFF", UDim2.new(0.5, 3, 0, 35), UDim2.new(0.5, -15, 0, 34), 11); bMouseLivre.BackgroundColor3 = S.mouseLivre and CFG.ROXO_ON or CFG.CINZA

	local pCfg = mkScrollPage(tPags.Config, 336)
	local cCfgPerf = mkCard(pCfg, 2, 92)
	mkSec(cCfgPerf, "DESEMPENHO", 8)
	local bOpt = mkBtn(cCfgPerf, S.boostFps and "Otimizar FPS / Rede: ON" or "Otimizar FPS / Rede: OFF", UDim2.new(0, 12, 0, 35), UDim2.new(1, -24, 0, 42), 11); bOpt.BackgroundColor3 = S.boostFps and CFG.ROXO_ON or CFG.CINZA
	local bRst = mkBtn(cCfgPerf, "Resetar Posição", UDim2.new(0, 12, 0, 82), UDim2.new(0.5, -15, 0, 28), 11)
	local bRstChar = mkBtn(cCfgPerf, "Resetar Personagem", UDim2.new(0.5, 3, 0, 82), UDim2.new(0.5, -15, 0, 28), 11)
	cCfgPerf.Size = UDim2.new(1, -28, 0, 122)

	local atalhosLista = {
		{ tecla = "E", acao = "AutoClick VOID" },
		{ tecla = "Q", acao = "Kill Aura" },
		{ tecla = "C", acao = "TP + Grab no Alvo" },
		{ tecla = "H", acao = "Gatilho Void Grab" },
		{ tecla = "J", acao = "Abrir / Ocultar Painel" },
		{ tecla = "R / RMB", acao = "Cancelar PvP Loop" },
	}
	local cCfgKeys = mkCard(pCfg, 134, 34 + (#atalhosLista * 28))
	mkSec(cCfgKeys, "ATALHOS DO TECLADO", 8)

	for idx, item in ipairs(atalhosLista) do
		local yRow = 34 + ((idx - 1) * 28)
		local rowBg = Instance.new("Frame")
		rowBg.Size = UDim2.new(1, -24, 0, 23)
		rowBg.Position = UDim2.new(0, 12, 0, yRow)
		rowBg.BackgroundColor3 = CFG.FUNDO_PAINEL
		rowBg.BackgroundTransparency = 0.25
		rowBg.BorderSizePixel = 0
		rowBg.Parent = cCfgKeys
		Instance.new("UICorner", rowBg).CornerRadius = UDim.new(0, 6)
		brd(rowBg, 0.8, CFG.ROXO, 0.45)

		local keyBadge = Instance.new("TextLabel")
		keyBadge.Size = UDim2.new(0, 62, 1, -4)
		keyBadge.Position = UDim2.new(0, 3, 0, 2)
		keyBadge.BackgroundColor3 = CFG.ROXO_ON
		keyBadge.Text = item.tecla
		keyBadge.TextColor3 = Color3.fromRGB(255, 255, 255)
		keyBadge.TextStrokeTransparency = 1
		keyBadge.Font = Enum.Font.GothamBlack
		keyBadge.TextSize = 10
		keyBadge.BorderSizePixel = 0
		keyBadge.Parent = rowBg
		Instance.new("UICorner", keyBadge).CornerRadius = UDim.new(0, 5)

		local descLbl = Instance.new("TextLabel")
		descLbl.Size = UDim2.new(1, -76, 1, 0)
		descLbl.Position = UDim2.new(0, 72, 0, 0)
		descLbl.BackgroundTransparency = 1
		descLbl.Text = item.acao
		descLbl.TextColor3 = Color3.fromRGB(246, 244, 255)
		descLbl.TextStrokeTransparency = 1
		descLbl.Font = Enum.Font.GothamBold
		descLbl.TextSize = 11
		descLbl.TextXAlignment = Enum.TextXAlignment.Left
		descLbl.Parent = rowBg
	end

	local rodBox = Instance.new("Frame")
	rodBox.Size = UDim2.new(1, -28, 0, 30)
	rodBox.Position = UDim2.new(0, 14, 1, -38)
	rodBox.BackgroundColor3 = CFG.FUNDO_RODAPE
	rodBox.BackgroundTransparency = 0.16
	rodBox.BorderSizePixel = 0
	rodBox.ZIndex = 3
	rodBox.Parent = fr
	Instance.new("UICorner", rodBox).CornerRadius = UDim.new(0, 8)
	brd(rodBox, 1.0, CFG.ROXO_NEXUS, 0.35)

	local rod = Instance.new("TextLabel")
	rod.Size, rod.Position, rod.BackgroundTransparency = UDim2.new(1, -16, 1, 0), UDim2.new(0, 8, 0, 0), 1
	rod.Text, rod.TextColor3, rod.Font, rod.TextSize, rod.ZIndex, rod.Parent = "By: VOID Santos7x", Color3.fromRGB(232, 210, 255), Enum.Font.GothamBold, 11, 4, rodBox
	rod.TextStrokeTransparency = 1

	local dragSl, dragFr, offFr = nil, false, Vector2.zero
	for _, sl in ipairs({ slLockSmooth, slGrabDist, slGrabPull, slSize, slSpd, slJmp }) do
		sl.track.MouseButton1Down:Connect(function() dragSl, dragFr = sl, false; sl.setValorPorPosicaoX(UserInputService:GetMouseLocation().X) end)
	end
	fr.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 and not dragSl then
			dragFr = true
			offFr = Vector2.new(inp.Position.X - fr.AbsolutePosition.X, inp.Position.Y - fr.AbsolutePosition.Y)
		end
	end)
	UserInputService.InputChanged:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseMovement then
			if dragSl then dragSl.setValorPorPosicaoX(inp.Position.X)
			elseif dragFr then fr.Position = UDim2.new(0, inp.Position.X - offFr.X, 0, inp.Position.Y - offFr.Y) end
		end
	end)
	UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then dragSl, dragFr = nil, false end
	end)

	bAuto.MouseButton1Click:Connect(function() setLock(not S.ativo) end)
	bLock.MouseButton1Click:Connect(function() S.lockOn = not S.lockOn; bLock.Text = S.lockOn and "Target Lock: ON" or "Target Lock: OFF"; bLock.BackgroundColor3 = S.lockOn and CFG.ROXO_ON or CFG.CINZA; if not S.lockOn then S.alvo = nil end end)
	bPvp.MouseButton1Click:Connect(function() S.pvpLoop = not S.pvpLoop; bPvp.Text = S.pvpLoop and "PvP Focus Loop: ON" or "PvP Focus Loop: OFF"; bPvp.BackgroundColor3 = S.pvpLoop and CFG.ROXO_ON or CFG.CINZA; S.alvoPvp, S.alvo, S.alvoTrava, S.alvoKa, S.tJanelaHit = nil, nil, nil, nil, 0; syncHitMarc() end)
	bCost.MouseButton1Click:Connect(function() S.backCostas = not S.backCostas; bCost.Text = S.backCostas and "Back / Costas: ON" or "Back / Costas: OFF"; bCost.BackgroundColor3 = S.backCostas and CFG.ROXO_ON or CFG.CINZA end)
	bGrabAssist.MouseButton1Click:Connect(function() S.grabAssist = not S.grabAssist; bGrabAssist.Text = S.grabAssist and "TP + Grab (C): ON" or "TP + Grab (C): OFF"; bGrabAssist.BackgroundColor3 = S.grabAssist and CFG.ROXO_ON or CFG.CINZA end)
	bSpamGrab.MouseButton1Click:Connect(function() setSpamGrab(not S.spamGrab) end)
	bVoidGrab.MouseButton1Click:Connect(function() if dispararReverseVoid then dispararReverseVoid(nil, true) end end)
	bAntiVoid.MouseButton1Click:Connect(function() S.antiVoid = not S.antiVoid; bAntiVoid.Text = S.antiVoid and "Anti-Void: ON" or "Anti-Void: OFF"; bAntiVoid.BackgroundColor3 = S.antiVoid and CFG.ROXO_ON or CFG.CINZA end)
	bRag.MouseButton1Click:Connect(function() S.antiRag = not S.antiRag; bRag.Text = S.antiRag and "Anti-Ragdoll: ON" or "Anti-Ragdoll: OFF"; bRag.BackgroundColor3 = S.antiRag and CFG.ROXO_ON or CFG.CINZA end)
	bGrab.MouseButton1Click:Connect(function() S.antiGrab = not S.antiGrab; bGrab.Text = S.antiGrab and "Anti Grab Rag: ON" or "Anti Grab Rag: OFF"; bGrab.BackgroundColor3 = S.antiGrab and CFG.ROXO_ON or CFG.CINZA end)
	bDtp.MouseButton1Click:Connect(function() S.deathTp = not S.deathTp; bDtp.Text = S.deathTp and "Death TP: ON" or "Death TP: OFF"; bDtp.BackgroundColor3 = S.deathTp and CFG.ROXO_ON or CFG.CINZA end)
	bNs.MouseButton1Click:Connect(function() S.noSlow = not S.noSlow; bNs.Text = S.noSlow and "No Slow: ON" or "No Slow: OFF"; bNs.BackgroundColor3 = S.noSlow and CFG.ROXO_ON or CFG.CINZA end)
	bKa.MouseButton1Click:Connect(function() setKa(not S.ka) end)
	bFgt.MouseButton1Click:Connect(function() setFighting(not S.fighting) end)
	bMouseLivre.MouseButton1Click:Connect(function() setMouseLivre(not S.mouseLivre) end)
	bRstChar.MouseButton1Click:Connect(function() resetarPersonagem() end)
	bHit.MouseButton1Click:Connect(function() S.hitOn = not S.hitOn; bHit.Text = S.hitOn and "Hitbox: ON" or "Hitbox: OFF"; bHit.BackgroundColor3 = S.hitOn and CFG.ROXO_ON or CFG.CINZA; syncHitMarc() end)
	bVis.MouseButton1Click:Connect(function() S.hitVis = not S.hitVis; bVis.Text = S.hitVis and "Visível: Sim" or "Visível: Não"; bVis.BackgroundColor3 = S.hitVis and CFG.ROXO_ON or CFG.CINZA; syncHitMarc() end)
	bSpd.MouseButton1Click:Connect(function() S.speedOn = not S.speedOn; bSpd.Text = S.speedOn and "Speed: ON" or "Speed: OFF"; bSpd.BackgroundColor3 = S.speedOn and CFG.ROXO_ON or CFG.CINZA; updMod() end)
	bJmp.MouseButton1Click:Connect(function() S.jumpOn = not S.jumpOn; bJmp.Text = S.jumpOn and "Jump (Multi): ON" or "Jump (Multi): OFF"; bJmp.BackgroundColor3 = S.jumpOn and CFG.ROXO_ON or CFG.CINZA; aplJump() end)
	bNa.MouseButton1Click:Connect(function() setNoAnim(not S.noAnim) end)
	bHl.MouseButton1Click:Connect(function() S.hudLosango = not S.hudLosango; bHl.Text = S.hudLosango and "HUD Losango: ON" or "HUD Losango: OFF"; bHl.BackgroundColor3 = S.hudLosango and CFG.ROXO_ON or CFG.CINZA; if UI.hudGui then UI.hudGui.Enabled = S.hudLosango end end)
	bHs.MouseButton1Click:Connect(function() S.hudStats = not S.hudStats; bHs.Text = S.hudStats and "FPS / MS: ON" or "FPS / MS: OFF"; bHs.BackgroundColor3 = S.hudStats and CFG.ROXO_ON or CFG.CINZA; if UI.stats then UI.stats.Visible = S.hudStats end end)
	bBgAnim.MouseButton1Click:Connect(function()
		S.fundoAnimado = not S.fundoAnimado
		bBgAnim.Text = S.fundoAnimado and "Fundo Animado: ON" or "Fundo Animado: OFF"
		bBgAnim.BackgroundColor3 = S.fundoAnimado and CFG.ROXO_ON or CFG.CINZA
		if bgAnimado then bgAnimado.Visible = S.fundoAnimado end
	end)
	bIv.MouseButton1Click:Connect(function() setInv(not S.inv) end)
	bEsp.MouseButton1Click:Connect(function() S.espOn = not S.espOn; bEsp.Text = S.espOn and "VOID ESP: ON" or "VOID ESP: OFF"; bEsp.BackgroundColor3 = S.espOn and CFG.ROXO_ON or CFG.CINZA; tEsp = 0; S.syncEsp(os.clock()) end)
	bEspN.MouseButton1Click:Connect(function() S.espName = not S.espName; bEspN.Text = S.espName and "ESP Name: ON" or "ESP Name: OFF"; bEspN.BackgroundColor3 = S.espName and CFG.ROXO_ON or CFG.CINZA; tEsp = 0; S.syncEsp(os.clock()) end)
	bEspH.MouseButton1Click:Connect(function() S.espHp = not S.espHp; bEspH.Text = S.espHp and "ESP Health: ON" or "ESP Health: OFF"; bEspH.BackgroundColor3 = S.espHp and CFG.ROXO_ON or CFG.CINZA; tEsp = 0; S.syncEsp(os.clock()) end)
	bEspB.MouseButton1Click:Connect(function() S.espBody = not S.espBody; bEspB.Text = S.espBody and "ESP Body: ON" or "ESP Body: OFF"; bEspB.BackgroundColor3 = S.espBody and CFG.ROXO_ON or CFG.CINZA; tEsp = 0; S.syncEsp(os.clock()) end)
	bOpt.MouseButton1Click:Connect(function() setOptFps(not S.boostFps); bOpt.Text = S.boostFps and "Otimizar FPS / Rede: ON" or "Otimizar FPS / Rede: OFF"; bOpt.BackgroundColor3 = S.boostFps and CFG.ROXO_ON or CFG.CINZA end)
	bRst.MouseButton1Click:Connect(function() fr.Position = CFG.POS_PAINEL end)

	selAba("Combat")
	UI.painel, UI.btnAuto, UI.btnKa, UI.btnInv, UI.btnSpamGrab, UI.btnVoidGrab, UI.btnAntiVoid, UI.btnFight, UI.btnMouseLivre, UI.btnNoAnim, UI.btnBgAnim = fr, bAuto, bKa, bIv, bSpamGrab, bVoidGrab, bAntiVoid, bFgt, bMouseLivre, bNa, bBgAnim
	updKaUI(S.ka)
	updInvUI(S.inv)
	updFightUI()
	updMouseLivreUI()
end

criarPainel()
updLockUI(S.ativo)
syncNoAnim()

local function aplFoco(dt)
	if getgenv and getgenv().UniversalTargetLockActive ~= nil then S.ativo = getgenv().UniversalTargetLockActive end
	updLockUI(S.ativo)
	if not S.ativo or not S.lockOn or S.inv then S.alvo = nil; return end
	local _, mr = getCR(LocalPlayer)
	if not mr then return end
	local alvoRoot = getAlvoAtivoConsistente(mr, CFG.DIST_MAX)
	S.alvo = alvoRoot
	if not S.alvo or not S.alvo.Parent then return end
	local dx, dz = S.alvo.Position.X - mr.Position.X, S.alvo.Position.Z - mr.Position.Z
	if not CFG.ORBITAR and (dx * dx + dz * dz) > 0.0025 then
		local _, ya, _ = mr.CFrame:ToEulerAnglesYXZ()
		local fator = getFatorSuavizacaoLock(dt)
		mr.CFrame = CFrame.new(mr.Position) * CFrame.fromEulerAnglesYXZ(0, ya + (normAng(math.atan2(-dx, -dz) - ya) * fator), 0)
	end
end

UserInputService.InputBegan:Connect(function(inp, gp)
	if getgenv and getgenv().VoidPainelSession ~= MINHA_SESSAO then return end
	if inp.KeyCode == CFG.KEY_GRAB_NATIVO and disparandoGrabSintetico then
		return
	end
	if S.mouseLivre and inp.UserInputType == Enum.UserInputType.MouseButton2 then
		aplMouseLivre()
	end
	if gp or estaDigitando() then return end
	if inp.KeyCode == CFG.KEY_ESPECIAL then
		executarTpEGabComC()
	elseif inp.KeyCode == CFG.KEY_KA then
		setKa(not S.ka)
	elseif inp.KeyCode == CFG.KEY_ATALHO then
		setLock(not S.ativo)
	elseif inp.KeyCode == CFG.KEY_PAINEL and UI.painel then
		UI.painel.Visible = not UI.painel.Visible
	elseif (inp.KeyCode == CFG.KEY_CANCEL_PVP or (inp.UserInputType == Enum.UserInputType.MouseButton2 and not S.mouseLivre)) and S.pvpLoop and S.alvoPvp then
		cancPvp()
	elseif inp.UserInputType == Enum.UserInputType.MouseButton1 and not ignHit then
		local _, mr = getCR(LocalPlayer)
		if mr and S.pvpLoop then
			if not S.alvoPvp then
				S.tJanelaHit = os.clock() + 0.35
				regPvpHit()
				task.defer(regPvpHit)
			else
				S.alvoTrava = S.alvoPvp
				S.alvoKa = S.alvoPvp
			end
		end
	end
end)

UserInputService.InputEnded:Connect(function(inp)
	if getgenv and getgenv().VoidPainelSession ~= MINHA_SESSAO then return end
	if S.mouseLivre and inp.UserInputType == Enum.UserInputType.MouseButton2 then
		aplMouseLivre()
	end
end)

pcall(function() RunService:UnbindFromRenderStep("UniversalCharTargetLock") end)
pcall(function() RunService:UnbindFromRenderStep("VoidGrabPreInput") end)
pcall(function()
	RunService:BindToRenderStep("VoidGrabPreInput", Enum.RenderPriority.Input.Value - 1, function()
		if getgenv and getgenv().VoidPainelSession ~= MINHA_SESSAO then return end
		if S.grabAssist and os.clock() <= S.tJanelaGrab and not estaDigitando() then
			ultimoUsoGrabProprio = os.clock() + 0.20
			aplGrabAssist(false, true)
		end
	end)
end)

local accFps, cntFps, uFps, uPing = 0, 0, nil, nil
RunService.RenderStepped:Connect(function(dt)
	if getgenv and getgenv().VoidPainelSession ~= MINHA_SESSAO then return end
	local now = os.clock()
	aplMouseLivre()
	if S.pvpLoop and not S.alvoPvp and now <= S.tJanelaHit then regPvpHit() end
	aplFoco(dt)
	pcall(syncHitMarc)
	restPulso()
	if S.grabAssist and now <= S.tJanelaGrab then
		ultimoUsoGrabProprio = now + 0.20
		aplGrabAssist(false, true)
	end
	if S.inv then updInv(0, now) end
	S.syncEsp(now)
	accFps += dt; cntFps += 1
	if accFps >= 0.35 then
		local fa = math.floor((cntFps / accFps) + 0.5)
		local pa = lerPing()
		if S.hudLosango and S.hudStats and UI.stats then
			if fa ~= uFps or pa ~= uPing then
				uFps, uPing = fa, pa
				UI.stats.Text = "FPS: " .. tostring(fa) .. " | " .. (pa and (tostring(pa) .. " MS") or "-- MS")
			end
		end
		accFps, cntFps = 0, 0
	end
end)

RunService.Stepped:Connect(function()
	if getgenv and getgenv().VoidPainelSession ~= MINHA_SESSAO then return end
	local now = os.clock()
	if S.grabAssist and now <= S.tJanelaGrab then
		ultimoUsoGrabProprio = now + 0.20
		aplGrabAssist(false, true)
	end
	if S.inv then local c, r, h = getCR(LocalPlayer); if c and r then travarInv(c, r, h) end end
end)

RunService.Heartbeat:Connect(function(dt)
	if getgenv and getgenv().VoidPainelSession ~= MINHA_SESSAO then return end
	local now = os.clock()
	aplMouseLivre()
	aplCostas(); aplNoSlow(); aplJump(); aplAntiRag(); aplAntiGrab(); aplSpeed(dt)
	local kaAtk = procKa(now, dt)
	procClk(now, kaAtk, dt)
	aplicarIsolamentoFoco()
	updInv(dt, now)
end)

task.spawn(function()
	while true do
		if getgenv and getgenv().VoidPainelSession ~= MINHA_SESSAO then break end
		pcall(syncHitMarc)
		task.wait(0.2)
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	if S.alvoKa == plr then S.alvoKa = nil end
	if S.alvoPvp == plr then S.alvoPvp = nil end
	if S.alvoHitProx == plr then S.alvoHitProx = nil end
	if S.alvoTrava == plr then limparAlvoTrava() end
	if S.alvoGrabTravado == plr then S.alvoGrabTravado = nil end
	limpMarc(plr)
	S.limpEspPlr(plr)
end)

LocalPlayer.Idled:Connect(function()
	if getgenv and getgenv().VoidPainelSession ~= MINHA_SESSAO then return end
	pcall(function()
		local cam = workspace.CurrentCamera
		if cam and cam.CameraType == Enum.CameraType.Custom then
			cam.CFrame = cam.CFrame * CFrame.Angles(0, math.rad(0.001), 0)
		end
	end)
end)

print("[The VOID Painel] Carregado completo e sem erros de sintaxe.")
