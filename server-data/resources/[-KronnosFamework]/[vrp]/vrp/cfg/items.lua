local cfg = {}

-- ITEM | NOME | DESC | TYPE | PESO | FOME | SEDE

cfg.items = {

	["none"] = { "none", "none", 0.0, nil, nil}, ----  <---- Não remover / Não mexer 


-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- ITENS FOME
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------


["hamburguer"] = { "Hambúrguer", "comer", 0.7, -50, nil },
["pizza"] = { "Fatia de Pizza", "comer", 0.5, -50, nil },
["batata_frita"] = { "Batata Frita", "comer", 0.4, -20, nil },
["sanduiche"] = { "Sanduíche", "comer", 0.6, -30, nil },
["salada"] = { "Salada", "comer", 0.3, -30, nil },

["leite"] = { "Leite", "beber", 0.4, nil, -50 },
["cha_gengibre"] = { "Chá de Gengibre", "beber", 0.3, nil, -45 },
["suco_uva"] = { "Suco de Uva", "beber", 0.5, nil, -55 },
["vitamina"] = { "Vitamina de Frutas", "beber", 0.6, nil, -60 },
["isotonico"] = { "Isotônico", "beber", 0.4, nil, -50 },



-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- ITENS SEDE
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------



["chocolate"] = { "Barra de Chocolate", "comer", 0.2, -30, nil },
["biscoito"] = { "Biscoito", "comer", 0.3, -35, nil },
["macarrao"] = { "Macarrão", "comer", 0.8, -80, nil },
["sushi"] = { "Sushi", "comer", 0.5, -50, nil },
["bolo"] = { "Fatia de Bolo", "comer", 0.4, -40, nil },


["agua"] = { "Garrafa de Água", "beber", 0.5, nil, -40 },
["cafe"] = { "Café", "beber", 0.3, nil, -20 },
["suco_laranja"] = { "Suco de Laranja", "beber", 0.4, nil, -25 },
["refrigerante"] = { "Refrigerante", "beber", 0.6, nil, -20 },
["cha_verde"] = { "Chá Verde", "beber", 0.3, nil, -25 },












-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- ITENS PADRÃO
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
	
	["roupas"] = { "Roupas", "none", 5.0, nil, nil},
	["dinheiro"] = { "Dinheiro","none", 0.0, nil, nil},
	["mochila"] = { "Mochila", "usar", 2.0, nil, nil},
	["algemas"] = { "Algemas", "usar", 2.0, nil, nil},
	["alianca"] = { "Alianca", "usar", 1.0, nil, nil},
	["radio"] = { "Radio", "none", 1.0, nil, nil},
    ["celular"] = { "Celular", "none", 1.0, nil, nil},
	["pneus"] = { "Pneus","usar", 10.0, nil, nil},
	["repairkit2"] = { "Kit de Reparo", "usar", 1.0, nil, nil},
	["attachs"] = { "Attachs", "usar", 1.0, nil, nil},
	["cordas"] = { "Cordas", "usar", 0.3, nil, nil},

	["portearma"] = { "Porte de Armas", "usar", 0.1, nil, nil},

	["bisturi"] = { "Bisturi de cirurgia", "usar", 0.1, nil, nil},

	["colete"] = { "Colete", "usar", 1.0, nil, nil},



-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- ROUBO A JOALHERIA
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------	

	["relogioroubado"] = { "Relogio", "none", 0.5, nil, nil},
	["colarroubado"] = { "Colar", "none", 0.1, nil, nil},
	["anelroubado"] = { "Anel", "none", 0.1, nil, nil},
	["brincoroubado"] = { "Brinco", "none", 0.1, nil, nil},
	["pulseiraroubada"] = { "Pulseira", "none", 0.1, nil, nil},

-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- PESCA
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

    ["isca"] = { "Isca", "none", 0.25, nil, nil},
    ["dourado"] = { "Dourado", "none", 3.0, nil, nil},
	["corvina"] = { "Corvina", "none", 2.0, nil, nil},
	["salmao"] = { "Salmao", "none", 1.0, nil, nil},

-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- Bebidas
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

	["energetico"] = { "Energetico", "beber", 0.25, nil, -50},
	["vodka"] = { "Vodka", "bebera", 1.0, 10, -7},
	["cerveja"] = { "Cerveja", "bebera", 0.5, 3, -10},
	["corote"] = { "Corote", "bebera", 0.5, 20, -10},
	["pinga"] = { "Pinga", "bebera", 1.0, 15, -10},
	["whisky"] = { "Whisky", "bebera", 1.0, 10, -8}, 
	["absinto"] = { "Absinto", "bebera", 0.5, 10, -10},
	["skolb"] = { "Skol Beats", "bebera", 0.25, 5, -13},

-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- ROUBOS,ITENS ILEGAIS E DROGAS
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

	["keycard"] = { "Keycard", "none", 1.5, nil, nil },
	["cartaovirgem"] = { "Cartão Virgem","none", 0.2, nil, nil},
	["pendrive"] = { "Pendrive Ilegal","none", 0.2, nil, nil},
	["c4"] = { "C4", "usar", 1.0, nil, nil},
	["contador"] = { "Contador", "usar", 0.3, nil, nil},
	["linha"] = { "Linha", "usar", 0.2, nil, nil},

-------------------------------------------------------------------------

	["capsulas"] = { "Capsulas", "none",0.3, nil, nil },
	["polvora"] = { "Polvora", "none",0.4, nil, nil },
	["tecido"] = { "Tecido", "none",0.03, nil, nil },
	["pecadearma"] = { "Peça de Arma", "none", 0.3, nil, nil },
	["gatilho"] = { "Gatilhos", "none", 0.4, nil, nil },
	["placa-metal"] = { "Placa de Metal", "none", 0.3, nil, nil },
	["molas"] = { "Molas", "none", 0.3, nil, nil },
	["dinheirosujo"] = { "Dinheiro Sujo", "none",0, nil, nil },
	["algemas"] = { "Algemas", "usar",1, nil, nil },
	["capuz"] = { "Capuz", "usar",0.5, nil, nil },
	["lockpick"] = { "Lockpick", "usar",1.5, nil, nil },
	["papel"] = { "Papel", "usar",0.3, nil, nil },
	["ticketcorrida"] = { "Ticket de Corrida", "usar",0.5, nil, nil },
	
-------------------------------------------------------------------------

	["adubo"] = { "Adubo", "none",0.4, nil, nil },
	["maconha"] = { "Maconha", "usar",0.4, nil, nil },
	["cocaina"] = { "Cocaina", "usar",0.4, nil, nil },
	["lsd"] = { "LSD", "usar",0.4, nil, nil },
	["acidoc"] = { "Acido Corrosivo", "none", 0.3, nil, nil },
	["componenteq"] = { "Componente Químico", "none", 0.3, nil, nil },

-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- REMEDIOS
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

		["amoxilina"] = { "Amoxilina", "remedio", 0.05, 5, nil},
		["cataflan"] = { "Cataflan", "remedio", 0.05, 5, nil},
		["cicatricure"] = { "Cicatricure", "remedio", 0.05, 5, nil},
		["clozapina"] = { "Clozapina", "remedio", 0.05, 5, nil},
		["dipirona"] = { "Dipirona", "remedio", 0.05, 5, nil},
		["paracetamol"] = { "Paracetamol", "remedio", 0.05, 5, nil},
		["rivotril"] = { "Rivotril", "remedio", 0.05, 5, nil},
		["riopan"] = { "Riopan", "remedio", 0.05, 5, nil},
		["luftal"] = { "Luftal", "remedio", 0.05, 5, nil},
		["coumadin"] = { "Coumadin", "remedio", 0.05, 5, nil},
		["dorflex"] = { "Dorflex", "remedio", 0.05, 5, nil},
		["anticoncepcional"] = { "Anticoncepcional", "remedio", 0.05, 5, nil},
		["camisinha"] = { "Camisinha", "remedio", 0.05, 5, nil},
		["fluoxetina"] = { "Fluoxetina", "remedio", 0.05, 5, nil},
		["bandagem"] = { "Bandagem", "remedio", 0.5, 5, nil},


-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- ARMAS / SPAWN DE ARMAS         exemplo:      /item WEAPON_PISTOL_MK2 1       ou          /item AMMO_PISTOL_MK2 200
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

	-- PISTOLAS
	["WEAPON_SNSPISTOL_MK2"] = { "Fajuta", "equipar", 3.0, nil, nil},
	["AMMO_SNSPISTOL_MK2"] = { "M-Fajuta", "recarregar", 0.05, nil, nil},

	["WEAPON_PISTOL_MK2"] = { "Five-Seven", "equipar", 3.0, nil, nil},
	["AMMO_PISTOL_MK2"] = { "M-Five-Seven", "recarregar", 0.05, nil, nil},

	["WEAPON_GUSENBERG"] = { "Submetralhadora Thompson", "equipar", 3.0, nil, nil},
	["AMMO_GUSENBERG"] = { "M-Thompson", "recarregar", 0.05, nil, nil},

	["WEAPON_PISTOL50"] = { "Desert Eagle", "equipar", 3.0, nil, nil},
	["AMMO_PISTOL50"] = { "M-Desert", "recarregar", 0.05, nil, nil},

	["WEAPON_COMBATPISTOL"] = { "Glock", "equipar", 3.0, nil, nil},
	["AMMO_COMBATPISTOL"] = { "M-Glock", "recarregar", 0.05, nil, nil},

	["WEAPON_COMBATPDW"] = { "Combat Pdw", "equipar", 3.0, nil, nil},
	["AMMO_COMBATPDW"] = { "M-Pdw", "recarregar", 0.05, nil, nil},

	-- MACHADOS
	["WEAPON_HATCHET"] = { "Machados", "equipar", 3.0, nil, nil},
	["WEAPON_KNIFE"] = { "Faca", "equipar", 3.0, nil, nil},
	["WEAPON_DAGGER"] = { "Dagger", "equipar", 3.0, nil, nil},
	["WEAPON_KNUCKLE"] = { "Knuckle", "equipar", 3.0, nil, nil},
	["WEAPON_MACHETE"] = { "Machete", "equipar", 3.0, nil, nil},
	["WEAPON_SWITCHBLADE"] = { "SwitchBlade", "equipar", 3.0, nil, nil},
	["WEAPON_WRENCH"] = { "Wrench", "equipar", 3.0, nil, nil},
	["WEAPON_HAMMER"] = { "Hammer", "equipar", 3.0, nil, nil},
	["WEAPON_GOLFCLUB"] = { "GolfClub", "equipar", 3.0, nil, nil},
	["WEAPON_CROWBAR"] = { "CrowBar", "equipar", 3.0, nil, nil},
	["WEAPON_NIGHTSTICK"] = { "Cassetete", "equipar", 3.0, nil, nil},
	["WEAPON_FLASHLIGHT"] = { "Lanterna", "equipar", 3.0, nil, nil},
	["WEAPON_BAT"] = { "Bastão de Beisebol", "equipar", 3.0, nil, nil},
	["WEAPON_BOTTLE"] = { "Bottle", "equipar", 3.0, nil, nil},
	["WEAPON_BATTLEAXE"] = { "Battleaxe", "equipar", 3.0, nil, nil},
	["WEAPON_POOLCUE"] = { "Taco Sinuca", "equipar", 3.0, nil, nil},
	["GADGET_PARACHUTE"] = { "Paraquedas", "equipar", 3.0, nil, nil},
	["WEAPON_FLAREGUN"] = { "Sinalizador", "equipar", 3.0, nil, nil},
	["AMMO_FLAREGUN"] = { "M-Sinalizador", "recarregar", 3.0, nil, nil},
	
	-- SUBMETRALHADORA
	["WEAPON_MACHINEPISTOL"] = { "Tec-9", "equipar", 6.0, nil, nil},
	["AMMO_MACHINEPISTOL"] = { "M-Tec-9", "recarregar", 0.05, nil, nil},

	["WEAPON_SMG_MK2"] = { "Smg MK2", "equipar", 6.0, nil, nil},
	["AMMO_SMG_MK2"] = { "M-Smg MK2", "recarregar", 0.05, nil, nil},

	["WEAPON_SMG"] = { "SMG", "equipar", 6.0, nil, nil},
	["AMMO_SMG"] = { "M-SMG", "recarregar", 0.05, nil, nil},

	["WEAPON_MICROSMG"] = { "UZI", "equipar", 4.0, nil, nil},
	["AMMO_MICROSMG"] = { "M-UZI", "recarregar", 0.05, nil, nil},

	["WEAPON_ASSAULTSMG"] = { "SMG", "equipar", 6.0, nil, nil},
	["AMMO_ASSAULTSMG"] = { "M-SMG", "recarregar", 0.05, nil, nil},

	-- SHOTGUN
	["WEAPON_SAWNOFFSHOTGUN"] = { "Shotgun", "equipar", 8.0, nil, nil},
	["AMMO_SAWNOFFSHOTGUN"] = { "M-Shotgun", "recarregar", 0.05, nil, nil},

	["WEAPON_PUMPSHOTGUN_MK2"] = { "Pump Shotgun", "equipar", 8.0, nil, nil},
	["AMMO_PUMPSHOTGUN_MK2"] = { "M-Pump Shotgun", "recarregar", 0.05, nil, nil},

	-- FUZIL
	["WEAPON_ASSAULTRIFLE"] = { "AK 74", "equipar", 8.0, nil, nil},
	["AMMO_ASSAULTRIFLE"] = { "M-AK-74", "recarregar", 0.05, nil, nil},

	["WEAPON_ADVANCEDRIFLE"] = { "MTAR", "equipar", 8.0, nil, nil},
	["AMMO_ADVANCEDRIFLE"] = { "M-MTAR", "recarregar", 0.05, nil, nil},

	["WEAPON_ASSAULTRIFLE_MK2"] = { "AK 47", "equipar", 8.0, nil, nil},
	["AMMO_ASSAULTRIFLE_MK2"] = { "M-AK 47", "recarregar", 0.05, nil, nil},

	["WEAPON_SPECIALCARBINE_MK2"] = { "G3", "equipar", 8.0, nil, nil},
	["AMMO_SPECIALCARBINE_MK2"] = { "M-G3", "recarregar", 0.05, nil, nil},

	["WEAPON_DOUBLEACTION"] = { "DOUBLEACTION", "equipar", 8.0, nil, nil},
	["AMMO_DOUBLEACTION"] = { "M-DOUBLEACTION", "recarregar", 0.05, nil, nil},

	["WEAPON_CARBINERIFLE"] = { "M4", "equipar", 8.0, nil, nil},
	["AMMO_CARBINERIFLE"] = { "M-M4", "recarregar", 0.05, nil, nil},
	["WEAPON_CARBINERIFLE_MK2"] = { "M4A1", "equipar", 8.0, nil, nil},
	["AMMO_CARBINERIFLE_MK2"] = { "M-M4A1", "recarregar", 0.05, nil, nil},

	["WEAPON_SPECIALCARBINE"] = { "Parafal", "equipar", 8.0, nil, nil},
	["AMMO_SPECIALCARBINE"] = { "M-Parafal", "recarregar", 0.05, nil, nil},
	
	-- TAZER
	["WEAPON_STUNGUN"] = { "Tazer", "equipar", 1.0, nil, nil},

	-- GALAO DE GASOLINA
	["WEAPON_PETROLCAN"] = { "Galão de gasolina", "equipar", 1.0, nil, nil},
	["AMMO_PETROLCAN"] = { "Gasolina", "equipar", 0.05, nil, nil},
}

return cfg

