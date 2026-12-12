local cfg = {}

cfg.masterGroup = 'dono'

cfg.groups = {
    -----------------------------------------------------
    ------------------ EMPREGOS LEGAIS ------------------
    -----------------------------------------------------
    ['juiz'] = {
        _config = { title = 'Juiz(a)', gtype = 'jobtemp' },
        'juiz.permissao'
    },
    ['advogado'] = {
        _config = { title = 'Advogado(a)', gtype = 'jobtemp' },
        'advogado.permissao'
    },
    ['lider-taxista'] = {
        _config = { title = 'Líder Taxista', gtype = 'jobtemp' },
        'lider-taxista.permissao',
        'taxista.permissao'
    },
    ['taxista'] = {
        _config = { title = 'Taxista', gtype = 'jobtemp' },
        'taxista.permissao'
    },
    ['paisana-taxista'] = {
        _config = { title = 'Taxista de folga', gtype = 'jobtemp' },
        'paisana-taxista.permissao'
    },
    ['lixeiro'] = {
        _config = { title = 'Lixeiro', gtype = 'jobtemp' },
        'lixeiro.permissao'
    },
    ['leiteiro'] = {
        _config = { title = 'Leiteiro', gtype = 'jobtemp' },
        'leiteiro.permissao'
    },
    ['entregador'] = {
        _config = { title = 'Entregador', gtype = 'jobtemp' },
        'entregador.permissao'
    },
    ['carteiro'] = {
        _config = { title = 'Carteiro', gtype = 'jobtemp' },
        'carteiro.permissao'
    },
    ['minerador'] = {
        _config = { title = 'Minerador', gtype = 'jobtemp' },
        'minerador.permissao'
    },

    -----------------------------------------------------
    ------------------ ADMINISTRAÇÃO --------------------
    -----------------------------------------------------
    ['dono'] = {
        _config = { title = 'Dono', gtype = 'staff' },
        'dono.permissao',
        'staff.permissao'
    },
    ['off-dono'] = {
        _config = { title = 'Dono (Off)', gtype = 'staff' },
        'off-dono.permissao'
    },
    ['chefeadmin'] = {
        _config = { title = 'Chefe Admin', gtype = 'staff' },
        'chefeadmin.permissao',
        'staff.permissao'
    },
    ['off-chefeadmin'] = {
        _config = { title = 'Chefe Admin (Off)', gtype = 'staff' },
        'off-chefeadmin.permissao'
    },
    ['administrador'] = {
        _config = { title = 'Administrador', gtype = 'staff' },
        'administrador.permissao',
        'staff.permissao'
    },
    ['off-administrador'] = {
        _config = { title = 'Administrador (Off)', gtype = 'staff' },
        'off-administrador.permissao'
    },
    ['moderador'] = {
        _config = { title = 'Moderador', gtype = 'staff' },
        'moderador.permissao',
        'staff.permissao'
    },
    ['off-moderador'] = {
        _config = { title = 'Moderador (Off)', gtype = 'staff' },
        'off-moderador.permissao'
    },
    ['suporte'] = {
        _config = { title = 'Suporte', gtype = 'staff' },
        'suporte.permissao',
        'staff.permissao'
    },
    ['off-suporte'] = {
        _config = { title = 'Suporte (Off)', gtype = 'staff' },
        'off-suporte.permissao'
    },

    -----------------------------------------------------
    ------------------ POLÍCIA --------------------------
    -----------------------------------------------------
    
    -- PM
    ["RecrutaPM"] = {
        _config = { title = "Recruta PM", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "recrutapm.permissao"
    },
    ["CaboPM"] = {
        _config = { title = "Cabo PM", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "cabopm.permissao"
    },
    ["SoldadoPM"] = {
        _config = { title = "Soldado PM", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "soldadopm.permissao"
    },
    ["SargentoPM"] = {
        _config = { title = "Sargento PM", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "sargentopm.permissao"
    },
    ["TenentePM"] = {
        _config = { title = "Tenente PM", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "tenentepm.permissao"
    },
    ["CapitaoPM"] = {
        _config = { title = "Capitão PM", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "capitaopm.permissao"
    },
    ["CoronelPM"] = {
        _config = { title = "Coronel PM", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "coronelpm.permissao"
    },
    ["ComandanteGeralPM"] = {
        _config = { title = "Comandante Geral PM", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "comandantegeralpm.permissao"
    },

    -- Força Tática
    ["RecrutaTatica"] = {
        _config = { title = "Recruta Tática", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "recrutatatica.permissao"
    },
    ["CaboTatica"] = {
        _config = { title = "Cabo Tática", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "cabotatica.permissao"
    },
    ["SoldadoTatica"] = {
        _config = { title = "Soldado Tática", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "soldadotatica.permissao"
    },
    ["SargentoTatica"] = {
        _config = { title = "Sargento Tática", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "sargentotatica.permissao"
    },
    ["TenenteTatica"] = {
        _config = { title = "Tenente Tática", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "tenentetatical.permissao"
    },
    ["CapitaoTatica"] = {
        _config = { title = "Capitão Tática", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "capitaotatica.permissao"
    },
    ["CoronelTatica"] = {
        _config = { title = "Coronel Tática", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "coroneltatica.permissao"
    },
    ["ComandanteGeralTatica"] = {
        _config = { title = "Comandante Geral Tática", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "comandantegeraltatica.permissao"
    },

    -- ROTA
    ["RecrutaROTA"] = {
        _config = { title = "Recruta ROTA", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "recrutarota.permissao"
    },
    ["CaboROTA"] = {
        _config = { title = "Cabo ROTA", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "caborota.permissao"
    },
    ["SoldadoROTA"] = {
        _config = { title = "Soldado ROTA", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "soldadorota.permissao"
    },
    ["SargentoROTA"] = {
        _config = { title = "Sargento ROTA", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "sargentorota.permissao"
    },
    ["TenenteROTA"] = {
        _config = { title = "Tenente ROTA", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "tenenterota.permissao"
    },
    ["CapitaoROTA"] = {
        _config = { title = "Capitão ROTA", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "capitaorota.permissao"
    },
    ["CoronelROTA"] = {
        _config = { title = "Coronel ROTA", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "coronelrota.permissao"
    },
    ["ComandanteGeralROTA"] = {
        _config = { title = "Comandante Geral ROTA", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "comandantegeralrota.permissao"
    },

    -- BAEP
    ["RecrutaBAEP"] = {
        _config = { title = "Recruta BAEP", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "recrutabaep.permissao"
    },
    ["CaboBAEP"] = {
        _config = { title = "Cabo BAEP", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "cabobaep.permissao"
    },
    ["SoldadoBAEP"] = {
        _config = { title = "Soldado BAEP", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "soldadobaep.permissao"
    },
    ["SargentoBAEP"] = {
        _config = { title = "Sargento BAEP", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "sargentobaep.permissao"
    },
    ["TenenteBAEP"] = {
        _config = { title = "Tenente BAEP", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "tenentebaep.permissao"
    },
    ["CapitaoBAEP"] = {
        _config = { title = "Capitão BAEP", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "capitaobaep.permissao"
    },
    ["CoronelBAEP"] = {
        _config = { title = "Coronel BAEP", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "coronelbaep.permissao"
    },
    ["ComandanteGeralBAEP"] = {
        _config = { title = "Comandante Geral BAEP", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "comandantegeralbaep.permissao"
    },

    -- TOR
    ["RecrutaTOR"] = {
        _config = { title = "Recruta TOR", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "recrutator.permissao"
    },
    ["CaboTOR"] = {
        _config = { title = "Cabo TOR", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "cabotor.permissao"
    },
    ["SoldadoTOR"] = {
        _config = { title = "Soldado TOR", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "soldadotor.permissao"
    },
    ["SargentoTOR"] = {
        _config = { title = "Sargento TOR", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "sargentotor.permissao"
    },
    ["TenenteTOR"] = {
        _config = { title = "Tenente TOR", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "tenentetor.permissao"
    },
    ["CapitaoTOR"] = {
        _config = { title = "Capitão TOR", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "capitaotor.permissao"
    },
    ["CoronelTOR"] = {
        _config = { title = "Coronel TOR", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "coroneltor.permissao"
    },
    ["ComandanteGeralTOR"] = {
        _config = { title = "Comandante Geral TOR", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "comandantegeraltor.permissao"
    },

    -- PRF
    ["RecrutaPRF"] = {
        _config = { title = "Recruta PRF", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "recrutaprf.permissao"
    },
    ["CaboPRF"] = {
        _config = { title = "Cabo PRF", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "caboprf.permissao"
    },
    ["SoldadoPRF"] = {
        _config = { title = "Soldado PRF", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "soldadoprf.permissao"
    },
    ["SargentoPRF"] = {
        _config = { title = "Sargento PRF", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "sargentoprf.permissao"
    },
    ["TenentePRF"] = {
        _config = { title = "Tenente PRF", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "tenenteprf.permissao"
    },
    ["CapitaoPRF"] = {
        _config = { title = "Capitão PRF", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "capitaoprf.permissao"
    },
    ["CoronelPRF"] = {
        _config = { title = "Coronel PRF", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "coronelprf.permissao"
    },
    ["ComandanteGeralPRF"] = {
        _config = { title = "Comandante Geral PRF", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "comandantegeralprf.permissao"
    },

    -- Polícia Civil
    ["RecrutaCivil"] = {
        _config = { title = "Recruta Civil", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "recrutacivil.permissao"
    },
    ["AgenteCivil"] = {
        _config = { title = "Agente Civil", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "agentecivil.permissao"
    },
    ["InvestigadorCivil"] = {
        _config = { title = "Investigador Civil", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "investigadorcivil.permissao"
    },
    ["EscrivaoCivil"] = {
        _config = { title = "Escrivão Civil", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "escrivaocivil.permissao"
    },
    ["PeritoCivil"] = {
        _config = { title = "Perito Civil", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "peritocivil.permissao"
    },
    ["DelegadoAdjuntoCivil"] = {
        _config = { title = "Delegado Adjunto Civil", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "delegadoadjuntocivil.permissao"
    },
    ["DelegadoCivil"] = {
        _config = { title = "Delegado Civil", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "delegadocivil.permissao"
    },
    ["DelegadoGeralCivil"] = {
        _config = { title = "Delegado Geral Civil", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "delegadogeralcivil.permissao"
    },

    -- GCM
    ["RecrutaGCM"] = {
        _config = { title = "Recruta GCM", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "recrutagcm.permissao"
    },
    ["GuardaGCM"] = {
        _config = { title = "Guarda GCM", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "guardagcm.permissao"
    },
    ["SubInspetorGCM"] = {
        _config = { title = "Sub-Inspetor GCM", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "subinspetorgcm.permissao"
    },
    ["InspetorGCM"] = {
        _config = { title = "Inspetor GCM", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "inspetorgcm.permissao"
    },
    ["InspetorChefeGCM"] = {
        _config = { title = "Inspetor Chefe GCM", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "inspetorchefegcm.permissao"
    },
    ["ComandanteGCM"] = {
        _config = { title = "Comandante GCM", orgName = "Policia", gtype = "job" },
        "policia.permissao",
        "comandantegcm.permissao"
    },

    -----------------------------------------------------
    ------------------ HOSPITAL -------------------------
    -----------------------------------------------------
    ["EnfermeiroHP"] = {
        _config = { title = "Enfermeiro HP", orgName = "Hospital", gtype = "job" },
        "enfermeirohp.permissao",
        "medico.permissao"
    }, 
    ["PaisanaEnfermeiroHP"] = {
        _config = { title = "Folga Enfermeiro HP", gtype = "job" },
        "paisanaenfermeirohp.permissao"
    },
    ["MedicoHP"] = {
        _config = { title = "Medico HP", orgName = "Hospital", gtype = "job" },
        "medicohp.permissao",
        "medico.permissao"
    },
    ["PaisanaMedicoHP"] = {
        _config = { title = "Folga Medico HP", gtype = "job" },
        "paisanamedicohp.permissao"
    }, 
    ["MedicoChefeHP"] = {
        _config = { title = "Medico Chefe HP", orgName = "Hospital", gtype = "job" },
        "medicochefehp.permissao",
        "medico.permissao"
    },
    ["PaisanaMedicoChefeHP"] = {
        _config = { title = "Folga Medico Chefe HP", gtype = "job" },
        "paisanamedicochefehp.permissao"
    }, 
    ["DiretorHP"] = {
        _config = { title = "Diretor HP", orgName = "Hospital", gtype = "job" },
        "diretorhp.permissao",
        "medico.permissao"
    },
    ["PaisanaDiretorHP"] = {
        _config = { title = "Folga Diretor HP", gtype = "job" },
        "paisanadiretorhp.permissao"
    }, 
    ["ViceDiretorHP"] = {
        _config = { title = "Vice Diretor HP", orgName = "Hospital", gtype = "job" },
        "vicediretorhp.permissao",
        "medico.permissao"
    }, 
    ["PaisanaViceDiretorHP"] = {
        _config = { title = "Folga Vice Diretor HP", gtype = "job" },
        "paisanavicediretorhp.permissao"
    }, 

    -----------------------------------------------------
    ------------------ MECÂNICA (LS & BENNYS) -----------
    -----------------------------------------------------
    -- RedLine (Los Santos)
    ["LiderRedLine"] = {
        _config = { title = "Lider RED", orgName = "Mecanica", gtype = "job" },
        "liderls.permissao",
        "mecanico.permissao"
    },
    ["ViceLiderRedLine"] = {
        _config = { title = "ViceLider RedLine", orgName = "Mecanica", gtype = "job" },
        "viceliderls.permissao",
        "mecanico.permissao"
    },
    ["GerenteRedLine"] = {
        _config = { title = "Gerente RedLine", orgName = "Mecanica", gtype = "job" },
        "gerentels.permissao",
        "mecanico.permissao"
    },
    ["TunagemRedLine"] = {
        _config = { title = "Tunagem RedLine", orgName = "Mecanica", gtype = "job" },
        "tunagemls.permissao",
        "mecanico.permissao"
    },
    ["ReparoRedLine"] = {
        _config = { title = "Reparo RedLine", orgName = "Mecanica", gtype = "job" },
        "reparols.permissao",
        "mecanico.permissao"
    },
    -- Bennys
    ["LiderBennys"] = {
        _config = { title = "Lider Bennys", orgName = "Bennys", gtype = "job" },
        "liderBennys.permissao",
        "Bennys.permissao",
        "mecanico.permissao",
        "bauliderBennys.permissao"
    },
    ["ViceLiderBennys"] = {
        _config = { title = "Vice Lider Bennys", orgName = "Bennys", gtype = "job" },
        "viceliderBennys.permissao",
        "Bennys.permissao",
        "mecanico.permissao",
        "bauliderBennys.permissao"
    },
    ["GerenteBennys"] = {
        _config = { title = "Gerente Bennys", orgName = "Bennys", gtype = "job" },
        "gerenteBennys.permissao",
        "Bennys.permissao",
        "mecanico.permissao"
    },
    ["Bennys"] = {
        _config = { title = "Membro Bennys", orgName = "Bennys", gtype = "job" },
        "Bennys.permissao",
        "mecanico.permissao"
    },

    -----------------------------------------------------
    ------------------ FACÇÕES ILEGAIS ------------------
    -----------------------------------------------------
    
    -- Mafia
    ["LiderMafia"] = {
        _config = { title = "Lider Mafia", orgName = "Mafia", gtype = "job" },
        "lidermafia.permissao",
        "mafia.permissao",
        "baulidermafia.permissao"
    },
    ["ViceLiderMafia"] = {
        _config = { title = "Vice Lider Mafia", orgName = "Mafia", gtype = "job" },
        "vicelidermafia.permissao",
        "mafia.permissao",
        "baulidermafia.permissao"
    },
    ["GerenteMafia"] = {
        _config = { title = "Gerente Mafia", orgName = "Mafia", gtype = "job" },
        "gerentemafia.permissao",
        "mafia.permissao"
    },
    ["Mafia"] = {
        _config = { title = "Membro Mafia", orgName = "Mafia", gtype = "job" },
        "mafia.permissao"
    },

    -- Cartel
    ["LiderCartel"] = {
        _config = { title = "Lider Cartel", orgName = "Cartel", gtype = "job" },
        "liderCartel.permissao",
        "Cartel.permissao",
        "bauliderCartel.permissao"
    },
    ["ViceLiderCartel"] = {
        _config = { title = "Vice Lider Cartel", orgName = "Cartel", gtype = "job" },
        "viceliderCartel.permissao",
        "Cartel.permissao",
        "bauliderCartel.permissao"
    },
    ["GerenteCartel"] = {
        _config = { title = "Gerente Cartel", orgName = "Cartel", gtype = "job" },
        "gerenteCartel.permissao",
        "Cartel.permissao"
    },
    ["Cartel"] = {
        _config = { title = "Membro Cartel", orgName = "Cartel", gtype = "job" },
        "Cartel.permissao"
    },

    -- Verdes
    ["LiderVerdes"] = {
        _config = { title = "Lider Verdes", orgName = "Verdes", gtype = "job" },
        "liderVerdes.permissao",
        "Verdes.permissao",
        "bauliderVerdes.permissao"
    },
    ["ViceLiderVerdes"] = {
        _config = { title = "Vice Lider Verdes", orgName = "Verdes", gtype = "job" },
        "viceliderVerdes.permissao",
        "Verdes.permissao",
        "bauliderVerdes.permissao"
    },
    ["GerenteVerdes"] = {
        _config = { title = "Gerente Verdes", orgName = "Verdes", gtype = "job" },
        "gerenteVerdes.permissao",
        "Verdes.permissao"
    },
    ["Verdes"] = {
        _config = { title = "Membro Verdes", orgName = "Verdes", gtype = "job" },
        "Verdes.permissao"
    },

    -- Franca
    ["LiderFranca"] = {
        _config = { title = "Lider Franca", orgName = "Franca", gtype = "job" },
        "liderFranca.permissao",
        "Franca.permissao",
        "bauliderFranca.permissao"
    },
    ["ViceLiderFranca"] = {
        _config = { title = "Vice Lider Franca", orgName = "Franca", gtype = "job" },
        "viceliderFranca.permissao",
        "Franca.permissao",
        "bauliderFranca.permissao"
    },
    ["GerenteFranca"] = {
        _config = { title = "Gerente Franca", orgName = "Franca", gtype = "job" },
        "gerenteFranca.permissao",
        "Franca.permissao"
    },
    ["Franca"] = {
        _config = { title = "Membro Franca", orgName = "Franca", gtype = "job" },
        "Franca.permissao"
    },

    -- Bahamas
    ["LiderYakuza"] = {
        _config = { title = "Lider Yakuza", orgName = "Yakuza", gtype = "job" },
        "liderYakuza.permissao",
        "Yakuza.permissao",
        "bauliderYakuza.permissao"
    },
    ["ViceLiderYakuza"] = {
        _config = { title = "Vice Lider Yakuza", orgName = "Yakuza", gtype = "job" },
        "viceliderYakuza.permissao",
        "Yakuza.permissao",
        "bauliderYakuza.permissao"
    },
    ["GerenteYakuza"] = {
        _config = { title = "Gerente Yakuza", orgName = "Yakuza", gtype = "job" },
        "gerenteYakuza.permissao",
        "Yakuza.permissao"
    },
    ["Yakuza"] = {
        _config = { title = "Membro Yakuza", orgName = "Yakuza", gtype = "job" },
        "Yakuza.permissao"
    },

    -- Medelin
    ["LiderDriftKing"] = {
        _config = { title = "Lider DriftKing", orgName = "DriftKing", gtype = "job" },
        "liderDriftKing.permissao",
        "DriftKing.permissao",
        "bauliderDriftKing.permissao"
    },
    ["ViceLiderDriftKing"] = {
        _config = { title = "Vice Lider DriftKing", orgName = "DriftKing", gtype = "job" },
        "viceliderDriftKing.permissao",
        "DriftKing.permissao",
        "bauliderDriftKing.permissao"
    },
    ["GerenteDriftKing"] = {
        _config = { title = "Gerente DriftKing", orgName = "DriftKing", gtype = "job" },
        "gerenteDriftKing.permissao",
        "DriftKing.permissao"
    },
    ["DriftKing"] = {
        _config = { title = "Membro DriftKing", orgName = "DriftKing", gtype = "job" },
        "DriftKing.permissao"
    },

    -- Roxos
    ["LiderRoxos"] = {
        _config = { title = "Lider Roxos", orgName = "Roxos", gtype = "job" },
        "liderRoxos.permissao",
        "Roxos.permissao",
        "bauliderRoxos.permissao"
    },
    ["ViceLiderRoxos"] = {
        _config = { title = "Vice Lider Roxos", orgName = "Roxos", gtype = "job" },
        "viceliderRoxos.permissao",
        "Roxos.permissao",
        "bauliderRoxos.permissao"
    },
    ["GerenteRoxos"] = {
        _config = { title = "Gerente Roxos", orgName = "Roxos", gtype = "job" },
        "gerenteRoxos.permissao",
        "Roxos.permissao"
    },
    ["Roxos"] = {
        _config = { title = "Membro Roxos", orgName = "Roxos", gtype = "job" },
        "Roxos.permissao"
    },

    -- Laranjas
    ["LiderMotoClub"] = {
        _config = { title = "Lider MotoClub", orgName = "MotoClub", gtype = "job" },
        "liderMotoClub.permissao",
        "MotoClub.permissao",
        "bauliderMotoClub.permissao"
    },
    ["ViceLiderMotoClub"] = {
        _config = { title = "Vice Lider MotoClub", orgName = "MotoClub", gtype = "job" },
        "viceliderMotoClub.permissao",
        "MotoClub.permissao",
        "bauliderMotoClub.permissao"
    },
    ["GerenteMotoClub"] = {
        _config = { title = "Gerente MotoClub", orgName = "MotoClub", gtype = "job" },
        "gerenteMotoClub.permissao",
        "MotoClub.permissao"
    },
    ["MotoClub"] = {
        _config = { title = "Membro MotoClub", orgName = "MotoClub", gtype = "job" },
        "MotoClub.permissao"
    },

    -- Vermelhos
    ["LiderVermelhos"] = {
        _config = { title = "Lider Vermelhos", orgName = "Vermelhos", gtype = "job" },
        "liderVermelhos.permissao",
        "Vermelhos.permissao",
        "bauliderVermelhos.permissao"
    },
    ["ViceLiderVermelhos"] = {
        _config = { title = "Vice Lider Vermelhos", orgName = "Vermelhos", gtype = "job" },
        "viceliderVermelhos.permissao",
        "Vermelhos.permissao",
        "bauliderVermelhos.permissao"
    },
    ["GerenteVermelhos"] = {
        _config = { title = "Gerente Vermelhos", orgName = "Vermelhos", gtype = "job" },
        "gerenteVermelhos.permissao",
        "Vermelhos.permissao"
    },
    ["Vermelhos"] = {
        _config = { title = "Membro Vermelhos", orgName = "Vermelhos", gtype = "job" },
        "Vermelhos.permissao"
    },

    -- Vanilla
    ["LiderVanilla"] = {
        _config = { title = "Lider Vanilla", orgName = "Vanilla", gtype = "job" },
        "liderVanilla.permissao",
        "Vanilla.permissao",
        "bauliderVanilla.permissao"
    },
    ["ViceLiderVanilla"] = {
        _config = { title = "Vice Lider Vanilla", orgName = "Vanilla", gtype = "job" },
        "viceliderVanilla.permissao",
        "Vanilla.permissao",
        "bauliderVanilla.permissao"
    },
    ["GerenteVanilla"] = {
        _config = { title = "Gerente Vanilla", orgName = "Vanilla", gtype = "job" },
        "gerenteVanilla.permissao",
        "Vanilla.permissao"
    },
    ["Vanilla"] = {
        _config = { title = "Membro Vanilla", orgName = "Vanilla", gtype = "job" },
        "Vanilla.permissao"
    },

    -----------------------------------------------------
    ------------------ VIPS -----------------------------
    -----------------------------------------------------
    ["Bronze"] = {
        _config = { title = "Bronze", gtype = "vip" },
        "bronze.permissao"
    },
    ["Prata"] = {
        _config = { title = "Prata", gtype = "vip2" },
        "prata.permissao"
    },
    ["Ouro"] = {
        _config = { title = "Ouro", gtype = "vip3" },
        "ouro.permissao"
    },
    ["Platina"] = {
        _config = { title = "Platina", gtype = "vip4" },
        "platina.permissao"
    },
    ["Diamante"] = {
        _config = { title = "Diamante", gtype = "vip5" },
        "diamante.permissao"
    },
    ["Esmeralda"] = {
        _config = { title = "Esmeralda", gtype = "vip6" },
        "esmeralda.permissao"
    },
    ["Rubi"] = {
        _config = { title = "Rubi", gtype = "vip7" },
        "rubi.permissao"
    },

    -----------------------------------------------------
    ------------------ OUTROS ---------------------------
    -----------------------------------------------------
    ['157'] = {
        _config = { title = 'Criminoso Autonomo', gtype = 'crime' },
        '157.permissao'
    },
    ['blacklist'] = {
        _config = { title = 'Black List', gtype = 'blacklist' },
        'blacklist.permissao'
    },
    ['streamer'] = {
        _config = { title = 'Streamer Pass', gtype = 'streamer' },
        'streamer.permissao'
    },
    ["verificado"] = {
        _config = { title = "Verificado do Instagram", gtype = 'verificado' },
        "verificado.permissao"
    }
}

cfg.users = {
    [1] = { 'dono' }
}

cfg.selectors = {}

return cfg
