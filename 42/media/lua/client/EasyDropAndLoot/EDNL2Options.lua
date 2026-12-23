-- --- Easy Drop'n'Loot ---

require "EDNLInit"

local config = {
    lootKey = nil,
    dropKey = nil,
    hideLootKey = nil,
    hideDropKey = nil,
    modKey = nil,
    dropOffset = nil,
    lootOffset = nil,
    showOldButtons = nil,
    hideTooltips = nil
}

local function createEDNLConfigOptions()
    -- create mod menu options
    local options = PZAPI.ModOptions:create("EDNLOptions", "Easy Drop'n'Loot")
    config.modKey = options:addKeyBind("EDNLOptionsModKey", getText("UI_mod_button"), Keyboard.KEY_NONE, getText("UI_mod_button_tooltip"))
    config.dropKey = options:addKeyBind("EDNLOptionsDropKey", getText("UI_drop_items_button"), Keyboard.KEY_NONE, getText("UI_drop_items_button_tooltip"))
    config.lootKey = options:addKeyBind("EDNLOptionsLootKey", getText("UI_loot_items_button"), Keyboard.KEY_NONE, getText("UI_loot_items_button_tooltip"))
    config.hideDropKey = options:addTickBox("EDNLOptionsHideDropKey", getText("UI_hide_drop_key"), false, getText("UI_hide_drop_key_tooltip"))
    config.hideLootKey = options:addTickBox("EDNLOptionsHideLootKey", getText("UI_hide_loot_key"), false, getText("UI_hide_loot_key_tooltip"))
    config.dropOffset = options:addSlider("EDNLOptionsDropOffset", getText("UI_drop_offset"), -1000, 1000, 1, 0, getText("UI_drop_offset_tooltip"))
    config.lootOffset = options:addSlider("EDNLOptionsLootOffset", getText("UI_loot_offset"), -1000, 1000, 1, 0, getText("UI_loot_offset_tooltip"))
    config.showOldButtons = options:addTickBox("EDNLOptionsShowOldButtons", getText("UI_show_old_buttons"), false, getText("UI_show_old_buttons_tooltip"))
    config.hideTooltips = options:addTickBox("EDNLOptionsHideTooltips", getText("UI_hide_tooltips"), false, getText("UI_hide_tooltips_tooltip"))
end

createEDNLConfigOptions()

local function isModKeyPressed(key) 
    if config.modKey and key == config.modKey:getValue() then
        return true
    end
    return false
end

local function isModKeyRequired() 
    if config.modKey then
        return config.modKey:getValue() ~= Keyboard.KEY_NONE
    end
    return false
end

local modKeyPressed = false

local function onEDNLKeyKeepPressed(key)        
    modKeyPressed = isModKeyPressed(key)
end

local function onEDNLKeyPressed(key)    

    -- check if mod key is pressed
    if isModKeyRequired() and modKeyPressed == false then
        -- if mod key is required but not pressed - do nothing        
        return
    end

    -- loot key
    if config.lootKey and key == config.lootKey:getValue() then     
        local player = getPlayer()
        if (player) then
            local playerIndex = player:getPlayerNum()            
            EDNL_lootItems(playerIndex)
        end
    end
    -- drop key
    if config.dropKey and key == config.dropKey:getValue() then        
        local player = getPlayer()
        if (player) then
            local playerIndex = player:getPlayerNum()            
            EDNL_dropItems(playerIndex)
        end
    end
end

Events.OnKeyKeepPressed.Add(onEDNLKeyKeepPressed)
Events.OnKeyPressed.Add(onEDNLKeyPressed)

-- check if loot key is hidden
function EDNL_isLootKeyHidden()
    if config.hideLootKey then
        return config.hideLootKey:getValue()
    end
    return false
end

-- check if drop key is hidden
function EDNL_isDropKeyHidden()
    if config.hideDropKey then
        return config.hideDropKey:getValue()
    end
    return false
end

-- check if showing old buttons is enabled
function EDNL_isShowOldButtonsEnabled()
    if config.showOldButtons then
        return config.showOldButtons:getValue()
    end
    return false
end

-- check if showing tooltips is enabled
function EDNL_isShowTooltipsEnabled()
    if config.hideTooltips then
        return not config.hideTooltips:getValue()
    end
    return true
end