-- Wargames Leyendas · Datos de la guía (WG Legendarios y WG Forja de Leyendas juntos)
-- Misiones, objetos y hechizos comprobados en Wowhead y Warcraft Wiki. {s:ID:Texto} = nombre del hechizo en tu cliente.
--   mision, modo = "aceptar" (en tu registro o entregada) | "hecha" (entregada) · en = nombre en inglés
--   items = { {id, cantidad, "nombre"} } bolsas y banco · itemHecho = id que también da el paso por hecho
--   sub = qué hacer, uno por uno · auto = { {sub = n, mision, equipado, item, aura, cargas, auraEnemigo, energia, mordiscos} }
--   avisos = mensaje grande · objetivos = progreso del registro · manual = lo marcas tú · opcional = no bloquea
--   semanal = cierre de esa banda · jefe = clave de W.encuentros · combate = ayuda en vivo · historial = objeto del ritmo
--   necesita = lo que ve tu banda · anuncio = texto de «Avisar» · receta: cap = paso tras el que ya no hace falta
--   previo = se da por hecho en cuanto lo está un paso posterior
--   equipar = arma que hace falta puesta: avisa si entras en combate en esa banda sin ella
-- Creado por Don Arequipa - Líder de la Comunidad Wargames.
local _, W = ...

W.clases = {
  guerrero = { nombre = "Guerrero" },
  paladin = { nombre = "Paladín" },
  dk = { nombre = "Caballero de la Muerte" },
  sacerdote = { nombre = "Sacerdote" },
  druida = { nombre = "Druida" },
  chaman = { nombre = "Chamán" },
  cazador = { nombre = "Cazador" },
  picaro = { nombre = "Pícaro" },
  mago = { nombre = "Mago" },
  brujo = { nombre = "Brujo" },
}
W.claseJuego = { WARRIOR = "guerrero", PALADIN = "paladin", DEATHKNIGHT = "dk", PRIEST = "sacerdote", DRUID = "druida",
  SHAMAN = "chaman", HUNTER = "cazador", ROGUE = "picaro", MAGE = "mago", WARLOCK = "brujo" }


-- El nombre de la banda lo da tu cliente
W.bandas = {
  icc = { nombre = "Ciudadela de la Corona de Hielo", patrones = { "corona de hielo", "icecrown" } },
  ulduar = { nombre = "Ulduar", patrones = { "ulduar" } },
  mc = { nombre = "Núcleo de Magma", patrones = { "núcleo de magma", "nucleo de magma", "molten core" } },
  bwl = { nombre = "Guarida Alanegra", patrones = { "alanegra", "blackwing" } },
  bt = { nombre = "El Templo Oscuro", patrones = { "templo oscuro", "black temple" } },
  swp = { nombre = "Meseta de La Fuente del Sol", patrones = { "fuente del sol", "sunwell" } },
}

-- Se comparan por nombre: sirven en 10, 25 y heroico
W.hechizos = {
  abominacion = { 70308, 70311, 70402, 70405 },  -- Transformación mutada
  comerMoco = { 70360 },                          -- Comer moco (4 de energía)
  regurgitar = { 70539 },                         -- Moco regurgitado
  infusionSombras = { 71516 },                    -- Infusión de sombras completada
  espejo = { 70821, 70445, 70451, 71510 },        -- Espejo de sangre
  herida = { 72132 },                             -- Herida sangrante
  esencia = { 70867, 70879 },                     -- Esencia de la Reina de Sangre (te mordieron)
  mordisco = { 70946, 71726 },                    -- Mordisco vampírico
  sed = { 70877, 72151, 72649 },                  -- Sed de sangre frenética
  infusionEscarcha = { 72292 },                   -- Infusión de escarcha (cargas = alientos)
  hojaImbuida = { 72290 },                        -- Hoja imbuida de escarcha (4.º aliento)
  fauces = { 64184 },                             -- En las fauces del Dios Antiguo
  rugido = { 64189 },                             -- Rugido ensordecedor
}
W.NPC_NUBE_GAS = 37562   -- moco rojo de Putricidio

-- Iconos de reserva: primero se pide el del juego
local I = "Interface\\Icons\\"
W.iconos = {
  [49623] = I .. "INV_Axe_113", [49888] = I .. "INV_Axe_113", [49869] = I .. "INV_Hammer_04",
  [49908] = I .. "Spell_Fire_FelFlameBreath", [50226] = I .. "Spell_DeathKnight_BloodBoil", [50231] = I .. "Spell_Shadow_BloodBoil",
  [50274] = I .. "INV_Enchant_ShardShadowfrostLarge",
  [46017] = I .. "INV_Mace_99", [45897] = I .. "INV_Mace_99", [45038] = I .. "INV_Ingot_Titansteel_Red",
  [45039] = I .. "INV_Ingot_Titansteel_Red", [45896] = I .. "INV_Ingot_Titansteel_Red",
  [19019] = I .. "INV_Sword_39", [18563] = I .. "Spell_Ice_Lament", [18564] = I .. "Spell_Ice_Lament",
  [17771] = I .. "INV_Ingot_Thorium", [19017] = I .. "Spell_Fire_SelfDestruct", [18562] = I .. "INV_Stone_SharpeningStone_01",
  [12360] = I .. "INV_Misc_StoneTablet_05", [17010] = I .. "Spell_Fire_Flamebolt", [18567] = I .. "Spell_Frost_FireResistanceTotem",
  [17182] = I .. "INV_Hammer_Unique_Sulfuras", [17193] = I .. "INV_Hammer_Unique_Sulfuras", [17203] = I .. "Spell_Fire_SealOfFire",
  [17204] = I .. "INV_Misc_Gem_Pearl_05", [11371] = I .. "INV_Ingot_Mithril", [7078] = I .. "Spell_Fire_Volcano",
  [11382] = I .. "INV_Misc_Gem_Bloodstone_03", [17011] = I .. "Spell_Nature_Earthquake",
  [32837] = I .. "INV_Weapon_Glave_01", [32838] = I .. "INV_Weapon_Glave_01", [34334] = I .. "INV_Weapon_Bow_39",
}


W.leyendas = {
  {
    id = "agonia", corto = "Agonía de Sombras", nombre = "Agonía de Sombras", ingles = "Shadowmourne",
    final = { 49623 }, clases = { "guerrero", "paladin", "dk" },
    resumen = "Hacha a dos manos de la Ciudadela. Casi todo se hace en 25 jugadores y lleva varias semanas.",
    receta = {
      { 49869, 1, "Venganza de la Luz", cap = 7 },
      { 49908, 25, "Saronita primordial", cap = 7 },
      { 50226, 1, "Sangre ácida de Panzachancro", cap = 7 },
      { 50231, 1, "Sangre ácida de Carapútrea", cap = 7 },
      { 49888, 1, "Filo de las Sombras", cap = 15 },
      { 50274, 50, "Fragmentos de Escarcha Sombría", cap = 13 },
    },
    pasos = {
      {
        titulo = "Requisitos",
        donde = "Cualquier sitio",
        texto = "Ser Guerrero, Paladín o Caballero de la Muerte y tener reputación Amistosa con El Veredicto Cinéreo (se sube llevando su anillo y limpiando la Ciudadela). Necesitas una banda de 25 para las sangres, las infusiones y los fragmentos.",
        sub = {
          "Comprueba tu clase: Guerrero, Paladín o Caballero de la Muerte.",
          "Equipa el anillo de El Veredicto Cinéreo para ganar reputación al limpiar la Ciudadela.",
          "Llega a Amistoso con El Veredicto Cinéreo.",
          "Asegura un hueco en una banda de 25 para las semanas que vienen.",
        },
        manual = true,
      },
      {
        titulo = "Acepta «Lo sagrado y lo corrupto»",
        en = "The Sacred and the Corrupt",
        donde = "Ciudadela de la Corona de Hielo, a la izquierda de la entrada: Alto señor Darion Mograine",
        texto = "Te la da el Alto señor Darion Mograine, a la izquierda nada más entrar en la Ciudadela, junto a su runaforja.",
        sub = {
          "Entra en la Ciudadela de la Corona de Hielo.",
          "Gira a la izquierda: Darion Mograine está junto a su runaforja.",
          "Habla con él y acepta la misión.",
        },
        mision = 24545,
        modo = "aceptar",
        auto = {
          { mision = 24545, sub = 3 },
        },
      },
      {
        titulo = "Consigue Venganza de la Luz",
        en = "Light's Vengeance",
        donde = "Cementerio de Dragones (73, 23): Caverna de Agonía de Escarcha",
        texto = "Ve a la Caverna de Agonía de Escarcha (Frostmourne Cavern), al norte de Cementerio de Dragones, con la misión aceptada. Toca el martillo: salen necrófagos; mátalos y después vence a Vegard el Implacable. Paladín: Escudo divino ayuda; Caballero de la Muerte: Ejército de muertos; un guerrero mejor con ayuda.",
        sub = {
          "Con la misión aceptada, vuela al norte de Cementerio de Dragones.",
          "Entra en la Caverna de Agonía de Escarcha (Frostmourne Cavern).",
          "Haz clic en el martillo: el Rey Exánime lo lanza y salen necrófagos.",
          "Mata a los necrófagos (usa tus defensivos o lleva ayuda).",
          "Vence a Vegard el Implacable cuando aparezca.",
          "Recoge Venganza de la Luz.",
        },
        items = { { 49869, 1, "Venganza de la Luz" } },
        auto = {
          { item = { 49869, 1 }, sub = 6 },
        },
      },
      {
        titulo = "Reúne 25 Saronita primordial",
        en = "Primordial Saronite",
        donde = "Jefes de la Ciudadela, subasta o vendedor de emblemas (si tu servidor la vende)",
        texto = "Cae de los jefes de la Ciudadela (sobre todo en 25), se compra en la Casa de subastas y, en muchos servidores, se canjea por 23 Emblemas de Escarcha (vendedor de emblemas de Dalaran o Goodman el «Cerrador» dentro de la Ciudadela).",
        sub = {
          "Recoge la Saronita que suelten los jefes de la Ciudadela.",
          "Si tu servidor lo permite, cámbiala por 23 Emblemas de Escarcha cada una.",
          "Completa el resto en la Casa de subastas hasta tener 25.",
        },
        items = { { 49908, 25, "Saronita primordial" } },
      },
      {
        titulo = "Sangre ácida de Panzachancro",
        en = "Festergut's Acidic Blood",
        donde = "Ciudadela 25 · Talleres de la Peste · Panzachancro",
        texto = "Panzachancro, en los Talleres de la Peste, solo en 25 y solo si llevas la misión. No es botín de grupo: cae una por cierre.",
        sub = {
          "Lleva la misión aceptada y entra en la Ciudadela en 25.",
          "Mata a Panzachancro en los Talleres de la Peste.",
          "Recoge la sangre del cadáver (cae una, solo para quien tiene la misión).",
        },
        items = { { 50226, 1, "Sangre ácida de Panzachancro" } },
        auto = {
          { item = { 50226, 1 }, sub = 3 },
        },
        semanal = { raid = "icc", tam = 25 },
        jefe = "panzachancro",
        necesita = "Sangre ácida de Panzachancro",
        anuncio = "Llevo la misión de Agonía de Sombras: la Sangre ácida de Panzachancro es para mí. Gracias.",
      },
      {
        titulo = "Sangre ácida de Carapútrea",
        en = "Rotface's Acidic Blood",
        donde = "Ciudadela 25 · Talleres de la Peste · Carapútrea",
        texto = "Carapútrea, en los Talleres de la Peste, solo en 25 y solo si llevas la misión. Igual que la anterior: una por cierre.",
        sub = {
          "En el mismo cierre de 25, mata a Carapútrea.",
          "Recoge su sangre del cadáver.",
        },
        items = { { 50231, 1, "Sangre ácida de Carapútrea" } },
        auto = {
          { item = { 50231, 1 }, sub = 2 },
        },
        semanal = { raid = "icc", tam = 25 },
        jefe = "caraputrea",
        necesita = "Sangre ácida de Carapútrea",
        anuncio = "Llevo la misión de Agonía de Sombras: la Sangre ácida de Carapútrea es para mí. Gracias.",
      },
      {
        titulo = "Entrega «Lo sagrado y lo corrupto» en la runaforja",
        donde = "Runaforja a la izquierda de Darion Mograine",
        texto = "Se entrega en la runaforja que hay a la izquierda de Darion Mograine (mirándolo de frente).",
        sub = {
          "Vuelve a la entrada de la Ciudadela con los 4 objetos.",
          "Entrega la misión en la runaforja a la izquierda de Darion Mograine.",
        },
        mision = 24545,
        modo = "hecha",
        items = { { 49908, 25, "Saronita primordial" }, { 49869, 1, "Venganza de la Luz" }, { 50226, 1, "Sangre de Panzachancro" }, { 50231, 1, "Sangre de Carapútrea" } },
      },
      {
        titulo = "«Filo de las Sombras»",
        en = "Shadow's Edge",
        donde = "Darion Mograine",
        texto = "Habla otra vez con Mograine: forja el hacha y te da la misión. Al entregarla recibes Filo de las Sombras. Equípala para todo lo que sigue.",
        sub = {
          "Habla con Mograine y acepta «Filo de las Sombras».",
          "Entrégala y recoge Filo de las Sombras.",
          "Equipa el hacha: la necesitas puesta para lo que sigue.",
        },
        mision = 24743,
        modo = "hecha",
        itemHecho = 49888,
        items = { { 49888, 1, "Filo de las Sombras" } },
        auto = {
          { mision = 24743, sub = 1 },
          { item = { 49888, 1 }, sub = 2 },
          { equipado = 49888, sub = 3 },
        },
      },
      {
        titulo = "«Un festín de almas»: 1000 almas",
        equipar = 49888,
        en = "A Feast of Souls",
        donde = "Ciudadela de la Corona de Hielo, cualquier tamaño y dificultad",
        texto = "Con Filo de las Sombras equipado, haz daño a los esbirros del Rey Exánime en la Ciudadela (10 o 25, normal o heroico). Al golpearlos quedan marcados; no hace falta dar el golpe final, pero tienes que estar vivo cuando mueran. Truco: limpia los bichos antes de Tuétano y reinicia la instancia. Según varias guías, si mueres pierdes las almas desde el último jefe muerto.",
        sub = {
          "Acepta la misión con Mograine.",
          "Equipa Filo de las Sombras antes de cada combate.",
          "Golpea a cada bicho al menos una vez para marcarlo (no hace falta matarlo tú).",
          "Sigue vivo cuando muera para que cuente el alma.",
          "Repite la limpieza antes de Tuétano y reinicia la instancia para ir más rápido.",
          "Al llegar a 1000 almas, entrega la misión a Mograine.",
        },
        mision = 24547,
        modo = "hecha",
        auto = {
          { mision = 24547, sub = 1 },
          { equipado = 49888, mision = 24547, sub = 2 },
        },
        objetivos = true,
      },
      {
        titulo = "«Infusión profana» · Profesor Putricidio 25",
        equipar = 49888,
        en = "Unholy Infusion",
        donde = "Ciudadela 25 · Talleres de la Peste · Profesor Putricidio",
        texto = "Lleva el Filo equipado. Bebe la poción ¡BÉBEME! de la mesa para ser la Abominación y no salgas de esa forma. Come charcos de moco (botón 1); cada uno da 4 de energía; frena la nube de gas con Moco regurgitado (botón 2). Al llegar a 100 de energía (hacia el 40 % de vida del jefe) pulsa el botón con el icono del Filo de las Sombras (Infusión de sombras). Después matad a Putricidio sin que mueras.",
        sub = {
          "Acepta la misión y entra a Putricidio en 25 con el Filo equipado.",
          "Bebe la poción ¡BÉBEME! de la mesa para subirte a la Abominación.",
          "No salgas de la forma de Abominación hasta acabar la infusión.",
          "Come los charcos de moco del suelo con el botón 1 para ganar energía.",
          "Frena la nube de gas (el 2.º moco rojo) con Moco regurgitado (botón 2).",
          "Al llegar a 100 de energía (hacia el 40 % del jefe), pulsa el botón con el icono del Filo (Infusión de sombras).",
          "Espera unos 4 segundos a que se complete la infusión.",
          "Sigue vivo hasta que muera Putricidio y entrega la misión.",
        },
        mision = 24749,
        modo = "hecha",
        reiniciarAlMorir = true,
        auto = {
          { equipado = 49888, mision = 24749, sub = 1 },
          { aura = { 70308, 70311, 70402, 70405 }, sub = 2 },
          { energia = 50, sub = 4 },
          { aura = { 71516 }, sub = 7 },
        },
        avisos = { { energia = 100, texto = "¡100 de energía! Pulsa Infusión de sombras (icono del Filo)" } },
        semanal = { raid = "icc", tam = 25 },
        jefe = "putricidio",
        combate = "putricidio",
        necesita = "Ser la Abominación en Putricidio (Infusión profana)",
        anuncio = "Hago la Infusión profana de Agonía de Sombras: necesito ser la Abominación en Putricidio y llegar a 100 de energía. Gracias.",
      },
      {
        titulo = "«Infusión de sangre» · Reina de Sangre Lana'thel 25",
        equipar = 49888,
        en = "Blood Infusion",
        donde = "Ciudadela 25 · Salón Carmesí · Reina de Sangre Lana'thel",
        texto = "Con el Filo equipado, recibe Espejo de sangre junto al tanque: te queda Herida sangrante, así que necesitas un sanador y tus defensivos. Cuando te muerdan y tengas Sed de sangre frenética, muerde a otra persona antes de que acabe el tiempo (si no, quedas controlado y fallas). Muerde a 3 personas en total: al tercer mordisco desaparece la herida. Sobrevive y matad a la Reina.",
        sub = {
          "Acepta la misión y equipa Filo de las Sombras antes de empezar (Lana'thel en 25).",
          "OBLIGATORIO: gana 1 Espejo de sangre. Al empezar, ponte pegado al tanque principal para que el Espejo te elija (el segundo tanque te deja el sitio).",
          "Aguanta la Herida sangrante que te deja el Espejo: avisa a tu sanador y usa tus defensivos.",
          "Gana la mordida: que te muerda la persona que ya fue mordida (Esencia de la Reina de Sangre).",
          "1.er mordisco: cuando te salga Sed de sangre frenética, muerde a otra persona antes de que acabe el tiempo (unos 15 s).",
          "2.º mordisco: en la siguiente Sed de sangre frenética, muerde a otra persona.",
          "3.er mordisco: muerde una vez más. La Herida sangrante desaparece: señal de que la infusión está hecha.",
          "Sigue vivo hasta que muera la Reina y entrega la misión a Mograine.",
        },
        mision = 24756,
        modo = "hecha",
        reiniciarAlMorir = true,
        auto = {
          { equipado = 49888, mision = 24756, sub = 1 },
          { aura = { 70821, 70445, 70451, 71510 }, sub = 2 },
          { aura = { 72132 }, sub = 3 },
          { aura = { 70867, 70879 }, sub = 4 },
          { mordiscos = 1, sub = 5 },
          { mordiscos = 2, sub = 6 },
          { mordiscos = 3, sub = 7 },
        },
        avisos = { { aura = { 72649, 72151 }, texto = "¡Sed de sangre frenética! Muerde a otra persona YA" } },
        semanal = { raid = "icc", tam = 25 },
        jefe = "lanathel",
        combate = "reina",
        necesita = "Espejo de sangre y mordisco en la Reina (Infusión de sangre)",
        anuncio = "Hago la Infusión de sangre de Agonía de Sombras: necesito el Espejo de sangre al empezar y que me muerdan; después muerdo a 3. Gracias.",
      },
      {
        titulo = "«Infusión de escarcha» · Sindragosa 25",
        equipar = 49888,
        en = "Frost Infusion",
        donde = "Ciudadela 25 · Cámaras de Alaescarcha · Sindragosa",
        texto = "Con el Filo equipado, recibe 4 Alientos de escarcha de Sindragosa y sobrevive. Lleva unos 300 de resistencia a la Escarcha (piezas Hielo Funesto, Anillo guardaescarcha de titanio, aura o tótem). Tras el cuarto aliento tienes 6 minutos (Hoja imbuida de escarcha) para matarla.",
        sub = {
          "Acepta la misión y lleva unos 300 de resistencia a la Escarcha.",
          "Entra a Sindragosa en 25 con el Filo equipado.",
          "Ponte delante con el tanque y recibe el 1.er Aliento de escarcha.",
          "Recibe el 2.º Aliento (te ralentiza; vigila las Tumbas de hielo).",
          "Recibe el 3.er Aliento.",
          "Recibe el 4.º Aliento: obtienes Hoja imbuida de escarcha (6 minutos).",
          "Matad a Sindragosa antes de que acabe y sigue vivo; entrega la misión.",
        },
        mision = 24757,
        modo = "hecha",
        resistencia = 4,
        reiniciarAlMorir = true,
        auto = {
          { mision = 24757, sub = 1 },
          { aura = { 72292 }, cargas = 1, sub = 3 },
          { aura = { 72292 }, cargas = 2, sub = 4 },
          { aura = { 72292 }, cargas = 3, sub = 5 },
          { aura = { 72290 }, sub = 6 },
        },
        semanal = { raid = "icc", tam = 25 },
        jefe = "sindragosa",
        combate = "sindragosa",
        necesita = "Recibir 4 Alientos de escarcha de Sindragosa (Infusión de escarcha)",
        anuncio = "Hago la Infusión de escarcha de Agonía de Sombras: necesito recibir 4 Alientos de escarcha y que la matemos en 6 minutos. Gracias.",
      },
      {
        titulo = "«El Trono Astillado»: 50 fragmentos",
        en = "The Splintered Throne",
        donde = "Jefes de la Ciudadela 25 (normal y heroico) y los cofres de naves, Libramorte y Valithria",
        texto = "Reúne 50 Fragmentos de Escarcha Sombría. Caen de los jefes de la Ciudadela en 25 (más a menudo en heroico), no son botín de grupo y, en el parche original, solo caen mientras tienes la misión. El Filo puede ir en la bolsa. Cuenta con unos 10 cierres o más.",
        sub = {
          "Acepta la misión con Mograine (el Filo puede ir en la bolsa).",
          "Haz la Ciudadela en 25 cada semana (en heroico caen más).",
          "Recoge el Fragmento de Escarcha Sombría que suelte cada jefe (no es botín de grupo).",
          "Al tener 50, entrega la misión.",
        },
        mision = 24548,
        modo = "hecha",
        items = { { 50274, 50, "Fragmentos de Escarcha Sombría" } },
        auto = {
          { mision = 24548, sub = 1 },
          { item = { 50274, 50 }, sub = 4 },
        },
        semanal = { raid = "icc", tam = 25 },
        historial = 50274,
        necesita = "Fragmentos de Escarcha Sombría",
        anuncio = "Recojo Fragmentos de Escarcha Sombría para Agonía de Sombras: si cae alguno, es para mí. Gracias.",
      },
      {
        titulo = "«Potenciamiento», si te la ofrecen",
        en = "Empowerment",
        donde = "Darion Mograine",
        texto = "Algunas bases de datos ponen esta charla con Mograine entre el Trono Astillado y la forja final. Si tu servidor no te la ofrece, sáltala.",
        sub = {
          "Habla con Mograine: si te ofrece «Potenciamiento», acéptala y entrégala.",
          "Si no aparece, salta este paso.",
        },
        mision = 24912,
        modo = "hecha",
        opcional = true,
      },
      {
        titulo = "«Agonía de Sombras...»",
        en = "Shadowmourne...",
        donde = "Runaforja de Darion Mograine",
        texto = "Entrega Filo de las Sombras a Mograine: lo forja en la runaforja y recibes Agonía de Sombras.",
        sub = {
          "Acepta «Agonía de Sombras...» con Mograine.",
          "Entrégale Filo de las Sombras en la runaforja.",
          "Recoge Agonía de Sombras y equípala.",
        },
        mision = 24549,
        modo = "hecha",
        items = { { 49623, 1, "Agonía de Sombras" } },
      },
      {
        titulo = "«La última batalla del Rey Exánime»",
        en = "The Lich King's Last Stand",
        donde = "Ciudadela · El Trono Helado",
        texto = "Opcional. Mata al Rey Exánime con Agonía de Sombras equipada. Suelta un Cofre sellado con regalos para la hermandad (Riendas del Destrero de la Muerte carmesí, Tabardo del Señor de la Luz, Medallón de Jaina, Favor de Muradin y Caja de música de Sylvanas).",
        sub = {
          "Acepta la misión con Mograine.",
          "Mata al Rey Exánime con Agonía de Sombras equipada.",
          "Abre el Cofre sellado que suelta y reparte los regalos en la hermandad.",
          "Vuelve a Mograine y entrega la misión.",
        },
        mision = 24748,
        modo = "hecha",
        opcional = true,
      },
    },
  },
  {
    id = "valanyr", corto = "Val'anyr", nombre = "Val'anyr, Martillo de los Reyes Antiguos", ingles = "Val'anyr, Hammer of Ancient Kings",
    final = { 46017 }, clases = { "paladin", "sacerdote", "druida", "chaman" },
    resumen = "Maza de sanador de Ulduar. Los fragmentos solo caen en 25 y el final es en Yogg-Saron.",
    receta = {
      { 45038, 30, "Fragmentos de Val'anyr", cap = 2 },
      { 45039, 1, "Fragmentos destrozados de Val'anyr", cap = 4 },
      { 45896, 1, "Fragmentos liberados de Val'anyr", cap = 6 },
      { 45897, 1, "Martillo reforjado de los Reyes Antiguos", cap = 7 },
    },
    pasos = {
      {
        titulo = "Reúne 30 Fragmentos de Val'anyr",
        itemHecho = 45039,
        en = "Fragment of Val'anyr",
        donde = "Jefes de Ulduar 25 (no caen en 10)",
        texto = "Caen de los jefes de Ulduar solo en 25 (no en 10). La probabilidad es baja (más o menos 7-10 %) y sube en modo difícil (15-20 %, Algalon incluido). Según las guías, Yogg-Saron siempre suelta uno. Los reparte el maestro despojador.",
        sub = {
          "Haz Ulduar en 25 cada semana (en 10 no caen).",
          "Intenta los modos difíciles: suben la probabilidad.",
          "Mata a Yogg-Saron: según las guías siempre suelta uno.",
          "Pide al maestro despojador los fragmentos hasta tener 30.",
        },
        items = { { 45038, 30, "Fragmentos de Val'anyr" } },
        auto = {
          { item = { 45038, 30 }, sub = 4 },
        },
        semanal = { raid = "ulduar", tam = 25 },
        historial = 45038,
        necesita = "Fragmentos de Val'anyr",
        anuncio = "Recojo Fragmentos de Val'anyr: si cae alguno, es para mí. Gracias.",
      },
      {
        titulo = "Combina los fragmentos",
        donde = "Tu bolsa",
        texto = "Con los 30 en la bolsa, haz clic derecho en uno: se juntan en Fragmentos destrozados de Val'anyr.",
        sub = {
          "Con los 30 en la bolsa, haz clic derecho en uno.",
          "Comprueba que tienes Fragmentos destrozados de Val'anyr.",
        },
        items = { { 45039, 1, "Fragmentos destrozados de Val'anyr" } },
      },
      {
        titulo = "Acepta «Historia antigua»",
        en = "Ancient History",
        donde = "Tu bolsa: clic derecho en los Fragmentos destrozados",
        texto = "Haz clic derecho en los Fragmentos destrozados de Val'anyr para empezar la misión.",
        sub = {
          "Haz clic derecho en los Fragmentos destrozados de Val'anyr.",
          "Acepta la misión.",
        },
        mision = 13622,
        modo = "aceptar",
      },
      {
        titulo = "Entrega «Historia antigua» en la Consola del Archivum",
        donde = "Ulduar · Antecámara · tras el Consejo de Hierro",
        texto = "Teletranspórtate a la Antecámara de Ulduar, ve hacia las escaleras de Kologarn y gira a la izquierda hacia la Asamblea de Hierro. Venced al Consejo de Hierro y entra en el Archivum: usa la consola. Allí mismo te dan la siguiente misión.",
        sub = {
          "Teletranspórtate a la Antecámara de Ulduar.",
          "Ve hacia las escaleras de Kologarn y gira a la izquierda.",
          "Venced al Consejo de Hierro (Asamblea de Hierro).",
          "Entra en el Archivum y entrega la misión en la consola.",
          "Acepta allí mismo «Val'anyr, Martillo de los Reyes Antiguos».",
        },
        mision = 13622,
        modo = "hecha",
        semanal = { raid = "ulduar", tam = 25 },
      },
      {
        titulo = "«Val'anyr, Martillo de los Reyes Antiguos»: Yogg-Saron",
        donde = "Ulduar 25 · Yogg-Saron con 3 guardianes o menos",
        texto = "Yogg-Saron en 25 con 3 guardianes o menos (con los 4 no vale). En la fase 3, cuando abre la boca y empieza Rugido ensordecedor (2,3 s), usa los Fragmentos liberados de Val'anyr sobre él (20 m; ponlo de foco con /focus). Si llegas tarde no se gastan: 20 s de espera y lo intentas en el siguiente rugido. Si sale el efecto «En las fauces del Dios Antiguo», matadlo y recoge el Martillo reforjado de los Reyes Antiguos (solo tú puedes).",
        sub = {
          "Organiza Yogg-Saron en 25 con 3 guardianes o menos.",
          "Pon a Yogg-Saron de foco (/focus) y prepara los Fragmentos liberados en una barra.",
          "Pasa a la fase 3 matando el Cerebro de Yogg-Saron.",
          "Espera el aviso de que abre la boca y lanza Rugido ensordecedor.",
          "Durante el lanzamiento (2,3 s), usa los Fragmentos liberados sobre él (20 m).",
          "Comprueba que tiene «En las fauces del Dios Antiguo»; si no, repite en el siguiente rugido.",
          "Matad a Yogg-Saron.",
        },
        mision = 13629,
        modo = "hecha",
        itemHecho = 45897,
        items = { { 45896, 1, "Fragmentos liberados de Val'anyr" } },
        auto = {
          { auraEnemigo = { 64184 }, sub = 6 },
        },
        avisos = { { lanza = { 64189 }, mision = 13629, texto = "¡Rugido ensordecedor! Usa los Fragmentos liberados sobre Yogg-Saron" } },
        semanal = { raid = "ulduar", tam = 25 },
        jefe = "yogg",
        combate = "yogg",
        necesita = "Yogg-Saron con 3 guardianes o menos (final de Val'anyr)",
        anuncio = "Hago Val'anyr: Yogg-Saron con 3 guardianes o menos; en la fase 3 lanzo los fragmentos en el Rugido ensordecedor. Gracias.",
      },
      {
        titulo = "Recupera el Martillo reforjado",
        donde = "Botín de Yogg-Saron (solo para ti)",
        texto = "Lo suelta Yogg-Saron solo para ti si los fragmentos entraron en su boca. Si la banda muere, vuelve a usar los fragmentos en el siguiente intento (algunos recomiendan abandonar y volver a coger la misión en la consola).",
        sub = {
          "Abre el botín de Yogg-Saron.",
          "Recoge el Martillo reforjado de los Reyes Antiguos (solo para ti).",
        },
        items = { { 45897, 1, "Martillo reforjado de los Reyes Antiguos" } },
        auto = {
          { item = { 45897, 1 }, sub = 2 },
        },
      },
      {
        titulo = "Entrega el martillo en la Consola del Archivum",
        donde = "Consola del Archivum",
        texto = "Vuelve a la consola y entrega la misión: recibes Val'anyr.",
        sub = {
          "Vuelve a la Consola del Archivum.",
          "Entrega la misión y recoge Val'anyr.",
        },
        mision = 13629,
        modo = "hecha",
        items = { { 46017, 1, "Val'anyr" } },
      },
    },
  },
  {
    id = "vientofurioso", corto = "Viento Furioso", nombre = "Viento Furioso, Espada Bendita del Hijo del Viento", ingles = "Thunderfury, Blessed Blade of the Windseeker",
    final = { 19019 }, clases = {  },
    resumen = "Espada del Núcleo de Magma. A nivel 80 basta un grupo pequeño; lo lento son las fijaciones.",
    receta = {
      { 18563, 1, "Fijación izquierda del Hijo del Viento", cap = 7 },
      { 18564, 1, "Fijación derecha del Hijo del Viento", cap = 7 },
      { 17771, 10, "Barras de elementium", cap = 7 },
      { 19017, 1, "Esencia del Señor del Fuego", cap = 7 },
      { 18562, 10, "Mena de elementium (para las barras)", cap = 5 },
      { 12360, 100, "Barras de arcanita (para las barras)", cap = 5 },
      { 17010, 10, "Núcleos ardientes (para las barras)", cap = 5 },
      { 18567, 30, "Flujos elementales (para las barras)", cap = 5 },
    },
    pasos = {
      {
        titulo = "Consigue una Fijación y habla con el Alto señor Demitrian",
        donde = "Silithus (29.6, 10.6): Alto señor Demitrian",
        texto = "Con al menos una Fijación del Hijo del Viento en la bolsa aparece el Alto señor Demitrian en el norte de Silithus (29, 10). Te da el Recipiente del Renacimiento, que empieza «Examina el recipiente» (Examine the Vessel).",
        sub = {
          "Recoge una Fijación en el Núcleo de Magma (Barón Geddon o Garr).",
          "Vuela al norte de Silithus (29, 10).",
          "Habla con el Alto señor Demitrian y recoge el Recipiente del Renacimiento.",
          "Acepta «Examina el recipiente».",
        },
        mision = 7785,
        modo = "aceptar",
      },
      {
        titulo = "Fijación izquierda del Hijo del Viento",
        donde = "Núcleo de Magma · Barón Geddon",
        texto = "La suelta el Barón Geddon en el Núcleo de Magma.",
        sub = {
          "Entra en el Núcleo de Magma.",
          "Mata al Barón Geddon y recoge la Fijación izquierda.",
        },
        items = { { 18563, 1, "Fijación izquierda" } },
        semanal = { raid = "mc" },
        necesita = "Fijaciones del Hijo del Viento",
      },
      {
        titulo = "Fijación derecha del Hijo del Viento",
        donde = "Núcleo de Magma · Garr",
        texto = "La suelta Garr en el Núcleo de Magma.",
        sub = {
          "En el Núcleo de Magma, mata a Garr.",
          "Recoge la Fijación derecha.",
        },
        items = { { 18564, 1, "Fijación derecha" } },
        semanal = { raid = "mc" },
        necesita = "Fijaciones del Hijo del Viento",
      },
      {
        titulo = "Entrega «Examina el recipiente»",
        donde = "Silithus (29.6, 10.6): Alto señor Demitrian",
        texto = "Vuelve con Demitrian. Después te ofrece «Thunderaan el Hijo del Viento» (Thunderaan the Windseeker).",
        sub = {
          "Vuelve con Demitrian.",
          "Entrega la misión y acepta «Thunderaan el Hijo del Viento».",
        },
        mision = 7785,
        modo = "hecha",
      },
      {
        titulo = "Fabrica 10 Barras de elementium",
        donde = "Minería (Guía goblin del elementium)",
        texto = "Hace falta Minería (receta: Guía goblin del elementium). Materiales para las 10 barras: 10 Menas de elementium (Guarida Alanegra), 100 Barras de arcanita, 10 Núcleos ardientes (Núcleo de Magma) y 30 Flujos elementales.",
        sub = {
          "Consigue 10 Menas de elementium en la Guarida Alanegra.",
          "Reúne 100 Barras de arcanita, 10 Núcleos ardientes y 30 Flujos elementales.",
          "Aprende la receta (Guía goblin del elementium) o busca un minero que la tenga.",
          "Funde las 10 barras.",
        },
        items = { { 17771, 10, "Barras de elementium" } },
        semanal = { raid = "bwl" },
      },
      {
        titulo = "Esencia del Señor del Fuego",
        donde = "Núcleo de Magma · Ragnaros",
        texto = "La suelta Ragnaros, en el Núcleo de Magma, mientras tienes «Thunderaan el Hijo del Viento» en tu registro.",
        sub = {
          "Ten «Thunderaan el Hijo del Viento» en tu registro.",
          "Mata a Ragnaros en el Núcleo de Magma.",
          "Recoge la Esencia del Señor del Fuego.",
        },
        items = { { 19017, 1, "Esencia del Señor del Fuego" } },
        semanal = { raid = "mc" },
      },
      {
        titulo = "Entrega «Thunderaan el Hijo del Viento»",
        donde = "Silithus: Alto señor Demitrian",
        texto = "Lleva a Demitrian las 10 barras, la Esencia del Señor del Fuego y las dos Fijaciones.",
        sub = {
          "Vuelve con Demitrian con las barras, la esencia y las dos Fijaciones.",
          "Entrega la misión.",
        },
        mision = 7786,
        modo = "hecha",
        items = { { 17771, 10, "Barras de elementium" }, { 19017, 1, "Esencia del Señor del Fuego" }, { 18563, 1, "Fijación izquierda" }, { 18564, 1, "Fijación derecha" } },
      },
      {
        titulo = "«¡Álzate, Viento Furioso!»",
        en = "Rise, Thunderfury!",
        donde = "Silithus",
        texto = "Demitrian invoca al Príncipe Thunderaan en Silithus. Derrotadlo y vuelve a hablar con Demitrian para recibir la espada.",
        sub = {
          "Prepárate: Demitrian invoca al Príncipe Thunderaan.",
          "Derrotad al Príncipe Thunderaan.",
          "Habla con Demitrian y recoge Viento Furioso.",
        },
        mision = 7787,
        modo = "hecha",
        items = { { 19019, 1, "Viento Furioso" } },
      },
    },
  },
  {
    id = "sulfuras", corto = "Sulfuras", nombre = "Sulfuras, Mano de Ragnaros", ingles = "Sulfuras, Hand of Ragnaros",
    final = { 17182 }, clases = {  },
    resumen = "Maza del Núcleo de Magma. Hace falta un herrero de 300 y el Ojo de Sulfuras, que es muy raro.",
    receta = {
      { 17203, 8, "Lingotes de Sulfuron (más 1 para el contrato)", cap = 4 },
      { 11371, 20, "Barras de hierro negro", cap = 4 },
      { 12360, 50, "Barras de arcanita", cap = 4 },
      { 7078, 25, "Esencias de fuego", cap = 4 },
      { 11382, 10, "Sangres de la Montaña", cap = 4 },
      { 17011, 10, "Núcleos de lava", cap = 4 },
      { 17010, 10, "Núcleos ardientes", cap = 4 },
      { 17193, 1, "Martillo de Sulfuron", cap = 6 },
      { 17204, 1, "Ojo de Sulfuras", cap = 6 },
    },
    pasos = {
      {
        titulo = "Herrería 300 (o un herrero que te haga el martillo)",
        itemHecho = 17193,
        donde = "Herrería 300",
        texto = "El Martillo de Sulfuron lo fabrica un herrero con 300 de habilidad. Si no eres herrero, busca uno de confianza y dale los materiales.",
        sub = {
          "Sube Herrería a 300 o acuerda con un herrero de confianza.",
        },
        manual = true,
      },
      {
        titulo = "Primer Lingote de Sulfuron",
        itemHecho = 17193,
        donde = "Núcleo de Magma · Golemagg el Incinerador",
        texto = "Lo suelta Golemagg el Incinerador en el Núcleo de Magma.",
        sub = {
          "Entra en el Núcleo de Magma.",
          "Mata a Golemagg el Incinerador y recoge el Lingote de Sulfuron.",
        },
        items = { { 17203, 1, "Lingote de Sulfuron" } },
        semanal = { raid = "mc" },
      },
      {
        titulo = "«Un contrato vinculante»",
        itemHecho = 17193,
        en = "A Binding Contract",
        donde = "Profundidades de Roca Negra · Lokhtos Tratoscuro",
        texto = "Habla con Lokhtos Tratoscuro (Hermandad del Torio, taberna Tragapenas en las Profundidades de Roca Negra) llevando el lingote: lo cambias por un contrato que te da los Planos: Martillo de Sulfuron. Apréndelos.",
        sub = {
          "Ve a las Profundidades de Roca Negra, taberna Tragapenas.",
          "Habla con Lokhtos Tratoscuro con el lingote en la bolsa.",
          "Cambia el lingote por el contrato y completa la misión.",
          "Aprende los Planos: Martillo de Sulfuron.",
        },
        mision = 7604,
        modo = "hecha",
      },
      {
        titulo = "Fabrica el Martillo de Sulfuron",
        donde = "Herrería 300",
        texto = "Materiales: 8 Lingotes de Sulfuron, 20 Barras de hierro negro, 50 Barras de arcanita, 25 Esencias de fuego, 10 Sangres de la Montaña, 10 Núcleos de lava y 10 Núcleos ardientes.",
        sub = {
          "Reúne 8 Lingotes de Sulfuron más (Golemagg).",
          "Reúne 20 Barras de hierro negro, 50 Barras de arcanita y 25 Esencias de fuego.",
          "Reúne 10 Sangres de la Montaña, 10 Núcleos de lava y 10 Núcleos ardientes.",
          "Fabrica el Martillo de Sulfuron.",
        },
        items = { { 17193, 1, "Martillo de Sulfuron" } },
      },
      {
        titulo = "Ojo de Sulfuras",
        donde = "Núcleo de Magma · Ragnaros",
        texto = "Lo suelta Ragnaros. Es muy raro: puede tardar muchas semanas.",
        sub = {
          "Mata a Ragnaros cada semana.",
          "Recoge el Ojo de Sulfuras cuando caiga.",
        },
        items = { { 17204, 1, "Ojo de Sulfuras" } },
        semanal = { raid = "mc" },
        necesita = "Ojo de Sulfuras",
      },
      {
        titulo = "Combina el Ojo con el Martillo",
        donde = "Tu bolsa",
        texto = "Con los dos en la bolsa, haz clic derecho en el Ojo de Sulfuras: obtienes Sulfuras, Mano de Ragnaros.",
        sub = {
          "Ten el Ojo y el Martillo en la bolsa.",
          "Haz clic derecho en el Ojo de Sulfuras.",
        },
        items = { { 17182, 1, "Sulfuras" } },
      },
    },
  },
  {
    id = "gujas", corto = "Gujas de Azzinoth", nombre = "Gujas de guerra de Azzinoth", ingles = "Warglaives of Azzinoth",
    final = { 32837, 32838 }, clases = { "guerrero", "picaro", "dk" },
    resumen = "Las dos gujas de guerra de Illidan. Caen por separado y hay que repetir el Templo Oscuro.",
    finalModo = "todas",
    receta = {
      { 32837, 1, "Guja de guerra de Azzinoth (derecha)" },
      { 32838, 1, "Guja de guerra de Azzinoth (izquierda)" },
    },
    pasos = {
      {
        titulo = "Prepara la banda para Illidan",
        previo = true,
        donde = "El Templo Oscuro · Illidan Tempestira",
        texto = "En 3.3.5 el Templo Oscuro ya no pide sintonización. Llega hasta Illidan Tempestira (último jefe) con tu banda; a nivel 80 se hace con pocos jugadores.",
        sub = {
          "Reúne grupo para el Templo Oscuro.",
          "Llega hasta Illidan Tempestira.",
        },
        manual = true,
        semanal = { raid = "bt" },
        necesita = "Gujas de Azzinoth",
      },
      {
        titulo = "Guja de guerra de Azzinoth (mano derecha)",
        donde = "El Templo Oscuro · Illidan Tempestira",
        texto = "La suelta Illidan Tempestira. La probabilidad es baja: hay que repetir cada semana.",
        sub = {
          "Mata a Illidan cada semana.",
          "Pide la guja de mano derecha si cae.",
        },
        items = { { 32837, 1, "Guja de guerra (mano derecha)" } },
        semanal = { raid = "bt" },
        necesita = "Gujas de Azzinoth",
      },
      {
        titulo = "Guja de guerra de Azzinoth (mano izquierda)",
        donde = "El Templo Oscuro · Illidan Tempestira",
        texto = "También de Illidan, por separado. Necesitas las dos para el par completo.",
        sub = {
          "Sigue matando a Illidan cada semana.",
          "Pide la guja de mano izquierda si cae.",
        },
        items = { { 32838, 1, "Guja de guerra (mano izquierda)" } },
        semanal = { raid = "bt" },
        necesita = "Gujas de Azzinoth",
      },
    },
  },
  {
    id = "thoridal", corto = "Thori'dal", nombre = "Thori'dal, la Furia de las Estrellas", ingles = "Thori'dal, the Stars' Fury",
    final = { 34334 }, clases = { "cazador", "guerrero", "picaro" },
    resumen = "El arco de Kil'jaeden, en la Meseta de La Fuente del Sol.",
    receta = {
      { 34334, 1, "Thori'dal, la Furia de las Estrellas" },
    },
    pasos = {
      {
        titulo = "Llega hasta Kil'jaeden",
        previo = true,
        donde = "Meseta de La Fuente del Sol · Kil'jaeden",
        texto = "Último jefe de la Meseta de La Fuente del Sol. A nivel 80 se hace con un grupo pequeño.",
        sub = {
          "Reúne grupo para la Meseta de La Fuente del Sol.",
          "Llega hasta Kil'jaeden.",
        },
        manual = true,
        semanal = { raid = "swp" },
        necesita = "Thori'dal",
      },
      {
        titulo = "Thori'dal, la Furia de las Estrellas",
        donde = "Meseta de La Fuente del Sol · Kil'jaeden",
        texto = "La suelta Kil'jaeden con baja probabilidad. Repite cada semana.",
        sub = {
          "Mata a Kil'jaeden cada semana.",
          "Pide Thori'dal si cae.",
        },
        items = { { 34334, 1, "Thori'dal" } },
        semanal = { raid = "swp" },
        necesita = "Thori'dal",
      },
    },
  },
  {
    id = "atiesh", noDisponible = true, corto = "Atiesh", nombre = "Atiesh, Gran Bastón del Guardián", ingles = "Atiesh, Greatstaff of the Guardian",
    final = { 22589, 22630, 22631, 22632 }, clases = { "mago", "brujo", "sacerdote", "druida" },
    resumen = "El bastón de Medivh. En 3.3.5 no se puede conseguir: solo si tu servidor activa la Naxxramas antigua.",
    receta = {
      { 22726, 40, "Astillas de Atiesh", cap = 2 }, { 22733, 1, "Cabeza de bastón de Atiesh", cap = 5 }, { 22734, 1, "Base de Atiesh", cap = 5 },
    },
    pasos = {
      {
        titulo = "Reúne 40 Astillas de Atiesh",
        donde = "Naxxramas antigua (nivel 60)",
        texto = "Caían de los jefes de la Naxxramas antigua (la de nivel 60). Esa versión se quitó en Wrath, así que normalmente no caen.",
        sub = {
          "Comprueba si tu servidor tiene la Naxxramas antigua activa.",
          "Mata a sus jefes y recoge Astillas hasta tener 40.",
        },
        items = { { 22726, 40, "Astillas de Atiesh" } },
      },
      {
        titulo = "Forma el Marco de Atiesh",
        donde = "Tu bolsa",
        texto = "Con las astillas en la bolsa se forma el Marco de Atiesh, que empieza la misión «Marco de Atiesh».",
        sub = {
          "Con las 40 astillas, forma el Marco de Atiesh.",
          "Haz clic en el Marco para empezar la misión.",
        },
        items = { { 22727, 1, "Marco de Atiesh" } },
      },
      {
        titulo = "Entrega «Marco de Atiesh» a Anacronos",
        donde = "Cavernas del Tiempo · Anacronos",
        texto = "Anacronos está en las Cavernas del Tiempo (Tanaris). Necesitas al menos reputación Neutral con la Prole de Nozdormu.",
        sub = {
          "Sube la Prole de Nozdormu al menos a Neutral.",
          "Ve a las Cavernas del Tiempo y entrega la misión a Anacronos.",
          "Acepta «Atiesh, el Gran Bastón Mancillado».",
        },
        mision = 9250,
        modo = "hecha",
      },
      {
        titulo = "Cabeza de bastón y Base de Atiesh",
        donde = "Naxxramas antigua · Kel'Thuzad  y  Templo de Ahn'Qiraj · C'Thun",
        texto = "La Cabeza la suelta Kel'Thuzad (Naxxramas antigua) y la Base, C'Thun (Templo de Ahn'Qiraj).",
        sub = {
          "Mata a Kel'Thuzad y recoge la Cabeza de bastón.",
          "Mata a C'Thun y recoge la Base de Atiesh.",
        },
        items = { { 22733, 1, "Cabeza de bastón de Atiesh" }, { 22734, 1, "Base de Atiesh" } },
      },
      {
        titulo = "Entrega «Atiesh, el Gran Bastón Mancillado»",
        donde = "Cavernas del Tiempo · Anacronos",
        texto = "Lleva la Cabeza y la Base a Anacronos. Te da el bastón corrupto y la misión final.",
        sub = {
          "Lleva la Cabeza y la Base a Anacronos.",
          "Entrega la misión y acepta la siguiente.",
        },
        mision = 9251,
        modo = "hecha",
      },
      {
        titulo = "Purifica el bastón en Stratholme",
        donde = "Stratholme, lado vivo · Calle del Festival",
        texto = "Ve a Stratholme (lado vivo, Calle del Festival) con la Llave de la ciudad y usa el bastón sobre el suelo consagrado. Aparece Atiesh, Mano de Sargeras: un guerrero protección para desarmarlo y alguien que quite maldiciones ayudan. Vuelve con Anacronos y entrega la misión.",
        sub = {
          "Consigue la Llave de la ciudad para Stratholme.",
          "Ve al lado vivo, Calle del Festival, al suelo consagrado.",
          "Usa el bastón y derrota a Atiesh, Mano de Sargeras (desarmar y quitar maldiciones ayuda).",
          "Vuelve con Anacronos y entrega la misión.",
        },
        mision = 9271,
        modo = "hecha",
      },
    },
  },
}

W.encuentros = {
  panzachancro = {
    fuente = "Wowhead",
    clave = "Carrera de daño con enfurecimiento a los 5 minutos. La sangre cae al matarlo, así que solo hace falta ganar.",
    poderes = {
      { 69279, "Gas Spore", "Cada 30 s se pega a 3 jugadores y explota a los 12 s: juntaos a 8 m para ganar Inoculado." },
      { 69195, "Pungent Blight", "Tras 3 inhalaciones, golpe de sombras a toda la banda. Con Inoculado duele mucho menos." },
      { 72219, "Gastric Bloat", "Se acumula en el tanque; a 10 explota. Los tanques se cambian a 9." },
      { 72272, "Vile Gas", "Daña a quien esté a 8 m del afectado: los de distancia, separados." },
    },
  },
  caraputrea = {
    fuente = "Wowhead",
    clave = "Las infecciones salen cada vez más rápido: matadlo pronto. La sangre cae al matarlo.",
    poderes = {
      { 69674, "Mutated Infection", "Al curarla o a los 12 s sale un moco pequeño que persigue al infectado." },
      { 69558, "Unstable Ooze", "El moco grande gana una carga por cada moco pequeño; con 5 y uno más, explota." },
      { 69508, "Slime Spray", "Cono de 5 s: los cuerpo a cuerpo lo esquivan pasando por debajo del jefe." },
      { 69789, "Ooze Flood", "Inunda un cuarto de la sala tras 5 s de aviso." },
    },
  },
  putricidio = {
    fuente = "Wowhead",
    clave = "Fases 1 y 2 (hasta el 35 %): moco volátil y nube de gas alternos cada 40 s. La infusión se hace en esas fases, antes del 35 %.",
    poderes = {
      { 70311, "Mutated Transformation", "Bebe la poción de la mesa para ser la Abominación." },
      { 70360, "Eat Ooze", "Comes un charco y ganas 4 de energía. Para la infusión hacen falta 100." },
      { 70539, "Regurgitated Ooze", "Frena 20 s al moco o a la nube. Úsalo en el 2.º moco rojo." },
      { 70351, "Unstable Experiment", "La nube de gas (moco rojo): persigue a alguien y daña a toda la banda si lo alcanza." },
      { 72840, "Volatile Experiment", "El moco volátil: se pega a alguien y explota al llegar." },
    },
  },
  lanathel = {
    fuente = "Wowhead",
    clave = "Primer mordisco a los 15 s (al jugador con más amenaza que no es tanque) y luego cada minuto. Enfurece a los 5:30.",
    poderes = {
      { 70821, "Blood Mirror", "Une a un jugador con el tanque. Para la infusión, ese jugador tienes que ser tú." },
      { 70946, "Vampiric Bite", "Te convierte en vampiro. Después, cada vampiro elige a quién muerde." },
      { 70877, "Frenzied Bloodthirst", "Cada minuto tienes 10 s para morder o pierdes el control." },
      { 71340, "Pact of the Darkfallen", "Une a 3 jugadores: juntaos a menos de 5 m para romperlo." },
      { 71772, "Bloodbolt Whirl", "Fase aérea: rayos a media banda. Defensivos." },
    },
  },
  sindragosa = {
    fuente = "Wowhead",
    clave = "Aliento de escarcha cada 20 s al de delante. Lleva resistencia a la Escarcha (Wowhead pide al menos 255 a la banda; para la infusión, unos 300).",
    poderes = {
      { 69649, "Frost Breath", "Cono frontal: los 4 que recibes cuentan para la infusión." },
      { 70117, "Icy Grip", "Os atrae a todos y luego lanza Blistering Cold: corre a más de 25 m." },
      { 70126, "Frost Beacon", "Marca a quien se va a congelar en una tumba de hielo." },
      { 69845, "Frost Bomb", "Fase aérea: escóndete detrás de una tumba." },
      { 70127, "Mystic Buffet", "Desde el 35 %, se acumula cada 6 s: escóndete tras una tumba." },
    },
  },
  yogg = {
    fuente = "Warcraft Wiki",
    clave = "Fase 1 con Sara, fase 2 con tentáculos y cerebro, fase 3 desde el 30 %. El Rugido ensordecedor solo sale en 25 con 3 guardianes o menos, más o menos cada minuto.",
    poderes = {
      { 64189, "Deafening Roar", "Cuando abre la boca (sale un aviso), lanza los fragmentos durante el rugido. Silencia 4 s." },
      { 64163, "Lunatic Gaze", "Fase 3: no lo mires, te quita cordura cada segundo." },
      { 64465, "Shadow Beacon", "Marca a un guardián inmortal: alejadlo más de 20 m de Yogg-Saron." },
      { 63830, "Malady of the Mind", "Fase 2: te asusta y salta a quien tengas cerca." },
    },
  },
}
