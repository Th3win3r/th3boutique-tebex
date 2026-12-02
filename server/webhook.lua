local function SendToDiscord(webhook, embed)
    if not Config.Webhooks.Enabled then return end
    if not webhook or webhook == "" or webhook == "VOTRE_WEBHOOK_ICI" then return end
    
    PerformHttpRequest(webhook, function(err, text, headers)
    end, 'POST', json.encode({
        username = Config.Webhooks.BotName,
        avatar_url = Config.Webhooks.BotAvatar,
        embeds = { embed }
    }), { ['Content-Type'] = 'application/json' })
end

function SendAdminAddCreditsWebhook(adminIdentifier, adminName, targetIdentifier, targetName, amount)
    local embed = {
        title = "🟢 Ajout de Crédits",
        description = "Un administrateur a ajouté des crédits à un joueur",
        color = Config.Webhooks.Colors.AdminAdd,
        fields = {
            {
                name = "👮 Administrateur",
                value = string.format("**%s**\nIdentifier: `%s`", adminName, adminIdentifier),
                inline = true
            },
            {
                name = "👤 Joueur Cible",
                value = string.format("**%s**\nIdentifier: `%s`", targetName, targetIdentifier),
                inline = true
            },
            {
                name = "💎 Montant Ajouté",
                value = string.format("**%s** crédits", amount),
                inline = false
            }
        },
        footer = {
            text = "Royal Emirates Boutique • Logs Admin"
        },
        timestamp = os.date("!%Y-%m-%dT%H:%M:%S")
    }
    
    SendToDiscord(Config.Webhooks.URLs.AdminActions, embed)
end

function SendAdminRemoveCreditsWebhook(adminIdentifier, adminName, targetIdentifier, targetName, amount)
    local embed = {
        title = "🔴 Retrait de Crédits",
        description = "Un administrateur a retiré des crédits à un joueur",
        color = Config.Webhooks.Colors.AdminRemove,
        fields = {
            {
                name = "👮 Administrateur",
                value = string.format("**%s**\nIdentifier: `%s`", adminName, adminIdentifier),
                inline = true
            },
            {
                name = "👤 Joueur Cible",
                value = string.format("**%s**\nIdentifier: `%s`", targetName, targetIdentifier),
                inline = true
            },
            {
                name = "💎 Montant Retiré",
                value = string.format("**%s** crédits", amount),
                inline = false
            }
        },
        footer = {
            text = "Royal Emirates Boutique • Logs Admin"
        },
        timestamp = os.date("!%Y-%m-%dT%H:%M:%S")
    }
    
    SendToDiscord(Config.Webhooks.URLs.AdminActions, embed)
end

function SendPurchaseWebhook(playerIdentifier, playerName, itemName, itemLabel, category, quantity, price, metadata)
    local categoryEmoji = {
        vehicules = "🚗",
        weapons = "🔫",
        caisses = "📦",
        packs = "📦",
        consommables = "🍔"
    }
    
    local fields = {
        {
            name = "👤 Joueur",
            value = string.format("**%s**\nIdentifier: `%s`", playerName, playerIdentifier),
            inline = true
        },
        {
            name = "📁 Catégorie",
            value = string.format("%s **%s**", categoryEmoji[category] or "📦", category),
            inline = true
        },
        {
            name = "🏷️ Article",
            value = string.format("**%s**\nSpawnName: `%s`", itemLabel, itemName),
            inline = false
        },
        {
            name = "🔢 Quantité",
            value = string.format("**%s**", quantity),
            inline = true
        },
        {
            name = "💎 Prix Total",
            value = string.format("**%s** crédits", price),
            inline = true
        }
    }
    
    if metadata and next(metadata) then
        local metaString = ""
        for key, value in pairs(metadata) do
            metaString = metaString .. string.format("• **%s**: %s\n", key, tostring(value))
        end
        table.insert(fields, {
            name = "📋 Métadonnées",
            value = metaString,
            inline = false
        })
    end
    
    local embed = {
        title = "🛒 Nouvel Achat",
        description = "Un joueur a effectué un achat dans la boutique",
        color = Config.Webhooks.Colors.Purchase,
        fields = fields,
        footer = {
            text = "Royal Emirates Boutique • Logs Achats"
        },
        timestamp = os.date("!%Y-%m-%dT%H:%M:%S")
    }
    
    SendToDiscord(Config.Webhooks.URLs.Purchases, embed)
end

function SendClaimWebhook(playerIdentifier, playerName, itemName, itemLabel, category, quantity, originalPrice)
    local categoryEmoji = {
        vehicules = "🚗",
        weapons = "🔫",
        caisses = "📦",
        packs = "📦",
        consommables = "🍔"
    }
    
    local embed = {
        title = "✅ Article Réclamé",
        description = "Un joueur a réclamé un article de son inventaire boutique",
        color = Config.Webhooks.Colors.Claim,
        fields = {
            {
                name = "👤 Joueur",
                value = string.format("**%s**\nIdentifier: `%s`", playerName, playerIdentifier),
                inline = true
            },
            {
                name = "📁 Catégorie",
                value = string.format("%s **%s**", categoryEmoji[category] or "📦", category),
                inline = true
            },
            {
                name = "🏷️ Article Réclamé",
                value = string.format("**%s**\nSpawnName: `%s`", itemLabel, itemName),
                inline = false
            },
            {
                name = "🔢 Quantité",
                value = string.format("**%s**", quantity),
                inline = true
            },
            {
                name = "💎 Valeur d'Achat",
                value = string.format("**%s** crédits", originalPrice),
                inline = true
            }
        },
        footer = {
            text = "Royal Emirates Boutique • Logs Inventaire"
        },
        timestamp = os.date("!%Y-%m-%dT%H:%M:%S")
    }
    
    SendToDiscord(Config.Webhooks.URLs.Inventory, embed)
end

function SendRefundWebhook(playerIdentifier, playerName, itemName, itemLabel, category, quantity, refundAmount)
    local categoryEmoji = {
        vehicules = "🚗",
        weapons = "🔫",
        caisses = "📦",
        packs = "📦",
        consommables = "🍔"
    }
    
    local embed = {
        title = "💰 Remboursement",
        description = "Un joueur a demandé le remboursement d'un article",
        color = Config.Webhooks.Colors.Refund,
        fields = {
            {
                name = "👤 Joueur",
                value = string.format("**%s**\nIdentifier: `%s`", playerName, playerIdentifier),
                inline = true
            },
            {
                name = "📁 Catégorie",
                value = string.format("%s **%s**", categoryEmoji[category] or "📦", category),
                inline = true
            },
            {
                name = "🏷️ Article Remboursé",
                value = string.format("**%s**\nSpawnName: `%s`", itemLabel, itemName),
                inline = false
            },
            {
                name = "🔢 Quantité",
                value = string.format("**%s**", quantity),
                inline = true
            },
            {
                name = "💎 Montant Remboursé",
                value = string.format("**%s** crédits", refundAmount),
                inline = true
            }
        },
        footer = {
            text = "Royal Emirates Boutique • Logs Inventaire"
        },
        timestamp = os.date("!%Y-%m-%dT%H:%M:%S")
    }
    
    SendToDiscord(Config.Webhooks.URLs.Inventory, embed)
end

function SendCaseOpeningWebhook(playerIdentifier, playerName, caseName, prizeItem, prizeType, prizeRarity)
    local rarityEmoji = {
        common = "⚪",
        uncommon = "🟢",
        rare = "🔵",
        epic = "🟣",
        legendary = "🟡"
    }
    
    local typeEmoji = {
        vehicle = "🚗",
        weapon = "🔫",
        money = "💵",
        item = "📦"
    }
    
    local embed = {
        title = "🎰 Ouverture de Caisse",
        description = "Un joueur a ouvert une caisse et gagné un prix",
        color = Config.Webhooks.Colors.Purchase,
        fields = {
            {
                name = "👤 Joueur",
                value = string.format("**%s**\nIdentifier: `%s`", playerName, playerIdentifier),
                inline = false
            },
            {
                name = "📦 Caisse Ouverte",
                value = string.format("**%s**", caseName),
                inline = true
            },
            {
                name = "🎁 Prix Gagné",
                value = string.format("%s **%s**", typeEmoji[prizeType] or "📦", prizeItem),
                inline = true
            },
            {
                name = "⭐ Rareté",
                value = string.format("%s **%s**", rarityEmoji[prizeRarity] or "⚪", prizeRarity),
                inline = true
            }
        },
        footer = {
            text = "Royal Emirates Boutique • Logs Achats"
        },
        timestamp = os.date("!%Y-%m-%dT%H:%M:%S")
    }
    
    SendToDiscord(Config.Webhooks.URLs.Purchases, embed)
end

-- ══════════════════════════════════════════════════════════════════
-- VIP WEBHOOKS — à ajouter à la fin de server/webhook.lua
-- ══════════════════════════════════════════════════════════════════

function SendAdminGrantVipWebhook(adminIdentifier, adminName, targetIdentifier, targetName, vipLevel, durationDays)
    local vipLabels = { vip_bulle = 'VIP Bulle', vip_diamant = 'VIP Diamant', vip_royal = 'VIP Royal' }
    local durationText = (durationDays and durationDays > 0) and (durationDays .. ' jours') or '♾ Permanent'
    local embed = {
        title       = "👑 Attribution VIP",
        description = "Un administrateur a attribué un VIP directement à un joueur",
        color       = 16766720,  -- gold
        fields = {
            { name = "👮 Administrateur", value = string.format("**%s**\n`%s`", adminName, adminIdentifier), inline = true },
            { name = "👤 Joueur Ciblé",   value = string.format("**%s**\n`%s`", targetName, targetIdentifier), inline = true },
            { name = "⭐ Niveau VIP",      value = string.format("**%s**", vipLabels[vipLevel] or vipLevel), inline = true },
            { name = "⏳ Durée",           value = string.format("**%s**", durationText), inline = true },
        },
        footer    = { text = "Royal Emirates Boutique • VIP" },
        timestamp = os.date("!%Y-%m-%dT%H:%M:%S")
    }
    SendToDiscord(Config.Webhooks.URLs.AdminActions, embed)
end

function SendAdminRevokeVipWebhook(adminIdentifier, adminName, targetIdentifier)
    local embed = {
        title       = "🚫 Révocation VIP",
        description = "Un administrateur a révoqué le VIP d'un joueur",
        color       = 15158332,  -- red
        fields = {
            { name = "👮 Administrateur",  value = string.format("**%s**\n`%s`", adminName, adminIdentifier), inline = true },
            { name = "👤 Joueur Révoqué",  value = string.format("`%s`", targetIdentifier), inline = true },
        },
        footer    = { text = "Royal Emirates Boutique • VIP" },
        timestamp = os.date("!%Y-%m-%dT%H:%M:%S")
    }
    SendToDiscord(Config.Webhooks.URLs.AdminActions, embed)
end

function SendAdminGenerateCodeWebhook(adminIdentifier, adminName, code, vipLevel, durationDays)
    local vipLabels = { vip_bulle = 'VIP Bulle', vip_diamant = 'VIP Diamant', vip_royal = 'VIP Royal' }
    local durationText = (durationDays and durationDays > 0) and (durationDays .. ' jours') or '♾ Permanent'
    local embed = {
        title       = "🎫 Code VIP Généré",
        description = "Un administrateur a généré un code VIP",
        color       = 3447003,  -- blue
        fields = {
            { name = "👮 Administrateur", value = string.format("**%s**\n`%s`", adminName, adminIdentifier), inline = false },
            { name = "🔑 Code",           value = string.format("||`%s`||", code), inline = true },
            { name = "⭐ Niveau VIP",     value = string.format("**%s**", vipLabels[vipLevel] or vipLevel), inline = true },
            { name = "⏳ Durée",          value = string.format("**%s**", durationText), inline = true },
        },
        footer    = { text = "Royal Emirates Boutique • VIP" },
        timestamp = os.date("!%Y-%m-%dT%H:%M:%S")
    }
    SendToDiscord(Config.Webhooks.URLs.AdminActions, embed)
end

function SendVipCodeUsedWebhook(identifier, playerName, code, vipLevel, durationDays)
    local vipLabels = { vip_bulle = 'VIP Bulle', vip_diamant = 'VIP Diamant', vip_royal = 'VIP Royal' }
    local durationText = (durationDays and durationDays > 0) and (durationDays .. ' jours') or '♾ Permanent'
    local embed = {
        title       = "✅ Code VIP Utilisé",
        description = "Un joueur a activé un code VIP",
        color       = 3066993,  -- green
        fields = {
            { name = "👤 Joueur",     value = string.format("**%s**\n`%s`", playerName, identifier), inline = true },
            { name = "🔑 Code",       value = string.format("`%s`", code), inline = true },
            { name = "⭐ Niveau VIP", value = string.format("**%s**", vipLabels[vipLevel] or vipLevel), inline = true },
            { name = "⏳ Durée",      value = string.format("**%s**", durationText), inline = true },
        },
        footer    = { text = "Royal Emirates Boutique • VIP" },
        timestamp = os.date("!%Y-%m-%dT%H:%M:%S")
    }
    SendToDiscord(Config.Webhooks.URLs.Purchases, embed)
end