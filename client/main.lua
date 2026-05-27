local interactions = require 'client.interactions'
local utils = require 'client.utils'
local settings = require 'shared.settings'
local playerState = LocalPlayer.state
local disableInteraction = false

-- Taille des sprites depuis la config
local pinSize = settings.SpriteSizes and settings.SpriteSizes.pin or { width = 0.010, height = 0.025 }
local interactSize = settings.SpriteSizes and settings.SpriteSizes.interact or { width = 0.0185, height = 0.0333 }

-- Cache natives
local SetDrawOrigin = SetDrawOrigin
local DrawSprite = DrawSprite
local ClearDrawOrigin = ClearDrawOrigin
local Wait = Wait
local IsControlJustPressed = IsControlJustPressed
local SetScriptGfxAlignParams = SetScriptGfxAlignParams
local ResetScriptGfxAlign = ResetScriptGfxAlign
local IsNuiFocused = IsNuiFocused
local IsPedDeadOrDying = IsPedDeadOrDying
local IsPedCuffed = IsPedCuffed
local GetScreenCoordFromWorldCoord = GetScreenCoordFromWorldCoord

local selected = settings.Textures.selected
local unselected = settings.Textures.unselected
local interact = settings.Textures.interact
local pin = settings.Textures.pin

local currentSelection = 1
local currentInteraction = 0
local currentAlpha = 255

local math_max = math.max
local math_min = math.min

local nearby, nearbyAmount = {}, 0

local function createOption(coords, option, id, width, showDot, alpha)
    utils.drawOption(coords, option.label, 'lfinteract_txd', currentSelection == id and selected or unselected, id - 1, width, showDot, alpha)
end

local function CreateInteractions()
    for i = 1, nearbyAmount do
        local interaction = nearby[i]

        if interaction then
            local coords = interaction.coords
            local isPrimary = i == 1

            if isPrimary and currentInteraction ~= interaction.id then
                currentInteraction = interaction.id
                currentAlpha = 255
                currentSelection = 1
            end

            if GetScreenCoordFromWorldCoord(coords.x, coords.y, coords.z) then
                local isClose = isPrimary and (interaction.curDist <= interaction.interactDst)

                if isPrimary and currentAlpha < 0 then
                    local options = interaction.options
                    local alpha = currentAlpha * -1

                    SetScriptGfxAlignParams(0.0, 0.0, 0.0, 0.0)
                    SetDrawOrigin(coords.x, coords.y, coords.z)
                    DrawSprite('lfinteract_txd', interact, 0, 0, interactSize.width, interactSize.height, 0, 255, 255, 255, alpha)
                    ResetScriptGfxAlign()

                    local optionAmount = #options
                    local showDot = optionAmount > 1

                    for j = 1, optionAmount do
                        createOption(coords, options[j], j, interaction.width, showDot, alpha)
                    end

                    if currentSelection > optionAmount then
                        currentSelection = optionAmount
                    end

                    -- Navigation haut/bas
                    if currentSelection ~= 1 and (IsControlJustPressed(0, 172) or IsControlJustPressed(0, 15)) then
                        currentSelection -= 1
                    elseif currentSelection ~= optionAmount and (IsControlJustPressed(0, 173) or IsControlJustPressed(0, 14)) then
                        currentSelection += 1
                    end

                    -- Interaction E
                    if isClose and IsControlJustPressed(0, 38) then
                        local option = options[currentSelection]

                        if option then
                            if option.action then
                                pcall(option.action, interaction.coords, option.args)
                            elseif option.serverEvent then
                                TriggerServerEvent(option.serverEvent, option.args)
                            elseif option.event then
                                TriggerEvent(option.event, option.args)
                            end
                        end
                    end

                else
                    SetDrawOrigin(coords.x, coords.y, coords.z + 0.05)
                    -- Pin : utilise les valeurs de la config (ajuste dans settings.lua selon ton image)
                    DrawSprite('lfinteract_txd', pin, 0, 0, pinSize.width, pinSize.height, 0, 255, 255, 255, isPrimary and currentAlpha or 255)
                end

                ClearDrawOrigin()

                if isPrimary then
                    if isClose then
                        currentAlpha = math_max(-255, currentAlpha - 10)
                    else
                        currentAlpha = math_min(255, currentAlpha + 10)
                    end
                end
            end
        end
    end
end

local function isDisabled()
    if playerState.interactionsDisabled then
        return true
    end

    if settings.Disable.onDeath and (IsPedDeadOrDying(cache.ped) or playerState.isDead) then
        return true
    end

    if settings.Disable.onNuiFocus and IsNuiFocused() then
        return true
    end

    if settings.Disable.onVehicle and cache.vehicle then
        return true
    end

    if settings.Disable.onHandCuff and IsPedCuffed(cache.ped) then
        return true
    end

    return false
end

-- Thread rapide : Rendu
CreateThread(function()
    lib.requestStreamedTextureDict('lfinteract_txd')

    while true do
        local wait = 500

        if nearbyAmount > 0 and not disableInteraction then
            wait = 0
            CreateInteractions()
        end

        Wait(wait)
    end
end)

-- Thread lent : Détection
CreateThread(function()
    while true do
        local waitTime = 250
        
        disableInteraction = isDisabled()

        if disableInteraction then
            nearby, nearbyAmount = {}, 0
            waitTime = 1000 -- Attendre plus longtemps si désactivé
        else
            nearby, nearbyAmount = interactions.getNearbyInteractions()
            
            -- Si aucune interaction proche, attendre un peu plus longtemps
            if nearbyAmount == 0 then
                waitTime = 500
            end
        end

        Wait(waitTime)
    end
end)

-- ========================================
-- EXPORTS
-- ========================================

exports('AddInteraction', function(data)
    return interactions.addInteraction(data)
end)

exports('RemoveInteraction', function(id)
    return interactions.removeInteraction(id)
end)

exports('Disable', function(state)
    playerState:set('interactionsDisabled', state, false)
end)

