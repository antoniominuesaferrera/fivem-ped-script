-- ========================================
-- CONFIGURACIÓN DE PEDS
-- ========================================

Config = {}

-- Distancia a la que se crean los peds (en metros)
Config.SpawnDistance = 2.0

-- Activar movimiento de peds
Config.EnablePedMovement = true

-- Tipos de peds disponibles
Config.Peds = {
    ['police'] = {
        model = 'a_m_m_business_1',
        heading = 0.0,
        animation = 'idle',
        label = 'Policía'
    },
    ['medic'] = {
        model = 'a_m_m_business_2',
        heading = 0.0,
        animation = 'idle',
        label = 'Paramédico'
    },
    ['vagos'] = {
        model = 'a_m_m_business_3',
        heading = 0.0,
        animation = 'idle',
        label = 'Vago'
    },
    ['male'] = {
        model = 'a_m_m_business_4',
        heading = 0.0,
        animation = 'idle',
        label = 'Hombre de Negocios'
    },
    ['female'] = {
        model = 'a_f_m_business_2',
        heading = 0.0,
        animation = 'idle',
        label = 'Mujer de Negocios'
    }
}

-- Mensajes personalizados
Config.Messages = {
    pedCreated = '^2[PED SCRIPT]^7 Ped creado: %s',
    pedDeleted = '^2[PED SCRIPT]^7 Ped eliminado correctamente',
    allPedsDeleted = '^2[PED SCRIPT]^7 Todos los peds han sido eliminados (%d)',
    nearbyPedsDeleted = '^2[PED SCRIPT]^7 Peds cercanos eliminados (%d)',
    invalidPed = '^1[ERROR]^7 Tipo de ped inválido: %s',
    syntax = '^1[ERROR]^7 Uso: /ped [tipo] - Tipos: %s',
    noPedsNearby = '^1[ERROR]^7 No hay peds cercanos'
}