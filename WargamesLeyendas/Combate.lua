-- Wargames Leyendas · Ayuda en combate: infusiones de Agonía de Sombras y Yogg-Saron para Val'anyr
local _, W = ...
local C, H = W.C, W.hechizos
local ayuda, vistoEnemigo, miGUID = {}, {}, nil
W.ayuda = ayuda

local nombresDe = {}
local function Nombres(ids)
	local t = nombresDe[ids]
	if not t then
		t = {}
		for _, id in ipairs(ids) do local n = GetSpellInfo(id); if n then t[n] = true end end
		nombresDe[ids] = t
	end
	return t
end
--- Cargas de un efecto sobre ti o sobre tu vehículo (0 si no está)
local function Mio(ids)
	for n in pairs(Nombres(ids)) do
		for _, u in ipairs({ "player", "vehicle" }) do
			if UnitExists(u) then for _, f in ipairs({ "HELPFUL", "HARMFUL" }) do
				local x, _, _, c = UnitAura(u, n, nil, f)
				if x then return (c or 0) > 0 and c or 1 end
			end end
		end
	end
	return 0
end
local function Energia() return UnitInVehicle and UnitInVehicle("player") and UnitPower("vehicle") or 0 end
local function Npc(guid) return type(guid) == "string" and guid:sub(3, 4) == "F1" and tonumber(guid:sub(9, 12), 16) or nil end

local function Vaciar()
	wipe(ayuda); wipe(vistoEnemigo)
	ayuda.rojos, ayuda.nRojos, ayuda.charcos, ayuda.mordiscos, ayuda.alientos, ayuda.energia = {}, 0, 0, 0, 0, 0
end
Vaciar()

local function Cumple(r)
	if r.mision and not W.EnRegistro(r.mision) then return false end
	if r.equipado and not IsEquippedItem(r.equipado) then return false end
	if r.item and W.Contar(r.item[1]) < r.item[2] then return false end
	if r.aura and Mio(r.aura) < (r.cargas or 1) then return false end
	if r.energia and Energia() < r.energia then return false end
	if r.mordiscos and ayuda.mordiscos < r.mordiscos then return false end
	if r.auraEnemigo then
		for n in pairs(Nombres(r.auraEnemigo)) do if vistoEnemigo[n] then return true end end
		return false
	end
	return true
end

--- Marca solo los subpasos que el juego deja ver
function W.Detectar()
	local cambio
	for _, x in ipairs(W.EnCurso()) do
		local ley, p, i = x[1], x[2], x[3]
		if p.auto then
			local n, k = W.Subs(ley, i), W.Clave(ley, i)
			local nuevo = n
			for _, r in ipairs(p.auto) do if r.sub > nuevo and Cumple(r) then nuevo = r.sub end end
			if nuevo > n then W.PJ.sub[k] = nuevo; cambio = true end
		end
	end
	return cambio
end

local function Vigilar()
	local cambio = W.Detectar()
	for _, x in ipairs(W.EnCurso()) do
		local p = x[2]
		for _, a in ipairs(p.avisos or {}) do
			if a.aura and Mio(a.aura) > 0 or a.energia and Energia() >= a.energia and not ayuda.sombras then W.Avisar(a.texto) end
		end
		if p.combate == "putricidio" then
			local e = Energia()
			if e ~= ayuda.energia then ayuda.energia = e; cambio = true end
			if not ayuda.sombras and Mio(H.infusionSombras) > 0 then ayuda.sombras = true; cambio = true; W.Avisar("Infusión profana hecha: sigue vivo hasta que muera Putricidio.", C.verde) end
		elseif p.combate == "reina" then
			local h = Mio(H.herida) > 0
			if h ~= (ayuda.herida or false) then ayuda.herida = h; cambio = true end
		elseif p.combate == "sindragosa" then
			local n = Mio(H.infusionEscarcha)
			if n > ayuda.alientos then ayuda.alientos = n; cambio = true end
			if not ayuda.hoja and Mio(H.hojaImbuida) > 0 then
				ayuda.hoja, ayuda.alientos, cambio = GetTime(), 4, true
				W.Avisar("¡4.º aliento! Tenéis 6 minutos para matar a Sindragosa. Sigue vivo.", C.verde)
			end
		end
	end
	if cambio or ayuda.hoja then W.Refrescar() end
end

local function Registro(_, ev, sG, _, _, dG, _, _, _, hechizo)
	for _, x in ipairs(W.EnCurso()) do
		local p = x[2]
		if p.combate == "putricidio" then
			for _, g in ipairs({ sG, dG }) do
				if Npc(g) == W.NPC_NUBE_GAS and not ayuda.rojos[g] then
					ayuda.rojos[g] = true; ayuda.nRojos = ayuda.nRojos + 1
					if ayuda.nRojos == 2 then W.Avisar("¡2.º moco rojo! Frénalo con Moco regurgitado (botón 2)") end
				end
			end
		end
		if type(hechizo) == "string" then
			local mio = sG == miGUID or UnitExists("vehicle") and sG == UnitGUID("vehicle")
			if ev == "SPELL_CAST_SUCCESS" and mio then
				if p.combate == "putricidio" and Nombres(H.comerMoco)[hechizo] then ayuda.charcos = ayuda.charcos + 1; W.Refrescar()
				elseif p.combate == "reina" and Nombres(H.mordisco)[hechizo] then
					ayuda.mordiscos = ayuda.mordiscos + 1
					if ayuda.mordiscos == 3 then W.Avisar("3 mordiscos: Infusión de sangre hecha. Sigue vivo.", C.verde) end
					W.Detectar(); W.Refrescar()
				end
			elseif ev == "SPELL_CAST_START" then
				for _, a in ipairs(p.avisos or {}) do
					if a.lanza and Nombres(a.lanza)[hechizo] and (not a.mision or W.EnRegistro(a.mision)) then W.Avisar(a.texto) end
				end
			elseif ev == "SPELL_AURA_APPLIED" and p.combate == "yogg" and Nombres(H.fauces)[hechizo] and not ayuda.fauces then
				ayuda.fauces = true; vistoEnemigo[hechizo] = true
				W.Avisar("¡Los fragmentos entraron en su boca! Matad a Yogg-Saron.", C.verde)
				W.Detectar(); W.Refrescar()
			end
		end
	end
end

--- Lo que conviene tener listo antes de tirar al jefe: { {bien, texto} }
function W.Previo(p)
	local t = {}
	if not p.combate then return t end
	if p.mision and p.modo ~= "aceptar" then t[#t + 1] = { W.EnRegistro(p.mision) and true or false, "Misión en tu registro" } end
	if p.equipar then t[#t + 1] = { IsEquippedItem(p.equipar) and true or false, W.Nombre(p.equipar, "Filo de las Sombras") .. " equipado" } end
	if p.semanal and p.semanal.tam then local d, tam = W.Dentro(p); t[#t + 1] = { d and tam and true or false, "Banda de " .. p.semanal.tam } end
	if p.resistencia then
		local _, r = UnitResistance("player", p.resistencia)
		t[#t + 1] = { (r or 0) >= 280, "Resistencia a la Escarcha: " .. (r or 0) .. " de 300" }
	end
	return t
end

--- Marcadores del combate para el rastreador: { {texto, actual, total} } o { texto }
function W.Marcadores(p)
	local t = {}
	if p.combate == "putricidio" then
		t[1] = { "Energía", math.min(ayuda.energia, 100), 100 }
		t[2] = "Charcos: " .. C.claro .. ayuda.charcos .. "|r    Mocos rojos: " .. C.claro .. ayuda.nRojos .. "|r"
	elseif p.combate == "reina" then
		t[1] = { "Mordiscos", math.min(ayuda.mordiscos, 3), 3 }
		if ayuda.herida then t[2] = C.rojo .. "Herida sangrante: usa defensivos.|r" end
	elseif p.combate == "sindragosa" then
		t[1] = { "Alientos", math.min(ayuda.alientos, 4), 4 }
		if ayuda.hoja then t[2] = C.claro .. "Quedan " .. W.Tiempo(360 - (GetTime() - ayuda.hoja)) .. " para matarla|r" end
	elseif p.combate == "yogg" then t[1] = ayuda.fauces and C.verde .. "Fragmentos dentro: matadlo|r" or "Espera el aviso del Rugido ensordecedor" end
	return t
end

local f, reloj = CreateFrame("Frame"), 0
for _, e in ipairs({ "COMBAT_LOG_EVENT_UNFILTERED", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "PLAYER_DEAD" }) do f:RegisterEvent(e) end
f:SetScript("OnEvent", function(_, e, ...)
	if not W.DB then return end
	if e == "COMBAT_LOG_EVENT_UNFILTERED" then
		if UnitAffectingCombat("player") then Registro(...) end
	elseif e == "PLAYER_REGEN_DISABLED" then
		miGUID = UnitGUID("player")
		for _, x in ipairs(W.EnCurso()) do
			local p = x[2]
			local nombre, tipo = GetInstanceInfo()
			if p.equipar and tipo == "raid" and W.BandaDe(nombre) == "icc" and not IsEquippedItem(p.equipar) then
				W.Avisar("Te falta equipar " .. W.Nombre(p.equipar, "Filo de las Sombras"), C.rojo)
			end
		end
	elseif e == "PLAYER_DEAD" then
		for _, x in ipairs(W.EnCurso()) do
			local ley, p, i = x[1], x[2], x[3]
			if p.reiniciarAlMorir and (W.Subs(ley, i)) > 0 then
				-- Se conserva lo de antes del combate (misión y arma) y se borra lo que se hace peleando
				local base = 0
				for _, r in ipairs(p.auto) do if not (r.aura or r.auraEnemigo or r.energia or r.mordiscos) then base = math.max(base, r.sub) end end
				if W.Subs(ley, i) > base then W.PJ.sub[W.Clave(ley, i)] = base > 0 and base or nil; W.Decir(C.rojo .. "Has muerto:|r esta infusión no cuenta, hay que repetirla.") end
			end
		end
		Vaciar(); W.Refrescar()
	else Vaciar(); W.Programar() end
end)
f:SetScript("OnUpdate", function(_, dt)
	reloj = reloj + dt
	if reloj < 0.25 then return end
	reloj = 0
	if W.DB and UnitAffectingCombat("player") and #W.EnCurso() > 0 then Vigilar() end
end)
