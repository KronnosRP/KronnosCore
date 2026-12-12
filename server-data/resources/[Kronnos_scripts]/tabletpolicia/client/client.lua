--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso tabletpolicia: client.lua.

==========================================================
]]
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")

local isTabletOpen = false
local comandoTablet = (Config and Config.Comando) or "tabletpolicia"

function startTabletAnim()
    RequestAnimDict("amb@world_human_seat_wall_tablet@female@base")
    while not HasAnimDictLoaded("amb@world_human_seat_wall_tablet@female@base") do Citizen.Wait(1) end
    TaskPlayAnim(PlayerPedId(), "amb@world_human_seat_wall_tablet@female@base", "base", 8.0, -8.0, -1, 50, 0, false, false, false)
end

function stopTabletAnim()
    ClearPedTasks(PlayerPedId())
end

RegisterCommand(comandoTablet, function()
    TriggerServerEvent("tablet:requestDashboard")
end)

RegisterNetEvent("tablet:openUI")
AddEventHandler("tablet:openUI", function(data)
    isTabletOpen = true
    SetNuiFocus(true, true)
    startTabletAnim()
    local crimes = (Config and Config.Crimes) or {"Erro Config"}
    SendNUIMessage({ action = "open", dashboard = data, crimesList = crimes })
end)

RegisterNUICallback("close", function(data, cb)
    isTabletOpen = false
    SetNuiFocus(false, false)
    stopTabletAnim()
    cb("ok")
end)

-- Callbacks
RegisterNUICallback("searchPerson", function(data, cb) TriggerServerEvent("tablet:searchPerson", data.id); cb("ok") end)
RegisterNUICallback("saveBoletim", function(data, cb) TriggerServerEvent("tablet:saveBoletim", data); cb("ok") end)
RegisterNUICallback("getRegistros", function(data, cb) TriggerServerEvent("tablet:getRegistros"); cb("ok") end)
RegisterNUICallback("getOficiais", function(data, cb) TriggerServerEvent("tablet:getOficiais"); cb("ok") end)
RegisterNUICallback("applyFine", function(data, cb) TriggerServerEvent("tablet:applyFine", data); cb("ok") end)
RegisterNUICallback("applyJail", function(data, cb) TriggerServerEvent("tablet:applyJail", data); cb("ok") end)
RegisterNUICallback("getPersonHistory", function(data, cb) TriggerServerEvent("tablet:getPersonHistory", data.id); cb("ok") end)

-- Listeners
RegisterNetEvent("tablet:receiveSearchResult")
AddEventHandler("tablet:receiveSearchResult", function(data) SendNUIMessage({ action = "updateSearch", result = data }) end)
RegisterNetEvent("tablet:boletimSaved")
AddEventHandler("tablet:boletimSaved", function() SendNUIMessage({ action = "boletimSuccess" }) end)
RegisterNetEvent("tablet:receiveRegistros")
AddEventHandler("tablet:receiveRegistros", function(data) SendNUIMessage({ action = "updateRegistros", lista = data }) end)
RegisterNetEvent("tablet:receivePersonHistory")
AddEventHandler("tablet:receivePersonHistory", function(data) SendNUIMessage({ action = "openHistory", lista = data }) end)
RegisterNetEvent("tablet:receiveOficiais")
AddEventHandler("tablet:receiveOficiais", function(data) SendNUIMessage({ action = "updateOficiais", lista = data }) end)