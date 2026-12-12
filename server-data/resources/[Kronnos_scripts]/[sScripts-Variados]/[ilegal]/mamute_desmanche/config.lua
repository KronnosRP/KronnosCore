cfg = {}

-------------

---- Se o veiculo estiver como "exclusive" irá receber a porcentagem como veiculo vip, caso contrário irá receber a do veiculo comum!.

cfg.porcentagem_veiculocomum = 0.35 --- Este valor é mutiplicado pelo valor do veiculo e entregue em dinheirosujo!

cfg.porcentagem_veiculovip = 0.50 --- O player irá receber metade do valor do veículo em dinheirosujo, caso abaixe, irá receber menos, caso aumente, irá receber mais!

-------------

cfg.table = {

--------------------------------------------------- 
    ['none'] = { ----- Não apagar nem alterar!  ---
    ['inicio'] = vec3(0,0,0),
    ['local_ferramentas'] = vec3(0,0,0),
    ['local_finalizar'] = vec3(0,0,0)
                           ---
    }, ----- Não mexer!                         ---   
--------------------------------------------------- ---> Alterar / Criar apenas daqui em diante.

    ['Furius'] = {

        ['precisa_de_item'] = false, --- Caso coloque true, é necessário ter o item na mochila para iniciar!

        ['itens_necessarios'] = {
            [1] = { item = 'lockpick', qtd = 5 } --- Voce pode colocar quantos itens quiser, apenas acrescentar.
        },

        ['permissao'] = 'staff.permissao',

        ['inicio'] = vec3(472.2, -1310.84, 29.22),

        ['local_veiculo'] = vec3(480.81, -1317.45, 29.21),

        ['local_ferramentas'] = vector4(472.2, -1310.84, 29.22,108.66), ----- X, Y, Z, H

        ['local_finalizar'] = vec3(472.2, -1310.84, 29.22),

        ['log_webhook'] = "" --- Coloque o link de sua webhook do discord aqui
    
    },

    ['franca'] = {

        ['precisa_de_item'] = false,

        ['itens_necessarios'] = {
            [1] = { item = 'lockpick', qtd = 2 }
        },

        ['permissao'] = 'Franca.permissao',

        ['inicio'] = vec3(-2418.23, 1763.34, 187.97),

        ['local_veiculo'] = vec3(-2417.82, 1754.0, 188.04),

        ['local_ferramentas'] = vector4(-2416.99, 1761.43, 187.97,316.48),

        ['local_finalizar'] = vec3(-2416.99, 1761.43, 187.97),
    
        ['log_webhook'] = ""

    }


}

-------------------------------------------------------------- Config adicional / extra

cfg.desmanchar_proprio_veiculo = true  --- Coloque true para permitir que desmanchem o próprio veiculo / false para não poder.

cfg.desmanchar_veiculo_trabalho = false --- Coloque true para permitir que desmanchem veiculos de trabalho / false para não poder.











