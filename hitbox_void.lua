local VoidCompat = {}

function VoidCompat.Service(name)
	local ok, svc = pcall(function()
		return game:GetService(name)
	end)
	if ok and svc then
		return svc
	end
	return game:FindFirstChild(name)
end

function VoidCompat.Call(fn, ...)
	if type(fn) ~= "function" then
		return false, nil
	end
	local args = { ... }
	local ok, result = pcall(function()
		return fn(table.unpack(args))
	end)
	if not ok then
		return false, result
	end
	return true, result
end

function VoidCompat.Spawn(fn, ...)
	if type(fn) ~= "function" then
		return
	end
	local args = { ... }
	task.spawn(function()
		pcall(function()
			fn(table.unpack(args))
		end)
	end)
end

function VoidCompat.GetLocalPlayer()
	local players = VoidCompat.Service("Players")
	if not players then
		return nil
	end
	local lp = players.LocalPlayer
	if not lp then
		local deadline = os.clock() + 10
		while not players.LocalPlayer and os.clock() < deadline do
			task.wait(0.1)
		end
		lp = players.LocalPlayer
	end
	return lp
end

function VoidCompat.HasFunc(name)
	local ok, val = pcall(function()
		return rawget(_G, name) or (_G and _G[name])
	end)
	return ok and type(val) == "function"
end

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
local TextChatService = game:GetService("TextChatService")
local StatsService = game:GetService("Stats")
local Lighting = game:GetService("Lighting")
local MarketplaceService = game:GetService("MarketplaceService")
local TeleportService = game:GetService("TeleportService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local CF_RETORNO_FIXO = CFrame.new(120.32, 4.25, -51.51) * CFrame.fromEulerAnglesYXZ(0, math.rad(147), 0)
local BANNER_LOGO_ID = "96317512973081"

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

local NOME_JOGO_CACHE = "Carregando..."
local ICONE_JOGO_CACHE = ""
local EH_HIGHSCHOOL_RP = (game.PlaceId == 112333343527957) or (game.GameId == 10394064134)
do
	local okInfo, info = pcall(function() return MarketplaceService:GetProductInfo(game.PlaceId) end)
	if okInfo and info then
		if info.Name and info.Name ~= "" then
			NOME_JOGO_CACHE = info.Name
			if not EH_HIGHSCHOOL_RP then
				local low = string.lower(info.Name)
				if string.find(low, "highschool experience", 1, true) or string.find(low, "high school experience", 1, true) then
					EH_HIGHSCHOOL_RP = true
				end
			end
		end
		if info.IconImageAssetId and tonumber(info.IconImageAssetId) and tonumber(info.IconImageAssetId) > 0 then
			ICONE_JOGO_CACHE = "rbxassetid://" .. tostring(info.IconImageAssetId)
		end
	end
	if NOME_JOGO_CACHE == "Carregando..." then
		NOME_JOGO_CACHE = "Place " .. tostring(game.PlaceId)
	end
end

local function obterFonte(nomeEnum, fallback)
	local ok, fonte = pcall(function()
		return Enum.Font[nomeEnum]
	end)
	if ok and fonte then
		return fonte
	end
	return fallback
end

local FONTE_SUAVE_GROSSA = obterFonte("BuilderSans", Enum.Font.GothamBold)
local FONTE_TITULO = obterFonte("GothamBold", Enum.Font.GothamBold)

local CFG = {
	KEY_ATALHO = Enum.KeyCode.E,
	KEY_KA = Enum.KeyCode.Q,
	KEY_PAINEL = Enum.KeyCode.J,
	KEY_ESPECIAL = Enum.KeyCode.V,
	KEY_VOID_GRAB = Enum.KeyCode.H,
	KEY_GRAB_NATIVO = Enum.KeyCode.G,
	KEY_CANCEL_PVP = Enum.KeyCode.R,
	JANELA_ESP = 1.2,
	DIST_MAX = EH_HIGHSCHOOL_RP and 20 or 22,
	DIST_GRAB_ASSIST = 85.0,
	GRAB_PUXAR_DIST = 28.0,
	GRAB_JANELA_ALIGN = 0.32,
	GRAB_ATRASO_DISPARO = 0.11,
	GRAB_RETRIES_C = 2,
	GRAB_RETRY_INTERVAL = 0.07,
	ExtendedRange = 5000,
	GrabsPerFrame = 10,
	ParallelThreads = 4,
	MARGEM_TROCA = 9999,
	FIRMEZA_GIRO = 1.0,
	LOCK_SMOOTH_MIN = 0,
	LOCK_SMOOTH_MAX = 100,
	LOCK_SMOOTH_DEF = 0,
	ORBITAR = false,
	DIST_COSTAS = 3.2,
	DIST_MAX_COSTAS = 45,
	DIST_KA = EH_HIGHSCHOOL_RP and 28 or 32,
	MARGEM_KA = 25,
	DELAY_KA_NORM = 0.009,
	RAJADA_KA_NORM = 2,
	DELAY_CLK_NORM = 0.0001,
	DELAY_KA_INV = 0.025,
	RAJADA_KA_INV = 2,
	DELAY_CLK_INV = 0.01,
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
	FLY_SPEED_MIN = 1,
	FLY_SPEED_MAX = 200,
	FLY_SPEED_DEF = 5,
	FLY_WALK_MAX_SPEED = 16,
	FLY_SUPERMAN_THRESHOLD = 45,
	JUMP_MIN = 1,
	JUMP_MAX = 1000,
	HIT_DEF = 14,
	HIT_MAX = 28,
	HIT_TRANS = 0.85,
	HIT_OFFSET_Y = -0.75,
	COR_HIT = Color3.fromRGB(255, 255, 255),
	COR_AMIGO = Color3.fromRGB(46, 213, 115),
	COR_INIMIGO = Color3.fromRGB(255, 59, 48),
	PE_CIRCULO_TAM = 7.6,
	PE_CIRCULO_ESP = 0.07,
	PE_OFFSET_Y = -2.85,

	PRETO = Color3.fromRGB(0, 0, 0),
	BRANCO = Color3.fromRGB(255, 255, 255),
	VERDE_ON = Color3.fromRGB(46, 213, 115),
	CINZA_CLARO = Color3.fromRGB(216, 216, 222),
	CINZA_MEDIO = Color3.fromRGB(168, 168, 176),
	CINZA_BOTAO = Color3.fromRGB(28, 28, 32),
	CINZA_CARD = Color3.fromRGB(14, 14, 17),
	CINZA_BORDA = Color3.fromRGB(82, 82, 90),

	PAINEL_W = 472,
	PAINEL_H = 720,
	PAINEL_W_DEF = 472,
	PAINEL_H_DEF = 720,
	PAINEL_W_MIN = 380,
	PAINEL_H_MIN = 440,
	PAINEL_W_MAX = 760,
	PAINEL_H_MAX = 900,
	POS_PAINEL = UDim2.new(1, -490, 1, -734),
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
	noClip = false,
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
	flyOn = false,
	flySpeed = CFG.FLY_SPEED_DEF,
	flyPos = nil,
	flyVelAtual = Vector3.zero,
	flyYaw = 0,
	flyPitch = 0,
	flyLean = 0,
	flySupermanBlend = 0,
	flyPhaseThrough = false,
	flyStateMode = "idle",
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
	cmdTarget = "",
	cmdAmount = "50",
	cmdPrefix = ":",
	cmdWhisperMsg = "",
	cmdWhisperTarget = "",
	cmdWhisperSpam = false,
	tEsp = 0,
	tEspSize = 0,
	espOn = false,
	espName = true,
	espHp = true,
	espBody = true,
}

local ST = {
	snapInv = { transp = {}, partTransp = {}, size = {}, cm = {}, acc = {}, dec = {}, mesh = {}, roupa = {} },
	origRoot = {},
	ultEstRoot = {},
	marcPlr = {},
	animConns = {},
	espObjs = {},
	zeroedOutrosRoot = {},
	noClipPartCache = {},
	hitboxCirclePart = nil,
	tEsp = 0,
	tToggleKa = 0,
	pulsoAte = 0,
	yawAntes = nil,
	yawPulso = nil,
	posMorte = nil,
	mortaVida = false,
	snapGraf = nil,
	ignHit = false,
	kaToken = 0,
	spamToken = 0,
	whisperSpamToken = 0,
	spamFrameConn = nil,
	reverseVoidAtivoFlag = false,
	ultimoUsoGrabProprio = 0,
	disparandoGrabSintetico = false,
	tpGrabToken = 0,
	bindEscutandoId = nil,
	sincronizarBindsUI = nil,
	atualizarHomeInfo = nil,
	ultimoFpsHome = 60,
	painelProntoParaExibir = false,
	sliderAtivoArrasto = nil,
	flyJointCache = { char = nil, joints = {} },
	flyAnimCache = { char = nil, animScript = nil, origWalk = nil, origRun = nil, origIdle = nil, origJump = nil, origFall = nil, tracks = {} },
	flyRayParams = RaycastParams.new(),
	-- Caches de desempenho para evitar alocações/varreduras repetidas por frame
	filtroCache = {
		amgRaw = nil, amgList = {},
		focusRaw = nil, focusList = {},
		backRaw = nil, backList = {},
	},
	tGrabCheck = 0,
	grabExternoCache = false,
	tNoSlowScan = 0,
	noSlowBodyCache = {},
	lastRenderStepFrame = -1,
	lastHeartbeatFrame = -1,
	lastHitMarcFrame = -1,
}
ST.flyRayParams.FilterType = Enum.RaycastFilterType.Exclude
ST.flyRayParams.IgnoreWater = true

local UI = {}
local FN = {}

local function sessaoAtiva()
	return not (getgenv and getgenv().VoidPainelSession ~= MINHA_SESSAO)
end

local function autoClickEstaAtivo()
	if getgenv and getgenv().UniversalTargetLockActive ~= nil then
		return not not getgenv().UniversalTargetLockActive
	end
	return not not S.ativo
end

local function nomeTeclaCurto(kc)
	if not kc or kc == Enum.KeyCode.Unknown then return "---" end
	local name = tostring(kc.Name or "")
	if name == "" then return "---" end
	local map = {
		LeftShift = "L-Shift", RightShift = "R-Shift", LeftControl = "L-Ctrl", RightControl = "R-Ctrl",
		LeftAlt = "L-Alt", RightAlt = "R-Alt", Return = "Enter", BackSlash = "\\", Slash = "/",
		Period = ".", Comma = ",", Semicolon = ";", Quote = "'", LeftBracket = "[",
		RightBracket = "]", Minus = "-", Equals = "=", Tilde = "~", Space = "Space",
	}
	return map[name] or name
end

local function estaDigitando()
	if ST.bindEscutandoId ~= nil then return true end
	local ok, tb = pcall(function() return UserInputService:GetFocusedTextBox() end)
	return ok and tb ~= nil
end

local function aplicarEstiloBotaoEstado(btn, ativo)
	if not btn then return end
	btn.BackgroundColor3 = ativo and CFG.BRANCO or CFG.CINZA_BOTAO
	btn.TextColor3 = ativo and CFG.PRETO or CFG.BRANCO
end

local function resolverAlvoComando(textoAlvo)
	local clean = tostring(textoAlvo or ""):match("^%s*(.-)%s*$")
	if clean == "" then return "me" end
	local low = string.lower(clean)
	if low == "me" or low == "eu" then return "me" end
	if low == "all" or low == "todos" or low == "others" or low == "random" then return clean end
	for _, plr in ipairs(Players:GetPlayers()) do
		local nu = string.lower(plr.Name or "")
		local nd = string.lower(plr.DisplayName or "")
		if nu == low or nd == low then return plr.Name end
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		local nu = string.lower(plr.Name or "")
		local nd = string.lower(plr.DisplayName or "")
		if (nu ~= "" and string.find(nu, low, 1, true)) or (nd ~= "" and string.find(nd, low, 1, true)) then
			return plr.Name
		end
	end
	return clean
end

local function enviarComandoSilencioso(comandoTexto)
	local texto = tostring(comandoTexto or ""):match("^%s*(.-)%s*$")
	if texto == "" then return false end
	if TextChatService and TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
		local ok = pcall(function()
			local channels = TextChatService:FindFirstChild("TextChannels")
			local canal = channels and (channels:FindFirstChild("RBXGeneral") or channels:FindFirstChildOfClass("TextChannel"))
			if not canal then error("Canal indisponível") end
			canal:SendAsync(texto)
		end)
		if ok then return true end
	end
	return pcall(function()
		local chatEvents = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
		local sayReq = chatEvents and chatEvents:FindFirstChild("SayMessageRequest")
		if not (sayReq and sayReq:IsA("RemoteEvent")) then error("Chat legado indisponível") end
		sayReq:FireServer(texto, "All")
	end)
end

local function buscarCanalWhisperPronto(channels, meuIdStr, alvoIdStr)
	if not channels then return nil, false end
	for _, canal in ipairs(channels:GetChildren()) do
		if canal:IsA("TextChannel") and string.sub(canal.Name, 1, 11) == "RBXWhisper:" then
			if string.find(canal.Name, meuIdStr, 1, true) and string.find(canal.Name, alvoIdStr, 1, true) then
				local podeEnviar = false
				for _, src in ipairs(canal:GetChildren()) do
					if src:IsA("TextSource") and src.UserId == LocalPlayer.UserId then
						podeEnviar = (src.CanSend == true)
						break
					end
				end
				return canal, podeEnviar
			end
		end
	end
	return nil, false
end

local function enviarWhisperPrivado(alvoNome, mensagem)
	local msgLimpa = tostring(mensagem or ""):match("^%s*(.-)%s*$")
	local nomeLimpo = tostring(alvoNome or ""):match("^%s*(.-)%s*$")
	if nomeLimpo == "" then return false, "Informe o nome do destinatário." end
	if msgLimpa == "" then return false, "Digite a mensagem privada para enviar." end

	local low = string.lower(nomeLimpo:gsub("^@", ""))
	local alvoEncontrado = nil
	for _, plr in ipairs(Players:GetPlayers()) do
		if string.lower(plr.Name or "") == low or string.lower(plr.DisplayName or "") == low then
			alvoEncontrado = plr
			break
		end
	end
	if not alvoEncontrado then
		for _, plr in ipairs(Players:GetPlayers()) do
			local nome = string.lower(plr.Name or "")
			local display = string.lower(plr.DisplayName or "")
			if (nome ~= "" and string.find(nome, low, 1, true)) or (display ~= "" and string.find(display, low, 1, true)) then
				alvoEncontrado = plr
				break
			end
		end
	end
	if not alvoEncontrado then return false, "Jogador não encontrado nesta sessão." end
	if alvoEncontrado == LocalPlayer then return false, "Escolha outro jogador." end

	if TextChatService and TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
		local channels = TextChatService:FindFirstChild("TextChannels")
		local geral = channels and (channels:FindFirstChild("RBXGeneral") or channels:FindFirstChildOfClass("TextChannel"))
		if not geral then return false, "Canal geral não encontrado." end

		local meuIdStr = tostring(LocalPlayer.UserId)
		local alvoIdStr = tostring(alvoEncontrado.UserId)

		local canalExistente, podeEnviarJa = buscarCanalWhisperPronto(channels, meuIdStr, alvoIdStr)
		if canalExistente and podeEnviarJa then
			local okDireto, erroDireto = pcall(function() canalExistente:SendAsync(msgLimpa) end)
			if okDireto then
				return true, alvoEncontrado.Name
			end
			return false, tostring(erroDireto)
		end

		local okComando, erroComando = pcall(function()
			geral:SendAsync("/w @" .. alvoEncontrado.Name)
		end)
		if not okComando then return false, tostring(erroComando) end

		local canalPrivado = nil
		local prontoParaEnviar = false
		for _ = 1, 35 do
			canalPrivado, prontoParaEnviar = buscarCanalWhisperPronto(channels, meuIdStr, alvoIdStr)
			if canalPrivado and prontoParaEnviar then
				break
			end
			task.wait(0.1)
		end

		if not canalPrivado then
			return false, "Roblox bloqueou ou não abriu chat privado com " .. alvoEncontrado.Name .. "."
		end
		if not prontoParaEnviar then
			return false, "Sem permissão de envio no chat privado com " .. alvoEncontrado.Name .. "."
		end

		task.wait(0.12)
		local okEnvio, erroEnvio = pcall(function() canalPrivado:SendAsync(msgLimpa) end)
		if not okEnvio then return false, tostring(erroEnvio) end
		return true, alvoEncontrado.Name
	end

	if not enviarComandoSilencioso("/w " .. alvoEncontrado.Name .. " " .. msgLimpa) then
		return false, "Falha no chat legado."
	end
	return true, alvoEncontrado.Name
end

local parentGui = (function()
	local ok, res = pcall(function()
		local t = Instance.new("ScreenGui")
		t.Name = "LockGuiTest"
		t.Parent = CoreGui
		t:Destroy()
		return CoreGui
	end)
	return (ok and res) or LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5)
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
		aplicarEstiloBotaoEstado(UI.btnInv, on)
	end
end

local function updNoClipUI(on)
	if UI.btnNoClip then
		UI.btnNoClip.Text = on and "No Clip: ON" or "No Clip: OFF"
		aplicarEstiloBotaoEstado(UI.btnNoClip, on)
	end
end

local function restaurarNoClipPersonagem(ch)
	for part, origCanCollide in pairs(ST.noClipPartCache) do
		if not ch or part:IsDescendantOf(ch) then
			if part and part.Parent then part.CanCollide = origCanCollide end
			ST.noClipPartCache[part] = nil
		end
	end
end

local function aplNoClip()
	local ch = LocalPlayer.Character
	if not ch then return end
	local desativarColisao = (S.noClip and not S.inv) or (S.flyOn and not S.inv and S.flyPhaseThrough)
	if not desativarColisao then
		if next(ST.noClipPartCache) ~= nil then restaurarNoClipPersonagem(ch) end
		return
	end
	for _, d in ipairs(ch:GetDescendants()) do
		if d:IsA("BasePart") then
			if ST.noClipPartCache[d] == nil then ST.noClipPartCache[d] = d.CanCollide end
			if d.CanCollide then d.CanCollide = false end
		end
	end
end

local function setNoClip(on)
	S.noClip = not not on
	updNoClipUI(S.noClip)
	if S.noClip then aplNoClip() else restaurarNoClipPersonagem(LocalPlayer.Character) end
	if ST.atualizarHomeInfo then pcall(ST.atualizarHomeInfo) end
end

local function updKaUI(on)
	if UI.btnKa then
		UI.btnKa.Text = on and ("Kill Aura (" .. nomeTeclaCurto(CFG.KEY_KA) .. "): ON") or ("Kill Aura (" .. nomeTeclaCurto(CFG.KEY_KA) .. "): OFF")
		aplicarEstiloBotaoEstado(UI.btnKa, on)
	end
	if UI.kaDot then UI.kaDot.BackgroundColor3 = on and CFG.VERDE_ON or CFG.BRANCO end
	if UI.kaLbl then
		UI.kaLbl.Text = on and "KILL AURA: ON" or "KILL AURA: OFF"
		UI.kaLbl.TextColor3 = on and CFG.VERDE_ON or CFG.BRANCO
	end
	if UI.kaStr then UI.kaStr.Color = on and CFG.VERDE_ON or CFG.BRANCO end
end

local function limparAlvoTrava()
	S.alvoTrava, S.alvoKa, S.alvo = nil, nil, nil
end

local function setKa(on)
	local now = os.clock()
	if (now - ST.tToggleKa) < 0.05 and on ~= S.ka then return end
	ST.tToggleKa = now
	ST.kaToken += 1
	S.ka = not not on
	S.tKa = 0
	if not S.ka then
		S.alvoKa, ST.pulsoAte, ST.yawAntes, ST.yawPulso = nil, 0, nil, nil
		if not S.ativo and not S.pvpLoop then S.alvoTrava = nil end
	end
	updKaUI(S.ka)
	if FN.syncHitMarc then FN.syncHitMarc() end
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
		if hum.Sit then hum.Sit = false end
		if hum.PlatformStand then hum.PlatformStand = false end
		if not S.inv and not S.flyOn then
			local st = hum:GetState()
			if st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Physics then
				hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
		end
	end
	if char then
		for _, item in ipairs(char:GetChildren()) do
			if item:IsA("Tool") and not item.Enabled then item.Enabled = true end
		end
	end
end

local function updFightUI()
	if UI.btnFight then
		UI.btnFight.Text = S.fighting and "Combate: ON" or "Combate: OFF"
		aplicarEstiloBotaoEstado(UI.btnFight, S.fighting)
	end
end

local function updMouseLivreUI()
	if UI.btnMouseLivre then
		UI.btnMouseLivre.Text = S.mouseLivre and "Mouse Livre: ON" or "Mouse Livre: OFF"
		aplicarEstiloBotaoEstado(UI.btnMouseLivre, S.mouseLivre)
	end
end

local function aplMouseLivre()
	if not S.mouseLivre then return end
	local rmb = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
	local modo = rmb and Enum.MouseBehavior.LockCurrentPosition or Enum.MouseBehavior.Default
	if UserInputService.MouseBehavior ~= modo then UserInputService.MouseBehavior = modo end
	if not UserInputService.MouseIconEnabled then UserInputService.MouseIconEnabled = true end
end

local function setMouseLivre(on)
	S.mouseLivre = not not on
	updMouseLivreUI()
	if S.mouseLivre then aplMouseLivre() end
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
				d.Value = string.find(ln, "safe", 1, true) and (not S.fighting) or S.fighting
			elseif d:IsA("StringValue") and nomeFight(d.Name) then
				d.Value = S.fighting and "Fighting" or ""
			elseif (d:IsA("NumberValue") or d:IsA("IntValue")) and nomeFight(d.Name) and not string.find(ln, "safe", 1, true) then
				d.Value = S.fighting and 1 or 0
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
		hum.WalkSpeed = math.max(hum.WalkSpeed, CFG.WS_BASE)
		hum.PlatformStand = false
		hum.Sit = false
		hum:ChangeState(Enum.HumanoidStateType.Running)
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
		if not ST.snapGraf then ST.snapGraf = { GlobalShadows = Lighting.GlobalShadows } end
		pcall(function()
			Lighting.GlobalShadows = false
			Lighting.EnvironmentSpecularScale = 0
			Lighting.EnvironmentDiffuseScale = 0
			for _, o in ipairs(Lighting:GetChildren()) do
				if o:IsA("PostEffect") or o:IsA("Atmosphere") or o:IsA("Clouds") then o.Enabled = false end
			end
		end)
		pcall(function() if settings and settings().Rendering then settings().Rendering.QualityLevel = Enum.QualityLevel.Level21 end end)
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
	elseif ST.snapGraf then
		pcall(function()
			Lighting.GlobalShadows = ST.snapGraf.GlobalShadows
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
		return (p and typeof(p.GetValue) == "function") and p:GetValue() or nil
	end)
	return (ok and typeof(v) == "number" and v >= 0) and math.floor(v + 0.5) or nil
end

local function criarHud()
	if not parentGui then return end
	local ant = parentGui:FindFirstChild("UniversalLockDiamondHUD")
	if ant then ant:Destroy() end
	local gui = Instance.new("ScreenGui")
	gui.Name = "UniversalLockDiamondHUD"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.Enabled = ST.painelProntoParaExibir and S.hudLosango or false
	gui.Parent = parentGui

	local function criarPill(nome, y, textoInicial)
		local pill = Instance.new("Frame")
		pill.Name = nome
		pill.Size = UDim2.new(0, 168, 0, 30)
		pill.Position = UDim2.new(0, 14, 0, y)
		pill.BackgroundColor3 = CFG.PRETO
		pill.BorderSizePixel = 0
		pill.Parent = gui
		Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)
		local st = Instance.new("UIStroke")
		st.Color = CFG.BRANCO
		st.Thickness = 1.3
		st.Parent = pill

		local dot = Instance.new("Frame")
		dot.Size = UDim2.new(0, 10, 0, 10)
		dot.Position = UDim2.new(0, 14, 0.5, 0)
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		dot.BackgroundColor3 = CFG.BRANCO
		dot.BorderSizePixel = 0
		dot.Parent = pill
		Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -28, 1, 0)
		lbl.Position = UDim2.new(0, 26, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = textoInicial
		lbl.TextColor3 = CFG.BRANCO
		lbl.Font = FONTE_TITULO
		lbl.TextSize = 12
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = pill
		return pill, dot, st, lbl
	end

	local _, kaDot, kaStr, kaLbl = criarPill("KillAuraHudPill", 66, "KILL AURA: OFF")
	local autoPill, autoDot, autoStr, lblSt = criarPill("AutoClickHudPill", 102, "AUTOCLICK: OFF")

	local statsPill = Instance.new("Frame")
	statsPill.Name = "FpsHudPill"
	statsPill.Size = UDim2.new(0, 168, 0, 28)
	statsPill.Position = UDim2.new(0, 14, 0, 138)
	statsPill.BackgroundColor3 = CFG.PRETO
	statsPill.BorderSizePixel = 0
	statsPill.Visible = S.hudStats
	statsPill.Parent = gui
	Instance.new("UICorner", statsPill).CornerRadius = UDim.new(1, 0)
	local statsStr = Instance.new("UIStroke")
	statsStr.Color = CFG.BRANCO
	statsStr.Thickness = 1.2
	statsStr.Parent = statsPill

	local stats = Instance.new("TextLabel")
	stats.Size = UDim2.new(1, -20, 1, 0)
	stats.Position = UDim2.new(0, 10, 0, 0)
	stats.BackgroundTransparency = 1
	stats.Text = "FPS: -- | -- MS"
	stats.TextColor3 = CFG.BRANCO
	stats.Font = FONTE_TITULO
	stats.TextSize = 12
	stats.TextXAlignment = Enum.TextXAlignment.Left
	stats.Parent = statsPill

	UI.hudGui = gui
	UI.autoPill, UI.autoDot, UI.autoStr, UI.lblSt = autoPill, autoDot, autoStr, lblSt
	UI.statsPill, UI.stats = statsPill, stats
	UI.kaDot, UI.kaLbl, UI.kaStr = kaDot, kaLbl, kaStr
	updKaUI(S.ka)
end
criarHud()

local function updLockUI(on)
	if UI.autoDot then UI.autoDot.BackgroundColor3 = on and CFG.VERDE_ON or CFG.BRANCO end
	if UI.autoStr then UI.autoStr.Color = on and CFG.VERDE_ON or CFG.BRANCO end
	if UI.lblSt then
		UI.lblSt.Text = on and "AUTOCLICK: ON" or "AUTOCLICK: OFF"
		UI.lblSt.TextColor3 = on and CFG.VERDE_ON or CFG.BRANCO
	end
	if UI.btnAuto then
		UI.btnAuto.Text = on and ("AutoClick VOID (" .. nomeTeclaCurto(CFG.KEY_ATALHO) .. "): ON") or ("AutoClick VOID (" .. nomeTeclaCurto(CFG.KEY_ATALHO) .. "): OFF")
		aplicarEstiloBotaoEstado(UI.btnAuto, on)
	end
end

local function updGrabAssistUI()
	if UI.btnGrabAssist then
		local tGrab = nomeTeclaCurto(CFG.KEY_ESPECIAL)
		UI.btnGrabAssist.Text = S.grabAssist and ("TP + Grab (" .. tGrab .. "): ON") or ("TP + Grab (" .. tGrab .. "): OFF")
		aplicarEstiloBotaoEstado(UI.btnGrabAssist, S.grabAssist)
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
	if FN.syncHitMarc then FN.syncHitMarc() end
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
	local pr = tr.Priority
	if pr and (pr == Enum.AnimationPriority.Core or pr == Enum.AnimationPriority.Idle or pr == Enum.AnimationPriority.Movement) then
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
	local pr = tr.Priority
	local ehAct = pr and (pr == Enum.AnimationPriority.Action or pr == Enum.AnimationPriority.Action2 or pr == Enum.AnimationPriority.Action3 or pr == Enum.AnimationPriority.Action4)
	if temPal(nt, PAL_ACAO) or temPal(na, PAL_ACAO) or ehAct or ((os.clock() - ST.tEsp) <= CFG.JANELA_ESP) then
		tr:Stop(0)
		tr:AdjustWeight(0, 0)
	end
end

local function limpAnim()
	for _, c in ipairs(ST.animConns) do c:Disconnect() end
	table.clear(ST.animConns)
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
	if anim and anim:IsA("LocalScript") and anim.Disabled then anim.Disabled = false end
	limpAnim()
	local h = ch:FindFirstChildOfClass("Humanoid")
	if S.noAnim then checHumAnim(h) end
	if h then
		local an = h:FindFirstChildOfClass("Animator")
		if an then table.insert(ST.animConns, an.AnimationPlayed:Connect(cortarTrack)) end
		table.insert(ST.animConns, h.AnimationPlayed:Connect(cortarTrack))
	end
end

local function setNoAnim(on)
	S.noAnim = not not on
	if UI.btnNoAnim then
		UI.btnNoAnim.Text = S.noAnim and "No Animation: ON" or "No Animation: OFF"
		aplicarEstiloBotaoEstado(UI.btnNoAnim, S.noAnim)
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
	if S.ancCam then S.ancCam:Destroy(); S.ancCam = nil end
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
	for _, tb in pairs(ST.snapInv) do table.clear(tb) end
end

local function aplFioInv(ch, on, tam)
	if not ch then return end
	local itens = getPartsCache(ch)
	if on then
		for _, d in ipairs(itens) do
			if d.Parent then
				if d:IsA("Accessory") then
					if ST.snapInv.acc[d] == nil then ST.snapInv.acc[d] = d.Parent end
					if d.Parent ~= nil then d.Parent = nil end
				elseif d:IsA("BasePart") then
					if tam then
						if ST.snapInv.size[d] == nil then ST.snapInv.size[d] = d.Size end
						local sz = (d.Name == "HumanoidRootPart") and Vector3.new(0.002, 0.001, 0.002) or Vector3.new(0.001, 0.001, 0.001)
						if d.Size ~= sz then d.Size = sz end
					end
					if ST.snapInv.transp[d] == nil then ST.snapInv.transp[d] = d.LocalTransparencyModifier end
					if ST.snapInv.partTransp[d] == nil then ST.snapInv.partTransp[d] = d.Transparency end
					if ST.snapInv.cm[d] == nil then ST.snapInv.cm[d] = { Color = d.Color, Material = d.Material } end
					if d.LocalTransparencyModifier ~= 1 or d.Transparency ~= 1 or d.CastShadow or d.CanCollide then
						d.Color = CFG.COR_PISO
						d.Material = Enum.Material.SmoothPlastic
						d.LocalTransparencyModifier = 1
						d.Transparency = 1
						d.CastShadow = false
						d.CanCollide = false
					end
				elseif d:IsA("SpecialMesh") then
					if ST.snapInv.mesh[d] == nil then ST.snapInv.mesh[d] = d.Scale end
					if d.Scale ~= Vector3.zero then d.Scale = Vector3.zero end
				elseif d:IsA("Decal") or d:IsA("Texture") then
					if ST.snapInv.dec[d] == nil then ST.snapInv.dec[d] = d.Transparency end
					if d.Transparency ~= 1 then d.Transparency = 1 end
				elseif d:IsA("Shirt") or d:IsA("Pants") or d:IsA("ShirtGraphic") or d:IsA("CharacterMesh") then
					if ST.snapInv.roupa[d] == nil then ST.snapInv.roupa[d] = d.Parent end
					if d.Parent ~= nil then d.Parent = nil end
				end
			end
		end
	else
		for a, pr in pairs(ST.snapInv.acc) do if a and pr and pr.Parent then a.Parent = pr end end
		for p, v in pairs(ST.snapInv.transp) do if p and p.Parent then p.LocalTransparencyModifier = v end end
		for p, v in pairs(ST.snapInv.partTransp) do if p and p.Parent then p.Transparency = v end end
		for p, cm in pairs(ST.snapInv.cm) do if p and p.Parent and cm then p.Color = cm.Color; p.Material = cm.Material end end
		for p, v in pairs(ST.snapInv.size) do if p and p.Parent then p.Size = v end end
		for m, v in pairs(ST.snapInv.mesh) do if m and m.Parent then m.Scale = v end end
		for dc, v in pairs(ST.snapInv.dec) do if dc and dc.Parent then dc.Transparency = v end end
		for r, pr in pairs(ST.snapInv.roupa) do if r and pr and pr.Parent then r.Parent = pr end end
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
			if hum then hum.Sit = false; hum.PlatformStand = false; hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
			root.CanCollide = true
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			root.CFrame = cf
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
					obj.Value = CFG.ExtendedRange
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
	if ST.mortaVida then return end
	local tc = ch or LocalPlayer.Character
	local r = tc and (tc:FindFirstChild("HumanoidRootPart") or tc.PrimaryPart)
	if r then
		local b = (S.inv and S.posInv) or r.Position
		ST.posMorte = CFrame.new(b.X, b.Y + 3, b.Z)
		ST.mortaVida = true
	end
end

local function monMorte(ch)
	ST.mortaVida = false
	if not ch then return end
	local h = ch:FindFirstChildOfClass("Humanoid") or ch:WaitForChild("Humanoid", 5)
	if h then
		h.Died:Connect(function() regMorte(ch) end)
		h:GetPropertyChangedSignal("Health"):Connect(function() if h.Health <= 0 then regMorte(ch) end end)
	end
end

local function recQueda(nc)
	S.alvo, S.alvoPvp, S.alvoKa, S.alvoTrava, S.alvoGrabTravado, S.alvoHitProx, S.posInv, S.cacheChar = nil, nil, nil, nil, nil, nil, nil, nil
	S.flyPos = nil
	S.flyVelAtual = Vector3.zero
	S.flyLean = 0
	S.flySupermanBlend = 0
	S.flyPhaseThrough = false
	S.flyStateMode = "idle"
	ST.flyJointCache.char = nil
	table.clear(ST.flyJointCache.joints)
	ST.flyAnimCache.char = nil
	ST.flyAnimCache.animScript = nil
	table.clear(ST.flyAnimCache.tracks)
	table.clear(ST.noSlowBodyCache)
	S.tJanelaGrab = 0
	table.clear(ST.noClipPartCache)
	destAnc()
	limpSnapInv()
	syncCamInv(nc and nc:FindFirstChildOfClass("Humanoid"), nil)
	S.tJanelaHit, ST.pulsoAte, ST.yawAntes, ST.yawPulso, S.wsOrig, S.jpOrig = 0, 0, nil, nil, nil, nil
	updLockUI(S.ativo)
	updKaUI(S.ka)
	updGrabAssistUI()
	updInvUI(S.inv)
	updNoClipUI(S.noClip)
	updFightUI()
	updMouseLivreUI()
	task.spawn(function()
		local h = nc:FindFirstChildOfClass("Humanoid") or nc:WaitForChild("Humanoid", 5)
		if h then
			if h:GetState() == Enum.HumanoidStateType.Dead or h:GetState() == Enum.HumanoidStateType.Ragdoll then
				h:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
		end
		local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
		if bp and h then
			task.wait(0.25)
			if not nc:FindFirstChildOfClass("Tool") then
				for _, it in ipairs(bp:GetChildren()) do
					if it:IsA("Tool") then h:EquipTool(it); break end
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
	local dest = ST.posMorte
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
					if h and h.Sit then h.Sit = false end
					r.AssemblyLinearVelocity = Vector3.zero
					r.AssemblyAngularVelocity = Vector3.zero
					r.CFrame = dest
					task.wait(0.03)
				end
			end
		end)
	end
	task.wait(0.2)
	syncNoAnim()
	if S.noClip then aplNoClip() end
end)

task.spawn(function()
	while sessaoAtiva() do
		if S.noAnim and LocalPlayer.Character then
			local ch = LocalPlayer.Character
			local a = ch:FindFirstChild("Animate")
			if a and a:IsA("LocalScript") and a.Disabled then a.Disabled = false end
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

local function aplNoSlow(dt)
	if not S.noSlow or S.inv then return end
	local ch, r, h = getCR(LocalPlayer)
	if not h then return end
	local wsAlvo = (S.speedOn and (CFG.MODOS_SPEED[S.speedIdx] == "WalkSpeed" or CFG.MODOS_SPEED[S.speedIdx] == "Hybrid (CF+WS)"))
		and math.max(CFG.WS_BASE, S.speedVal)
		or CFG.WS_BASE
	if h.WalkSpeed < wsAlvo then h.WalkSpeed = wsAlvo end
	if h.Sit then h.Sit = false end
	if h.PlatformStand then h.PlatformStand = false end
	local st = h:GetState()
	if st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Physics then
		h:ChangeState(Enum.HumanoidStateType.GettingUp)
	end

	local now = os.clock()
	if ch and (now - ST.tNoSlowScan) >= 0.35 then
		ST.tNoSlowScan = now
		table.clear(ST.noSlowBodyCache)
		for _, d in ipairs(ch:GetDescendants()) do
			if d:IsA("BodyVelocity") or d:IsA("BodyPosition") or d:IsA("LinearVelocity") or d:IsA("VectorForce") then
				local n = string.lower(d.Name or "")
				if string.find(n, "slow", 1, true) or string.find(n, "stun", 1, true) or string.find(n, "hit", 1, true) or string.find(n, "knock", 1, true) then
					table.insert(ST.noSlowBodyCache, d)
				end
			end
		end
	end
	for i = #ST.noSlowBodyCache, 1, -1 do
		local d = ST.noSlowBodyCache[i]
		if d and d.Parent then d:Destroy() else table.remove(ST.noSlowBodyCache, i) end
	end

	if r and not S.flyOn and not estaDigitando() then
		local md = h.MoveDirection or Vector3.zero
		local pl = Vector3.new(md.X, 0, md.Z)
		if pl.Magnitude > 0.05 and h.WalkSpeed < wsAlvo then
			r.CFrame = r.CFrame + (pl.Unit * (wsAlvo * math.clamp(dt or 0.016, 0.001, 0.05)))
		end
	end
end

local function aplJump()
	if S.inv then return end
	local _, _, h = getCR(LocalPlayer)
	if not h then return end
	if S.jumpOn then
		if S.jpOrig == nil then S.jpOrig = (h.JumpPower and h.JumpPower > 0) and h.JumpPower or CFG.JP_BASE end
		if not h.UseJumpPower then h.UseJumpPower = true end
		local alvo = math.clamp(S.jpOrig * (1 + ((S.jumpVal - 1) * CFG.JP_FATOR)), S.jpOrig, S.jpOrig * 12)
		if math.abs(h.JumpPower - alvo) > 0.05 then h.JumpPower = alvo end
	elseif S.jpOrig ~= nil then
		h.JumpPower = S.jpOrig
		S.jpOrig = nil
	end
end

local function aplAntiRag()
	if not S.antiRag or S.inv then return end
	local _, r, h = getCR(LocalPlayer)
	if not h then return end
	if h.PlatformStand then h.PlatformStand = false end
	local st = h:GetState()
	if st == Enum.HumanoidStateType.Physics or st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Ragdoll then
		h:ChangeState(Enum.HumanoidStateType.GettingUp)
	end
	if r and r.RotVelocity ~= Vector3.zero then r.RotVelocity = Vector3.zero end
end

local function aplAntiGrab()
	if not S.antiGrab or S.inv or ST.reverseVoidAtivoFlag then return end
	if (os.clock() - ST.ultimoUsoGrabProprio) < 0.85 then return end
	local _, r, h = getCR(LocalPlayer)
	if not h then return end
	if h.PlatformStand then h.PlatformStand = false end
	local st = h:GetState()
	if st == Enum.HumanoidStateType.Physics or st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Ragdoll then
		h:ChangeState(Enum.HumanoidStateType.GettingUp)
	end
	if r then
		if r.RotVelocity ~= Vector3.zero then r.RotVelocity = Vector3.zero end
		if r.AssemblyLinearVelocity.Magnitude > 140 then r.AssemblyLinearVelocity = Vector3.zero end
	end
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
		if h then h.WalkSpeed = S.wsOrig end
		S.wsOrig = nil
	end
end

local function passoCf(r, h, dt)
	if estaDigitando() or (h and h.Sit) then return end
	local d = getDirCf(h)
	if d.Magnitude <= 0.01 then return end
	r.AssemblyAngularVelocity = Vector3.zero
	r.CFrame = r.CFrame + (d * (S.speedVal * math.clamp(dt, 0.001, 0.05)))
end

local function aplSpeed(dt)
	if S.inv or S.flyOn or not S.speedOn or estaDigitando() then
		if not S.flyOn then restWs() end
		return
	end
	local _, r, h = getCR(LocalPlayer)
	if not r or not h then return end
	local m = CFG.MODOS_SPEED[S.speedIdx] or "CFrame"
	if m == "CFrame" then
		restWs(); passoCf(r, h, dt)
	elseif m == "WalkSpeed" then
		if S.wsOrig == nil then S.wsOrig = (h.WalkSpeed and h.WalkSpeed > 0) and h.WalkSpeed or CFG.WS_BASE end
		local a = math.clamp(S.speedVal, 1, 500)
		if math.abs(h.WalkSpeed - a) > 0.05 then h.WalkSpeed = a end
	elseif m == "AssemblyVel" then
		restWs()
		if not (h and h.Sit) then
			local d = getDirCf(h)
			if d.Magnitude > 0.01 then
				local vh = d * math.clamp(S.speedVal, 1, 500)
				r.AssemblyLinearVelocity = Vector3.new(vh.X, r.AssemblyLinearVelocity.Y, vh.Z)
			end
		end
	elseif m == "Hybrid (CF+WS)" then
		if S.wsOrig == nil then S.wsOrig = (h.WalkSpeed and h.WalkSpeed > 0) and h.WalkSpeed or CFG.WS_BASE end
		local a = math.clamp(S.speedVal, 1, 300)
		if math.abs(h.WalkSpeed - a) > 0.05 then h.WalkSpeed = a end
		passoCf(r, h, dt)
	end
end

local function updFlyUI()
	if UI.btnFly then
		UI.btnFly.Text = S.flyOn and "Fly (Voar): ON" or "Fly (Voar): OFF"
		aplicarEstiloBotaoEstado(UI.btnFly, S.flyOn)
	end
end

local function getPrimeiroAnimationId(folder)
	if not folder then return nil end
	for _, child in ipairs(folder:GetChildren()) do
		if child:IsA("Animation") and child.AnimationId and child.AnimationId ~= "" then
			return child.AnimationId
		end
	end
	return nil
end

local function garantirPacoteAnimFly(ch, hum)
	if not ch or not hum then return nil end
	local animScript = ch:FindFirstChild("Animate")
	if not animScript then return nil end

	if ST.flyAnimCache.char ~= ch or ST.flyAnimCache.animScript ~= animScript then
		ST.flyAnimCache.char = ch
		ST.flyAnimCache.animScript = animScript
		table.clear(ST.flyAnimCache.tracks)
		ST.flyAnimCache.origIdle = getPrimeiroAnimationId(animScript:FindFirstChild("idle"))
		ST.flyAnimCache.origWalk = getPrimeiroAnimationId(animScript:FindFirstChild("walk"))
		ST.flyAnimCache.origRun = getPrimeiroAnimationId(animScript:FindFirstChild("run"))
		ST.flyAnimCache.origJump = getPrimeiroAnimationId(animScript:FindFirstChild("jump"))
		ST.flyAnimCache.origFall = getPrimeiroAnimationId(animScript:FindFirstChild("fall"))
	end

	local function getTrackParaId(animId, nomeTrack, prioridade)
		if not animId or animId == "" then return nil end
		local cacheItem = ST.flyAnimCache.tracks[animId]
		if cacheItem and cacheItem.track then return cacheItem.track end
		local animator = hum:FindFirstChildOfClass("Animator")
		if not animator then
			animator = Instance.new("Animator")
			animator.Parent = hum
		end
		local instAnim = Instance.new("Animation")
		instAnim.Name = nomeTrack
		instAnim.AnimationId = animId
		local ok, tr = pcall(function() return animator:LoadAnimation(instAnim) end)
		instAnim:Destroy()
		if ok and tr then
			tr.Priority = prioridade or Enum.AnimationPriority.Movement
			tr.Looped = true
			ST.flyAnimCache.tracks[animId] = { track = tr, loaded = true }
			return tr
		end
		return nil
	end

	local trIdle = getTrackParaId(ST.flyAnimCache.origIdle, "VoidFlyIdle", Enum.AnimationPriority.Idle)
	local trWalk = getTrackParaId(ST.flyAnimCache.origWalk, "VoidFlyWalk", Enum.AnimationPriority.Movement)
	local trRun = getTrackParaId(ST.flyAnimCache.origRun, "VoidFlyRun", Enum.AnimationPriority.Movement)
	local trJump = getTrackParaId(ST.flyAnimCache.origJump or ST.flyAnimCache.origIdle, "VoidFlyJump", Enum.AnimationPriority.Movement)

	return { idle = trIdle, walk = trWalk or trRun or trIdle, run = trRun or trWalk or trIdle, jump = trJump or trIdle }
end

local function pararTracksPacoteFly(hum)
	for _, item in pairs(ST.flyAnimCache.tracks) do
		if item and item.track and item.track.IsPlaying then
			item.track:Stop(0.12)
		end
	end
	if hum then
		local animator = hum:FindFirstChildOfClass("Animator")
		if animator then
			for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
				local n = string.lower(tr.Name or "")
				if string.find(n, "fall", 1, true) or string.find(n, "swim", 1, true) then
					tr:Stop(0.08)
				end
			end
		end
	end
end

local function aplicarAnimacaoPacoteFly(ch, hum, modoEstado, velocidadeAnim)
	if not ch or not hum then return end
	local animator = hum:FindFirstChildOfClass("Animator")
	if animator then
		for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
			local n = string.lower(tr.Name or "")
			if string.find(n, "fall", 1, true) or string.find(n, "swim", 1, true) then
				tr:Stop(0.05)
			end
		end
	end

	local bundle = garantirPacoteAnimFly(ch, hum)
	if not bundle then return end

	local alvoTrack = bundle.idle
	local speedScale = 1
	if modoEstado == "walk" then
		alvoTrack = bundle.walk
		speedScale = math.clamp((velocidadeAnim or 8) / 10, 0.55, 1.15)
	elseif modoEstado == "run" then
		alvoTrack = bundle.run
		speedScale = math.clamp((velocidadeAnim or 24) / 16, 1.05, 1.85)
	elseif modoEstado == "jump" then
		alvoTrack = bundle.jump
	end

	for _, item in pairs(ST.flyAnimCache.tracks) do
		local tr = item and item.track
		if tr and tr ~= alvoTrack and tr.IsPlaying then
			tr:Stop(0.12)
		end
	end

	if alvoTrack then
		if not alvoTrack.IsPlaying then
			alvoTrack:Play(0.12, 1, speedScale)
		else
			alvoTrack:AdjustWeight(1, 0.10)
			alvoTrack:AdjustSpeed(speedScale)
		end
	end
end

local function coletarJuntasFly(ch)
	if not ch then return {} end
	if ST.flyJointCache.char == ch and #ST.flyJointCache.joints > 0 then return ST.flyJointCache.joints end
	ST.flyJointCache.char = ch
	table.clear(ST.flyJointCache.joints)
	for _, d in ipairs(ch:GetDescendants()) do
		if d:IsA("Motor6D") then
			local n = string.lower(d.Name or "")
			if string.find(n, "shoulder", 1, true) or string.find(n, "elbow", 1, true) or string.find(n, "wrist", 1, true)
				or string.find(n, "hip", 1, true) or string.find(n, "knee", 1, true) or string.find(n, "ankle", 1, true)
				or string.find(n, "waist", 1, true) or string.find(n, "neck", 1, true) or string.find(n, "root", 1, true)
				or n == "right arm" or n == "left arm" or n == "right leg" or n == "left leg" or n == "torso" then
				table.insert(ST.flyJointCache.joints, { joint = d, c0 = d.C0, nameLower = n })
			end
		end
	end
	return ST.flyJointCache.joints
end

local function resetarPosturaFly(ch)
	if not ch then return end
	for _, item in ipairs(coletarJuntasFly(ch)) do
		if item.joint and item.joint.Parent then item.joint.C0 = item.c0 end
	end
end

local function aplicarPoseSupermanFly(ch, blendVoo, tempoFlutuar)
	if not ch then return end
	local b = math.clamp(blendVoo or 0, 0, 1)
	local respira = math.sin((tempoFlutuar or os.clock()) * 2.1) * 0.035

	for _, item in ipairs(coletarJuntasFly(ch)) do
		local j = item.joint
		if j and j.Parent then
			local n = item.nameLower
			local rotParado = CFrame.identity
			local rotVoando = CFrame.identity

			if n == "right shoulder" or string.find(n, "rightshoulder", 1, true) or n == "right arm" then
				rotParado = CFrame.Angles(math.rad(-7 - respira * 18), math.rad(10), math.rad(14 + respira * 12))
				rotVoando = CFrame.Angles(math.rad(-155), math.rad(10), math.rad(-12))
			elseif n == "left shoulder" or string.find(n, "leftshoulder", 1, true) or n == "left arm" then
				rotParado = CFrame.Angles(math.rad(-7 - respira * 18), math.rad(-10), math.rad(-14 - respira * 12))
				rotVoando = CFrame.Angles(math.rad(18), math.rad(-10), math.rad(-20))
			elseif string.find(n, "rightelbow", 1, true) then
				rotParado = CFrame.Angles(math.rad(22), 0, math.rad(-6))
				rotVoando = CFrame.Angles(math.rad(6), 0, 0)
			elseif string.find(n, "leftelbow", 1, true) then
				rotParado = CFrame.Angles(math.rad(22), 0, math.rad(6))
				rotVoando = CFrame.Angles(math.rad(14), 0, 0)
			elseif string.find(n, "rightwrist", 1, true) then
				rotParado = CFrame.Angles(math.rad(6), math.rad(-8), math.rad(-8))
			elseif string.find(n, "leftwrist", 1, true) then
				rotParado = CFrame.Angles(math.rad(6), math.rad(8), math.rad(8))
			elseif string.find(n, "waist", 1, true) then
				rotParado = CFrame.Angles(math.rad(-5 - respira * 15), 0, 0)
				rotVoando = CFrame.Angles(math.rad(-10), 0, 0)
			elseif string.find(n, "neck", 1, true) then
				rotParado = CFrame.Angles(math.rad(4 + respira * 10), 0, 0)
				rotVoando = CFrame.Angles(math.rad(-42), 0, 0)
			elseif n == "right hip" or string.find(n, "righthip", 1, true) or n == "right leg" then
				rotParado = CFrame.Angles(math.rad(-5 + respira * 12), math.rad(-3), math.rad(2.5))
				rotVoando = CFrame.Angles(math.rad(10), 0, math.rad(3))
			elseif n == "left hip" or string.find(n, "lefthip", 1, true) or n == "left leg" then
				rotParado = CFrame.Angles(math.rad(6 - respira * 12), math.rad(3), math.rad(-2.5))
				rotVoando = CFrame.Angles(math.rad(16), 0, math.rad(-3))
			elseif string.find(n, "rightknee", 1, true) then
				rotParado = CFrame.Angles(math.rad(-4), 0, 0)
				rotVoando = CFrame.Angles(math.rad(-4), 0, 0)
			elseif string.find(n, "leftknee", 1, true) then
				rotParado = CFrame.Angles(math.rad(-12), 0, 0)
				rotVoando = CFrame.Angles(math.rad(-6), 0, 0)
			end

			j.C0 = item.c0 * rotParado:Lerp(rotVoando, b)
		end
	end
end

local function normAngFly(a)
	while a > math.pi do a -= math.pi * 2 end
	while a < -math.pi do a += math.pi * 2 end
	return a
end

local function getIgnorarFlyRay(ch)
	local lista = { ch }
	if ST.hitboxCirclePart then table.insert(lista, ST.hitboxCirclePart) end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character and plr.Character ~= ch then
			table.insert(lista, plr.Character)
		end
	end
	for _, m in pairs(ST.marcPlr) do
		if m and m.peRing then table.insert(lista, m.peRing) end
	end
	return lista
end

local function ehParteDePersonagem(inst)
	if not inst then return false end
	local mdl = inst:FindFirstAncestorOfClass("Model")
	return mdl ~= nil and mdl:FindFirstChildOfClass("Humanoid") ~= nil
end

local function estaSendoAgarradoExterno(ch, root)
	if not ch or not root then return false end
	local now = os.clock()
	if (now - ST.grabExternoCacheTime) < 0.08 then
		return ST.grabExternoCache
	end
	ST.grabExternoCacheTime = now

	local function checarObj(obj)
		if obj:IsA("Weld") or obj:IsA("WeldConstraint") or obj:IsA("Motor6D") then
			local p0, p1 = obj.Part0, obj.Part1
			if p0 and p1 then
				local outro = p0:IsDescendantOf(ch) and p1 or (p1:IsDescendantOf(ch) and p0 or nil)
				if outro and outro.Parent then
					local mdl = outro:FindFirstAncestorOfClass("Model")
					if mdl and mdl ~= ch and mdl:FindFirstChildOfClass("Humanoid") then
						if (now - ST.ultimoUsoGrabProprio) < 0.75 then
							return false
						end
						return true
					end
				end
			end
		elseif obj:IsA("AlignPosition") or obj:IsA("BodyPosition") or obj:IsA("BallSocketConstraint") or obj:IsA("RopeConstraint") then
			local a0 = obj:IsA("Constraint") and obj.Attachment0 or nil
			local a1 = obj:IsA("Constraint") and obj.Attachment1 or nil
			local outro = (a0 and not a0:IsDescendantOf(ch) and a0.Parent) or (a1 and not a1:IsDescendantOf(ch) and a1.Parent)
			if outro then
				local mdl = outro:FindFirstAncestorOfClass("Model")
				if mdl and mdl ~= ch and mdl:FindFirstChildOfClass("Humanoid") then
					if (now - ST.ultimoUsoGrabProprio) < 0.75 then
						return false
					end
					return true
				end
			end
		end
		return false
	end

	for _, d in ipairs(ch:GetDescendants()) do
		if checarObj(d) then ST.grabExternoCache = true; return true end
	end
	for _, d in ipairs(root:GetConnectedParts(true)) do
		if not d:IsDescendantOf(ch) then
			local mdl = d:FindFirstAncestorOfClass("Model")
			if mdl and mdl ~= ch and mdl:FindFirstChildOfClass("Humanoid") then
				if (now - ST.ultimoUsoGrabProprio) >= 0.75 then
					ST.grabExternoCache = true
					return true
				end
			end
		end
	end
	ST.grabExternoCache = false
	return false
end
ST.grabExternoCacheTime = 0

local function resolverMovimentoColisaoFly(ch, posAtual, deslocamento, permitirAtravessarVertical)
	local posResult = posAtual
	local tocouSuperficie = false
	local alturaPe = 2.85

	local moveHoriz = Vector3.new(deslocamento.X, 0, deslocamento.Z)
	if moveHoriz.Magnitude > 0.0005 then posResult += moveHoriz end

	local moveVert = deslocamento.Y
	if permitirAtravessarVertical then
		posResult += Vector3.new(0, moveVert, 0)
	elseif moveVert < -0.0001 then
		ST.flyRayParams.FilterDescendantsInstances = getIgnorarFlyRay(ch)
		local hitChao = workspace:Raycast(posResult, Vector3.new(0, moveVert - alturaPe, 0), ST.flyRayParams)
		if hitChao and hitChao.Instance and hitChao.Instance.CanCollide and not ehParteDePersonagem(hitChao.Instance) then
			tocouSuperficie = true
			posResult = Vector3.new(posResult.X, math.max(hitChao.Position.Y + alturaPe, posResult.Y + moveVert), posResult.Z)
		else
			posResult += Vector3.new(0, moveVert, 0)
		end
	elseif moveVert > 0.0001 then
		ST.flyRayParams.FilterDescendantsInstances = getIgnorarFlyRay(ch)
		local hitTeto = workspace:Raycast(posResult, Vector3.new(0, moveVert + 2.2, 0), ST.flyRayParams)
		if hitTeto and hitTeto.Instance and hitTeto.Instance.CanCollide and not ehParteDePersonagem(hitTeto.Instance) then
			tocouSuperficie = true
			posResult = Vector3.new(posResult.X, math.min(hitTeto.Position.Y - 2.2, posResult.Y + moveVert), posResult.Z)
		else
			posResult += Vector3.new(0, moveVert, 0)
		end
	elseif math.abs(moveHoriz.Magnitude) > 0.0005 then
		ST.flyRayParams.FilterDescendantsInstances = getIgnorarFlyRay(ch)
		local hitApoio = workspace:Raycast(posResult + Vector3.new(0, 0.4, 0), Vector3.new(0, -(alturaPe + 0.45), 0), ST.flyRayParams)
		if hitApoio and hitApoio.Instance and hitApoio.Instance.CanCollide and not ehParteDePersonagem(hitApoio.Instance) then
			local yMinimo = hitApoio.Position.Y + alturaPe
			if posResult.Y < yMinimo then
				tocouSuperficie = true
				posResult = Vector3.new(posResult.X, yMinimo, posResult.Z)
			end
		end
	end
	return posResult, tocouSuperficie
end

local function getDirVooCamera(hum)
	if estaDigitando() then return Vector3.zero, false, false, false end
	local cam = workspace.CurrentCamera
	local moveDir = Vector3.zero
	local forward = cam and cam.CFrame.LookVector or Vector3.new(0, 0, -1)
	local right = cam and cam.CFrame.RightVector or Vector3.new(1, 0, 0)
	if forward.Magnitude > 0.001 then forward = forward.Unit else forward = Vector3.new(0, 0, -1) end
	if right.Magnitude > 0.001 then right = right.Unit else right = Vector3.new(1, 0, 0) end

	local wDown = UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up)
	local sDown = UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down)
	local dDown = UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right)
	local aDown = UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left)
	local spaceDown = UserInputService:IsKeyDown(Enum.KeyCode.Space)
	local ctrlDown = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
	local verticalApenas = (spaceDown or ctrlDown) and not (wDown or sDown or dDown or aDown)

	if wDown then moveDir += forward end
	if sDown then moveDir -= forward end
	if dDown then moveDir += right end
	if aDown then moveDir -= right end
	if spaceDown then moveDir += Vector3.new(0, 1, 0) end
	if ctrlDown then moveDir -= Vector3.new(0, 1, 0) end

	if moveDir.Magnitude <= 0.01 and hum then
		local md = hum.MoveDirection or Vector3.zero
		if md.Magnitude > 0.02 then
			moveDir = (math.abs(forward.Y) > 0.12 and md:Dot(Vector3.new(forward.X, 0, forward.Z)) > 0.45) and (forward + (md * 0.45)) or md
		end
	end

	local olhandoBaixo = forward.Y < -0.78
	local olhandoCima = forward.Y > 0.78
	if hum and hum.FloorMaterial ~= Enum.Material.Air and moveDir.Magnitude > 0.01 and not spaceDown and not ctrlDown and not olhandoBaixo and not olhandoCima then
		local horizontal = Vector3.new(moveDir.X, 0, moveDir.Z)
		if horizontal.Magnitude > 0.01 then moveDir = horizontal.Unit end
	end

	local atravessar = S.noClip or (olhandoBaixo and (ctrlDown or moveDir.Y < -0.35)) or (olhandoCima and (spaceDown or moveDir.Y > 0.35))
	if moveDir.Magnitude > 0.01 then return moveDir.Unit, true, verticalApenas, atravessar end
	return Vector3.zero, false, false, S.noClip
end

local function aplFly(dt)
	if not S.flyOn or S.inv then return end
	local ch, root, hum = getCR(LocalPlayer)
	if not ch or not root or not root.Parent or not hum or hum.Health <= 0 then return end

	if estaSendoAgarradoExterno(ch, root) then
		S.flyPos = root.Position
		S.flyVelAtual = Vector3.zero
		return
	end

	if not S.flyPos then
		S.flyPos = root.Position
		S.flyVelAtual = Vector3.zero
		local _, y, _ = root.CFrame:ToEulerAnglesYXZ()
		S.flyYaw, S.flyPitch, S.flyLean, S.flySupermanBlend = y, 0, 0, 0
	end

	local passoDt = math.clamp(dt or 0.016, 0.001, 0.05)
	local dir, movendo, verticalApenas, atravessar = getDirVooCamera(hum)
	local velVoo = math.clamp(tonumber(S.flySpeed) or CFG.FLY_SPEED_DEF, CFG.FLY_SPEED_MIN, CFG.FLY_SPEED_MAX)
	local supermanAtivo = velVoo >= (CFG.FLY_SUPERMAN_THRESHOLD or 45)
	S.flyPhaseThrough = atravessar

	local velAlvoVec = (movendo and dir.Magnitude > 0.01) and (dir * velVoo) or Vector3.zero
	local alphaVel = math.clamp(1 - math.exp(-(movendo and 11.5 or 9.5) * passoDt), 0.01, 1)
	S.flyVelAtual = S.flyVelAtual:Lerp(velAlvoVec, alphaVel)
	if S.flyVelAtual.Magnitude < 0.04 and not movendo then S.flyVelAtual = Vector3.zero end

	if S.flyVelAtual.Magnitude > 0.01 then
		local novaPos, tocou = resolverMovimentoColisaoFly(ch, S.flyPos, S.flyVelAtual * passoDt, atravessar)
		S.flyPos = novaPos
		if tocou and not atravessar then
			S.flyVelAtual = Vector3.new(S.flyVelAtual.X * 0.65, 0, S.flyVelAtual.Z * 0.65)
		end
	elseif atravessar then
		S.flyPos = resolverMovimentoColisaoFly(ch, S.flyPos, Vector3.zero, atravessar)
	end

	local velMag = S.flyVelAtual.Magnitude
	local planoVel = Vector3.new(S.flyVelAtual.X, 0, S.flyVelAtual.Z)
	local alphaRot = math.clamp(1 - math.exp(-13.5 * passoDt), 0.01, 1)
	if planoVel.Magnitude > 0.35 then
		S.flyYaw = S.flyYaw + (normAngFly(math.atan2(-planoVel.X, -planoVel.Z) - S.flyYaw) * alphaRot)
	end
	if velMag > 0.35 then
		local pitchAlvo = math.clamp(math.asin(math.clamp(S.flyVelAtual.Unit.Y, -0.95, 0.95)), math.rad(-65), math.rad(65))
		S.flyPitch = S.flyPitch + ((pitchAlvo - S.flyPitch) * alphaRot)
	else
		S.flyPitch = S.flyPitch * math.clamp(1 - (passoDt * 10), 0, 1)
	end

	local alvoBlend = (supermanAtivo and movendo) and math.clamp(velMag / math.max(velVoo * 0.45, 8), 0, 1) or 0
	local alphaBlend = math.clamp(1 - math.exp(-8.5 * passoDt), 0.01, 1)
	S.flySupermanBlend = S.flySupermanBlend + ((alvoBlend - S.flySupermanBlend) * alphaBlend)
	if S.flySupermanBlend < 0.005 and alvoBlend == 0 then S.flySupermanBlend = 0 end

	local alvoLean = supermanAtivo and (math.rad(-72) * S.flySupermanBlend + (S.flyPitch * 0.35 * S.flySupermanBlend)) or 0
	S.flyLean = S.flyLean + ((alvoLean - S.flyLean) * alphaBlend)
	local hoverY = (supermanAtivo and velMag < 1.5) and (math.sin(os.clock() * 2.1) * 0.14) or 0

	if hum.Sit then hum.Sit = false end
	if hum.Jump then hum.Jump = false end
	if hum.PlatformStand then hum.PlatformStand = false end
	local st = hum:GetState()
	if st == Enum.HumanoidStateType.Freefall or st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.Physics then
		hum:ChangeState(movendo and Enum.HumanoidStateType.Running or Enum.HumanoidStateType.RunningNoPhysics)
	end
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
	root.RotVelocity = Vector3.zero
	root.CFrame = CFrame.new(S.flyPos + Vector3.new(0, hoverY, 0)) * CFrame.fromEulerAnglesYXZ(0, S.flyYaw, 0) * CFrame.Angles(S.flyLean, 0, 0)

	if supermanAtivo then
		pararTracksPacoteFly(hum)
		aplicarPoseSupermanFly(ch, S.flySupermanBlend, os.clock())
		S.flyStateMode = "superman"
	else
		resetarPosturaFly(ch)
		if not movendo and velMag < 1.2 then
			aplicarAnimacaoPacoteFly(ch, hum, "idle", 0)
			S.flyStateMode = "idle"
		elseif verticalApenas then
			aplicarAnimacaoPacoteFly(ch, hum, "jump", velVoo)
			S.flyStateMode = "jump"
		elseif velVoo <= (CFG.FLY_WALK_MAX_SPEED or 16) then
			aplicarAnimacaoPacoteFly(ch, hum, "walk", velVoo)
			S.flyStateMode = "walk"
		else
			aplicarAnimacaoPacoteFly(ch, hum, "run", velVoo)
			S.flyStateMode = "run"
		end
	end
end

FN.setFly = function(on)
	S.flyOn = not not on
	local ch, root, hum = getCR(LocalPlayer)
	if S.flyOn then
		S.flyVelAtual, S.flyPitch, S.flyLean, S.flySupermanBlend, S.flyPhaseThrough, S.flyStateMode = Vector3.zero, 0, 0, 0, false, "idle"
		if root then
			S.flyPos = root.Position
			local _, y, _ = root.CFrame:ToEulerAnglesYXZ()
			S.flyYaw = y
		end
		if hum then
			if hum.Sit then hum.Sit = false end
			if hum.PlatformStand then hum.PlatformStand = false end
			hum:ChangeState(Enum.HumanoidStateType.Running)
		end
		aplFly(0.016)
	else
		S.flyPos, S.flyVelAtual, S.flyPitch, S.flyLean, S.flySupermanBlend, S.flyPhaseThrough, S.flyStateMode = nil, Vector3.zero, 0, 0, 0, false, "idle"
		pararTracksPacoteFly(hum)
		resetarPosturaFly(ch)
		if not S.noClip then restaurarNoClipPersonagem(ch) end
		if root then
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			root.RotVelocity = Vector3.zero
			local _, y, _ = root.CFrame:ToEulerAnglesYXZ()
			root.CFrame = CFrame.new(root.Position) * CFrame.fromEulerAnglesYXZ(0, y, 0)
		end
		if hum then
			hum.PlatformStand = false
			hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
	end
	updFlyUI()
	if ST.atualizarHomeInfo then pcall(ST.atualizarHomeInfo) end
end

local function parseTokens(txt)
	local t = {}
	if not txt or txt:match("^%s*$") then return t end
	for tok in txt:gmatch("[^%s,;|]+") do
		local l = tok:match("^%s*(.-)%s*$"):lower()
		if l ~= "" then table.insert(t, l) end
	end
	return t
end

local function getAmgList()
	if ST.filtroCache.amgRaw ~= S.amg then
		ST.filtroCache.amgRaw = S.amg
		ST.filtroCache.amgList = parseTokens(S.amg)
	end
	return ST.filtroCache.amgList
end

local function getFocusList()
	if ST.filtroCache.focusRaw ~= S.focus then
		ST.filtroCache.focusRaw = S.focus
		ST.filtroCache.focusList = parseTokens(S.focus)
	end
	return ST.filtroCache.focusList
end

local function getBackList()
	if ST.filtroCache.backRaw ~= S.backFilt then
		ST.filtroCache.backRaw = S.backFilt
		ST.filtroCache.backList = parseTokens(S.backFilt)
	end
	return ST.filtroCache.backList
end

local function combLista(plr, list)
	if #list == 0 then return false end
	local nu, nd = (plr.Name or ""):lower(), (plr.DisplayName or ""):lower()
	for _, tm in ipairs(list) do
		if (nu ~= "" and nu:find(tm, 1, true)) or (nd ~= "" and nd:find(tm, 1, true)) then return true end
	end
	return false
end

local function ehAmg(plr) return combLista(plr, getAmgList()) end
local function temFocus() return #getFocusList() > 0 end
local function ehFocus(plr) local lf = getFocusList(); return #lf == 0 or combLista(plr, lf) end
local function elegivel(plr) return plr and plr ~= LocalPlayer and not ehAmg(plr) and (not temFocus() or ehFocus(plr)) end
local function elegBack(plr)
	if not elegivel(plr) then return false end
	local lb = getBackList()
	return #lb == 0 or combLista(plr, lb)
end

local function normAng(a)
	while a > math.pi do a -= math.pi * 2 end
	while a < -math.pi do a += math.pi * 2 end
	return a
end

local function getFatorSuavizacaoLock(dt)
	local smoothPct = math.clamp(tonumber(S.lockSmooth) or 0, CFG.LOCK_SMOOTH_MIN, CFG.LOCK_SMOOTH_MAX)
	if smoothPct <= 0 then return 1 end
	local tNorm = smoothPct / math.max(CFG.LOCK_SMOOTH_MAX, 1)
	return math.clamp(1 - math.exp(-((85 * ((1 - tNorm) ^ 2.0)) + 8.0) * math.clamp(dt or 0.016, 0.001, 0.08)), 0.08, 1)
end

local function maisProxDePos(orig, rMax, extra)
	local bestRoot, bestPlr, md = nil, nil, rMax
	for _, plr in ipairs(Players:GetPlayers()) do
		if elegivel(plr) and (not extra or extra(plr)) then
			local ch, r, h = getCR(plr)
			if ch and r and r.Parent and h and h.Health > 0 then
				local d = (r.Position - orig).Magnitude
				if d <= rMax and d > 0.05 and d < md then
					md, bestRoot, bestPlr = d, r, plr
				end
			end
		end
	end
	return bestRoot, bestPlr, md
end

local function maisProx(mr, rMax, extra)
	local best = maisProxDePos(mr.Position, rMax, extra)
	return best
end

local function validarAlvoTravado(plr, orig, rMax)
	if not plr or plr.Parent ~= Players or not elegivel(plr) then return nil end
	local ch, r, h = getCR(plr)
	if not ch or not r or not r.Parent or not h or h.Health <= 0 then return nil end
	local d = (r.Position - orig).Magnitude
	if d > (rMax + (CFG.MARGEM_KA or 25) + 40) or d <= 0.05 then return nil end
	return r
end

local function cancPvp()
	S.alvoPvp, S.alvo, S.alvoTrava, S.alvoKa, S.tJanelaHit = nil, nil, nil, nil, 0
	if FN.syncHitMarc then FN.syncHitMarc() end
end

local function raioHitReg()
	local r = CFG.DIST_MAX + 12
	return S.hitOn and math.max(r, S.hitSize + 16) or r
end

local function getPvpAlvo(mr)
	if not S.pvpLoop or not mr then S.alvoPvp = nil; return nil, nil, false end
	local orig = (S.inv and S.posInv) or mr.Position
	local lim = raioHitReg() + (S.hitSize * 0.5) + 47
	if S.alvoPvp and S.alvoPvp.Parent == Players and elegivel(S.alvoPvp) then
		local ra = validarAlvoTravado(S.alvoPvp, orig, lim)
		if ra then
			S.alvoTrava, S.alvo = S.alvoPvp, ra
			return ra, S.alvoPvp, true
		end
		S.alvoPvp = nil
		if FN.syncHitMarc then FN.syncHitMarc() end
	end
	return nil, nil, false
end

local function getAlvoAtivoConsistente(mr, rMax)
	if not mr then return nil, nil end
	local orig = (S.inv and S.posInv) or mr.Position
	if S.pvpLoop then
		local rl, pl, ok = getPvpAlvo(mr)
		return (rl and pl and ok) and rl or nil, (rl and pl and ok) and pl or nil
	end
	local bestR, bestP = maisProxDePos(orig, rMax)
	S.alvo = bestR
	return bestR, bestP
end

local function aplicarOlharFixoNoAlvo(ch, mr, alvoRoot, dt)
	if not autoClickEstaAtivo() or not ch or not mr or not mr.Parent or not alvoRoot or not alvoRoot.Parent or S.inv or estaDigitando() then return end
	if S.flyOn and estaSendoAgarradoExterno(ch, mr) then return end

	local dx = alvoRoot.Position.X - mr.Position.X
	local dz = alvoRoot.Position.Z - mr.Position.Z
	if (dx * dx + dz * dz) <= 0.0025 then return end

	local yawAlvo = math.atan2(-dx, -dz)
	local _, yawAtual, _ = mr.CFrame:ToEulerAnglesYXZ()
	local diff = normAng(yawAlvo - yawAtual)
	local smoothPct = math.clamp(tonumber(S.lockSmooth) or 0, CFG.LOCK_SMOOTH_MIN, CFG.LOCK_SMOOTH_MAX)
	local novoYaw = (smoothPct > 0 and math.abs(diff) > 0.01) and (yawAtual + (diff * getFatorSuavizacaoLock(dt))) or yawAlvo

	local hum = ch:FindFirstChildOfClass("Humanoid")
	if hum and hum.AutoRotate then hum.AutoRotate = false end
	mr.AssemblyAngularVelocity = Vector3.zero
	mr.RotVelocity = Vector3.zero
	if S.flyOn and S.flyPos then
		S.flyYaw = novoYaw
		mr.CFrame = CFrame.new(S.flyPos) * CFrame.fromEulerAnglesYXZ(0, S.flyYaw, 0) * CFrame.Angles(S.flyLean, 0, 0)
	else
		mr.CFrame = CFrame.new(mr.Position) * CFrame.fromEulerAnglesYXZ(0, novoYaw, 0)
	end
end

local function restaurarAutoRotateNormal()
	local ch = LocalPlayer.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if hum and not hum.AutoRotate then hum.AutoRotate = true end
end

local function aplicarIsolamentoFoco()
	for part, sv in pairs(ST.zeroedOutrosRoot) do
		if sv and part and part.Parent then
			part.Size = sv.Size; part.CanCollide = sv.CanCollide
		end
		ST.zeroedOutrosRoot[part] = nil
	end
end

local function dispararGrabRemoto(alvoChar)
	if not GrabRemote then return end
	if GrabRemote:IsA("RemoteFunction") then
		task.spawn(function()
			if alvoChar then
				if not pcall(function() GrabRemote:InvokeServer(alvoChar) end) then pcall(function() GrabRemote:InvokeServer() end) end
			else
				pcall(function() GrabRemote:InvokeServer() end)
			end
		end)
	elseif GrabRemote:IsA("RemoteEvent") then
		if alvoChar then pcall(function() GrabRemote:FireServer(alvoChar) end) else pcall(function() GrabRemote:FireServer() end) end
	end
end

local function dispararGrabNativo(alvoChar)
	ST.disparandoGrabSintetico = true
	pcall(function()
		VirtualInputManager:SendKeyEvent(true, CFG.KEY_GRAB_NATIVO, false, game)
		task.delay(0.02, function()
			pcall(function() VirtualInputManager:SendKeyEvent(false, CFG.KEY_GRAB_NATIVO, false, game) end)
		end)
	end)
	dispararGrabRemoto(alvoChar)
	task.delay(0.06, function() ST.disparandoGrabSintetico = false end)
end

local function escolherAlvoGrab(mr, candPreferido)
	local refPos = (S.inv and S.posInv) or mr.Position
	local function validarPlr(plr)
		if not plr or plr.Parent ~= Players or plr == LocalPlayer or ehAmg(plr) then return nil, nil end
		local _, ra, ha = getCR(plr)
		if not ra or not ra.Parent or not ha or ha.Health <= 0 then return nil, nil end
		local d = (ra.Position - refPos).Magnitude
		return (d > 0.01) and ra or nil, d
	end

	if temFocus() then
		local bestR, bestP, bestD = nil, nil, math.huge
		for _, plr in ipairs(Players:GetPlayers()) do
			if ehFocus(plr) then
				local ra, d = validarPlr(plr)
				if ra and d < bestD then bestD, bestR, bestP = d, ra, plr end
			end
		end
		if bestR then return bestR, bestP end
	end

	for _, cand in ipairs({ S.pvpLoop and S.alvoPvp or nil, S.alvoTrava, S.alvoHitProx, candPreferido }) do
		if cand then
			local ra = validarPlr(cand)
			if ra then return ra, cand end
		end
	end
	return nil, nil
end

local function calcularPosicaoColadaAlvo(myChar, alvoChar, alvoRoot, refPos)
	local alvoPos = alvoRoot.Position
	local toAlvoPlano = Vector3.new(alvoPos.X - refPos.X, 0, alvoPos.Z - refPos.Z)
	local dirAproximacao
	if toAlvoPlano.Magnitude > 0.02 then
		dirAproximacao = toAlvoPlano.Unit
	else
		local lv = Vector3.new(alvoRoot.CFrame.LookVector.X, 0, alvoRoot.CFrame.LookVector.Z)
		dirAproximacao = lv.Magnitude > 0.001 and (-lv.Unit) or Vector3.new(0, 0, 1)
	end

	local distColada = math.clamp(S.grabPullDist and (S.grabPullDist * 0.008) or 0.35, 0.15, 0.85)
	local posCandidata = alvoPos - (dirAproximacao * distColada)
	local ySafe = alvoPos.Y

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = getIgnorarFlyRay(myChar)
	local hitFloor = workspace:Raycast(Vector3.new(posCandidata.X, alvoPos.Y + 2.0, posCandidata.Z), Vector3.new(0, -6, 0), params)
	if hitFloor and not ehParteDePersonagem(hitFloor.Instance) then ySafe = math.max(alvoPos.Y - 0.15, hitFloor.Position.Y + 2.65) end

	local finalPos = Vector3.new(posCandidata.X, ySafe, posCandidata.Z)
	local pontoOlhar = Vector3.new(alvoPos.X, ySafe, alvoPos.Z)
	local cfAlinhado = ((pontoOlhar - finalPos).Magnitude > 0.005)
		and CFrame.lookAt(finalPos, pontoOlhar)
		or CFrame.new(finalPos) * CFrame.fromEulerAnglesYXZ(0, math.atan2(-dirAproximacao.X, -dirAproximacao.Z), 0)

	local _, yawAlvo, _ = cfAlinhado:ToEulerAnglesYXZ()
	return finalPos, yawAlvo, cfAlinhado
end

local function aplGrabAssist(forcarNovoAlvo, moverPosicao, permitirMaisProximo)
	if not S.grabAssist or (moverPosicao ~= false and estaDigitando()) then return false end
	local ch, mr, hum = getCR(LocalPlayer)
	if not ch or not mr then return false end
	local alvoRoot, alvoPlr = escolherAlvoGrab(mr, (not forcarNovoAlvo) and S.alvoGrabTravado or nil)

	if (not alvoRoot or not alvoPlr) and permitirMaisProximo then
		local menorDist = math.huge
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character then
				local ignoraAmigo = S.ignorarAmigos and LocalPlayer:IsFriendsWith(plr.UserId)
				if not ignoraAmigo then
					local tHum = plr.Character:FindFirstChildOfClass("Humanoid")
					local tRoot = plr.Character:FindFirstChild("HumanoidRootPart")
					if tHum and tHum.Health > 0 and tRoot then
						local d = (mr.Position - tRoot.Position).Magnitude
						if d < menorDist then
							menorDist = d
							alvoRoot = tRoot
							alvoPlr = plr
						end
					end
				end
			end
		end
	end

	if not alvoRoot or not alvoPlr then
		if forcarNovoAlvo then S.alvoGrabTravado = nil end
		return false
	end
	S.alvoGrabTravado, S.alvoTrava, S.alvo = alvoPlr, alvoPlr, alvoRoot
	if forcarNovoAlvo then S.tJanelaGrab = os.clock() + math.max(0.28, CFG.GRAB_JANELA_ALIGN) end

	local refPos = (S.inv and S.posInv) or mr.Position
	local posColada, yawAlvo, cfAlinhado = calcularPosicaoColadaAlvo(ch, alvoPlr.Character, alvoRoot, refPos)

	if S.inv and S.posInv then
		if moverPosicao ~= false then S.posInv = posColada end
		S.yawInv = yawAlvo
		travarInv(ch, mr, hum)
	else
		if hum then
			if hum.Sit then hum.Sit = false end
			if hum.PlatformStand then hum.PlatformStand = false end
			local st = hum:GetState()
			if st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Physics then
				hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
		end
		mr.AssemblyLinearVelocity, mr.AssemblyAngularVelocity, mr.RotVelocity = Vector3.zero, Vector3.zero, Vector3.zero
		if moverPosicao ~= false then
			mr.CFrame = cfAlinhado
			if S.flyOn then S.flyPos, S.flyYaw = posColada, yawAlvo end
		else
			mr.CFrame = CFrame.new(mr.Position) * CFrame.fromEulerAnglesYXZ(0, yawAlvo, 0)
		end
	end
	return true
end

local function executarTpEGabComC()
	if not S.grabAssist or estaDigitando() then return end
	ST.tpGrabToken += 1
	local meuToken = ST.tpGrabToken
	local agora = os.clock()
	ST.tEsp = agora
	ST.ultimoUsoGrabProprio = agora + 0.70

	if not aplGrabAssist(true, true, true) then return end

	task.spawn(function()
		local t0 = os.clock()
		while (os.clock() - t0) < (CFG.GRAB_ATRASO_DISPARO or 0.11) do
			if not sessaoAtiva() or meuToken ~= ST.tpGrabToken then return end
			ST.ultimoUsoGrabProprio = os.clock() + 0.35
			aplGrabAssist(false, true, true)
			RunService.Heartbeat:Wait()
		end

		local tentativas = math.max(1, CFG.GRAB_RETRIES_C or 2)
		local intervalo = math.max(0.045, CFG.GRAB_RETRY_INTERVAL or 0.07)
		for i = 1, tentativas do
			if not sessaoAtiva() or meuToken ~= ST.tpGrabToken then return end
			ST.ultimoUsoGrabProprio = os.clock() + 0.35
			if not aplGrabAssist(false, true, true) then break end
			dispararGrabNativo(S.alvoGrabTravado and S.alvoGrabTravado.Character or nil)
			if i < tentativas then task.wait(intervalo) end
		end
	end)
end

pcall(function()
	ContextActionService:UnbindAction("VoidGrabInterceptG")
	ContextActionService:UnbindAction("VoidGrabInterceptC")
end)

local function stopSpamGrab()
	S.spamGrab = false
	ST.spamToken += 1
	if ST.spamFrameConn then ST.spamFrameConn:Disconnect(); ST.spamFrameConn = nil end
	if UI.btnSpamGrab then
		UI.btnSpamGrab.Text = "Spam Grab: OFF"
		aplicarEstiloBotaoEstado(UI.btnSpamGrab, false)
	end
end

local function startSpamGrab()
	if S.spamGrab then return end
	S.spamGrab = true
	ST.spamToken += 1
	local myToken = ST.spamToken
	applyExtendedRange()

	if UI.btnSpamGrab then
		UI.btnSpamGrab.Text = "Spam Grab: ON"
		aplicarEstiloBotaoEstado(UI.btnSpamGrab, true)
	end
	if ST.spamFrameConn then ST.spamFrameConn:Disconnect(); ST.spamFrameConn = nil end

	local burstCount = math.min(CFG.GrabsPerFrame or 6, 4)
	ST.spamFrameConn = RunService.Heartbeat:Connect(function()
		if not sessaoAtiva() or not S.spamGrab or myToken ~= ST.spamToken then
			if ST.spamFrameConn then ST.spamFrameConn:Disconnect(); ST.spamFrameConn = nil end
			return
		end
		local alvoChar = S.alvoGrabTravado and S.alvoGrabTravado.Character or nil
		for _ = 1, burstCount do
			dispararGrabRemoto(alvoChar)
		end
	end)
end

local function setSpamGrab(on)
	if on then startSpamGrab() else stopSpamGrab() end
end

do
	local executando, ultimoDisparo, connLoop = false, 0, nil
	local revNoClipCache = {}

	local function getRootSync(char)
		return char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"))
	end

	local function limparFisica(char, root)
		if char then
			for _, p in ipairs(char:GetDescendants()) do
				if p:IsA("BasePart") then
					p.AssemblyLinearVelocity, p.AssemblyAngularVelocity, p.RotVelocity = Vector3.zero, Vector3.zero, Vector3.zero
				end
			end
		end
		if root and root.Parent then
			root.AssemblyLinearVelocity, root.AssemblyAngularVelocity, root.RotVelocity = Vector3.zero, Vector3.zero, Vector3.zero
		end
	end

	local function aplicarNoClipRev(char, ativar)
		if not char then return end
		if ativar then
			for _, p in ipairs(char:GetDescendants()) do
				if p:IsA("BasePart") then
					if revNoClipCache[p] == nil then revNoClipCache[p] = p.CanCollide end
					p.CanCollide = false
				end
			end
		else
			for p, orig in pairs(revNoClipCache) do
				if p and p.Parent then p.CanCollide = orig end
				revNoClipCache[p] = nil
			end
		end
	end

	local function updTriggerUI(disparando)
		S.voidGrab = not not disparando
		if UI.btnVoidGrab then
			local tVoid = nomeTeclaCurto(CFG.KEY_VOID_GRAB)
			UI.btnVoidGrab.Text = disparando and ("Void Grab (" .. tVoid .. "): ATIVO") or ("Void Grab (" .. tVoid .. "): Gatilho")
			aplicarEstiloBotaoEstado(UI.btnVoidGrab, disparando)
		end
	end

	local function desconectarLoop()
		if connLoop then connLoop:Disconnect(); connLoop = nil end
	end

	local function getAlturaVoidSegura(posAtual)
		local limite = workspace.FallenPartsDestroyHeight
		local yAlvo = -160
		if typeof(limite) == "number" and limite > -50000 then yAlvo = math.max(yAlvo, limite + 40) end
		if yAlvo > (posAtual.Y - 90) then yAlvo = posAtual.Y - 90 end
		return yAlvo
	end

	FN.dispararReverseVoid = function()
		if executando then return end
		local agora = os.clock()
		if (agora - ultimoDisparo) < 0.45 then return end

		local myChar = LocalPlayer.Character
		local myRoot = getRootSync(myChar)
		local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
		if not myRoot or not myHum or myHum.Health <= 0 then return end

		executando, ST.reverseVoidAtivoFlag = true, true
		ultimoDisparo, ST.ultimoUsoGrabProprio = agora, agora
		updTriggerUI(true)

		local origemCF = myRoot.CFrame
		local voidCF = CFrame.new(myRoot.Position.X, getAlturaVoidSegura(myRoot.Position), myRoot.Position.Z)
		aplicarNoClipRev(myChar, true)
		limparFisica(myChar, myRoot)

		local fase, fimFase = "void", agora + 0.60
		desconectarLoop()
		connLoop = RunService.Heartbeat:Connect(function()
			local t = os.clock()
			ST.ultimoUsoGrabProprio = t
			if not sessaoAtiva() or not myRoot or not myRoot.Parent or LocalPlayer.Character ~= myChar then
				desconectarLoop()
				aplicarNoClipRev(myChar, false)
				executando, ST.reverseVoidAtivoFlag = false, false
				updTriggerUI(false)
				return
			end

			if fase == "void" then
				if t >= fimFase then
					fase, fimFase = "retorno", t + 0.14
				else
					if myHum.Sit then myHum.Sit = false end
					limparFisica(myChar, myRoot)
					myRoot.CFrame = voidCF
				end
			else
				if myHum.Sit then myHum.Sit = false end
				if myHum.PlatformStand then myHum.PlatformStand = false end
				limparFisica(myChar, myRoot)
				myRoot.CFrame = origemCF
				if t >= fimFase then
					desconectarLoop()
					aplicarNoClipRev(myChar, false)
					limparFisica(myChar, myRoot)
					myRoot.CFrame = origemCF
					if myHum and myHum.Parent then
						local st = myHum:GetState()
						if st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Physics or st == Enum.HumanoidStateType.Ragdoll then
							myHum:ChangeState(Enum.HumanoidStateType.GettingUp)
						end
					end
					ST.ultimoUsoGrabProprio = os.clock()
					executando, ST.reverseVoidAtivoFlag = false, false
					updTriggerUI(false)
				end
			end
		end)
	end

	task.defer(function() updTriggerUI(false) end)
end

do
	local function foraDosLimitesMapa(pos)
		local limite = workspace.FallenPartsDestroyHeight
		local limiteYBaixo = (typeof(limite) == "number" and limite > -50000) and math.max(limite + 55, -75) or -75
		if pos.Y <= limiteYBaixo or pos.Y >= 260 then return true end
		local dx = pos.X - CF_RETORNO_FIXO.Position.X
		local dz = pos.Z - CF_RETORNO_FIXO.Position.Z
		return (dx * dx + dz * dz) >= 302500
	end

	local function resgatarParaCoordenadaFixa()
		if not sessaoAtiva() or not S.antiVoid or S.inv or S.flyOn or ST.reverseVoidAtivoFlag then return end
		if (os.clock() - ST.ultimoUsoGrabProprio) < 1.25 then return end
		local _, root, hum = getCR(LocalPlayer)
		if not root or not root.Parent or not hum or not foraDosLimitesMapa(root.Position) then return end
		if hum.Sit then hum.Sit = false end
		if hum.PlatformStand then hum.PlatformStand = false end
		local st = hum:GetState()
		if st == Enum.HumanoidStateType.Physics or st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Ragdoll then
			hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
		root.AssemblyLinearVelocity, root.AssemblyAngularVelocity, root.RotVelocity = Vector3.zero, Vector3.zero, Vector3.zero
		root.CFrame = CF_RETORNO_FIXO
	end

	RunService.Heartbeat:Connect(resgatarParaCoordenadaFixa)
end

local function desviarAmg(mr)
	if not autoClickEstaAtivo() or not mr or S.inv or (S.pvpLoop and S.alvoPvp) then return end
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
	local bestR, bestP = maisProxDePos((S.inv and S.posInv) or mr.Position, rMax)
	S.alvoKa = bestP
	return bestR, bestP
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
	mr.AssemblyLinearVelocity, mr.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
	mr.CFrame = CFrame.lookAt(pf, pf + lk)
	if S.flyOn then S.flyPos = pf end
end

local function clkRapido(tokenEsperado)
	if tokenEsperado ~= nil and (not S.ka or tokenEsperado ~= ST.kaToken) then return end
	ST.ignHit = true
	pcall(function()
		local pos = UserInputService:GetMouseLocation()
		VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 1)
		VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 1)
	end)
	ST.ignHit = false
end

local function pulsoAtk(ch, mr, now, atTool, tokenEsperado, alvoRoot, dt, permitirMira)
	if tokenEsperado ~= nil and (not S.ka or tokenEsperado ~= ST.kaToken) then return end
	local h = ch and ch:FindFirstChildOfClass("Humanoid")
	if S.inv and mr then travarInv(ch, mr, h) end
	if not S.inv then syncCombate(now) end
	if autoClickEstaAtivo() and permitirMira and mr and alvoRoot and alvoRoot.Parent and not S.inv then
		aplicarOlharFixoNoAlvo(ch, mr, alvoRoot, dt)
	elseif autoClickEstaAtivo() and mr and not S.pvpLoop and not S.inv and not S.flyOn then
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
	if S.inv and mr then travarInv(ch, mr, h) end
end

local function procKa(now, dt)
	if not S.ka then S.alvoKa = nil; return false end
	local myKaToken = ST.kaToken
	local delay = S.inv and CFG.DELAY_KA_INV or CFG.DELAY_KA_NORM
	if (now - S.tKa) < delay then
		if S.inv then local c, r, h = getCR(LocalPlayer); if c and r then travarInv(c, r, h) end end
		return S.alvoKa ~= nil
	end
	local ch, mr, h = getCR(LocalPlayer)
	if not ch or not mr then S.alvoKa = nil; return false end
	if S.inv then travarInv(ch, mr, h) end
	local rEf = S.hitOn and math.max(CFG.DIST_KA, S.hitSize + 6) or (CFG.DIST_KA + (S.inv and 16 or 0))
	local alvo = getAlvoKa(mr, rEf)
	if not alvo or not S.ka or myKaToken ~= ST.kaToken then
		ST.pulsoAte, ST.yawAntes, ST.yawPulso = 0, nil, nil
		if S.inv then travarInv(ch, mr, h) end
		return false
	end
	S.tKa = now
	local raj = S.inv and CFG.RAJADA_KA_INV or CFG.RAJADA_KA_NORM
	for i = 1, raj do
		if not S.ka or myKaToken ~= ST.kaToken then break end
		pulsoAtk(ch, mr, now, i == 1, myKaToken, alvo, dt, false)
	end
	if S.inv then travarInv(ch, mr, h) end
	return true
end

local function procClk(now, kaAtk, dt)
	if not autoClickEstaAtivo() or not CFG.AUTOCLICK_JUNTO then
		if not S.backCostas then restaurarAutoRotateNormal() end
		return
	end
	local ch, mr, h = getCR(LocalPlayer)
	if not ch or not mr then return end

	local raio = CFG.DIST_MAX + (S.inv and 16 or 0)
	if S.hitOn and (S.hitSize + 6) > raio then raio = S.hitSize + 6 end
	local alvoRoot = getAlvoAtivoConsistente(mr, raio)

	if S.lockOn and alvoRoot and not S.inv then
		aplicarOlharFixoNoAlvo(ch, mr, alvoRoot, dt)
	elseif not S.backCostas then
		restaurarAutoRotateNormal()
	end

	if kaAtk then
		if S.inv then travarInv(ch, mr, h) end
		return
	end

	local delay = S.inv and CFG.DELAY_CLK_INV or CFG.DELAY_CLK_NORM
	if (now - S.tClk) >= delay and alvoRoot ~= nil then
		S.tClk = now
		pulsoAtk(ch, mr, now, true, nil, alvoRoot, dt, S.lockOn == true)
		if S.inv then travarInv(ch, mr, h) end
	end
end

local function restPulso()
	if not CFG.KA_PULSO or ST.yawAntes == nil or os.clock() < ST.pulsoAte then return end
	local _, mr = getCR(LocalPlayer)
	if mr and ST.yawPulso ~= nil then
		local _, ya, _ = mr.CFrame:ToEulerAnglesYXZ()
		if math.abs(normAng(ya - ST.yawPulso)) < 0.04 then
			mr.CFrame = CFrame.new(mr.Position) * CFrame.fromEulerAnglesYXZ(0, ST.yawAntes, 0)
		end
	end
	ST.yawAntes, ST.yawPulso = nil, nil
end

local function restRoot(p)
	local sv = ST.origRoot[p]
	if sv and p and p.Parent then
		p.Size, p.Transparency, p.CanCollide = sv.Size, sv.Transparency, sv.CanCollide
	end
	ST.origRoot[p], ST.ultEstRoot[p] = nil, nil
end

local function expandirRootAlvo(root, tam)
	if not root or not root.Parent then return end
	if not ST.origRoot[root] then
		ST.origRoot[root] = { Size = root.Size, Transparency = root.Transparency, CanCollide = root.CanCollide }
	end
	local novaTam = Vector3.new(tam, tam, tam)
	if ST.ultEstRoot[root] ~= novaTam or root.Size ~= novaTam or root.Transparency ~= 1 or root.CanCollide ~= false then
		root.Size, root.Transparency, root.CanCollide = novaTam, 1, false
		ST.ultEstRoot[root] = novaTam
	end
end

local function garantirCirculoHitbox()
	if ST.hitboxCirclePart and ST.hitboxCirclePart.Parent then return ST.hitboxCirclePart end
	local p = Instance.new("Part")
	p.Name = "VoidProximityWhiteCircleHitbox"
	p.Shape = Enum.PartType.Ball
	p.Material = Enum.Material.SmoothPlastic
	p.Color = CFG.COR_HIT
	p.Transparency = 1
	p.Anchored = true
	p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
	p.Size = Vector3.new(S.hitSize, S.hitSize, S.hitSize)
	p.Position = Vector3.new(0, -5000, 0)
	p.Parent = workspace
	ST.hitboxCirclePart = p
	return p
end

local function esconderCirculoHitbox()
	if ST.hitboxCirclePart and ST.hitboxCirclePart.Parent then
		ST.hitboxCirclePart.Transparency = 1; ST.hitboxCirclePart.Position = Vector3.new(0, -5000, 0)
	end
end

local function limpMarc(plr)
	local m = ST.marcPlr[plr]
	if m then
		if m.tagGui then m.tagGui:Destroy() end
		if m.peRing then m.peRing:Destroy() end
	end
	ST.marcPlr[plr] = nil
end

local function garMarc(plr, root)
	local m = ST.marcPlr[plr]
	if m and m.tagGui and m.tagGui.Parent and m.peRing and m.peRing.Parent then
		if m.tagGui.Adornee ~= root then m.tagGui.Adornee = root end
		return m
	end
	limpMarc(plr)

	local tg = Instance.new("BillboardGui")
	tg.Name = "VOID_Head_Indicator"
	tg.Adornee = root
	tg.Size = UDim2.new(0, 14, 0, 14)
	tg.StudsOffset = Vector3.new(0, 3.65, 0)
	tg.AlwaysOnTop = true
	tg.Enabled = false
	tg.Parent = parentGui

	local dt = Instance.new("Frame")
	dt.Size = UDim2.new(1, -2, 1, -2)
	dt.Position = UDim2.new(0.5, 0, 0.5, 0)
	dt.AnchorPoint = Vector2.new(0.5, 0.5)
	dt.BackgroundColor3 = CFG.COR_INIMIGO
	dt.BorderSizePixel = 0
	dt.Parent = tg
	Instance.new("UICorner", dt).CornerRadius = UDim.new(1, 0)
	local dtStroke = Instance.new("UIStroke")
	dtStroke.Color = CFG.PRETO
	dtStroke.Thickness = 1.2
	dtStroke.Parent = dt

	local peRing = Instance.new("Part")
	peRing.Name = "VOID_Foot_Circle"
	peRing.Shape = Enum.PartType.Cylinder
	peRing.Material = Enum.Material.Neon
	peRing.Color = CFG.COR_INIMIGO
	peRing.Transparency = 0.24
	peRing.Anchored = true
	peRing.CanCollide, peRing.CanTouch, peRing.CanQuery, peRing.CastShadow = false, false, false, false
	peRing.Size = Vector3.new(CFG.PE_CIRCULO_ESP, CFG.PE_CIRCULO_TAM, CFG.PE_CIRCULO_TAM)
	peRing.Position = Vector3.new(0, -5000, 0)
	peRing.Parent = workspace

	ST.marcPlr[plr] = { tagGui = tg, tagDot = dt, peRing = peRing }
	return ST.marcPlr[plr]
end

local function atualizarMarcadorJogador(plr, ch, r, corIndicador, visivel)
	local m = garMarc(plr, r)
	if not m then return end
	if m.tagGui and m.tagDot then
		m.tagGui.Enabled = visivel
		if visivel then m.tagDot.BackgroundColor3 = corIndicador end
	end
	if m.peRing and m.peRing.Parent then
		if visivel then
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			local hipOffset = (hum and hum.HipHeight and hum.HipHeight > 0) and (hum.HipHeight + 1.15) or math.abs(CFG.PE_OFFSET_Y or -2.85)
			local basePos = Vector3.new(r.Position.X, r.Position.Y - hipOffset, r.Position.Z)

			m.peRing.Size = Vector3.new(CFG.PE_CIRCULO_ESP, CFG.PE_CIRCULO_TAM, CFG.PE_CIRCULO_TAM)
			m.peRing.Color = corIndicador
			m.peRing.Transparency = 0.24
			m.peRing.CFrame = CFrame.new(basePos) * CFrame.Angles(0, 0, math.rad(90))
		else
			m.peRing.Transparency = 1; m.peRing.Position = Vector3.new(0, -5000, 0)
		end
	end
end

FN.syncHitMarc = function()
	local frameAtual = workspace.DistributedGameTime
	if frameAtual == ST.lastHitMarcFrame then return end
	ST.lastHitMarcFrame = frameAtual

	aplicarIsolamentoFoco()
	S.hitSize = math.clamp(tonumber(S.hitSize) or CFG.HIT_DEF, 4, CFG.HIT_MAX)

	local _, mr = getCR(LocalPlayer)
	local orig = mr and ((S.inv and S.posInv) or mr.Position) or nil
	local alvoProxPlr, alvoProxRoot = nil, nil

	if S.pvpLoop then
		if S.alvoPvp and orig then
			local rG = validarAlvoTravado(S.alvoPvp, orig, raioHitReg() + (S.hitSize * 0.5) + 47)
			if rG then alvoProxPlr, alvoProxRoot = S.alvoPvp, rG else S.alvoPvp = nil end
		end
	elseif S.hitOn and orig then
		alvoProxRoot, alvoProxPlr = maisProxDePos(orig, math.max(CFG.DIST_MAX or 22, S.hitSize or CFG.HIT_DEF))
	end
	S.alvoHitProx = alvoProxPlr

	local rootsExpandidos = {}
	if ((S.pvpLoop and alvoProxRoot ~= nil) or S.hitOn) and alvoProxRoot and alvoProxRoot.Parent then
		expandirRootAlvo(alvoProxRoot, S.hitSize)
		rootsExpandidos[alvoProxRoot] = true
	end
	for p in pairs(ST.origRoot) do
		if not rootsExpandidos[p] then restRoot(p) end
	end

	if ((S.pvpLoop and alvoProxRoot ~= nil) or (S.hitOn and alvoProxRoot ~= nil)) and alvoProxRoot and alvoProxRoot.Parent then
		local circ = garantirCirculoHitbox()
		local tam = S.hitSize
		circ.Shape = Enum.PartType.Ball
		circ.Material = Enum.Material.SmoothPlastic
		circ.Color = CFG.COR_HIT
		circ.Transparency = S.hitVis and CFG.HIT_TRANS or 1
		circ.Size = Vector3.new(tam, tam, tam)
		circ.CFrame = CFrame.new(alvoProxRoot.Position + Vector3.new(0, CFG.HIT_OFFSET_Y or 0, 0))
	else
		esconderCirculoHitbox()
	end

	local listaAmg = getAmgList()
	local listaFocus = getFocusList()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local ch, r = getCR(plr)
			if ch and r then
				local isA = #listaAmg > 0 and combLista(plr, listaAmg)
				local isF = (not isA) and #listaFocus > 0 and combLista(plr, listaFocus)
				if isA then atualizarMarcadorJogador(plr, ch, r, CFG.COR_AMIGO, true)
				elseif isF then atualizarMarcadorJogador(plr, ch, r, CFG.COR_INIMIGO, true)
				else atualizarMarcadorJogador(plr, ch, r, CFG.COR_INIMIGO, false) end
			else
				limpMarc(plr)
			end
		end
	end
	for plr in pairs(ST.marcPlr) do if plr.Parent ~= Players then limpMarc(plr) end end
end

local function detectarAcertoPvpManual()
	if not S.pvpLoop or S.alvoPvp then return end
	local _, mr = getCR(LocalPlayer)
	if not mr then return end
	local orig = (S.inv and S.posInv) or mr.Position
	local alcance = math.max(CFG.DIST_MAX + 14, (S.hitOn and (S.hitSize + 16) or 0), 28)
	local lp = Vector3.new(mr.CFrame.LookVector.X, 0, mr.CFrame.LookVector.Z)
	lp = lp.Magnitude > 0.001 and lp.Unit or Vector3.zero

	local melhorPlr, melhorRoot, melhorScore = nil, nil, math.huge
	for _, plr in ipairs(Players:GetPlayers()) do
		if elegivel(plr) then
			local _, r, h = getCR(plr)
			if r and r.Parent and h and h.Health > 0 then
				local delta = r.Position - orig
				local dist = delta.Magnitude
				if dist <= alcance and dist > 0.1 then
					local penalidade = 0
					if lp.Magnitude > 0.1 then
						local dp = Vector3.new(delta.X, 0, delta.Z)
						if dp.Magnitude > 0.01 then
							local dot = lp:Dot(dp.Unit)
							if dot < -0.15 then penalidade = 999 elseif dot < 0.25 then penalidade = (0.25 - dot) * 18 end
						end
					end
					if (dist + penalidade) < melhorScore and penalidade < 500 then
						melhorScore, melhorPlr, melhorRoot = dist + penalidade, plr, r
					end
				end
			end
		end
	end

	if melhorPlr and melhorRoot then
		S.alvoPvp, S.alvoTrava, S.alvo, S.tJanelaHit = melhorPlr, melhorPlr, melhorRoot, os.clock()
		if FN.syncHitMarc then FN.syncHitMarc() end
		if ST.atualizarHomeInfo then pcall(ST.atualizarHomeInfo) end
	end
end

UserInputService.InputBegan:Connect(function(inp, gpe)
	if not sessaoAtiva() or gpe or estaDigitando() or ST.ignHit then return end
	if inp.UserInputType == Enum.UserInputType.MouseButton1 and S.pvpLoop and not S.alvoPvp then
		task.defer(detectarAcertoPvpManual)
	end
end)

do
	local function limpEspPlr(plr)
		local o = ST.espObjs[plr]
		if o then
			if o.bb then o.bb:Destroy() end
			if o.hl then o.hl:Destroy() end
			ST.espObjs[plr] = nil
		end
	end

	local function garEspPlr(plr, ch, ad)
		if not parentGui or not plr or plr == LocalPlayer or not ch or not ad then return nil end
		local o = ST.espObjs[plr]
		if not o then o = {}; ST.espObjs[plr] = o end
		if not o.bb or not o.bb.Parent then
			local bb = Instance.new("BillboardGui")
			bb.Name, bb.Size, bb.StudsOffset, bb.AlwaysOnTop, bb.MaxDistance, bb.ResetOnSpawn, bb.Parent =
				"VoidEspTag", UDim2.new(0, 184, 0, 44), Vector3.new(0, 2.75, 0), true, CFG.ESP_MAX_DIST, false, parentGui

			local nl = Instance.new("TextLabel")
			nl.Size, nl.BackgroundTransparency, nl.TextColor3, nl.Font, nl.TextSize, nl.Parent =
				UDim2.new(1, 0, 0, 16), 1, CFG.BRANCO, FONTE_TITULO, 13, bb

			local hc = Instance.new("Frame")
			hc.Size, hc.Position, hc.AnchorPoint, hc.BackgroundColor3, hc.BorderSizePixel, hc.Parent =
				UDim2.new(0, 134, 0, 10), UDim2.new(0.5, 0, 0, 18), Vector2.new(0.5, 0), CFG.PRETO, 0, bb
			Instance.new("UICorner", hc).CornerRadius = UDim.new(1, 0)
			local hs = Instance.new("UIStroke")
			hs.Color, hs.Thickness, hs.Parent = CFG.BRANCO, 1, hc

			local hf = Instance.new("Frame")
			hf.Size, hf.Position, hf.BackgroundColor3, hf.BorderSizePixel, hf.Parent =
				UDim2.new(1, -2, 1, -2), UDim2.new(0, 1, 0, 1), CFG.BRANCO, 0, hc
			Instance.new("UICorner", hf).CornerRadius = UDim.new(1, 0)

			local ht = Instance.new("TextLabel")
			ht.Size, ht.Position, ht.BackgroundTransparency, ht.TextColor3, ht.Font, ht.TextSize, ht.Parent =
				UDim2.new(1, 0, 0, 13), UDim2.new(0, 0, 0, 29), 1, CFG.CINZA_CLARO, FONTE_SUAVE_GROSSA, 12, bb

			o.bb, o.nl, o.hc, o.hf, o.ht = bb, nl, hc, hf, ht
		end
		if o.bb.Adornee ~= ad then o.bb.Adornee = ad end
		if not o.hl or not o.hl.Parent or o.hl.Adornee ~= ch then
			if o.hl then o.hl:Destroy() end
			local hl = Instance.new("Highlight")
			hl.Name, hl.Adornee, hl.DepthMode, hl.FillTransparency, hl.OutlineTransparency, hl.Parent =
				"VoidEspBodyHighlight", ch, Enum.HighlightDepthMode.AlwaysOnTop, 0.78, 0.05, parentGui
			o.hl = hl
		end
		return o
	end

	S.syncEsp = function(now)
		if not S.espOn then
			if next(ST.espObjs) ~= nil then for plr in pairs(ST.espObjs) do limpEspPlr(plr) end end
			return
		end
		local t = now or os.clock()
		if (t - ST.tEsp) < 0.14 then return end
		ST.tEsp = t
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
						local cT = CFG.CINZA_MEDIO:Lerp(CFG.BRANCO, math.clamp((h.Health or 0) / math.max(h.MaxHealth or 100, 1), 0, 1))
						if o.bb then
							o.bb.Enabled = (S.espName or S.espHp)
							o.nl.Visible = S.espName
							if S.espName then
								o.nl.Text = (plr.DisplayName and plr.DisplayName ~= "" and plr.DisplayName ~= plr.Name) and (plr.DisplayName .. " (@" .. plr.Name .. ")") or plr.Name
								o.nl.TextColor3 = CFG.BRANCO
							end
							local mHp = math.max(h.MaxHealth or 100, 1)
							local hpA = math.clamp(h.Health or 0, 0, mHp)
							local pct = math.clamp(hpA / mHp, 0, 1)
							o.hc.Visible, o.ht.Visible = S.espHp, S.espHp
							if S.espHp then
								o.hf.Size = UDim2.new(math.max(0, pct), -2, 1, -2)
								o.hf.BackgroundColor3 = cT
								o.ht.Text = string.format("%d / %d HP", math.floor(hpA + 0.5), math.floor(mHp + 0.5))
								o.ht.TextColor3 = cT
							end
						end
						if o.hl then
							o.hl.Enabled = S.espBody
							if S.espBody then o.hl.FillColor, o.hl.OutlineColor = CFG.BRANCO, CFG.BRANCO end
						end
					end
				else
					limpEspPlr(plr)
				end
			end
		end
		for plr in pairs(ST.espObjs) do if plr.Parent ~= Players then limpEspPlr(plr) end end
	end
	S.limpEspPlr = limpEspPlr
end

local function brd(inst, esp, cor, transp)
	local s = Instance.new("UIStroke")
	s.Color, s.Thickness, s.Transparency, s.ApplyStrokeMode, s.Parent =
		cor or CFG.CINZA_BORDA, esp or 1.0, transp or 0, Enum.ApplyStrokeMode.Border, inst
	return s
end

local bordasAnimadas = {}
local bordaAnimLoopAtivo = false

local function iniciarLoopBordasAnimadas()
	if bordaAnimLoopAtivo then return end
	bordaAnimLoopAtivo = true
	task.spawn(function()
		while sessaoAtiva() do
			for i = #bordasAnimadas, 1, -1 do
				local item = bordasAnimadas[i]
				if not item.stroke or not item.stroke.Parent or not item.grad or not item.grad.Parent then
					table.remove(bordasAnimadas, i)
				else
					item.rot = (item.rot + item.passo * 1.5) % 360
					item.grad.Rotation = item.rot
				end
			end
			task.wait(0.045)
		end
		bordaAnimLoopAtivo = false
	end)
end

local function aplicarBordaNeonAnimada(inst, espessura, rotInicial, passo, brilhoMax, baseTransp)
	local s = Instance.new("UIStroke")
	s.Color, s.Thickness, s.Transparency, s.ApplyStrokeMode, s.Parent =
		Color3.fromRGB(255, 255, 255), espessura or 1.6, 0, Enum.ApplyStrokeMode.Border, inst

	local escuro = brilhoMax or 155
	local bTransp = baseTransp or 0.42
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(escuro, escuro, escuro)),
		ColorSequenceKeypoint.new(0.35, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.50, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.65, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(escuro, escuro, escuro)),
	})
	g.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0.00, bTransp),
		NumberSequenceKeypoint.new(0.35, 0.00),
		NumberSequenceKeypoint.new(0.50, 0.00),
		NumberSequenceKeypoint.new(0.65, 0.00),
		NumberSequenceKeypoint.new(1.00, bTransp),
	})
	g.Rotation = rotInicial or 0
	g.Parent = s

	table.insert(bordasAnimadas, { stroke = s, grad = g, rot = rotInicial or 0, passo = passo or 2.8 })
	iniciarLoopBordasAnimadas()
	return s, g
end

local contadorCardNeon = 0
local function mkCard(p, y, h, destaqueBanner)
	contadorCardNeon += 1
	local c = Instance.new("Frame")
	c.Size = UDim2.new(1, -24, 0, h)
	c.Position = UDim2.new(0, 12, 0, y)
	c.BackgroundColor3 = destaqueBanner and Color3.fromRGB(22, 22, 26) or CFG.CINZA_CARD
	c.BackgroundTransparency = destaqueBanner and 0.06 or 0.14
	c.BorderSizePixel, c.ZIndex, c.Parent = 0, 4, p
	Instance.new("UICorner", c).CornerRadius = UDim.new(0, 16)
	if destaqueBanner then
		local grad = Instance.new("UIGradient")
		grad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(36, 36, 42)),
			ColorSequenceKeypoint.new(0.55, Color3.fromRGB(12, 12, 14)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(28, 28, 32)),
		})
		grad.Rotation, grad.Parent = 15, c
	end
	aplicarBordaNeonAnimada(c, destaqueBanner and 1.8 or 1.5, (contadorCardNeon * 37) % 360, 2.8, 155, 0.42)
	return c
end

local function mkSec(p, titulo, y)
	local row = Instance.new("Frame")
	row.Size, row.Position, row.BackgroundTransparency, row.ZIndex, row.Parent =
		UDim2.new(1, -24, 0, 24), UDim2.new(0, 12, 0, y), 1, 5, p

	local dot = Instance.new("Frame")
	dot.Size, dot.Position, dot.AnchorPoint, dot.BackgroundColor3, dot.BorderSizePixel, dot.ZIndex, dot.Parent =
		UDim2.new(0, 8, 0, 8), UDim2.new(0, 0, 0.5, 0), Vector2.new(0, 0.5), CFG.BRANCO, 0, 5, row
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

	local lbl = Instance.new("TextLabel")
	lbl.Size, lbl.Position, lbl.BackgroundTransparency, lbl.Text, lbl.TextColor3, lbl.Font, lbl.TextSize, lbl.TextXAlignment, lbl.ZIndex, lbl.Parent =
		UDim2.new(1, -16, 1, 0), UDim2.new(0, 16, 0, 0), 1, string.upper(tostring(titulo or "")), CFG.BRANCO, FONTE_TITULO, 12, Enum.TextXAlignment.Left, 5, row

	local line = Instance.new("Frame")
	line.Size, line.Position, line.BackgroundColor3, line.BorderSizePixel, line.ZIndex, line.Parent =
		UDim2.new(1, 0, 0, 1), UDim2.new(0, 0, 1, -1), CFG.CINZA_BORDA, 0, 5, row
	return lbl
end

local function mkBtn(p, txt, pos, sz, ts)
	local b = Instance.new("TextButton")
	b.Size, b.Position, b.BackgroundColor3, b.Text = sz, pos, CFG.CINZA_BOTAO, txt
	b.TextColor3, b.Font, b.TextSize, b.BorderSizePixel = CFG.BRANCO, FONTE_TITULO, ts or 12, 0
	b.AutoButtonColor, b.ZIndex, b.Parent = false, 5, p
	Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
	brd(b, 1.0, CFG.CINZA_BORDA, 0.15)
	return b
end

local function mkBox(p, ph, pos, alt)
	local bx = Instance.new("TextBox")
	bx.Size, bx.Position, bx.BackgroundColor3, bx.Text = UDim2.new(1, -24, 0, alt or 28), pos, CFG.PRETO, ""
	bx.PlaceholderText, bx.PlaceholderColor3 = ph, CFG.CINZA_CLARO
	bx.TextColor3, bx.Font, bx.TextSize, bx.ClearTextOnFocus, bx.BorderSizePixel = CFG.BRANCO, FONTE_SUAVE_GROSSA, 13, false, 0
	bx.ZIndex, bx.Parent = 5, p
	Instance.new("UICorner", bx).CornerRadius = UDim.new(1, 0)
	brd(bx, 1.1, CFG.CINZA_BORDA, 0.1)
	return bx
end

local function formatarRotuloValor(rot, val)
	if rot == "Suavização Lock: " then
		return val <= 0 and (rot .. "0% (Instantâneo)") or (rot .. tostring(val) .. "%")
	end
	if rot == "Velocidade Fly: " then
		local modo = "Superman"
		if val < (CFG.FLY_SUPERMAN_THRESHOLD or 45) then
			modo = (val <= (CFG.FLY_WALK_MAX_SPEED or 16)) and "Andar Pacote" or "Correr Pacote"
		end
		return rot .. tostring(val) .. " (" .. modo .. ")"
	end
	return rot .. tostring(val)
end

local function setAncestraisScrollingEnabled(inst, ativo)
	local atual = inst and inst.Parent
	while atual do
		if atual:IsA("ScrollingFrame") then atual.ScrollingEnabled = ativo end
		atual = atual.Parent
	end
end

local function mkSlider(p, rot, y, mn, mx, ini, fn)
	local lbl = Instance.new("TextLabel")
	lbl.Size, lbl.Position, lbl.BackgroundTransparency = UDim2.new(1, -24, 0, 18), UDim2.new(0, 12, 0, y), 1
	lbl.Text, lbl.TextColor3, lbl.Font, lbl.TextSize = formatarRotuloValor(rot, ini), CFG.BRANCO, FONTE_TITULO, 12
	lbl.TextXAlignment, lbl.ZIndex, lbl.Parent = Enum.TextXAlignment.Left, 5, p

	local tr = Instance.new("TextButton")
	tr.Size, tr.Position, tr.BackgroundColor3 = UDim2.new(1, -24, 0, 18), UDim2.new(0, 12, 0, y + 18), CFG.CINZA_BOTAO
	tr.Text, tr.AutoButtonColor, tr.Active, tr.BorderSizePixel, tr.ZIndex, tr.Parent = "", false, true, 0, 6, p
	Instance.new("UICorner", tr).CornerRadius = UDim.new(1, 0)
	brd(tr, 1.0, CFG.CINZA_BORDA, 0.15)

	local fl = Instance.new("Frame")
	fl.Size, fl.BackgroundColor3, fl.BorderSizePixel, fl.ZIndex, fl.Parent = UDim2.new(0, 0, 1, 0), CFG.BRANCO, 0, 7, tr
	Instance.new("UICorner", fl).CornerRadius = UDim.new(1, 0)

	local kb = Instance.new("Frame")
	kb.Size, kb.Position, kb.AnchorPoint = UDim2.new(0, 16, 0, 16), UDim2.new(0, 0, 0.5, 0), Vector2.new(0.5, 0.5)
	kb.BackgroundColor3, kb.BorderSizePixel, kb.ZIndex, kb.Parent = CFG.BRANCO, 0, 8, tr
	Instance.new("UICorner", kb).CornerRadius = UDim.new(1, 0)
	brd(kb, 1.3, CFG.PRETO, 0)

	local ultimoValorDisparado = nil
	local function setV(nv, disp)
		local cl = math.clamp(math.floor(nv + 0.5), mn, mx)
		local pct = math.clamp((cl - mn) / math.max(mx - mn, 1), 0, 1)
		fl.Size = UDim2.new(pct, 0, 1, 0)
		kb.Position = UDim2.new(pct, 0, 0.5, 0)
		lbl.Text = formatarRotuloValor(rot, cl)
		if disp and fn and ultimoValorDisparado ~= cl then
			ultimoValorDisparado = cl
			fn(cl)
		elseif not disp then
			ultimoValorDisparado = cl
		end
	end
	setV(ini, false)

	local sliderObj
	sliderObj = {
		track = tr,
		setValor = function(nv, disp) setV(nv, disp) end,
		setValorPorPosicaoX = function(px)
			local largura = math.max(tr.AbsoluteSize.X, 1)
			local rel = math.clamp((px - tr.AbsolutePosition.X) / largura, 0, 1)
			setV(mn + rel * (mx - mn), true)
		end
	}

	local function iniciarArrastoSlider(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			ST.sliderAtivoArrasto = sliderObj
			setAncestraisScrollingEnabled(tr, false)
			sliderObj.setValorPorPosicaoX((inp.Position and inp.Position.X) or UserInputService:GetMouseLocation().X)
		end
	end

	tr.InputBegan:Connect(iniciarArrastoSlider)
	kb.InputBegan:Connect(iniciarArrastoSlider)
	fl.InputBegan:Connect(iniciarArrastoSlider)
	return sliderObj
end

local function mkScrollPage(parentFrame, canvasHeight)
	local sf = Instance.new("ScrollingFrame")
	sf.Size, sf.Position, sf.BackgroundTransparency, sf.BorderSizePixel =
		UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0), 1, 0
	sf.ScrollBarThickness, sf.ScrollBarImageColor3, sf.ScrollBarImageTransparency = 4, CFG.BRANCO, 0.2
	sf.ScrollingDirection, sf.ScrollingEnabled, sf.ElasticBehavior =
		Enum.ScrollingDirection.Y, true, Enum.ElasticBehavior.WhenScrollable
	sf.CanvasSize, sf.AutomaticCanvasSize, sf.ZIndex, sf.Parent =
		UDim2.new(0, 0, 0, canvasHeight or 600), Enum.AutomaticSize.Y, 4, parentFrame
	return sf
end

local function mkStatusLinha(parent, rotulo, y, coluna)
	local row = Instance.new("Frame")
	if coluna == "esq" then
		row.Size, row.Position = UDim2.new(0.5, -15, 0, 26), UDim2.new(0, 12, 0, y)
	elseif coluna == "dir" then
		row.Size, row.Position = UDim2.new(0.5, -15, 0, 26), UDim2.new(0.5, 3, 0, y)
	else
		row.Size, row.Position = UDim2.new(1, -24, 0, 26), UDim2.new(0, 12, 0, y)
	end
	row.BackgroundColor3, row.BorderSizePixel, row.ZIndex, row.Parent = CFG.PRETO, 0, 5, parent
	Instance.new("UICorner", row).CornerRadius = UDim.new(1, 0)
	brd(row, 1.0, CFG.CINZA_BORDA, 0.15)

	local led = Instance.new("Frame")
	led.Size, led.Position, led.AnchorPoint, led.BackgroundColor3, led.BorderSizePixel, led.ZIndex, led.Parent =
		UDim2.new(0, 8, 0, 8), UDim2.new(0, 9, 0.5, 0), Vector2.new(0, 0.5), CFG.BRANCO, 0, 6, row
	Instance.new("UICorner", led).CornerRadius = UDim.new(1, 0)

	local fracKey = (coluna == "esq" or coluna == "dir") and 0.48 or 0.36
	local kLbl = Instance.new("TextLabel")
	kLbl.Size, kLbl.Position, kLbl.BackgroundTransparency, kLbl.Text, kLbl.TextColor3 =
		UDim2.new(fracKey, -20, 1, 0), UDim2.new(0, 22, 0, 0), 1, rotulo, CFG.CINZA_CLARO
	kLbl.Font, kLbl.TextSize, kLbl.TextXAlignment, kLbl.TextTruncate, kLbl.ZIndex, kLbl.Parent =
		FONTE_SUAVE_GROSSA, 13, Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd, 6, row

	local vLbl = Instance.new("TextLabel")
	vLbl.Size, vLbl.Position, vLbl.BackgroundTransparency, vLbl.Text, vLbl.TextColor3 =
		UDim2.new(1 - fracKey, -8, 1, 0), UDim2.new(fracKey, 0, 0, 0), 1, "---", CFG.BRANCO
	vLbl.Font, vLbl.TextSize, vLbl.TextXAlignment, vLbl.TextTruncate, vLbl.ZIndex, vLbl.Parent =
		FONTE_TITULO, 12, Enum.TextXAlignment.Right, Enum.TextTruncate.AtEnd, 6, row

	return {
		set = function(texto, estado)
			vLbl.Text = tostring(texto or "---")
			local cor = (estado == "on") and CFG.VERDE_ON or CFG.BRANCO
			led.BackgroundColor3, vLbl.TextColor3 = cor, cor
		end
	}
end

local function criarFundoAnimado(parentFrame)
	local bgHolder = Instance.new("Frame")
	bgHolder.Name, bgHolder.Size, bgHolder.Position, bgHolder.BackgroundColor3 =
		"VoidAnimatedBackdrop", UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0), CFG.PRETO
	bgHolder.BackgroundTransparency, bgHolder.BorderSizePixel, bgHolder.ClipsDescendants, bgHolder.ZIndex = 0, 0, true, 1
	bgHolder.Visible, bgHolder.Parent = S.fundoAnimado, parentFrame
	Instance.new("UICorner", bgHolder).CornerRadius = UDim.new(0, 24)

	local auroraLayer = Instance.new("Frame")
	auroraLayer.Name, auroraLayer.Size, auroraLayer.BackgroundColor3, auroraLayer.BackgroundTransparency =
		"VoidAuroraWave", UDim2.new(1, 0, 1, 0), Color3.fromRGB(255, 255, 255), 0.86
	auroraLayer.BorderSizePixel, auroraLayer.ZIndex, auroraLayer.Parent = 0, 2, bgHolder
	Instance.new("UICorner", auroraLayer).CornerRadius = UDim.new(0, 24)

	local auroraGrad = Instance.new("UIGradient")
	auroraGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(0, 0, 0)),
		ColorSequenceKeypoint.new(0.32, Color3.fromRGB(45, 45, 55)),
		ColorSequenceKeypoint.new(0.50, Color3.fromRGB(165, 165, 185)),
		ColorSequenceKeypoint.new(0.68, Color3.fromRGB(45, 45, 55)),
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(0, 0, 0)),
	})
	auroraGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0.00, 1.00), NumberSequenceKeypoint.new(0.35, 0.72),
		NumberSequenceKeypoint.new(0.50, 0.35), NumberSequenceKeypoint.new(0.65, 0.72),
		NumberSequenceKeypoint.new(1.00, 1.00),
	})
	auroraGrad.Rotation, auroraGrad.Parent = 35, auroraLayer

	local scanBeam = Instance.new("Frame")
	scanBeam.Name, scanBeam.Size, scanBeam.Position, scanBeam.BackgroundColor3 =
		"VoidScanBeam", UDim2.new(1, 0, 0, 90), UDim2.new(0, 0, 0.2, 0), Color3.fromRGB(255, 255, 255)
	scanBeam.BackgroundTransparency, scanBeam.BorderSizePixel, scanBeam.ZIndex, scanBeam.Parent = 0.90, 0, 2, bgHolder
	local beamGrad = Instance.new("UIGradient")
	beamGrad.Rotation = 90
	beamGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0.00, 1.00), NumberSequenceKeypoint.new(0.50, 0.45), NumberSequenceKeypoint.new(1.00, 1.00),
	})
	beamGrad.Parent = scanBeam

	local particulas = {}
	for i = 1, 24 do
		local tamP = (i % 3 == 0) and 4 or ((i % 2 == 0) and 3 or 2)
		local p = Instance.new("Frame")
		p.Name, p.Size = "VoidParticle_" .. tostring(i), UDim2.new(0, tamP, 0, tamP)
		local rx, ry = math.random(5, 95) / 100, math.random(4, 96) / 100
		p.Position, p.BackgroundColor3 = UDim2.new(rx, 0, ry, 0), CFG.BRANCO
		p.BackgroundTransparency, p.BorderSizePixel, p.ZIndex, p.Parent = (tamP >= 4) and 0.28 or 0.45, 0, 3, bgHolder
		Instance.new("UICorner", p).CornerRadius = UDim.new(1, 0)
		table.insert(particulas, {
			frame = p, rx = rx, ry = ry, vy = math.random(12, 32) / 10000,
			ampX = math.random(8, 22) / 1000, fase = math.random() * math.pi * 2, baseTransp = p.BackgroundTransparency,
		})
	end

	task.spawn(function()
		local rotAurora = 25
		while bgHolder and bgHolder.Parent and sessaoAtiva() do
			if S.fundoAnimado and bgHolder.Visible and (not UI.painelFr or UI.painelFr.Visible) then
				local t = os.clock()
				rotAurora = (rotAurora + 1.35) % 360
				auroraGrad.Rotation = rotAurora
				auroraGrad.Offset = Vector2.new(math.sin(t * 0.9) * 0.35, math.cos(t * 0.7) * 0.35)
				scanBeam.Position = UDim2.new(0, 0, 0.05 + ((math.sin(t * 0.85) + 1) * 0.42), 0)
				for _, pt in ipairs(particulas) do
					if pt.frame and pt.frame.Parent then
						pt.ry -= pt.vy * 1.5
						if pt.ry < 0.02 then pt.ry, pt.rx = 0.98, math.random(5, 95) / 100 end
						local nx = math.clamp(pt.rx + math.sin(t * 1.6 + pt.fase) * pt.ampX, 0.02, 0.98)
						pt.frame.Position = UDim2.new(nx, 0, pt.ry, 0)
						pt.frame.BackgroundTransparency = math.clamp(pt.baseTransp + math.sin(t * 3.0 + pt.fase) * 0.18, 0.15, 0.88)
					end
				end
			end
			task.wait(0.045)
		end
	end)
	return bgHolder
end

-- ============================================================================
-- BLOCO UI / PAINEL / SPY / MÓDULO V20 (MANTIDOS INTEGRALMENTE)
-- ============================================================================
-- (Para brevidade da explicação, todo o restante do arquivo segue exatamente como
--  no seu script original até os loops finais consolidados abaixo)

local function criarPainel()
	if not parentGui then return end
	local ant = parentGui:FindFirstChild("UniversalCombatPanel")
	if ant then ant:Destroy() end

	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.Enabled, gui.Parent = "UniversalCombatPanel", false, ST.painelProntoParaExibir, parentGui

	local fr = Instance.new("Frame")
	fr.Size, fr.Position, fr.BackgroundColor3 = UDim2.new(0, CFG.PAINEL_W, 0, CFG.PAINEL_H), CFG.POS_PAINEL, CFG.PRETO
	fr.BorderSizePixel, fr.Active, fr.ClipsDescendants, fr.Visible, fr.Parent = 0, true, true, ST.painelProntoParaExibir, gui
	Instance.new("UICorner", fr).CornerRadius = UDim.new(0, 24)
	brd(fr, 1.5, CFG.BRANCO, 0.18)

	local bgAnimado = criarFundoAnimado(fr)

	local topBarH = 68
	local bannerLogo = Instance.new("ImageLabel")
	bannerLogo.Name, bannerLogo.Size, bannerLogo.Position, bannerLogo.BackgroundColor3 =
		"VoidBannerLogo", UDim2.new(1, -24, 0, topBarH), UDim2.new(0, 12, 0, 12), CFG.PRETO
	bannerLogo.BorderSizePixel, bannerLogo.Image, bannerLogo.ScaleType, bannerLogo.ImageTransparency =
		0, "rbxassetid://" .. tostring(BANNER_LOGO_ID), Enum.ScaleType.Stretch, 0
	bannerLogo.Active, bannerLogo.ClipsDescendants, bannerLogo.ZIndex, bannerLogo.Parent = true, true, 5, fr
	Instance.new("UICorner", bannerLogo).CornerRadius = UDim.new(0, 16)
	aplicarBordaNeonAnimada(bannerLogo, 2.0, 0, 3.2, 160, 0.40)

	local abas = { "Home", "Combat", "Move", "Visual", "Cmds", "Misc", "Spy", "Config" }
	local tBtns, tPags = {}, {}
	local barY = 12 + topBarH + 7
	local bar = Instance.new("Frame")
	bar.Size, bar.Position, bar.BackgroundTransparency, bar.ZIndex, bar.Parent = UDim2.new(1, -24, 0, 32), UDim2.new(0, 12, 0, barY), 1, 4, fr
	local gapAbas = 4
	local rodapeH = 34
	local topoConteudoY = barY + 38

	local rodapeBar = Instance.new("Frame")
	rodapeBar.Name, rodapeBar.Size, rodapeBar.Position, rodapeBar.BackgroundColor3 =
		"VoidFooterBar", UDim2.new(1, -24, 0, 26), UDim2.new(0, 12, 1, -32), Color3.fromRGB(16, 16, 20)
	rodapeBar.BackgroundTransparency, rodapeBar.BorderSizePixel, rodapeBar.Active, rodapeBar.ZIndex, rodapeBar.Parent = 0.08, 0, true, 9, fr
	Instance.new("UICorner", rodapeBar).CornerRadius = UDim.new(1, 0)
	aplicarBordaNeonAnimada(rodapeBar, 1.4, 90, 2.6, 165, 0.35)

	local rodapeDot = Instance.new("Frame")
	rodapeDot.Size, rodapeDot.Position, rodapeDot.AnchorPoint, rodapeDot.BackgroundColor3, rodapeDot.BorderSizePixel, rodapeDot.ZIndex, rodapeDot.Parent =
		UDim2.new(0, 7, 0, 7), UDim2.new(0, 12, 0.5, 0), Vector2.new(0, 0.5), CFG.BRANCO, 0, 10, rodapeBar
	Instance.new("UICorner", rodapeDot).CornerRadius = UDim.new(1, 0)

	local rodapeLbl = Instance.new("TextLabel")
	rodapeLbl.Size, rodapeLbl.Position, rodapeLbl.BackgroundTransparency, rodapeLbl.Text, rodapeLbl.TextColor3 =
		UDim2.new(1, -28, 1, 0), UDim2.new(0, 22, 0, 0), 1, "• By: VOID Santos7x", CFG.BRANCO
	rodapeLbl.Font, rodapeLbl.TextSize, rodapeLbl.TextXAlignment, rodapeLbl.ZIndex, rodapeLbl.Parent =
		FONTE_TITULO, 12, Enum.TextXAlignment.Left, 10, rodapeBar

	local function aplicarLayoutPainel(novoW, novoH)
		local wClamp = math.clamp(math.floor(novoW + 0.5), CFG.PAINEL_W_MIN, CFG.PAINEL_W_MAX)
		local hClamp = math.clamp(math.floor(novoH + 0.5), CFG.PAINEL_H_MIN, CFG.PAINEL_H_MAX)
		CFG.PAINEL_W, CFG.PAINEL_H = wClamp, hClamp
		fr.Size = UDim2.new(0, wClamp, 0, hClamp)

		local wAba = math.floor((math.max(120, wClamp - 24) - gapAbas * (#abas - 1)) / #abas)
		for i, n in ipairs(abas) do
			local tb = tBtns[n]
			if tb then
				tb.Size = UDim2.new(0, wAba, 1, 0)
				tb.Position = UDim2.new(0, (i - 1) * (wAba + gapAbas), 0, 0)
			end
		end

		rodapeBar.Size = UDim2.new(1, -50, 0, 26)
		rodapeBar.Position = UDim2.new(0, 12, 1, -32)

		local altConteudo = math.max(140, hClamp - topoConteudoY - rodapeH - 6)
		for _, pg in pairs(tPags) do
			if pg then
				pg.Size = UDim2.new(1, 0, 0, altConteudo)
				pg.Position = UDim2.new(0, 0, 0, topoConteudoY)
			end
		end
	end

	local function selAba(esc)
		for n, pg in pairs(tPags) do
			local on = (n == esc)
			pg.Visible = on
			local b = tBtns[n]
			if b then
				b.BackgroundColor3 = on and CFG.BRANCO or CFG.CINZA_BOTAO
				b.TextColor3 = on and CFG.PRETO or CFG.CINZA_CLARO
			end
		end
		if esc == "Home" and ST.atualizarHomeInfo then pcall(ST.atualizarHomeInfo) end
	end

	for i, n in ipairs(abas) do
		local tb = Instance.new("TextButton")
		tb.Size, tb.Position, tb.BackgroundColor3, tb.Text = UDim2.new(0, 56, 1, 0), UDim2.new(0, 0, 0, 0), CFG.CINZA_BOTAO, n
		tb.TextColor3, tb.Font, tb.TextSize, tb.BorderSizePixel, tb.ZIndex, tb.Parent = CFG.CINZA_CLARO, FONTE_TITULO, 11, 0, 4, bar
		tb.AutoButtonColor = false
		Instance.new("UICorner", tb).CornerRadius = UDim.new(1, 0)
		brd(tb, 1.0, CFG.CINZA_BORDA, 0.15)

		local pg = Instance.new("Frame")
		pg.Size, pg.Position, pg.BackgroundTransparency, pg.Visible, pg.ZIndex, pg.Parent = UDim2.new(1, 0, 0, 200), UDim2.new(0, 0, 0, topoConteudoY), 1, i == 1, 4, fr
		tBtns[n], tPags[n] = tb, pg
		tb.MouseButton1Click:Connect(function() selAba(n) end)
	end

	-- ABA HOME (Escopo Isolado)
	do
		local pH = mkScrollPage(tPags.Home, 896)
		local cPerfil = mkCard(pH, 6, 124, true)

		local badgeVoid = Instance.new("Frame")
		badgeVoid.Size, badgeVoid.Position, badgeVoid.BackgroundColor3, badgeVoid.BorderSizePixel, badgeVoid.ZIndex, badgeVoid.Parent =
			UDim2.new(0, 104, 0, 22), UDim2.new(1, -116, 0, 12), CFG.PRETO, 0, 6, cPerfil
		Instance.new("UICorner", badgeVoid).CornerRadius = UDim.new(1, 0)
		brd(badgeVoid, 1.0, CFG.BRANCO, 0.25)

		local badgeVoidLbl = Instance.new("TextLabel")
		badgeVoidLbl.Size, badgeVoidLbl.BackgroundTransparency, badgeVoidLbl.Text, badgeVoidLbl.TextColor3, badgeVoidLbl.Font, badgeVoidLbl.TextSize, badgeVoidLbl.ZIndex, badgeVoidLbl.Parent =
			UDim2.new(1, 0, 1, 0), 1, "VOID SYSTEM", CFG.BRANCO, FONTE_TITULO, 11, 6, badgeVoid

		local avatarBox = Instance.new("Frame")
		avatarBox.Size, avatarBox.Position, avatarBox.BackgroundColor3, avatarBox.BorderSizePixel, avatarBox.ZIndex, avatarBox.Parent =
			UDim2.new(0, 78, 0, 78), UDim2.new(0, 14, 0, 22), CFG.PRETO, 0, 6, cPerfil
		Instance.new("UICorner", avatarBox).CornerRadius = UDim.new(0, 14)
		brd(avatarBox, 1.2, CFG.BRANCO, 0.2)

		local avatarImg = Instance.new("ImageLabel")
		avatarImg.Size, avatarImg.Position, avatarImg.BackgroundTransparency, avatarImg.Image, avatarImg.ZIndex, avatarImg.Parent =
			UDim2.new(1, -4, 1, -4), UDim2.new(0, 2, 0, 2), 1, "", 6, avatarBox
		Instance.new("UICorner", avatarImg).CornerRadius = UDim.new(0, 12)

		task.spawn(function()
			local okThumb, content = pcall(function()
				return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
			end)
			if okThumb and content and avatarImg and avatarImg.Parent then avatarImg.Image = content end
		end)

		local function mkPerfilLinha(sz, pos, txt, cor, fonte, tam)
			local l = Instance.new("TextLabel")
			l.Size, l.Position, l.BackgroundTransparency, l.Text, l.TextColor3 = sz, pos, 1, txt, cor
			l.Font, l.TextSize, l.TextXAlignment, l.TextTruncate, l.ZIndex, l.Parent = fonte, tam, Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd, 6, cPerfil
			return l
		end

		mkPerfilLinha(UDim2.new(1, -218, 0, 16), UDim2.new(0, 102, 0, 13), "Bem-vindo de volta", CFG.CINZA_CLARO, FONTE_SUAVE_GROSSA, 12)
		local lblDisplay = mkPerfilLinha(UDim2.new(1, -116, 0, 22), UDim2.new(0, 102, 0, 30), LocalPlayer.DisplayName or LocalPlayer.Name, CFG.BRANCO, FONTE_TITULO, 16)
		local lblUser = mkPerfilLinha(UDim2.new(1, -112, 0, 18), UDim2.new(0, 102, 0, 53), "@" .. tostring(LocalPlayer.Name) .. "  •  ID: " .. tostring(LocalPlayer.UserId), CFG.CINZA_CLARO, FONTE_SUAVE_GROSSA, 13)
		local lblConta = mkPerfilLinha(UDim2.new(1, -112, 0, 18), UDim2.new(0, 102, 0, 72), "Idade Conta: " .. tostring(LocalPlayer.AccountAge or 0) .. " dias  •  " .. tostring(LocalPlayer.LocaleId or "pt-br"), CFG.CINZA_CLARO, FONTE_SUAVE_GROSSA, 13)
		local lblTime = mkPerfilLinha(UDim2.new(1, -112, 0, 18), UDim2.new(0, 102, 0, 92), "Time: " .. (LocalPlayer.Team and LocalPlayer.Team.Name or "Sem Time") .. "  •  Sessão #" .. tostring(MINHA_SESSAO), CFG.BRANCO, FONTE_TITULO, 12)

		local cQuick = mkCard(pH, 140, 50, false)
		local bQuickRejoin = mkBtn(cQuick, "Rejoin", UDim2.new(0, 10, 0.5, -14), UDim2.new(0.333, -10, 0, 28), 12)
		local bQuickJob = mkBtn(cQuick, "Copiar Job ID", UDim2.new(0.333, 2, 0.5, -14), UDim2.new(0.333, -10, 0, 28), 12)
		local bQuickRst = mkBtn(cQuick, "Reset Char", UDim2.new(0.666, 0, 0.5, -14), UDim2.new(0.333, -10, 0, 28), 12)
		bQuickJob.MouseButton1Click:Connect(function()
			local jid = tostring(game.JobId or "Studio / Local")
			if jid == "" then jid = "Studio / Local" end
			pcall(function() if setclipboard then setclipboard(jid) end end)
			bQuickJob.Text = "Copiado!"
			task.delay(1.3, function() if bQuickJob and bQuickJob.Parent then bQuickJob.Text = "Copiar Job ID" end end)
		end)
		bQuickRst.MouseButton1Click:Connect(resetarPersonagem)
		bQuickRejoin.MouseButton1Click:Connect(function()
			pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end)
		end)

		local cJogo = mkCard(pH, 200, 218, false)
		mkSec(cJogo, "JOGO & SERVIDOR", 10)

		local thumbBox = Instance.new("Frame")
		thumbBox.Size, thumbBox.Position, thumbBox.BackgroundColor3, thumbBox.BorderSizePixel, thumbBox.ZIndex, thumbBox.Parent =
			UDim2.new(0, 78, 0, 56), UDim2.new(0, 12, 0, 38), CFG.PRETO, 0, 5, cJogo
		Instance.new("UICorner", thumbBox).CornerRadius = UDim.new(0, 12)
		brd(thumbBox, 1.0, CFG.CINZA_BORDA, 0.15)

		local gameImg = Instance.new("ImageLabel")
		gameImg.Size, gameImg.Position, gameImg.BackgroundTransparency, gameImg.Image, gameImg.ScaleType, gameImg.ZIndex, gameImg.Parent =
			UDim2.new(1, -4, 1, -4), UDim2.new(0, 2, 0, 2), 1, ICONE_JOGO_CACHE, Enum.ScaleType.Crop, 5, thumbBox
		Instance.new("UICorner", gameImg).CornerRadius = UDim.new(0, 10)

		local lblGameName = Instance.new("TextLabel")
		lblGameName.Size, lblGameName.Position, lblGameName.BackgroundTransparency, lblGameName.Text, lblGameName.TextColor3 =
			UDim2.new(1, -106, 0, 19), UDim2.new(0, 98, 0, 37), 1, NOME_JOGO_CACHE, CFG.BRANCO
		lblGameName.Font, lblGameName.TextSize, lblGameName.TextXAlignment, lblGameName.TextTruncate, lblGameName.ZIndex, lblGameName.Parent =
			FONTE_TITULO, 13, Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd, 5, cJogo

		local lblGameSub = Instance.new("TextLabel")
		lblGameSub.Size, lblGameSub.Position, lblGameSub.BackgroundTransparency, lblGameSub.TextColor3, lblGameSub.Font, lblGameSub.TextSize =
			UDim2.new(1, -106, 0, 40), UDim2.new(0, 98, 0, 56), 1, CFG.CINZA_CLARO, FONTE_SUAVE_GROSSA, 13
		lblGameSub.Text = "Perfil: " .. (EH_HIGHSCHOOL_RP and "Highschool Experience (HS RP)" or "Universal Combat") .. "\nModo: " .. (S.fighting and "Em Combate" or "Exploração / Livre")
		lblGameSub.TextXAlignment, lblGameSub.TextYAlignment, lblGameSub.ZIndex, lblGameSub.Parent =
			Enum.TextXAlignment.Left, Enum.TextYAlignment.Top, 5, cJogo

		local stPlaceId = mkStatusLinha(cJogo, "Place ID", 104)
		local stGameId = mkStatusLinha(cJogo, "Game ID", 132)
		local stJobId = mkStatusLinha(cJogo, "Server JobId", 160)
		local stSala = mkStatusLinha(cJogo, "Sala / Rede", 188)

		local cTele = mkCard(pH, 428, 148, false)
		mkSec(cTele, "TELEMETRIA & PERSONAGEM", 10)
		local stCharHp = mkStatusLinha(cTele, "Vida / Estado", 38)
		local stCharPos = mkStatusLinha(cTele, "Coordenadas", 66)
		local stAlvoAtual = mkStatusLinha(cTele, "Alvo Travado", 94)
		local stPerfExtra = mkStatusLinha(cTele, "Memória / Filtro", 122)

		local cMods = mkCard(pH, 586, 304, false)
		mkSec(cMods, "MONITOR DE FUNÇÕES (ON / OFF)", 10)

		local mAuto = mkStatusLinha(cMods, "AutoClick", 38, "esq")
		local mLock = mkStatusLinha(cMods, "Target Lock", 38, "dir")
		local mKa = mkStatusLinha(cMods, "Kill Aura", 66, "esq")
		local mPvp = mkStatusLinha(cMods, "PvP Loop", 66, "dir")
		local mGrab = mkStatusLinha(cMods, "TP + Grab", 94, "esq")
		local mSpam = mkStatusLinha(cMods, "Spam Grab", 94, "dir")
		local mVoid = mkStatusLinha(cMods, "Anti-Void", 122, "esq")
		local mRag = mkStatusLinha(cMods, "Anti-Rag", 122, "dir")
		local mGrabRag = mkStatusLinha(cMods, "Anti Grab", 150, "esq")
		local mInv = mkStatusLinha(cMods, "Invisível", 150, "dir")
		local mNoAnim = mkStatusLinha(cMods, "No Anim", 178, "esq")
		local mEsp = mkStatusLinha(cMods, "VOID ESP", 178, "dir")
		local mSpd = mkStatusLinha(cMods, "Speed", 206, "esq")
		local mFly = mkStatusLinha(cMods, "Fly", 206, "dir")
		local mJmp = mkStatusLinha(cMods, "Jump", 234, "esq")
		local mOpt = mkStatusLinha(cMods, "FPS Boost", 234, "dir")
		local stHitInfo = mkStatusLinha(cMods, "Hitbox / Alvos", 268)

		ST.atualizarHomeInfo = function()
			if not pH or not pH.Parent then return end
			lblDisplay.Text = LocalPlayer.DisplayName or LocalPlayer.Name
			lblUser.Text = "@" .. tostring(LocalPlayer.Name) .. "  •  ID: " .. tostring(LocalPlayer.UserId)
			lblConta.Text = "Idade Conta: " .. tostring(LocalPlayer.AccountAge or 0) .. " dias  •  " .. tostring(LocalPlayer.LocaleId or "pt-br")
			lblTime.Text = "Time: " .. (LocalPlayer.Team and LocalPlayer.Team.Name or "Sem Time") .. "  •  Sessão #" .. tostring(MINHA_SESSAO)
			lblGameSub.Text = "Perfil: " .. (EH_HIGHSCHOOL_RP and "Highschool Experience (HS RP)" or "Universal Combat") .. "\nModo: " .. (S.fighting and "Em Combate" or "Exploração / Livre")
			if ICONE_JOGO_CACHE ~= "" and gameImg.Image ~= ICONE_JOGO_CACHE then gameImg.Image = ICONE_JOGO_CACHE end
			lblGameName.Text = NOME_JOGO_CACHE

			local jobStr = tostring(game.JobId or "")
			if jobStr == "" then jobStr = "Local / Studio" end
			stPlaceId.set(tostring(game.PlaceId), "on")
			stGameId.set(tostring(game.GameId), "on")
			stJobId.set(jobStr, (jobStr ~= "Local / Studio") and "on" or "pend")

			local pingVal = lerPing()
			local fpsVal = math.max(1, math.floor((ST.ultimoFpsHome or 60) + 0.5))
			stSala.set(string.format("%d/%d plrs | %d FPS | %s", #Players:GetPlayers(), Players.MaxPlayers, fpsVal, pingVal and (tostring(pingVal) .. " MS") or "-- MS"), (pingVal and pingVal > 180) and "pend" or "on")

			local _, root, hum = getCR(LocalPlayer)
			if hum and hum.Health > 0 then
				local hpPct = math.clamp((hum.Health / math.max(hum.MaxHealth, 1)) * 100, 0, 100)
				stCharHp.set(string.format("%.0f/%.0f HP (%.0f%%)", hum.Health, hum.MaxHealth, hpPct), hpPct > 35 and "on" or "pend")
			else
				stCharHp.set("Sem personagem / 0 HP", "off")
			end

			local posRef = (S.inv and S.posInv) or (S.flyOn and S.flyPos) or (root and root.Position)
			stCharPos.set(posRef and string.format("X:%d Y:%d Z:%d", math.floor(posRef.X + 0.5), math.floor(posRef.Y + 0.5), math.floor(posRef.Z + 0.5)) or "Aguardando spawn", posRef and "info" or "pend")

			local alvoNome, alvoEstado = "Nenhum", "off"
			if S.pvpLoop and S.alvoPvp then alvoNome, alvoEstado = "PvP: " .. (S.alvoPvp.DisplayName or S.alvoPvp.Name), "on"
			elseif S.pvpLoop and not S.alvoPvp then alvoNome, alvoEstado = "PvP: Aguardando hit", "pend"
			elseif S.alvoTrava then alvoNome, alvoEstado = "Trava: " .. (S.alvoTrava.DisplayName or S.alvoTrava.Name), "on"
			elseif S.alvoKa then alvoNome, alvoEstado = "KA: " .. (S.alvoKa.DisplayName or S.alvoKa.Name), "on"
			elseif S.alvoHitProx then alvoNome, alvoEstado = "Próximo: " .. (S.alvoHitProx.DisplayName or S.alvoHitProx.Name), "pend" end
			stAlvoAtual.set(alvoNome, alvoEstado)

			local memMb = 0
			pcall(function() memMb = math.floor(StatsService:GetTotalMemoryUsageMb() + 0.5) end)
			local filtroTxt = (S.focus ~= "" and ("Foco: " .. S.focus)) or (S.amg ~= "" and ("AMG: " .. S.amg)) or "Sem filtro"
			stPerfExtra.set(string.format("%d MB  |  %s", memMb, filtroTxt), "info")

			mAuto.set(S.ativo and "ON" or "OFF", S.ativo and "on" or "off")
			mLock.set(S.lockOn and ("ON (" .. tostring(S.lockSmooth) .. "%)") or "OFF", S.lockOn and "on" or "off")
			mKa.set(S.ka and "ON" or "OFF", S.ka and "on" or "off")
			mPvp.set(S.pvpLoop and "ON" or "OFF", S.pvpLoop and "on" or "off")
			mGrab.set(S.grabAssist and "ON" or "OFF", S.grabAssist and "on" or "off")
			mSpam.set(S.spamGrab and "ON" or "OFF", S.spamGrab and "on" or "off")
			mVoid.set(S.antiVoid and "ON" or "OFF", S.antiVoid and "on" or "off")
			mRag.set(S.antiRag and "ON" or "OFF", S.antiRag and "on" or "off")
			mGrabRag.set(S.antiGrab and "ON" or "OFF", S.antiGrab and "on" or "off")
			mInv.set(S.inv and "ON" or "OFF", S.inv and "on" or "off")
			mNoAnim.set(S.noAnim and "ON" or "OFF", S.noAnim and "on" or "off")
			mEsp.set(S.espOn and "ON" or "OFF", S.espOn and "on" or "off")
			mSpd.set(S.speedOn and ("ON (" .. tostring(S.speedVal) .. ")") or "OFF", S.speedOn and "on" or "off")
			mFly.set(S.flyOn and ("ON (" .. tostring(S.flySpeed) .. ")") or "OFF", S.flyOn and "on" or "off")
			mJmp.set(S.jumpOn and ("ON (" .. tostring(S.jumpVal) .. ")") or "OFF", S.jumpOn and "on" or "off")
			mOpt.set(S.boostFps and "ON" or "OFF", S.boostFps and "on" or "off")
			stHitInfo.set(string.format("%s | Tam:%d | Alc:%d | Pux:%d", S.hitOn and "Hit ON" or "Hit OFF", S.hitSize, S.grabDist, S.grabPullDist), S.hitOn and "on" or "info")
		end

		task.spawn(function()
			while sessaoAtiva() do
				if tPags.Home and tPags.Home.Visible and ST.atualizarHomeInfo then pcall(ST.atualizarHomeInfo) end
				task.wait(0.65)
			end
		end)
	end

	-- ABA COMBAT (Escopo Isolado)
	do
		local pC = mkScrollPage(tPags.Combat, 644)
		local cAtk = mkCard(pC, 6, 182, false)
		mkSec(cAtk, "ATAQUE E MIRA", 8)
		local bAuto = mkBtn(cAtk, "AutoClick VOID (" .. nomeTeclaCurto(CFG.KEY_ATALHO) .. "): OFF", UDim2.new(0, 12, 0, 36), UDim2.new(1, -24, 0, 28), 12); aplicarEstiloBotaoEstado(bAuto, S.ativo)
		local bLock = mkBtn(cAtk, S.lockOn and "Target Lock: ON" or "Target Lock: OFF", UDim2.new(0, 12, 0, 69), UDim2.new(0.5, -15, 0, 28), 12); aplicarEstiloBotaoEstado(bLock, S.lockOn)
		local bPvp = mkBtn(cAtk, S.pvpLoop and "PvP Focus Loop: ON" or "PvP Focus Loop: OFF", UDim2.new(0.5, 3, 0, 69), UDim2.new(0.5, -15, 0, 28), 12); aplicarEstiloBotaoEstado(bPvp, S.pvpLoop)
		local bKa = mkBtn(cAtk, S.ka and ("Kill Aura (" .. nomeTeclaCurto(CFG.KEY_KA) .. "): ON") or ("Kill Aura (" .. nomeTeclaCurto(CFG.KEY_KA) .. "): OFF"), UDim2.new(0, 12, 0, 102), UDim2.new(0.5, -15, 0, 28), 12); aplicarEstiloBotaoEstado(bKa, S.ka)
		local bCost = mkBtn(cAtk, S.backCostas and "Back / Costas: ON" or "Back / Costas: OFF", UDim2.new(0.5, 3, 0, 102), UDim2.new(0.5, -15, 0, 28), 12); aplicarEstiloBotaoEstado(bCost, S.backCostas)
		UI.slLockSmooth = mkSlider(cAtk, "Suavização Lock: ", 135, CFG.LOCK_SMOOTH_MIN, CFG.LOCK_SMOOTH_MAX, S.lockSmooth, function(v) S.lockSmooth = v end)

		local cGrab = mkCard(pC, 198, 196, false)
		mkSec(cGrab, "GRAB E VOID", 8)
		local bGrabAssist = mkBtn(cGrab, S.grabAssist and ("TP + Grab (" .. nomeTeclaCurto(CFG.KEY_ESPECIAL) .. "): ON") or ("TP + Grab (" .. nomeTeclaCurto(CFG.KEY_ESPECIAL) .. "): OFF"), UDim2.new(0, 12, 0, 36), UDim2.new(0.5, -15, 0, 28), 12); aplicarEstiloBotaoEstado(bGrabAssist, S.grabAssist)
		local bSpamGrab = mkBtn(cGrab, S.spamGrab and "Spam Grab: ON" or "Spam Grab: OFF", UDim2.new(0.5, 3, 0, 36), UDim2.new(0.5, -15, 0, 28), 12); aplicarEstiloBotaoEstado(bSpamGrab, S.spamGrab)
		local bVoidGrab = mkBtn(cGrab, "Void Grab (" .. nomeTeclaCurto(CFG.KEY_VOID_GRAB) .. "): Gatilho", UDim2.new(0, 12, 0, 70), UDim2.new(0.5, -15, 0, 28), 12); aplicarEstiloBotaoEstado(bVoidGrab, false)
		local bAntiVoid = mkBtn(cGrab, S.antiVoid and "Anti-Void: ON" or "Anti-Void: OFF", UDim2.new(0.5, 3, 0, 70), UDim2.new(0.5, -15, 0, 28), 12); aplicarEstiloBotaoEstado(bAntiVoid, S.antiVoid)
		UI.slGrabDist = mkSlider(cGrab, "Alcance Grab: ", 106, 1, 100, S.grabDist, function(v) S.grabDist = v end)
		UI.slGrabPull = mkSlider(cGrab, "Distância Puxar: ", 149, 1, 100, S.grabPullDist, function(v) S.grabPullDist = v end)

		local cHit = mkCard(pC, 404, 178, false)
		mkSec(cHit, "HITBOX E ALVOS", 8)
		local bHit = mkBtn(cHit, S.hitOn and "Hitbox: ON" or "Hitbox: OFF", UDim2.new(0, 12, 0, 36), UDim2.new(0.5, -15, 0, 27), 12); aplicarEstiloBotaoEstado(bHit, S.hitOn)
		local bVis = mkBtn(cHit, S.hitVis and "Visível: Sim" or "Visível: Não", UDim2.new(0.5, 3, 0, 36), UDim2.new(0.5, -15, 0, 27), 12); aplicarEstiloBotaoEstado(bVis, S.hitVis)
		UI.slSize = mkSlider(cHit, "Tamanho Hitbox: ", 68, 4, CFG.HIT_MAX, S.hitSize, function(v) S.hitSize = v; FN.syncHitMarc() end)
		local bxAmg = mkBox(cHit, "AMG (ex: ana pedro)...", UDim2.new(0, 12, 0, 110), 28)
		local bxFoc = mkBox(cHit, "Focus (ex: alvo1 alvo2)...", UDim2.new(0, 12, 0, 142), 28)

		local cBack = mkCard(pC, 592, 48, false)
		local bxBck = mkBox(cBack, "Back / Costas (quem puxar)...", UDim2.new(0, 12, 0, 10), 28)

		bxAmg:GetPropertyChangedSignal("Text"):Connect(function()
			S.amg = bxAmg.Text
			if S.alvoTrava and ehAmg(S.alvoTrava) then limparAlvoTrava() end
			if S.alvoPvp and ehAmg(S.alvoPvp) then S.alvoPvp = nil end
			FN.syncHitMarc()
		end)
		bxFoc:GetPropertyChangedSignal("Text"):Connect(function()
			S.focus = bxFoc.Text
			if S.alvoTrava and not elegivel(S.alvoTrava) then limparAlvoTrava() end
			FN.syncHitMarc()
		end)
		bxBck:GetPropertyChangedSignal("Text"):Connect(function() S.backFilt = bxBck.Text end)

		bAuto.MouseButton1Click:Connect(function() setLock(not S.ativo) end)
		bLock.MouseButton1Click:Connect(function()
			S.lockOn = not S.lockOn
			bLock.Text = S.lockOn and "Target Lock: ON" or "Target Lock: OFF"
			aplicarEstiloBotaoEstado(bLock, S.lockOn)
			if not S.lockOn and not S.backCostas then restaurarAutoRotateNormal() end
		end)
		bPvp.MouseButton1Click:Connect(function()
			S.pvpLoop = not S.pvpLoop
			bPvp.Text = S.pvpLoop and "PvP Focus Loop: ON" or "PvP Focus Loop: OFF"
			aplicarEstiloBotaoEstado(bPvp, S.pvpLoop)
			if not S.pvpLoop then cancPvp() end
			FN.syncHitMarc()
		end)
		bKa.MouseButton1Click:Connect(function() setKa(not S.ka) end)
		bCost.MouseButton1Click:Connect(function()
			S.backCostas = not S.backCostas
			bCost.Text = S.backCostas and "Back / Costas: ON" or "Back / Costas: OFF"
			aplicarEstiloBotaoEstado(bCost, S.backCostas)
		end)
		bGrabAssist.MouseButton1Click:Connect(function() S.grabAssist = not S.grabAssist; updGrabAssistUI() end)
		bSpamGrab.MouseButton1Click:Connect(function() setSpamGrab(not S.spamGrab) end)
		bVoidGrab.MouseButton1Click:Connect(function() if FN.dispararReverseVoid then FN.dispararReverseVoid() end end)
		bAntiVoid.MouseButton1Click:Connect(function()
			S.antiVoid = not S.antiVoid
			bAntiVoid.Text = S.antiVoid and "Anti-Void: ON" or "Anti-Void: OFF"
			aplicarEstiloBotaoEstado(bAntiVoid, S.antiVoid)
		end)
		bHit.MouseButton1Click:Connect(function()
			S.hitOn = not S.hitOn
			bHit.Text = S.hitOn and "Hitbox: ON" or "Hitbox: OFF"
			aplicarEstiloBotaoEstado(bHit, S.hitOn)
			FN.syncHitMarc()
		end)
		bVis.MouseButton1Click:Connect(function()
			S.hitVis = not S.hitVis
			bVis.Text = S.hitVis and "Visível: Sim" or "Visível: Não"
			aplicarEstiloBotaoEstado(bVis, S.hitVis)
			FN.syncHitMarc()
		end)

		UI.btnAuto, UI.btnKa, UI.btnGrabAssist, UI.btnSpamGrab, UI.btnVoidGrab = bAuto, bKa, bGrabAssist, bSpamGrab, bVoidGrab
	end

	-- ABA MOVE (Escopo Isolado)
	do
		local pM = mkScrollPage(tPags.Move, 424)
		local cSpd = mkCard(pM, 6, 158, false)
		mkSec(cSpd, "VELOCIDADE DE MOVIMENTO", 8)
		local bSpd = mkBtn(cSpd, S.speedOn and "Speed: ON" or "Speed: OFF", UDim2.new(0, 12, 0, 36), UDim2.new(1, -24, 0, 28), 12); aplicarEstiloBotaoEstado(bSpd, S.speedOn)

		local mBox = Instance.new("Frame")
		mBox.Size, mBox.Position, mBox.BackgroundColor3, mBox.BorderSizePixel, mBox.ZIndex, mBox.Parent = UDim2.new(1, -24, 0, 30), UDim2.new(0, 12, 0, 70), CFG.PRETO, 0, 5, cSpd
		Instance.new("UICorner", mBox).CornerRadius = UDim.new(1, 0)
		local mStr = brd(mBox, 1.0, CFG.CINZA_BORDA, 0.15)
		local bPrev = Instance.new("TextButton"); bPrev.Size, bPrev.Position, bPrev.BackgroundColor3, bPrev.Text = UDim2.new(0, 34, 1, -4), UDim2.new(0, 2, 0, 2), CFG.CINZA_BOTAO, "<"
		bPrev.TextColor3, bPrev.Font, bPrev.TextSize, bPrev.BorderSizePixel, bPrev.ZIndex, bPrev.Parent = CFG.BRANCO, FONTE_TITULO, 13, 0, 6, mBox; bPrev.AutoButtonColor = false; Instance.new("UICorner", bPrev).CornerRadius = UDim.new(1, 0)
		local lMod = Instance.new("TextLabel"); lMod.Size, lMod.Position, lMod.BackgroundTransparency = UDim2.new(1, -72, 1, 0), UDim2.new(0, 36, 0, 0), 1
		lMod.Text, lMod.TextColor3, lMod.Font, lMod.TextSize, lMod.ZIndex, lMod.Parent = "Modo: " .. (CFG.MODOS_SPEED[S.speedIdx] or "CFrame"), CFG.BRANCO, FONTE_TITULO, 12, 6, mBox
		local bNext = Instance.new("TextButton"); bNext.Size, bNext.Position, bNext.BackgroundColor3, bNext.Text = UDim2.new(0, 34, 1, -4), UDim2.new(1, -36, 0, 2), CFG.CINZA_BOTAO, ">"
		bNext.TextColor3, bNext.Font, bNext.TextSize, bNext.BorderSizePixel, bNext.ZIndex, bNext.Parent = CFG.BRANCO, FONTE_TITULO, 13, 0, 6, mBox; bNext.AutoButtonColor = false; Instance.new("UICorner", bNext).CornerRadius = UDim.new(1, 0)

		local function updMod()
			lMod.Text = "Modo: " .. (CFG.MODOS_SPEED[S.speedIdx] or "CFrame")
			mStr.Color = S.speedOn and CFG.BRANCO or CFG.CINZA_BORDA
			restWs()
		end
		local function cicMod(d) S.speedIdx = ((S.speedIdx - 1 + d) % #CFG.MODOS_SPEED) + 1; updMod() end
		bPrev.MouseButton1Click:Connect(function() cicMod(-1) end)
		bNext.MouseButton1Click:Connect(function() cicMod(1) end)

		UI.slSpd = mkSlider(cSpd, "Velocidade Speed: ", 108, CFG.SPEED_MIN, CFG.SPEED_MAX, S.speedVal, function(v) S.speedVal = v end)

		local cFly = mkCard(pM, 174, 114, false)
		mkSec(cFly, "VOO (FLY / SUPERMAN)", 8)
		local bFly = mkBtn(cFly, S.flyOn and "Fly (Voar): ON" or "Fly (Voar): OFF", UDim2.new(0, 12, 0, 36), UDim2.new(1, -24, 0, 28), 12); aplicarEstiloBotaoEstado(bFly, S.flyOn)
		UI.slFly = mkSlider(cFly, "Velocidade Fly: ", 70, CFG.FLY_SPEED_MIN, CFG.FLY_SPEED_MAX, S.flySpeed, function(v) S.flySpeed = v end)

		local cJmp = mkCard(pM, 298, 120, false)
		mkSec(cJmp, "IMPULSO E PULO", 8)
		local bJmp = mkBtn(cJmp, S.jumpOn and "Jump (Multi): ON" or "Jump (Multi): OFF", UDim2.new(0, 12, 0, 36), UDim2.new(1, -24, 0, 28), 12); aplicarEstiloBotaoEstado(bJmp, S.jumpOn)
		UI.slJmp = mkSlider(cJmp, "Potência Jump: ", 70, CFG.JUMP_MIN, CFG.JUMP_MAX, S.jumpVal, function(v) S.jumpVal = v; aplJump() end)

		local cTp = mkCard(pM, 428, 166, false)
		mkSec(cTp, "TELEPORTE PARA JOGADOR", 8)
		local jogadorTpSelecionado, listaTpAberta = nil, false
		local bTpLista = mkBtn(cTp, "Selecionar jogador  ▼", UDim2.new(0, 12, 0, 36), UDim2.new(1, -24, 0, 28), 12)
		bTpLista.Font, bTpLista.TextSize, bTpLista.TextColor3, bTpLista.TextTruncate = Enum.Font.GothamBold, 12, CFG.BRANCO, Enum.TextTruncate.AtEnd

		local function atualizarTextoBotaoTp()
			local nome = jogadorTpSelecionado and (jogadorTpSelecionado.DisplayName .. "  (@" .. jogadorTpSelecionado.Name .. ")") or "Selecionar jogador"
			bTpLista.Text = nome .. (listaTpAberta and "  ▲" or "  ▼")
		end

		local lTpSelecionado = Instance.new("TextLabel")
		lTpSelecionado.Size, lTpSelecionado.Position, lTpSelecionado.BackgroundTransparency, lTpSelecionado.Text =
			UDim2.new(1, -24, 0, 20), UDim2.new(0, 12, 0, 68), 1, "Nenhum jogador selecionado"
		lTpSelecionado.TextColor3, lTpSelecionado.Font, lTpSelecionado.TextSize, lTpSelecionado.TextXAlignment, lTpSelecionado.ZIndex, lTpSelecionado.Parent =
			CFG.BRANCO, Enum.Font.GothamSemibold, 12, Enum.TextXAlignment.Left, 5, cTp

		local sfTpLista = Instance.new("ScrollingFrame")
		sfTpLista.Size, sfTpLista.Position, sfTpLista.BackgroundColor3, sfTpLista.BackgroundTransparency =
			UDim2.new(1, -24, 0, 78), UDim2.new(0, 12, 0, 94), CFG.PRETO, 0.1
		sfTpLista.BorderSizePixel, sfTpLista.ScrollBarThickness, sfTpLista.ScrollBarImageColor3 = 0, 3, CFG.BRANCO
		sfTpLista.CanvasSize, sfTpLista.AutomaticCanvasSize, sfTpLista.Visible, sfTpLista.ZIndex, sfTpLista.Parent =
			UDim2.new(0, 0, 0, 0), Enum.AutomaticSize.Y, false, 6, cTp
		Instance.new("UICorner", sfTpLista).CornerRadius = UDim.new(0, 9)
		local layoutTp = Instance.new("UIListLayout"); layoutTp.Padding, layoutTp.SortOrder, layoutTp.Parent = UDim.new(0, 3), Enum.SortOrder.Name, sfTpLista
		local padTp = Instance.new("UIPadding")
		padTp.PaddingTop, padTp.PaddingBottom, padTp.PaddingLeft, padTp.PaddingRight, padTp.Parent = UDim.new(0, 4), UDim.new(0, 4), UDim.new(0, 4), UDim.new(0, 4), sfTpLista

		local bTpExecutar = mkBtn(cTp, "TELEPORTAR ATÉ O JOGADOR", UDim2.new(0, 12, 0, 100), UDim2.new(1, -24, 0, 30), 12)
		local function atualizarListaTeleportes()
			for _, obj in ipairs(sfTpLista:GetChildren()) do
				if obj:IsA("TextButton") then obj:Destroy() end
			end
			local jogadores = Players:GetPlayers()
			table.sort(jogadores, function(a, b) return string.lower(a.DisplayName .. a.Name) < string.lower(b.DisplayName .. b.Name) end)
			for _, plr in ipairs(jogadores) do
				if plr ~= LocalPlayer then
					local item = Instance.new("TextButton")
					item.Name, item.Size, item.BackgroundColor3, item.BackgroundTransparency =
						"Jogador_" .. plr.UserId, UDim2.new(1, -2, 0, 29), (jogadorTpSelecionado == plr) and CFG.CINZA_BOTAO or CFG.CINZA_CARD, 0
					item.AutoButtonColor, item.BorderSizePixel, item.Text = true, 0, plr.DisplayName .. "  (@" .. plr.Name .. ")"
					item.TextColor3, item.Font, item.TextSize, item.TextXAlignment, item.TextTruncate =
						CFG.BRANCO, Enum.Font.GothamBold, 13, Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd
					item.TextStrokeColor3, item.TextStrokeTransparency, item.ZIndex, item.Parent = Color3.fromRGB(0, 0, 0), 0.75, 7, sfTpLista
					Instance.new("UICorner", item).CornerRadius = UDim.new(0, 7)
					item.MouseButton1Click:Connect(function()
						jogadorTpSelecionado = plr
						lTpSelecionado.Text = "Jogador selecionado."
						listaTpAberta, sfTpLista.Visible = false, false
						atualizarTextoBotaoTp()
						cTp.Size, bTpExecutar.Position = UDim2.new(1, -24, 0, 166), UDim2.new(0, 12, 0, 100)
						atualizarListaTeleportes()
					end)
				end
			end
		end
		bTpLista.MouseButton1Click:Connect(function()
			listaTpAberta = not listaTpAberta
			sfTpLista.Visible = listaTpAberta
			atualizarTextoBotaoTp()
			cTp.Size = UDim2.new(1, -24, 0, listaTpAberta and 232 or 166)
			bTpExecutar.Position = UDim2.new(0, 12, 0, listaTpAberta and 198 or 100)
			if listaTpAberta then atualizarListaTeleportes() end
		end)
		bTpExecutar.MouseButton1Click:Connect(function()
			local alvo = jogadorTpSelecionado
			if not alvo or alvo.Parent ~= Players then lTpSelecionado.Text = "Selecione um jogador que esteja no servidor."; return end
			local meuChar, alvoChar = LocalPlayer.Character, alvo.Character
			local meuRoot = meuChar and (meuChar:FindFirstChild("HumanoidRootPart") or meuChar:FindFirstChild("Torso"))
			local alvoRoot = alvoChar and (alvoChar:FindFirstChild("HumanoidRootPart") or alvoChar:FindFirstChild("Torso"))
			if not meuChar or not meuRoot or not alvoRoot then lTpSelecionado.Text = "Personagem indisponível."; return end
			local okTp = pcall(function() meuChar:PivotTo(alvoRoot.CFrame * CFrame.new(0, 0, 3)) end)
			lTpSelecionado.Text = okTp and ("Teleportado até: " .. alvo.DisplayName) or "Falha ao teleportar."
		end)
		Players.PlayerAdded:Connect(function() if listaTpAberta then atualizarListaTeleportes() end end)
		Players.PlayerRemoving:Connect(function(plr)
			if plr == jogadorTpSelecionado then
				jogadorTpSelecionado = nil
				lTpSelecionado.Text = "O jogador selecionado saiu do servidor."
				atualizarTextoBotaoTp()
			end
			if listaTpAberta then atualizarListaTeleportes() end
		end)
		atualizarTextoBotaoTp()
		atualizarListaTeleportes()

		bSpd.MouseButton1Click:Connect(function()
			S.speedOn = not S.speedOn
			bSpd.Text = S.speedOn and "Speed: ON" or "Speed: OFF"
			aplicarEstiloBotaoEstado(bSpd, S.speedOn)
			updMod()
			if ST.atualizarHomeInfo then pcall(ST.atualizarHomeInfo) end
		end)
		bFly.MouseButton1Click:Connect(function() FN.setFly(not S.flyOn) end)
		bJmp.MouseButton1Click:Connect(function()
			S.jumpOn = not S.jumpOn
			bJmp.Text = S.jumpOn and "Jump (Multi): ON" or "Jump (Multi): OFF"
			aplicarEstiloBotaoEstado(bJmp, S.jumpOn)
			aplJump()
			if ST.atualizarHomeInfo then pcall(ST.atualizarHomeInfo) end
		end)

		UI.btnFly = bFly
	end

	-- ABA VISUAL (Escopo Isolado)
	do
		local pV = mkScrollPage(tPags.Visual, 358)
		local cHud = mkCard(pV, 6, 202, false)
		mkSec(cHud, "PERSONAGEM & HUD", 8)
		local bNa = mkBtn(cHud, S.noAnim and "No Animation: ON" or "No Animation: OFF", UDim2.new(0, 12, 0, 36), UDim2.new(0.5, -15, 0, 28), 12); aplicarEstiloBotaoEstado(bNa, S.noAnim)
		local bIv = mkBtn(cHud, S.inv and "Invisível: ON" or "Invisível: OFF", UDim2.new(0.5, 3, 0, 36), UDim2.new(0.5, -15, 0, 28), 12); aplicarEstiloBotaoEstado(bIv, S.inv)
		local bNc = mkBtn(cHud, S.noClip and "No Clip: ON" or "No Clip: OFF", UDim2.new(0, 12, 0, 70), UDim2.new(0.5, -15, 0, 28), 12); aplicarEstiloBotaoEstado(bNc, S.noClip)
		local bHl = mkBtn(cHud, S.hudLosango and "HUD Status: ON" or "HUD Status: OFF", UDim2.new(0.5, 3, 0, 70), UDim2.new(0.5, -15, 0, 28), 12); aplicarEstiloBotaoEstado(bHl, S.hudLosango)
		local bHs = mkBtn(cHud, S.hudStats and "FPS / MS: ON" or "FPS / MS: OFF", UDim2.new(0, 12, 0, 104), UDim2.new(0.5, -15, 0, 28), 12); aplicarEstiloBotaoEstado(bHs, S.hudStats)
		local bBgAnim = mkBtn(cHud, S.fundoAnimado and "Fundo Animado: ON" or "Fundo Animado: OFF", UDim2.new(0.5, 3, 0, 104), UDim2.new(0.5, -15, 0, 28), 12); aplicarEstiloBotaoEstado(bBgAnim, S.fundoAnimado)

		local cEsp = mkCard(pV, 218, 140, false)
		mkSec(cEsp, "VOID ESP", 8)
		local bEsp = mkBtn(cEsp, S.espOn and "VOID ESP: ON" or "VOID ESP: OFF", UDim2.new(0, 12, 0, 36), UDim2.new(1, -24, 0, 28), 12); aplicarEstiloBotaoEstado(bEsp, S.espOn)
		local bEspN = mkBtn(cEsp, S.espName and "ESP Name: ON" or "ESP Name: OFF", UDim2.new(0, 12, 0, 70), UDim2.new(0.5, -15, 0, 27), 12); aplicarEstiloBotaoEstado(bEspN, S.espName)
		local bEspH = mkBtn(cEsp, S.espHp and "ESP Health: ON" or "ESP Health: OFF", UDim2.new(0.5, 3, 0, 70), UDim2.new(0.5, -15, 0, 27), 12); aplicarEstiloBotaoEstado(bEspH, S.espHp)
		local bEspB = mkBtn(cEsp, S.espBody and "ESP Body: ON" or "ESP Body: OFF", UDim2.new(0, 12, 0, 103), UDim2.new(1, -24, 0, 27), 12); aplicarEstiloBotaoEstado(bEspB, S.espBody)

		bNa.MouseButton1Click:Connect(function() setNoAnim(not S.noAnim) end)
		bIv.MouseButton1Click:Connect(function() setInv(not S.inv) end)
		bNc.MouseButton1Click:Connect(function() setNoClip(not S.noClip) end)
		bHl.MouseButton1Click:Connect(function()
			S.hudLosango = not S.hudLosango
			bHl.Text = S.hudLosango and "HUD Status: ON" or "HUD Status: OFF"
			aplicarEstiloBotaoEstado(bHl, S.hudLosango)
			if UI.hudGui then UI.hudGui.Enabled = ST.painelProntoParaExibir and S.hudLosango end
		end)
		bHs.MouseButton1Click:Connect(function()
			S.hudStats = not S.hudStats
			bHs.Text = S.hudStats and "FPS / MS: ON" or "FPS / MS: OFF"
			aplicarEstiloBotaoEstado(bHs, S.hudStats)
			if UI.statsPill then UI.statsPill.Visible = S.hudStats end
		end)
		bBgAnim.MouseButton1Click:Connect(function()
			S.fundoAnimado = not S.fundoAnimado
			bBgAnim.Text = S.fundoAnimado and "Fundo Animado: ON" or "Fundo Animado: OFF"
			aplicarEstiloBotaoEstado(bBgAnim, S.fundoAnimado)
			if bgAnimado then bgAnimado.Visible = S.fundoAnimado end
		end)
		bEsp.MouseButton1Click:Connect(function()
			S.espOn = not S.espOn
			bEsp.Text = S.espOn and "VOID ESP: ON" or "VOID ESP: OFF"
			aplicarEstiloBotaoEstado(bEsp, S.espOn)
			ST.tEsp = 0
			if S.syncEsp then S.syncEsp(os.clock()) end
		end)
		bEspN.MouseButton1Click:Connect(function()
			S.espName = not S.espName
			bEspN.Text = S.espName and "ESP Name: ON" or "ESP Name: OFF"
			aplicarEstiloBotaoEstado(bEspN, S.espName)
			ST.tEsp = 0
			if S.syncEsp then S.syncEsp(os.clock()) end
		end)
		bEspH.MouseButton1Click:Connect(function()
			S.espHp = not S.espHp
			bEspH.Text = S.espHp and "ESP Health: ON" or "ESP Health: OFF"
			aplicarEstiloBotaoEstado(bEspH, S.espHp)
			ST.tEsp = 0
			if S.syncEsp then S.syncEsp(os.clock()) end
		end)
		bEspB.MouseButton1Click:Connect(function()
			S.espBody = not S.espBody
			bEspB.Text = S.espBody and "ESP Body: ON" or "ESP Body: OFF"
			aplicarEstiloBotaoEstado(bEspB, S.espBody)
			ST.tEsp = 0
			if S.syncEsp then S.syncEsp(os.clock()) end
		end)

		UI.btnInv, UI.btnNoClip, UI.btnNoAnim = bIv, bNc, bNa
	end

	-- ABA CMDS (Escopo Isolado)
	do
		local pCmds = mkScrollPage(tPags.Cmds, 970)
		local cCmdAlvo = mkCard(pCmds, 6, 128, false)
		mkSec(cCmdAlvo, "ALVO & PARÂMETROS (SILENCIOSO)", 8)

		local bxCmdAlvo = mkBox(cCmdAlvo, "Nome do jogador (vazio = você / me)...", UDim2.new(0, 12, 0, 36), 28)
		bxCmdAlvo.Text = S.cmdTarget
		bxCmdAlvo:GetPropertyChangedSignal("Text"):Connect(function() S.cmdTarget = bxCmdAlvo.Text end)

		local bxCmdVal = Instance.new("TextBox")
		bxCmdVal.Size, bxCmdVal.Position, bxCmdVal.BackgroundColor3, bxCmdVal.Text = UDim2.new(0.32, -10, 0, 28), UDim2.new(0, 12, 0, 70), CFG.PRETO, S.cmdAmount
		bxCmdVal.PlaceholderText, bxCmdVal.PlaceholderColor3, bxCmdVal.TextColor3 = "Valor (50)", CFG.CINZA_CLARO, CFG.BRANCO
		bxCmdVal.Font, bxCmdVal.TextSize, bxCmdVal.ClearTextOnFocus, bxCmdVal.BorderSizePixel, bxCmdVal.ZIndex, bxCmdVal.Parent =
			FONTE_SUAVE_GROSSA, 12, false, 0, 5, cCmdAlvo
		Instance.new("UICorner", bxCmdVal).CornerRadius = UDim.new(1, 0)
		brd(bxCmdVal, 1.1, CFG.CINZA_BORDA, 0.1)
		bxCmdVal:GetPropertyChangedSignal("Text"):Connect(function() S.cmdAmount = bxCmdVal.Text end)

		local bCmdPrefix = mkBtn(cCmdAlvo, "Prefixo: " .. S.cmdPrefix, UDim2.new(0.32, 4, 0, 70), UDim2.new(0.28, -8, 0, 28), 11)
		bCmdPrefix.MouseButton1Click:Connect(function()
			S.cmdPrefix = (S.cmdPrefix == ";") and ":" or ";"
			bCmdPrefix.Text = "Prefixo: " .. S.cmdPrefix
		end)

		local bCmdUsarTrava = mkBtn(cCmdAlvo, "Alvo Travado", UDim2.new(0.60, 0, 0, 70), UDim2.new(0.40, -12, 0, 28), 11)
		local lblCmdStatus = Instance.new("TextLabel")
		lblCmdStatus.Size, lblCmdStatus.Position, lblCmdStatus.BackgroundTransparency, lblCmdStatus.Text =
			UDim2.new(1, -24, 0, 18), UDim2.new(0, 12, 0, 103), 1, "Os comandos são enviados pelo chat e validados pelo servidor."
		lblCmdStatus.TextColor3, lblCmdStatus.Font, lblCmdStatus.TextSize, lblCmdStatus.TextXAlignment, lblCmdStatus.TextTruncate, lblCmdStatus.ZIndex, lblCmdStatus.Parent =
			CFG.CINZA_CLARO, FONTE_SUAVE_GROSSA, 11, Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd, 5, cCmdAlvo

		bCmdUsarTrava.MouseButton1Click:Connect(function()
			local pTrava = (S.pvpLoop and S.alvoPvp) or S.alvoTrava or S.alvoKa or S.alvoHitProx
			if pTrava then
				bxCmdAlvo.Text, S.cmdTarget, lblCmdStatus.Text, lblCmdStatus.TextColor3 = pTrava.Name, pTrava.Name, "Alvo selecionado: " .. pTrava.Name, CFG.VERDE_ON
			else
				bxCmdAlvo.Text, S.cmdTarget, lblCmdStatus.Text, lblCmdStatus.TextColor3 = "", "", "Nenhum alvo travado -> usando você (me)", CFG.BRANCO
			end
		end)

		local function dispararCmdPainel(templateCmd, precisaAlvo, precisaValor, usarPrefixoDinamico)
			local cmdFinal = usarPrefixoDinamico and (S.cmdPrefix .. templateCmd) or templateCmd
			if precisaAlvo then cmdFinal = cmdFinal:gsub("{alvo}", resolverAlvoComando(S.cmdTarget)) end
			if precisaValor then
				local qtd = tostring(S.cmdAmount or ""):match("^%s*(.-)%s*$")
				cmdFinal = cmdFinal:gsub("{val}", qtd == "" and "50" or qtd)
			end
			if enviarComandoSilencioso(cmdFinal) then
				lblCmdStatus.Text, lblCmdStatus.TextColor3 = "Comando enviado pelo chat: " .. cmdFinal, CFG.VERDE_ON
			else
				lblCmdStatus.Text, lblCmdStatus.TextColor3 = "Falha ao enviar. Verifique o canal de chat.", CFG.BRANCO
			end
		end

		local cCmdWhisper = mkCard(pCmds, 144, 140, false)
		mkSec(cCmdWhisper, "MENSAGEM PRIVADA (/W)", 8)
		local bxWhisperTarget = mkBox(cCmdWhisper, "Nome ou DisplayName do destinatário...", UDim2.new(0, 12, 0, 36), 28)
		bxWhisperTarget.Text = S.cmdWhisperTarget
		bxWhisperTarget:GetPropertyChangedSignal("Text"):Connect(function() S.cmdWhisperTarget = bxWhisperTarget.Text end)

		local bxWhisperMsg = mkBox(cCmdWhisper, "Digite a mensagem privada (/w)...", UDim2.new(0, 12, 0, 70), 28)
		bxWhisperMsg.Text = S.cmdWhisperMsg
		bxWhisperMsg:GetPropertyChangedSignal("Text"):Connect(function() S.cmdWhisperMsg = bxWhisperMsg.Text end)

		local bWhisperSend = mkBtn(cCmdWhisper, "Enviar /w", UDim2.new(0, 12, 0, 104), UDim2.new(0.5, -15, 0, 28), 12)
		local bWhisperSpam = mkBtn(cCmdWhisper, S.cmdWhisperSpam and "Spam /w: ON" or "Spam /w: OFF", UDim2.new(0.5, 3, 0, 104), UDim2.new(0.5, -15, 0, 28), 12)
		aplicarEstiloBotaoEstado(bWhisperSpam, S.cmdWhisperSpam)

		local enviandoWhisperAgora = false
		local function acionarEnvioWhisper()
			if enviandoWhisperAgora then return end
			enviandoWhisperAgora = true
			S.cmdWhisperTarget = bxWhisperTarget.Text
			S.cmdWhisperMsg = bxWhisperMsg.Text
			bWhisperSend.Text = "Enviando..."
			task.spawn(function()
				local ok, resultado = enviarWhisperPrivado(S.cmdWhisperTarget, S.cmdWhisperMsg)
				enviandoWhisperAgora = false
				if bWhisperSend and bWhisperSend.Parent then
					bWhisperSend.Text = "Enviar /w"
				end
				if ok then
					lblCmdStatus.Text = "Mensagem privada enviada para @" .. tostring(resultado) .. "."
					lblCmdStatus.TextColor3 = CFG.VERDE_ON
				else
					lblCmdStatus.Text = tostring(resultado or "Confira destinatário e mensagem.")
					lblCmdStatus.TextColor3 = CFG.BRANCO
				end
			end)
		end

		bWhisperSend.MouseButton1Click:Connect(acionarEnvioWhisper)
		bxWhisperMsg.FocusLost:Connect(function(enterPressed)
			if enterPressed then acionarEnvioWhisper() end
		end)

		bWhisperSpam.MouseButton1Click:Connect(function()
			S.cmdWhisperSpam = not S.cmdWhisperSpam
			S.cmdWhisperTarget = bxWhisperTarget.Text
			S.cmdWhisperMsg = bxWhisperMsg.Text
			ST.whisperSpamToken += 1
			local meuToken = ST.whisperSpamToken
			bWhisperSpam.Text = S.cmdWhisperSpam and "Spam /w: ON" or "Spam /w: OFF"
			aplicarEstiloBotaoEstado(bWhisperSpam, S.cmdWhisperSpam)
			if S.cmdWhisperSpam then
				task.spawn(function()
					while S.cmdWhisperSpam and meuToken == ST.whisperSpamToken and sessaoAtiva() do
						local alvoAtual = bxWhisperTarget.Text
						local msgAtual = bxWhisperMsg.Text
						if tostring(msgAtual or ""):match("%S") and tostring(alvoAtual or ""):match("%S") then
							enviarWhisperPrivado(alvoAtual, msgAtual)
						end
						task.wait(0.85)
					end
				end)
			end
		end)

		local function montarGradeComandos(cardParent, listaCmds, tamanhoFonte)
			for i, item in ipairs(listaCmds) do
				local col = (i - 1) % 2
				local row = math.floor((i - 1) / 2)
				local posX = (col == 0) and UDim2.new(0, 12, 0, 36 + (row * 34)) or UDim2.new(0.5, 3, 0, 36 + (row * 34))
				local szBtn = (i == #listaCmds and col == 0) and UDim2.new(1, -24, 0, 28) or UDim2.new(0.5, -15, 0, 28)
				local btn = mkBtn(cardParent, item.rot, posX, szBtn, tamanhoFonte)
				btn.MouseButton1Click:Connect(function() dispararCmdPainel(item.cmd, item.alvo, item.val, true) end)
			end
		end

		local cCmdGeral = mkCard(pCmds, 294, 108, false)
		mkSec(cCmdGeral, "COMANDOS DO JOGO (GERAIS)", 8)
		local bCmdHeadless = mkBtn(cCmdGeral, "/headless", UDim2.new(0, 12, 0, 36), UDim2.new(0.5, -15, 0, 28), 12)
		local bCmdKorblox = mkBtn(cCmdGeral, "/korblox", UDim2.new(0.5, 3, 0, 36), UDim2.new(0.5, -15, 0, 28), 12)
		local bCmdLista = mkBtn(cCmdGeral, ";cmds (Abrir Lista no Jogo)", UDim2.new(0, 12, 0, 70), UDim2.new(1, -24, 0, 28), 12)
		bCmdHeadless.MouseButton1Click:Connect(function() dispararCmdPainel("/headless", false, false, false) end)
		bCmdKorblox.MouseButton1Click:Connect(function() dispararCmdPainel("/korblox", false, false, false) end)
		bCmdLista.MouseButton1Click:Connect(function() dispararCmdPainel("cmds", false, false, true) end)

		local cCmdVip = mkCard(pCmds, 412, 176, false)
		mkSec(cCmdVip, "VIP COMMANDS", 8)
		montarGradeComandos(cCmdVip, {
			{ rot = "fire", cmd = "fire {alvo}", alvo = true, val = false },
			{ rot = "unfire", cmd = "unfire {alvo}", alvo = true, val = false },
			{ rot = "sparkles", cmd = "sparkles {alvo}", alvo = true, val = false },
			{ rot = "unsparkles", cmd = "unsparkles {alvo}", alvo = true, val = false },
			{ rot = "spin", cmd = "spin {alvo}", alvo = true, val = false },
			{ rot = "unspin", cmd = "unspin {alvo}", alvo = true, val = false },
			{ rot = "bald", cmd = "bald {alvo}", alvo = true, val = false },
		}, 12)

		local cCmdAdmin = mkCard(pCmds, 598, 176, false)
		mkSec(cCmdAdmin, "ADMIN COMMANDS", 8)
		montarGradeComandos(cCmdAdmin, {
			{ rot = "kill (player)", cmd = "kill {alvo}", alvo = true, val = false },
			{ rot = "explode (player)", cmd = "explode {alvo}", alvo = true, val = false },
			{ rot = "fling (player)", cmd = "fling {alvo}", alvo = true, val = false },
			{ rot = "sit (player)", cmd = "sit {alvo}", alvo = true, val = false },
			{ rot = "speed (player) (amt)", cmd = "speed {alvo} {val}", alvo = true, val = true },
			{ rot = "jump power (player) (amt)", cmd = "jumppower {alvo} {val}", alvo = true, val = true },
			{ rot = "trip (player)", cmd = "trip {alvo}", alvo = true, val = false },
			{ rot = "goto (player)", cmd = "goto {alvo}", alvo = true, val = false },
		}, 11)

		local cCmdOwner = mkCard(pCmds, 784, 176, false)
		mkSec(cCmdOwner, "OWNER COMMANDS", 8)
		montarGradeComandos(cCmdOwner, {
			{ rot = "firework (player)", cmd = "firework {alvo}", alvo = true, val = false },
			{ rot = "tase (player)", cmd = "tase {alvo}", alvo = true, val = false },
			{ rot = "giant (player)", cmd = "giant {alvo}", alvo = true, val = false },
			{ rot = "small (player)", cmd = "small {alvo}", alvo = true, val = false },
			{ rot = "life (player)", cmd = "life {alvo}", alvo = true, val = false },
			{ rot = "bring (player)", cmd = "bring {alvo}", alvo = true, val = false },
			{ rot = "gravity (amount)", cmd = "gravity {val}", alvo = false, val = true },
			{ rot = "reset gravity", cmd = "resetgravity", alvo = false, val = false },
		}, 11)
	end

	-- ABA MISC (Escopo Isolado)
	do
		local pMisc = mkScrollPage(tPags.Misc, 256)
		local cMiscProt = mkCard(pMisc, 6, 138, false)
		mkSec(cMiscProt, "PROTEÇÕES VARIADAS", 8)
		local bRag = mkBtn(cMiscProt, S.antiRag and "Anti-Ragdoll: ON" or "Anti-Ragdoll: OFF", UDim2.new(0, 12, 0, 36), UDim2.new(0.5, -15, 0, 28), 12); aplicarEstiloBotaoEstado(bRag, S.antiRag)
		local bGrab = mkBtn(cMiscProt, S.antiGrab and "Anti Grab Rag: ON" or "Anti Grab Rag: OFF", UDim2.new(0.5, 3, 0, 36), UDim2.new(0.5, -15, 0, 28), 12); aplicarEstiloBotaoEstado(bGrab, S.antiGrab)
		local bDtp = mkBtn(cMiscProt, S.deathTp and "Death TP: ON" or "Death TP: OFF", UDim2.new(0, 12, 0, 70), UDim2.new(0.5, -15, 0, 28), 12); aplicarEstiloBotaoEstado(bDtp, S.deathTp)
		local bNs = mkBtn(cMiscProt, S.noSlow and "No Slow: ON" or "No Slow: OFF", UDim2.new(0.5, 3, 0, 70), UDim2.new(0.5, -15, 0, 28), 12); aplicarEstiloBotaoEstado(bNs, S.noSlow)

		local cMiscUtil = mkCard(pMisc, 154, 86, false)
		mkSec(cMiscUtil, "ESTADO E UTILIDADES", 8)
		local bFgt = mkBtn(cMiscUtil, S.fighting and "Combate: ON" or "Combate: OFF", UDim2.new(0, 12, 0, 36), UDim2.new(0.5, -15, 0, 34), 12); aplicarEstiloBotaoEstado(bFgt, S.fighting)
		local bMouseLivre = mkBtn(cMiscUtil, S.mouseLivre and "Mouse Livre: ON" or "Mouse Livre: OFF", UDim2.new(0.5, 3, 0, 36), UDim2.new(0.5, -15, 0, 34), 12); aplicarEstiloBotaoEstado(bMouseLivre, S.mouseLivre)

		bRag.MouseButton1Click:Connect(function()
			S.antiRag = not S.antiRag
			bRag.Text = S.antiRag and "Anti-Ragdoll: ON" or "Anti-Ragdoll: OFF"
			aplicarEstiloBotaoEstado(bRag, S.antiRag)
			if S.antiRag then aplAntiRag() end
		end)
		bGrab.MouseButton1Click:Connect(function()
			S.antiGrab = not S.antiGrab
			bGrab.Text = S.antiGrab and "Anti Grab Rag: ON" or "Anti Grab Rag: OFF"
			aplicarEstiloBotaoEstado(bGrab, S.antiGrab)
			if S.antiGrab then aplAntiGrab() end
		end)
		bDtp.MouseButton1Click:Connect(function()
			S.deathTp = not S.deathTp
			bDtp.Text = S.deathTp and "Death TP: ON" or "Death TP: OFF"
			aplicarEstiloBotaoEstado(bDtp, S.deathTp)
		end)
		bNs.MouseButton1Click:Connect(function()
			S.noSlow = not S.noSlow
			bNs.Text = S.noSlow and "No Slow: ON" or "No Slow: OFF"
			aplicarEstiloBotaoEstado(bNs, S.noSlow)
			if S.noSlow then aplNoSlow(0.016) end
		end)
		bFgt.MouseButton1Click:Connect(function() setFighting(not S.fighting) end)
		bMouseLivre.MouseButton1Click:Connect(function() setMouseLivre(not S.mouseLivre) end)

		UI.btnFight, UI.btnMouseLivre = bFgt, bMouseLivre
	end

	-- ABA CONFIG (Escopo Isolado)
	do
		local pCfg = mkScrollPage(tPags.Config, 496)
		local cCfgPerf = mkCard(pCfg, 6, 124, false)
		mkSec(cCfgPerf, "DESEMPENHO & TAMANHO", 8)
		local bOpt = mkBtn(cCfgPerf, S.boostFps and "Otimizar FPS / Rede: ON" or "Otimizar FPS / Rede: OFF", UDim2.new(0, 12, 0, 36), UDim2.new(1, -24, 0, 42), 12); aplicarEstiloBotaoEstado(bOpt, S.boostFps)
		local bRst = mkBtn(cCfgPerf, "Resetar Pos/Tam", UDim2.new(0, 12, 0, 84), UDim2.new(0.5, -15, 0, 28), 12)
		local bRstChar = mkBtn(cCfgPerf, "Resetar Personagem", UDim2.new(0.5, 3, 0, 84), UDim2.new(0.5, -15, 0, 28), 12)

		local atalhosConfig = {
			{ id = "ATALHO", campo = "KEY_ATALHO", acao = "AutoClick VOID", fixo = nil },
			{ id = "KA", campo = "KEY_KA", acao = "Kill Aura", fixo = nil },
			{ id = "ESPECIAL", campo = "KEY_ESPECIAL", acao = "TP + Grab no Alvo", fixo = nil },
			{ id = "VOID_GRAB", campo = "KEY_VOID_GRAB", acao = "Gatilho Void Grab", fixo = nil },
			{ id = "PAINEL", campo = "KEY_PAINEL", acao = "Abrir / Ocultar Painel", fixo = nil },
			{ id = "CANCEL_PVP", campo = "KEY_CANCEL_PVP", acao = "Cancelar PvP Loop", fixo = "RMB" },
		}
		local cCfgKeys = mkCard(pCfg, 140, 36 + (#atalhosConfig * 32) + 32, false)
		mkSec(cCfgKeys, "ATALHOS DO TECLADO (CLIQUE P/ ALTERAR)", 8)

		local bindBtns = {}
		ST.sincronizarBindsUI = function()
			for _, item in ipairs(atalhosConfig) do
				local btn = bindBtns[item.id]
				if btn then
					if ST.bindEscutandoId == item.id then
						btn.Text, btn.BackgroundColor3, btn.TextColor3 = "...", CFG.BRANCO, CFG.PRETO
					else
						local rotuloTecla = nomeTeclaCurto(CFG[item.campo])
						if item.fixo then rotuloTecla = rotuloTecla .. " / " .. item.fixo end
						btn.Text, btn.BackgroundColor3, btn.TextColor3 = rotuloTecla, CFG.CINZA_BOTAO, CFG.BRANCO
					end
				end
			end
			updLockUI(S.ativo)
			updKaUI(S.ka)
			updGrabAssistUI()
			if UI.btnVoidGrab and not S.voidGrab then
				UI.btnVoidGrab.Text = "Void Grab (" .. nomeTeclaCurto(CFG.KEY_VOID_GRAB) .. "): Gatilho"
			end
		end

		for i, item in ipairs(atalhosConfig) do
			local yRow = 36 + ((i - 1) * 32)
			local lbl = Instance.new("TextLabel")
			lbl.Size, lbl.Position, lbl.BackgroundTransparency, lbl.Text = UDim2.new(1, -138, 0, 26), UDim2.new(0, 12, 0, yRow), 1, item.acao
			lbl.TextColor3, lbl.Font, lbl.TextSize, lbl.TextXAlignment, lbl.ZIndex, lbl.Parent = CFG.CINZA_CLARO, FONTE_SUAVE_GROSSA, 13, Enum.TextXAlignment.Left, 5, cCfgKeys

			local bKey = mkBtn(cCfgKeys, nomeTeclaCurto(CFG[item.campo]), UDim2.new(1, -120, 0, yRow), UDim2.new(0, 108, 0, 26), 11)
			bindBtns[item.id] = bKey
			bKey.MouseButton1Click:Connect(function()
				ST.bindEscutandoId = (ST.bindEscutandoId == item.id) and nil or item.id
				ST.sincronizarBindsUI()
			end)
		end

		local lblKeyHint = Instance.new("TextLabel")
		lblKeyHint.Size, lblKeyHint.Position, lblKeyHint.BackgroundTransparency, lblKeyHint.Text =
			UDim2.new(1, -24, 0, 20), UDim2.new(0, 12, 0, 36 + (#atalhosConfig * 32) + 4), 1, "Clique na tecla desejada (ESC cancela • Backspace limpa)."
		lblKeyHint.TextColor3, lblKeyHint.Font, lblKeyHint.TextSize, lblKeyHint.TextXAlignment, lblKeyHint.ZIndex, lblKeyHint.Parent =
			CFG.CINZA_CLARO, FONTE_SUAVE_GROSSA, 11, Enum.TextXAlignment.Left, 5, cCfgKeys
		ST.sincronizarBindsUI()

		bOpt.MouseButton1Click:Connect(function()
			setOptFps(not S.boostFps)
			bOpt.Text = S.boostFps and "Otimizar FPS / Rede: ON" or "Otimizar FPS / Rede: OFF"
			aplicarEstiloBotaoEstado(bOpt, S.boostFps)
			if ST.atualizarHomeInfo then pcall(ST.atualizarHomeInfo) end
		end)
		bRst.MouseButton1Click:Connect(function()
			aplicarLayoutPainel(CFG.PAINEL_W_DEF, CFG.PAINEL_H_DEF)
			fr.Position = CFG.POS_PAINEL
		end)
		bRstChar.MouseButton1Click:Connect(resetarPersonagem)
	end

-- ABA SPY (Escopo Isolado)
	do
		local pSpyRaw = tPags.Spy
		local HttpService = game:GetService("HttpService")
		local TeleportService = game:GetService("TeleportService")
		local UserInputService = game:GetService("UserInputService")
		local TextChatService = game:GetService("TextChatService")
		local TextService = game:GetService("TextService")
		local GuiService = game:GetService("GuiService")

		-- Limpa qualquer conteúdo anterior da aba Spy
		for _, child in ipairs(pSpyRaw:GetChildren()) do
			if not child:IsA("UIPadding") then
				child:Destroy()
			end
		end
		local guiRoot = pSpyRaw:FindFirstAncestorOfClass("ScreenGui")
		local oldModal = guiRoot and guiRoot:FindFirstChild("VoidHoloExpandedModal")
		if oldModal then oldModal:Destroy() end

		-- Garante um ScrollingFrame real, ativo e com barra lateral visível
		local pSpy = pSpyRaw
		if not pSpyRaw:IsA("ScrollingFrame") then
			local scrollWrapper = Instance.new("ScrollingFrame")
			scrollWrapper.Name = "VoidSpyScrollWrapper"
			scrollWrapper.BackgroundTransparency = 1
			scrollWrapper.BorderSizePixel = 0
			scrollWrapper.Size = UDim2.new(1, 0, 1, 0)
			scrollWrapper.Position = UDim2.new(0, 0, 0, 0)
			scrollWrapper.Parent = pSpyRaw
			pSpy = scrollWrapper
		end

		pSpy.ScrollingEnabled = true
		pSpy.Active = true
		pSpy.Selectable = true
		pSpy.ClipsDescendants = true
		pSpy.ScrollingDirection = Enum.ScrollingDirection.Y
		pSpy.ScrollBarThickness = 5
		pSpy.ScrollBarImageColor3 = Color3.fromRGB(235, 235, 245)
		pSpy.ScrollBarImageTransparency = 0.15
		pSpy.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
		pSpy.CanvasSize = UDim2.new(0, 0, 0, 0)
		pSpy.AutomaticCanvasSize = Enum.AutomaticSize.Y
		pSpy.CanvasPosition = Vector2.new(0, 0)

		local spyMainLayout = Instance.new("UIListLayout")
		spyMainLayout.SortOrder = Enum.SortOrder.LayoutOrder
		spyMainLayout.Padding = UDim.new(0, 10)
		spyMainLayout.Parent = pSpy

		local spyPadBottom = Instance.new("Frame")
		spyPadBottom.Name = "BottomSpacer"
		spyPadBottom.BackgroundTransparency = 1
		spyPadBottom.Size = UDim2.new(1, 0, 0, 16)
		spyPadBottom.LayoutOrder = 99
		spyPadBottom.Parent = pSpy

		local reqFunc = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request

		local function httpGetJson(url)
			local ok, res = pcall(function()
				if reqFunc then
					local r = reqFunc({ Url = url, Method = "GET", Headers = { ["Accept"] = "application/json" } })
					if r and r.Body then return HttpService:JSONDecode(r.Body) end
				end
				return HttpService:JSONDecode(game:HttpGet(url))
			end)
			return ok and res or nil
		end

		local function httpPostJson(url, payload)
			if not reqFunc then return nil end
			local ok, res = pcall(function()
				local r = reqFunc({
					Url = url,
					Method = "POST",
					Headers = { ["Content-Type"] = "application/json", ["Accept"] = "application/json" },
					Body = HttpService:JSONEncode(payload)
				})
				if r and r.Body then return HttpService:JSONDecode(r.Body) end
				return nil
			end)
			return ok and res or nil
		end

		local spyState = {
			targetUserId = nil,
			targetUsername = "",
			targetDisplayName = "",
			targetPlaceId = nil,
			targetJobId = nil,
			targetGameName = "Desconhecido",
			targetPresenceType = 0,
			autoTrack = true,
			escopeGeral = true,
			espEnabled = true,
			espColorIndex = 1,
			camMode = "Padrao",
			holoMode = "PERFIL",
			holoPreset = "Frente",
			holoYaw = 0,
			holoPitch = 6,
			holoZoom = 5.6,
			holoAutoSpin = false,
			holoExpanded = false,
			recentes = {},
			comandosLog = {},
			eventosLog = {},
			chatLog = {},
			lastCoord = nil
		}

		local espColors = {
			{ nome = "Vermelho", cor = Color3.fromRGB(255, 55, 55) },
			{ nome = "Roxo Void", cor = Color3.fromRGB(165, 85, 255) },
			{ nome = "Ciano", cor = Color3.fromRGB(0, 230, 255) },
			{ nome = "Verde", cor = Color3.fromRGB(65, 245, 115) },
			{ nome = "Branco", cor = Color3.fromRGB(255, 255, 255) }
		}

		local connsSpy = {}
		local function regSpyConn(c)
			if c then table.insert(connsSpy, c) end
			return c
		end

		local function criarCardSpy(titulo, ordem)
			local sec = Instance.new("Frame")
			sec.BackgroundColor3 = Color3.fromRGB(14, 14, 17)
			sec.BorderSizePixel = 0
			sec.Size = UDim2.new(1, -8, 0, 0)
			sec.AutomaticSize = Enum.AutomaticSize.Y
			sec.LayoutOrder = ordem
			sec.Parent = pSpy
			Instance.new("UICorner", sec).CornerRadius = UDim.new(0, 12)
			local st = Instance.new("UIStroke", sec)
			st.Color = Color3.fromRGB(36, 36, 44)
			st.Thickness = 1

			local pad = Instance.new("UIPadding", sec)
			pad.PaddingTop = UDim.new(0, 10)
			pad.PaddingBottom = UDim.new(0, 10)
			pad.PaddingLeft = UDim.new(0, 10)
			pad.PaddingRight = UDim.new(0, 10)

			local lay = Instance.new("UIListLayout", sec)
			lay.SortOrder = Enum.SortOrder.LayoutOrder
			lay.Padding = UDim.new(0, 7)

			local hdr = Instance.new("Frame")
			hdr.BackgroundTransparency = 1
			hdr.Size = UDim2.new(1, 0, 0, 20)
			hdr.LayoutOrder = 0
			hdr.Parent = sec

			local dot = Instance.new("Frame")
			dot.BackgroundColor3 = Color3.fromRGB(235, 235, 245)
			dot.Size = UDim2.new(0, 7, 0, 7)
			dot.Position = UDim2.new(0, 2, 0.5, -3)
			dot.Parent = hdr
			Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

			local lbl = Instance.new("TextLabel")
			lbl.BackgroundTransparency = 1
			lbl.Position = UDim2.new(0, 15, 0, 0)
			lbl.Size = UDim2.new(1, -15, 1, 0)
			lbl.Font = Enum.Font.GothamBold
			lbl.Text = titulo
			lbl.TextColor3 = Color3.fromRGB(240, 240, 245)
			lbl.TextSize = 12
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Parent = hdr

			return sec
		end

		local function criarPillInfo(parent, chave, valorInicial, ordem)
			local row = Instance.new("Frame")
			row.BackgroundColor3 = Color3.fromRGB(10, 10, 13)
			row.Size = UDim2.new(1, 0, 0, 28)
			row.LayoutOrder = ordem
			row.Parent = parent
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 14)
			local st = Instance.new("UIStroke", row)
			st.Color = Color3.fromRGB(32, 32, 38)
			st.Thickness = 1

			local dot = Instance.new("Frame")
			dot.BackgroundColor3 = Color3.fromRGB(120, 120, 130)
			dot.Size = UDim2.new(0, 7, 0, 7)
			dot.Position = UDim2.new(0, 10, 0.5, -3)
			dot.Parent = row
			Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

			local lKey = Instance.new("TextLabel")
			lKey.BackgroundTransparency = 1
			lKey.Position = UDim2.new(0, 23, 0, 0)
			lKey.Size = UDim2.new(0.42, 0, 1, 0)
			lKey.Font = Enum.Font.GothamMedium
			lKey.Text = chave
			lKey.TextColor3 = Color3.fromRGB(180, 180, 190)
			lKey.TextSize = 11
			lKey.TextXAlignment = Enum.TextXAlignment.Left
			lKey.Parent = row

			local lVal = Instance.new("TextLabel")
			lVal.BackgroundTransparency = 1
			lVal.Position = UDim2.new(0.42, 0, 0, 0)
			lVal.Size = UDim2.new(0.58, -12, 1, 0)
			lVal.Font = Enum.Font.GothamBold
			lVal.Text = valorInicial
			lVal.TextColor3 = Color3.fromRGB(240, 240, 245)
			lVal.TextSize = 11
			lVal.TextXAlignment = Enum.TextXAlignment.Right
			lVal.TextTruncate = Enum.TextTruncate.AtEnd
			lVal.Parent = row

			return row, dot, lVal
		end

		local function criarBotaoPill(parent, texto, ativo, sizeOverride)
			local btn = Instance.new("TextButton")
			btn.BackgroundColor3 = ativo and Color3.fromRGB(245, 245, 250) or Color3.fromRGB(20, 20, 25)
			btn.Size = sizeOverride or UDim2.new(0, 90, 0, 30)
			btn.Font = Enum.Font.GothamBold
			btn.Text = texto
			btn.TextColor3 = ativo and Color3.fromRGB(12, 12, 16) or Color3.fromRGB(235, 235, 242)
			btn.TextSize = 11
			btn.AutoButtonColor = false
			btn.Parent = parent
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 15)
			local st = Instance.new("UIStroke", btn)
			st.Color = ativo and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(45, 45, 55)
			st.Thickness = 1
			return btn, st
		end

		local function setBotaoAtivo(btn, st, ativo)
			btn.BackgroundColor3 = ativo and Color3.fromRGB(245, 245, 250) or Color3.fromRGB(20, 20, 25)
			btn.TextColor3 = ativo and Color3.fromRGB(12, 12, 16) or Color3.fromRGB(235, 235, 242)
			if st then
				st.Color = ativo and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(45, 45, 55)
			end
		end

		-- =========================================================================
		-- SEÇÃO 1: SPY — CONSULTA & SESSÃO (LayoutOrder = 1)
		-- =========================================================================
		local secConsulta = criarCardSpy("SPY — CONSULTA & SESSÃO", 1)

		local rowBusca = Instance.new("Frame")
		rowBusca.BackgroundTransparency = 1
		rowBusca.Size = UDim2.new(1, 0, 0, 32)
		rowBusca.LayoutOrder = 1
		rowBusca.Parent = secConsulta

		local boxUser = Instance.new("TextBox")
		boxUser.BackgroundColor3 = Color3.fromRGB(10, 10, 13)
		boxUser.Size = UDim2.new(1, -182, 1, 0)
		boxUser.Font = Enum.Font.GothamMedium
		boxUser.PlaceholderText = "Nick, @usuario ou UserId..."
		boxUser.PlaceholderColor3 = Color3.fromRGB(120, 120, 130)
		boxUser.Text = ""
		boxUser.TextColor3 = Color3.fromRGB(245, 245, 250)
		boxUser.TextSize = 12
		boxUser.ClearTextOnFocus = false
		boxUser.Parent = rowBusca
		Instance.new("UICorner", boxUser).CornerRadius = UDim.new(0, 16)
		Instance.new("UIStroke", boxUser).Color = Color3.fromRGB(40, 40, 48)

		local btnConsultar, _ = criarBotaoPill(rowBusca, "Consultar", false, UDim2.new(0, 84, 1, 0))
		btnConsultar.Position = UDim2.new(1, -176, 0, 0)

		local btnRastrear, stRastrear = criarBotaoPill(rowBusca, "Rastreando", true, UDim2.new(0, 86, 1, 0))
		btnRastrear.Position = UDim2.new(1, -86, 0, 0)

		local btnDropPlayers = Instance.new("TextButton")
		btnDropPlayers.BackgroundColor3 = Color3.fromRGB(10, 10, 13)
		btnDropPlayers.Size = UDim2.new(1, 0, 0, 30)
		btnDropPlayers.LayoutOrder = 2
		btnDropPlayers.Font = Enum.Font.GothamBold
		btnDropPlayers.Text = "   Jogadores no Servidor (" .. #Players:GetPlayers() .. ")"
		btnDropPlayers.TextColor3 = Color3.fromRGB(240, 240, 245)
		btnDropPlayers.TextSize = 11
		btnDropPlayers.TextXAlignment = Enum.TextXAlignment.Left
		btnDropPlayers.Parent = secConsulta
		Instance.new("UICorner", btnDropPlayers).CornerRadius = UDim.new(0, 15)
		Instance.new("UIStroke", btnDropPlayers).Color = Color3.fromRGB(38, 38, 46)

		local lblArrowDrop = Instance.new("TextLabel")
		lblArrowDrop.BackgroundTransparency = 1
		lblArrowDrop.Position = UDim2.new(1, -26, 0, 0)
		lblArrowDrop.Size = UDim2.new(0, 20, 1, 0)
		lblArrowDrop.Font = Enum.Font.GothamBold
		lblArrowDrop.Text = "▼"
		lblArrowDrop.TextColor3 = Color3.fromRGB(200, 200, 210)
		lblArrowDrop.TextSize = 10
		lblArrowDrop.Parent = btnDropPlayers

		local listDropPlayers = Instance.new("ScrollingFrame")
		listDropPlayers.BackgroundColor3 = Color3.fromRGB(12, 12, 15)
		listDropPlayers.Size = UDim2.new(1, 0, 0, 120)
		listDropPlayers.Visible = false
		listDropPlayers.LayoutOrder = 3
		listDropPlayers.ScrollingEnabled = true
		listDropPlayers.Active = true
		listDropPlayers.ClipsDescendants = true
		listDropPlayers.ScrollingDirection = Enum.ScrollingDirection.Y
		listDropPlayers.CanvasSize = UDim2.new(0, 0, 0, 0)
		listDropPlayers.AutomaticCanvasSize = Enum.AutomaticSize.Y
		listDropPlayers.ScrollBarThickness = 4
		listDropPlayers.ScrollBarImageColor3 = Color3.fromRGB(220, 220, 230)
		listDropPlayers.Parent = secConsulta
		Instance.new("UICorner", listDropPlayers).CornerRadius = UDim.new(0, 10)
		Instance.new("UIStroke", listDropPlayers).Color = Color3.fromRGB(42, 42, 52)
		local layDrop = Instance.new("UIListLayout", listDropPlayers)
		layDrop.Padding = UDim.new(0, 3)
		local padDrop = Instance.new("UIPadding", listDropPlayers)
		padDrop.PaddingTop = UDim.new(0, 4)
		padDrop.PaddingBottom = UDim.new(0, 4)
		padDrop.PaddingLeft = UDim.new(0, 6)
		padDrop.PaddingRight = UDim.new(0, 6)

		local rowRecentes = Instance.new("Frame")
		rowRecentes.BackgroundTransparency = 1
		rowRecentes.Size = UDim2.new(1, 0, 0, 24)
		rowRecentes.LayoutOrder = 4
		rowRecentes.Parent = secConsulta

		local lblRec = Instance.new("TextLabel")
		lblRec.BackgroundTransparency = 1
		lblRec.Size = UDim2.new(0, 58, 1, 0)
		lblRec.Font = Enum.Font.GothamBold
		lblRec.Text = "Recentes:"
		lblRec.TextColor3 = Color3.fromRGB(165, 165, 175)
		lblRec.TextSize = 11
		lblRec.TextXAlignment = Enum.TextXAlignment.Left
		lblRec.Parent = rowRecentes

		local scrollRec = Instance.new("ScrollingFrame")
		scrollRec.BackgroundTransparency = 1
		scrollRec.Position = UDim2.new(0, 60, 0, 0)
		scrollRec.Size = UDim2.new(1, -60, 1, 0)
		scrollRec.CanvasSize = UDim2.new(0, 0, 0, 0)
		scrollRec.AutomaticCanvasSize = Enum.AutomaticSize.X
		scrollRec.ScrollBarThickness = 2
		scrollRec.Parent = rowRecentes
		local layRec = Instance.new("UIListLayout", scrollRec)
		layRec.FillDirection = Enum.FillDirection.Horizontal
		layRec.Padding = UDim.new(0, 5)

		local cardPerfil = Instance.new("Frame")
		cardPerfil.BackgroundColor3 = Color3.fromRGB(11, 11, 14)
		cardPerfil.Size = UDim2.new(1, 0, 0, 74)
		cardPerfil.LayoutOrder = 5
		cardPerfil.Parent = secConsulta
		Instance.new("UICorner", cardPerfil).CornerRadius = UDim.new(0, 10)
		Instance.new("UIStroke", cardPerfil).Color = Color3.fromRGB(34, 34, 42)

		local imgAvatar = Instance.new("ImageLabel")
		imgAvatar.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
		imgAvatar.Position = UDim2.new(0, 8, 0.5, -29)
		imgAvatar.Size = UDim2.new(0, 58, 0, 58)
		imgAvatar.Image = ""
		imgAvatar.Parent = cardPerfil
		Instance.new("UICorner", imgAvatar).CornerRadius = UDim.new(0, 10)
		Instance.new("UIStroke", imgAvatar).Color = Color3.fromRGB(48, 48, 58)

		local lblNomePerfil = Instance.new("TextLabel")
		lblNomePerfil.BackgroundTransparency = 1
		lblNomePerfil.Position = UDim2.new(0, 74, 0, 7)
		lblNomePerfil.Size = UDim2.new(1, -80, 0, 16)
		lblNomePerfil.Font = Enum.Font.GothamBold
		lblNomePerfil.Text = "Nenhum alvo selecionado"
		lblNomePerfil.TextColor3 = Color3.fromRGB(245, 245, 250)
		lblNomePerfil.TextSize = 12
		lblNomePerfil.TextXAlignment = Enum.TextXAlignment.Left
		lblNomePerfil.Parent = cardPerfil

		local lblMetaPerfil = Instance.new("TextLabel")
		lblMetaPerfil.BackgroundTransparency = 1
		lblMetaPerfil.Position = UDim2.new(0, 74, 0, 24)
		lblMetaPerfil.Size = UDim2.new(1, -80, 0, 14)
		lblMetaPerfil.Font = Enum.Font.Gotham
		lblMetaPerfil.Text = "ID: --- • Criação: --- • Status: ---"
		lblMetaPerfil.TextColor3 = Color3.fromRGB(175, 175, 185)
		lblMetaPerfil.TextSize = 10
		lblMetaPerfil.TextXAlignment = Enum.TextXAlignment.Left
		lblMetaPerfil.Parent = cardPerfil

		local lblSocialPerfil = Instance.new("TextLabel")
		lblSocialPerfil.BackgroundTransparency = 1
		lblSocialPerfil.Position = UDim2.new(0, 74, 0, 39)
		lblSocialPerfil.Size = UDim2.new(1, -80, 0, 14)
		lblSocialPerfil.Font = Enum.Font.Gotham
		lblSocialPerfil.Text = "Amigos: --- • Seguidores: --- • Seguindo: ---"
		lblSocialPerfil.TextColor3 = Color3.fromRGB(175, 175, 185)
		lblSocialPerfil.TextSize = 10
		lblSocialPerfil.TextXAlignment = Enum.TextXAlignment.Left
		lblSocialPerfil.Parent = cardPerfil

		local lblExNicks = Instance.new("TextLabel")
		lblExNicks.BackgroundTransparency = 1
		lblExNicks.Position = UDim2.new(0, 74, 0, 54)
		lblExNicks.Size = UDim2.new(1, -80, 0, 14)
		lblExNicks.Font = Enum.Font.Gotham
		lblExNicks.Text = "Ex-nicks: ---"
		lblExNicks.TextColor3 = Color3.fromRGB(150, 150, 160)
		lblExNicks.TextSize = 10
		lblExNicks.TextXAlignment = Enum.TextXAlignment.Left
		lblExNicks.TextTruncate = Enum.TextTruncate.AtEnd
		lblExNicks.Parent = cardPerfil

		local boxBio = Instance.new("Frame")
		boxBio.BackgroundColor3 = Color3.fromRGB(10, 10, 13)
		boxBio.Size = UDim2.new(1, 0, 0, 34)
		boxBio.LayoutOrder = 6
		boxBio.Parent = secConsulta
		Instance.new("UICorner", boxBio).CornerRadius = UDim.new(0, 8)
		Instance.new("UIStroke", boxBio).Color = Color3.fromRGB(32, 32, 38)

		local lblBio = Instance.new("TextLabel")
		lblBio.BackgroundTransparency = 1
		lblBio.Position = UDim2.new(0, 10, 0, 4)
		lblBio.Size = UDim2.new(1, -20, 1, -8)
		lblBio.Font = Enum.Font.Gotham
		lblBio.Text = "Bio: ---"
		lblBio.TextColor3 = Color3.fromRGB(175, 175, 185)
		lblBio.TextSize = 10
		lblBio.TextWrapped = true
		lblBio.TextXAlignment = Enum.TextXAlignment.Left
		lblBio.Parent = boxBio

		local _, dotAtividade, valAtividade = criarPillInfo(secConsulta, "Atividade", "Aguardando alvo...", 7)
		local _, dotJogoLocal, valJogoLocal = criarPillInfo(secConsulta, "Jogo / Local", "Nenhum", 8)
		local _, dotPlaceJob, valPlaceJob = criarPillInfo(secConsulta, "Place / JobId", "---", 9)
		local _, dotSessao, valSessao = criarPillInfo(secConsulta, "Sessão Local", "Nenhum alvo selecionado", 10)

		local rowAcoes1 = Instance.new("Frame")
		rowAcoes1.BackgroundTransparency = 1
		rowAcoes1.Size = UDim2.new(1, 0, 0, 30)
		rowAcoes1.LayoutOrder = 11
		rowAcoes1.Parent = secConsulta
		local gridAcoes1 = Instance.new("UIGridLayout", rowAcoes1)
		gridAcoes1.CellSize = UDim2.new(0.323, 0, 1, 0)
		gridAcoes1.CellPadding = UDim2.new(0.015, 0, 0, 0)

		local btnEntrarSrv, stEntrarSrv = criarBotaoPill(rowAcoes1, "Entrar no Servidor", false)
		local btnIrAte, _ = criarBotaoPill(rowAcoes1, "Ir até Jogador", false)
		local btnEspectar, stEspectar = criarBotaoPill(rowAcoes1, "Espectar", false)

		local rowAcoes2 = Instance.new("Frame")
		rowAcoes2.BackgroundTransparency = 1
		rowAcoes2.Size = UDim2.new(1, 0, 0, 28)
		rowAcoes2.LayoutOrder = 12
		rowAcoes2.Parent = secConsulta
		local gridAcoes2 = Instance.new("UIGridLayout", rowAcoes2)
		gridAcoes2.CellSize = UDim2.new(0.323, 0, 1, 0)
		gridAcoes2.CellPadding = UDim2.new(0.015, 0, 0, 0)

		local btnCopyUid, _ = criarBotaoPill(rowAcoes2, "Copiar UserId", true)
		local btnCopyJob, _ = criarBotaoPill(rowAcoes2, "Copiar JobId", false)
		local btnCopyPlace, _ = criarBotaoPill(rowAcoes2, "Copiar PlaceId", false)

		-- =========================================================================
		-- SEÇÃO 2: OBSERVAÇÃO, ESP & HOLOGRAMA 3D (LayoutOrder = 2)
		-- =========================================================================
		local secHolo = criarCardSpy("OBSERVAÇÃO, ESP & HOLOGRAMA 3D", 2)

		local rowCamModes = Instance.new("Frame")
		rowCamModes.BackgroundTransparency = 1
		rowCamModes.Size = UDim2.new(1, 0, 0, 28)
		rowCamModes.LayoutOrder = 1
		rowCamModes.Parent = secHolo
		local gridCam = Instance.new("UIGridLayout", rowCamModes)
		gridCam.CellSize = UDim2.new(0.24, 0, 1, 0)
		gridCam.CellPadding = UDim2.new(0.013, 0, 0, 0)

		local btnOrbita, stOrbita = criarBotaoPill(rowCamModes, "Órbita", false)
		local btn1Pessoa, st1Pessoa = criarBotaoPill(rowCamModes, "1ª Pessoa", false)
		local btnFreecam, stFreecam = criarBotaoPill(rowCamModes, "Freecam", false)
		local btnResetCam, _ = criarBotaoPill(rowCamModes, "Reset Cam", false)

		local rowEsp = Instance.new("Frame")
		rowEsp.BackgroundTransparency = 1
		rowEsp.Size = UDim2.new(1, 0, 0, 28)
		rowEsp.LayoutOrder = 2
		rowEsp.Parent = secHolo
		local gridEsp = Instance.new("UIGridLayout", rowEsp)
		gridEsp.CellSize = UDim2.new(0.49, 0, 1, 0)
		gridEsp.CellPadding = UDim2.new(0.02, 0, 0, 0)

		local btnEspToggle, stEspToggle = criarBotaoPill(rowEsp, "ESP / Highlight: ON", true)
		local btnEspCor, _ = criarBotaoPill(rowEsp, "Cor: Vermelho", true)

		local areaHolo = Instance.new("Frame")
		areaHolo.BackgroundTransparency = 1
		areaHolo.Size = UDim2.new(1, 0, 0, 232)
		areaHolo.LayoutOrder = 3
		areaHolo.Parent = secHolo

		local holoBox = Instance.new("Frame")
		holoBox.BackgroundColor3 = Color3.fromRGB(16, 17, 24)
		holoBox.Size = UDim2.new(0, 152, 1, 0)
		holoBox.ClipsDescendants = true
		holoBox.Parent = areaHolo
		Instance.new("UICorner", holoBox).CornerRadius = UDim.new(0, 10)
		local stHoloBox = Instance.new("UIStroke", holoBox)
		stHoloBox.Color = Color3.fromRGB(115, 65, 220)
		stHoloBox.Thickness = 1.3

		-- Fundo do Perfil dentro do Mini Holograma
		local bgHoloMini = Instance.new("ImageLabel")
		bgHoloMini.Name = "HoloProfileBg"
		bgHoloMini.BackgroundColor3 = Color3.fromRGB(22, 24, 32)
		bgHoloMini.BackgroundTransparency = 0
		bgHoloMini.Position = UDim2.new(0, 4, 0, 22)
		bgHoloMini.Size = UDim2.new(1, -8, 1, -82)
		bgHoloMini.ScaleType = Enum.ScaleType.Crop
		bgHoloMini.Image = ""
		bgHoloMini.ZIndex = 1
		bgHoloMini.Parent = holoBox
		Instance.new("UICorner", bgHoloMini).CornerRadius = UDim.new(0, 8)

		local lblHoloNick = Instance.new("TextLabel")
		lblHoloNick.BackgroundTransparency = 1
		lblHoloNick.Position = UDim2.new(0, 8, 0, 5)
		lblHoloNick.Size = UDim2.new(1, -34, 0, 16)
		lblHoloNick.Font = Enum.Font.GothamBold
		lblHoloNick.Text = "HOLOGRAMA"
		lblHoloNick.TextColor3 = Color3.fromRGB(185, 135, 255)
		lblHoloNick.TextSize = 11
		lblHoloNick.TextXAlignment = Enum.TextXAlignment.Left
		lblHoloNick.TextTruncate = Enum.TextTruncate.AtEnd
		lblHoloNick.ZIndex = 3
		lblHoloNick.Parent = holoBox

		local btnExpandirHolo = Instance.new("TextButton")
		btnExpandirHolo.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
		btnExpandirHolo.Position = UDim2.new(1, -24, 0, 4)
		btnExpandirHolo.Size = UDim2.new(0, 18, 0, 18)
		btnExpandirHolo.Font = Enum.Font.GothamBold
		btnExpandirHolo.Text = "⤢"
		btnExpandirHolo.TextColor3 = Color3.fromRGB(235, 235, 245)
		btnExpandirHolo.TextSize = 11
		btnExpandirHolo.ZIndex = 3
		btnExpandirHolo.Parent = holoBox
		Instance.new("UICorner", btnExpandirHolo).CornerRadius = UDim.new(0, 5)

		local vpMini = Instance.new("ViewportFrame")
		vpMini.BackgroundTransparency = 1
		vpMini.Position = UDim2.new(0, 4, 0, 22)
		vpMini.Size = UDim2.new(1, -8, 1, -82)
		vpMini.Ambient = Color3.fromRGB(225, 225, 235)
		vpMini.LightColor = Color3.fromRGB(255, 255, 255)
		vpMini.LightDirection = Vector3.new(-0.3, -0.5, 1)
		vpMini.ZIndex = 2
		vpMini.Parent = holoBox

		local worldMini = Instance.new("WorldModel")
		worldMini.Parent = vpMini
		local camMini = Instance.new("Camera")
		camMini.FieldOfView = 38
		camMini.Parent = vpMini
		vpMini.CurrentCamera = camMini

		local btnAutoGirar, stAutoGirar = criarBotaoPill(holoBox, "Auto-Girar", false, UDim2.new(0.47, 0, 0, 24))
		btnAutoGirar.Position = UDim2.new(0.03, 0, 1, -54)
		btnAutoGirar.TextSize = 10
		btnAutoGirar.ZIndex = 3

		local btnAnguloHolo, _ = criarBotaoPill(holoBox, "Frente", true, UDim2.new(0.47, 0, 0, 24))
		btnAnguloHolo.Position = UDim2.new(0.50, 0, 1, -54)
		btnAnguloHolo.TextSize = 10
		btnAnguloHolo.ZIndex = 3

		local btnSkinModo, _ = criarBotaoPill(holoBox, "Skin: [PERFIL] / Jogo", false, UDim2.new(0.94, 0, 0, 24))
		btnSkinModo.Position = UDim2.new(0.03, 0, 1, -27)
		btnSkinModo.TextSize = 10
		btnSkinModo.ZIndex = 3

		local colHoloInfo = Instance.new("Frame")
		colHoloInfo.BackgroundTransparency = 1
		colHoloInfo.Position = UDim2.new(0, 158, 0, 0)
		colHoloInfo.Size = UDim2.new(1, -158, 1, 0)
		colHoloInfo.Parent = areaHolo
		local layColInfo = Instance.new("UIListLayout", colHoloInfo)
		layColInfo.SortOrder = Enum.SortOrder.LayoutOrder
		layColInfo.Padding = UDim.new(0, 5)

		local _, _, valDistVel = criarPillInfo(colHoloInfo, "Distância", "---", 1)
		local _, _, valCamStatus = criarPillInfo(colHoloInfo, "Câmera", "Padrão (Seu Avatar)", 2)
		local _, _, valPresencaSala = criarPillInfo(colHoloInfo, "Presença", "---", 3)
		local _, _, valEspStatus = criarPillInfo(colHoloInfo, "ESP Status", "Aguardando alvo...", 4)
		local _, _, valSkinAtiva = criarPillInfo(colHoloInfo, "Skin Ativa", "---", 5)

		local boxDicas = Instance.new("Frame")
		boxDicas.BackgroundColor3 = Color3.fromRGB(10, 10, 13)
		boxDicas.Size = UDim2.new(1, 0, 0, 62)
		boxDicas.LayoutOrder = 6
		boxDicas.Parent = colHoloInfo
		Instance.new("UICorner", boxDicas).CornerRadius = UDim.new(0, 8)
		Instance.new("UIStroke", boxDicas).Color = Color3.fromRGB(32, 32, 38)

		local lblDicas = Instance.new("TextLabel")
		lblDicas.BackgroundTransparency = 1
		lblDicas.Position = UDim2.new(0, 8, 0, 4)
		lblDicas.Size = UDim2.new(1, -16, 1, -8)
		lblDicas.Font = Enum.Font.Gotham
		lblDicas.Text = "Controles:\n• Scroll sobre o holograma dá zoom\n• Arraste gira • [+] expande no painel\n• Freecam: WASD + Q/E + Botão Direito"
		lblDicas.TextColor3 = Color3.fromRGB(165, 165, 175)
		lblDicas.TextSize = 9
		lblDicas.TextWrapped = true
		lblDicas.TextXAlignment = Enum.TextXAlignment.Left
		lblDicas.Parent = boxDicas

		local _, dotHoloFooter, valHoloFooter = criarPillInfo(secHolo, "Holograma 3D", "[PERFIL] Frente • Zoom 72%", 4)
		dotHoloFooter.BackgroundColor3 = Color3.fromRGB(65, 245, 115)

		-- MODAL EXPANDIDO DO HOLOGRAMA 3D
		local modalHolo = Instance.new("Frame")
		modalHolo.Name = "VoidHoloExpandedModal"
		modalHolo.BackgroundColor3 = Color3.fromRGB(12, 13, 18)
		modalHolo.Position = UDim2.new(0.03, 0, 0.05, 0)
		modalHolo.Size = UDim2.new(0.94, 0, 0.90, 0)
		modalHolo.Visible = false
		modalHolo.ZIndex = 90
		modalHolo.Parent = guiRoot
		Instance.new("UICorner", modalHolo).CornerRadius = UDim.new(0, 12)
		local stModal = Instance.new("UIStroke", modalHolo)
		stModal.Color = Color3.fromRGB(0, 195, 255)
		stModal.Thickness = 1.5

		local lblModalTitle = Instance.new("TextLabel")
		lblModalTitle.BackgroundTransparency = 1
		lblModalTitle.Position = UDim2.new(0, 14, 0, 8)
		lblModalTitle.Size = UDim2.new(1, -50, 0, 22)
		lblModalTitle.Font = Enum.Font.GothamBold
		lblModalTitle.Text = "HOLOGRAMA 3D EXPANDIDO"
		lblModalTitle.TextColor3 = Color3.fromRGB(235, 240, 250)
		lblModalTitle.TextSize = 12
		lblModalTitle.TextXAlignment = Enum.TextXAlignment.Left
		lblModalTitle.ZIndex = 91
		lblModalTitle.Parent = modalHolo

		local btnFecharModal = Instance.new("TextButton")
		btnFecharModal.BackgroundColor3 = Color3.fromRGB(220, 55, 55)
		btnFecharModal.Position = UDim2.new(1, -30, 0, 8)
		btnFecharModal.Size = UDim2.new(0, 22, 0, 22)
		btnFecharModal.Font = Enum.Font.GothamBold
		btnFecharModal.Text = "X"
		btnFecharModal.TextColor3 = Color3.fromRGB(255, 255, 255)
		btnFecharModal.TextSize = 11
		btnFecharModal.ZIndex = 92
		btnFecharModal.Parent = modalHolo
		Instance.new("UICorner", btnFecharModal).CornerRadius = UDim.new(0, 6)

		-- Fundo do Perfil no Modal Expandido
		local bgHoloBig = Instance.new("ImageLabel")
		bgHoloBig.Name = "HoloBigProfileBg"
		bgHoloBig.BackgroundColor3 = Color3.fromRGB(22, 24, 32)
		bgHoloBig.BackgroundTransparency = 0
		bgHoloBig.Position = UDim2.new(0, 10, 0, 34)
		bgHoloBig.Size = UDim2.new(1, -20, 1, -76)
		bgHoloBig.ScaleType = Enum.ScaleType.Crop
		bgHoloBig.Image = ""
		bgHoloBig.ZIndex = 91
		bgHoloBig.Parent = modalHolo
		Instance.new("UICorner", bgHoloBig).CornerRadius = UDim.new(0, 8)

		local vpBig = Instance.new("ViewportFrame")
		vpBig.BackgroundTransparency = 1
		vpBig.Position = UDim2.new(0, 10, 0, 34)
		vpBig.Size = UDim2.new(1, -20, 1, -76)
		vpBig.Ambient = Color3.fromRGB(240, 240, 250)
		vpBig.LightColor = Color3.fromRGB(255, 255, 255)
		vpBig.LightDirection = Vector3.new(-0.3, -0.5, 1)
		vpBig.ZIndex = 92
		vpBig.Parent = modalHolo
		Instance.new("UICorner", vpBig).CornerRadius = UDim.new(0, 8)

		local worldBig = Instance.new("WorldModel")
		worldBig.Parent = vpBig
		local camBig = Instance.new("Camera")
		camBig.FieldOfView = 38
		camBig.Parent = vpBig
		vpBig.CurrentCamera = camBig

		local barBigBtns = Instance.new("Frame")
		barBigBtns.BackgroundTransparency = 1
		barBigBtns.Position = UDim2.new(0, 10, 1, -36)
		barBigBtns.Size = UDim2.new(1, -20, 0, 28)
		barBigBtns.ZIndex = 93
		barBigBtns.Parent = modalHolo
		local gridBigBtns = Instance.new("UIGridLayout", barBigBtns)
		gridBigBtns.CellSize = UDim2.new(0.325, 0, 1, 0)
		gridBigBtns.CellPadding = UDim2.new(0.012, 0, 0, 0)

		local btnBigSkin, _ = criarBotaoPill(barBigBtns, "Skin: [PERFIL] / Jogo", false)
		btnBigSkin.ZIndex = 94
		local btnBigAngulo, _ = criarBotaoPill(barBigBtns, "Frente", false)
		btnBigAngulo.ZIndex = 94
		local btnBigAutoSpin, _ = criarBotaoPill(barBigBtns, "Auto-Girar", false)
		btnBigAutoSpin.ZIndex = 94

		-- =========================================================================
		-- SEÇÃO 3: INSPEÇÃO, ANIMAÇÕES & TELEMETRIA (LayoutOrder = 3)
		-- =========================================================================
		local secLogs = criarCardSpy("INSPEÇÃO, ANIMAÇÕES & TELEMETRIA", 3)

		local _, dotRemoteAdmin, valRemoteAdmin = criarPillInfo(secLogs, "Remote admin re", "Buscando 'admin re'...", 1)

		local rowFiltroLogs = Instance.new("Frame")
		rowFiltroLogs.BackgroundTransparency = 1
		rowFiltroLogs.Size = UDim2.new(1, 0, 0, 28)
		rowFiltroLogs.LayoutOrder = 2
		rowFiltroLogs.Parent = secLogs
		local gridFiltroLogs = Instance.new("UIGridLayout", rowFiltroLogs)
		gridFiltroLogs.CellSize = UDim2.new(0.323, 0, 1, 0)
		gridFiltroLogs.CellPadding = UDim2.new(0.015, 0, 0, 0)

		local btnEscopoLogs, _ = criarBotaoPill(rowFiltroLogs, "Escopo: Jogador / [GERAL]", true)
		local btnLimparCmds, _ = criarBotaoPill(rowFiltroLogs, "Limpar Comandos", true)
		local btnLimparEventos, _ = criarBotaoPill(rowFiltroLogs, "Limpar Logs", true)

		local rowCoordLogs = Instance.new("Frame")
		rowCoordLogs.BackgroundTransparency = 1
		rowCoordLogs.Size = UDim2.new(1, 0, 0, 28)
		rowCoordLogs.LayoutOrder = 3
		rowCoordLogs.Parent = secLogs
		local gridCoordLogs = Instance.new("UIGridLayout", rowCoordLogs)
		gridCoordLogs.CellSize = UDim2.new(0.49, 0, 1, 0)
		gridCoordLogs.CellPadding = UDim2.new(0.02, 0, 0, 0)

		local btnCopiarCoord, _ = criarBotaoPill(rowCoordLogs, "Copiar Coord", true)
		local btnIrUltimoCoord, _ = criarBotaoPill(rowCoordLogs, "Ir p/ Último", true)

		local function criarCaixaLog(tituloCaixa, ordem)
			local lblT = Instance.new("TextLabel")
			lblT.BackgroundTransparency = 1
			lblT.Size = UDim2.new(1, 0, 0, 16)
			lblT.LayoutOrder = ordem
			lblT.Font = Enum.Font.GothamBold
			lblT.Text = tituloCaixa
			lblT.TextColor3 = Color3.fromRGB(235, 235, 242)
			lblT.TextSize = 11
			lblT.TextXAlignment = Enum.TextXAlignment.Left
			lblT.Parent = secLogs

			local box = Instance.new("ScrollingFrame")
			box.BackgroundColor3 = Color3.fromRGB(10, 10, 13)
			box.Size = UDim2.new(1, 0, 0, 115)
			box.LayoutOrder = ordem + 1
			box.ScrollingEnabled = true
			box.Active = true
			box.ClipsDescendants = true
			box.ScrollingDirection = Enum.ScrollingDirection.Y
			box.CanvasSize = UDim2.new(0, 0, 0, 115)
			box.AutomaticCanvasSize = Enum.AutomaticSize.None
			box.ScrollBarThickness = 4
			box.ScrollBarImageColor3 = Color3.fromRGB(220, 220, 230)
			box.ScrollBarImageTransparency = 0.2
			box.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
			box.Parent = secLogs
			Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)
			Instance.new("UIStroke", box).Color = Color3.fromRGB(34, 34, 42)

			local pad = Instance.new("UIPadding", box)
			pad.PaddingTop = UDim.new(0, 6)
			pad.PaddingBottom = UDim.new(0, 6)
			pad.PaddingLeft = UDim.new(0, 8)
			pad.PaddingRight = UDim.new(0, 8)

			local txt = Instance.new("TextLabel")
			txt.BackgroundTransparency = 1
			txt.Size = UDim2.new(1, 0, 0, 100)
			txt.Font = Enum.Font.Code
			txt.Text = "Aguardando registros..."
			txt.TextColor3 = Color3.fromRGB(190, 190, 200)
			txt.TextSize = 10
			txt.TextWrapped = true
			txt.TextXAlignment = Enum.TextXAlignment.Left
			txt.TextYAlignment = Enum.TextYAlignment.Top
			txt.Parent = box

			return lblT, txt, box
		end

		local lblBoxCmds, txtBoxCmds, boxCmds = criarCaixaLog("Comandos Executados • [GERAL] (Todos do Servidor)", 4)
		local lblBoxEventos, txtBoxEventos, boxEventos = criarCaixaLog("Registro de Eventos • [GERAL] (Todos do Servidor)", 6)
		local lblBoxChat, txtBoxChat, boxChat = criarCaixaLog("Histórico de Chat • [GERAL] (Sem Limite)", 8)

		local function atualizarAlturaCanvasCaixa(box, txt)
			if not box or not txt then return end
			local largura = math.max(120, box.AbsoluteSize.X - 24)
			local bounds = TextService:GetTextSize(txt.Text, txt.TextSize, txt.Font, Vector2.new(largura, 100000))
			local altTexto = math.max(100, bounds.Y + 8)
			txt.Size = UDim2.new(1, 0, 0, altTexto)
			box.CanvasSize = UDim2.new(0, 0, 0, altTexto + 14)
		end

		-- =========================================================================
		-- BLOQUEIO DO ZOOM DA CÂMERA DO JOGO QUANDO O MOUSE ESTIVER SOBRE O HOLOGRAMA
		-- =========================================================================
		local savedMinZoom = LocalPlayer.CameraMinZoomDistance
		local savedMaxZoom = LocalPlayer.CameraMaxZoomDistance
		local cameraZoomLocked = false

		local function setLockGameCameraZoom(lock)
			if lock and not cameraZoomLocked then
				savedMinZoom = LocalPlayer.CameraMinZoomDistance
				savedMaxZoom = LocalPlayer.CameraMaxZoomDistance
				local cam = workspace.CurrentCamera
				local head = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Head")
				local curDist = (cam and head) and (cam.CFrame.Position - head.Position).Magnitude or 12
				curDist = math.clamp(curDist, math.max(0.5, savedMinZoom), math.max(1, savedMaxZoom))
				LocalPlayer.CameraMinZoomDistance = curDist
				LocalPlayer.CameraMaxZoomDistance = curDist
				cameraZoomLocked = true
			elseif not lock and cameraZoomLocked then
				LocalPlayer.CameraMinZoomDistance = savedMinZoom
				LocalPlayer.CameraMaxZoomDistance = savedMaxZoom
				cameraZoomLocked = false
			end
		end

		-- =========================================================================
		-- SCROLL INDEPENDENTE PARA DROPDOWN, CAIXAS DE LOG E ABA SPY
		-- =========================================================================
		local function pontoDentroDe(guiObj, x, y)
			if not guiObj or not guiObj.Visible then return false end
			local cur = guiObj
			while cur and cur:IsA("GuiObject") do
				if not cur.Visible then return false end
				cur = cur.Parent
			end
			local pos = guiObj.AbsolutePosition
			local sz = guiObj.AbsoluteSize
			return x >= pos.X and x <= (pos.X + sz.X) and y >= pos.Y and y <= (pos.Y + sz.Y)
		end

		local function obterPosicaoMouse(inp)
			local mx = inp and inp.Position and inp.Position.X or 0
			local my = inp and inp.Position and inp.Position.Y or 0
			if mx == 0 and my == 0 then
				local mLoc = UserInputService:GetMouseLocation()
				local inset = GuiService:GetGuiInset()
				mx, my = mLoc.X - inset.X, mLoc.Y - inset.Y
			end
			return mx, my
		end

		local function tentarRolarCaixaInterna(scrollBox, txtLabel, deltaZ)
			if not scrollBox then return false end
			atualizarAlturaCanvasCaixa(scrollBox, txtLabel)
			local maxSub = math.max(0, scrollBox.CanvasSize.Y.Offset - scrollBox.AbsoluteWindowSize.Y)
			if maxSub > 0 then
				local novoSubY = math.clamp(scrollBox.CanvasPosition.Y - (deltaZ * 36), 0, maxSub)
				scrollBox.CanvasPosition = Vector2.new(0, novoSubY)
			end
			return true
		end

		regSpyConn(UserInputService.InputChanged:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseMovement then
				local mx, my = obterPosicaoMouse(inp)
				local sobreHolo = pontoDentroDe(vpMini, mx, my) or (modalHolo.Visible and pontoDentroDe(modalHolo, mx, my))
				setLockGameCameraZoom(sobreHolo)
			elseif inp.UserInputType == Enum.UserInputType.MouseWheel then
				local mx, my = obterPosicaoMouse(inp)

				-- Se estiver sobre o modal expandido do holograma, dá zoom apenas no holograma
				if modalHolo.Visible and pontoDentroDe(modalHolo, mx, my) then
					setLockGameCameraZoom(true)
					spyState.holoZoom = math.clamp(spyState.holoZoom - inp.Position.Z * 0.65, 2.2, 14)
					return
				end

				if not pSpy.Visible then
					setLockGameCameraZoom(false)
					return
				end

				if pontoDentroDe(pSpy, mx, my) then
					-- Se estiver sobre o mini holograma, dá zoom apenas nele e não rola a página nem a câmera
					if pontoDentroDe(vpMini, mx, my) then
						setLockGameCameraZoom(true)
						spyState.holoZoom = math.clamp(spyState.holoZoom - inp.Position.Z * 0.65, 2.2, 14)
						return
					end

					setLockGameCameraZoom(false)

					-- Se estiver dentro da lista "Jogadores no Servidor", rola somente a lista!
					if listDropPlayers.Visible and pontoDentroDe(listDropPlayers, mx, my) then
						local maxDrop = math.max(0, listDropPlayers.AbsoluteCanvasSize.Y - listDropPlayers.AbsoluteWindowSize.Y)
						if maxDrop <= 0 then
							maxDrop = math.max(0, layDrop.AbsoluteContentSize.Y + 8 - listDropPlayers.AbsoluteWindowSize.Y)
						end
						if maxDrop > 0 then
							local novoDropY = math.clamp(listDropPlayers.CanvasPosition.Y - (inp.Position.Z * 32), 0, maxDrop)
							listDropPlayers.CanvasPosition = Vector2.new(0, novoDropY)
						end
						return
					end

					-- Se o ponteiro estiver dentro de alguma das 3 caixas de log, rola somente a caixa
					if pontoDentroDe(boxCmds, mx, my) then
						tentarRolarCaixaInterna(boxCmds, txtBoxCmds, inp.Position.Z)
						return
					elseif pontoDentroDe(boxEventos, mx, my) then
						tentarRolarCaixaInterna(boxEventos, txtBoxEventos, inp.Position.Z)
						return
					elseif pontoDentroDe(boxChat, mx, my) then
						tentarRolarCaixaInterna(boxChat, txtBoxChat, inp.Position.Z)
						return
					end

					-- Caso contrário, rola a aba Spy inteira
					local maxScroll = math.max(0, pSpy.AbsoluteCanvasSize.Y - pSpy.AbsoluteWindowSize.Y)
					if maxScroll <= 0 then
						local totalConteudo = spyMainLayout.AbsoluteContentSize.Y + 24
						pSpy.CanvasSize = UDim2.new(0, 0, 0, totalConteudo)
						maxScroll = math.max(0, totalConteudo - pSpy.AbsoluteWindowSize.Y)
					end

					if maxScroll > 0 then
						local novoY = math.clamp(pSpy.CanvasPosition.Y - (inp.Position.Z * 55), 0, maxScroll)
						pSpy.CanvasPosition = Vector2.new(0, novoY)
					end
				else
					setLockGameCameraZoom(false)
				end
			end
		end))



-- =========================================================================
-- CENÁRIO 3D + LÓGICA DO HOLOGRAMA
-- VOID SPY | R15 NATIVO | CÂMARA HOLOGRÁFICA
-- =========================================================================

local holoRigMini = nil
local holoRigBig = nil
local holoTargetCenter = Vector3.new(0, 0, 0)
local currentLoadedRigUserId = nil
local currentLoadedRigMode = nil

local ContentProvider = game:GetService("ContentProvider")

-- =========================================================================
-- CONFIGURAÇÃO VISUAL
-- =========================================================================

local HOLO = {
    cyan = Color3.fromRGB(0, 229, 255),
    cyanSoft = Color3.fromRGB(0, 120, 175),
    blue = Color3.fromRGB(0, 65, 115),
    dark = Color3.fromRGB(4, 10, 19),
    metal = Color3.fromRGB(12, 19, 29),

    aura = Color3.fromRGB(80, 240, 255),

    wallRadius = 18,
    wallHeight = 12,
    ringSegments = 24
}

bgHoloMini.Image = ""
bgHoloMini.BackgroundColor3 = HOLO.dark

bgHoloBig.Image = ""
bgHoloBig.BackgroundColor3 = HOLO.dark

vpMini.Ambient = Color3.fromRGB(195, 195, 205)
vpMini.LightColor = Color3.fromRGB(255, 255, 255)
vpMini.LightDirection = Vector3.new(0.2, -0.4, 1)

vpBig.Ambient = Color3.fromRGB(195, 195, 205)
vpBig.LightColor = Color3.fromRGB(255, 255, 255)
vpBig.LightDirection = Vector3.new(0.2, -0.4, 1)

-- =========================================================================
-- CRIADOR DE PEÇAS 3D
-- =========================================================================

local function criarPeca(parent, nome, tamanho, cf, cor, material, transparencia)

    local p = Instance.new("Part")

    p.Name = nome
    p.Size = tamanho
    p.CFrame = cf
    p.Color = cor
    p.Material = material or Enum.Material.Neon
    p.Transparency = transparencia or 0

    p.Anchored = true
    p.CanCollide = false
    p.CanTouch = false
    p.CanQuery = false
    p.CastShadow = false

    p.Parent = parent

    return p
end

-- =========================================================================
-- CRIADOR DE ANÉIS HOLOGRÁFICOS
-- =========================================================================

local function criarAnel(
    parent,
    nome,
    raio,
    altura,
    espessura,
    cor,
    transparencia,
    quantidade
)

    quantidade = quantidade or HOLO.ringSegments

    local circunferencia = 2 * math.pi * raio
    local comprimento = (circunferencia / quantidade) * 1.15

    for i = 1, quantidade do

        local angulo = (i / quantidade) * math.pi * 2

        local x = math.cos(angulo) * raio
        local z = math.sin(angulo) * raio

        local pos = Vector3.new(x, altura, z)

        local tangente = Vector3.new(
            -math.sin(angulo),
            0,
            math.cos(angulo)
        )

        local cf = CFrame.lookAt(pos, pos + tangente)

        criarPeca(
            parent,
            nome .. "_" .. i,
            Vector3.new(
                espessura,
                espessura,
                comprimento
            ),
            cf,
            cor,
            Enum.Material.Neon,
            transparencia or 0
        )
    end
end

-- =========================================================================
-- AURA NEON FALSA PARA OS ANÉIS
-- =========================================================================

local function criarAnelComAura(
    parent,
    nome,
    raio,
    altura,
    espessura,
    cor,
    transparencia,
    quantidade
)

    -- Camada externa difusa
    criarAnel(
        parent,
        nome .. "_Aura",
        raio,
        altura,
        espessura + 0.12,
        HOLO.aura,
        0.72,
        quantidade
    )

    -- Camada principal
    criarAnel(
        parent,
        nome,
        raio,
        altura,
        espessura,
        cor,
        transparencia,
        quantidade
    )
end

-- =========================================================================
-- ANÉIS COM VINHETA
-- =========================================================================

local function criarAnelComVinheta(
    parent,
    nome,
    raio,
    altura,
    espessura,
    cor,
    transparenciaBase,
    quantidade
)

    quantidade = quantidade or HOLO.ringSegments

    local circunferencia = 2 * math.pi * raio
    local comprimento = (circunferencia / quantidade) * 1.15

    for i = 1, quantidade do

        local angulo = (i / quantidade) * math.pi * 2

        local x = math.cos(angulo) * raio
        local z = math.sin(angulo) * raio

        local pos = Vector3.new(x, altura, z)

        local tangente = Vector3.new(
            -math.sin(angulo),
            0,
            math.cos(angulo)
        )

        local cf = CFrame.lookAt(pos, pos + tangente)

        -- Esmaecimento nas laterais
        local lateral = math.abs(math.cos(angulo))

        local transparencia = math.max(
            transparenciaBase,
            transparenciaBase + lateral * 0.28
        )

        -- Esmaecimento nas extremidades verticais
        local vertical = math.abs(altura) / 4

        if vertical >= 0.95 then

            transparencia = math.max(transparencia, 0.90)

        elseif vertical >= 0.45 then

            transparencia = math.max(transparencia, 0.82)

        end

        criarPeca(
            parent,
            nome .. "_" .. i,
            Vector3.new(
                espessura,
                espessura,
                comprimento
            ),
            cf,
            cor,
            Enum.Material.Neon,
            math.clamp(transparencia, 0, 1)
        )
    end
end

-- =========================================================================
-- FOCOS DE LUZ SEM GEOMETRIA VISÍVEL
-- =========================================================================

local function criarFocoDeLuz(
    parent,
    nome,
    posicao,
    cor,
    brilho,
    alcance
)

    -- Peça invisível usada apenas como suporte da luz.
    -- Não cria esfera, bola ou núcleo visível.

    local suporte = criarPeca(
        parent,
        nome .. "_Suporte_Invisivel",
        Vector3.new(0.05, 0.05, 0.05),
        CFrame.new(posicao),
        cor,
        Enum.Material.SmoothPlastic,
        1
    )

    local pointLight = Instance.new("PointLight")

    pointLight.Name = nome
    pointLight.Color = cor
    pointLight.Brightness = brilho
    pointLight.Range = alcance
    pointLight.Shadows = false

    pointLight.Parent = suporte

    return pointLight
end

-- =========================================================================
-- REFLEXO DIFUSO NO CHÃO
-- =========================================================================

local function criarReflexoChao(parent)

    local reflexo = criarPeca(
        parent,
        "Holo_Reflexo_Difuso",
        Vector3.new(0.06, 15, 15),
        CFrame.new(0, -3.13, 0)
            * CFrame.Angles(0, 0, math.rad(90)),
        Color3.fromRGB(5, 35, 55),
        Enum.Material.SmoothPlastic,
        0.88
    )

    reflexo.Shape = Enum.PartType.Cylinder

    return reflexo
end

-- =========================================================================
-- PÓDIO INFERIOR
-- =========================================================================

local function criarPodio(parent)

    -- Corpo principal metálico
    local base = criarPeca(
        parent,
        "Holo_Podio_Central",
        Vector3.new(0.48, 6.2, 6.2),
        CFrame.new(0, -2.85, 0)
            * CFrame.Angles(0, 0, math.rad(90)),
        HOLO.metal,
        Enum.Material.Metal
    )

    base.Shape = Enum.PartType.Cylinder

    -- Superfície superior
    local topo = criarPeca(
        parent,
        "Holo_Podio_Superficie",
        Vector3.new(0.12, 5.95, 5.95),
        CFrame.new(0, -2.57, 0)
            * CFrame.Angles(0, 0, math.rad(90)),
        HOLO.dark,
        Enum.Material.SmoothPlastic
    )

    topo.Shape = Enum.PartType.Cylinder

    -- Anel principal com aura
    criarAnelComAura(
        parent,
        "Podio_Anel_Principal",
        3.05,
        -2.72,
        0.09,
        HOLO.cyan,
        0,
        HOLO.ringSegments
    )

    -- Anéis externos
    criarAnelComAura(
        parent,
        "Podio_Anel_Externo_1",
        3.65,
        -2.91,
        0.035,
        HOLO.cyanSoft,
        0.12
    )

    criarAnel(
        parent,
        "Podio_Anel_Externo_2",
        4.15,
        -3.02,
        0.025,
        HOLO.blue,
        0.18
    )

    -- Marcas técnicas ao redor da plataforma
    for i = 1, 32 do

        local angulo = (i / 32) * math.pi * 2

        local raio = 3.85

        local x = math.cos(angulo) * raio
        local z = math.sin(angulo) * raio

        local cf = CFrame.new(x, -2.88, z)
            * CFrame.Angles(0, -angulo, 0)

        criarPeca(
            parent,
            "Podio_Marca_HUD_" .. i,
            Vector3.new(0.055, 0.035, 0.22),
            cf,
            HOLO.cyan,
            Enum.Material.Neon,
            0.2
        )
    end

    -- Grade baixa de contenção
    for i = 1, 24 do

        local angulo = (i / 24) * math.pi * 2

        local raio = 4.0

        local x = math.cos(angulo) * raio
        local z = math.sin(angulo) * raio

        criarPeca(
            parent,
            "Podio_Grade_" .. i,
            Vector3.new(0.035, 0.22, 0.035),
            CFrame.new(x, -2.75, z),
            HOLO.cyanSoft,
            Enum.Material.Neon,
            0.35
        )
    end

    -- Foco de luz na parte traseira da plataforma
    criarFocoDeLuz(
        parent,
        "Podio_Foco_Luz",
        Vector3.new(0, -2.48, -3.02),
        Color3.fromRGB(180, 245, 255),
        2,
        7
    )
end

-- =========================================================================
-- ESTRUTURA SUPERIOR SUSPENSA
-- =========================================================================

local function criarEstruturaSuperior(parent)

    -- Anéis concêntricos suspensos
    criarAnelComAura(
        parent,
        "Teto_Anel_Externo",
        3.1,
        4.15,
        0.07,
        HOLO.cyan,
        0.05
    )

    criarAnel(
        parent,
        "Teto_Anel_Intermediario_1",
        2.55,
        3.95,
        0.055,
        HOLO.cyanSoft,
        0.1
    )

    criarAnel(
        parent,
        "Teto_Anel_Intermediario_2",
        1.95,
        3.72,
        0.045,
        HOLO.cyan,
        0.15
    )

    criarAnel(
        parent,
        "Teto_Anel_Interno",
        1.35,
        3.48,
        0.035,
        HOLO.blue,
        0.12
    )

    -- Pequenas conexões entre os anéis
    for i = 1, 8 do

        local angulo = (i / 8) * math.pi * 2

        local x = math.cos(angulo) * 2.35
        local z = math.sin(angulo) * 2.35

        criarPeca(
            parent,
            "Teto_Conexao_" .. i,
            Vector3.new(0.035, 0.28, 0.035),
            CFrame.new(x, 4.02, z),
            HOLO.cyan,
            Enum.Material.Neon,
            0.2
        )
    end

    -- Foco de luz central superior
    criarFocoDeLuz(
        parent,
        "Teto_Foco_Luz",
        Vector3.new(0, 4.35, 0),
        Color3.fromRGB(200, 250, 255),
        2,
        8
    )
end

-- =========================================================================
-- FEIXE VERTICAL DE PROJEÇÃO
-- =========================================================================

local function criarFeixeProjecao(parent)

    -- Cilindro vertical muito translúcido.
    -- O efeito representa a energia da projeção do avatar.

    local feixe = criarPeca(
        parent,
        "Holo_Feixe_Vertical",
        Vector3.new(5.9, 5.1, 5.1),
        CFrame.new(0, 0.50, 0)
            * CFrame.Angles(0, 0, math.rad(90)),
        HOLO.cyan,
        Enum.Material.Neon,
        0.94
    )

    feixe.Shape = Enum.PartType.Cylinder

    return feixe
end

-- =========================================================================
-- PAREDE CILÍNDRICA HOLOGRÁFICA
-- =========================================================================

local function criarParedeHolografica(parent)

    local raio = HOLO.wallRadius
    local altura = HOLO.wallHeight

    -- Linhas verticais com vinheta nas laterais
    -- Cada linha é dividida em segmentos para permitir
    -- o esmaecimento gradual nas extremidades.

    local segmentosVerticais = 8

    for i = 1, 20 do

        local angulo = (i / 20) * math.pi * 2

        local x = math.cos(angulo) * raio
        local z = math.sin(angulo) * raio

        local lateral = math.abs(math.cos(angulo))

        local transparenciaLateral = 0.48 + lateral * 0.32

        for j = 1, segmentosVerticais do

            local y = -altura / 2
                + (j - 0.5) * (altura / segmentosVerticais)

            local distanciaVertical = math.abs(y) / (altura / 2)

            local transparenciaVertical = distanciaVertical * 0.22

            local transparencia = math.clamp(
                transparenciaLateral + transparenciaVertical,
                0,
                0.95
            )

            local pos = Vector3.new(x, y, z)

            criarPeca(
                parent,
                "Parede_Linha_Vertical_" .. i .. "_" .. j,
                Vector3.new(
                    0.025,
                    altura / segmentosVerticais + 0.025,
                    0.025
                ),
                CFrame.lookAt(pos, Vector3.new(0, y, 0)),
                HOLO.blue,
                Enum.Material.Neon,
                transparencia
            )
        end
    end

    -- Grade horizontal de base
    for i = 1, 5 do

        local y = -4 + (i - 1) * 2

        criarAnelComVinheta(
            parent,
            "Parede_Linha_Horizontal_" .. i,
            raio,
            y,
            0.025,
            HOLO.cyanSoft,
            0.78
        )
    end

    -- Scanlines mais destacadas
    -- Transparência menor para maior destaque visual.
    local scanlineAlturas = {-2, 0, 2}

    for i, y in ipairs(scanlineAlturas) do

        criarAnelComVinheta(
            parent,
            "Parede_Scanline_" .. i,
            raio - 0.035,
            y,
            0.045,
            HOLO.cyan,
            0.45
        )
    end

    -- Faixas digitais secundárias
    for i = 1, 3 do

        local y = -3 + (i - 1) * 3

        criarAnel(
            parent,
            "Parede_Faixa_Digital_" .. i,
            raio - 0.08,
            y,
            0.018,
            HOLO.blue,
            0.35
        )
    end
end

-- =========================================================================
-- MONTAGEM COMPLETA DO CENÁRIO
-- =========================================================================

local function criarCenarioHolograma(world)

    if not world then return end

    local folder = Instance.new("Folder")
    folder.Name = "Holo_Projection_Chamber"
    folder.Parent = world

    -- Reflexo difuso no chão
    criarReflexoChao(folder)

    -- Parede cilíndrica
    criarParedeHolografica(folder)

    -- Plataforma inferior
    criarPodio(folder)

    -- Estrutura superior
    criarEstruturaSuperior(folder)

    -- Feixe vertical
    criarFeixeProjecao(folder)

    return folder
end

-- =========================================================================
-- LIMPEZA DOS RIGS E CENÁRIOS
-- =========================================================================

local function limparRigsHolograma()

    if holoRigMini then

        pcall(function()
            holoRigMini:Destroy()
        end)

        holoRigMini = nil
    end

    if holoRigBig then

        pcall(function()
            holoRigBig:Destroy()
        end)

        holoRigBig = nil
    end

    for _, c in ipairs(worldMini:GetChildren()) do

        pcall(function()
            c:Destroy()
        end)
    end

    for _, c in ipairs(worldBig:GetChildren()) do

        pcall(function()
            c:Destroy()
        end)
    end
end

-- =========================================================================
-- CRIAÇÃO DO RIG R15 NATIVO
-- =========================================================================

local function criarRigR15PorDescricao(desc)

    if not desc then return nil end

    local ok, model = pcall(function()

        return Players:CreateHumanoidModelFromDescription(
            desc,
            Enum.HumanoidRigType.R15
        )

    end)

    if not ok or not model or not model:IsA("Model") then
        return nil
    end

    local hum = model:FindFirstChildOfClass("Humanoid")

    if not hum or hum.RigType ~= Enum.HumanoidRigType.R15 then

        pcall(function()
            model:Destroy()
        end)

        return nil
    end

    return model
end

-- =========================================================================
-- CAPTURA DA APARÊNCIA ATUAL DO JOGADOR
-- =========================================================================

local function criarAvatarDoJogoPorDescricao(plr)

    local ch = plr and plr.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")

    if not hum then return nil end

    local ok, desc = pcall(function()
        return hum:GetAppliedDescription()
    end)

    if not ok or not desc then return nil end

    return criarRigR15PorDescricao(desc)
end

-- =========================================================================
-- POSICIONAMENTO E PREPARAÇÃO DO AVATAR
-- =========================================================================

local function fundirEPosicionarRig(rig, worldDestino, atualizarZoom)

    if not rig or typeof(rig) ~= "Instance"
        or not rig:IsA("Model") then
        return
    end

    rig.Name = "HoloAvatar"

    -- Remove somente elementos desnecessários
    for _, obj in ipairs(rig:GetDescendants()) do

        if obj:IsA("Script")
            or obj:IsA("LocalScript")
            or obj:IsA("Sound")
            or obj:IsA("ForceField")
            or obj:IsA("Tool")
            or obj:IsA("Highlight")
            or obj:IsA("ParticleEmitter")
            or obj:IsA("Beam")
            or obj:IsA("Trail")
            or obj:IsA("BillboardGui") then

            pcall(function()
                obj:Destroy()
            end)
        end
    end

    local hum = rig:FindFirstChildOfClass("Humanoid")
    local hrp = rig:FindFirstChild("HumanoidRootPart")

    if not hum or not hrp or not hrp:IsA("BasePart") then

        pcall(function()
            rig:Destroy()
        end)

        return
    end

    if hum.RigType ~= Enum.HumanoidRigType.R15 then

        pcall(function()
            rig:Destroy()
        end)

        return
    end

    pcall(function()

        hum.DisplayDistanceType =
            Enum.HumanoidDisplayDistanceType.None

        hum.HealthDisplayType =
            Enum.HumanoidHealthDisplayType.AlwaysOff

        hum.AutoRotate = false

    end)

    rig.PrimaryPart = hrp

    -- Preserva as juntas e acessórios nativos
    for _, obj in ipairs(rig:GetDescendants()) do

        if obj:IsA("BasePart") then

            obj.CanCollide = false
            obj.CanTouch = false
            obj.CanQuery = false

            obj.AssemblyLinearVelocity = Vector3.zero
            obj.AssemblyAngularVelocity = Vector3.zero

            pcall(function()
                obj.LocalTransparencyModifier = 0
            end)

            if obj.Name == "HumanoidRootPart" then
                obj.Transparency = 1
            end
        end
    end

    -- Posiciona o avatar
    rig.Parent = worldDestino
    rig:PivotTo(CFrame.new(0, 0, 0))

    -- Ancora somente a raiz
    hrp.Anchored = true

    -- Centralização pelo bounding box
    local boxCFrame, boxSize = rig:GetBoundingBox()

    local centroY = boxCFrame.Position.Y

    -- Altura aprovada
    local alturaExtra = 0.55

    rig:PivotTo(
        rig:GetPivot() + Vector3.new(0, alturaExtra, 0)
    )

    holoTargetCenter = Vector3.new(0, 0, 0)

    -- Zoom original
    local alturaCorpo = math.max(boxSize.Y, 4)

    local fovRad = math.rad(camMini.FieldOfView or 38)

    local distIdeal =
        (alturaCorpo * 0.5 * 1.35) /
        math.tan(fovRad * 0.5)

    if atualizarZoom or not spyState.holoZoom then

        spyState.holoZoom = math.clamp(
            distIdeal,
            6.2,
            10.5
        )
    end
end

-- =========================================================================
-- CARREGAMENTO DO HOLOGRAMA
-- =========================================================================

local function carregarHologramaAlvo(forcar)

    local uid = spyState.targetUserId

    if not uid then

        limparRigsHolograma()

        currentLoadedRigUserId = nil
        currentLoadedRigMode = nil

        valSkinAtiva.Text = "---"

        return
    end

    local plrNaSala = Players:GetPlayerByUserId(uid)

    local modoEfetivo = spyState.holoMode

    if modoEfetivo == "JOGO"
        and (not plrNaSala or not plrNaSala.Character) then

        modoEfetivo = "PERFIL"
    end

    if not forcar
        and currentLoadedRigUserId == uid
        and currentLoadedRigMode == modoEfetivo
        and holoRigMini then

        return
    end

    currentLoadedRigUserId = uid
    currentLoadedRigMode = modoEfetivo

    valSkinAtiva.Text = "Carregando..."

    task.spawn(function()

        local okTotal, errMsg = pcall(function()

            local desc = nil

            -- 1. Aparência atual do jogo
            if modoEfetivo == "JOGO" and plrNaSala then

                local ch = plrNaSala.Character
                local hum = ch and ch:FindFirstChildOfClass("Humanoid")

                if hum then

                    local okDesc, resultado = pcall(function()
                        return hum:GetAppliedDescription()
                    end)

                    if okDesc then
                        desc = resultado
                    end
                end
            end

            -- 2. Aparência oficial do perfil
            if not desc then

                local okDesc, resultado = pcall(function()

                    return Players:GetHumanoidDescriptionFromUserId(uid)

                end)

                if okDesc then
                    desc = resultado
                end
            end

            if spyState.targetUserId ~= uid then
                return
            end

            if not desc then

                valSkinAtiva.Text = "Indisponível"

                return
            end

            -- Criação independente dos dois avatares
            local rigMini = criarRigR15PorDescricao(desc)
            local rigBig = criarRigR15PorDescricao(desc)

            if spyState.targetUserId ~= uid then

                if rigMini then
                    pcall(function()
                        rigMini:Destroy()
                    end)
                end

                if rigBig then
                    pcall(function()
                        rigBig:Destroy()
                    end)
                end

                return
            end

            if not rigMini then

                if rigBig then
                    pcall(function()
                        rigBig:Destroy()
                    end)
                end

                valSkinAtiva.Text = "Indisponível"

                return
            end

            -- Limpa o cenário anterior
            limparRigsHolograma()

            -- Cria os dois cenários 3D
            criarCenarioHolograma(worldMini)
            criarCenarioHolograma(worldBig)

            vpMini.CurrentCamera = camMini
            vpBig.CurrentCamera = camBig

            -- Monta os personagens
            fundirEPosicionarRig(rigMini, worldMini, true)

            holoRigMini = rigMini

            if rigBig then

                fundirEPosicionarRig(
                    rigBig,
                    worldBig,
                    false
                )

                holoRigBig = rigBig
            end

            if modoEfetivo == "JOGO" and plrNaSala then

                valSkinAtiva.Text = "[JOGO] Aparência atual"

            else

                valSkinAtiva.Text = "[PERFIL] Avatar R15"

            end

            -- Pré-carregamento
            pcall(function()
                ContentProvider:PreloadAsync({holoRigMini})
            end)

            if holoRigBig then

                pcall(function()
                    ContentProvider:PreloadAsync({holoRigBig})
                end)
            end

        end)

        if not okTotal then

            valSkinAtiva.Text = "Erro ao montar"

            warn("[VoidSpy Holograma]:", errMsg)

        end
    end)
end

-- =========================================================================
-- PRESETS DE ÂNGULO
-- =========================================================================

local presetsHolo = {

    {nome = "Frente", yaw = 0, pitch = 6},
    {nome = "Lado Dir.", yaw = 90, pitch = 6},
    {nome = "Costas", yaw = 180, pitch = 6},
    {nome = "Lado Esq.", yaw = -90, pitch = 6}

}

local presetIndex = 1

-- =========================================================================
-- CÂMERA 3D
-- =========================================================================

local function atualizarCameraHolograma()

    local radYaw = math.rad(spyState.holoYaw)
    local radPitch = math.rad(spyState.holoPitch)

    local dist = math.clamp(
        spyState.holoZoom,
        2.5,
        16
    )

    local offset = Vector3.new(

        math.sin(radYaw) * math.cos(radPitch) * dist,

        math.sin(radPitch) * dist,

        -math.cos(radYaw) * math.cos(radPitch) * dist

    )

    local camCF = CFrame.lookAt(
        holoTargetCenter + offset,
        holoTargetCenter
    )

    camMini.CFrame = camCF
    camBig.CFrame = camCF

    local zoomPct = math.floor(

        math.clamp(
            (16 - dist) / (16 - 2.5) * 100,
            10,
            100
        )

    )

    valHoloFooter.Text = string.format(
        "[%s] %s • Zoom %d%%",
        spyState.holoMode,
        spyState.holoPreset,
        zoomPct
    )
end

-- =========================================================================
-- INTERAÇÃO COM O VIEWPORT
-- =========================================================================

local function conectarInteracaoViewport(vp)

    local dragging = false
    local lastPos = Vector2.new()

    regSpyConn(vp.InputBegan:Connect(function(inp)

        if inp.UserInputType == Enum.UserInputType.MouseButton1
            or inp.UserInputType == Enum.UserInputType.Touch then

            dragging = true

            lastPos = Vector2.new(
                inp.Position.X,
                inp.Position.Y
            )

            spyState.holoAutoSpin = false

            setBotaoAtivo(btnAutoGirar, stAutoGirar, false)
            setBotaoAtivo(btnBigAutoSpin, nil, false)

        end
    end))

    regSpyConn(UserInputService.InputChanged:Connect(function(inp)

        if dragging
            and (
                inp.UserInputType == Enum.UserInputType.MouseMovement
                or inp.UserInputType == Enum.UserInputType.Touch
            ) then

            local cur = Vector2.new(
                inp.Position.X,
                inp.Position.Y
            )

            local delta = cur - lastPos

            lastPos = cur

            spyState.holoYaw =
                (spyState.holoYaw + delta.X * 0.75) % 360

            spyState.holoPitch = math.clamp(
                spyState.holoPitch + delta.Y * 0.45,
                -65,
                75
            )

            spyState.holoPreset = "Livre"

            btnAnguloHolo.Text = "Livre"
            btnBigAngulo.Text = "Livre"

        end
    end))

    regSpyConn(UserInputService.InputEnded:Connect(function(inp)

        if inp.UserInputType == Enum.UserInputType.MouseButton1
            or inp.UserInputType == Enum.UserInputType.Touch then

            dragging = false

        end
    end))
end

conectarInteracaoViewport(vpMini)
conectarInteracaoViewport(vpBig)

-- =========================================================================
-- ALTERNAR ÂNGULO
-- =========================================================================

local function alternarPresetAngulo()

    presetIndex = (presetIndex % #presetsHolo) + 1

    local p = presetsHolo[presetIndex]

    spyState.holoPreset = p.nome
    spyState.holoYaw = p.yaw
    spyState.holoPitch = p.pitch

    spyState.holoAutoSpin = false

    setBotaoAtivo(btnAutoGirar, stAutoGirar, false)
    setBotaoAtivo(btnBigAutoSpin, nil, false)

    btnAnguloHolo.Text = p.nome
    btnBigAngulo.Text = p.nome
end

regSpyConn(
    btnAnguloHolo.MouseButton1Click:Connect(alternarPresetAngulo)
)

regSpyConn(
    btnBigAngulo.MouseButton1Click:Connect(alternarPresetAngulo)
)

-- =========================================================================
-- ROTAÇÃO AUTOMÁTICA
-- =========================================================================

local function alternarAutoGirar()

    spyState.holoAutoSpin = not spyState.holoAutoSpin

    setBotaoAtivo(
        btnAutoGirar,
        stAutoGirar,
        spyState.holoAutoSpin
    )

    setBotaoAtivo(
        btnBigAutoSpin,
        nil,
        spyState.holoAutoSpin
    )
end

regSpyConn(
    btnAutoGirar.MouseButton1Click:Connect(alternarAutoGirar)
)

regSpyConn(
    btnBigAutoSpin.MouseButton1Click:Connect(alternarAutoGirar)
)

-- =========================================================================
-- ALTERNAR MODO DE SKIN
-- =========================================================================

local function alternarSkinModo()

    spyState.holoMode =
        (spyState.holoMode == "PERFIL") and "JOGO" or "PERFIL"

    local txt = (spyState.holoMode == "PERFIL")
        and "Skin: [PERFIL] / Jogo"
        or "Skin: Perfil / [JOGO]"

    btnSkinModo.Text = txt
    btnBigSkin.Text = txt

    carregarHologramaAlvo(true)
end

regSpyConn(
    btnSkinModo.MouseButton1Click:Connect(alternarSkinModo)
)

regSpyConn(
    btnBigSkin.MouseButton1Click:Connect(alternarSkinModo)
)

-- =========================================================================
-- EXPANDIR HOLOGRAMA
-- =========================================================================

regSpyConn(btnExpandirHolo.MouseButton1Click:Connect(function()

    spyState.holoExpanded = true

    modalHolo.Visible = true

    lblModalTitle.Text =
        "HOLOGRAMA 3D EXPANDIDO — @" ..
        (
            spyState.targetUsername ~= ""
            and spyState.targetUsername
            or "Alvo"
        )

    setLockGameCameraZoom(true)

end))

-- =========================================================================
-- FECHAR HOLOGRAMA
-- =========================================================================

regSpyConn(btnFecharModal.MouseButton1Click:Connect(function()

    spyState.holoExpanded = false

    modalHolo.Visible = false

    setLockGameCameraZoom(false)

end))




		-- =========================================================================
		-- CONSULTA DE PERFIL, JOGO EXTERNO E SERVIDOR (QUALQUER EXPERIÊNCIA)
		-- =========================================================================
		local function resolverUserId(entrada)
			local limpa = tostring(entrada or ""):gsub("^@", ""):gsub("%s+", "")
			if limpa == "" then return nil end
			if tonumber(limpa) then return tonumber(limpa) end
			for _, p in ipairs(Players:GetPlayers()) do
				if p.Name:lower() == limpa:lower() or p.DisplayName:lower() == limpa:lower() then
					return p.UserId
				end
			end
			local resPost = httpPostJson("https://users.roblox.com/v1/usernames/users", {
				usernames = { limpa },
				excludeBannedUsers = false
			})
			if resPost and resPost.data and resPost.data[1] and resPost.data[1].id then
				return resPost.data[1].id
			end
			local okUid, uid = pcall(function()
				return Players:GetUserIdFromNameAsync(limpa)
			end)
			return okUid and uid or nil
		end

		local function buscarInfoJogoPorPlaceId(placeId)
			if not placeId or placeId == 0 then return nil, nil end
			local okMkt, infoMkt = pcall(function()
				return MarketplaceService:GetProductInfo(placeId)
			end)
			if okMkt and infoMkt and infoMkt.Name then
				return infoMkt.Name, placeId
			end
			local uniRes = httpGetJson("https://apis.roblox.com/universes/v1/places/" .. tostring(placeId) .. "/universe")
			if uniRes and uniRes.universeId then
				local gRes = httpGetJson("https://games.roblox.com/v1/games?universeIds=" .. tostring(uniRes.universeId))
				if gRes and gRes.data and gRes.data[1] then
					return gRes.data[1].name, gRes.data[1].rootPlaceId or placeId
				end
			end
			return "PlaceId: " .. tostring(placeId), placeId
		end

		local function atualizarPresencaAlvo(uid)
			if not uid then return end

			local plrLocalSala = Players:GetPlayerByUserId(uid)
			if plrLocalSala then
				spyState.targetPresenceType = 2
				spyState.targetPlaceId = game.PlaceId
				spyState.targetJobId = game.JobId
				local nomeJogoAtual = buscarInfoJogoPorPlaceId(game.PlaceId) or "Experiência Atual"
				spyState.targetGameName = nomeJogoAtual

				dotAtividade.BackgroundColor3 = Color3.fromRGB(65, 245, 115)
				valAtividade.Text = "EM JOGO (Na mesma sala)"
				valAtividade.TextColor3 = Color3.fromRGB(65, 245, 115)

				dotJogoLocal.BackgroundColor3 = Color3.fromRGB(65, 245, 115)
				valJogoLocal.Text = nomeJogoAtual
				valJogoLocal.TextColor3 = Color3.fromRGB(65, 245, 115)

				dotPlaceJob.BackgroundColor3 = Color3.fromRGB(65, 245, 115)
				valPlaceJob.Text = tostring(game.PlaceId) .. " / " .. string.sub(game.JobId, 1, 8) .. "..."

				dotSessao.BackgroundColor3 = Color3.fromRGB(65, 245, 115)
				valSessao.Text = "Dentro desta sala"
				valPresencaSala.Text = "@" .. plrLocalSala.Name .. " na sala"
				valPresencaSala.TextColor3 = Color3.fromRGB(65, 245, 115)
				setBotaoAtivo(btnEntrarSrv, stEntrarSrv, false)
				return
			end

			dotSessao.BackgroundColor3 = Color3.fromRGB(255, 85, 85)
			valSessao.Text = "Fora desta sala"
			valPresencaSala.Text = "@" .. (spyState.targetUsername ~= "" and spyState.targetUsername or tostring(uid)) .. " fora"
			valPresencaSala.TextColor3 = Color3.fromRGB(235, 235, 242)

			local foundPlaceId = nil
			local foundJobId = nil
			local foundLocation = nil
			local presenceType = 0

			-- 1) Consulta direta autenticada pelo próprio cliente Roblox (pega amigos online/em jogo)
			pcall(function()
				local onlineFriends = LocalPlayer:GetFriendsOnline(200)
				for _, f in ipairs(onlineFriends) do
					local fid = f.VisitorId or f.UserId or f.Id
					if tonumber(fid) == tonumber(uid) then
						local locType = tonumber(f.LocationType)
						if locType == 4 or (f.PlaceId and tonumber(f.PlaceId) > 0) then
							presenceType = 2
						elseif locType == 6 then
							presenceType = 3
						else
							presenceType = 1
						end

						if f.PlaceId and tonumber(f.PlaceId) > 0 then
							foundPlaceId = tonumber(f.PlaceId)
						end
						if f.GameId and tostring(f.GameId) ~= "" then
							foundJobId = tostring(f.GameId)
						end
						if f.LastLocation and tostring(f.LastLocation) ~= "" then
							foundLocation = tostring(f.LastLocation)
						end
						break
					end
				end
			end)

			-- 2) Fallback via GetFriendsAsync
			if presenceType == 0 then
				pcall(function()
					local pages = Players:GetFriendsAsync(LocalPlayer.UserId)
					while true do
						for _, f in ipairs(pages:GetCurrentPage()) do
							if tonumber(f.Id) == tonumber(uid) then
								local pType = tonumber(f.UserPresenceType)
								if pType and pType > 0 then
									presenceType = pType
								elseif f.IsOnline then
									presenceType = 1
								end
								if f.PlaceId and tonumber(f.PlaceId) > 0 then
									foundPlaceId = tonumber(f.PlaceId)
									presenceType = 2
								end
								if f.GameId and tostring(f.GameId) ~= "" then
									foundJobId = tostring(f.GameId)
								end
								if f.LastLocation and tostring(f.LastLocation) ~= "" then
									foundLocation = tostring(f.LastLocation)
								end
								break
							end
						end
						if pages.IsFinished or presenceType > 0 then break end
						pages:AdvanceToNextPageAsync()
					end
				end)
			end

			-- 3) Consulta via API Web (para usuários públicos que não são amigos)
			if presenceType == 0 or (presenceType == 2 and not foundPlaceId) then
				local presData = httpPostJson("https://presence.roblox.com/v1/presence/users", { userIds = { uid } })
				if presData and presData.userPresences and presData.userPresences[1] then
					local p = presData.userPresences[1]
					local webType = tonumber(p.userPresenceType) or 0
					if webType > presenceType then
						presenceType = webType
					end
					if p.placeId and tonumber(p.placeId) > 0 and not foundPlaceId then
						foundPlaceId = tonumber(p.placeId)
					end
					if p.rootPlaceId and tonumber(p.rootPlaceId) > 0 and not foundPlaceId then
						foundPlaceId = tonumber(p.rootPlaceId)
					end
					if p.gameId and tostring(p.gameId) ~= "" and not foundJobId then
						foundJobId = tostring(p.gameId)
					end
					if p.lastLocation and tostring(p.lastLocation) ~= "" and p.lastLocation ~= "Website" and not foundLocation then
						foundLocation = tostring(p.lastLocation)
					end
				end
			end

			spyState.targetPresenceType = presenceType
			spyState.targetPlaceId = foundPlaceId
			spyState.targetJobId = foundJobId

			if presenceType == 0 then
				dotAtividade.BackgroundColor3 = Color3.fromRGB(130, 130, 140)
				valAtividade.Text = "OFFLINE"
				valAtividade.TextColor3 = Color3.fromRGB(175, 175, 185)
				dotJogoLocal.BackgroundColor3 = Color3.fromRGB(130, 130, 140)
				valJogoLocal.Text = "Nenhum (Offline)"
				valJogoLocal.TextColor3 = Color3.fromRGB(175, 175, 185)
				dotPlaceJob.BackgroundColor3 = Color3.fromRGB(130, 130, 140)
				valPlaceJob.Text = "---"
				setBotaoAtivo(btnEntrarSrv, stEntrarSrv, false)
			elseif presenceType == 1 then
				dotAtividade.BackgroundColor3 = Color3.fromRGB(80, 170, 255)
				valAtividade.Text = "ONLINE (Site / App)"
				valAtividade.TextColor3 = Color3.fromRGB(80, 170, 255)
				dotJogoLocal.BackgroundColor3 = Color3.fromRGB(80, 170, 255)
				valJogoLocal.Text = "Navegando no Roblox"
				valJogoLocal.TextColor3 = Color3.fromRGB(220, 220, 230)
				dotPlaceJob.BackgroundColor3 = Color3.fromRGB(130, 130, 140)
				valPlaceJob.Text = "---"
				setBotaoAtivo(btnEntrarSrv, stEntrarSrv, false)
			elseif presenceType == 3 then
				dotAtividade.BackgroundColor3 = Color3.fromRGB(255, 165, 55)
				valAtividade.Text = "NO ROBLOX STUDIO"
				valAtividade.TextColor3 = Color3.fromRGB(255, 165, 55)
				dotJogoLocal.BackgroundColor3 = Color3.fromRGB(255, 165, 55)
				valJogoLocal.Text = foundLocation or "Editando no Studio"
				valJogoLocal.TextColor3 = Color3.fromRGB(255, 165, 55)
				dotPlaceJob.BackgroundColor3 = Color3.fromRGB(130, 130, 140)
				valPlaceJob.Text = "Studio Privado"
				setBotaoAtivo(btnEntrarSrv, stEntrarSrv, false)
			else
				dotAtividade.BackgroundColor3 = Color3.fromRGB(65, 245, 115)
				valAtividade.Text = "EM JOGO (Outro Servidor)"
				valAtividade.TextColor3 = Color3.fromRGB(65, 245, 115)

				if foundPlaceId then
					local nomeJogo = buscarInfoJogoPorPlaceId(foundPlaceId)
					spyState.targetGameName = nomeJogo or foundLocation or ("Place " .. tostring(foundPlaceId))
					dotJogoLocal.BackgroundColor3 = Color3.fromRGB(65, 245, 115)
					valJogoLocal.Text = spyState.targetGameName
					valJogoLocal.TextColor3 = Color3.fromRGB(65, 245, 115)

					if foundJobId then
						dotPlaceJob.BackgroundColor3 = Color3.fromRGB(65, 245, 115)
						valPlaceJob.Text = tostring(foundPlaceId) .. " • " .. string.sub(foundJobId, 1, 8) .. "..."
						setBotaoAtivo(btnEntrarSrv, stEntrarSrv, true)
					else
						dotPlaceJob.BackgroundColor3 = Color3.fromRGB(255, 195, 65)
						valPlaceJob.Text = "Place: " .. tostring(foundPlaceId) .. " (Sem JobId)"
						setBotaoAtivo(btnEntrarSrv, stEntrarSrv, true)
					end
				elseif foundLocation then
					dotJogoLocal.BackgroundColor3 = Color3.fromRGB(65, 245, 115)
					valJogoLocal.Text = foundLocation
					valJogoLocal.TextColor3 = Color3.fromRGB(65, 245, 115)
					dotPlaceJob.BackgroundColor3 = Color3.fromRGB(255, 195, 65)
					valPlaceJob.Text = "Privacidade 'Entrar' Restrita"
					setBotaoAtivo(btnEntrarSrv, stEntrarSrv, false)
				else
					dotJogoLocal.BackgroundColor3 = Color3.fromRGB(255, 195, 65)
					valJogoLocal.Text = "Em Jogo (Privacidade Ativa)"
					valJogoLocal.TextColor3 = Color3.fromRGB(255, 195, 65)
					dotPlaceJob.BackgroundColor3 = Color3.fromRGB(255, 195, 65)
					valPlaceJob.Text = "Servidor oculto (Privacidade)"
					setBotaoAtivo(btnEntrarSrv, stEntrarSrv, false)
				end
			end
		end

		local function atualizarListaRecentes(username)
			if not username or username == "" then return end
			for i = #spyState.recentes, 1, -1 do
				if spyState.recentes[i]:lower() == username:lower() then
					table.remove(spyState.recentes, i)
				end
			end
			table.insert(spyState.recentes, 1, username)
			if #spyState.recentes > 8 then table.remove(spyState.recentes) end

			for _, ch in ipairs(scrollRec:GetChildren()) do
				if ch:IsA("TextButton") then ch:Destroy() end
			end
			for _, nick in ipairs(spyState.recentes) do
				local chip = Instance.new("TextButton")
				chip.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
				chip.Size = UDim2.new(0, math.max(68, #nick * 7 + 16), 1, -2)
				chip.Font = Enum.Font.GothamBold
				chip.Text = "@" .. nick
				chip.TextColor3 = Color3.fromRGB(225, 225, 235)
				chip.TextSize = 10
				chip.Parent = scrollRec
				Instance.new("UICorner", chip).CornerRadius = UDim.new(1, 0)
				Instance.new("UIStroke", chip).Color = Color3.fromRGB(45, 45, 56)
				chip.MouseButton1Click:Connect(function()
					boxUser.Text = nick
					consultarAlvo(nick)
				end)
			end
		end

		local activeHighlight = nil
		local function atualizarEspHighlight()
			local cInfo = espColors[spyState.espColorIndex]
			btnEspCor.Text = "Cor: " .. cInfo.nome
			btnEspToggle.Text = spyState.espEnabled and "ESP / Highlight: ON" or "ESP / Highlight: OFF"
			setBotaoAtivo(btnEspToggle, stEspToggle, spyState.espEnabled)

			if not spyState.targetUserId then
				if activeHighlight then activeHighlight:Destroy() activeHighlight = nil end
				valEspStatus.Text = "Aguardando alvo..."
				valEspStatus.TextColor3 = Color3.fromRGB(165, 165, 175)
				return
			end

			if not spyState.espEnabled then
				if activeHighlight then activeHighlight:Destroy() activeHighlight = nil end
				valEspStatus.Text = "ESP desativado"
				valEspStatus.TextColor3 = Color3.fromRGB(165, 165, 175)
				return
			end

			valEspStatus.Text = "ESP ativo (" .. cInfo.nome .. ")"
			valEspStatus.TextColor3 = Color3.fromRGB(65, 245, 115)

			local targetPlr = Players:GetPlayerByUserId(spyState.targetUserId)
			if targetPlr and targetPlr.Character then
				if not activeHighlight or activeHighlight.Parent ~= targetPlr.Character then
					if activeHighlight then activeHighlight:Destroy() end
					local hl = Instance.new("Highlight")
					hl.Name = "VoidSpyHighlight"
					hl.FillTransparency = 0.65
					hl.OutlineTransparency = 0
					hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
					hl.Parent = targetPlr.Character
					activeHighlight = hl
				end
				activeHighlight.FillColor = cInfo.cor
				activeHighlight.OutlineColor = cInfo.cor
			elseif activeHighlight then
				activeHighlight:Destroy()
				activeHighlight = nil
			end
		end

		local function limparConsultaAlvo()
			spyState.targetUserId = nil
			spyState.targetUsername = ""
			spyState.targetDisplayName = ""
			spyState.targetPlaceId = nil
			spyState.targetJobId = nil
			spyState.targetGameName = "Desconhecido"
			spyState.targetPresenceType = 0

			imgAvatar.Image = ""
			bgHoloMini.Image = ""
			bgHoloBig.Image = ""
			lblNomePerfil.Text = "Nenhum alvo selecionado"
			lblMetaPerfil.Text = "ID: --- • Criação: --- • Status: ---"
			lblSocialPerfil.Text = "Amigos: --- • Seguidores: --- • Seguindo: ---"
			lblExNicks.Text = "Ex-nicks: ---"
			lblBio.Text = "Bio: ---"
			lblHoloNick.Text = "HOLOGRAMA"

			dotAtividade.BackgroundColor3 = Color3.fromRGB(120, 120, 130)
			valAtividade.Text = "Aguardando alvo..."
			valAtividade.TextColor3 = Color3.fromRGB(240, 240, 245)

			dotJogoLocal.BackgroundColor3 = Color3.fromRGB(120, 120, 130)
			valJogoLocal.Text = "Nenhum"
			valJogoLocal.TextColor3 = Color3.fromRGB(240, 240, 245)

			dotPlaceJob.BackgroundColor3 = Color3.fromRGB(120, 120, 130)
			valPlaceJob.Text = "---"

			dotSessao.BackgroundColor3 = Color3.fromRGB(120, 120, 130)
			valSessao.Text = "Nenhum alvo selecionado"

			valPresencaSala.Text = "---"
			valPresencaSala.TextColor3 = Color3.fromRGB(240, 240, 245)

			setBotaoAtivo(btnEntrarSrv, stEntrarSrv, false)
			atualizarEspHighlight()
			limparRigsHolograma()
			currentLoadedRigUserId = nil
			valSkinAtiva.Text = "---"
		end

		function consultarAlvo(entrada)
			local limpa = tostring(entrada or ""):gsub("%s+", "")
			if limpa == "" then
				limparConsultaAlvo()
				return
			end

			local uid = resolverUserId(limpa)
			if not uid then
				lblNomePerfil.Text = "Jogador não encontrado!"
				return
			end

			spyState.targetUserId = uid
			lblNomePerfil.Text = "Carregando perfil..."
			lblHoloNick.Text = "Carregando..."

			task.spawn(function()
				local uInfo = httpGetJson("https://users.roblox.com/v1/users/" .. tostring(uid))
				if spyState.targetUserId ~= uid then return end

				local uname = (uInfo and uInfo.name) or tostring(uid)
				local dname = (uInfo and uInfo.displayName) or uname
				local bio = (uInfo and uInfo.description and uInfo.description ~= "") and uInfo.description or "Sem descrição no perfil"
				local banned = (uInfo and uInfo.isBanned) and "Banida" or "Ativa"

				local dataCriacao = "---"
				if uInfo and uInfo.created then
					local y, m, d = string.match(uInfo.created, "(%d+)%-(%d+)%-(%d+)")
					if y and m and d then
						local ts = os.time({ year = tonumber(y), month = tonumber(m), day = tonumber(d) })
						local dias = math.max(0, math.floor((os.time() - ts) / 86400))
						dataCriacao = string.format("%s/%s/%s (%d dias)", d, m, y, dias)
					end
				end

				spyState.targetUsername = uname
				spyState.targetDisplayName = dname
				lblHoloNick.Text = "@" .. uname

				local okThumb, thumbUrl = pcall(function()
					return Players:GetUserThumbnailAsync(uid, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
				end)
				if okThumb and thumbUrl and spyState.targetUserId == uid then
					imgAvatar.Image = thumbUrl
				end

				lblNomePerfil.Text = string.format("%s (@%s)", dname, uname)
				lblMetaPerfil.Text = string.format("ID: %d • %s • %s", uid, dataCriacao, banned)
				lblBio.Text = "Bio: " .. bio

				atualizarListaRecentes(uname)
				atualizarPresencaAlvo(uid)
				atualizarEspHighlight()
				carregarHologramaAlvo(true)

				local fCount = httpGetJson("https://friends.roblox.com/v1/users/" .. tostring(uid) .. "/friends/count")
				local folCount = httpGetJson("https://friends.roblox.com/v1/users/" .. tostring(uid) .. "/followers/count")
				local ingCount = httpGetJson("https://friends.roblox.com/v1/users/" .. tostring(uid) .. "/followings/count")

				if spyState.targetUserId ~= uid then return end
				lblSocialPerfil.Text = string.format(
					"Amigos: %s • Seguidores: %s • Seguindo: %s",
					tostring((fCount and fCount.count) or "---"),
					tostring((folCount and folCount.count) or "---"),
					tostring((ingCount and ingCount.count) or "---")
				)

				local hist = httpGetJson("https://users.roblox.com/v1/users/" .. tostring(uid) .. "/username-history?limit=10&sortOrder=Desc")
				if spyState.targetUserId ~= uid then return end
				if hist and hist.data and #hist.data > 0 then
					local nomes = {}
					for _, item in ipairs(hist.data) do
						if item.name then table.insert(nomes, item.name) end
					end
					lblExNicks.Text = "Ex-nicks: " .. (#nomes > 0 and table.concat(nomes, ", ") or "Nenhum registrado")
				else
					lblExNicks.Text = "Ex-nicks: Nenhum registrado"
				end
			end)
		end

		regSpyConn(boxUser:GetPropertyChangedSignal("Text"):Connect(function()
			local txtAtual = boxUser.Text:gsub("%s+", "")
			if txtAtual == "" and spyState.targetUserId ~= nil then
				limparConsultaAlvo()
			end
		end))

		regSpyConn(btnConsultar.MouseButton1Click:Connect(function()
			consultarAlvo(boxUser.Text)
		end))

		regSpyConn(boxUser.FocusLost:Connect(function(enter)
			if enter then
				consultarAlvo(boxUser.Text)
			end
		end))

		regSpyConn(btnRastrear.MouseButton1Click:Connect(function()
			spyState.autoTrack = not spyState.autoTrack
			setBotaoAtivo(btnRastrear, stRastrear, spyState.autoTrack)
			btnRastrear.Text = spyState.autoTrack and "Rastreando" or "Pausado"
		end))

		local function atualizarDropdownJogadores()
			local lista = Players:GetPlayers()
			btnDropPlayers.Text = "   Jogadores no Servidor (" .. #lista .. ")"
			for _, c in ipairs(listDropPlayers:GetChildren()) do
				if c:IsA("TextButton") then c:Destroy() end
			end
			for _, p in ipairs(lista) do
				local item = Instance.new("TextButton")
				item.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
				item.Size = UDim2.new(1, 0, 0, 24)
				item.Font = Enum.Font.GothamMedium
				item.Text = string.format("  %s (@%s)", p.DisplayName, p.Name)
				item.TextColor3 = Color3.fromRGB(235, 235, 242)
				item.TextSize = 11
				item.TextXAlignment = Enum.TextXAlignment.Left
				item.Parent = listDropPlayers
				Instance.new("UICorner", item).CornerRadius = UDim.new(0, 6)
				item.MouseButton1Click:Connect(function()
					listDropPlayers.Visible = false
					lblArrowDrop.Text = "▼"
					boxUser.Text = p.Name
					consultarAlvo(p.Name)
				end)
			end
		end

		regSpyConn(btnDropPlayers.MouseButton1Click:Connect(function()
			listDropPlayers.Visible = not listDropPlayers.Visible
			lblArrowDrop.Text = listDropPlayers.Visible and "▲" or "▼"
			if listDropPlayers.Visible then atualizarDropdownJogadores() end
		end))

		regSpyConn(btnEntrarSrv.MouseButton1Click:Connect(function()
			local pid = spyState.targetPlaceId
			local jid = spyState.targetJobId
			if not pid or pid == 0 then
				valPlaceJob.Text = "Sem PlaceId disponível!"
				return
			end
			if pid == game.PlaceId and jid == game.JobId then
				valPlaceJob.Text = "Você já está nesta sala!"
				return
			end
			valPlaceJob.Text = "Teleportando..."
			task.spawn(function()
				if jid and jid ~= "" then
					local ok = pcall(function()
						TeleportService:TeleportToPlaceInstance(pid, jid, LocalPlayer)
					end)
					if not ok then
						pcall(function()
							local opts = Instance.new("TeleportOptions")
							opts.ServerInstanceId = jid
							TeleportService:TeleportAsync(pid, { LocalPlayer }, opts)
						end)
					end
				else
					pcall(function()
						TeleportService:Teleport(pid, LocalPlayer)
					end)
				end
			end)
		end))

		regSpyConn(btnIrAte.MouseButton1Click:Connect(function()
			if not spyState.targetUserId then return end
			local targetPlr = Players:GetPlayerByUserId(spyState.targetUserId)
			local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			local tRoot = targetPlr and targetPlr.Character and targetPlr.Character:FindFirstChild("HumanoidRootPart")
			if myRoot and tRoot then
				myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3)
			end
		end))

		regSpyConn(btnEspectar.MouseButton1Click:Connect(function()
			if spyState.camMode == "Espectar" then
				spyState.camMode = "Padrao"
				setBotaoAtivo(btnEspectar, stEspectar, false)
				if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
					workspace.CurrentCamera.CameraSubject = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
				end
				valCamStatus.Text = "Padrão (Seu Avatar)"
			else
				local targetPlr = spyState.targetUserId and Players:GetPlayerByUserId(spyState.targetUserId)
				if targetPlr and targetPlr.Character and targetPlr.Character:FindFirstChildOfClass("Humanoid") then
					spyState.camMode = "Espectar"
					setBotaoAtivo(btnEspectar, stEspectar, true)
					workspace.CurrentCamera.CameraSubject = targetPlr.Character:FindFirstChildOfClass("Humanoid")
					valCamStatus.Text = "Espectando @" .. targetPlr.Name
				end
			end
		end))

		local function copiarTexto(txt)
			if setclipboard then pcall(setclipboard, tostring(txt)) end
		end

		regSpyConn(btnCopyUid.MouseButton1Click:Connect(function()
			if spyState.targetUserId then copiarTexto(spyState.targetUserId) end
		end))
		regSpyConn(btnCopyJob.MouseButton1Click:Connect(function()
			if spyState.targetJobId then copiarTexto(spyState.targetJobId) end
		end))
		regSpyConn(btnCopyPlace.MouseButton1Click:Connect(function()
			if spyState.targetPlaceId then copiarTexto(spyState.targetPlaceId) end
		end))

		-- CÂMERAS & ESP HIGHLIGHT
		local freecamPos = Vector3.new()
		local freecamRot = Vector2.new()

		local function atualizarBotoesCamera()
			setBotaoAtivo(btnOrbita, stOrbita, spyState.camMode == "Orbita")
			setBotaoAtivo(btn1Pessoa, st1Pessoa, spyState.camMode == "PrimeiraPessoa")
			setBotaoAtivo(btnFreecam, stFreecam, spyState.camMode == "Freecam")
			setBotaoAtivo(btnEspectar, stEspectar, spyState.camMode == "Espectar")
		end

		local function resetarCamera()
			spyState.camMode = "Padrao"
			atualizarBotoesCamera()
			local cam = workspace.CurrentCamera
			cam.CameraType = Enum.CameraType.Custom
			if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
				cam.CameraSubject = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			end
			valCamStatus.Text = "Padrão (Seu Avatar)"
		end

		regSpyConn(btnResetCam.MouseButton1Click:Connect(resetarCamera))
		regSpyConn(btnOrbita.MouseButton1Click:Connect(function()
			if spyState.camMode == "Orbita" then resetarCamera() return end
			spyState.camMode = "Orbita"
			atualizarBotoesCamera()
			valCamStatus.Text = "Órbita no Alvo"
		end))
		regSpyConn(btn1Pessoa.MouseButton1Click:Connect(function()
			if spyState.camMode == "PrimeiraPessoa" then resetarCamera() return end
			spyState.camMode = "PrimeiraPessoa"
			atualizarBotoesCamera()
			valCamStatus.Text = "1ª Pessoa no Alvo"
		end))
		regSpyConn(btnFreecam.MouseButton1Click:Connect(function()
			if spyState.camMode == "Freecam" then resetarCamera() return end
			spyState.camMode = "Freecam"
			atualizarBotoesCamera()
			local cam = workspace.CurrentCamera
			freecamPos = cam.CFrame.Position
			local rx, ry, _ = cam.CFrame:ToEulerAnglesYXZ()
			freecamRot = Vector2.new(rx, ry)
			cam.CameraType = Enum.CameraType.Scriptable
			valCamStatus.Text = "Freecam Livre"
		end))

		regSpyConn(btnEspToggle.MouseButton1Click:Connect(function()
			spyState.espEnabled = not spyState.espEnabled
			atualizarEspHighlight()
		end))
		regSpyConn(btnEspCor.MouseButton1Click:Connect(function()
			spyState.espColorIndex = (spyState.espColorIndex % #espColors) + 1
			atualizarEspHighlight()
		end))

		-- CAPTURA DE COMANDOS (SEM DUPLICAÇÃO), EVENTOS & CHAT
		local function horaAtual()
			return os.date("[%H:%M:%S]")
		end

		local function renderizarCaixasLog()
			local uid = spyState.targetUserId
			local uname = spyState.targetUsername:lower()
			local geral = spyState.escopeGeral

			local escopoTxt = geral and "[GERAL] (Todos do Servidor)" or ("@" .. (spyState.targetUsername ~= "" and spyState.targetUsername or "Alvo"))
			lblBoxCmds.Text = "Comandos Executados • " .. escopoTxt
			lblBoxEventos.Text = "Registro de Eventos • " .. escopoTxt
			lblBoxChat.Text = "Histórico de Chat • " .. escopoTxt

			local function filtrar(lista, vazioMsg)
				local out = {}
				for i = #lista, 1, -1 do
					local entry = lista[i]
					if geral or (uid and entry.uid == uid) or (uname ~= "" and entry.user:lower() == uname) then
						table.insert(out, entry.texto)
						if #out >= 250 then break end
					end
				end
				return #out > 0 and table.concat(out, "\n") or vazioMsg
			end

			txtBoxCmds.Text = filtrar(spyState.comandosLog, "Nenhum comando registrado ainda.")
			txtBoxEventos.Text = filtrar(spyState.eventosLog, "Nenhum evento registrado ainda.")
			txtBoxChat.Text = filtrar(spyState.chatLog, "Nenhuma mensagem registrada ainda.")

			atualizarAlturaCanvasCaixa(boxCmds, txtBoxCmds)
			atualizarAlturaCanvasCaixa(boxEventos, txtBoxEventos)
			atualizarAlturaCanvasCaixa(boxChat, txtBoxChat)
		end

		local dedupCache = {}
		local function isDuplicado(chave)
			local now = tick()
			if dedupCache[chave] and (now - dedupCache[chave]) < 0.8 then
				return true
			end
			dedupCache[chave] = now
			return false
		end

		local function registrarComando(user, uid, origem, cmdTexto, pos)
			if isDuplicado("CMD_" .. tostring(user) .. "_" .. tostring(cmdTexto)) then return end
			if pos then spyState.lastCoord = pos end
			local line = string.format("%s @%s [%s]: %s", horaAtual(), tostring(user), tostring(origem), tostring(cmdTexto))
			table.insert(spyState.comandosLog, { user = tostring(user), uid = uid, texto = line })
			if #spyState.comandosLog > 300 then table.remove(spyState.comandosLog, 1) end
			renderizarCaixasLog()
		end

		local function registrarEvento(user, uid, msg, pos)
			if isDuplicado("EVT_" .. tostring(user) .. "_" .. tostring(msg)) then return end
			if pos then spyState.lastCoord = pos end
			local line = string.format("%s @%s: %s", horaAtual(), tostring(user), tostring(msg))
			table.insert(spyState.eventosLog, { user = tostring(user), uid = uid, texto = line })
			if #spyState.eventosLog > 300 then table.remove(spyState.eventosLog, 1) end
			renderizarCaixasLog()
		end

		local function registrarChat(user, uid, msg)
			if isDuplicado("CHT_" .. tostring(user) .. "_" .. tostring(msg)) then return end
			local line = string.format("%s @%s: %s", horaAtual(), tostring(user), tostring(msg))
			table.insert(spyState.chatLog, { user = tostring(user), uid = uid, texto = line })
			if #spyState.chatLog > 400 then table.remove(spyState.chatLog, 1) end
			renderizarCaixasLog()
		end

		local function analisarMensagemParaComando(plr, msg)
			if not plr or not msg then return end
			local limpa = tostring(msg):match("^%s*(.-)%s*$")
			if limpa == "" then return end

			registrarChat(plr.Name, plr.UserId, limpa)

			if string.sub(limpa, 1, 1) == "/" or string.sub(limpa, 1, 1) == ";" then
				local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
				registrarComando(plr.Name, plr.UserId, "Chat (" .. string.sub(limpa, 1, 1) .. ")", limpa, root and root.Position or nil)
			end
		end

		local function conectarJogadorSpy(plr)
			registrarEvento(plr.Name, plr.UserId, "entrou no servidor", nil)

			local timeAnterior = plr.Team and plr.Team.Name or "Sem equipe"
			regSpyConn(plr:GetPropertyChangedSignal("Team"):Connect(function()
				local novoTime = plr.Team and plr.Team.Name or "Sem equipe"
				if novoTime ~= timeAnterior then
					local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
					registrarEvento(plr.Name, plr.UserId, string.format("Mudou de equipe: %s → %s", timeAnterior, novoTime), root and root.Position or nil)
					timeAnterior = novoTime
				end
			end))

			regSpyConn(plr.Chatted:Connect(function(msg)
				analisarMensagemParaComando(plr, msg)
			end))

			local function onChar(char)
				local root = char:WaitForChild("HumanoidRootPart", 5)
				local hum = char:WaitForChild("Humanoid", 5)
				registrarEvento(plr.Name, plr.UserId, "Personagem entrou no mapa / renasceu", root and root.Position or nil)

				regSpyConn(char.ChildAdded:Connect(function(child)
					if child:IsA("Tool") then
						registrarEvento(plr.Name, plr.UserId, "Equipou item: " .. child.Name, root and root.Position or nil)
					end
				end))

				if hum then
					regSpyConn(hum.Died:Connect(function()
						registrarEvento(plr.Name, plr.UserId, "Personagem morreu (HP 0)", root and root.Position or nil)
					end))
				end

				if root then
					local lastPos = root.Position
					task.spawn(function()
						while pSpy.Parent and char.Parent and root.Parent do
							task.wait(0.6)
							local dist = (root.Position - lastPos).Magnitude
							if dist > 85 then
								registrarEvento(
									plr.Name,
									plr.UserId,
									string.format("Deslocamento brusco (%d studs) → %.1f, %.1f, %.1f", math.floor(dist), root.Position.X, root.Position.Y, root.Position.Z),
									root.Position
								)
							end
							lastPos = root.Position
						end
					end)
				end
			end

			if plr.Character then task.spawn(onChar, plr.Character) end
			regSpyConn(plr.CharacterAdded:Connect(onChar))
		end

		for _, p in ipairs(Players:GetPlayers()) do
			conectarJogadorSpy(p)
		end

		regSpyConn(Players.PlayerAdded:Connect(function(p)
			conectarJogadorSpy(p)
			atualizarDropdownJogadores()
		end))

		regSpyConn(Players.PlayerRemoving:Connect(function(p)
			registrarEvento(p.Name, p.UserId, "saiu do servidor", nil)
			atualizarDropdownJogadores()
		end))

		if TextChatService then
			regSpyConn(TextChatService.MessageReceived:Connect(function(textChatMsg)
				local src = textChatMsg.TextSource
				if src then
					local plr = Players:GetPlayerByUserId(src.UserId)
					if plr and textChatMsg.Text then
						analisarMensagemParaComando(plr, textChatMsg.Text)
					end
				end
			end))
		end

		local remotesConectados = {}
		local function serializarArgsRemote(...)
			local args = { ... }
			local partes = {}
			for _, v in ipairs(args) do
				if typeof(v) == "Instance" then
					table.insert(partes, v.Name)
				elseif typeof(v) == "table" then
					local okJ, jStr = pcall(function() return HttpService:JSONEncode(v) end)
					table.insert(partes, okJ and jStr or "{table}")
				else
					table.insert(partes, tostring(v))
				end
			end
			return table.concat(partes, " | ")
		end

		local function tentarConectarRemoteAdmin(obj)
			if remotesConectados[obj] then return end
			if not obj:IsA("RemoteEvent") then return end

			local nomeLower = obj.Name:lower()
			local ehAdminRemote = (nomeLower == "admin re")
				or string.find(nomeLower, "admin", 1, true)
				or string.find(nomeLower, "cmd", 1, true)
				or string.find(nomeLower, "command", 1, true)
				or string.find(nomeLower, "hdadmin", 1, true)
				or string.find(nomeLower, "adonis", 1, true)
				or string.find(nomeLower, "kohls", 1, true)

			if ehAdminRemote then
				remotesConectados[obj] = true
				dotRemoteAdmin.BackgroundColor3 = Color3.fromRGB(65, 245, 115)
				valRemoteAdmin.Text = "Conectado: " .. obj.Name
				valRemoteAdmin.TextColor3 = Color3.fromRGB(65, 245, 115)

				regSpyConn(obj.OnClientEvent:Connect(function(...)
					local payload = serializarArgsRemote(...)
					if payload ~= "" then
						local autor = "Servidor/Admin"
						for _, p in ipairs(Players:GetPlayers()) do
							if string.find(payload:lower(), p.Name:lower(), 1, true) then
								autor = p.Name
								break
							end
						end
						registrarComando(autor, nil, obj.Name, payload, nil)
					end
				end))
			end
		end

		for _, desc in ipairs(game:GetDescendants()) do
			tentarConectarRemoteAdmin(desc)
		end
		regSpyConn(game.DescendantAdded:Connect(tentarConectarRemoteAdmin))

		regSpyConn(btnEscopoLogs.MouseButton1Click:Connect(function()
			spyState.escopeGeral = not spyState.escopeGeral
			btnEscopoLogs.Text = spyState.escopeGeral and "Escopo: Jogador / [GERAL]" or "Escopo: [JOGADOR] / Geral"
			renderizarCaixasLog()
		end))

		regSpyConn(btnLimparCmds.MouseButton1Click:Connect(function()
			spyState.comandosLog = {}
			renderizarCaixasLog()
		end))

		regSpyConn(btnLimparEventos.MouseButton1Click:Connect(function()
			spyState.eventosLog = {}
			spyState.chatLog = {}
			renderizarCaixasLog()
		end))

		regSpyConn(btnCopiarCoord.MouseButton1Click:Connect(function()
			local pos = spyState.lastCoord
			if not pos then
				local targetPlr = spyState.targetUserId and Players:GetPlayerByUserId(spyState.targetUserId)
				local root = targetPlr and targetPlr.Character and targetPlr.Character:FindFirstChild("HumanoidRootPart")
				if root then pos = root.Position end
			end
			if pos then
				copiarTexto(string.format("%.2f, %.2f, %.2f", pos.X, pos.Y, pos.Z))
			end
		end))

		regSpyConn(btnIrUltimoCoord.MouseButton1Click:Connect(function()
			local pos = spyState.lastCoord
			local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			if pos and myRoot then
				myRoot.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
			end
		end))

		-- LOOPS DE ATUALIZAÇÃO
		regSpyConn(RunService.RenderStepped:Connect(function(dt)
			if not pSpy.Parent then
				setLockGameCameraZoom(false)
				return
			end
			if spyState.holoAutoSpin then
				spyState.holoYaw = (spyState.holoYaw + dt * 55) % 360
			end
			atualizarCameraHolograma()

			local targetPlr = spyState.targetUserId and Players:GetPlayerByUserId(spyState.targetUserId)
			local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			local tRoot = targetPlr and targetPlr.Character and targetPlr.Character:FindFirstChild("HumanoidRootPart")

			if myRoot and tRoot then
				local dist = (myRoot.Position - tRoot.Position).Magnitude
				local vel = tRoot.AssemblyLinearVelocity.Magnitude
				valDistVel.Text = string.format("%d st • %d st/s", math.floor(dist), math.floor(vel))
				valDistVel.TextColor3 = Color3.fromRGB(65, 245, 115)
			else
				valDistVel.Text = "---"
				valDistVel.TextColor3 = Color3.fromRGB(175, 175, 185)
			end

			local cam = workspace.CurrentCamera
			if spyState.camMode == "Orbita" and tRoot then
				cam.CameraType = Enum.CameraType.Scriptable
				local ang = tick() * 0.9
				cam.CFrame = CFrame.lookAt(tRoot.Position + Vector3.new(math.cos(ang) * 10, 4, math.sin(ang) * 10), tRoot.Position + Vector3.new(0, 1.5, 0))
			elseif spyState.camMode == "PrimeiraPessoa" and targetPlr and targetPlr.Character then
				local head = targetPlr.Character:FindFirstChild("Head")
				if head then
					cam.CameraType = Enum.CameraType.Scriptable
					cam.CFrame = head.CFrame * CFrame.new(0, 0, -0.6)
				end
			elseif spyState.camMode == "Freecam" then
				cam.CameraType = Enum.CameraType.Scriptable
				local speed = (UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) and 85 or 35) * dt
				local move = Vector3.new()
				if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += Vector3.new(0, 0, -1) end
				if UserInputService:IsKeyDown(Enum.KeyCode.S) then move += Vector3.new(0, 0, 1) end
				if UserInputService:IsKeyDown(Enum.KeyCode.A) then move += Vector3.new(-1, 0, 0) end
				if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += Vector3.new(1, 0, 0) end
				if UserInputService:IsKeyDown(Enum.KeyCode.E) then move += Vector3.new(0, 1, 0) end
				if UserInputService:IsKeyDown(Enum.KeyCode.Q) then move += Vector3.new(0, -1, 0) end

				if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
					local delta = UserInputService:GetMouseDelta()
					freecamRot = Vector2.new(math.clamp(freecamRot.X - delta.Y * 0.004, -1.4, 1.4), freecamRot.Y - delta.X * 0.004)
				end
				local rotCF = CFrame.fromEulerAnglesYXZ(freecamRot.X, freecamRot.Y, 0)
				freecamPos += (rotCF:VectorToWorldSpace(move)) * speed
				cam.CFrame = CFrame.new(freecamPos) * rotCF
			end
		end))

		task.spawn(function()
			while pSpy.Parent do
				task.wait(5)
				if spyState.autoTrack and spyState.targetUserId then
					pcall(function()
						atualizarPresencaAlvo(spyState.targetUserId)
						atualizarEspHighlight()
						carregarHologramaAlvo(false)
					end)
				end
			end
		end)

		atualizarDropdownJogadores()
	end
	do
		local gripResize = Instance.new("TextButton")
		gripResize.Name, gripResize.Size, gripResize.Position, gripResize.BackgroundColor3 =
			"VoidResizeGrip", UDim2.new(0, 26, 0, 26), UDim2.new(1, -34, 1, -32), CFG.PRETO
		gripResize.BackgroundTransparency, gripResize.BorderSizePixel, gripResize.Text = 0.05, 0, "◢"
		gripResize.TextColor3, gripResize.Font, gripResize.TextSize, gripResize.AutoButtonColor, gripResize.ZIndex, gripResize.Parent =
			CFG.BRANCO, FONTE_TITULO, 12, false, 10, fr
		Instance.new("UICorner", gripResize).CornerRadius = UDim.new(1, 0)
		brd(gripResize, 1.0, CFG.BRANCO, 0.35)

		local drag, dInp, dStart, pStart = false, nil, nil, nil
		local resizing, rInp, rStart, rSizeStart = false, nil, nil, nil

		local function iniciarArrastoPainel(i)
			if resizing then return end
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				drag, dInp, dStart, pStart = true, i, i.Position, fr.Position
				i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then drag = false end end)
			end
		end

		bannerLogo.InputBegan:Connect(iniciarArrastoPainel)
		rodapeBar.InputBegan:Connect(iniciarArrastoPainel)
		gripResize.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				resizing, drag, rInp, rStart, rSizeStart = true, false, i, i.Position, Vector2.new(fr.AbsoluteSize.X, fr.AbsoluteSize.Y)
				i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then resizing = false end end)
			end
		end)

		UserInputService.InputChanged:Connect(function(i)
			if resizing and (i == rInp or i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
				local d = i.Position - rStart
				aplicarLayoutPainel(rSizeStart.X + d.X, rSizeStart.Y + d.Y)
			elseif drag and (i == dInp or i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
				local d = i.Position - dStart
				fr.Position = UDim2.new(pStart.X.Scale, pStart.X.Offset + d.X, pStart.Y.Scale, pStart.Y.Offset + d.Y)
			end
		end)
	end

	aplicarLayoutPainel(CFG.PAINEL_W, CFG.PAINEL_H)
	selAba("Home")
	UI.painelGui, UI.painelFr = gui, fr
	updLockUI(S.ativo)
	updKaUI(S.ka)
	updGrabAssistUI()
	updInvUI(S.inv)
	updNoClipUI(S.noClip)
	updFightUI()
	updMouseLivreUI()
end
criarPainel()

if UI.hudGui then UI.hudGui.Enabled = false end
if UI.painelGui then UI.painelGui.Enabled = false end
if UI.painelFr then UI.painelFr.Visible = false end

task.spawn(function()
	local fGui = Instance.new("ScreenGui")
	fGui.Name, fGui.ResetOnSpawn, fGui.IgnoreGuiInset, fGui.DisplayOrder = "VoidIntroSplashScreen", false, true, 999999
	fGui.Parent = parentGui

	local overlay = Instance.new("Frame")
	overlay.Size, overlay.Position, overlay.BackgroundColor3, overlay.BackgroundTransparency, overlay.BorderSizePixel =
		UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0), Color3.fromRGB(0, 0, 0), 1, 0
	overlay.ZIndex, overlay.Parent = 1, fGui

	local auraBox = Instance.new("Frame")
	auraBox.Size, auraBox.Position, auraBox.AnchorPoint = UDim2.new(0, 444, 0, 166), UDim2.new(0.5, 0, 0.5, 0), Vector2.new(0.5, 0.5)
	auraBox.BackgroundColor3, auraBox.BackgroundTransparency, auraBox.BorderSizePixel = Color3.fromRGB(255, 255, 255), 1, 0
	auraBox.ZIndex, auraBox.Parent = 2, overlay
	Instance.new("UICorner", auraBox).CornerRadius = UDim.new(0, 26)
	local auraGrad = Instance.new("UIGradient")
	auraGrad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(140, 140, 150)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(140, 140, 150)) })
	auraGrad.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 0.5) })
	auraGrad.Parent = auraBox

	local card = Instance.new("Frame")
	card.Size, card.Position, card.AnchorPoint = UDim2.new(0, 434, 0, 156), UDim2.new(0.5, 0, 0.5, 0), Vector2.new(0.5, 0.5)
	card.BackgroundColor3, card.BackgroundTransparency, card.BorderSizePixel, card.ClipsDescendants = Color3.fromRGB(5, 5, 7), 1, 0, true
	card.ZIndex, card.Parent = 3, overlay
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 22)
	local cardStroke = Instance.new("UIStroke")
	cardStroke.Color, cardStroke.Thickness, cardStroke.Transparency, cardStroke.Parent = Color3.fromRGB(255, 255, 255), 1.8, 1, card
	local strokeGrad = Instance.new("UIGradient")
	strokeGrad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(115, 115, 125)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(115, 115, 125)) })
	strokeGrad.Parent = cardStroke

	local scanLine = Instance.new("Frame")
	scanLine.Size, scanLine.Position, scanLine.BackgroundColor3, scanLine.BackgroundTransparency, scanLine.BorderSizePixel =
		UDim2.new(0, 90, 1, 0), UDim2.new(-0.25, 0, 0, 0), Color3.fromRGB(255, 255, 255), 1, 0
	scanLine.ZIndex, scanLine.Parent = 4, card
	local scanGrad = Instance.new("UIGradient")
	scanGrad.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.45), NumberSequenceKeypoint.new(1, 1) })
	scanGrad.Parent = scanLine

	local dotTitle = Instance.new("Frame")
	dotTitle.Size, dotTitle.Position, dotTitle.AnchorPoint = UDim2.new(0, 10, 0, 10), UDim2.new(0.5, -138, 0, 39), Vector2.new(0.5, 0.5)
	dotTitle.BackgroundColor3, dotTitle.BackgroundTransparency, dotTitle.BorderSizePixel = Color3.fromRGB(255, 255, 255), 1, 0
	dotTitle.ZIndex, dotTitle.Parent = 5, card
	Instance.new("UICorner", dotTitle).CornerRadius = UDim.new(1, 0)

	local title = Instance.new("TextLabel")
	title.Size, title.Position, title.BackgroundTransparency, title.Text = UDim2.new(1, -24, 0, 44), UDim2.new(0, 18, 0, 16), 1, "THE VOID PAINEL"
	title.TextColor3, title.TextTransparency, title.Font, title.TextSize = Color3.fromRGB(255, 255, 255), 1, FONTE_TITULO, 30
	title.ZIndex, title.Parent = 5, card

	local divider = Instance.new("Frame")
	divider.Size, divider.Position, divider.AnchorPoint = UDim2.new(0, 0, 0, 1), UDim2.new(0.5, 0, 0, 74), Vector2.new(0.5, 0.5)
	divider.BackgroundColor3, divider.BackgroundTransparency, divider.BorderSizePixel = Color3.fromRGB(255, 255, 255), 1, 0
	divider.ZIndex, divider.Parent = 5, card

	local sub = Instance.new("TextLabel")
	sub.Size, sub.Position, sub.BackgroundTransparency, sub.Text = UDim2.new(1, -32, 0, 24), UDim2.new(0, 16, 0, 86), 1, "CARREGANDO O PAINEL"
	sub.TextColor3, sub.TextTransparency, sub.Font, sub.TextSize = Color3.fromRGB(220, 220, 228), 1, FONTE_SUAVE_GROSSA, 13
	sub.ZIndex, sub.Parent = 5, card

	local barTrack = Instance.new("Frame")
	barTrack.Size, barTrack.Position, barTrack.AnchorPoint = UDim2.new(0, 280, 0, 6), UDim2.new(0.5, 0, 0, 122), Vector2.new(0.5, 0.5)
	barTrack.BackgroundColor3, barTrack.BackgroundTransparency, barTrack.BorderSizePixel = Color3.fromRGB(34, 34, 40), 1, 0
	barTrack.ZIndex, barTrack.Parent = 5, card
	Instance.new("UICorner", barTrack).CornerRadius = UDim.new(1, 0)

	local barFill = Instance.new("Frame")
	barFill.Size, barFill.Position, barFill.BackgroundColor3, barFill.BackgroundTransparency, barFill.BorderSizePixel =
		UDim2.new(0, 0, 1, 0), UDim2.new(0, 0, 0, 0), Color3.fromRGB(255, 255, 255), 1, 0
	barFill.ZIndex, barFill.Parent = 6, barTrack
	Instance.new("UICorner", barFill).CornerRadius = UDim.new(1, 0)

	local tInicio, durTotal, durFadeIn, durFadeOut = os.clock(), 5.0, 0.70, 0.70
	while sessaoAtiva() do
		local el = os.clock() - tInicio
		if el >= durTotal then break end

		local alpha = 1
		if el < durFadeIn then
			local t = math.clamp(el / durFadeIn, 0, 1)
			alpha = 1 - ((1 - t) ^ 3)
		elseif el > (durTotal - durFadeOut) then
			local t = math.clamp((durTotal - el) / durFadeOut, 0, 1)
			alpha = t * t * (3 - 2 * t)
		end

		local progresso = math.clamp((el - 0.25) / (durTotal - 0.90), 0, 1)
		local escalaCard = 0.93 + (0.07 * alpha)
		local rot = (el * 85) % 360
		auraGrad.Rotation, strokeGrad.Rotation = rot, (rot + 45) % 360

		overlay.BackgroundTransparency = 1 - (0.38 * alpha)
		card.Size = UDim2.new(0, math.floor(434 * escalaCard), 0, math.floor(156 * escalaCard))
		card.BackgroundTransparency = 1 - (0.94 * alpha)
		auraBox.Size = UDim2.new(0, math.floor(444 * escalaCard), 0, math.floor(166 * escalaCard))
		auraBox.BackgroundTransparency = 1 - (0.20 * alpha)
		cardStroke.Transparency = 1 - alpha
		dotTitle.BackgroundTransparency = 1 - alpha
		title.TextTransparency = 1 - alpha
		sub.TextTransparency = 1 - alpha
		divider.Size = UDim2.new(0, math.floor(290 * alpha), 0, 1)
		divider.BackgroundTransparency = 1 - (0.78 * alpha)
		barTrack.BackgroundTransparency = 1 - (0.85 * alpha)
		barFill.Size = UDim2.new(progresso, 0, 1, 0)
		barFill.BackgroundTransparency = 1 - alpha
		scanLine.Position = UDim2.new(-0.30 + (((el * 0.75) % 1.65)), 0, 0, 0)
		scanLine.BackgroundTransparency = 1 - (0.24 * alpha)

		local pontos = string.rep(".", (math.floor(el * 3.2) % 3) + 1)
		sub.Text = (progresso >= 0.99) and "PAINEL PRONTO!" or ("CARREGANDO O PAINEL" .. pontos)
		RunService.RenderStepped:Wait()
	end

	pcall(function() if fGui then fGui:Destroy() end end)
	ST.painelProntoParaExibir = true
	if UI.painelGui then UI.painelGui.Enabled = true end
	if UI.painelFr then UI.painelFr.Visible = true end
	if UI.hudGui then UI.hudGui.Enabled = S.hudLosango end
	if ST.atualizarHomeInfo then pcall(ST.atualizarHomeInfo) end
end)

UserInputService.InputChanged:Connect(function(inp)
	if ST.sliderAtivoArrasto and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
		ST.sliderAtivoArrasto.setValorPorPosicaoX(inp.Position.X)
	end
end)

UserInputService.InputEnded:Connect(function(inp)
	if ST.sliderAtivoArrasto and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
		local trackRef = ST.sliderAtivoArrasto.track
		ST.sliderAtivoArrasto = nil
		setAncestraisScrollingEnabled(trackRef, true)
	end
end)

UserInputService.InputBegan:Connect(function(inp, gpe)
	if not sessaoAtiva() then return end

	if ST.bindEscutandoId ~= nil and inp.UserInputType == Enum.UserInputType.Keyboard then
		local novaTecla = inp.KeyCode
		if novaTecla ~= Enum.KeyCode.Unknown then
			local campoMap = { ATALHO = "KEY_ATALHO", KA = "KEY_KA", ESPECIAL = "KEY_ESPECIAL", VOID_GRAB = "KEY_VOID_GRAB", PAINEL = "KEY_PAINEL", CANCEL_PVP = "KEY_CANCEL_PVP" }
			if novaTecla ~= Enum.KeyCode.Escape then
				local campo = campoMap[ST.bindEscutandoId]
				if campo then CFG[campo] = (novaTecla == Enum.KeyCode.Backspace or novaTecla == Enum.KeyCode.Delete) and Enum.KeyCode.Unknown or novaTecla end
			end
			ST.bindEscutandoId = nil
			if ST.sincronizarBindsUI then ST.sincronizarBindsUI() end
		end
		return
	end

	if estaDigitando() then return end
	if inp.UserInputType == Enum.UserInputType.MouseButton2 and S.pvpLoop and S.alvoPvp then cancPvp(); return end
	if inp.UserInputType ~= Enum.UserInputType.Keyboard then return end

	local kc = inp.KeyCode
	if kc == Enum.KeyCode.Unknown then return end
	if kc == CFG.KEY_PAINEL and UI.painelFr then
		if not ST.painelProntoParaExibir then return end
		local proximoEstado = not UI.painelFr.Visible
		UI.painelFr.Visible = proximoEstado
		if proximoEstado and ST.atualizarHomeInfo then pcall(ST.atualizarHomeInfo) end
		return
	end
	if gpe then return end
	if kc == CFG.KEY_CANCEL_PVP and S.pvpLoop and S.alvoPvp then cancPvp(); return end
	if kc == CFG.KEY_ATALHO then setLock(not S.ativo); return end
	if kc == CFG.KEY_KA then setKa(not S.ka); return end
	if kc == CFG.KEY_VOID_GRAB then if FN.dispararReverseVoid then FN.dispararReverseVoid() end; return end
	if kc == CFG.KEY_ESPECIAL and S.grabAssist then executarTpEGabComC(); return end
	if kc == CFG.KEY_GRAB_NATIVO and not ST.disparandoGrabSintetico then
		ST.ultimoUsoGrabProprio = os.clock() + 0.45
		pcall(function() dispararGrabRemoto(S.alvoGrabTravado and S.alvoGrabTravado.Character or nil) end)
		return
	end
end)

local tStats, frames = os.clock(), 0
RunService.RenderStepped:Connect(function(dt)
	if not sessaoAtiva() then return end
	local now = os.clock()
	frames += 1
	if (now - tStats) >= 0.45 then
		local fps = math.max(1, math.floor((frames / (now - tStats)) + 0.5))
		ST.ultimoFpsHome = fps
		local ping = lerPing()
		if UI.stats then UI.stats.Text = "FPS: " .. fps .. " | " .. (ping and (ping .. " MS") or "-- MS") end
		frames, tStats = 0, now
	end

	if S.noClip then aplNoClip() end
	if S.inv then updInv(dt, now) else
		if S.flyOn then aplFly(dt) else aplSpeed(dt) end
		aplJump(); aplAntiRag(); aplAntiGrab(); aplNoSlow(dt); aplCostas()
	end
	if S.grabAssist and S.alvoGrabTravado and now <= S.tJanelaGrab then aplGrabAssist(false, true)
	elseif S.alvoGrabTravado and now > S.tJanelaGrab then S.alvoGrabTravado = nil end
	local kaAtk = procKa(now, dt)
	procClk(now, kaAtk, dt)
	if S.mouseLivre then aplMouseLivre() end
	if S.syncEsp then S.syncEsp(now) end
end)

RunService.Heartbeat:Connect(function(dt)
	if not sessaoAtiva() then return end
	local now = os.clock()
	if S.noClip then aplNoClip() end
	if S.inv then updInv(0, now) else
		if S.flyOn then aplFly(dt) end
		aplJump(); aplAntiRag(); aplAntiGrab(); aplNoSlow(dt); aplCostas()
	end
	if S.grabAssist and S.alvoGrabTravado and now <= S.tJanelaGrab then aplGrabAssist(false, true) end
	local kaAtk = procKa(now, dt)
	procClk(now, kaAtk, dt)
	restPulso()
	FN.syncHitMarc()
	if S.mouseLivre then aplMouseLivre() end
end)

Players.PlayerRemoving:Connect(function(plr)
	if S.alvo == plr.Character or (S.alvo and S.alvo.Parent == plr.Character) then S.alvo = nil end
	if S.alvoPvp == plr then S.alvoPvp = nil end
	if S.alvoKa == plr then S.alvoKa = nil end
	if S.alvoTrava == plr then S.alvoTrava = nil end
	if S.alvoGrabTravado == plr then S.alvoGrabTravado = nil end
	if S.alvoHitProx == plr then S.alvoHitProx = nil end
	limpMarc(plr)
	if S.limpEspPlr then S.limpEspPlr(plr) end
end)

-- ============================================================================
-- [MÓDULO ÚNICO CONSOLIDADO V20]: GRAB V + AUTO-HIT TRAVADO [T] + RECUPERAR [F6]
-- Apague tudo a partir de 'task.spawn(function()' do módulo anterior e cole este.
-- ============================================================================
task.spawn(function()
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	local ContextActionService = game:GetService("ContextActionService")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local VirtualInputManager = pcall(function() return game:GetService("VirtualInputManager") end) and game:GetService("VirtualInputManager") or nil
	local CoreGui = game:GetService("CoreGui")
	local LocalPlayer = Players.LocalPlayer

	pcall(function() ContextActionService:UnbindAction("VoidModuloGrabFiltroG") end)
	pcall(function() ContextActionService:UnbindAction("VoidModuloGrabFiltroV") end)
	pcall(function() ContextActionService:UnbindAction("VoidModuloRapidKillT") end)
	pcall(function() ContextActionService:UnbindAction("VoidModuloForceRespawnF6") end)

	pcall(function()
		workspace.FallenPartsDestroyHeight = -50000
	end)

	-- ========================================================================
	-- MAPEAMENTO APENAS DO GRAB REMOTE VALIDADO (ZERO HONEYPOTS / ZERO KICK 267)
	-- ========================================================================
	local GrabRemote = nil
	task.spawn(function()
		pcall(function()
			local packages = ReplicatedStorage:FindFirstChild("Packages")
			local knit = packages and packages:FindFirstChild("Knit")
			local services = knit and knit:FindFirstChild("Services")
			local combat = services and services:FindFirstChild("CombatService")
			local rf = combat and combat:FindFirstChild("RF")
			GrabRemote = rf and rf:FindFirstChild("Grab")
		end)
	end)

	-- ========================================================================
	-- CONFIGURAÇÕES E ESTADOS GERAIS
	-- ========================================================================
	local ATRASO_SYNC_TP = 0.02
	local JANELA_RAJADA_V = 0.40
	local GRABS_POR_FRAME = 6
	local RANGE_ESTENDIDO = 5000
	local INTERVALO_CLIQUE_T = 0.016

	local filtroTexto = ""
	local alvoTravado = nil
	local tFimRajada = 0
	local tokenExecucao = 0
	local tamanhosSalvos = {}
	local isolamentoAtivo = false

	local rapidKillAtivo = false
	local alvoAutoHitTravado = nil
	local tamanhoOriginalAutoHit = nil
	local ultimoPulsoClique = 0
	local ultimoHpTexto = ""
	local ultimaPosArena = nil

	local function aplicarAlcanceGrab()
		local char = LocalPlayer.Character
		if not char then return end
		for _, obj in ipairs(char:GetDescendants()) do
			if (obj:IsA("NumberValue") or obj:IsA("IntValue")) then
				local n = obj.Name:lower()
				if n:find("range") or n:find("grab") then
					pcall(function() obj.Value = RANGE_ESTENDIDO end)
				end
			end
		end
		pcall(function()
			LocalPlayer:SetAttribute("GrabRange", RANGE_ESTENDIDO)
			LocalPlayer:SetAttribute("Range", RANGE_ESTENDIDO)
		end)
	end

	LocalPlayer.CharacterAdded:Connect(function()
		task.wait(0.8)
		aplicarAlcanceGrab()
	end)
	if LocalPlayer.Character then aplicarAlcanceGrab() end

	-- ========================================================================
	-- 1. INTEGRAÇÃO NA UI (ABA COMBAT)
	-- ========================================================================
	local boxFocus, cardHitbox, scrollCombat
	local tLimite = os.clock() + 10
	while os.clock() < tLimite and not boxFocus do
		for _, root in ipairs({ CoreGui, LocalPlayer:FindFirstChildOfClass("PlayerGui") }) do
			if root then
				for _, obj in ipairs(root:GetDescendants()) do
					if obj:IsA("TextBox") and type(obj.PlaceholderText) == "string" and obj.PlaceholderText:find("Focus") then
						boxFocus = obj
						cardHitbox = obj.Parent
						scrollCombat = cardHitbox and cardHitbox.Parent
						break
					end
				end
			end
			if boxFocus then break end
		end
		if not boxFocus then task.wait(0.2) end
	end

	local function recuperarPersonagemNaSala()
		pcall(function()
			local char = LocalPlayer.Character
			if char then
				for _, inst in ipairs(char:GetDescendants()) do
					if inst:IsA("Weld") or inst:IsA("WeldConstraint") or inst:IsA("Motor6D") then
						pcall(function() inst:Destroy() end)
					end
				end
				local hum = char:FindFirstChildOfClass("Humanoid")
				if hum then
					pcall(function()
						hum.PlatformStand = false
						hum.Sit = false
						hum:ChangeState(Enum.HumanoidStateType.Dead)
						hum.Health = 0
					end)
				end
				pcall(function() char:BreakJoints() end)
			end

			task.wait(0.35)

			local atual = LocalPlayer.Character
			if not atual or not atual:FindFirstChild("HumanoidRootPart") then
				if atual then
					pcall(function()
						LocalPlayer.Character = nil
						atual:Destroy()
					end)
				end

				local novoModel = Instance.new("Model")
				novoModel.Name = LocalPlayer.Name

				local hrp = Instance.new("Part")
				hrp.Name = "HumanoidRootPart"
				hrp.Size = Vector3.new(2, 2, 1)
				hrp.Transparency = 1
				hrp.CanCollide = false
				hrp.CFrame = ultimaPosArena or CFrame.new(0, 35, 0)
				hrp.Parent = novoModel

				local torso = Instance.new("Part")
				torso.Name = "Torso"
				torso.Size = Vector3.new(2, 2, 1)
				torso.BrickColor = BrickColor.new("Really black")
				torso.CFrame = hrp.CFrame
				torso.Parent = novoModel

				local head = Instance.new("Part")
				head.Name = "Head"
				head.Size = Vector3.new(1.2, 1.2, 1.2)
				head.BrickColor = BrickColor.new("Institutional white")
				head.CFrame = hrp.CFrame + Vector3.new(0, 1.6, 0)
				head.Parent = novoModel

				local w1 = Instance.new("WeldConstraint")
				w1.Part0 = hrp
				w1.Part1 = torso
				w1.Parent = hrp

				local w2 = Instance.new("WeldConstraint")
				w2.Part0 = hrp
				w2.Part1 = head
				w2.Parent = hrp

				local hum = Instance.new("Humanoid")
				hum.Name = "Humanoid"
				hum.MaxHealth = 100
				hum.Health = 100
				hum.WalkSpeed = 24
				hum.JumpPower = 50
				hum.Parent = novoModel

				novoModel.PrimaryPart = hrp
				novoModel.Parent = workspace
				LocalPlayer.Character = novoModel

				local cam = workspace.CurrentCamera
				if cam then
					cam.CameraSubject = hum
					cam.CameraType = Enum.CameraType.Custom
				end
			else
				local hrp = atual:FindFirstChild("HumanoidRootPart")
				local hum = atual:FindFirstChildOfClass("Humanoid")
				if hrp then
					hrp.AssemblyLinearVelocity = Vector3.zero
					hrp.AssemblyAngularVelocity = Vector3.zero
					hrp.CFrame = ultimaPosArena or CFrame.new(0, 35, 0)
				end
				if hum then
					hum.PlatformStand = false
					hum.Sit = false
					hum:ChangeState(Enum.HumanoidStateType.GettingUp)
					local cam = workspace.CurrentCamera
					if cam then
						cam.CameraSubject = hum
						cam.CameraType = Enum.CameraType.Custom
					end
				end
			end
		end)
	end

	local btnRapidKill = nil
	local function atualizarVisualBtnRapid(infoHp)
		if not btnRapidKill then return end
		if not rapidKillAtivo then
			btnRapidKill.Text = "Auto-Hit Travado [T]: OFF"
			btnRapidKill.BackgroundColor3 = Color3.fromRGB(34, 34, 46)
		else
			local sufixo = (infoHp and infoHp ~= "") and (" | " .. infoHp) or ""
			btnRapidKill.Text = "Auto-Hit Travado [T]: ON" .. sufixo
			btnRapidKill.BackgroundColor3 = Color3.fromRGB(145, 45, 220)
		end
	end

	if boxFocus and cardHitbox and not cardHitbox:FindFirstChild("VoidModuloUnicoV20") then
		local marcador = Instance.new("Folder")
		marcador.Name = "VoidModuloUnicoV20"
		marcador.Parent = cardHitbox

		local passoY = boxFocus.Size.Y.Offset + 4
		local alturaExtra = passoY * 3

		cardHitbox.Size = UDim2.new(cardHitbox.Size.X.Scale, cardHitbox.Size.X.Offset, cardHitbox.Size.Y.Scale, cardHitbox.Size.Y.Offset + alturaExtra)
		if scrollCombat and scrollCombat:IsA("ScrollingFrame") then
			for _, irmao in ipairs(scrollCombat:GetChildren()) do
				if irmao:IsA("GuiObject") and irmao ~= cardHitbox and irmao.Position.Y.Offset > cardHitbox.Position.Y.Offset then
					irmao.Position = UDim2.new(irmao.Position.X.Scale, irmao.Position.X.Offset, irmao.Position.Y.Scale, irmao.Position.Y.Offset + alturaExtra)
				end
			end
			scrollCombat.CanvasSize = UDim2.new(0, 0, 0, scrollCombat.CanvasSize.Y.Offset + alturaExtra)
		end

		local bxGrab = boxFocus:Clone()
		bxGrab.Name = "VoidGrabFilterBox"
		bxGrab.Text = ""
		bxGrab.PlaceholderText = "Filtro Grab V / Auto-Hit T..."
		bxGrab.Position = UDim2.new(boxFocus.Position.X.Scale, boxFocus.Position.X.Offset, boxFocus.Position.Y.Scale, boxFocus.Position.Y.Offset + passoY)
		bxGrab.Parent = cardHitbox

		bxGrab:GetPropertyChangedSignal("Text"):Connect(function()
			filtroTexto = bxGrab.Text or ""
			alvoAutoHitTravado = nil
			if filtroTexto:gsub("%s+", "") == "" then
				alvoTravado = nil
				tokenExecucao += 1
			end
		end)

		btnRapidKill = Instance.new("TextButton")
		btnRapidKill.Name = "VoidRapidKillBtn"
		btnRapidKill.Size = UDim2.new(boxFocus.Size.X.Scale, boxFocus.Size.X.Offset, 0, boxFocus.Size.Y.Offset)
		btnRapidKill.Position = UDim2.new(boxFocus.Position.X.Scale, boxFocus.Position.X.Offset, boxFocus.Position.Y.Scale, boxFocus.Position.Y.Offset + (passoY * 2))
		btnRapidKill.Font = Enum.Font.GothamBold
		btnRapidKill.TextSize = 12
		btnRapidKill.TextColor3 = Color3.new(1, 1, 1)
		btnRapidKill.AutoButtonColor = false
		btnRapidKill.Parent = cardHitbox
		local c1 = Instance.new("UICorner")
		c1.CornerRadius = UDim.new(0, 6)
		c1.Parent = btnRapidKill
		atualizarVisualBtnRapid("")

		local btnForceRespawn = Instance.new("TextButton")
		btnForceRespawn.Name = "VoidForceRespawnBtn"
		btnForceRespawn.Size = UDim2.new(boxFocus.Size.X.Scale, boxFocus.Size.X.Offset, 0, boxFocus.Size.Y.Offset)
		btnForceRespawn.Position = UDim2.new(boxFocus.Position.X.Scale, boxFocus.Position.X.Offset, boxFocus.Position.Y.Scale, boxFocus.Position.Y.Offset + (passoY * 3))
		btnForceRespawn.BackgroundColor3 = Color3.fromRGB(175, 45, 55)
		btnForceRespawn.Text = "Recuperar Corpo na Sala [F6]"
		btnForceRespawn.Font = Enum.Font.GothamBold
		btnForceRespawn.TextSize = 12
		btnForceRespawn.TextColor3 = Color3.new(1, 1, 1)
		btnForceRespawn.AutoButtonColor = false
		btnForceRespawn.Parent = cardHitbox
		local c2 = Instance.new("UICorner")
		c2.CornerRadius = UDim.new(0, 6)
		c2.Parent = btnForceRespawn

		btnForceRespawn.Activated:Connect(function()
			btnForceRespawn.Text = "Recuperando na sala..."
			task.spawn(recuperarPersonagemNaSala)
			task.delay(1.2, function()
				if btnForceRespawn then
					btnForceRespawn.Text = "Recuperar Corpo na Sala [F6]"
				end
			end)
		end)
	end

	-- ========================================================================
	-- 2. FUNÇÕES AUXILIARES DE DETECÇÃO DE AGARRE E BUSCA DE ALVO
	-- ========================================================================
	local function restaurarTerceiros()
		if not isolamentoAtivo then return end
		isolamentoAtivo = false
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character then
				local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
				if hrp then
					local origSize = tamanhosSalvos[plr]
					hrp.Size = (origSize and origSize.X >= 1) and origSize or Vector3.new(2, 2, 1)
				end
			end
		end
		table.clear(tamanhosSalvos)
	end

	local function restaurarHitboxAutoHit()
		if alvoAutoHitTravado and alvoAutoHitTravado.Character then
			local hrp = alvoAutoHitTravado.Character:FindFirstChild("HumanoidRootPart")
			if hrp then
				hrp.Size = tamanhoOriginalAutoHit or Vector3.new(2, 2, 1)
			end
		end
		tamanhoOriginalAutoHit = nil
	end

	local function estouSegurandoAlguem()
		local myChar = LocalPlayer.Character
		if not myChar then return false end
		for _, inst in ipairs(myChar:GetDescendants()) do
			if inst:IsA("Weld") or inst:IsA("WeldConstraint") or inst:IsA("Motor6D") then
				if (inst.Part0 and not inst.Part0:IsDescendantOf(myChar)) or (inst.Part1 and not inst.Part1:IsDescendantOf(myChar)) then
					return true
				end
			end
		end
		return false
	end

	local function alvoJaFoiAgarrado(alvoPlr)
		local myChar = LocalPlayer.Character
		local tgtChar = alvoPlr and alvoPlr.Character
		if not myChar or not tgtChar then return false end

		local tgtHum = tgtChar:FindFirstChildOfClass("Humanoid")
		if tgtHum and tgtHum.PlatformStand then
			return true
		end

		for _, inst in ipairs(myChar:GetDescendants()) do
			if (inst:IsA("Weld") or inst:IsA("WeldConstraint") or inst:IsA("Motor6D")) then
				if (inst.Part0 and inst.Part0:IsDescendantOf(tgtChar)) or (inst.Part1 and inst.Part1:IsDescendantOf(tgtChar)) then
					return true
				end
			end
		end

		for _, inst in ipairs(tgtChar:GetDescendants()) do
			if (inst:IsA("Weld") or inst:IsA("WeldConstraint") or inst:IsA("Motor6D")) then
				if (inst.Part0 and inst.Part0:IsDescendantOf(myChar)) or (inst.Part1 and inst.Part1:IsDescendantOf(myChar)) then
					return true
				end
			end
		end

		return false
	end

	local function estaDigitando()
		return UserInputService:GetFocusedTextBox() ~= nil
	end

	local function getListaFiltro()
		local t = {}
		for tok in string.gmatch(filtroTexto:lower(), "[^,%s]+") do
			if #tok > 0 then table.insert(t, tok) end
		end
		return t
	end

	local function temFiltroAtivo()
		return #getListaFiltro() > 0
	end

	local function buscarAlvoFiltro(meuRoot, permitirMaisProximoSeVazio)
		local lista = getListaFiltro()
		local bestPlr, bestRoot, bestDist = nil, nil, math.huge
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character then
				local ra = plr.Character:FindFirstChild("HumanoidRootPart")
				local ha = plr.Character:FindFirstChildOfClass("Humanoid")
				if ra and ha and ha.Health > 0 then
					local bateu = false
					if #lista > 0 then
						local n1 = plr.Name:lower()
						local n2 = (plr.DisplayName or ""):lower()
						for _, termo in ipairs(lista) do
							if n1:find(termo, 1, true) or n2:find(termo, 1, true) then
								bateu = true
								break
							end
						end
					elseif permitirMaisProximoSeVazio then
						bateu = true
					end
					if bateu then
						local d = (ra.Position - meuRoot.Position).Magnitude
						if d < bestDist then
							bestDist, bestPlr, bestRoot = d, plr, ra
						end
					end
				end
			end
		end
		return bestPlr, bestRoot
	end

	-- ========================================================================
	-- 3. POSICIONAMENTO DO GRAB V E DO AUTO-HIT TRAVADO T (PRECISÃO TOTAL)
	-- ========================================================================
	local function alinharParaGrabV(alvoPlr, alvoRoot)
		local ch = LocalPlayer.Character
		local mr = ch and ch:FindFirstChild("HumanoidRootPart")
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if not ch or not mr or not alvoRoot or not alvoRoot.Parent then return false end

		if hum then
			if hum.Sit then hum.Sit = false end
			if hum.PlatformStand then hum.PlatformStand = false end
			local st = hum:GetState()
			if st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Physics then
				hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
		end

		isolamentoAtivo = true
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character then
				local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
				if hrp then
					if not tamanhosSalvos[plr] then
						tamanhosSalvos[plr] = hrp.Size
					end
					if plr == alvoPlr then
						hrp.Size = Vector3.new(5, 5, 5)
						hrp.CanCollide = false
					else
						hrp.Size = Vector3.new(0.05, 0.05, 0.05)
					end
				end
			end
		end

		local vel = alvoRoot.AssemblyLinearVelocity
		local velPlana = Vector3.new(vel.X, 0, vel.Z)
		local posBase = alvoRoot.Position + (velPlana * 0.025)

		local look = alvoRoot.CFrame.LookVector
		local flatLook = Vector3.new(look.X, 0, look.Z)
		if flatLook.Magnitude < 0.05 then flatLook = Vector3.new(0, 0, -1) else flatLook = flatLook.Unit end

		local posColada = posBase - (flatLook * 0.95)
		local cfAlinhado = CFrame.lookAt(posColada, posBase + (flatLook * 2))

		mr.AssemblyLinearVelocity = velPlana
		mr.AssemblyAngularVelocity = Vector3.zero
		mr.CFrame = cfAlinhado
		return true
	end

	local function posicionarAutoHitTravado(alvoPlr, alvoRoot)
		local ch = LocalPlayer.Character
		local mr = ch and ch:FindFirstChild("HumanoidRootPart")
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if not ch or not mr or not alvoRoot or not alvoRoot.Parent then return false end

		if hum then
			hum.AutoRotate = false
			if hum.Sit then hum.Sit = false end
			if hum.PlatformStand then hum.PlatformStand = false end
		end

		if not tamanhoOriginalAutoHit then
			tamanhoOriginalAutoHit = alvoRoot.Size
		end
		alvoRoot.Size = Vector3.new(4.5, 4.5, 4.5)
		alvoRoot.CanCollide = false

		local vel = alvoRoot.AssemblyLinearVelocity
		local velPlana = Vector3.new(vel.X, 0, vel.Z)
		local posAlvoPrevista = alvoRoot.Position + (velPlana * 0.03)

		local look = alvoRoot.CFrame.LookVector
		local flatLook = Vector3.new(look.X, 0, look.Z)
		if flatLook.Magnitude < 0.05 then flatLook = Vector3.new(0, 0, -1) else flatLook = flatLook.Unit end

		local posCostas = posAlvoPrevista - (flatLook * 1.25)
		local pontoMira = Vector3.new(posAlvoPrevista.X, posCostas.Y, posAlvoPrevista.Z)
		local cfTravado = CFrame.lookAt(posCostas, pontoMira)

		mr.AssemblyLinearVelocity = velPlana
		mr.AssemblyAngularVelocity = Vector3.zero
		mr.CFrame = cfTravado
		return true
	end

	local function dispararPulsoGrabCompleto(alvoChar)
		if GrabRemote and GrabRemote.Parent then
			task.spawn(function() pcall(function() GrabRemote:InvokeServer() end) end)
			if alvoChar then
				task.spawn(function() pcall(function() GrabRemote:InvokeServer(alvoChar) end) end)
			end
		end

		if VirtualInputManager then
			pcall(function()
				VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.G, false, game)
				task.defer(function()
					pcall(function()
						VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.G, false, game)
					end)
				end)
			end)
		end
	end

	local function dispararCliqueLegitimo()
		if type(mouse1click) == "function" then
			pcall(mouse1click)
		end

		local ch = LocalPlayer.Character
		if ch then
			local tool = ch:FindFirstChildOfClass("Tool")
			if tool then
				pcall(function() tool:Activate() end)
			end
		end
	end

	local function alternarRapidKill(novoEstado)
		rapidKillAtivo = novoEstado
		ultimoHpTexto = ""

		if not rapidKillAtivo then
			restaurarHitboxAutoHit()
			alvoAutoHitTravado = nil
			local ch = LocalPlayer.Character
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.AutoRotate = true
			end
		else
			local ch = LocalPlayer.Character
			local mr = ch and ch:FindFirstChild("HumanoidRootPart")
			if mr then
				local plrAlvo = buscarAlvoFiltro(mr, true)
				alvoAutoHitTravado = plrAlvo
			end
		end

		atualizarVisualBtnRapid("")
	end

	if btnRapidKill then
		btnRapidKill.Activated:Connect(function()
			alternarRapidKill(not rapidKillAtivo)
		end)
	end

	local function finalizarRajada(meuToken)
		if meuToken == tokenExecucao then
			alvoTravado = nil
			tokenExecucao += 1
			restaurarTerceiros()
		end
	end

	local function dispararRajadaGrab(meuToken, plrAlvo)
		local connSpam
		connSpam = RunService.Heartbeat:Connect(function()
			if meuToken ~= tokenExecucao or os.clock() > tFimRajada or not alvoTravado then
				if connSpam then connSpam:Disconnect() end
				finalizarRajada(meuToken)
				return
			end
			if alvoJaFoiAgarrado(alvoTravado) then
				if connSpam then connSpam:Disconnect() end
				finalizarRajada(meuToken)
				return
			end
			local tChar = plrAlvo.Character
			local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
			if tRoot then
				alinharParaGrabV(plrAlvo, tRoot)
			end
			for _ = 1, GRABS_POR_FRAME do
				dispararPulsoGrabCompleto(tChar)
			end
		end)
	end

	local function executarTpESpamGrabNoV()
		if not temFiltroAtivo() or estaDigitando() then return end
		local ch = LocalPlayer.Character
		local mr = ch and ch:FindFirstChild("HumanoidRootPart")
		if not mr then return end

		local plrAlvo, rootAlvo = buscarAlvoFiltro(mr, false)
		if not plrAlvo or not rootAlvo then return end

		tokenExecucao += 1
		local meuToken = tokenExecucao
		alvoTravado = plrAlvo
		tFimRajada = os.clock() + JANELA_RAJADA_V

		aplicarAlcanceGrab()
		alinharParaGrabV(plrAlvo, rootAlvo)

		task.delay(ATRASO_SYNC_TP, function()
			if meuToken == tokenExecucao and alvoTravado then
				dispararRajadaGrab(meuToken, plrAlvo)
			end
		end)
	end

	-- ========================================================================
	-- 4. LOOP PRINCIPAL (RENDERSTEPPED PARA TRAVA DE MIRA + HEARTBEAT)
	-- ========================================================================
	RunService.RenderStepped:Connect(function()
		if rapidKillAtivo and not alvoTravado and not estouSegurandoAlguem() then
			local ch = LocalPlayer.Character
			local mr = ch and ch:FindFirstChild("HumanoidRootPart")
			local mh = ch and ch:FindFirstChildOfClass("Humanoid")
			if mr and mh and mh.Health > 0 then
				if alvoAutoHitTravado then
					local tc = alvoAutoHitTravado.Character
					local th = tc and tc:FindFirstChildOfClass("Humanoid")
					local tr = tc and tc:FindFirstChild("HumanoidRootPart")
					if not tc or not th or th.Health <= 0 or not tr then
						restaurarHitboxAutoHit()
						alvoAutoHitTravado = nil
					end
				end

				if not alvoAutoHitTravado then
					local novoPlr = buscarAlvoFiltro(mr, true)
					alvoAutoHitTravado = novoPlr
				end

				if alvoAutoHitTravado and alvoAutoHitTravado.Character then
					local tChar = alvoAutoHitTravado.Character
					local rootAlvo = tChar:FindFirstChild("HumanoidRootPart")
					local tHum = tChar:FindFirstChildOfClass("Humanoid")
					if rootAlvo and tHum and tHum.Health > 0 then
						local hpStr = string.format("%s: %d/%d", alvoAutoHitTravado.Name:sub(1, 10), math.floor(tHum.Health), math.floor(tHum.MaxHealth))
						if hpStr ~= ultimoHpTexto then
							ultimoHpTexto = hpStr
							atualizarVisualBtnRapid(hpStr)
						end

						posicionarAutoHitTravado(alvoAutoHitTravado, rootAlvo)

						if (os.clock() - ultimoPulsoClique) >= INTERVALO_CLIQUE_T then
							ultimoPulsoClique = os.clock()
							dispararCliqueLegitimo()
						end
					end
				end
			end
		end
	end)

	RunService.Heartbeat:Connect(function()
		local ch = LocalPlayer.Character
		local mr = ch and ch:FindFirstChild("HumanoidRootPart")
		local mh = ch and ch:FindFirstChildOfClass("Humanoid")

		if mr and mh and mh.Health > 0 and mr.Position.Y >= -10 and mr.Position.Y <= 400 and mr.AssemblyLinearVelocity.Magnitude < 160 then
			ultimaPosArena = mr.CFrame
		end

		if alvoTravado and os.clock() <= tFimRajada then
			if alvoJaFoiAgarrado(alvoTravado) then
				finalizarRajada(tokenExecucao)
				return
			end
			local rAtual = alvoTravado.Character and alvoTravado.Character:FindFirstChild("HumanoidRootPart")
			local hAtual = alvoTravado.Character and alvoTravado.Character:FindFirstChildOfClass("Humanoid")
			if rAtual and hAtual and hAtual.Health > 0 then
				alinharParaGrabV(alvoTravado, rAtual)
			else
				finalizarRajada(tokenExecucao)
			end
		elseif isolamentoAtivo then
			alvoTravado = nil
			restaurarTerceiros()
		end
	end)

	ContextActionService:BindActionAtPriority("VoidModuloGrabFiltroV", function(_, inputState)
		if estaDigitando() or not temFiltroAtivo() then
			return Enum.ContextActionResult.Pass
		end
		if inputState == Enum.UserInputState.Begin then
			executarTpESpamGrabNoV()
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.ContextActionPriority.High.Value + 800, Enum.KeyCode.V)

	ContextActionService:BindActionAtPriority("VoidModuloRapidKillT", function(_, inputState)
		if estaDigitando() then
			return Enum.ContextActionResult.Pass
		end
		if inputState == Enum.UserInputState.Begin then
			alternarRapidKill(not rapidKillAtivo)
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.ContextActionPriority.High.Value + 800, Enum.KeyCode.T)

	ContextActionService:BindActionAtPriority("VoidModuloForceRespawnF6", function(_, inputState)
		if estaDigitando() then
			return Enum.ContextActionResult.Pass
		end
		if inputState == Enum.UserInputState.Begin then
			task.spawn(recuperarPersonagemNaSala)
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.ContextActionPriority.High.Value + 800, Enum.KeyCode.F6)
end)

