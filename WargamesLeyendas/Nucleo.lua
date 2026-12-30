-- Wargames Leyendas · Motor: misiones, objetos, pasos, cierres de banda y ritmo semanal
-- Creado por Don Arequipa - Líder de la Comunidad Wargames.
local ADDON, W = ...
_G.WargamesLeyendas = W
W.VERSION = GetAddOnMetadata(ADDON, "Version") or "1.0.0"
W.MEDIA = "Interface\\AddOns\\WargamesLeyendas\\Media\\"
W.C = { oro = "|cffff8000", claro = "|cffffb866", verde = "|cff5fd47a", gris = "|cff8f8f96", blanco = "|cffffffff", rojo = "|cffff5a4a", azul = "|cff7fd0ff" }
local C = W.C
local SEMANA = 7 * 86400

local DB, PJ
local completadas, enRegistro, objetivos, tituloAId = {}, {}, {}, {}
local pendienteEntrega, ultimaConsulta = nil, -99
local cache = {}
W.cierres = {}

function W.Decir(m) DEFAULT_CHAT_FRAME:AddMessage("|cffc81e2bWargames|r " .. C.oro .. "Leyendas|r: " .. m) end
function W.Sonar(n) if DB and DB.sonido then PlaySound(n) end end

local ultimoAviso = {}
function W.Avisar(t, color)
	local ahora = GetTime()
	if (ultimoAviso[t] or -9) + 6 > ahora then return end
	ultimoAviso[t] = ahora
	if DB.alertas and RaidNotice_AddMessage and RaidWarningFrame then RaidNotice_AddMessage(RaidWarningFrame, (color or C.claro) .. t .. "|r", ChatTypeInfo["RAID_WARNING"]) end
	W.Sonar("RaidWarning")
	W.Decir((color or C.claro) .. t .. "|r")
end

-- ---------------------------------------------------------------- utilidades

function W.Contar(id) return GetItemCount(id, true) or 0 end
function W.Icono(id)
	local t = GetItemIcon and GetItemIcon(id) or select(10, GetItemInfo(id))
	return t or W.iconos[id] or "Interface\\Icons\\INV_Misc_QuestionMark"
end
function W.Nombre(id, reserva) return id and GetItemInfo(id) or reserva end
function W.Texto(s) return (s or ""):gsub("{s:(%d+):([^}]*)}", function(id, r) return C.azul .. (GetSpellInfo(tonumber(id)) or r) .. "|r" end) end
function W.Tiempo(s)
	s = math.max(0, math.floor(s))
	local d, h = math.floor(s / 86400), math.floor(s % 86400 / 3600)
	if d > 0 then return d .. " d " .. h .. " h" end
	return h > 0 and (h .. " h " .. math.floor(s % 3600 / 60) .. " min") or (math.floor(s / 60) .. ":" .. ("%02d"):format(s % 60))
end
function W.PorId(id) for i, l in ipairs(W.leyendas) do if l.id == id then return l, i end end end
function W.Clave(ley, i) return ley.id .. ":" .. i end
function W.Tooltip(dueno, id, extra)
	GameTooltip:SetOwner(dueno, "ANCHOR_RIGHT")
	GameTooltip:SetHyperlink("item:" .. id .. ":0:0:0:0:0:0:0")
	if extra then GameTooltip:AddLine(extra, 1, 0.72, 0.4) end
	GameTooltip:Show()
end

-- ---------------------------------------------------------------- registro de misiones

local function LeerRegistro()
	local antes, plegada = enRegistro, false
	enRegistro = {}
	for i = 1, GetNumQuestLogEntries() do
		local titulo, _, _, _, cabecera, recogida, completa = GetQuestLogTitle(i)
		if cabecera then plegada = plegada or (recogida and true)
		elseif titulo then
			local id = tonumber((GetQuestLink(i) or ""):match("|Hquest:(%d+)"))
			if id then
				enRegistro[id], tituloAId[titulo] = true, id
				local o = {}
				for k = 1, GetNumQuestLeaderBoards(i) or 0 do
					local txt = GetQuestLogLeaderBoard(k, i)
					if txt then
						local a, b = txt:match("(%d+)%s*/%s*(%d+)")
						o[#o + 1] = { (txt:gsub("%s*:?%s*%d+%s*/%s*%d+", "")), tonumber(a), tonumber(b) }
					end
				end
				objetivos[id] = o
			end
		end
	end
	if pendienteEntrega and antes[pendienteEntrega] and not enRegistro[pendienteEntrega] then
		PJ.hechas[pendienteEntrega] = true
		pendienteEntrega = nil
	elseif plegada then
		-- Con una cabecera plegada el juego no enseña sus misiones: se conserva lo último que se vio
		for id in pairs(antes) do enRegistro[id] = true end
	end
	PJ.registro = {}
	for id in pairs(W.misiones) do if enRegistro[id] then PJ.registro[id] = true end end
end
function W.EnRegistro(id) return enRegistro[id] end
function W.Hecha(id) return (completadas[id] or PJ.hechas[id]) and true or false end
function W.PedirCompletadas(forzar)
	if QueryQuestsCompleted and (forzar or GetTime() - ultimaConsulta > 10) then ultimaConsulta = GetTime(); QueryQuestsCompleted() end
end

-- ---------------------------------------------------------------- estado de los pasos

local function Propio(ley, i)
	local p = ley.pasos[i]
	if PJ.manual[W.Clave(ley, i)] then return true end
	if p.itemHecho and W.Contar(p.itemHecho) > 0 then return true end
	if p.mision then return W.Hecha(p.mision) or (p.modo == "aceptar" and enRegistro[p.mision]) and true or false end
	if p.items then
		for _, it in ipairs(p.items) do if W.Contar(it[1]) < it[2] then return false end end
		return true
	end
	return false
end

--- { hecho = {}, actual = paso que toca (nil: terminada), n = hechos, total = pasos que cuentan }
function W.Estado(ley)
	local e = cache[ley.id]
	if e then return e end
	e = { hecho = {}, n = 0, total = 0 }
	cache[ley.id] = e
	local tiene = 0
	for _, id in ipairs(ley.final) do if W.Contar(id) > 0 then tiene = tiene + 1 end end
	local final = tiene > 0 and (ley.finalModo ~= "todas" or tiene == #ley.final)
	-- Los objetos se gastan al entregar: una misión posterior ya hecha da por buenos los pasos de antes
	local ultimo = 0
	for i, p in ipairs(ley.pasos) do
		e.hecho[i] = Propio(ley, i)
		if e.hecho[i] then
			if p.mision and not p.opcional then ultimo = i end
			for k = 1, i - 1 do if ley.pasos[k].previo then e.hecho[k] = true end end
		end
	end
	for i, p in ipairs(ley.pasos) do
		if not p.opcional then
			if final or i < ultimo then e.hecho[i] = true end
			e.total = e.total + 1
			if e.hecho[i] then e.n = e.n + 1 elseif not e.actual then e.actual = i end
		end
	end
	return e
end
function W.Sucio() cache = {} end

function W.Activa(ley)
	if PJ.activas[ley.id] ~= nil then return PJ.activas[ley.id] end
	if ley.noDisponible then return false end
	local e = W.Estado(ley)
	return e.n > 0 and e.actual ~= nil
end
function W.Seguida()
	local l = PJ.seguir and W.PorId(PJ.seguir)
	if l then return l end
	for _, x in ipairs(W.leyendas) do if W.Activa(x) then return x end end
	return W.leyendas[1]
end
--- Pasos en curso de las leyendas que llevas: { {ley, paso, i} }
function W.EnCurso()
	if cache.curso then return cache.curso end
	local t = {}
	for _, ley in ipairs(W.leyendas) do
		if W.Activa(ley) then local i = W.Estado(ley).actual; if i then t[#t + 1] = { ley, ley.pasos[i], i } end end
	end
	cache.curso = t
	return t
end

function W.Barras(ley, i)
	local p, t = ley.pasos[i], {}
	for _, it in ipairs(p.items or {}) do t[#t + 1] = { W.Nombre(it[1], it[3]), math.min(W.Contar(it[1]), it[2]), it[2], it[1] } end
	if p.objetivos and p.mision and enRegistro[p.mision] then
		for _, o in ipairs(objetivos[p.mision] or {}) do if o[2] and o[3] then t[#t + 1] = { o[1], o[2], o[3] } end end
	end
	return t
end

-- Subpasos: solo se guarda cuántos llevas seguidos
function W.Subs(ley, i, hecho)
	local p = ley.pasos[i]
	if not p.sub then return 0, 0 end
	return hecho and #p.sub or math.min(PJ.sub[W.Clave(ley, i)] or 0, #p.sub), #p.sub
end
function W.PonerSub(ley, i, n)
	PJ.sub[W.Clave(ley, i)] = n > 0 and math.min(n, #ley.pasos[i].sub) or nil
	W.Refrescar()
end
function W.TocarSub(ley, i, k)
	local n = W.Subs(ley, i)
	W.PonerSub(ley, i, k <= n and k - 1 or k)
end
function W.EsAuto(p, k) for _, r in ipairs(p.auto or {}) do if r.sub == k then return true end end end
function W.MarcarPaso(ley, i)
	local k = W.Clave(ley, i)
	PJ.manual[k] = not PJ.manual[k] or nil
	W.Repasar()
end

-- ---------------------------------------------------------------- ritmo

local function Apuntar()
	for id, d in pairs(W.conHistorial) do
		local h = PJ.hist[id] or {}
		PJ.hist[id] = h
		local n, u = W.Contar(id), h[#h]
		if not u or u.n ~= n then
			h[#h + 1] = { t = time(), n = n }
			if u and n > u.n and W.Activa(d.ley) then W.Decir(("+%d %s: %s%d/%d|r"):format(n - u.n, d.nombre, C.claro, n, d.total)); W.Sonar("igQuestListOpen") end
			while #h > 200 do table.remove(h, 1) end
		end
	end
end
--- Ganado en 7 días, media por semana (tras la primera), semanas que faltan y cantidad actual
function W.Ritmo(id, total)
	local h, ahora, n = PJ.hist[id], time(), W.Contar(id)
	if not h or #h == 0 then return 0, nil, nil, n end
	local semana, ganado = 0, 0
	for k = 2, #h do
		local d = h[k].n - h[k - 1].n
		if d > 0 then ganado = ganado + d; if h[k].t >= ahora - SEMANA then semana = semana + d end end
	end
	local dias, media, faltan = (ahora - h[1].t) / 86400
	if dias >= 7 then
		media = ganado / (dias / 7)
		if media > 0 and n < total then faltan = math.ceil((total - n) / media) end
	end
	return semana, media, faltan, n
end
-- Almas por hora desde que entraste
local almas
local function MirarAlmas()
	local o = enRegistro[24547] and objetivos[24547] and objetivos[24547][1]
	if not (o and o[2]) then almas = nil return end
	if not almas or o[2] < almas.n then almas = { n = o[2], t = GetTime() } end
	almas.ahora, almas.total = o[2], o[3]
end
function W.Almas()
	if not almas or almas.ahora <= almas.n then return end
	local hora = (almas.ahora - almas.n) / math.max(60, GetTime() - almas.t) * 3600
	return almas.ahora - almas.n, hora, (almas.total - almas.ahora) / hora * 3600
end

-- ---------------------------------------------------------------- cierres de banda

function W.BandaDe(nombre)
	local n = (nombre or ""):lower()
	for clave, b in pairs(W.bandas) do for _, p in ipairs(b.patrones) do if n:find(p, 1, true) then return clave end end end
end
local function LeerCierres()
	W.cierres = {}
	for i = 1, GetNumSavedInstances() or 0 do
		local nombre, _, reinicio, dif, bloqueada, _, _, esBanda, maxJ = GetSavedInstanceInfo(i)
		local clave = bloqueada and esBanda ~= false and W.BandaDe(nombre)
		if clave then
			if not maxJ or maxJ == 0 then maxJ = (dif == 2 or dif == 4) and 25 or 10 end
			local c = { hasta = GetTime() + (reinicio or 0) }
			W.cierres[clave .. maxJ] = c
			W.cierres[clave] = W.cierres[clave] or c
		end
	end
end
--- libre (true/false), texto
function W.Cierre(s)
	local c = W.cierres[s.raid .. (s.tam or "")]
	if not c or c.hasta < GetTime() then return true, "libre esta semana" end
	return false, "guardado, reinicia en " .. W.Tiempo(c.hasta - GetTime())
end
function W.NombreBanda(s) return W.bandas[s.raid].nombre .. (s.tam and " " .. s.tam or "") end
--- ¿Estás dentro de la banda de este paso? Devuelve también si el tamaño vale.
function W.Dentro(p)
	if not p.semanal then return false end
	local nombre, tipo, _, _, maxJ = GetInstanceInfo()
	if tipo ~= "raid" or W.BandaDe(nombre) ~= p.semanal.raid then return false end
	return true, not p.semanal.tam or maxJ == p.semanal.tam
end

--- Pasos que puedes adelantar en las bandas de esta semana: { {s, {textos}} }
function W.PlanSemanal()
	local filas, vistas = {}, {}
	for _, x in ipairs(W.EnCurso()) do
		local ley, e = x[1], W.Estado(x[1])
		for i = x[3], #ley.pasos do
			local p = ley.pasos[i]
			if not e.hecho[i] and not p.opcional then
				if p.semanal then
					local k = p.semanal.raid .. (p.semanal.tam or "")
					if not vistas[k] then vistas[k] = { p.semanal, {} }; filas[#filas + 1] = vistas[k] end
					table.insert(vistas[k][2], { ley, p })
				elseif p.mision then break end
			end
		end
	end
	return filas
end
--- Materiales que aún te faltan: { {id, nombre, faltan} }
function W.Faltan(ley)
	local e, t = W.Estado(ley), {}
	if not e.actual then return t end
	for _, r in ipairs(ley.receta) do
		local n = W.Contar(r[1])
		if n < r[2] and not (r.cap and e.hecho[r.cap]) then t[#t + 1] = { r[1], W.Nombre(r[1], r[3]), r[2] - n } end
	end
	return t
end

-- ---------------------------------------------------------------- personajes

function W.GuardarPersonaje()
	local _, clase = UnitClass("player")
	local p = { nombre = UnitName("player"), clase = clase, t = time(), leyendas = {} }
	for _, ley in ipairs(W.leyendas) do
		local e = W.Estado(ley)
		if W.Activa(ley) or not e.actual then
			local mat
			for _, s in ipairs(ley.pasos) do if s.historial then mat = { s.items[1][3], W.Contar(s.historial), s.items[1][2] } end end
			p.leyendas[#p.leyendas + 1] = { id = ley.id, cap = e.actual, n = e.n, total = e.total, mat = mat }
		end
	end
	DB.personajes[(GetRealmName() or "?") .. "-" .. (p.nombre or "?")] = p
end

-- ---------------------------------------------------------------- ayuda en los objetos

local function AlVerObjeto(tip)
	if not DB or not DB.ayudaObjetos then return end
	local _, link = tip:GetItem()
	local id = link and tonumber(link:match("item:(%d+)"))
	local usos = id and W.materiales[id]
	if not usos then return end
	for _, u in ipairs(usos) do
		if W.Activa(u.ley) and W.Estado(u.ley).actual then
			tip:AddDoubleLine(C.oro .. u.ley.corto .. "|r", C.blanco .. math.min(W.Contar(id), u.total) .. "/" .. u.total .. "|r")
		end
	end
	if W.QuienNecesita then
		local q = W.QuienNecesita(id)
		if #q > 0 then tip:AddLine(C.gris .. "En tu grupo: " .. table.concat(q, ", ") .. "|r", 1, 1, 1, true) end
	end
	tip:Show()
end

-- ---------------------------------------------------------------- repaso y avisos de avance

local function MirarAvance()
	local huella = {}
	for _, ley in ipairs(W.leyendas) do
		local a = W.Estado(ley).actual or 0
		huella[#huella + 1] = a
		local antes = PJ.visto[ley.id]
		if antes and antes ~= a and W.Activa(ley) or antes and antes > 0 and a == 0 then
			if a == 0 then
				W.Decir(C.verde .. "¡" .. ley.nombre .. " es tuya! Enhorabuena.|r")
				if W.Celebrar then W.Celebrar(ley) end
			elseif antes > 0 and a > antes then
				W.Decir(C.verde .. "Paso hecho.|r Ahora: " .. C.claro .. ley.pasos[a].titulo .. "|r")
				W.Sonar("igQuestListComplete")
			end
		end
		PJ.visto[ley.id] = a
	end
	return table.concat(huella, ",")
end
local huellaAnterior
function W.Repasar()
	LeerRegistro()
	W.Sucio()
	Apuntar()
	MirarAlmas()
	local h = MirarAvance()
	if h ~= huellaAnterior then
		if huellaAnterior and W.Compartir then W.Compartir() end
		huellaAnterior = h
	end
	if W.Detectar then W.Detectar() end
	W.Refrescar()
end
function W.Refrescar()
	if not DB then return end
	if W.PintarRastreador then W.PintarRastreador() end
	if W.PintarVentana then W.PintarVentana() end
end

-- ---------------------------------------------------------------- lo guardado por WG Forja y WG Legendarios

local function Traer()
	local fdb, fpj, ldb, lpj = _G.WGForjaDB, _G.WGForjaPJ, _G.WGLegendariosDB, _G.WGLegendariosPJ
	local algo = false
	if not DB.traido and (fdb or ldb) then
		DB.traido = true
		if fdb then
			for k, v in pairs(fdb.personajes or {}) do DB.personajes[k] = DB.personajes[k] or v end
			for _, k in ipairs({ "alertas", "sonido", "compartir", "rastreador" }) do if fdb[k] ~= nil then DB[k] = fdb[k] end end
		end
		algo = true
	end
	if not PJ.traido and (fpj or lpj) then
		PJ.traido = true
		for k, v in pairs(lpj and lpj.manual or {}) do PJ.manual[k] = v end
		for k, v in pairs(lpj and lpj.sub or {}) do PJ.sub[k] = v end
		-- En la Forja solo coinciden los números de paso de las dos leyendas de Rasganorte
		for k, v in pairs(fpj and fpj.manual or {}) do if k:find("^agonia:") or k:find("^valanyr:") then PJ.manual[k] = v end end
		for _, o in ipairs({ fpj or {}, lpj or {} }) do for k, v in pairs(o.hechas or {}) do PJ.hechas[k] = v end end
		for k, v in pairs(fpj and fpj.activas or {}) do PJ.activas[k] = v end
		for k, v in pairs(fpj and fpj.hist or {}) do PJ.hist[k] = v end
		PJ.seguir = fpj and fpj.seguir or ldb and ldb.seguir or PJ.seguir
		algo = true
	end
	if algo then W.Decir("he traído tu progreso de WG Forja y WG Legendarios.") end
	local viejo = false
	for _, a in ipairs({ "WGForja", "WGLegendarios" }) do if IsAddOnLoaded(a) then DisableAddOn(a); viejo = true end end
	if viejo then W.Decir("he desactivado WG Forja y WG Legendarios, que ya van aquí dentro. Escribe /reload para terminar.") end
end

-- ---------------------------------------------------------------- arranque

W.SERIE = { rastreador = true, alertas = true, sonido = true, compartir = true, hermandad = true, comunidad = true, ayudaObjetos = true, minimapa = true, angulo = 200 }
W.misiones, W.materiales, W.conHistorial = {}, {}, {}
for _, ley in ipairs(W.leyendas) do
	for _, r in ipairs(ley.receta) do
		W.materiales[r[1]] = W.materiales[r[1]] or {}
		table.insert(W.materiales[r[1]], { ley = ley, total = r[2] })
	end
	for _, p in ipairs(ley.pasos) do
		if p.mision then W.misiones[p.mision] = true end
		if p.historial then W.conHistorial[p.historial] = { ley = ley, nombre = p.items[1][3], total = p.items[1][2] } end
	end
end

local ev, espera, consulta = CreateFrame("Frame"), nil, nil
W.ev = ev
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnUpdate", function(_, dt)
	if consulta then consulta = consulta - dt; if consulta <= 0 then consulta = nil; W.PedirCompletadas(true) end end
	if espera then espera = espera - dt; if espera <= 0 then espera = nil; W.Repasar() end end
end)
function W.Programar(s) espera = s or 0.4 end

ev:SetScript("OnEvent", function(self, e)
	if e == "PLAYER_LOGIN" then
		WGLeyendasDB, WGLeyendasPJ = WGLeyendasDB or {}, WGLeyendasPJ or {}
		DB, PJ = WGLeyendasDB, WGLeyendasPJ
		W.DB, W.PJ = DB, PJ
		for k, v in pairs(W.SERIE) do if DB[k] == nil then DB[k] = v end end
		for _, k in ipairs({ "personajes", "gente", "letra" }) do DB[k] = DB[k] or {} end
		for _, k in ipairs({ "manual", "hechas", "sub", "hist", "activas", "visto", "registro" }) do PJ[k] = PJ[k] or {} end
		for id in pairs(PJ.registro) do enRegistro[id] = true end
		Traer()
		W.Letra:Init(function() return DB.letra end)
		W.Letra.onChange = function() W.Refrescar() end
		for _, n in ipairs({ "QUEST_LOG_UPDATE", "BAG_UPDATE", "BANKFRAME_OPENED", "PLAYERBANKSLOTS_CHANGED", "QUEST_COMPLETE", "QUEST_QUERY_COMPLETE", "UPDATE_INSTANCE_INFO", "PLAYER_ENTERING_WORLD", "PLAYER_LOGOUT", "UNIT_INVENTORY_CHANGED", "ZONE_CHANGED_NEW_AREA" }) do self:RegisterEvent(n) end
		GameTooltip:HookScript("OnTooltipSetItem", AlVerObjeto)
		if ItemRefTooltip then ItemRefTooltip:HookScript("OnTooltipSetItem", AlVerObjeto) end
		if W.IniciarUI then W.IniciarUI() end
		if RequestRaidInfo then RequestRaidInfo() end
		consulta = 4
		W.Programar(1)
	elseif e == "QUEST_QUERY_COMPLETE" then
		local t = {}
		if GetQuestsCompleted then GetQuestsCompleted(t) end
		completadas = t
		W.Programar()
	elseif e == "QUEST_COMPLETE" then
		local id = tituloAId[GetTitleText and GetTitleText() or ""]
		if id then pendienteEntrega = id end
		consulta = 3
	elseif e == "UPDATE_INSTANCE_INFO" then LeerCierres(); W.Refrescar()
	elseif e == "PLAYER_LOGOUT" then W.Sucio(); W.GuardarPersonaje()
	else W.Programar() end
end)

-- ---------------------------------------------------------------- comandos

local AYUDA = "/wgl abre la guía · /wgl seguir · /wgl semana · /wgl hermandad · /wgl personajes · /wgl ajustes · /wgl siguiente · /wgl ok · /wgl atras · /wgl avisar · /wgl compra · /wgl actualizar · /wgl centrar"
SLASH_WARGAMESLEYENDAS1, SLASH_WARGAMESLEYENDAS2, SLASH_WARGAMESLEYENDAS3 = "/wgl", "/wgf", "/leyendas"
SlashCmdList.WARGAMESLEYENDAS = function(a)
	a = (a or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
	local ley = W.Seguida()
	local i = W.Estado(ley).actual
	if a == "" then W.Alternar()
	elseif a == "semana" or a == "personajes" or a == "ajustes" then W.Abrir(a)
	elseif a == "hermandad" or a == "banda" then W.Abrir("gente"); W.Preguntar()
	elseif a == "seguir" or a == "rastreador" then DB.rastreador = not DB.rastreador; W.Refrescar()
	elseif a == "avisar" then W.AvisarBanda(ley)
	elseif a == "compra" then W.DecirCompra(ley)
	elseif a == "actualizar" then W.PedirCompletadas(true); W.Repasar(); W.Decir("he vuelto a pedir al servidor tus misiones completadas.")
	elseif a == "centrar" then DB.pos, DB.posRastreador = nil, nil; W.Centrar(); W.Decir("ventanas en su sitio.")
	elseif a == "siguiente" or a == "ok" or a == "atras" then
		if not i then W.Decir(ley.nombre .. ": " .. C.verde .. "terminada.|r") return end
		local n, total = W.Subs(ley, i)
		if a ~= "siguiente" then n = math.max(0, math.min(total, n + (a == "ok" and 1 or -1))); W.PonerSub(ley, i, n) end
		W.Decir(C.claro .. ley.pasos[i].titulo .. "|r" .. (n < total and " → " .. ley.pasos[i].sub[n + 1] or ""))
	else W.Decir(AYUDA) end
end
function W.DecirCompra(ley)
	local t = {}
	for _, f in ipairs(W.Faltan(ley)) do t[#t + 1] = f[3] .. " × " .. (select(2, GetItemInfo(f[1])) or f[2]) end
	W.Decir(#t == 0 and "no te falta ningún material de " .. ley.corto .. "." or "para " .. C.claro .. ley.corto .. "|r te faltan: " .. table.concat(t, ", "))
end
