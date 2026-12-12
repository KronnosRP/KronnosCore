local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")

vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP", "vrp_wardrobe")

-- Lista de uniformes
local uniformes = {
    -- PMERJ
    ['AlunoPMERJ'] = {
        nome = "Aluno PMERJ",
        grupo = "POLICIAPMERJ",
        skin = '{"1":[0,0,0],"2":[14,0,0],"3":[0,0,0],"4":[66,0,2],"5":[0,0,0],"6":[46,0,2],"7":[53,0,2],"8":[15,0,2],"9":[0,0,0],"10":[0,0,0],"11":[197,0,2],"0":[0,0,0],"p1":[-1,0],"modelhash":1885233650,"p0":[-1,0],"p2":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['SoldadoPMERJ'] = {
        nome = "Soldado PMERJ",
        grupo = "POLICIAPMERJ",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[0,0,0],"4":[66,0,2],"5":[0,0,0],"6":[46,0,2],"7":[53,0,2],"8":[15,0,2],"9":[0,0,0],"10":[0,0,0],"11":[129,1,2],"0":[0,0,0],"p1":[-1,0],"modelhash":1885233650,"p0":[10,0],"p2":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['CaboPMERJ'] = {
        nome = "Cabo PMERJ",
        grupo = "POLICIAPMERJ",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[0,0,0],"4":[66,0,2],"5":[0,0,0],"6":[46,0,2],"7":[53,0,2],"8":[15,0,2],"9":[0,0,0],"10":[0,0,0],"11":[129,2,2],"0":[0,0,0],"p1":[-1,0],"modelhash":1885233650,"p0":[10,0],"p2":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['TerceiroSargentoPMERJ'] = {
        nome = "Terceiro Sargento PMERJ",
        grupo = "POLICIAPMERJ",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[0,0,0],"4":[66,0,2],"5":[0,0,0],"6":[46,0,2],"7":[58,0,2],"8":[15,0,2],"9":[0,0,0],"10":[0,0,0],"11":[129,3,2],"0":[0,0,0],"p1":[-1,0],"modelhash":1885233650,"p0":[10,0],"p2":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['SegundoSargentoPMERJ'] = {
        nome = "Segundo Sargento PMERJ",
        grupo = "POLICIAPMERJ",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[0,0,0],"4":[66,0,2],"5":[0,0,0],"6":[46,0,2],"7":[56,0,2],"8":[15,0,2],"9":[0,0,0],"10":[0,0,0],"11":[129,4,2],"0":[0,0,0],"p1":[-1,0],"modelhash":1885233650,"p0":[10,0],"p2":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['PrimeiroSargentoPMERJ'] = {
        nome = "Primeiro Sargento PMERJ",
        grupo = "POLICIAPMERJ",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[34,0,2],"4":[66,0,2],"5":[0,0,0],"6":[46,0,2],"7":[53,1,2],"8":[15,0,2],"9":[0,0,0],"10":[0,0,0],"11":[129,5,2],"0":[0,0,0],"p1":[-1,0],"modelhash":1885233650,"p0":[10,0],"p2":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['SubTenentePMERJ'] = {
        nome = "SubTenente PMERJ",
        grupo = "POLICIAPMERJ",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[34,0,2],"4":[66,0,2],"5":[0,0,0],"6":[46,0,2],"7":[53,1,2],"8":[15,0,2],"9":[0,0,0],"10":[0,0,0],"11":[163,0,2],"0":[0,0,0],"p1":[-1,0],"modelhash":1885233650,"p0":[-1,0],"p2":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['SegundoTenentePMERJ'] = {
        nome = "Segundo Tenente PMERJ",
        grupo = "POLICIAPMERJ",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[34,0,2],"4":[105,0,2],"5":[0,0,0],"6":[10,0,2],"7":[54,0,2],"8":[15,0,2],"9":[0,0,0],"10":[0,0,0],"11":[163,3,2],"0":[0,0,0],"p1":[-1,0],"modelhash":1885233650,"p0":[140,0],"p2":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['PrimeiroTenentePMERJ'] = {
        nome = "Primeiro Tenente PMERJ",
        grupo = "POLICIAPMERJ",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[34,0,2],"4":[105,0,2],"5":[0,0,0],"6":[10,0,2],"7":[82,0,2],"8":[15,0,2],"9":[0,0,0],"10":[0,0,0],"11":[163,4,2],"0":[0,0,0],"p1":[-1,0],"modelhash":1885233650,"p0":[140,0],"p2":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['CapitaoPMERJ'] = {
        nome = "Capitão PMERJ",
        grupo = "POLICIAPMERJ",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[34,0,2],"4":[105,0,2],"5":[0,0,0],"6":[10,0,2],"7":[58,0,2],"8":[15,0,2],"9":[0,0,0],"10":[0,0,0],"11":[163,5,2],"0":[0,0,0],"p1":[-1,0],"modelhash":1885233650,"p0":[37,0],"p2":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['MajorPMERJ'] = {
        nome = "Major PMERJ",
        grupo = "POLICIAPMERJ",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[34,0,2],"4":[105,0,2],"5":[0,0,0],"6":[10,0,2],"7":[43,0,2],"8":[15,0,2],"9":[0,0,0],"10":[0,0,0],"11":[163,6,2],"0":[0,0,0],"p1":[-1,0],"modelhash":1885233650,"p0":[122,1],"p2":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['TenenteCoronelPMERJ'] = {
        nome = "Tenente Coronel PMERJ",
        grupo = "POLICIAPMERJ",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[34,0,2],"4":[66,0,2],"5":[0,0,0],"6":[57,0,2],"7":[54,0,2],"8":[15,0,2],"9":[41,5,2],"10":[0,0,0],"11":[130,11,2],"0":[0,0,0],"p1":[-1,0],"modelhash":1885233650,"p0":[140,0],"p2":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['CoronelPMERJ'] = {
        nome = "Coronel PMERJ",
        grupo = "POLICIAPMERJ",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[211,0,2],"4":[66,0,2],"5":[0,0,0],"6":[57,0,2],"7":[58,0,2],"8":[15,0,2],"9":[41,6,2],"10":[0,0,0],"11":[130,12,2],"0":[0,0,0],"p1":[-1,0],"modelhash":1885233650,"p0":[140,0],"p2":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['ComandoPMERJ'] = {
        nome = "Comando PMERJ",
        grupo = "POLICIAPMERJ",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[211,0,2],"4":[177,0,2],"5":[0,0,0],"6":[57,0,2],"7":[67,4,2],"8":[96,0,2],"9":[0,0,2],"10":[0,0,0],"11":[127,0,2],"0":[0,0,0],"p1":[-1,0],"modelhash":1885233650,"p0":[122,3],"p2":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['PilotoGam'] = {
        nome = "Piloto GAM",
        grupo = "POLICIAPMERJ",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[211,0,2],"4":[94,0,2],"5":[0,0,0],"6":[57,0,2],"7":[60,1,2],"8":[15,0,2],"9":[0,0,2],"10":[0,0,0],"11":[139,0,2],"0":[0,0,0],"p1":[-1,0],"modelhash":1885233650,"p0":[56,0],"p2":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['Corregedoria'] = {
        nome = "Corregedoria",
        grupo = "POLICIAPMERJ",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[0,0,2],"4":[88,0,2],"5":[0,0,0],"6":[57,0,2],"7":[52,0,2],"8":[15,0,2],"9":[0,0,2],"10":[0,0,0],"11":[133,0,2],"0":[0,0,0],"p1":[3,0],"modelhash":1885233650,"p0":[-1,0],"p2":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    
    -- POLÍCIA FEDERAL
    ['AlunoPF'] = {
        nome = "Aluno PF",
        grupo = "POLICIAFEDERAL",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[0,0,2],"4":[87,0,2],"5":[0,0,2],"6":[57,0,2],"7":[0,0,2],"8":[15,0,2],"9":[35,0,2],"10":[0,0,2],"11":[48,16,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['Agente.Cl5'] = {
        nome = "Agente Classe 5",
        grupo = "POLICIAFEDERAL",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[0,0,2],"4":[87,0,2],"5":[0,0,2],"6":[57,0,2],"7":[50,0,2],"8":[15,0,2],"9":[35,0,2],"10":[0,0,2],"11":[148,0,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[67,2]}',
        modelo = "mp_m_freemode_01"
    },
    ['Agente.Cl4'] = {
        nome = "Agente Classe 4",
        grupo = "POLICIAFEDERAL",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[0,0,2],"4":[87,0,2],"5":[0,0,2],"6":[57,0,2],"7":[50,0,2],"8":[15,0,2],"9":[35,0,2],"10":[0,0,2],"11":[148,0,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[67,2]}',
        modelo = "mp_m_freemode_01"
    },
    ['Agente.Cl3'] = {
        nome = "Agente Classe 3",
        grupo = "POLICIAFEDERAL",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[0,0,2],"4":[87,0,2],"5":[0,0,2],"6":[57,0,2],"7":[50,0,2],"8":[15,0,2],"9":[35,0,2],"10":[0,0,2],"11":[148,0,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[67,2]}',
        modelo = "mp_m_freemode_01"
    },
    ['Agente.Cl2'] = {
        nome = "Agente Classe 2",
        grupo = "POLICIAFEDERAL",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[0,0,2],"4":[87,0,2],"5":[0,0,2],"6":[57,0,2],"7":[50,0,2],"8":[15,0,2],"9":[35,0,2],"10":[0,0,2],"11":[148,0,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[67,2]}',
        modelo = "mp_m_freemode_01"
    },
    ['Agente.Cl1'] = {
        nome = "Agente Classe 1",
        grupo = "POLICIAFEDERAL",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[0,0,2],"4":[87,0,2],"5":[0,0,2],"6":[57,0,2],"7":[50,0,2],"8":[15,0,2],"9":[35,0,2],"10":[0,0,2],"11":[148,0,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[67,2]}',
        modelo = "mp_m_freemode_01"
    },
    ['InspetorPF'] = {
        nome = "Inspetor PF",
        grupo = "POLICIAFEDERAL",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[0,0,2],"4":[87,0,2],"5":[0,0,2],"6":[92,0,2],"7":[51,0,2],"8":[15,0,2],"9":[35,0,2],"10":[0,0,2],"11":[149,0,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['EscrivaoPF'] = {
        nome = "Escrivão PF",
        grupo = "POLICIAFEDERAL",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[0,0,2],"4":[87,0,2],"5":[0,0,2],"6":[92,0,2],"7":[51,0,2],"8":[15,0,2],"9":[35,0,2],"10":[0,0,2],"11":[149,0,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['PeritoPF'] = {
        nome = "Perito PF",
        grupo = "POLICIAFEDERAL",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[0,0,2],"4":[87,0,2],"5":[0,0,2],"6":[92,0,2],"7":[63,0,2],"8":[15,0,2],"9":[35,0,2],"10":[0,0,2],"11":[149,0,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[114,20]}',
        modelo = "mp_m_freemode_01"
    },
    ['DelegadoADJ.PF'] = {
        nome = "Delegado Adjunto PF",
        grupo = "POLICIAFEDERAL",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[0,0,2],"4":[87,0,2],"5":[0,0,2],"6":[92,1,2],"7":[46,0,2],"8":[15,0,2],"9":[35,0,2],"10":[0,0,2],"11":[149,0,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['DelegadoPF'] = {
        nome = "Delegado PF",
        grupo = "POLICIAFEDERAL",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[0,0,2],"4":[87,0,2],"5":[0,0,2],"6":[92,1,2],"7":[46,0,2],"8":[15,0,2],"9":[35,0,2],"10":[84,0,2],"11":[149,0,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['ComandoGeralPF'] = {
        nome = "Comando Geral PF",
        grupo = "POLICIAFEDERAL",
        skin = '{"1":[68,0,2],"2":[14,0,0],"3":[0,0,2],"4":[87,0,2],"5":[0,0,2],"6":[92,1,2],"7":[46,0,2],"8":[15,0,2],"9":[0,0,2],"10":[84,0,2],"11":[228,0,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[4,0],"p0":[23,3]}',
        modelo = "mp_m_freemode_01"
    },
    
    -- POLÍCIA CIVIL
    ['Recruta'] = {
        nome = "Recruta PC",
        grupo = "POLICIACIVIL",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[0,0,2],"4":[87,0,2],"5":[0,0,2],"6":[59,0,2],"7":[0,0,2],"8":[15,0,2],"9":[0,0,2],"10":[0,0,2],"11":[145,0,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['Agente'] = {
        nome = "Agente PC",
        grupo = "POLICIACIVIL",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[0,0,2],"4":[87,0,2],"5":[0,0,2],"6":[59,0,2],"7":[48,0,2],"8":[15,0,2],"9":[0,0,2],"10":[0,0,2],"11":[145,0,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['Investigador'] = {
        nome = "Investigador PC",
        grupo = "POLICIACIVIL",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[0,0,2],"4":[87,0,2],"5":[0,0,2],"6":[59,0,2],"7":[48,0,2],"8":[15,0,2],"9":[0,0,2],"10":[0,0,2],"11":[145,1,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['Escrivao'] = {
        nome = "Escrivão PC",
        grupo = "POLICIACIVIL",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[0,0,2],"4":[87,0,2],"5":[0,0,2],"6":[59,0,2],"7":[51,0,2],"8":[15,0,2],"9":[0,0,2],"10":[0,0,2],"11":[146,1,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['Perito'] = {
        nome = "Perito PC",
        grupo = "POLICIACIVIL",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[94,0,2],"4":[87,0,2],"5":[0,0,2],"6":[59,0,2],"7":[51,0,2],"8":[11,2,2],"9":[0,0,2],"10":[0,0,2],"11":[147,0,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['Core'] = {
        nome = "Core PC",
        grupo = "POLICIACIVIL",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[41,0,2],"4":[89,0,2],"5":[0,0,2],"6":[94,4,2],"7":[51,0,2],"8":[15,0,2],"9":[0,0,2],"10":[0,0,2],"11":[168,0,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[114,21]}',
        modelo = "mp_m_freemode_01"
    },
    ['Delegado'] = {
        nome = "Delegado PC",
        grupo = "POLICIACIVIL",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[41,0,2],"4":[93,1,2],"5":[0,0,2],"6":[94,4,2],"7":[51,0,2],"8":[15,0,2],"9":[0,0,2],"10":[0,0,2],"11":[167,0,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[152,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['SubComandanteCore'] = {
        nome = "Sub Comandante Core",
        grupo = "POLICIACIVIL",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[41,0,2],"4":[94,0,2],"5":[0,0,2],"6":[94,4,2],"7":[51,0,2],"8":[15,0,2],"9":[0,0,2],"10":[0,0,2],"11":[180,0,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[14,6]}',
        modelo = "mp_m_freemode_01"
    },
    ['ComandanteCore'] = {
        nome = "Comandante Core",
        grupo = "POLICIACIVIL",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[41,0,2],"4":[94,0,2],"5":[0,0,2],"6":[94,4,2],"7":[51,0,2],"8":[15,0,2],"9":[27,0,2],"10":[84,0,2],"11":[180,0,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[14,6]}',
        modelo = "mp_m_freemode_01"
    },
    ['DelegadoGeral'] = {
        nome = "Delegado Geral",
        grupo = "POLICIACIVIL",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[41,0,2],"4":[94,2,2],"5":[0,0,2],"6":[94,4,2],"7":[51,0,2],"8":[15,0,2],"9":[0,0,2],"10":[84,0,2],"11":[167,0,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[12,0]}',
        modelo = "mp_m_freemode_01"
    },
    
    -- BOPE
    ['RecrutaBope'] = {
        nome = "Recruta BOPE",
        grupo = "POLICIABOPE",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[41,0,2],"4":[94,2,2],"5":[0,0,2],"6":[94,4,2],"7":[0,0,2],"8":[15,0,2],"9":[0,0,2],"10":[0,0,2],"11":[166,0,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['SoldadoBope'] = {
        nome = "Soldado BOPE",
        grupo = "POLICIABOPE",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[41,0,2],"4":[94,2,2],"5":[0,0,2],"6":[94,4,2],"7":[42,0,2],"8":[15,0,2],"9":[0,0,2],"10":[0,0,2],"11":[166,0,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[37,1]}',
        modelo = "mp_m_freemode_01"
    },
    ['CaboBope'] = {
        nome = "Cabo BOPE",
        grupo = "POLICIABOPE",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[41,0,2],"4":[94,2,2],"5":[0,0,2],"6":[94,4,2],"7":[42,0,2],"8":[15,0,2],"9":[22,0,2],"10":[0,0,2],"11":[166,0,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[37,1]}',
        modelo = "mp_m_freemode_01"
    },
    ['SargentoBope'] = {
        nome = "Sargento BOPE",
        grupo = "POLICIABOPE",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[39,0,2],"4":[94,2,2],"5":[0,0,2],"6":[94,4,2],"7":[50,0,2],"8":[15,0,2],"9":[22,0,2],"10":[0,0,2],"11":[165,0,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[37,1]}',
        modelo = "mp_m_freemode_01"
    },
    ['TenenteBope'] = {
        nome = "Tenente BOPE",
        grupo = "POLICIABOPE",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[39,0,2],"4":[94,2,2],"5":[0,0,2],"6":[94,4,2],"7":[50,0,2],"8":[15,0,2],"9":[22,0,2],"10":[0,0,2],"11":[164,8,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[37,1]}',
        modelo = "mp_m_freemode_01"
    },
    ['CapitaoBope'] = {
        nome = "Capitão BOPE",
        grupo = "POLICIABOPE",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[39,0,2],"4":[94,2,2],"5":[0,0,2],"6":[94,4,2],"7":[50,1,2],"8":[15,0,2],"9":[22,0,2],"10":[0,0,2],"11":[164,9,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[37,1]}',
        modelo = "mp_m_freemode_01"
    },
    ['MajorBope'] = {
        nome = "Major BOPE",
        grupo = "POLICIABOPE",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[39,0,2],"4":[94,2,2],"5":[0,0,2],"6":[112,0,2],"7":[51,0,2],"8":[15,0,2],"9":[22,0,2],"10":[0,0,2],"11":[164,11,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[37,1]}',
        modelo = "mp_m_freemode_01"
    },
    ['Ten.CoronelBope'] = {
        nome = "Ten. Coronel BOPE",
        grupo = "POLICIABOPE",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[39,0,2],"4":[94,2,2],"5":[0,0,2],"6":[112,0,2],"7":[51,0,2],"8":[15,0,2],"9":[22,0,2],"10":[0,0,2],"11":[164,12,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[-1,0],"p0":[37,1]}',
        modelo = "mp_m_freemode_01"
    },
    ['CoronelBope'] = {
        nome = "Coronel BOPE",
        grupo = "POLICIABOPE",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[37,0,2],"4":[94,2,2],"5":[0,0,2],"6":[112,0,2],"7":[51,0,2],"8":[15,0,2],"9":[0,0,2],"10":[0,0,2],"11":[164,13,2],"0":[0,0,0],"modelhash":1885233650,"p2":[-1,0],"p1":[5,1],"p0":[37,1]}',
        modelo = "mp_m_freemode_01"
    },
    
    -- EXÉRCITO
    ['Soldado'] = {
        nome = "Soldado Exército",
        grupo = "POLICIAEXERCITO",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[34,0,2],"4":[72,0,2],"5":[0,0,2],"6":[112,1,2],"7":[0,0,2],"8":[15,0,2],"9":[0,0,2],"10":[0,0,2],"11":[135,0,2],"0":[0,0,0],"p2":[-1,0],"p1":[5,1],"modelhash":1885233650,"p0":[188,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['Cabo'] = {
        nome = "Cabo Exército",
        grupo = "POLICIAEXERCITO",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[34,0,2],"4":[72,0,2],"5":[0,0,2],"6":[112,1,2],"7":[1,0,2],"8":[15,0,2],"9":[0,0,2],"10":[0,0,2],"11":[135,0,2],"0":[0,0,0],"p2":[-1,0],"p1":[5,1],"modelhash":1885233650,"p0":[188,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['TerceiroSargento'] = {
        nome = "Terceiro Sargento",
        grupo = "POLICIAEXERCITO",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[34,0,2],"4":[72,0,2],"5":[0,0,2],"6":[112,1,2],"7":[51,0,2],"8":[44,0,2],"9":[0,0,2],"10":[0,0,2],"11":[136,0,2],"0":[0,0,0],"p2":[-1,0],"p1":[5,1],"modelhash":1885233650,"p0":[188,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['SegundoSargento'] = {
        nome = "Segundo Sargento",
        grupo = "POLICIAEXERCITO",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[34,0,2],"4":[72,0,2],"5":[0,0,2],"6":[112,1,2],"7":[51,0,2],"8":[44,0,2],"9":[0,0,2],"10":[0,0,2],"11":[136,0,2],"0":[0,0,0],"p2":[-1,0],"p1":[5,1],"modelhash":1885233650,"p0":[114,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['PrimeiroSargento'] = {
        nome = "Primeiro Sargento",
        grupo = "POLICIAEXERCITO",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[34,0,2],"4":[72,0,2],"5":[0,0,2],"6":[112,1,2],"7":[51,0,2],"8":[44,0,2],"9":[0,0,2],"10":[0,0,2],"11":[136,0,2],"0":[0,0,0],"p2":[-1,0],"p1":[5,1],"modelhash":1885233650,"p0":[121,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['SubTenente'] = {
        nome = "SubTenente Exército",
        grupo = "POLICIAEXERCITO",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[34,0,2],"4":[72,0,2],"5":[0,0,2],"6":[112,1,2],"7":[51,0,2],"8":[44,0,2],"9":[0,0,2],"10":[0,0,2],"11":[136,0,2],"0":[0,0,0],"p2":[-1,0],"p1":[5,1],"modelhash":1885233650,"p0":[37,2]}',
        modelo = "mp_m_freemode_01"
    },
    
    -- PRF
    ['Clase1.PRF'] = {
        nome = "Classe 1 PRF",
        grupo = "POLICIAPRF",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[34,0,2],"4":[76,0,2],"5":[0,0,2],"6":[92,1,2],"7":[0,0,2],"8":[15,0,2],"9":[0,0,2],"10":[0,0,2],"11":[151,0,2],"0":[0,0,0],"p2":[-1,0],"p0":[-1,0],"modelhash":1885233650,"p1":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['Clase2.PRF'] = {
        nome = "Classe 2 PRF",
        grupo = "POLICIAPRF",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[34,0,2],"4":[76,0,2],"5":[0,0,2],"6":[92,1,2],"7":[0,0,2],"8":[15,0,2],"9":[0,0,2],"10":[0,0,2],"11":[151,0,2],"0":[0,0,0],"p2":[-1,0],"p0":[-1,0],"modelhash":1885233650,"p1":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['Clase3.PRF'] = {
        nome = "Classe 3 PRF",
        grupo = "POLICIAPRF",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[34,0,2],"4":[76,0,2],"5":[0,0,2],"6":[92,1,2],"7":[0,0,2],"8":[15,0,2],"9":[0,0,2],"10":[0,0,2],"11":[151,0,2],"0":[0,0,0],"p2":[-1,0],"p0":[-1,0],"modelhash":1885233650,"p1":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['Agente.especialPRF'] = {
        nome = "Agente Especial PRF",
        grupo = "POLICIAPRF",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[37,0,2],"4":[76,0,2],"5":[0,0,2],"6":[92,1,2],"7":[1,0,2],"8":[15,0,2],"9":[0,0,2],"10":[0,0,2],"11":[152,0,2],"0":[0,0,0],"p2":[-1,0],"p0":[10,2],"modelhash":1885233650,"p1":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    ['InspetorPRF'] = {
        nome = "Inspetor PRF",
        grupo = "POLICIAPRF",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[37,0,2],"4":[84,0,2],"5":[0,0,2],"6":[56,0,2],"7":[1,0,2],"8":[15,0,2],"9":[0,0,2],"10":[0,0,2],"11":[152,0,2],"0":[0,0,0],"p2":[-1,0],"p0":[10,2],"modelhash":1885233650,"p1":[-1,0]}',
        modelo = "mp_m_freemode_01"
    },
    
    -- BOMBEIROS
    ['SocorristaBombeiros'] = {
        nome = "Socorrista Bombeiros",
        grupo = "BOMBEIRO",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[34,0,2],"4":[76,0,2],"5":[0,0,2],"6":[56,0,2],"7":[0,0,2],"8":[15,0,2],"9":[0,0,2],"10":[0,0,2],"11":[177,0,2],"p2":[-1,0],"p1":[-1,0],"p0":[-1,0],"0":[0,0,0],"modelhash":1885233650}',
        modelo = "mp_m_freemode_01"
    },
    ['SubTenenteBombeiros'] = {
        nome = "SubTenente Bombeiros",
        grupo = "BOMBEIRO",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[34,0,2],"4":[76,0,2],"5":[0,0,2],"6":[56,0,2],"7":[0,0,2],"8":[15,0,2],"9":[0,0,2],"10":[0,0,2],"11":[119,0,2],"p2":[-1,0],"p1":[-1,0],"p0":[-1,0],"0":[0,0,0],"modelhash":1885233650}',
        modelo = "mp_m_freemode_01"
    },
    ['TenenteBombeiros'] = {
        nome = "Tenente Bombeiros",
        grupo = "BOMBEIRO",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[34,0,2],"4":[76,0,2],"5":[0,0,2],"6":[56,0,2],"7":[0,0,2],"8":[15,0,2],"9":[0,0,2],"10":[0,0,2],"11":[120,0,2],"p2":[-1,0],"p1":[-1,0],"p0":[-1,0],"0":[0,0,0],"modelhash":1885233650}',
        modelo = "mp_m_freemode_01"
    },
    
    -- HOSPITAL
    ['Socorrista'] = {
        nome = "Socorrista Hospital",
        grupo = "HOSPITAL",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[92,0,2],"4":[11,0,2],"5":[0,0,2],"6":[120,0,2],"7":[174,0,2],"8":[15,0,2],"9":[-1,0,2],"10":[0,0,2],"11":[155,0,2],"p2":[-1,0],"p1":[-1,0],"p0":[-1,0],"0":[0,0,0],"modelhash":1885233650}',
        modelo = "mp_m_freemode_01"
    },
    ['Enfermeiro'] = {
        nome = "Enfermeiro",
        grupo = "HOSPITAL",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[100,0,2],"4":[223,0,2],"5":[0,0,2],"6":[136,0,2],"7":[0,0,2],"8":[15,0,2],"9":[0,0,2],"10":[0,0,2],"11":[449,0,2],"p2":[-1,0],"p1":[-1,0],"p0":[-1,0],"0":[0,0,0],"modelhash":1885233650}',
        modelo = "mp_m_freemode_01"
    },
    ['Medico'] = {
        nome = "Médico",
        grupo = "HOSPITAL",
        skin = '{"1":[0,0,2],"2":[14,0,0],"3":[4,0,2],"4":[223,0,2],"5":[0,0,2],"6":[136,0,2],"7":[173,0,2],"8":[13,3,2],"9":[0,0,2],"10":[0,0,2],"11":[320,2,2],"p2":[-1,0],"p1":[-1,0],"p0":[-1,0],"0":[0,0,0],"modelhash":1885233650}',
        modelo = "mp_m_freemode_01"
    }
}

-- Função para obter uniformes por tipo de armário
function getUniformesPorTipo(tipo)
    local uniformesFiltrados = {}
    
    for k, v in pairs(uniformes) do
        if v.grupo == tipo then
            table.insert(uniformesFiltrados, {
                id = k,
                nome = v.nome,
                grupo = v.grupo
            })
        end
    end
    
    return uniformesFiltrados
end

-- Registrar evento para abrir o armário
RegisterServerEvent("vrp_wardrobe:abrirArmario")
AddEventHandler("vrp_wardrobe:abrirArmario", function(tipo)
    local source = source
    local user_id = vRP.getUserId(source)
    
    if user_id then
        -- Verificar se o jogador tem permissão básica
        if vRP.hasPermission(user_id, "policia.permissao") then
            -- Retorna apenas os uniformes do tipo de armário
            local uniformesFiltrados = getUniformesPorTipo(tipo)
            TriggerClientEvent("vrp_wardrobe:abrirNUI", source, uniformesFiltrados)
        else
            TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para acessar este armário!")
        end
    end
end)

-- Registrar evento para aplicar uniforme
RegisterServerEvent("vrp_wardrobe:aplicarUniforme")
AddEventHandler("vrp_wardrobe:aplicarUniforme", function(uniforme)
    local source = source
    local user_id = vRP.getUserId(source)
    
    if user_id and uniformes[uniforme] then
        -- Verificar se o jogador tem permissão básica
        if vRP.hasPermission(user_id, "policia.permissao") then
            local dadosUniforme = uniformes[uniforme]
            TriggerClientEvent("vrp_wardrobe:setarUniforme", source, dadosUniforme.skin, dadosUniforme.modelo)
            TriggerClientEvent("Notify", source, "sucesso", "Uniforme aplicado com sucesso!")
        else
            TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para usar este uniforme!")
        end
    else
        TriggerClientEvent("Notify", source, "negado", "Uniforme não encontrado!")
    end
end)

-- Registrar evento para remover uniforme
RegisterServerEvent("vrp_wardrobe:removerUniforme")
AddEventHandler("vrp_wardrobe:removerUniforme", function()
    local source = source
    local user_id = vRP.getUserId(source)
    
    if user_id then
        -- Verificar se o jogador tem permissão básica
        if vRP.hasPermission(user_id, "policia.permissao") then
            -- Acionar o evento no cliente para aplicar a roupa padrão
            TriggerClientEvent("vrp_wardrobe:resetarRoupa", source)
            TriggerClientEvent("Notify", source, "sucesso", "Uniforme removido com sucesso!")
        else
            TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para remover o uniforme!")
        end
    end
end)