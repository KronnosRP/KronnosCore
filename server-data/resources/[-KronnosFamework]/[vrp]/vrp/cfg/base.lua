local cfg = {}

cfg.join = 'https:///919040327455748116/wcJJk8FMIgvPj3gQNrqExwTNfZYdAbbBxx1NIXiqGGjVhJObIyCjFmVQKcxKVEYxqMlM' -- Webhook: Entrada no servidor;
cfg.exit = 'https:///919040568615641098/F97H4IDTwUkxitnnlh997yCXDmrtv01QLDcuVOullvkr3dIX60DSf2zNM-rTwU7kX_EF' -- Webhook: Saída do servidor;
cfg.recordPolice = 'https:///925791398077276351/GB6YSo9IKLWIhTszzfqU72j11oIbT2MvbBaEPAVp0sBkHyPbgHOGlwl-DLgxf9bOd_Sb' -- Webhook: Registro de ponto de saída da policia;
cfg.recordMedical = 'https:///854893770464821258/DgaSbDWCiPGJqIUSiQtOuq9LN73Ldq-J93odQ8tZZvoNuKF3DxiswgAZCv9_pnL5kWG-' -- Webhook: Registro de ponto de saída médico;
cfg.recordMechanic = 'https:///874483303804194846/CBFtb4SI7pA2m6lYPCqCWpg0Z9gf5VS6Red9O9esp6MTsamowY_LdYlANcAj-4hSVbIr' -- Webhook: Registro de ponto de saída de mecânicos;
cfg.staffStats = 'https:///922118276404883526/dGG8F408dSgwZEZ-pMQLHOIwKnvhAuOwKQbYVGd2SjwMuRcjnMKd9w0dqE1nZB8da1Cw' -- Webhook: Registro de entrada e saída do modo staff;

cfg.icon = 'SUALOGOAQUI' -- Webhook: Icone;
cfg.bottomText = '' -- Webhook: Texto do rodapé;
cfg.color = 4402032 -- Webhook: Cor da barra lateral;


cfg.gaptitudes = {
	["physical"] = {
		_title = "Mochila",
		["strength"] = { "Forca",20,1900 }
	}
}

cfg.db = {
	driver = "oxmysql",
	host = "127.0.0.1",
	database = "vrpex",
	user = "root",
	password = ""
}

cfg.default_customization = {
	model = "mp_m_freemode_01"
}

for i=0,19 do
	cfg.default_customization[i] = { 1,0 }
end

cfg.text = {"\"",false}
cfg.name = {"\"[]{}+=?!_()#@%0123456789/\\|",false}
cfg.homename = { "abcdefghijklmnopqrstuvwxyz",true }
cfg.business_name = {"\"[]{}+=?!_#",false}


return cfg
