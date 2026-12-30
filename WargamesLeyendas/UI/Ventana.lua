-- Wargames Leyendas · Ventana: Guía, Semana, Hermandad, Personajes y Ajustes
local _, W = ...
local P, C, M = W.P, W.C, W.MEDIA
local ANCHO, ALTO, IZQ, DER = 940, 600, 236, 650
local f, pagina, elegida, paso = nil, "guia", nil, nil
local pestanas, filas = {}, {}
local PESTANAS = { { "guia", "Guía" }, { "semana", "Semana" }, { "gente", "Compañeros" }, { "personajes", "Personajes" }, { "ajustes", "Ajustes" } }

local function Clase(c) return "Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes", CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[c] end
local function NombreColor(n, c)
	local k = c and RAID_CLASS_COLORS and RAID_CLASS_COLORS[c]
	return k and ("|cff%02x%02x%02x%s|r"):format(k.r * 255, k.g * 255, k.b * 255, n) or n
end

-- ---------------------------------------------------------------- guía: marcos fijos

local function CrearLista()
	local g = f.guia
	for i, ley in ipairs(W.leyendas) do
		local b = CreateFrame("Button", nil, g)
		b:SetWidth(IZQ); b:SetHeight(58); b:SetPoint("TOPLEFT", 22, -66 - (i - 1) * 64)
		P.Caja(b, 0, 0)
		b.luz = P.Color(b, "HIGHLIGHT", 1, 1, 1, 0.04); b.luz:SetAllPoints()
		b.icono = P.Icono(b, 42); b.icono:SetPoint("LEFT", 8, 0); b.icono:EnableMouse(false)
		b.nombre = P.Texto(b, 14, P.blanco, true); b.nombre:SetPoint("TOPLEFT", 60, -11)
		b.num = P.Texto(b, 11, P.gris); b.num:SetPoint("BOTTOMRIGHT", -10, 17)
		b.barra = P.Barra(b, 3); b.barra:SetPoint("BOTTOMLEFT", 60, 12); b.barra:SetPoint("BOTTOMRIGHT", -10, 12)
		b:SetScript("OnClick", function() elegida, paso = ley.id, nil; f.rollo:Ir(0); W.Sonar("igMainMenuOptionCheckBoxOn"); W.PintarVentana() end)
		filas[i] = b
	end
end

local function CrearModelo(p)
	local ok, m = pcall(CreateFrame, "DressUpModel", nil, p)
	if not ok or not m then return end
	m:SetWidth(210); m:SetHeight(148); m:SetPoint("RIGHT", -4, 0)
	m:EnableMouse(true)
	m.giro = 0.5
	--- Tu personaje con el arma puesta, con el modelo del propio juego
	function m:Vestir(ley)
		self.ley = ley
		self:SetUnit("player")
		self:SetFacing(self.giro)
		for _, id in ipairs(ley.final) do
			if ley.finalModo == "todas" or id == ley.final[1] then
				if GetItemInfo(id) then self:TryOn("item:" .. id .. ":0:0:0:0:0:0:0") else self.falta = 1 end
			end
		end
	end
	m:SetScript("OnShow", function(self) if self.ley then self:Vestir(self.ley) end end)
	m:SetScript("OnUpdate", function(self, dt)
		if self.gira then
			local x = GetCursorPosition()
			self.giro = self.giro + (x - self.gira) * 0.015; self.gira = x
			self:SetFacing(self.giro)
		end
		-- El cliente aún no conocía el objeto: se le pide y se prueba otra vez
		if self.falta then self.falta = self.falta - dt; if self.falta <= 0 then self.falta = nil; self.intentos = (self.intentos or 0) + 1; if self.intentos < 8 then self:Vestir(self.ley) end end end
	end)
	m:SetScript("OnMouseDown", function(self) self.gira = GetCursorPosition() end)
	m:SetScript("OnMouseUp", function(self) self.gira = nil end)
	m:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT"); GameTooltip:SetText("Así te quedaría"); GameTooltip:AddLine("Arrastra para girar", 0.7, 0.7, 0.7); GameTooltip:Show() end)
	m:SetScript("OnLeave", function() GameTooltip:Hide() end)
	return m
end

local function CrearGuia()
	local g = CreateFrame("Frame", nil, f); g:SetAllPoints(); f.guia = g
	CrearLista()
	local x = IZQ + 44
	-- Franja con el arma
	local b = CreateFrame("Frame", nil, g); g.franja = b
	b:SetWidth(DER - 10); b:SetHeight(148); b:SetPoint("TOPLEFT", x, -66)
	local t = b:CreateTexture(nil, "BACKGROUND"); t:SetTexture(M .. "franja"); t:SetAllPoints()
	b.icono = P.Icono(b, 54); b.icono:SetPoint("TOPLEFT", 18, -22); b.icono:SetBackdropBorderColor(1, 0.5, 0.06, 0.9)
	b.icono:SetScript("OnClick", function() local l = W.PorId(elegida); local _, link = GetItemInfo(l.final[1]); if link then HandleModifiedItemClick(link) end end)
	b.sobre = P.Texto(b, 11, P.gris); b.sobre:SetPoint("TOPLEFT", 86, -22)
	b.nombre = P.Texto(b, 24, P.blanco, true); b.nombre:SetPoint("TOPLEFT", 86, -38); b.nombre:SetWidth(360)
	b.resumen = P.Texto(b, 12, P.gris); b.resumen:SetPoint("TOPLEFT", 18, -88); b.resumen:SetWidth(400)
	b.barra = P.Barra(b, 4); b.barra:SetPoint("BOTTOMLEFT", 18, 14); b.barra:SetWidth(360)
	b.pct = P.Texto(b, 12, P.claro); b.pct:SetPoint("LEFT", b.barra, "RIGHT", 10, 0)
	b.modelo = CrearModelo(b)
	-- Pasos: un círculo por paso
	g.puntos = {}
	for i = 1, 16 do
		local q = CreateFrame("Button", nil, g); q:SetWidth(24); q:SetHeight(24); q:SetPoint("TOPLEFT", x + (i - 1) * 31, -226)
		q.disco = q:CreateTexture(nil, "ARTWORK"); q.disco:SetTexture(M .. "disco"); q.disco:SetAllPoints()
		q.aro = q:CreateTexture(nil, "OVERLAY"); q.aro:SetTexture(M .. "luego"); q.aro:SetPoint("CENTER"); q.aro:SetWidth(34); q.aro:SetHeight(34); q.aro:SetVertexColor(unpack(P.oro))
		q.txt = P.Texto(q, 11); q.txt:SetPoint("CENTER")
		q:SetScript("OnClick", function() paso = i; f.rollo:Ir(0); W.PintarVentana() end)
		q:SetScript("OnEnter", function(s)
			local l = W.PorId(elegida); local p = l.pasos[i]
			GameTooltip:SetOwner(s, "ANCHOR_TOP"); GameTooltip:SetText(i .. ". " .. p.titulo); if p.donde then GameTooltip:AddLine(p.donde, 0.7, 0.7, 0.7) end; GameTooltip:Show()
		end)
		q:SetScript("OnLeave", function() GameTooltip:Hide() end)
		g.puntos[i] = q
	end
	-- Tarjeta del paso
	local c = CreateFrame("Frame", nil, g); g.tarjeta = c
	c:SetWidth(DER - 10); c:SetHeight(236); c:SetPoint("TOPLEFT", x, -260); P.Caja(c, 0.03, 0.08)
	c.tit = P.Texto(c, 17, P.blanco, true); c.tit:SetPoint("TOPLEFT", 18, -14); c.tit:SetWidth(DER - 150)
	c.estado = P.Texto(c, 12); c.estado:SetPoint("TOPRIGHT", -18, -17)
	c.donde = P.Texto(c, 12, P.gris); c.donde:SetWidth(DER - 50)
	f.rollo = P.Rollo(c, DER - 60)
	-- Materiales y acciones
	g.mat = {}
	for i = 1, 9 do
		local m = P.Icono(g, 34); m:SetPoint("TOPLEFT", x + (i - 1) * 40, -506)
		m.num = P.Texto(m, 10); m.num:SetPoint("BOTTOMRIGHT", -2, 2)
		m.ok = m:CreateTexture(nil, "OVERLAY"); m.ok:SetTexture(M .. "hecho"); m.ok:SetVertexColor(unpack(P.verde)); m.ok:SetWidth(18); m.ok:SetHeight(18); m.ok:SetPoint("BOTTOMRIGHT", 3, -3)
		g.mat[i] = m
	end
	g.compra = P.Boton(g, "Lista de compra", function() W.DecirCompra(W.PorId(elegida)) end); g.compra:SetPoint("TOPRIGHT", f, "TOPLEFT", x + DER - 10, -510)
	g.seguir = P.Boton(g, "Voy a por esta", function()
		local l = W.PorId(elegida)
		local ya = W.Activa(l) and W.Seguida() == l and W.DB.rastreador
		W.PJ.activas[l.id] = not ya
		if ya then W.PJ.seguir = nil else W.PJ.seguir = l.id; W.DB.rastreador = true end
		W.Sucio(); W.Compartir(); W.Refrescar()
	end, true); g.seguir:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", x, 18)
	g.avisar = P.Boton(g, "Avisar a la banda", function() W.AvisarBanda(W.PorId(elegida), paso) end)
	g.marcar = P.Boton(g, "Marcar como hecho", function() local l = W.PorId(elegida); local i = paso or W.Estado(l).actual; if i then W.MarcarPaso(l, i) end end)
	g.avisar:SetPoint("LEFT", g.seguir, "RIGHT", 8, 0); g.marcar:SetPoint("LEFT", g.avisar, "RIGHT", 8, 0)
end

local function PintarGuia()
	local g, ley = f.guia, W.PorId(elegida)
	for i, b in ipairs(filas) do
		local l = W.leyendas[i]
		local e, si = W.Estado(l), l == ley
		b.icono.tex:SetTexture(W.Icono(l.final[1]))
		b.icono.tex:SetDesaturated(l.noDisponible and true or false)
		P.Letra(b.nombre, 14, true); P.Letra(b.num, 11)
		b.nombre:SetText(l.corto); b.nombre:SetTextColor(unpack(si and P.blanco or P.gris))
		b.num:SetText(l.noDisponible and "no está en 3.3.5" or e.actual and (W.Activa(l) and C.claro or "") .. e.n .. "/" .. e.total or C.verde .. "tuya|r")
		b.barra:Poner(e.n, e.total)
		b:SetBackdropColor(1, 1, 1, si and 0.05 or 0.015)
		b:SetBackdropBorderColor(1, si and 0.5 or 1, si and 0.06 or 1, si and 0.9 or 0.05)
	end
	local e = W.Estado(ley)
	local i = paso or e.actual or #ley.pasos
	local p, b = ley.pasos[i], g.franja
	b.icono.tex:SetTexture(W.Icono(ley.final[1])); b.icono.tip = function(s) W.Tooltip(s, ley.final[1]) end
	P.Letra(b.sobre, 11); P.Letra(b.nombre, 24, true); P.Letra(b.resumen, 12); P.Letra(b.pct, 12)
	b.sobre:SetText(e.actual and "PASO " .. e.actual .. " DE " .. #ley.pasos or "TERMINADA")
	b.nombre:SetText(ley.corto); b.resumen:SetText(ley.resumen)
	b.barra:Poner(e.n, e.total); b.pct:SetText(math.floor(e.n * 100 / math.max(1, e.total) + 0.5) .. " %")
	if b.modelo and b.modelo.ley ~= ley then b.modelo.intentos = 0; b.modelo:Vestir(ley) end
	for k, q in ipairs(g.puntos) do
		if ley.pasos[k] then
			q:Show(); P.Letra(q.txt, 11); q.txt:SetText(k)
			local hecho, ahora = e.hecho[k], k == e.actual
			if hecho then q.disco:SetVertexColor(0.16, 0.36, 0.22, 1); q.txt:SetTextColor(unpack(P.verde))
			elseif ahora then q.disco:SetVertexColor(unpack(P.oro)); q.txt:SetTextColor(0.08, 0.05, 0.02)
			else q.disco:SetVertexColor(1, 1, 1, 0.08); q.txt:SetTextColor(unpack(P.gris)) end
			if k == i then q.aro:Show() else q.aro:Hide() end
		else q:Hide() end
	end
	-- Tarjeta
	local c = g.tarjeta
	P.Letra(c.tit, 17, true); P.Letra(c.estado, 12); P.Letra(c.donde, 12)
	c.tit:SetText(p.titulo)
	c.estado:SetText(e.hecho[i] and C.verde .. "Hecho|r" or i == e.actual and C.oro .. "Ahora|r" or p.opcional and C.gris .. "Opcional|r" or C.gris .. "Después|r")
	c.donde:SetText((p.donde or "") .. (p.en and C.gris .. "  ·  " .. p.en .. "|r" or ""))
	local y = 18 + c.tit:GetStringHeight()
	c.donde:ClearAllPoints(); c.donde:SetPoint("TOPLEFT", 18, -y)
	y = y + c.donde:GetStringHeight() + 10
	f.rollo:ClearAllPoints(); f.rollo:SetPoint("TOPLEFT", 18, -y); f.rollo:SetWidth(DER - 60); f.rollo:SetHeight(236 - y - 10)
	local L = f.rollo.lienzo
	L:Empezar()
	if not e.hecho[i] or p.objetivos then for _, x in ipairs(W.Barras(ley, i)) do L:Barra(x) end end
	if not e.hecho[i] and i == e.actual then for _, r in ipairs(W.Previo(p)) do L:Marca(r[2], r[1] and "hecho" or "mal") end; if p.combate then L:Hueco(6) end end
	local n = W.Subs(ley, i, e.hecho[i])
	for k, s in ipairs(p.sub or {}) do
		L:Marca(W.Texto(s) .. (W.EsAuto(p, k) and k > n and C.gris .. "  · se marca solo|r" or ""), k <= n and "hecho" or k == n + 1 and i == e.actual and "ahora" or "luego", not e.hecho[i] and function() W.TocarSub(ley, i, k) end or nil)
	end
	if p.semanal then
		local libre, txt = W.Cierre(p.semanal)
		L:Hueco(4)
		L:Texto(W.NombreBanda(p.semanal) .. ": " .. (libre and C.verde or C.claro) .. txt .. "|r", 12)
	end
	local enc = p.jefe and W.encuentros[p.jefe]
	if enc then
		L:Rotulo("EL JEFE")
		L:Texto(W.Texto(enc.clave), 12, P.gris)
		local t = {}
		for _, h in ipairs(enc.poderes) do
			local nombre, _, tex = GetSpellInfo(h[1])
			t[#t + 1] = { tex or "Interface\\Icons\\INV_Misc_QuestionMark", function(s) GameTooltip:SetOwner(s, "ANCHOR_RIGHT"); GameTooltip:SetText(nombre or h[2]); GameTooltip:AddLine((W.Texto(h[3])), 1, 1, 1, true); GameTooltip:Show() end }
		end
		L:Iconos(t)
	end
	if p.texto then L:Rotulo("MÁS DETALLES"); L:Texto(W.Texto(p.texto), 12, P.gris) end
	L:Terminar(); f.rollo:Ajustar()
	-- Materiales
	for k, m in ipairs(g.mat) do
		local r = ley.receta[k]
		if r then
			local tengo = W.Contar(r[1])
			local listo = not e.actual or tengo >= r[2] or r.cap and e.hecho[r.cap]
			m:Show(); m.tex:SetTexture(W.Icono(r[1])); m.tex:SetDesaturated(not listo and tengo == 0)
			P.Letra(m.num, 10); m.num:SetText(not listo and r[2] > 1 and tengo .. "/" .. r[2] or "")
			if listo then m.ok:Show(); m:SetBackdropBorderColor(0.37, 0.83, 0.48, 0.7) else m.ok:Hide(); m:SetBackdropBorderColor(1, 1, 1, 0.18) end
			m.tip = function(s) W.Tooltip(s, r[1], listo and "Listo" or "Tienes " .. tengo .. " de " .. r[2]) end
		else m:Hide() end
	end
	g.seguir:Poner(W.Activa(ley) and W.Seguida() == ley and W.DB.rastreador and "Dejar de seguirla" or "Voy a por esta")
	g.marcar:Poner(W.PJ.manual[W.Clave(ley, i)] and "Quitar la marca" or "Marcar como hecho")
	if e.hecho[i] and not W.PJ.manual[W.Clave(ley, i)] then g.marcar:Hide() else g.marcar:Show() end
end

-- ---------------------------------------------------------------- las demás páginas

local PAG = {}
function PAG.semana(L)
	L:Rotulo("TUS BANDAS")
	local plan = W.PlanSemanal()
	if #plan == 0 then L:Texto("Ninguna leyenda de las que sigues necesita una banda ahora. En la Guía, pulsa «Voy a por esta».", 13, P.gris) end
	for _, x in ipairs(plan) do
		local libre, txt = W.Cierre(x[1])
		local t = {}
		for _, p in ipairs(x[2]) do t[#t + 1] = p[1].corto .. ": " .. p[2].titulo end
		L:Ficha({ icono = W.Icono(x[2][1][1].final[1]), titulo = W.NombreBanda(x[1]), texto = table.concat(t, "\n"), derecha = (libre and C.verde or C.claro) .. txt .. "|r" })
	end
	L:Rotulo("TU RITMO")
	local alguno
	for _, ley in ipairs(W.leyendas) do for id, d in pairs(W.conHistorial) do
		local semana, media, faltan, n = W.Ritmo(id, d.total)
		if d.ley == ley and (n > 0 or W.Activa(ley)) then
			alguno = true
			L:Barra({ W.Nombre(id, d.nombre), n, d.total, id })
			L:Texto("Últimos 7 días: " .. C.claro .. "+" .. semana .. "|r" .. (media and ("   ·   %.1f por semana"):format(media) or "   ·   la media sale tras una semana") ..
				(faltan and "   ·   unas " .. C.claro .. faltan .. " semanas|r para terminar" or ""), 12, P.gris, 36)
			L:Hueco(6)
		end
	end end
	local n, hora, falta = W.Almas()
	if n then alguno = true; L:Texto(("Un festín de almas: %s+%d|r en esta sesión, %d por hora, quedan %s"):format(C.claro, n, hora, W.Tiempo(falta)), 13) end
	if not alguno then L:Texto("Aquí verás cuántos fragmentos sacas por semana y cuánto te falta.", 13, P.gris) end
end
function PAG.gente(L)
	L:Botones({ { "Preguntar ahora", function() W.Preguntar(); W.Decir("preguntando a tu grupo, a tu hermandad y a la comunidad...") end }, { "Decir en banda qué necesitan", function() W.DecirNecesidades() end } })
	local t, zona = W.Gente(), nil
	for _, g in ipairs(t) do
		local z = g[6] and "TU GRUPO" or g[5] and "TU HERMANDAD" or "COMUNIDAD WARGAMES"
		if z ~= zona then zona = z; L:Rotulo(z) end
		local ley, p = g[2], g[3]
		local txt = p and p.titulo .. (p.historial and "  " .. C.claro .. g[4] .. "/" .. p.items[1][2] .. "|r" or "") or C.verde .. "Terminada|r"
		if p and p.necesita then txt = txt .. "\nNecesita: " .. C.claro .. p.necesita .. "|r" end
		local dias = g[5] and math.floor((time() - g[5]) / 86400)
		L:Ficha({ icono = W.Icono(ley.final[1]), tip = function(s) W.Tooltip(s, ley.final[1]) end, titulo = g[1] .. C.gris .. "  ·  " .. ley.corto .. "|r", texto = txt, derecha = dias and (dias == 0 and "hoy" or "hace " .. dias .. " d") or nil })
	end
	if #t < 2 then L:Texto("Aquí salen los compañeros de tu grupo, de tu hermandad y de la comunidad que llevan este addon y van a por una leyenda.", 13, P.gris) end
end
function PAG.personajes(L)
	W.GuardarPersonaje()
	local t = {}
	for k, p in pairs(W.DB.personajes) do t[#t + 1] = { k, p } end
	table.sort(t, function(a, b) return a[1] < b[1] end)
	for _, x in ipairs(t) do
		local p, s = x[2], {}
		for _, l in ipairs(p.leyendas or {}) do
			local ley = W.PorId(l.id)
			if ley then s[#s + 1] = C.claro .. ley.corto .. "|r  " .. (l.cap and "paso " .. l.cap .. " (" .. l.n .. "/" .. l.total .. ")" or C.verde .. "terminada|r") .. (l.mat and l.cap and "  ·  " .. l.mat[1] .. " " .. l.mat[2] .. "/" .. l.mat[3] or "") end
		end
		local tex, rec = Clase(p.clase)
		L:Ficha({ icono = tex, recorte = rec, titulo = NombreColor(p.nombre or "?", p.clase), texto = #s > 0 and table.concat(s, "\n") or "Ninguna leyenda en curso", derecha = x[1]:match("^(.-)%-"),
			borrar = p.nombre ~= UnitName("player") and function() W.DB.personajes[x[1]] = nil; W.PintarVentana() end or nil })
	end
end
local OPCIONES = {
	{ "PANTALLA" }, { "rastreador", "Rastreador con el paso que toca" }, { "minimapa", "Botón en el minimapa" }, { "ayudaObjetos", "Cuenta de materiales al pasar por un objeto" },
	{ "COMBATE" }, { "alertas", "Avisos grandes en pantalla" }, { "sonido", "Sonidos" },
	{ "COMPAÑEROS" }, { "compartir", "Compartir mi progreso con mi grupo" }, { "hermandad", "Compartir mi progreso con mi hermandad" }, { "comunidad", "Compartir mi progreso con la Comunidad Wargames" },
}
function PAG.ajustes(L)
	for _, o in ipairs(OPCIONES) do
		if not o[2] then L:Rotulo(o[1])
		else L:Marca(o[2], W.DB[o[1]] and "hecho" or "luego", function() W.DB[o[1]] = not W.DB[o[1]]; if W.PonerMinimapa then W.PonerMinimapa() end; W.Refrescar() end) end
	end
	if not f.letra then
		f.letra = CreateFrame("Frame", nil, L.f); f.letra:SetWidth(260); f.letra:SetHeight(150)
		W.Letra:Controls(f.letra, 0, 0, { acento = P.oro, texto = P.blanco, tenue = P.gris, fondo = { 0.1, 0.1, 0.11 } }, true, 240)
	end
	f.letra:Show(); f.letra:ClearAllPoints(); f.letra:SetPoint("TOPLEFT", 500, 0)
	L:Hueco(16)
	L:Botones({ { "Centrar las ventanas", function() W.DB.pos, W.DB.posRastreador = nil, nil; W.Centrar() end } })
end

-- ---------------------------------------------------------------- ventana

local function Crear()
	f = CreateFrame("Frame", "WargamesLeyendasVentana", UIParent)
	f:SetWidth(ANCHO); f:SetHeight(ALTO); f:SetFrameStrata("HIGH"); f:SetToplevel(true)
	local t = f:CreateTexture(nil, "BACKGROUND"); t:SetTexture(M .. "fondo"); t:SetAllPoints()
	f:SetBackdrop({ edgeFile = P.PLANO, edgeSize = 1 }); f:SetBackdropBorderColor(1, 1, 1, 0.12)
	P.Mover(f, "pos")
	tinsert(UISpecialFrames, "WargamesLeyendasVentana")
	f.titulo = P.Texto(f, 17, P.blanco, true); f.titulo:SetPoint("TOPLEFT", 24, -18); f.titulo:SetText("Leyendas")
	local x = IZQ + 44
	for _, q in ipairs(PESTANAS) do
		local b = CreateFrame("Button", nil, f); b:SetHeight(30)
		b.txt = P.Texto(b, 13, P.gris); b.txt:SetPoint("CENTER"); b.txt:SetText(q[2])
		b:SetWidth(b.txt:GetStringWidth() + 26); b:SetPoint("TOPLEFT", x, -13)
		b.raya = P.Color(b, "ARTWORK", unpack(P.oro)); b.raya:SetHeight(2); b.raya:SetPoint("BOTTOMLEFT", 4, 0); b.raya:SetPoint("BOTTOMRIGHT", -4, 0)
		x = x + b:GetWidth() + 6
		b:SetScript("OnClick", function() W.Abrir(q[1]) end)
		b:SetScript("OnEnter", function(s) s.txt:SetTextColor(unpack(P.blanco)) end)
		b:SetScript("OnLeave", function(s) s.txt:SetTextColor(unpack(pagina == q[1] and P.blanco or P.gris)) end)
		pestanas[q[1]] = b
	end
	P.Cruz(f, function() f:Hide() end, 22):SetPoint("TOPRIGHT", -14, -14)
	local r = P.Color(f, "ARTWORK", 1, 1, 1, 0.08); r:SetHeight(1); r:SetPoint("TOPLEFT", 1, -50); r:SetPoint("TOPRIGHT", -1, -50)
	-- Firma con el emblema de la comunidad
	local e = f:CreateTexture(nil, "ARTWORK"); e:SetTexture(M .. "emblema_firma"); e:SetWidth(26); e:SetHeight(26); e:SetPoint("BOTTOMLEFT", 22, 14)
	local s = P.Texto(f, 10, P.tenue); s:SetPoint("LEFT", e, "RIGHT", 8, 0); s:SetText("Creado por Don Arequipa\nLíder de la Comunidad Wargames")
	CrearGuia()
	f.pagina = P.Rollo(f, 850); f.pagina:SetPoint("TOPLEFT", 40, -66); f.pagina:SetWidth(850); f.pagina:SetHeight(ALTO - 66 - 54)
	f:Hide()
	W.Centrar()
	W.Letra:Add(f, { escala = true })
	f:SetScript("OnShow", function() W.PedirCompletadas(); W.PintarVentana() end)
end

function W.PintarVentana(solo)
	if not f or not f:IsShown() or solo and solo ~= pagina then return end
	for k, b in pairs(pestanas) do
		P.Letra(b.txt, 13)
		b.txt:SetTextColor(unpack(k == pagina and P.blanco or P.gris))
		if k == pagina then b.raya:Show() else b.raya:Hide() end
	end
	if f.letra then f.letra:Hide() end
	if pagina == "guia" then f.pagina:Hide(); f.guia:Show(); PintarGuia() return end
	f.guia:Hide(); f.pagina:Show()
	local L = f.pagina.lienzo
	L:Empezar(); PAG[pagina](L); L:Terminar()
	f.pagina:Ajustar()
end
function W.Centrar()
	if f then
		f:ClearAllPoints()
		local q = W.DB.pos
		if q then f:SetPoint(q[1], UIParent, q[2], q[3], q[4]) else f:SetPoint("CENTER") end
	end
	if _G.WargamesLeyendasRastreador then W.SitioRastreador() end
end
function W.Abrir(p, id)
	if not f then Crear() end
	if p and p ~= pagina then pagina = p; f.pagina:Ir(0) end
	elegida = id or elegida or W.Seguida().id
	if id then paso = nil end
	if pagina == "semana" and RequestRaidInfo then RequestRaidInfo() end
	if f:IsShown() then W.PintarVentana() else f:Show() end
end
function W.Alternar() if f and f:IsShown() then f:Hide() else W.Abrir() end end

-- ---------------------------------------------------------------- arma conseguida

local fiesta
function W.Celebrar(ley)
	if not fiesta then
		fiesta = CreateFrame("Frame", nil, UIParent); fiesta:SetWidth(640); fiesta:SetHeight(148); fiesta:SetPoint("TOP", 0, -140); fiesta:SetFrameStrata("HIGH")
		local t = fiesta:CreateTexture(nil, "BACKGROUND"); t:SetTexture(M .. "franja"); t:SetAllPoints()
		fiesta.icono = P.Icono(fiesta, 72); fiesta.icono:SetPoint("LEFT", 32, 0); fiesta.icono:SetBackdropBorderColor(1, 0.5, 0.06, 1)
		local a = P.Texto(fiesta, 13, P.oro); a:SetPoint("TOPLEFT", 126, -44); a:SetText("LEGENDARIA CONSEGUIDA")
		fiesta.nombre = P.Texto(fiesta, 28, P.blanco, true); fiesta.nombre:SetPoint("TOPLEFT", 126, -62)
		fiesta:EnableMouse(true); fiesta:SetScript("OnMouseUp", fiesta.Hide)
		fiesta:SetScript("OnUpdate", function(s, dt)
			s.t = s.t + dt
			s:SetAlpha(s.t < 0.6 and s.t / 0.6 or s.t > 9 and math.max(0, 10 - s.t) or 1)
			if s.t > 10 then s:Hide() end
		end)
	end
	fiesta.t = 0
	fiesta.icono.tex:SetTexture(W.Icono(ley.final[1])); fiesta.nombre:SetText(ley.corto)
	fiesta:Show(); W.Sonar("LEVELUPSOUND")
end

-- ---------------------------------------------------------------- minimapa

local boton
function W.PonerMinimapa()
	if not W.DB.minimapa then if boton then boton:Hide() end return end
	if not boton then
		local b = CreateFrame("Button", "WargamesLeyendasMinimapa", Minimap); boton = b
		b:SetWidth(31); b:SetHeight(31); b:SetFrameStrata("MEDIUM"); b:SetFrameLevel(8)
		b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
		local ic = b:CreateTexture(nil, "BACKGROUND"); ic:SetWidth(20); ic:SetHeight(20); ic:SetPoint("TOPLEFT", 7, -5); ic:SetTexture(W.Icono(49623)); ic:SetTexCoord(0.07, 0.93, 0.07, 0.93)
		local borde = b:CreateTexture(nil, "OVERLAY"); borde:SetWidth(53); borde:SetHeight(53); borde:SetPoint("TOPLEFT"); borde:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
		b:RegisterForClicks("LeftButtonUp", "RightButtonUp"); b:RegisterForDrag("LeftButton")
		b:SetScript("OnClick", function(_, q) if q == "RightButton" then W.DB.rastreador = not W.DB.rastreador; W.Refrescar() else W.Alternar() end end)
		local function Sitio() local a = math.rad(W.DB.angulo); b:ClearAllPoints(); b:SetPoint("CENTER", Minimap, "CENTER", 80 * math.cos(a), 80 * math.sin(a)) end
		b:SetScript("OnDragStart", function(s) s:SetScript("OnUpdate", function()
			local mx, my = Minimap:GetCenter(); local px, py = GetCursorPosition(); local e = Minimap:GetEffectiveScale()
			W.DB.angulo = math.deg(math.atan2(py / e - my, px / e - mx)); Sitio()
		end) end)
		b:SetScript("OnDragStop", function(s) s:SetScript("OnUpdate", nil) end)
		b:SetScript("OnEnter", function(s)
			GameTooltip:SetOwner(s, "ANCHOR_LEFT"); GameTooltip:SetText("Wargames " .. C.oro .. "Leyendas|r")
			for _, x in ipairs(W.EnCurso()) do local e = W.Estado(x[1]); GameTooltip:AddDoubleLine(x[1].corto, e.n .. "/" .. e.total, 1, 1, 1, 1, 0.74, 0.42) end
			GameTooltip:AddLine("Clic: abrir · Clic derecho: rastreador", 0.6, 0.6, 0.64); GameTooltip:Show()
		end)
		b:SetScript("OnLeave", function() GameTooltip:Hide() end)
		Sitio()
	end
	boton:Show()
end
function W.IniciarUI() W.PonerMinimapa() end
