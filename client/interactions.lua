local utils = require 'client.utils'

local interactions = {}
local api = {}
local cachedMaxDistance = 0
local cachedMaxDistanceSquared = 0

-- Export pour vérifier s'il y a des interactions
function api.hasInteractions()
    return #interactions > 0
end

local function updateMaxDistance()
    cachedMaxDistance = 0
    for i = 1, #interactions do
        local dist = interactions[i].distance or 10.0
        if dist > cachedMaxDistance then
            cachedMaxDistance = dist
        end
    end
    cachedMaxDistance = cachedMaxDistance * 1.5 -- Marge de 50%
    cachedMaxDistanceSquared = cachedMaxDistance * cachedMaxDistance
end

local function generateUUID()
    return ('xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'):gsub('[xy]', function(c)
        local v = (c == 'x') and math.random(0, 0xf) or math.random(8, 0xb)
        return ('%x'):format(v)
    end)
end

---@param data table { id?, coords, options, distance?, interactDst? }
---@return string|nil id
function api.addInteraction(data)
    if not data or not data.options then return end

    if type(data.options) ~= 'table' then
        data.options = { data.options }
    end

    local id = data.id or generateUUID()
    local interactionDistance = data.distance or 5.0

    local dataTable = {
        id = id,
        coords = data.coords,
        width = utils.getOptionsWidth(data.options),
        options = data.options,
        distance = interactionDistance,
        interactDst = data.interactDst or 1.0,
        resource = GetInvokingResource()
    }

    interactions[#interactions + 1] = dataTable
    
    -- Mettre à jour le cache si la nouvelle distance est plus grande
    if interactionDistance * 1.5 > cachedMaxDistance then
        updateMaxDistance()
    end

    return id
end

---@param id string
function api.removeInteraction(id)
    if id then
        for i = #interactions, 1, -1 do
            if interactions[i].id == id then
                table.remove(interactions, i)
                -- Réinitialiser le cache pour recalculer au prochain appel
                cachedMaxDistance = 0
                cachedMaxDistanceSquared = 0
                return
            end
        end
    end
end

function api.getNearbyInteractions()
    -- Si aucune interaction, retour immédiat
    if #interactions == 0 then
        return {}, 0
    end
    
    local options = {}
    local amount = 0
    local playercoords = GetEntityCoords(cache.ped)
    
    -- Utiliser la distance maximale en cache (évite recalcul)
    if cachedMaxDistanceSquared == 0 then
        updateMaxDistance()
    end

    for i = 1, #interactions do
        local interaction = interactions[i]
        local coords = interaction.coords
        
        -- Calcul rapide avec distance au carré (évite sqrt)
        local dx = coords.x - playercoords.x
        local dy = coords.y - playercoords.y
        local dz = coords.z - playercoords.z
        local distanceSquared = dx*dx + dy*dy + dz*dz
        
        -- Vérification rapide : si trop loin, on skip (évite 99% des calculs inutiles)
        if distanceSquared <= cachedMaxDistanceSquared then
            local interactionDistanceSquared = interaction.distance * interaction.distance
            
            -- Vérification précise avec la distance de l'interaction
            if distanceSquared <= interactionDistanceSquared then
                -- Calcul de la vraie distance seulement si nécessaire
                local distance = math.sqrt(distanceSquared)
                
                amount += 1
                options[amount] = {
                    id = interaction.id,
                    coords = coords,
                    options = interaction.options,
                    curDist = distance,
                    interactDst = interaction.interactDst,
                    width = interaction.width,
                }
            end
        end
    end

    if amount > 1 then
        table.sort(options, function(a, b)
            return a.curDist < b.curDist
        end)
    end

    return options, amount
end

AddEventHandler('onClientResourceStop', function(resource)
    local removed = false
    for i = #interactions, 1, -1 do
        if interactions[i].resource == resource then
            table.remove(interactions, i)
            removed = true
        end
    end
    -- Réinitialiser le cache si des interactions ont été supprimées
    if removed then
        cachedMaxDistance = 0
        cachedMaxDistanceSquared = 0
    end
end)

return api

