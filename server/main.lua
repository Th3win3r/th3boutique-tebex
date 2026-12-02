--MAIN.LUA (SERVER)

local ESX = exports["es_extended"]:getSharedObject()

MySQL.ready(function()
    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS player_boutique (
            identifier VARCHAR(50) PRIMARY KEY,
            credits INT DEFAULT 0
        )
    ]])

    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS purchase_history (
            id INT AUTO_INCREMENT PRIMARY KEY,
            identifier VARCHAR(50) NOT NULL,
            item_name VARCHAR(50) NOT NULL,
            item_label VARCHAR(50) NOT NULL,
            price INT NOT NULL,
            purchase_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]])
    
    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS pending_items (
            id INT AUTO_INCREMENT PRIMARY KEY,
            identifier VARCHAR(50) NOT NULL,
            category VARCHAR(50) NOT NULL,
            item_name VARCHAR(50) NOT NULL,
            item_label VARCHAR(50) NOT NULL,
            quantity INT NOT NULL DEFAULT 1,
            price INT NOT NULL,
            purchase_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]])
    
    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS boutique_admins (
            id INT AUTO_INCREMENT PRIMARY KEY,
            identifier VARCHAR(50) NOT NULL UNIQUE,
            added_by VARCHAR(50) NOT NULL,
            added_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]])
end)

function GetPlayerCredits(identifier, cb)
    MySQL.Async.fetchScalar('SELECT credits FROM player_boutique WHERE identifier = @identifier', {
        ['@identifier'] = identifier
    }, function(credits)
        if credits == nil then
            MySQL.Async.execute('INSERT INTO player_boutique (identifier, credits) VALUES (@identifier, 0)', {
                ['@identifier'] = identifier
            }, function()
                cb(0)
            end)
        else
            cb(credits)
        end
    end)
end

function AddCredits(identifier, amount)
    MySQL.Async.execute('INSERT INTO player_boutique (identifier, credits) VALUES (@identifier, @amount) ON DUPLICATE KEY UPDATE credits = credits + @amount', {
        ['@identifier'] = identifier,
        ['@amount'] = amount
    }, function()
        local xPlayer = ESX.GetPlayerFromIdentifier(identifier)
        if xPlayer then
            GetPlayerCredits(identifier, function(newCredits)
                TriggerClientEvent('alz-boutique:updateCredits', xPlayer.source, newCredits)
            end)
        end
    end)
end

function RemoveCredits(identifier, amount, cb)
    MySQL.Async.fetchScalar('SELECT credits FROM player_boutique WHERE identifier = @identifier', {
        ['@identifier'] = identifier
    }, function(currentCredits)
        if currentCredits == nil or currentCredits < amount then
            if cb then cb(false) end
            return
        end

        MySQL.Async.execute('UPDATE player_boutique SET credits = credits - @amount WHERE identifier = @identifier', {
            ['@identifier'] = identifier,
            ['@amount'] = amount
        }, function(rowsChanged)
            local xPlayer = ESX.GetPlayerFromIdentifier(identifier)
            if xPlayer then
                GetPlayerCredits(identifier, function(newCredits)
                    TriggerClientEvent('alz-boutique:updateCredits', xPlayer.source, newCredits)
                end)
            end
            if cb then cb(true) end
        end)
    end)
end

ESX.RegisterServerCallback('alz-boutique:getPlayerInfo', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if xPlayer then
        GetPlayerCredits(xPlayer.identifier, function(credits)
            local info = {
                identifier = source,
                name = xPlayer.getName(),
                credits = credits
            }
            cb(info)
        end)
    else
        cb(nil)
    end
end)

-- ══════════════════════════════════════════════════════════════════
-- FindItem — Recherche un item par spawnName, y compris dans les
-- variantes de couleur (item.colors[].spawnName)
-- ══════════════════════════════════════════════════════════════════
function FindItem(itemName, category)
    if not itemName then
        print("^1[ERREUR] itemName est nil")
        return nil
    end

    if not category then
        print("^1[ERREUR] category est nil")
        return nil
    end

    if not Config.Items[category] then
        print("^1[ERREUR] Catégorie non trouvée: " .. tostring(category))
        return nil
    end

    for _, item in ipairs(Config.Items[category]) do
        if item.spawnName == itemName then
            return item
        end
        -- Recherche dans les variantes de couleur
        if item.colors then
            for _, color in ipairs(item.colors) do
                if color.spawnName == itemName then
                    return item
                end
            end
        end
    end
    
    print("^1[ERREUR] Item non trouvé: " .. tostring(itemName) .. " dans la catégorie " .. tostring(category))
    return nil
end

-- ══════════════════════════════════════════════════════════════════
-- WEAPON TINT — Applique la teinte choisie côté client
-- tint : 0=Défaut 1=Vert 2=Or 3=Rose 4=Armée 5=LSPD 6=Orange 7=Platine
-- ══════════════════════════════════════════════════════════════════
local function ApplyWeaponTint(source, weaponSpawnName, tint)
    if not tint or tint < 0 then return end
    Citizen.SetTimeout(600, function()
        TriggerClientEvent('alz-boutique:applyWeaponTint', source, weaponSpawnName, tint)
    end)
end

ESX.RegisterServerCallback('alz-boutique:buyVehicle', function(source, cb, vehicleName, quantity)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb(false, "Joueur non trouvé")
        return
    end
    
    local vehicle = FindItem(vehicleName, 'vehicules')
    if not vehicle then
        cb(false, "Véhicule non trouvé")
        return
    end
    
    local totalPrice = vehicle.price * quantity
    
    RemoveCredits(xPlayer.identifier, totalPrice, function(success)
        if success then
            MySQL.Async.execute("INSERT INTO pending_items (identifier, category, item_name, item_label, quantity, price) VALUES (@identifier, @category, @item_name, @item_label, @quantity, @price)", {
                ["@identifier"] = xPlayer.identifier,
                ["@category"] = "vehicules",
                ["@item_name"] = vehicleName,
                ["@item_label"] = vehicle.name,
                ["@quantity"] = quantity,
                ["@price"] = totalPrice
            }, function(rowsChanged)
                if rowsChanged then
                    AddToHistory(xPlayer.identifier, vehicleName, vehicle.name, totalPrice)
                    UpdatePendingItemCount(xPlayer.source)
                    
                    SendPurchaseWebhook(
                        xPlayer.identifier,
                        xPlayer.getName(),
                        vehicleName,
                        vehicle.name,
                        'vehicules',
                        quantity,
                        totalPrice,
                        { type = "vehicule", model = vehicleName }
                    )
                    
                    cb(true)
                else
                    AddCredits(xPlayer.identifier, totalPrice)
                    cb(false, "Erreur lors de l'ajout à l'inventaire")
                end
            end)
        else
            cb(false, "Crédits insuffisants")
        end
    end)
end)

-- ══════════════════════════════════════════════════════════════════
-- buyItem — Recherche l'item et ses variantes de couleur
-- ══════════════════════════════════════════════════════════════════
ESX.RegisterServerCallback('alz-boutique:buyItem', function(source, cb, itemName, quantity, category, isOpeningCase, tint)
    local xPlayer = ESX.GetPlayerFromId(source)
    local foundItem = nil

    if Config.Items[category] then
        for _, item in ipairs(Config.Items[category]) do
            if item.spawnName == itemName then
                foundItem = item
                break
            end
            if item.colors then
                for _, color in ipairs(item.colors) do
                    if color.spawnName == itemName then
                        foundItem = item
                        break
                    end
                end
            end
            if foundItem then break end
        end
    end

    if not foundItem then
        cb(false, "Item non trouvé")
        return
    end

    if not foundItem.price then
        cb(false, "Prix de l'item non défini")
        return
    end

    if category == "caisses" then
        if isOpeningCase then
            local totalPrice = foundItem.price * (quantity or 1)
            MySQL.Async.fetchScalar('SELECT credits FROM player_boutique WHERE identifier = @identifier', {
                ['@identifier'] = xPlayer.identifier
            }, function(currentCredits)
                if not currentCredits or currentCredits < totalPrice then
                    cb(false, "Crédits insuffisants")
                    return
                end
                MySQL.Async.execute('UPDATE player_boutique SET credits = credits - @amount WHERE identifier = @identifier', {
                    ['@identifier'] = xPlayer.identifier,
                    ['@amount'] = totalPrice
                }, function(rowsChanged)
                    if rowsChanged > 0 then
                        GetPlayerCredits(xPlayer.identifier, function(newCredits)
                            TriggerClientEvent('alz-boutique:updateCredits', xPlayer.source, newCredits)
                            xPlayer.showNotification("~r~-" .. totalPrice .. " crédits")
                        end)
                        AddToHistory(xPlayer.identifier, itemName, foundItem.name, totalPrice)
                        SendPurchaseWebhook(
                            xPlayer.identifier,
                            xPlayer.getName(),
                            itemName,
                            foundItem.name,
                            'caisses',
                            quantity or 1,
                            totalPrice,
                            { type = "caisse" }
                        )
                        cb(true)
                    else
                        cb(false, "Erreur lors de la déduction des crédits")
                    end
                end)
            end)
        else
            cb(true)
        end
        return
    end
    
    local totalPrice = foundItem.price * (quantity or 1)
    MySQL.Async.fetchScalar('SELECT credits FROM player_boutique WHERE identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    }, function(currentCredits)
        if not currentCredits or currentCredits < totalPrice then
            cb(false, "Crédits insuffisants")
            return
        end
        MySQL.Async.execute('UPDATE player_boutique SET credits = credits - @amount WHERE identifier = @identifier', {
            ['@identifier'] = xPlayer.identifier,
            ['@amount'] = totalPrice
        }, function(rowsChanged)
            if rowsChanged > 0 then
                GetPlayerCredits(xPlayer.identifier, function(newCredits)
                    TriggerClientEvent('alz-boutique:updateCredits', xPlayer.source, newCredits)
                end)
                if category == "packs" then
                    success = ProcessPack(xPlayer, foundItem)
                    if success then
                        AddToHistory(xPlayer.identifier, itemName, foundItem.name, totalPrice)
                        local packMetadata = {
                            type = "pack",
                            vehicles_count = foundItem.content.vehicles and #foundItem.content.vehicles or 0,
                            weapons_count = foundItem.content.weapons and #foundItem.content.weapons or 0,
                            items_count = foundItem.content.items and #foundItem.content.items or 0
                        }
                        SendPurchaseWebhook(
                            xPlayer.identifier,
                            xPlayer.getName(),
                            itemName,
                            foundItem.name,
                            'packs',
                            1,
                            totalPrice,
                            packMetadata
                        )
                        cb(true)
                    else
                        AddCredits(xPlayer.identifier, totalPrice)
                        cb(false, "Erreur lors de l'attribution des items du pack")
                    end
                    return
                end

                local tintValue = tonumber(tint)
                local pendingLabel = foundItem.name
                local pendingMeta = ""
                if category == "weapons" and tintValue and tintValue >= 0 then
                    pendingMeta = "|tint:" .. tintValue
                end

                MySQL.Async.execute("INSERT INTO pending_items (identifier, category, item_name, item_label, quantity, price) VALUES (@identifier, @category, @item_name, @item_label, @quantity, @price)", {
                    ["@identifier"] = xPlayer.identifier,
                    ["@category"] = category,
                    ["@item_name"] = itemName,
                    ["@item_label"] = pendingLabel .. pendingMeta,
                    ["@quantity"] = quantity or 1,
                    ["@price"] = totalPrice
                }, function(rowsChanged)
                    if rowsChanged > 0 then
                        AddToHistory(xPlayer.identifier, itemName, foundItem.name, totalPrice)
                        UpdatePendingItemCount(xPlayer.source)
                        SendPurchaseWebhook(
                            xPlayer.identifier,
                            xPlayer.getName(),
                            itemName,
                            foundItem.name,
                            category,
                            quantity or 1,
                            totalPrice,
                            { type = "item" }
                        )
                        cb(true)
                    else
                        AddCredits(xPlayer.identifier, totalPrice)
                        cb(false, "Erreur lors de l'ajout à l'inventaire")
                    end
                end)
            else
                cb(false, "Erreur lors de la déduction des crédits")
            end
        end)
    end)
end)

function ProcessPack(xPlayer, pack)
    local success = true
    local hasErrors = false
    local notifications = {}
    if not pack.content then
        return false
    end
    if pack.content.vehicles then
        for _, vehicle in ipairs(pack.content.vehicles) do
            local plate = GeneratePlate()
            
            MySQL.Async.execute("INSERT INTO owned_vehicles (owner, plate, vehicle, type) VALUES (@owner, @plate, @vehicle, 'car')", {
                ["@owner"] = xPlayer.identifier,
                ["@plate"] = plate,
                ["@vehicle"] = json.encode({ model = vehicle.model, plate = plate })
            }, function(rowsChanged)
                if rowsChanged > 0 then
                    table.insert(notifications, {
                        type = "success",
                        message = "Véhicule reçu: " .. vehicle.name
                    })
                else
                    hasErrors = true
                    table.insert(notifications, {
                        type = "error",
                        message = "Erreur lors de l'ajout du véhicule: " .. vehicle.name
                    })
                end
            end)
            AddToHistory(xPlayer.identifier, vehicle.model, "Pack: " .. vehicle.name, 0)
        end
    end
    if pack.content.weapons then
        for _, weapon in ipairs(pack.content.weapons) do
            local qty = weapon.count or 1  -- ← FIX: lire le count du config
            if Config.WeaponItem then
                local itemName = weapon.model
                if string.find(itemName, "weapon_") then
                    local weaponItemName = string.gsub(itemName, "weapon_", "")
                    local added = xPlayer.addInventoryItem(weaponItemName, qty)
                    local addSuccess = false
                    
                    if type(added) == 'table' and added.id then
                        addSuccess = true
                    elseif added == true then
                        addSuccess = true
                    elseif type(added) == 'number' and added > 0 then
                        addSuccess = true
                    end
                    
                    if not addSuccess then
                        added = xPlayer.addInventoryItem(itemName, qty)
                    end
                    
                    if (type(added) == 'table' and added.id) or added == true or (type(added) == 'number' and added > 0) then
                        table.insert(notifications, {
                            type = "success",
                            message = "Item d'arme reçu: " .. weapon.name .. " x" .. qty
                        })
                        AddToHistory(xPlayer.identifier, weaponItemName, "Pack (Item): " .. weapon.name, 0)
                    else
                        xPlayer.addWeapon(weapon.model, weapon.ammo or 100)
                        table.insert(notifications, {
                            type = "success",
                            message = "Arme reçue: " .. weapon.name .. " (équipée)"
                        })
                        AddToHistory(xPlayer.identifier, weapon.model, "Pack: " .. weapon.name, 0)
                    end
                else
                    local added = xPlayer.addInventoryItem(itemName, qty)
                    
                    if (type(added) == 'table' and added.id) or added == true or (type(added) == 'number' and added > 0) then
                        table.insert(notifications, {
                            type = "success",
                            message = "Item reçu: " .. weapon.name .. " x" .. qty
                        })
                        AddToHistory(xPlayer.identifier, itemName, "Pack (Item): " .. weapon.name, 0)
                    else
                        hasErrors = true
                        table.insert(notifications, {
                            type = "error",
                            message = "Erreur lors de l'ajout de l'item d'arme: " .. weapon.name
                        })
                    end
                end
            else
                xPlayer.addWeapon(weapon.model, weapon.ammo or 100)
                table.insert(notifications, {
                    type = "success",
                    message = "Arme reçue: " .. weapon.name
                })
                AddToHistory(xPlayer.identifier, weapon.model, "Pack: " .. weapon.name, 0)
            end
        end
    end
    if pack.content.items then
        for _, item in ipairs(pack.content.items) do
            local added = xPlayer.addInventoryItem(item.item, item.count or 1)
            
            if (type(added) == 'table' and added.id) or added == true or (type(added) == 'number' and added > 0) then
                table.insert(notifications, {
                    type = "success",
                    message = "Item reçu: " .. item.name .. " x" .. (item.count or 1)
                })
                AddToHistory(xPlayer.identifier, item.item, "Pack: " .. item.name, 0)
            else
                hasErrors = true
                table.insert(notifications, {
                    type = "error",
                    message = "Erreur lors de l'ajout de l'item: " .. item.name
                })
                success = false
            end
        end
    end
    Citizen.CreateThread(function()
        Citizen.Wait(500)
        xPlayer.showNotification("~g~Pack ~w~" .. pack.name .. "~g~ acheté avec succès!")
        for i, notif in ipairs(notifications) do
            Citizen.Wait(300)
            if notif.type == "success" then
                xPlayer.showNotification("~g~" .. notif.message)
            else
                xPlayer.showNotification("~r~" .. notif.message)
            end
        end
    end)
    
    return not hasErrors
end

RegisterCommand('addcredits', function(source, args)
    if source == 0 then
        local targetId = tonumber(args[1])
        local amount = tonumber(args[2])
        
        if targetId and amount then
            local xTarget = ESX.GetPlayerFromId(targetId)
            if xTarget then
                AddCredits(xTarget.identifier, amount)
                print('^2Vous avez ajouté ' .. amount .. ' crédits à ' .. xTarget.getName())
                xTarget.showNotification('~g~Vous avez reçu ' .. amount .. ' crédits')
                
                SendAdminAddCreditsWebhook(
                    "console",
                    "Console",
                    xTarget.identifier,
                    xTarget.getName(),
                    amount
                )
            else
                print('^1Joueur non trouvé')
            end
        else
            print('^3Usage: addcredits [id] [montant]')
        end
        return
    end
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if xPlayer and xPlayer.getGroup() == 'admin' then
        local targetId = tonumber(args[1])
        local amount = tonumber(args[2])
        
        if targetId and amount then
            local xTarget = ESX.GetPlayerFromId(targetId)
            if xTarget then
                AddCredits(xTarget.identifier, amount)
                xPlayer.showNotification('~g~Vous avez ajouté ' .. amount .. ' crédits à ' .. xTarget.getName())
                xTarget.showNotification('~g~Vous avez reçu ' .. amount .. ' crédits')
                
                SendAdminAddCreditsWebhook(
                    xPlayer.identifier,
                    xPlayer.getName(),
                    xTarget.identifier,
                    xTarget.getName(),
                    amount
                )
            else
                xPlayer.showNotification('~r~Joueur non trouvé')
            end
        else
            xPlayer.showNotification('~r~Usage: /addcredits [id] [montant]')
        end
    else
        if xPlayer then
            xPlayer.showNotification('~r~Vous n\'avez pas les permissions nécessaires')
        end
    end
end)

function GeneratePlate()
    -- Format : "A  1111 " (1 lettre + 2 espaces + 4 chiffres + 1 espace) = 8 caractères
    local letters = "ABCDEFGHJKLMNPQRSTUVWXYZ"
    local plate = ""

    repeat
        local letter  = string.sub(letters, math.random(1, #letters), math.random(1, #letters)):sub(1, 1)
        local numbers = string.format("%04d", math.random(0, 9999))
        plate = string.format("%s  %s ", letter, numbers)

        local result = MySQL.Sync.fetchScalar('SELECT 1 FROM owned_vehicles WHERE plate = @plate', {
            ['@plate'] = plate
        })
    until not result

    return plate
end

function AddToHistory(identifier, itemName, itemLabel, price)
    MySQL.Async.execute('INSERT INTO purchase_history (identifier, item_name, item_label, price) VALUES (@identifier, @itemName, @itemLabel, @price)', {
        ['@identifier'] = identifier,
        ['@itemName'] = itemName,
        ['@itemLabel'] = itemLabel,
        ['@price'] = price
    })
end

ESX.RegisterServerCallback('alz-boutique:getPurchaseHistory', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if xPlayer then
        MySQL.Async.fetchAll('SELECT * FROM purchase_history WHERE identifier = @identifier ORDER BY purchase_date DESC', {
            ['@identifier'] = xPlayer.identifier
        }, function(results)
            cb(results)
        end)
    else
        cb({})
    end
end)

ESX.RegisterServerCallback('alz-boutique:getBoxWinningItem', function(source, cb, caseId)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb(false, "Joueur non trouvé")
        return
    end
    local caseItem = nil
    for _, item in ipairs(Config.Items["caisses"]) do
        if item.spawnName == caseId then
            caseItem = item
            break
        end
    end
    
    if not caseItem or not caseItem.possible_items then
        cb(false, "Caisse non trouvée ou mal configurée")
        return
    end
    local winningIndex = math.random(1, #caseItem.possible_items)
    local winningItem = caseItem.possible_items[winningIndex]
    cb({
        success = true,
        winningIndex = winningIndex,
        winningItem = winningItem
    })
end)

ESX.RegisterServerCallback('alz-boutique:casePrizeWon', function(source, cb, caseId, prizeItem)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb(false, "Joueur non trouvé")
        return
    end
    
    local caseName = "Caisse inconnue"
    for _, item in ipairs(Config.Items["caisses"]) do
        if item.spawnName == caseId then
            caseName = item.name
            break
        end
    end
    
    local success = false
    local message = "Erreur lors de l'attribution du prix"
    
    if prizeItem.type == 'vehicle' then
        local plate = GeneratePlate()
        MySQL.Async.execute("INSERT INTO owned_vehicles (owner, plate, vehicle, type) VALUES (@owner, @plate, @vehicle, 'car')", {
            ["@owner"] = xPlayer.identifier,
            ["@plate"] = plate,
            ["@vehicle"] = json.encode({ model = prizeItem.spawnName, plate = plate })
        }, function(rowsChanged)
            if rowsChanged > 0 then
                success = true
                AddToHistory(xPlayer.identifier, prizeItem.spawnName, prizeItem.name, 0)
                xPlayer.showNotification('~g~Vous avez gagné le véhicule ' .. prizeItem.name)
                
                SendCaseOpeningWebhook(
                    xPlayer.identifier,
                    xPlayer.getName(),
                    caseName,
                    prizeItem.name,
                    'vehicle',
                    prizeItem.rarity
                )
            end
            cb(success, message)
        end)
    elseif prizeItem.type == 'weapon' then
        if Config.WeaponItem then
            local success = false
            local itemName = prizeItem.spawnName
            
            if string.find(itemName, "weapon_") then
                local weaponItemName = string.gsub(itemName, "weapon_", "")
                local added = xPlayer.addInventoryItem(weaponItemName, 1)
                local addSuccess = false
                
                if type(added) == 'table' and added.id then
                    addSuccess = true
                elseif added == true then
                    addSuccess = true
                elseif type(added) == 'number' and added > 0 then
                    addSuccess = true
                end
                
                if not addSuccess then
                    added = xPlayer.addInventoryItem(itemName, 1)
                    
                    if type(added) == 'table' and added.id then
                        addSuccess = true
                    elseif added == true then
                        addSuccess = true
                    elseif type(added) == 'number' and added > 0 then
                        addSuccess = true
                    end
                end
                
                if addSuccess then
                    AddToHistory(xPlayer.identifier, itemName, prizeItem.name .. " (Item)", 0)
                    xPlayer.showNotification('~g~Vous avez gagné l\'item d\'arme ' .. prizeItem.name)
                    
                    SendCaseOpeningWebhook(
                        xPlayer.identifier,
                        xPlayer.getName(),
                        caseName,
                        prizeItem.name,
                        'weapon',
                        prizeItem.rarity
                    )
                else
                    xPlayer.addWeapon(itemName, 100)
                    success = true
                    AddToHistory(xPlayer.identifier, itemName, prizeItem.name, 0)
                    xPlayer.showNotification('~g~Vous avez gagné l\'arme ' .. prizeItem.name .. ' (équipée directement)')
                    
                    SendCaseOpeningWebhook(
                        xPlayer.identifier,
                        xPlayer.getName(),
                        caseName,
                        prizeItem.name,
                        'weapon',
                        prizeItem.rarity
                    )
                end
            else
                success = xPlayer.addInventoryItem(itemName, 1)
                
                if success then
                    AddToHistory(xPlayer.identifier, itemName, prizeItem.name .. " (Item)", 0)
                    xPlayer.showNotification('~g~Vous avez gagné l\'item d\'arme ' .. prizeItem.name)
                    
                    SendCaseOpeningWebhook(
                        xPlayer.identifier,
                        xPlayer.getName(),
                        caseName,
                        prizeItem.name,
                        'weapon',
                        prizeItem.rarity
                    )
                else
                    message = "Erreur lors de l'ajout de l'item d'arme"
                end
            end
        else
            xPlayer.addWeapon(prizeItem.spawnName, 100)
            success = true
            AddToHistory(xPlayer.identifier, prizeItem.spawnName, prizeItem.name, 0)
            xPlayer.showNotification('~g~Vous avez gagné l\'arme ' .. prizeItem.name)
            
            SendCaseOpeningWebhook(
                xPlayer.identifier,
                xPlayer.getName(),
                caseName,
                prizeItem.name,
                'weapon',
                prizeItem.rarity
            )
        end
        cb(success, message)
    elseif prizeItem.type == 'money' then
        if prizeItem.amount and tonumber(prizeItem.amount) then
            xPlayer.addMoney(tonumber(prizeItem.amount))
            success = true
            AddToHistory(xPlayer.identifier, 'money', 'Argent: $' .. prizeItem.amount, 0)
            xPlayer.showNotification('~g~Vous avez gagné $' .. prizeItem.amount)
            
            SendCaseOpeningWebhook(
                xPlayer.identifier,
                xPlayer.getName(),
                caseName,
                "$" .. prizeItem.amount,
                'money',
                prizeItem.rarity
            )
        else
            message = "Montant d'argent invalide"
        end
        cb(success, message)
    elseif prizeItem.type == 'item' then
        if prizeItem.spawnName then
            local itemCount = prizeItem.count or 1
            local added = xPlayer.addInventoryItem(prizeItem.spawnName, itemCount)
            if type(added) == 'table' and added.id then
                success = true
            elseif added == true then
                success = true
            elseif type(added) == 'number' and added > 0 then
                success = true
            else
                message = "Erreur lors de l'ajout de l'item à l'inventaire"
            end
            if success then
                AddToHistory(xPlayer.identifier, prizeItem.spawnName, prizeItem.name, 0)
                xPlayer.showNotification('~g~Vous avez gagné ' .. prizeItem.name .. (itemCount > 1 and (" x" .. itemCount) or ""))
                
                SendCaseOpeningWebhook(
                    xPlayer.identifier,
                    xPlayer.getName(),
                    caseName,
                    prizeItem.name .. " x" .. itemCount,
                    'item',
                    prizeItem.rarity
                )
            end
        else
            message = "Nom de l'item manquant"
        end
        cb(success, message)
    else
        cb(false, "Type d'item invalide: " .. tostring(prizeItem.type))
    end
end)

Citizen.CreateThread(function()
    Citizen.Wait(5000)
    print("^2Ce script a été fait par ^1Alez^0 - ^5discord.gg/VJEuqYkSWt^0")
end)

function UpdatePendingItemCount(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    MySQL.Async.fetchScalar('SELECT COUNT(*) FROM pending_items WHERE identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    }, function(count)
        TriggerClientEvent('alz-boutique:updatePendingItemCount', source, count or 0)
    end)
end

ESX.RegisterServerCallback('alz-boutique:getPendingItems', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if xPlayer then
        MySQL.Async.fetchAll('SELECT * FROM pending_items WHERE identifier = @identifier ORDER BY purchase_date DESC', {
            ['@identifier'] = xPlayer.identifier
        }, function(results)
            cb(results)
        end)
    else
        cb({})
    end
end)

-- ══════════════════════════════════════════════════════════════════
-- claimItem — Lit le tint depuis item_label et l'applique
-- ══════════════════════════════════════════════════════════════════
ESX.RegisterServerCallback('alz-boutique:claimItem', function(source, cb, itemId)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb(false, "Joueur non trouvé")
        return
    end
    
    MySQL.Async.fetchAll('SELECT * FROM pending_items WHERE id = @id AND identifier = @identifier', {
        ['@id'] = itemId,
        ['@identifier'] = xPlayer.identifier
    }, function(results)
        if #results == 0 then
            cb(false, "Item non trouvé dans votre inventaire")
            return
        end
        
        local pendingItem = results[1]
        local success = false
        local message = "Erreur lors de la réclamation de l'item"

        local displayLabel = pendingItem.item_label
        local claimTint = nil
        local tintMatch = string.match(pendingItem.item_label, "|tint:(%d+)$")
        if tintMatch then
            claimTint = tonumber(tintMatch)
            displayLabel = string.gsub(pendingItem.item_label, "|tint:%d+$", "")
        end
        
        if pendingItem.category == "vehicules" then
            local plate = GeneratePlate()
            MySQL.Async.execute("INSERT INTO owned_vehicles (owner, plate, vehicle, type) VALUES (@owner, @plate, @vehicle, 'car')", {
                ["@owner"] = xPlayer.identifier,
                ["@plate"] = plate,
                ["@vehicle"] = json.encode({ model = pendingItem.item_name, plate = plate })
            }, function(rowsChanged)
                if rowsChanged > 0 then
                    MySQL.Async.execute('DELETE FROM pending_items WHERE id = @id', {
                        ['@id'] = itemId
                    })
                    
                    xPlayer.showNotification('~g~Vous avez réclamé le véhicule ' .. displayLabel)
                    UpdatePendingItemCount(source)
                    
                    SendClaimWebhook(
                        xPlayer.identifier,
                        xPlayer.getName(),
                        pendingItem.item_name,
                        displayLabel,
                        pendingItem.category,
                        pendingItem.quantity,
                        pendingItem.price
                    )
                    
                    cb(true)
                else
                    cb(false, "Erreur lors de l'attribution du véhicule")
                end
            end)
        elseif pendingItem.category == "weapons" then
            local itemName = pendingItem.item_name
            local addSuccess = false
            
            if Config.WeaponItem then
                if string.find(itemName, "weapon_") then
                    local weaponItemName = string.gsub(itemName, "weapon_", "")
                    local added = xPlayer.addInventoryItem(weaponItemName, pendingItem.quantity)
                    
                    if (type(added) == 'table' and added.id) or added == true or (type(added) == 'number' and added > 0) then
                        addSuccess = true
                        message = "Arme ajoutée à votre inventaire"
                    else
                        added = xPlayer.addInventoryItem(itemName, pendingItem.quantity)
                        if (type(added) == 'table' and added.id) or added == true or (type(added) == 'number' and added > 0) then
                            addSuccess = true
                            message = "Arme ajoutée à votre inventaire"
                        end
                    end
                    
                    if not addSuccess then
                        xPlayer.addWeapon(itemName, 100)
                        addSuccess = true
                        message = "Arme équipée directement"
                    end
                else
                    local added = xPlayer.addInventoryItem(itemName, pendingItem.quantity)
                    if (type(added) == 'table' and added.id) or added == true or (type(added) == 'number' and added > 0) then
                        addSuccess = true
                        message = "Item ajouté à votre inventaire"
                    end
                end
            else
                xPlayer.addWeapon(itemName, 100)
                addSuccess = true
                message = "Arme équipée directement"
            end
            
            if addSuccess then
                MySQL.Async.execute('DELETE FROM pending_items WHERE id = @id', {
                    ['@id'] = itemId
                }, function(rowsDeleted)
                    if rowsDeleted > 0 then
                        xPlayer.showNotification('~g~Vous avez réclamé: ' .. displayLabel .. ' | ' .. message)
                        UpdatePendingItemCount(source)

                        if claimTint then
                            ApplyWeaponTint(source, itemName, claimTint)
                        end
                        
                        SendClaimWebhook(
                            xPlayer.identifier,
                            xPlayer.getName(),
                            pendingItem.item_name,
                            displayLabel,
                            pendingItem.category,
                            pendingItem.quantity,
                            pendingItem.price
                        )
                        
                        cb(true)
                    else
                        cb(false, "Erreur lors de la suppression de l'item en attente")
                    end
                end)
            else
                cb(false, "Erreur lors de l'attribution de l'arme")
            end
        elseif pendingItem.category == "consommables" then
            local added = xPlayer.addInventoryItem(pendingItem.item_name, pendingItem.quantity)
            
            if type(added) == 'table' and added.id then
                success = true
            elseif added == true then
                success = true
            elseif type(added) == 'number' and added > 0 then
                success = true
            end
            
            if success then
                MySQL.Async.execute('DELETE FROM pending_items WHERE id = @id', {
                    ['@id'] = itemId
                })
                
                xPlayer.showNotification('~g~Vous avez réclamé: ' .. pendingItem.quantity .. 'x ' .. displayLabel)
                UpdatePendingItemCount(source)
                
                SendClaimWebhook(
                    xPlayer.identifier,
                    xPlayer.getName(),
                    pendingItem.item_name,
                    displayLabel,
                    pendingItem.category,
                    pendingItem.quantity,
                    pendingItem.price
                )
                
                cb(true)
            else
                cb(false, "Erreur lors de l'attribution de l'item")
            end
        else
            cb(false, "Type d'item non pris en charge")
        end
    end)
end)

-- ══════════════════════════════════════════════════════════════════
-- refundItem — Supprime l'entrée de l'historique d'achat correspondante
-- ══════════════════════════════════════════════════════════════════
ESX.RegisterServerCallback('alz-boutique:refundItem', function(source, cb, itemId)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb(false, "Joueur non trouvé")
        return
    end
    
    MySQL.Async.fetchAll('SELECT * FROM pending_items WHERE id = @id AND identifier = @identifier', {
        ['@id'] = itemId,
        ['@identifier'] = xPlayer.identifier
    }, function(results)
        if #results == 0 then
            cb(false, "Item non trouvé dans votre inventaire")
            return
        end
        
        local pendingItem = results[1]
        local displayLabel = string.gsub(pendingItem.item_label, "|tint:%d+$", "")

        AddCredits(xPlayer.identifier, pendingItem.price)

        MySQL.Async.execute('DELETE FROM pending_items WHERE id = @id', {
            ['@id'] = itemId
        }, function(rowsChanged)
            if rowsChanged > 0 then

                -- ✅ Supprime l'entrée correspondante dans l'historique d'achat
                MySQL.Async.execute('DELETE FROM purchase_history WHERE identifier = @identifier AND item_name = @item_name AND price = @price ORDER BY purchase_date DESC LIMIT 1', {
                    ['@identifier'] = xPlayer.identifier,
                    ['@item_name'] = pendingItem.item_name,
                    ['@price'] = pendingItem.price
                })

                xPlayer.showNotification('~g~Vous avez été remboursé de ' .. pendingItem.price .. ' crédits pour: ' .. displayLabel)
                UpdatePendingItemCount(source)
                GetPlayerCredits(xPlayer.identifier, function(newCredits)
                    TriggerClientEvent('alz-boutique:updateCredits', xPlayer.source, newCredits)
                end)
                
                SendRefundWebhook(
                    xPlayer.identifier,
                    xPlayer.getName(),
                    pendingItem.item_name,
                    displayLabel,
                    pendingItem.category,
                    pendingItem.quantity,
                    pendingItem.price
                )
                
                cb(true)
            else
                cb(false, "Erreur lors du remboursement")
            end
        end)
    end)
end)

function IsPlayerBoutiqueAdmin(identifier, cb)
    MySQL.Async.fetchScalar('SELECT COUNT(*) FROM boutique_admins WHERE identifier = @identifier', {
        ['@identifier'] = identifier
    }, function(count)
        cb(count > 0)
    end)
end

RegisterCommand('addboutiqueadmin', function(source, args)
    if source == 0 then
        if not args[1] then
            print('^3Usage: addboutiqueadmin [id]')
            return
        end
        
        local targetId = tonumber(args[1])
        local xTarget = ESX.GetPlayerFromId(targetId)
        
        if not xTarget then
            print('^1Joueur non trouvé')
            return
        end
        
        MySQL.Async.execute('INSERT INTO boutique_admins (identifier, added_by) VALUES (@identifier, @added_by) ON DUPLICATE KEY UPDATE added_by = @added_by', {
            ['@identifier'] = xTarget.identifier,
            ['@added_by'] = 'console'
        }, function(rowsChanged)
            if rowsChanged > 0 then
                print('^2Le joueur ' .. xTarget.getName() .. ' est maintenant administrateur de la boutique')
                xTarget.showNotification('~g~Vous êtes maintenant administrateur de la boutique')
                TriggerClientEvent('alz-boutique:updateAdminStatus', targetId, true)
            else
                print('^1Erreur lors de l\'ajout de l\'administrateur')
            end
        end)
        
        return
    end

    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer and (xPlayer.getGroup() == 'superadmin' or xPlayer.getGroup() == 'owner') then
        if not args[1] then
            xPlayer.showNotification('~r~Usage: /addboutiqueadmin [id]')
            return
        end
        
        local targetId = tonumber(args[1])
        local xTarget = ESX.GetPlayerFromId(targetId)
        
        if not xTarget then
            xPlayer.showNotification('~r~Joueur non trouvé')
            return
        end
        
        MySQL.Async.execute('INSERT INTO boutique_admins (identifier, added_by) VALUES (@identifier, @added_by) ON DUPLICATE KEY UPDATE added_by = @added_by', {
            ['@identifier'] = xTarget.identifier,
            ['@added_by'] = xPlayer.identifier
        }, function(rowsChanged)
            if rowsChanged > 0 then
                xPlayer.showNotification('~g~Le joueur ' .. xTarget.getName() .. ' est maintenant administrateur de la boutique')
                xTarget.showNotification('~g~Vous êtes maintenant administrateur de la boutique')
                TriggerClientEvent('alz-boutique:updateAdminStatus', targetId, true)
            else
                xPlayer.showNotification('~r~Erreur lors de l\'ajout de l\'administrateur')
            end
        end)
    else
        IsPlayerBoutiqueAdmin(xPlayer.identifier, function(isAdmin)
            if isAdmin then
                if not args[1] then
                    xPlayer.showNotification('~r~Usage: /addboutiqueadmin [id]')
                    return
                end
                
                local targetId = tonumber(args[1])
                local xTarget = ESX.GetPlayerFromId(targetId)
                
                if not xTarget then
                    xPlayer.showNotification('~r~Joueur non trouvé')
                    return
                end
                
                MySQL.Async.execute('INSERT INTO boutique_admins (identifier, added_by) VALUES (@identifier, @added_by) ON DUPLICATE KEY UPDATE added_by = @added_by', {
                    ['@identifier'] = xTarget.identifier,
                    ['@added_by'] = xPlayer.identifier
                }, function(rowsChanged)
                    if rowsChanged > 0 then
                        xPlayer.showNotification('~g~Le joueur ' .. xTarget.getName() .. ' est maintenant administrateur de la boutique')
                        xTarget.showNotification('~g~Vous êtes maintenant administrateur de la boutique')
                        TriggerClientEvent('alz-boutique:updateAdminStatus', targetId, true)
                    else
                        xPlayer.showNotification('~r~Erreur lors de l\'ajout de l\'administrateur')
                    end
                end)
            else
                xPlayer.showNotification('~r~Vous n\'avez pas les permissions nécessaires')
            end
        end)
    end
end)

RegisterCommand('removeboutiqueadmin', function(source, args)
    if source == 0 then
        if not args[1] then
            print('^3Usage: removeboutiqueadmin [id]')
            return
        end
        
        local targetId = tonumber(args[1])
        local xTarget = ESX.GetPlayerFromId(targetId)
        
        if not xTarget then
            print('^1Joueur non trouvé')
            return
        end
        
        MySQL.Async.execute('DELETE FROM boutique_admins WHERE identifier = @identifier', {
            ['@identifier'] = xTarget.identifier
        }, function(rowsChanged)
            if rowsChanged > 0 then
                print('^2Le joueur ' .. xTarget.getName() .. ' n\'est plus administrateur de la boutique')
                xTarget.showNotification('~r~Vous n\'êtes plus administrateur de la boutique')
                TriggerClientEvent('alz-boutique:updateAdminStatus', targetId, false)
            else
                print('^1Erreur: Le joueur n\'était pas administrateur de la boutique')
            end
        end)
        
        return
    end
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer and (xPlayer.getGroup() == 'superadmin' or xPlayer.getGroup() == 'owner') then
        if not args[1] then
            xPlayer.showNotification('~r~Usage: /removeboutiqueadmin [id]')
            return
        end
        
        local targetId = tonumber(args[1])
        local xTarget = ESX.GetPlayerFromId(targetId)
        
        if not xTarget then
            xPlayer.showNotification('~r~Joueur non trouvé')
            return
        end
        
        MySQL.Async.execute('DELETE FROM boutique_admins WHERE identifier = @identifier', {
            ['@identifier'] = xTarget.identifier
        }, function(rowsChanged)
            if rowsChanged > 0 then
                xPlayer.showNotification('~g~Le joueur ' .. xTarget.getName() .. ' n\'est plus administrateur de la boutique')
                xTarget.showNotification('~r~Vous n\'êtes plus administrateur de la boutique')
                TriggerClientEvent('alz-boutique:updateAdminStatus', targetId, false)
            else
                xPlayer.showNotification('~r~Erreur: Le joueur n\'était pas administrateur de la boutique')
            end
        end)
    else
        IsPlayerBoutiqueAdmin(xPlayer.identifier, function(isAdmin)
            if isAdmin then
                if not args[1] then
                    xPlayer.showNotification('~r~Usage: /removeboutiqueadmin [id]')
                    return
                end
                
                local targetId = tonumber(args[1])
                local xTarget = ESX.GetPlayerFromId(targetId)
                
                if not xTarget then
                    xPlayer.showNotification('~r~Joueur non trouvé')
                    return
                end
                
                MySQL.Async.execute('DELETE FROM boutique_admins WHERE identifier = @identifier', {
                    ['@identifier'] = xTarget.identifier
                }, function(rowsChanged)
                    if rowsChanged > 0 then
                        xPlayer.showNotification('~g~Le joueur ' .. xTarget.getName() .. ' n\'est plus administrateur de la boutique')
                        xTarget.showNotification('~r~Vous n\'êtes plus administrateur de la boutique')
                        TriggerClientEvent('alz-boutique:updateAdminStatus', targetId, false)
                    else
                        xPlayer.showNotification('~r~Erreur: Le joueur n\'était pas administrateur de la boutique')
                    end
                end)
            else
                xPlayer.showNotification('~r~Vous n\'avez pas les permissions nécessaires')
            end
        end)
    end
end)

ESX.RegisterServerCallback('alz-boutique:isPlayerBoutiqueAdmin', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb(false)
        return
    end
    if xPlayer.getGroup() == 'superadmin' or xPlayer.getGroup() == 'owner' then
        cb(true)
        return
    end
    IsPlayerBoutiqueAdmin(xPlayer.identifier, function(isAdmin)
        cb(isAdmin)
    end)
end)

ESX.RegisterServerCallback('alz-boutique:addCreditsAdmin', function(source, cb, targetId, amount)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb(false, "Erreur: administrateur non trouvé")
        return
    end
    if xPlayer.getGroup() == 'superadmin' or xPlayer.getGroup() == 'owner' then
        AddCreditsToPlayer(source, targetId, amount, cb)
    else
        IsPlayerBoutiqueAdmin(xPlayer.identifier, function(isAdmin)
            if isAdmin then
                AddCreditsToPlayer(source, targetId, amount, cb)
            else
                cb(false, "Vous n'avez pas les permissions nécessaires")
            end
        end)
    end
end)

ESX.RegisterServerCallback('alz-boutique:removeCreditsAdmin', function(source, cb, targetId, amount)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb(false, "Erreur: administrateur non trouvé")
        return
    end
    if xPlayer.getGroup() == 'superadmin' or xPlayer.getGroup() == 'admin' or xPlayer.getGroup() == 'owner' then
        RemoveCreditsFromPlayer(source, targetId, amount, cb)
    else
        IsPlayerBoutiqueAdmin(xPlayer.identifier, function(isAdmin)
            if isAdmin then
                RemoveCreditsFromPlayer(source, targetId, amount, cb)
            else
                cb(false, "Vous n'avez pas les permissions nécessaires")
            end
        end)
    end
end)

function AddCreditsToPlayer(adminSource, targetId, amount, cb)
    amount = tonumber(amount)
    
    if not amount or amount <= 0 then
        if cb then cb(false, "Montant invalide") end
        return
    end
    
    local xAdmin = ESX.GetPlayerFromId(adminSource)
    local xTarget = ESX.GetPlayerFromId(targetId)
    
    if not xTarget then
        if cb then cb(false, "Joueur non trouvé") end
        return
    end
    
    AddCredits(xTarget.identifier, amount)
    xTarget.showNotification('~g~Vous avez reçu ' .. amount .. ' crédits')
    
    if xAdmin then
        SendAdminAddCreditsWebhook(
            xAdmin.identifier,
            xAdmin.getName(),
            xTarget.identifier,
            xTarget.getName(),
            amount
        )
    end
    
    if cb then cb(true, "Crédits ajoutés avec succès") end
end

function RemoveCreditsFromPlayer(adminSource, targetId, amount, cb)
    amount = tonumber(amount)
    
    if not amount or amount <= 0 then
        if cb then cb(false, "Montant invalide") end
        return
    end
    
    local xAdmin = ESX.GetPlayerFromId(adminSource)
    local xTarget = ESX.GetPlayerFromId(targetId)
    
    if not xTarget then
        if cb then cb(false, "Joueur non trouvé") end
        return
    end
    GetPlayerCredits(xTarget.identifier, function(currentCredits)
        if currentCredits < amount then
            if cb then cb(false, "Le joueur n'a pas assez de crédits") end
            return
        end
        
        RemoveCredits(xTarget.identifier, amount, function(success)
            if success then
                xTarget.showNotification('~r~' .. amount .. ' crédits ont été retirés de votre compte')
                
                if xAdmin then
                    SendAdminRemoveCreditsWebhook(
                        xAdmin.identifier,
                        xAdmin.getName(),
                        xTarget.identifier,
                        xTarget.getName(),
                        amount
                    )
                end
                
                if cb then cb(true, "Crédits retirés avec succès") end
            else
                if cb then cb(false, "Erreur lors du retrait des crédits") end
            end
        end)
    end)
end

-- ══════════════════════════════════════════════════════════════════
-- SYSTÈME VIP — À coller à la fin de server/main.lua
-- ══════════════════════════════════════════════════════════════════

-- Création des tables au démarrage (dans ton MySQL.ready existant, ou ici)
MySQL.ready(function()
    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS player_vip (
            id INT AUTO_INCREMENT PRIMARY KEY,
            identifier VARCHAR(50) NOT NULL UNIQUE,
            vip_level VARCHAR(50) NOT NULL,
            expires_at TIMESTAMP NULL DEFAULT NULL,
            granted_by VARCHAR(50) NOT NULL,
            granted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]])
    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS vip_codes (
            id INT AUTO_INCREMENT PRIMARY KEY,
            code VARCHAR(20) NOT NULL UNIQUE,
            vip_level VARCHAR(50) NOT NULL,
            duration_days INT NULL DEFAULT NULL,
            created_by VARCHAR(50) NOT NULL,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            used_by VARCHAR(50) NULL DEFAULT NULL,
            used_at TIMESTAMP NULL DEFAULT NULL,
            is_used TINYINT(1) NOT NULL DEFAULT 0
        )
    ]])
end)

-- ── Génère un code aléatoire unique ──────────────────────────────
local function GenerateVipCode()
    local chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
    local code = ""
    for i = 1, 12 do
        local r = math.random(1, #chars)
        code = code .. string.sub(chars, r, r)
        if i == 4 or i == 8 then code = code .. "-" end
    end
    return code
end

-- ── Vérifie si un joueur est admin boutique ou superadmin ────────
local function IsAdmin(xPlayer)
    if not xPlayer then return false end
    local group = xPlayer.getGroup()
    if group == 'superadmin' or group == 'admin' or group == 'owner' then
        return true
    end
    -- Vérifie aussi la table boutique_admins (sync avec l'existant)
    local result = MySQL.Sync.fetchScalar('SELECT 1 FROM boutique_admins WHERE identifier = @id', {
        ['@id'] = xPlayer.identifier
    })
    return result ~= nil
end

-- ── Attribue un VIP à un joueur ──────────────────────────────────
local function GrantVip(targetIdentifier, vipLevel, durationDays, grantedBy)
    local expiresAt = nil
    if durationDays and durationDays > 0 then
        -- Calcul de la date d'expiration en SQL
        expiresAt = os.date("!%Y-%m-%d %H:%M:%S", os.time() + (durationDays * 86400))
    end

    MySQL.Async.execute([[
        INSERT INTO player_vip (identifier, vip_level, expires_at, granted_by)
        VALUES (@identifier, @level, @expires, @by)
        ON DUPLICATE KEY UPDATE
            vip_level = @level,
            expires_at = @expires,
            granted_by = @by,
            granted_at = CURRENT_TIMESTAMP
    ]], {
        ['@identifier'] = targetIdentifier,
        ['@level']      = vipLevel,
        ['@expires']    = expiresAt,
        ['@by']         = grantedBy
    }, function(rows)
        if rows and rows > 0 then
            -- Notifier le joueur s'il est connecté
            local xTarget = ESX.GetPlayerFromIdentifier(targetIdentifier)
            if xTarget then
                local durText = (durationDays and durationDays > 0) and (durationDays .. " jours") or "Permanent"
                xTarget.showNotification('~g~Vous avez reçu le VIP ~w~' .. vipLevel .. '~g~ (' .. durText .. ')')
                TriggerClientEvent('alz-boutique:vipStatusUpdate', xTarget.source, {
                    hasVip    = true,
                    vipLevel  = vipLevel,
                    expiresAt = expiresAt
                })
            end
        end
    end)
end

-- ── Callback : infos VIP du joueur connecté ──────────────────────
ESX.RegisterServerCallback('alz-boutique:getMyVip', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then cb(nil) return end

    MySQL.Async.fetchAll([[
        SELECT * FROM player_vip
        WHERE identifier = @id
          AND (expires_at IS NULL OR expires_at > NOW())
    ]], { ['@id'] = xPlayer.identifier }, function(results)
        if results and #results > 0 then
            cb(results[1])
        else
            -- Nettoie les VIP expirés au passage
            MySQL.Async.execute('DELETE FROM player_vip WHERE identifier = @id AND expires_at IS NOT NULL AND expires_at <= NOW()', {
                ['@id'] = xPlayer.identifier
            })
            cb(nil)
        end
    end)
end)

-- ── Callback : liste tous les VIP (admin) ────────────────────────
ESX.RegisterServerCallback('alz-boutique:admin:getAllVips', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not IsAdmin(xPlayer) then cb({}) return end

    MySQL.Async.fetchAll([[
        SELECT * FROM player_vip ORDER BY granted_at DESC
    ]], {}, function(results)
        cb(results or {})
    end)
end)

-- ── Callback : liste tous les codes (admin) ──────────────────────
ESX.RegisterServerCallback('alz-boutique:admin:getAllCodes', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not IsAdmin(xPlayer) then cb({}) return end

    MySQL.Async.fetchAll([[
        SELECT * FROM vip_codes ORDER BY created_at DESC LIMIT 100
    ]], {}, function(results)
        cb(results or {})
    end)
end)

-- ── Callback : générer un code VIP (admin) ───────────────────────
ESX.RegisterServerCallback('alz-boutique:admin:generateVipCode', function(source, cb, vipLevel, durationDays)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not IsAdmin(xPlayer) then
        cb({ success = false, message = "Permissions insuffisantes" })
        return
    end

    local code = GenerateVipCode()
    -- S'assure de l'unicité
    local existing = MySQL.Sync.fetchScalar('SELECT 1 FROM vip_codes WHERE code = @code', { ['@code'] = code })
    while existing do
        code = GenerateVipCode()
        existing = MySQL.Sync.fetchScalar('SELECT 1 FROM vip_codes WHERE code = @code', { ['@code'] = code })
    end

    local dur = (durationDays == 0) and nil or tonumber(durationDays)

    MySQL.Async.execute([[
        INSERT INTO vip_codes (code, vip_level, duration_days, created_by)
        VALUES (@code, @level, @duration, @by)
    ]], {
        ['@code']     = code,
        ['@level']    = vipLevel,
        ['@duration'] = dur,
        ['@by']       = xPlayer.identifier
    }, function(rows)
        if rows and rows > 0 then
            print("^2[VIP] Code généré : " .. code .. " | Level: " .. vipLevel .. " | Par: " .. xPlayer.getName())
            cb({ success = true, code = code })
        else
            cb({ success = false, message = "Erreur lors de la génération du code" })
        end
    end)
end)

-- ── Callback : attribuer VIP directement à un joueur (admin) ─────
ESX.RegisterServerCallback('alz-boutique:admin:grantVip', function(source, cb, targetId, vipLevel, durationDays)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not IsAdmin(xPlayer) then
        cb({ success = false, message = "Permissions insuffisantes" })
        return
    end

    local xTarget = ESX.GetPlayerFromId(tonumber(targetId))
    if not xTarget then
        cb({ success = false, message = "Joueur non trouvé (doit être connecté)" })
        return
    end

    local dur = tonumber(durationDays)
    if dur == 0 then dur = nil end  -- 0 = permanent

    GrantVip(xTarget.identifier, vipLevel, dur, xPlayer.identifier)

    local durText = dur and (dur .. " jours") or "Permanent"
    print("^2[VIP] " .. xTarget.getName() .. " a reçu le VIP " .. vipLevel .. " (" .. durText .. ") par " .. xPlayer.getName())
    cb({ success = true, message = "VIP attribué à " .. xTarget.getName() })
end)

-- ── Callback : révoquer un VIP (admin) ───────────────────────────
ESX.RegisterServerCallback('alz-boutique:admin:revokeVip', function(source, cb, targetIdentifier)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not IsAdmin(xPlayer) then
        cb({ success = false, message = "Permissions insuffisantes" })
        return
    end

    MySQL.Async.execute('DELETE FROM player_vip WHERE identifier = @id', {
        ['@id'] = targetIdentifier
    }, function(rows)
        if rows and rows > 0 then
            local xTarget = ESX.GetPlayerFromIdentifier(targetIdentifier)
            if xTarget then
                xTarget.showNotification('~r~Votre VIP a été révoqué')
                TriggerClientEvent('alz-boutique:vipStatusUpdate', xTarget.source, { hasVip = false })
            end
            cb({ success = true, message = "VIP révoqué" })
        else
            cb({ success = false, message = "Joueur VIP non trouvé" })
        end
    end)
end)

-- ── Callback : utiliser un code VIP (joueur) ─────────────────────
ESX.RegisterServerCallback('alz-boutique:redeemVipCode', function(source, cb, code)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then cb({ success = false, message = "Erreur joueur" }) return end

    -- Vérifier que le joueur n'a pas déjà un VIP actif
    local existing = MySQL.Sync.fetchScalar([[
        SELECT 1 FROM player_vip
        WHERE identifier = @id AND (expires_at IS NULL OR expires_at > NOW())
    ]], { ['@id'] = xPlayer.identifier })

    if existing then
        cb({ success = false, message = "Vous avez déjà un VIP actif" })
        return
    end

    -- Chercher le code
    local results = MySQL.Sync.fetchAll([[
        SELECT * FROM vip_codes WHERE code = @code AND is_used = 0
    ]], { ['@code'] = string.upper(code) })

    if not results or #results == 0 then
        cb({ success = false, message = "Code invalide ou déjà utilisé" })
        return
    end

    local vipCode = results[1]

    -- Marquer le code comme utilisé
    MySQL.Async.execute([[
        UPDATE vip_codes SET is_used = 1, used_by = @by, used_at = NOW()
        WHERE id = @id
    ]], { ['@by'] = xPlayer.identifier, ['@id'] = vipCode.id })

    -- Attribuer le VIP
    GrantVip(xPlayer.identifier, vipCode.vip_level, vipCode.duration_days, "code:" .. vipCode.code)

    local durText = (vipCode.duration_days and vipCode.duration_days > 0) and (vipCode.duration_days .. " jours") or "Permanent"
    print("^2[VIP] " .. xPlayer.getName() .. " a utilisé le code " .. vipCode.code .. " → VIP " .. vipCode.vip_level)
    cb({ success = true, message = "VIP " .. vipCode.vip_level .. " activé (" .. durText .. ")" })
end)

-- ── Callback : supprimer un code non utilisé (admin) ─────────────
ESX.RegisterServerCallback('alz-boutique:admin:deleteCode', function(source, cb, codeId)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not IsAdmin(xPlayer) then
        cb({ success = false, message = "Permissions insuffisantes" })
        return
    end

    MySQL.Async.execute('DELETE FROM vip_codes WHERE id = @id AND is_used = 0', {
        ['@id'] = codeId
    }, function(rows)
        if rows and rows > 0 then
            cb({ success = true })
        else
            cb({ success = false, message = "Code introuvable ou déjà utilisé" })
        end
    end)
end)