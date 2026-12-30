-- Wargames Leyendas · Piezas de la interfaz: fondo de grafito, un solo color de acento y mucho aire
local _, W = ...
local P = {}
W.P = P
local M, PLANO = W.MEDIA, "Interface\\Buttons\\WHITE8X8"
P.PLANO = PLANO
P.oro, P.claro, P.blanco, P.gris, P.tenue, P.verde, P.rojo = { 1, 0.5, 0.06 }, { 1, 0.74, 0.42 }, { 0.95, 0.95, 0.96 }, { 0.6, 0.6, 0.64 }, { 0.42, 0.42, 0.46 }, { 0.37, 0.83, 0.48 }, { 1, 0.35, 0.29 }

--- Letra: los títulos con Cinzel, lo demás con la que elija el usuario. El tamaño lo respeta todo.
function P.Letra(fs, tam, titulo)
	local d = W.DB and W.DB.letra or {}
	fs.letraPropia, fs.tam, fs.titulo = true, tam, titulo
	local ruta = titulo and M .. "Letras\\Cinzel.ttf" or (d.font or "") ~= "" and d.font or "Fonts\\FRIZQT__.TTF"
	if not fs:SetFont(ruta, tam * (d.letra or 1)) then fs:SetFont("Fonts\\FRIZQT__.TTF", tam * (d.letra or 1)) end
end
function P.Texto(p, tam, color, titulo)
	local fs = p:CreateFontString(nil, "OVERLAY")
	P.Letra(fs, tam, titulo)
	fs:SetJustifyH("LEFT"); fs:SetJustifyV("TOP")
	fs:SetTextColor(unpack(color or P.blanco))
	fs:SetShadowColor(0, 0, 0, 0.8); fs:SetShadowOffset(1, -1)
	return fs
end
function P.Color(p, capa, r, g, b, a) local t = p:CreateTexture(nil, capa); t:SetTexture(PLANO); t:SetVertexColor(r, g, b, a or 1); return t end
function P.Caja(f, fondo, borde)
	f:SetBackdrop({ bgFile = PLANO, edgeFile = PLANO, edgeSize = 1 })
	f:SetBackdropColor(1, 1, 1, fondo or 0.03)
	f:SetBackdropBorderColor(1, 1, 1, borde or 0.08)
end
function P.Icono(p, tam)
	local b = CreateFrame("Button", nil, p)
	b:SetWidth(tam); b:SetHeight(tam)
	b:SetBackdrop({ edgeFile = PLANO, edgeSize = 1 })
	b:SetBackdropBorderColor(1, 1, 1, 0.18)
	b.tex = b:CreateTexture(nil, "ARTWORK")
	b.tex:SetPoint("TOPLEFT", 1, -1); b.tex:SetPoint("BOTTOMRIGHT", -1, 1)
	b.tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	b:SetScript("OnEnter", function(self) if self.tip then self.tip(self) end end)
	b:SetScript("OnLeave", function() GameTooltip:Hide() end)
	return b
end
function P.Barra(p, alto)
	local b = CreateFrame("StatusBar", nil, p)
	b:SetHeight(alto)
	b:SetStatusBarTexture(PLANO)
	b:SetMinMaxValues(0, 1)
	P.Color(b, "BACKGROUND", 1, 1, 1, 0.1):SetAllPoints()
	function b:Poner(a, t)
		self:SetMinMaxValues(0, math.max(1, t)); self:SetValue(math.min(a, t))
		self:SetStatusBarColor(unpack(a >= t and P.verde or P.oro))
	end
	return b
end
function P.Boton(p, txt, alPulsar, principal)
	local b = CreateFrame("Button", nil, p)
	b:SetHeight(26)
	b.txt = P.Texto(b, 12, principal and { 0.08, 0.05, 0.02 } or P.blanco)
	if principal then b.txt:SetShadowOffset(0, 0) end
	b.txt:SetPoint("CENTER")
	b:SetBackdrop({ bgFile = PLANO, edgeFile = PLANO, edgeSize = 1 })
	local function Pinta(encima)
		if principal then b:SetBackdropColor(1, encima and 0.62 or 0.5, encima and 0.2 or 0.06, 1); b:SetBackdropBorderColor(1, 0.62, 0.2, 1)
		else b:SetBackdropColor(1, 1, 1, encima and 0.12 or 0.05); b:SetBackdropBorderColor(1, encima and 0.5 or 1, encima and 0.06 or 1, encima and 0.9 or 0.14) end
	end
	function b:Poner(t) P.Letra(self.txt, 12); self.txt:SetText(t); self:SetWidth(self.txt:GetStringWidth() + 28) end
	b:SetScript("OnEnter", function() Pinta(true) end)
	b:SetScript("OnLeave", function() Pinta() end)
	b:SetScript("OnClick", alPulsar)
	Pinta(); b:Poner(txt)
	return b
end
function P.Cruz(p, alPulsar, tam)
	local b = CreateFrame("Button", nil, p)
	b:SetWidth(tam or 20); b:SetHeight(tam or 20)
	local t = b:CreateTexture(nil, "ARTWORK"); t:SetTexture(M .. "cruz"); t:SetAllPoints(); t:SetVertexColor(unpack(P.gris))
	b:SetScript("OnEnter", function() t:SetVertexColor(unpack(P.oro)) end)
	b:SetScript("OnLeave", function() t:SetVertexColor(unpack(P.gris)) end)
	b:SetScript("OnClick", alPulsar)
	return b
end
function P.Mover(f, clave)
	f:SetMovable(true); f:EnableMouse(true); f:SetClampedToScreen(true)
	f:RegisterForDrag("LeftButton")
	f:SetScript("OnDragStart", f.StartMoving)
	f:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local a, _, b, x, y = self:GetPoint()
		W.DB[clave] = { a, b, x, y }
	end)
end

-- ---------------------------------------------------------------- lienzo: una columna de piezas que se reutilizan

local L = {}
L.__index = L
--- cuerpo: marco donde se pinta · ancho: función o número
function P.Lienzo(cuerpo, ancho)
	return setmetatable({ f = cuerpo, ancho = ancho, piezas = {}, n = {}, y = 0 }, L)
end
function L:Empezar() self.y = 0; for k in pairs(self.piezas) do self.n[k] = 0 end end
function L:Pieza(tipo, crear)
	local l = self.piezas[tipo]
	if not l then l = {}; self.piezas[tipo] = l end
	local n = (self.n[tipo] or 0) + 1
	self.n[tipo] = n
	if not l[n] then l[n] = crear(self.f) end
	l[n]:ClearAllPoints(); l[n]:Show()
	return l[n]
end
function L:Terminar()
	for k, l in pairs(self.piezas) do for i = (self.n[k] or 0) + 1, #l do l[i]:Hide() end end
	self.f:SetHeight(math.max(1, self.y))
	return self.y
end
function L:Hueco(n) self.y = self.y + n end
function L:Texto(txt, tam, color, x, titulo)
	local fs = self:Pieza("texto", function(p) return P.Texto(p, 12) end)
	x = x or 0
	P.Letra(fs, tam or 13, titulo)
	fs:SetTextColor(unpack(color or P.blanco))
	fs:SetWidth(self.ancho - x)
	fs:SetText(txt)
	fs:SetPoint("TOPLEFT", x, -self.y)
	self.y = self.y + fs:GetStringHeight() + 5
end
function L:Rotulo(txt)
	if self.y > 0 then self.y = self.y + 12 end
	self:Texto(txt, 11, P.oro, 0, true)
	self.y = self.y + 3
end
--- Barra de progreso con su icono: { texto, actual, total, id }
function L:Barra(b)
	local f = self:Pieza("barra", function(p)
		local f = CreateFrame("Frame", nil, p); f:SetHeight(30)
		f.icono = P.Icono(f, 26); f.icono:SetPoint("LEFT")
		f.txt = P.Texto(f, 12); f.num = P.Texto(f, 12, P.claro); f.num:SetPoint("TOPRIGHT", 0, -2); f.num:SetJustifyH("RIGHT")
		f.barra = P.Barra(f, 4); f.barra:SetPoint("BOTTOMRIGHT", 0, 4)
		return f
	end)
	local x = b[4] and 36 or 0
	P.Letra(f.txt, 12); P.Letra(f.num, 12)
	f:SetWidth(self.ancho); f:SetPoint("TOPLEFT", 0, -self.y)
	if b[4] then f.icono:Show(); f.icono.tex:SetTexture(W.Icono(b[4])); f.icono.tip = function(s) W.Tooltip(s, b[4]) end else f.icono:Hide() end
	f.txt:SetPoint("TOPLEFT", x, -2); f.barra:SetPoint("BOTTOMLEFT", x, 4)
	f.txt:SetText(b[1]); f.num:SetText(b[2] .. " / " .. b[3])
	f.barra:Poner(b[2], b[3])
	self.y = self.y + 36
end
--- Línea con círculo: estado «hecho», «ahora» o «luego»
local MARCAS = { hecho = { "hecho", P.verde, P.gris }, ahora = { "ahora", P.oro, P.claro }, luego = { "luego", P.tenue, P.blanco }, mal = { "luego", P.rojo, P.blanco } }
function L:Marca(txt, estado, alPulsar, tam)
	local f = self:Pieza("marca", function(p)
		local f = CreateFrame("Button", nil, p)
		f.luz = P.Color(f, "HIGHLIGHT", 1, 0.5, 0.06, 0.1); f.luz:SetAllPoints()
		f.ic = f:CreateTexture(nil, "ARTWORK"); f.ic:SetWidth(18); f.ic:SetHeight(18); f.ic:SetPoint("TOPLEFT", 0, -2)
		f.txt = P.Texto(f, 13); f.txt:SetPoint("TOPLEFT", 27, -4)
		return f
	end)
	local m = MARCAS[estado]
	P.Letra(f.txt, tam or 13)
	f.ic:SetTexture(M .. m[1]); f.ic:SetVertexColor(unpack(m[2]))
	f.txt:SetTextColor(unpack(m[3])); f.txt:SetWidth(self.ancho - 30); f.txt:SetText(txt)
	local alto = math.max(22, f.txt:GetStringHeight() + 8)
	f:SetWidth(self.ancho); f:SetHeight(alto); f:SetPoint("TOPLEFT", 0, -self.y)
	f:EnableMouse(alPulsar and true or false)
	f:SetScript("OnClick", alPulsar)
	self.y = self.y + alto + 2
end
--- Fila de iconos: { { tex, tip(self), num, estado } }
function L:Iconos(lista, tam)
	tam = tam or 34
	local x = 0
	for _, i in ipairs(lista) do
		local b = self:Pieza("icono", function(p) return P.Icono(p, tam) end)
		if x + tam > self.ancho then x = 0; self.y = self.y + tam + 6 end
		b:SetWidth(tam); b:SetHeight(tam)
		b.tex:SetTexture(i[1]); b.tip = i[2]
		b:SetPoint("TOPLEFT", x, -self.y)
		x = x + tam + 6
	end
	self.y = self.y + tam + 6
end
--- Ficha: icono, título, texto y algo a la derecha
function L:Ficha(o)
	local f = self:Pieza("ficha", function(p)
		local f = CreateFrame("Frame", nil, p); P.Caja(f)
		f.icono = P.Icono(f, 36); f.icono:SetPoint("TOPLEFT", 10, -10)
		f.tit = P.Texto(f, 14); f.tit:SetPoint("TOPLEFT", 58, -11)
		f.txt = P.Texto(f, 12, P.gris)
		f.der = P.Texto(f, 11, P.gris); f.der:SetPoint("TOPRIGHT", -12, -12); f.der:SetJustifyH("RIGHT")
		f.cruz = P.Cruz(f, nil, 16); f.cruz:SetPoint("BOTTOMRIGHT", -8, 8)
		return f
	end)
	P.Letra(f.tit, 14); P.Letra(f.txt, 12); P.Letra(f.der, 11)
	f:SetWidth(self.ancho); f:SetPoint("TOPLEFT", 0, -self.y)
	f.icono.tex:SetTexture(o.icono)
	if o.recorte then f.icono.tex:SetTexCoord(unpack(o.recorte)) else f.icono.tex:SetTexCoord(0.07, 0.93, 0.07, 0.93) end
	f.icono.tip = o.tip
	f.der:SetText(o.derecha or ""); f.tit:SetWidth(self.ancho - 90 - f.der:GetStringWidth()); f.tit:SetText(o.titulo)
	f.txt:SetWidth(self.ancho - 90); f.txt:SetText(o.texto or "")
	f.txt:ClearAllPoints(); f.txt:SetPoint("TOPLEFT", 58, -15 - f.tit:GetStringHeight())
	if o.borrar then f.cruz:Show(); f.cruz:SetScript("OnClick", o.borrar) else f.cruz:Hide() end
	local alto = math.max(56, f.tit:GetStringHeight() + f.txt:GetStringHeight() + 28)
	f:SetHeight(alto)
	self.y = self.y + alto + 6
end
function L:Botones(lista)
	local x = 0
	for _, b in ipairs(lista) do
		local f = self:Pieza("boton", function(p) return P.Boton(p, "", nil) end)
		f:Poner(b[1]); f:SetScript("OnClick", b[2]); f:SetPoint("TOPLEFT", x, -self.y)
		x = x + f:GetWidth() + 8
	end
	self.y = self.y + 34
end

--- Zona con desplazamiento y barra fina. Devuelve el marco; .lienzo es donde se pinta
function P.Rollo(p, ancho)
	local s = CreateFrame("ScrollFrame", nil, p)
	local c = CreateFrame("Frame", nil, s)
	c:SetWidth(ancho); c:SetHeight(1)
	s:SetScrollChild(c)
	s.lienzo = P.Lienzo(c, ancho)
	local riel = CreateFrame("Frame", nil, p)
	riel:SetWidth(3); riel:SetPoint("TOPLEFT", s, "TOPRIGHT", 6, 0); riel:SetPoint("BOTTOMLEFT", s, "BOTTOMRIGHT", 6, 0)
	P.Color(riel, "BACKGROUND", 1, 1, 1, 0.06):SetAllPoints()
	local dedo = P.Color(riel, "ARTWORK", unpack(P.oro)); dedo:SetWidth(3)
	function s:Ir(v)
		local max = math.max(0, c:GetHeight() - self:GetHeight())
		v = math.max(0, math.min(max, v))
		self:SetVerticalScroll(v)
		if max < 1 then riel:Hide() return end
		riel:Show()
		local alto = self:GetHeight()
		local d = math.max(24, alto * alto / c:GetHeight())
		dedo:SetHeight(d); dedo:ClearAllPoints(); dedo:SetPoint("TOP", 0, -(alto - d) * v / max)
	end
	function s:Ajustar() self:UpdateScrollChildRect(); self:Ir(self:GetVerticalScroll()) end
	s:EnableMouseWheel(true)
	s:SetScript("OnMouseWheel", function(self, d) self:Ir(self:GetVerticalScroll() - d * 45) end)
	s.riel = riel
	s:SetScript("OnHide", function() riel:Hide() end)
	s:SetScript("OnShow", function(self) self:Ajustar() end)
	return s
end
