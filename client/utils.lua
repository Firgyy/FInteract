local textures = require 'shared.settings'.Textures
local settings = require 'shared.settings'

local selectDotSize = settings.SpriteSizes and settings.SpriteSizes.selectDot or { width = 0.015, height = 0.015 }
local selectDotConfig = settings.SelectDot or {
    position = { x = 0.018, y = 0.0 },
    rowOffset = 0.03,
    verticalOffset = -0.015,
    spriteY = 0.014
}

local SetTextScale = SetTextScale
local SetTextFont = SetTextFont
local SetTextColour = SetTextColour
local BeginTextCommandDisplayText = BeginTextCommandDisplayText
local SetTextCentre = SetTextCentre
local AddTextComponentSubstringPlayerName = AddTextComponentSubstringPlayerName
local SetTextJustification = SetTextJustification
local EndTextCommandDisplayText = EndTextCommandDisplayText
local SetScriptGfxAlignParams = SetScriptGfxAlignParams
local SetDrawOrigin = SetDrawOrigin
local ResetScriptGfxAlign = ResetScriptGfxAlign
local DrawSprite = DrawSprite
local ClearDrawOrigin = ClearDrawOrigin

local utils = {}

function utils.getOptionsWidth(options)
    local width = 0.0

    if options and type(options) == 'table' then
        for i = 1, #options do
            local data = options[i]
            local factor = (string.len(data.label or '')) / 370
            local newWidth = 0.03 + factor

            if newWidth > width then
                width = newWidth
            end
        end
    end

    return width
end

function utils.drawOption(coords, text, spriteDict, spriteName, row, width, showDot, alpha)
    SetScriptGfxAlignParams((showDot == true and 0.03 or 0.018) + (width / 2), row * 0.03 - 0.0125, 0.0, 0.0)
    SetTextScale(0, 0.3)
    SetTextFont(4)
    SetTextColour(255, 255, 255, alpha)
    BeginTextCommandDisplayText('STRING')
    SetTextCentre(true)
    AddTextComponentSubstringPlayerName(text)
    SetDrawOrigin(coords.x, coords.y, coords.z, 0)
    SetTextJustification(0)
    EndTextCommandDisplayText(0.0, 0.0)
    ResetScriptGfxAlign()

    SetScriptGfxAlignParams((showDot == true and 0.03 or 0.018) + (width / 2), row * 0.03 - 0.015, 0.0, 0.0)
    DrawSprite(spriteDict, spriteName, 0.0, 0.014, width, 0.025, 0.0, 255, 255, 255, alpha)
    ResetScriptGfxAlign()

    if showDot then
        local newSpritename = spriteName == textures.selected and textures.select_opt or textures.unselect_opt
        -- Position du point de sélection : configurable via settings.lua
        local dotX = selectDotConfig.position.x
        local dotY = (row * selectDotConfig.rowOffset) + selectDotConfig.verticalOffset
        SetScriptGfxAlignParams(dotX, dotY, 0.0, 0.0)
        -- Point de sélection : utilise les valeurs de la config (taille et position Y du sprite)
        DrawSprite(spriteDict, newSpritename, 0.0, selectDotConfig.spriteY, selectDotSize.width, selectDotSize.height, 0.0, 255, 255, 255, alpha)
        ResetScriptGfxAlign()
    end

    ClearDrawOrigin()
end

return utils

