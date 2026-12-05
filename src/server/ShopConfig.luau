-- ShopConfig.luau 
-- Server reads this 

local ShopConfig = {
    -- ["ItemName"] = { Price = ____ , Stock = ____ } (Add this line to add ur items by replacing the "ItemName" , "Price" & "Stock" ).
    -- Price = how much a player will pay for the item.
    -- Stock = how many left for player to buy the item.(Remove if not needed).
    
    ["Revolver"] = {
        Price = 250 ,
        Stock = nil , -- Unlimited
    },

    ["M41Assault"] = {
        Price = 1750 ,
        Stock = 50 ,
    },
    
}

return ShopConfig