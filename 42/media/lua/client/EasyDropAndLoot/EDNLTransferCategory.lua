--- Easy Drop'n'Loot ---

require "ISUI/InventoryWindow/ISInventoryWindowContainerControls"
require "ISUI/InventoryWindow/ISInventoryWindowControlHandler"
require "EDNLInit"
require "EDNLOptions"

ISInventoryWindowControlHandler_EDNLTransferCategory = ISInventoryWindowControlHandler:derive("ISInventoryWindowControlHandler_EDNLTransferCategory")
local Handler = ISInventoryWindowControlHandler_EDNLTransferCategory

function Handler:shouldBeVisible()
    if getCore():isTutorial() then return false end
    return not self.container:isEmpty()
end

function Handler:getControl()
    -- self.control = self:getButtonControl(getText("IGUI_invpage_Transfer_all"))
    self.control = self:getButtonControl(getText("UI_drop_items_button"))
    if EDNL_isShowTooltipsEnabled() then
        self.control:setTooltip(getText("UI_drop_items_button_tooltip"))
    end
    self.control:setOnMouseOverFunction(self.onMouseOverButton)
    self.control:setOnMouseOutFunction(self.onMouseOutButton)
    return self.control
end

function Handler:perform()
    if isGamePaused() then return end
	EDNL_dropItems(self.playerNum)
end

function Handler:onMouseOverButton(button, x, y)
    if not self.isMouseOver or self:wasInventoryUpdated() or self:wasLootUpdated() then
        self.isMouseOver = true
        local playerData = getPlayerData(self.playerNum)
        local playerInventory = playerData.playerInventory.inventory -- currently selected player container (e.g., player's duffel bag, plastic bag, key ring, own inventory etc.)
        local lootInventory = playerData.lootInventory.inventory -- currently selected loot container (e.g., shelf, fridge, crate, floor etc.)        
        local items = lootInventory:getItems()
        local _, itemsToTransferMap = EDNL_getItemsByCategories(items, self.playerNum, playerInventory, lootInventory)
        self.ednlItemsToTransfer = itemsToTransferMap
    end
    self.inventoryWindow.inventoryPane:setItemsToHighlight(self.control, self.ednlItemsToTransfer)
end

function Handler:onMouseOutButton(button, dx, dy)
    if self.isMouseOver then
        self.inventoryWindow.inventoryPane:setItemsToHighlight(self.control, nil)
        self.isMouseOver = false
    end
end

function Handler:wasInventoryUpdated()
    if self.inventoryWindow.inventoryPane.refreshContainerCount ~= self.inventoryContainerCount then
        self.inventoryContainerCount = self.inventoryWindow.inventoryPane.refreshContainerCount or 0
        return true
    end
    return false
end

function Handler:wasLootUpdated()
    local lootWindow = getPlayerLoot(self.playerNum)
    if lootWindow.inventoryPane.refreshContainerCount ~= self.lootContainerCount then
        self.lootContainerCount = lootWindow.inventoryPane.refreshContainerCount or 0
        return true
    end
    return false
end

function Handler:new()
    local o = ISInventoryWindowControlHandler.new(self)
    return o
end

ISInventoryWindowContainerControls.AddHandler(ISInventoryWindowControlHandler_EDNLTransferCategory)