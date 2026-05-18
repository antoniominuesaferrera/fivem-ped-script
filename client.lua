-- ========================================
-- SCRIPT PRINCIPAL DE PEDS - CLIENTE
-- ========================================

local CreatedPeds = {}
local PedRange = 50.0 -- Rango para detectar peds cercanos

-- Función para cargar modelo
local function LoadModel(model)
    local modelHash = GetHashKey(model)
    RequestModel(modelHash)
    local timeout = 0
    while not HasModelLoaded(modelHash) and timeout < 10000 do
        Wait(100)
        timeout = timeout + 100
    end
    if HasModelLoaded(modelHash) then
        return modelHash
    end
    return nil
end

-- Función para crear ped
local function CreatePed(pedType)
    local pedConfig = Config.Peds[string.lower(pedType)]
    
    if not pedConfig then
        TriggerEvent('chat:addMessage', {
            args = {"ERROR", string.format(Config.Messages.invalidPed, pedType)}
        })
        return false
    end
    
    local playerCoords = GetEntityCoords(PlayerPedId())
    local forward = GetEntityForwardVector(PlayerPedId())
    local spawnCoords = {
        x = playerCoords.x + forward.x * Config.SpawnDistance,
        y = playerCoords.y + forward.y * Config.SpawnDistance,
        z = playerCoords.z
    }
    
    local modelHash = LoadModel(pedConfig.model)
    if not modelHash then
        TriggerEvent('chat:addMessage', {
            args = {"ERROR", "No se pudo cargar el modelo del ped"}
        })
        return false
    end
    
    local ped = CreatePed(4, modelHash, spawnCoords.x, spawnCoords.y, spawnCoords.z, pedConfig.heading, true, false)
    
    if ped then
        table.insert(CreatedPeds, ped)
        TriggerEvent('chat:addMessage', {
            args = {"PED SCRIPT", string.format(Config.Messages.pedCreated, pedConfig.label)}
        })
        
        -- Hacer el ped invulnerable (opcional, comentar si no quieres)
        SetBlockingOfNonTemporaryEvents(ped, true)
        
        if Config.EnablePedMovement then
            TaskStartScenarioInPlace(ped, "WORLD_HUMAN_STUPOR", 0, true)
        end
        
        ReleaseModelRequest(modelHash)
        return true
    end
    
    ReleaseModelRequest(modelHash)
    return false
end

-- Función para eliminar todos los peds
local function DeleteAllPeds()
    local count = 0
    for i = 1, #CreatedPeds do
        if DoesEntityExist(CreatedPeds[i]) then
            DeleteEntity(CreatedPeds[i])
            count = count + 1
        end
    end
    CreatedPeds = {}
    
    TriggerEvent('chat:addMessage', {
        args = {"PED SCRIPT", string.format(Config.Messages.allPedsDeleted, count)}
    })
end

-- Función para eliminar peds cercanos
local function DeleteNearbyPeds()
    local playerCoords = GetEntityCoords(PlayerPedId())
    local deletedCount = 0
    
    for i = #CreatedPeds, 1, -1 do
        if DoesEntityExist(CreatedPeds[i]) then
            local pedCoords = GetEntityCoords(CreatedPeds[i])
            local distance = #(playerCoords - pedCoords)
            
            if distance < PedRange then
                DeleteEntity(CreatedPeds[i])
                table.remove(CreatedPeds, i)
                deletedCount = deletedCount + 1
            end
        else
            table.remove(CreatedPeds, i)
        end
    end
    
    if deletedCount > 0 then
        TriggerEvent('chat:addMessage', {
            args = {"PED SCRIPT", string.format(Config.Messages.nearbyPedsDeleted, deletedCount)}
        })
    else
        TriggerEvent('chat:addMessage', {
            args = {"ERROR", Config.Messages.noPedsNearby}
        })
    end
end

-- Comando: /ped [tipo]
RegisterCommand('ped', function(source, args, rawCommand)
    if #args == 0 then
        local pedTypes = ""
        for k, v in pairs(Config.Peds) do
            pedTypes = pedTypes .. k .. ", "
        end
        pedTypes = string.sub(pedTypes, 1, -3) -- Eliminar última coma
        TriggerEvent('chat:addMessage', {
            args = {"ERROR", string.format(Config.Messages.syntax, pedTypes)}
        })
        return
    end
    
    local pedType = args[1]
    CreatePed(pedType)
end, false)

-- Comando: /pedlimpiar
RegisterCommand('pedlimpiar', function(source, args, rawCommand)
    DeleteAllPeds()
end, false)

-- Comando: /pedcercano
RegisterCommand('pedcercano', function(source, args, rawCommand)
    DeleteNearbyPeds()
end, false)

-- Limpiar peds al desconectar
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        DeleteAllPeds()
    end
end)

-- Limpiar peds no válidos periódicamente
SetInterval(function()
    for i = #CreatedPeds, 1, -1 do
        if not DoesEntityExist(CreatedPeds[i]) then
            table.remove(CreatedPeds, i)
        end
    end
end, 5000) -- Cada 5 segundos