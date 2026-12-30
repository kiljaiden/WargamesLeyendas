-- Wargames Leyendas · Rastreador: lo que toca ahora, siempre a la vista y sin estorbar
local _, W = ...
local P, C = W.P, W.C
local ANCHO = 270
local f, lienzo

local function Sitio()
	f:ClearAllPoints()
	local q = W.DB.posRastreador
	if q then f:SetPoint(q[1], UIParent, q[2], q[3], q[4]) else f:SetPoint("RIGHT", UIParent, "RIGHT", -60, 120) end
end
W.SitioRastreador = Sitio

local function Crear()
	f = CreateFrame("Frame", "WargamesLeyendasRastreador", UIParent)
	f:SetWidth(ANCHO + 24); f:SetHeight(80); f:SetFrameStrata("LOW")
	f:SetBackdrop({ bgFile = P.PLANO }); f:SetBackdropColor(0.05, 0.05, 0.06, 0.72)
	local raya = P.Color(f, "ARTWORK", unpack(P.oro)); raya:SetWidth(2); raya:SetPoint("TOPLEFT"); raya:SetPoint("BOTTOMLEFT")
	P.Mover(f, "posRastreador")
	f:SetScript("OnMouseUp", function(_, b) if b == "RightButton" then W.Abrir("guia", W.Seguida().id) end end)
	f.icono = P.Icono(f, 28); f.icono:SetPoint("TOPLEFT", 12, -10)
	f.icono:SetScript("OnClick", function() W.Abrir("guia", W.Seguida().id) end)
	f.nombre = P.Texto(f, 14, P.blanco, true); f.nombre:SetPoint("TOPLEFT", 48, -10)
	f.barra = P.Barra(f, 3); f.barra:SetPoint("TOPLEFT", 48, -33); f.barra:SetWidth(ANCHO - 36)
	f.cruz = P.Cruz(f, function() W.DB.rastreador = false; W.Refrescar(); W.Decir("rastreador oculto. Vuelve con /wgl seguir.") end, 16); f.cruz:SetPoint("TOPRIGHT", -6, -8)
	f.pliega = CreateFrame("Button", nil, f); f.pliega:SetWidth(18); f.pliega:SetHeight(16); f.pliega:SetPoint("RIGHT", f.cruz, "LEFT", -2, 0)
	f.pliega.txt = P.Texto(f.pliega, 15, P.gris); f.pliega.txt:SetPoint("CENTER")
	f.pliega:SetScript("OnClick", function() W.DB.plegado = not W.DB.plegado; W.Refrescar() end)
	f.cuerpo = CreateFrame("Frame", nil, f); f.cuerpo:SetPoint("TOPLEFT", 12, -48); f.cuerpo:SetWidth(ANCHO)
	lienzo = P.Lienzo(f.cuerpo, ANCHO)
	Sitio()
	W.Letra:Add(f, { escala = true })
	-- JaidenUI+ coloca las ventanas flotantes de todos los addons
	local E = _G.WargamesEstilo or {}; _G.WargamesEstilo = E; E.sitios = E.sitios or {}
	E.sitios.WargamesLeyendas = function()
		return { { id = "rastreador", nombre = "Rastreador de leyendas", ctx = "mundo", w = ANCHO + 24, h = 200, marco = function() return f end, esc = function() return f:GetScale() end,
			leer = function() return W.DB.posRastreador end, poner = function(p) W.DB.posRastreador = p; Sitio() end } }
	end
end

function W.PintarRastreador()
	if not W.DB.rastreador then if f then f:Hide() end return end
	local ley = W.Seguida()
	if not W.Activa(ley) and W.PJ.seguir ~= ley.id then if f then f:Hide() end return end      -- quien no lleva ninguna no lo ve
	if not f then Crear() end
	f:Show()
	local e = W.Estado(ley)
	f.icono.tex:SetTexture(W.Icono(ley.final[1])); f.icono.tip = function(s) W.Tooltip(s, ley.final[1], "Clic: abrir la guía") end
	P.Letra(f.nombre, 14, true); f.nombre:SetText(ley.corto)
	f.barra:Poner(e.n, e.total)
	f.pliega.txt:SetText(W.DB.plegado and "+" or "–")
	if W.DB.plegado then f.cuerpo:Hide(); f:SetHeight(46) return end
	f.cuerpo:Show()
	local L, i = lienzo, e.actual
	L:Empezar()
	if not i then L:Texto("¡Terminada! Es tuya.", 13, P.verde)
	else
		local p = ley.pasos[i]
		L:Texto(C.gris .. i .. ".|r " .. p.titulo, 13, P.claro)
		L:Hueco(2)
		local dentro = W.Dentro(p)
		local pelea = UnitAffectingCombat("player")
		if p.combate and dentro and pelea then
			for _, m in ipairs(W.Marcadores(p)) do if type(m) == "table" then L:Barra(m) else L:Texto(m, 12) end end
		else
			for _, b in ipairs(W.Barras(ley, i)) do L:Barra(b) end
			if dentro then for _, r in ipairs(W.Previo(p)) do L:Marca(r[2], r[1] and "hecho" or "mal", nil, 12) end end
		end
		if p.mision == 24547 then
			local n, hora, falta = W.Almas()
			if n then L:Texto(("+%d almas · %d por hora · quedan %s"):format(n, hora, W.Tiempo(falta)), 11, P.gris) end
		end
		local n, total = W.Subs(ley, i)
		for k = n + 1, math.min(total, n + (pelea and 2 or 3)) do
			L:Marca(W.Texto(p.sub[k]), k == n + 1 and "ahora" or "luego", function() W.TocarSub(ley, i, k) end, 12)
		end
		if n >= total and total > 0 and not p.mision and not p.items then L:Marca("Todo listo: marcar el paso como hecho", "ahora", function() W.MarcarPaso(ley, i) end, 12) end
	end
	f:SetHeight(L:Terminar() + 58)
end
