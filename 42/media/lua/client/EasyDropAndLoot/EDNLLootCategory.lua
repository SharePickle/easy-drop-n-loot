--- Easy Drop'n'Loot ---

require "ISUI/LootWindow/ISLootWindowContainerControls"
require "ISUI/LootWindow/ISLootWindowObjectControlHandler"
require "EDNLInit"
require "EDNLOptions"

ISLootWindowObjectControlHandler_EDNLLootCategory = ISLootWindowObjectControlHandler:derive("ISLootWindowObjectControlHandler_EDNLLootCategory")
local Handler = ISLootWindowObjectControlHandler_EDNLLootCategory

function Handler:shouldBeVisible()
    if getCore():isTutorial() then return false end
    return not self.container:isEmpty()
end

function Handler:getControl()
    self.control = self:getButtonControl(getText("UI_loot_items_button"))
    if EDNL_isShowTooltipsEnabled() then
        self.control:setTooltip(getText("UI_loot_items_button_tooltip"))
    end
    self.control:setOnMouseOverFunction(self.onMouseOverButton)
    self.control:setOnMouseOutFunction(self.onMouseOutButton)    
    return self.control
end

function Handler:perform()
    if isGamePaused() then return end
	EDNL_lootItems(self.playerNum)
end

function Handler:onMouseOverButton(button, x, y)
    if not self.isMouseOver or self:wasInventoryUpdated() or self:wasLootUpdated() then
        self.isMouseOver = true
        local playerData = getPlayerData(self.playerNum)
        local playerInventory = playerData.playerInventory.inventory -- currently selected player container (e.g., player's duffel bag, plastic bag, key ring, own inventory etc.)
        local lootInventory = playerData.lootInventory.inventory -- currently selected loot container (e.g., shelf, fridge, crate, floor etc.)        
        local items = playerInventory:getItems()
        local _, itemsToTransferMap = EDNL_getItemsByCategories(items, self.playerNum, lootInventory, playerInventory)
        self.ednlItemsToLoot = itemsToTransferMap
    end
    self.lootWindow.inventoryPane:setItemsToHighlight(self.control, self.ednlItemsToLoot)
end

function Handler:wasInventoryUpdated()
    local inventoryWindow = getPlayerInventory(self.playerNum)
    if inventoryWindow.inventoryPane.refreshContainerCount ~= self.inventoryContainerCount then
        self.inventoryContainerCount = inventoryWindow.inventoryPane.refreshContainerCount or 0
        return true
    end
    return false
end

function Handler:wasLootUpdated()
    if self.lootWindow.inventoryPane.refreshContainerCount ~= self.inventoryContainerCount then
        self.inventoryContainerCount = self.lootWindow.inventoryPane.refreshContainerCount or 0
        return true
    end
    return false
end

function Handler:onMouseOutButton(button, dx, dy)
    if self.isMouseOver then
        self.lootWindow.inventoryPane:setItemsToHighlight(self.control, nil)
        self.isMouseOver = false
    end
end

function Handler:new()
    local o = ISLootWindowObjectControlHandler.new(self)
    return o
end

ISLootWindowContainerControls.AddHandler(ISLootWindowObjectControlHandler_EDNLLootCategory)