-- ══════════════════════════════════════════════════════════════════
-- VIP SALARY SYSTEM — server/vip_salary.lua
-- Auteur : Alez — alz-boutique
-- Verse de l'argent en jeu (money ou bank) aux joueurs VIP connectés
-- ══════════════════════════════════════════════════════════════════

local ESX = exports["es_extended"]:getSharedObject()

-- ── Utilitaires ──────────────────────────────────────────────────

--- Vérifie que le compte configuré est valide, sinon fallback sur "money"
local function GetAccountType()
    local t = Config.VipSalary.AccountType
    if t == "bank" or t == "money" then return t end
    print("[alz-boutique] VIP Salary : AccountType invalide '" .. tostring(t) .. "', fallback sur 'money'")
    return "money"
end

--- Verse l'argent au joueur via ESX
local function PayPlayer(xPlayer, amount)
    if GetAccountType() == "bank" then
        xPlayer.addAccountMoney('bank', amount)
    else
        xPlayer.addMoney(amount)
    end
end

--- Récupère le niveau VIP actif d'un joueur (nil si aucun ou expiré)
local function GetActiveVipLevel(identifier, cb)
    MySQL.Async.fetchAll(
        'SELECT vip_level FROM player_vip '
        .. 'WHERE identifier = @id '
        .. 'AND (expires_at IS NULL OR expires_at > NOW())',
        { ['@id'] = identifier },
        function(rows)
            cb(rows and #rows > 0 and rows[1].vip_level or nil)
        end
    )
end

--- Notifie le joueur — envoie amount + label séparément pour que le client choisisse le format
local function NotifyPlayer(playerId, amount, vipLabel)
    if not Config.VipSalary.NotifyPlayer then return end
    -- Le client reçoit les données brutes et formate selon NotifySystem (ESX ou ox_lib)
    TriggerClientEvent('alz-boutique:vipSalaryNotify', playerId, amount, vipLabel)
end

--- Envoie un log Discord pour le versement groupé
local function SendSalaryWebhook(vipLabel, amount, accountType, playersCount)
    if not Config.Webhooks.Enabled then return end

    local webhookURL = Config.Webhooks.URLs.VipSalary
    if not webhookURL or webhookURL == "" then return end

    local accountLabel = (accountType == "bank") and "Virement bancaire 🏦" or "Liquide 💵"

    local embed = {
        title       = "💰 Versement Salaire VIP",
        description = string.format(
            "Versement automatique effectué pour **%d** joueur(s) VIP connecté(s)",
            playersCount
        ),
        color  = Config.Webhooks.Colors.VipSalary,
        fields = {
            { name = "⭐ Niveau VIP",       value = string.format("**%s**", vipLabel),     inline = true },
            { name = "💰 Montant / Joueur", value = string.format("**$%d**", amount),      inline = true },
            { name = "💳 Type de compte",   value = accountLabel,                          inline = true },
            { name = "👥 Joueurs payés",    value = string.format("**%d**", playersCount), inline = true },
        },
        footer    = { text = "Royal Emirates Boutique • VIP Salary" },
        timestamp = os.date("!%Y-%m-%dT%H:%M:%S")
    }

    PerformHttpRequest(webhookURL, function() end, 'POST', json.encode({
        username   = Config.Webhooks.BotName,
        avatar_url = Config.Webhooks.BotAvatar,
        embeds     = { embed }
    }), { ['Content-Type'] = 'application/json' })
end

-- ── Thread principal ──────────────────────────────────────────────

CreateThread(function()
    if not Config.VipSalary.Enabled then
        print('[alz-boutique] VIP Salary : désactivé dans config.lua')
        return
    end

    local intervalMs = Config.VipSalary.IntervalMinutes * 60 * 1000
    local account    = GetAccountType()

    print(string.format(
        '[alz-boutique] VIP Salary : démarré — versement toutes les %d min en %s | notify: %s',
        Config.VipSalary.IntervalMinutes, account, Config.VipSalary.NotifySystem
    ))

    while true do
        Wait(intervalMs)

        local xPlayers = ESX.GetPlayers()
        if #xPlayers == 0 then goto continue end

        local paidCount = {}

        for _, playerId in ipairs(xPlayers) do
            local xPlayer = ESX.GetPlayerFromId(playerId)
            if not xPlayer then goto nextPlayer end

            local identifier = xPlayer.identifier

            GetActiveVipLevel(identifier, function(vipLevel)
                if not vipLevel then return end

                local levelCfg = Config.VipSalary.Levels[vipLevel]
                if not levelCfg then return end

                PayPlayer(xPlayer, levelCfg.amount)
                NotifyPlayer(playerId, levelCfg.amount, levelCfg.label)

                paidCount[vipLevel] = (paidCount[vipLevel] or 0) + 1

                print(string.format(
                    '[alz-boutique] VIP Salary : $%d versé à %s (%s) [%s]',
                    levelCfg.amount, xPlayer.getName(), identifier, vipLevel
                ))
            end)

            ::nextPlayer::
        end

        Wait(3000)
        for vipLevel, count in pairs(paidCount) do
            local levelCfg = Config.VipSalary.Levels[vipLevel]
            if levelCfg then
                SendSalaryWebhook(levelCfg.label, levelCfg.amount, account, count)
            end
        end

        ::continue::
    end
end)