Config = {}

config = {
	cliente = "MEOOVO", --------------- Coloque o nome de quem adquiriu o script
	nomeempresa = "Vanilla", ----------- OBS: não altera em nada alem do nome da empresa no BANCO de dados. (recomendado nao alterar se nao adicionara um novo valor no BD)
	moneydancarina = 100, -------- Dinheiro que o player paga para as dançarinas
	moneyparticular = 100, -------- Dinheiro que o player paga nas danças particular
	porcentagemdancarina = 0.5, -------- Porcentagem  do dinheiro das dancarinas que vai para o lucro da empresa ( 0.5 = 50% dos lucros )
	porcentagemparticular = 0.7, -------- Porcentagem  do dinheiro das danças particular que vai para o lucro da empresa ( 0.8 = 80% dos lucros )
	dinheirosujo = false, ------------- se tiver true o saque vai ser em dinheiro sujo
	itemdinheirosujo = "dinheirosujo", ------------- Nome do item do dinheiro sujo da sua base caso acima seja TRUE.
	permissao = "admin,permissao", ------------ permissao para sacar os lucros da empresa
	logsaque = "" ------------ Link do seu Webhook
}

--=================== DANÇARINAS (NÃO MEXER)===============================

Config.dancarina1 = {
	{x = 104.41, y = -1288.28, z = 22.08, heading = 308.5} ---------- tubo esquerda
}
Config.dancarina2 = {
	{x = 113.83, y = -1295.83, z = 22.08, heading = 308.5} ---------- tubo direita
}
-- Config.dancarina3 = {
-- 	{x = 108.6, y = -1295.42, z = 22.08, heading = 250.10}-------------- DUPLA 1  entrada      103.48,-936.02,87.96
-- }
-- Config.dancarina4 = {
-- 	{x = 104.63, y = -1291.65, z = 29.35, heading = 251.5}
-- }
Config.dancarina5 = { 
	{x = 106.08, y = -1280.33, z = 22.92, heading = 30.0} ,
	{x = 96.58, y = -1285.62, z = 22.92, heading = 30.0} ,--   112.05,-1283.01,28.26    
}
Config.dancarina51 = {
	{x = 121.03, y = -1285.26, z = 28.57, heading = 30.0},
	{x = 108.12, y = -911.36, z = 91.56, heading = 120.52}  -----['x'] = 108.12, ['y'] = -911.36, ['z'] = 91.56, ['h'] = 120.52
}
Config.dancarina6 = {
	{x =  103.75, y = -1290.3, z =29.23, heading = 262.5},
	{x = -2791.19, y = 3030.2, z = 10.22, heading = 31.52}   -- casa da praia
}
Config.dancarina7 = {
	{x = 122.7, y = -1288.1, z = 27.69, heading = 29.07}
}
Config.dancarina71 = {
	{x = 115.8, y = -1283.56, z = 27.23, heading = 29.07}    -- 115.8,-1283.56,28.26 ----------- -2791.19,3030.2,10.22
}
-- Config.dancarina8 = {
-- 	{x = 108.81, y = -1289.0, z = 29.28, heading = 308.5}
-- }
Config.dancarina9 = {
	{x = 123.39, y = -1294.69, z = 28.8, heading = 50.05},
	{x = 104.82, y = -933.6, z = 88.39, heading = 266.72} -------------- DUPLA 2                  ['x'] = 104.82, ['y'] = -933.6, ['z'] = 88.39, ['h'] = 266.72
}
