local fome = 100
local sede = 100

-- Recebe atualizações do servidor
RegisterNetEvent("vrp_needs:updateStatus")
AddEventHandler("vrp_needs:updateStatus", function(newFome, newSede)
    fome = newFome
    sede = newSede
end)

-- Thread para exibir HUD
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1)
        
        -- Desenha as barras na tela
        DrawRect(0.885, 0.95, 0.130, 0.010, 0, 0, 0, 200)
        DrawRect(0.885, 0.97, 0.130, 0.010, 0, 0, 0, 200)
        
        -- Barra de Fome (Amarela)
        local fomeWidth = (fome * 0.130) / 100
        DrawRect(0.885 - (0.130 - fomeWidth) / 2, 0.95, fomeWidth, 0.008, 255, 255, 0, 255)
        
        -- Barra de Sede (Azul)
        local sedeWidth = (sede * 0.130) / 100
        DrawRect(0.885 - (0.130 - sedeWidth) / 2, 0.97, sedeWidth, 0.008, 0, 150, 255, 255)
        
        -- Textos
        DrawText("Fome: " .. math.floor(fome) .. "%", 0.805, 0.945, 0.3, 4, false, true)
        DrawText("Sede: " .. math.floor(sede) .. "%", 0.805, 0.965, 0.3, 4, false, true)
    end
end)