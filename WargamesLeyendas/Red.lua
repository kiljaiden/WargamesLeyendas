-- Wargames Leyendas · Progreso compartido, sin que salga nada en el chat:
--   tu grupo o banda y tu hermandad, por mensajes de addon; el resto de la comunidad, por el canal oculto «Wargames» (Canal.lua)
--   WGLY  «P2;agonia:13:22;...»  leyenda : paso que toca (0 = terminada) : cuántos fragmentos lleva    ·    «Q»  pregunta
--   Por el canal va lo mismo con «WGLY;» delante
local _, W = ...
local C, PRE = W.C, "WGLY"
local grupo, comunidad, ultimo, pendiente = {}, {}, {}, {}
W.grupo, W.comunidad = grupo, comunidad
local ESPERA = { WARGAMES = 120 }      -- segundos entre dos envíos propios; en los demás, 15
local function Canal() return _G.WargamesCanal end

local function CanalGrupo() return GetNumRaidMembers() > 0 and "RAID" or GetNumPartyMembers() > 0 and "PARTY" or nil end
local function Limpio(n) return n and n:gsub("%-.*$", "") end

local function Mio()
	local t = {}
	for _, ley in ipairs(W.leyendas) do
		local e = W.Estado(ley)
		if W.Activa(ley) or not e.actual then
			local n = 0
			for _, p in ipairs(ley.pasos) do if p.historial then n = W.Contar(p.historial) end end
			t[#t + 1] = ley.id .. ":" .. (e.actual or 0) .. ":" .. n
		end
	end
	return t
end
local function Enviar(canal)
	if GetTime() - (ultimo[canal] or -999) < (ESPERA[canal] or 15) then pendiente[canal] = pendiente[canal] or GetTime() + 15 return end
	local msg = "P2;" .. table.concat(Mio(), ";")
	if canal == "WARGAMES" then
		if not (Canal() and Canal():Enviar(PRE .. ";" .. msg)) then pendiente[canal] = GetTime() + 30 return end
	else SendAddonMessage(PRE, msg, canal) end
	ultimo[canal], pendiente[canal] = GetTime(), nil
end
function W.Compartir()
	local c = CanalGrupo()
	if c and W.DB.compartir then Enviar(c) end
	if IsInGuild() and W.DB.hermandad then Enviar("GUILD") end
	if W.DB.comunidad and #Mio() > 0 then Enviar("WARGAMES") end
end
function W.Preguntar()
	local c = CanalGrupo()
	if c then SendAddonMessage(PRE, "Q", c) end
	if IsInGuild() then SendAddonMessage(PRE, "Q", "GUILD") end
	if Canal() and GetTime() - (ultimo.pregunta or -999) > 60 then ultimo.pregunta = GetTime(); Canal():Enviar(PRE .. ";Q") end
	W.Compartir()
end

local function Leer(msg)
	local t = {}
	for id, paso, n in msg:gmatch("(%w+):(%d+):?(%d*)") do
		local ley = W.PorId(id)
		paso = tonumber(paso)
		if ley and (paso == 0 or ley.pasos[paso]) and #t < 8 then t[#t + 1] = { id, paso, tonumber(n) or 0 } end
	end
	return t
end
local function Mensaje(pre, msg, canal, quien)
	quien = Limpio(quien)
	if not W.DB or type(msg) ~= "string" or not quien or quien == UnitName("player") then return end
	if pre == "WGF" and msg:sub(1, 3) == "E1|" then
		-- Quien aún lleve WG Forja: solo coinciden los pasos de las dos leyendas de Rasganorte
		local t = {}
		for _, l in ipairs(Leer(msg:sub(4))) do if l[1] == "agonia" or l[1] == "valanyr" then t[#t + 1] = l end end
		grupo[quien] = t
	elseif pre ~= PRE then return
	elseif canal == "WARGAMES" then
		if msg == "Q" then if W.DB.comunidad and #Mio() > 0 then pendiente[canal] = pendiente[canal] or GetTime() + math.random(3, 30) end return end
		if msg:sub(1, 3) ~= "P2;" then return end
		local t = Leer(msg:sub(4))
		comunidad[quien] = #t > 0 and t or nil
	elseif msg == "Q" then
		if canal == "GUILD" and not W.DB.hermandad or canal ~= "GUILD" and not W.DB.compartir then return end
		pendiente[canal] = pendiente[canal] or GetTime() + math.random(1, 8)
	elseif msg:sub(1, 3) == "P2;" or msg == "P2" then
		local t = Leer(msg:sub(4))
		if canal == "GUILD" then W.DB.gente[quien] = #t > 0 and { t = time(), l = t } or nil else grupo[quien] = t end
	else return end
	if W.PintarVentana then W.PintarVentana("gente") end
end

--- Pasos de cada uno: { {nombre, ley, paso (nil: terminada), n, cuando (solo hermandad), enGrupo} }: grupo, hermandad y comunidad
function W.Gente()
	local t, vistos = {}, {}
	local function Poner(nombre, lista, cuando, enGrupo)
		for _, l in ipairs(lista) do
			local ley = W.PorId(l[1])
			if ley and not vistos[nombre .. l[1]] then
				vistos[nombre .. l[1]] = true
				t[#t + 1] = { nombre, ley, l[2] > 0 and ley.pasos[l[2]] or nil, l[3], cuando, enGrupo }
			end
		end
	end
	Poner(UnitName("player"), Leer(table.concat(Mio(), ";")), nil, true)
	for n, l in pairs(grupo) do Poner(n, l, nil, true) end
	for n, g in pairs(W.DB.gente) do Poner(n, g.l, g.t) end
	for n, l in pairs(comunidad) do Poner(n, l) end
	table.sort(t, function(a, b)
		if (a[6] or false) ~= (b[6] or false) then return a[6] or false end
		if (a[5] ~= nil) ~= (b[5] ~= nil) then return a[5] ~= nil end
		if (a[3] ~= nil) ~= (b[3] ~= nil) then return a[3] ~= nil end
		if a[1] ~= b[1] then return a[1] < b[1] end
		return a[2].id < b[2].id
	end)
	return t
end
--- Quién de tu grupo (tú incluido) necesita ahora ese objeto: { "Nombre 12/50" }
function W.QuienNecesita(id)
	local t = {}
	if not W.enPaso[id] then return t end
	for _, g in ipairs(W.Gente()) do
		if g[6] and g[3] then for _, it in ipairs(g[3].items or {}) do
			if it[1] == id and g[3].necesita then t[#t + 1] = g[1] .. (g[3].historial and " " .. g[4] .. "/" .. it[2] or "") end
		end end
	end
	return t
end
W.enPaso = {}
for _, ley in ipairs(W.leyendas) do for _, p in ipairs(ley.pasos) do if p.necesita then for _, it in ipairs(p.items or {}) do W.enPaso[it[1]] = true end end end end

-- ---------------------------------------------------------------- escribir en el chat (solo al pulsar)

local function Decir(t)
	local c = CanalGrupo()
	if not c then W.Decir("no estás en grupo ni en banda.") return end
	SendChatMessage("[Leyendas] " .. t, c)
end
function W.AvisarBanda(ley, i)
	i = i or W.Estado(ley).actual
	local p = i and ley.pasos[i]
	if not p then W.Decir("esa leyenda ya está terminada.") return end
	Decir(p.anuncio or ley.corto .. ": voy por «" .. p.titulo:gsub("[«»]", "") .. "».")
end
function W.DecirNecesidades()
	local lineas, linea = {}, nil
	for _, g in ipairs(W.Gente()) do
		if g[6] and g[3] and g[3].necesita then
			local s = g[1] .. ": " .. g[3].necesita
			if linea and #linea + #s < 210 then linea = linea .. " · " .. s else if linea then lineas[#lineas + 1] = linea end; linea = s end
		end
	end
	if not linea then W.Decir("nadie de tu grupo necesita nada para su leyenda ahora mismo.") return end
	lineas[#lineas + 1] = linea
	for _, l in ipairs(lineas) do Decir(l) end
end

-- ---------------------------------------------------------------- botín abierto

local avisado = {}
local function AlAbrirBotin()
	for i = 1, GetNumLootItems() or 0 do
		local link = GetLootSlotLink(i)
		local id = link and tonumber(link:match("item:(%d+)"))
		if id and W.enPaso[id] and (avisado[id] or -99) + 20 < GetTime() then
			local q = W.QuienNecesita(id)
			if #q > 0 then avisado[id] = GetTime(); W.Decir(link .. " lo necesita: " .. C.claro .. table.concat(q, ", ") .. "|r"); W.Sonar("igQuestListOpen") end
		end
	end
end

local f, reloj, dentro = CreateFrame("Frame"), 0, false
for _, e in ipairs({ "CHAT_MSG_ADDON", "RAID_ROSTER_UPDATE", "PARTY_MEMBERS_CHANGED", "LOOT_OPENED", "PLAYER_LOGIN", "CHAT_MSG_CHANNEL" }) do f:RegisterEvent(e) end
f:SetScript("OnEvent", function(_, e, ...)
	if e == "CHAT_MSG_ADDON" then Mensaje(...)
	elseif e == "CHAT_MSG_CHANNEL" then
		local msg, quien, _, _, _, _, _, _, nombre = ...
		if type(msg) == "string" and msg:sub(1, 5) == "WGLY;" and Canal() and Canal():EsSuCanal(nombre) then Mensaje(PRE, msg:sub(6), "WARGAMES", quien) end
	elseif e == "LOOT_OPENED" then if W.DB then AlAbrirBotin() end
	elseif e == "PLAYER_LOGIN" then
		pendiente.GUILD = GetTime() + 25 + math.random(0, 20)
		pendiente.WARGAMES = GetTime() + 40 + math.random(0, 60)
		for n, g in pairs(W.DB and W.DB.gente or {}) do if time() - g.t > 45 * 86400 then W.DB.gente[n] = nil end end
	else
		local c = CanalGrupo()
		if not c then wipe(grupo); dentro = false
		elseif not dentro and W.DB then dentro = true; SendAddonMessage(PRE, "Q", c); pendiente[c] = GetTime() + 3 end
	end
end)
f:SetScript("OnUpdate", function(_, dt)
	reloj = reloj + dt
	if reloj < 1 or not W.DB then return end
	reloj = 0
	for canal, t in pairs(pendiente) do
		if GetTime() >= t and GetTime() - (ultimo[canal] or -999) >= (ESPERA[canal] or 15) then
			pendiente[canal] = nil
			local vale
			if canal == "WARGAMES" then vale = W.DB.comunidad and #Mio() > 0
			elseif canal == "GUILD" then vale = IsInGuild() and W.DB.hermandad else vale = canal == CanalGrupo() and W.DB.compartir end
			if vale then Enviar(canal) end
			break
		end
	end
end)
