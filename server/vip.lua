-- ══════════════════════════════════════════════════════════════════
-- VIP SYSTEM — server/vip.lua
-- Auteur : Alez — alz-boutique
-- ══════════════════════════════════════════════════════════════════

local ESX = exports["es_extended"]:getSharedObject()

-- Niveaux VIP valides (doit correspondre à Config.Items.vip[].spawnName)
local VALID_VIP_LEVELS = {
    vip_bulle    = true,
    vip_diamant  = true,
    vip_royal    = true,
}

-- ── Utilitaires ──────────────────────────────────────────────────

--- Génère un code VIP aléatoire au format XXXX-XXXX-XXXX
local function GenerateVipCode()
    local chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'
    local function randSegment()
        local s = ''
        for i = 1, 4 do
            local idx = math.random(1, #chars)
            s = s .. chars:sub(idx, idx)
        end
        return s
    end
    return randSegment() .. '-' .. randSegment() .. '-' .. randSegment()
end

--- Calcule le timestamp d'expiration à partir d'un nombre de jours (0 = permanent)
local function CalcExpiry(durationDays)
    if not durationDays or durationDays <= 0 then
        return nil   -- permanent
    end
    local expiry = os.time() + (durationDays * 86400)
    return os.date('%Y-%m-%d %H:%M:%S', expiry)
end

--- Notifie un joueur connecté d'un changement de statut VIP
local function NotifyPlayerVipUpdate(identifier, vipLevel, expiresAt)
    local xPlayers = ESX.GetPlayers()
    for _, playerId in ipairs(xPlayers) do
        local xPlayer = ESX.GetPlayerFromId(playerId)
        if xPlayer and xPlayer.identifier == identifier then
            TriggerClientEvent('alz-boutique:vipStatusUpdate', playerId, vipLevel, expiresAt)
            break
        end
    end
end

--- Notifie un joueur que son VIP a expiré (nil = révoqué)
local function NotifyVipExpired(playerId, vipLevel)
    TriggerClientEvent('alz-boutique:vipExpired', playerId, vipLevel)
end

-- ── Joueur : utiliser un code VIP ────────────────────────────────

ESX.RegisterServerCallback('alz-boutique:redeemVipCode', function(source, cb, code)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then cb(false, "Joueur introuvable") return end

    local identifier = xPlayer.identifier
    code = code:upper():gsub('%s+', '')

    MySQL.Async.fetchAll(
        'SELECT * FROM vip_codes WHERE code = @code AND is_used = 0',
        { ['@code'] = code },
        function(rows)
            if not rows or #rows == 0 then
                cb(false, "Code invalide ou déjà utilisé")
                return
            end

            local row       = rows[1]
            local vipLevel  = row.vip_level
            local duration  = row.duration_days
            local expiresAt = CalcExpiry(duration)

            MySQL.Async.execute(
                'UPDATE vip_codes SET is_used = 1, used_by = @identifier, used_at = NOW() WHERE id = @id',
                { ['@identifier'] = identifier, ['@id'] = row.id },
                function()
                    MySQL.Async.execute([[
                        INSERT INTO player_vip (identifier, vip_level, expires_at, granted_by, granted_at)
                        VALUES (@identifier, @level, @expires, 'code', NOW())
                        ON DUPLICATE KEY UPDATE
                            vip_level  = @level,
                            expires_at = @expires,
                            granted_by = 'code',
                            granted_at = NOW()
                    ]], {
                        ['@identifier'] = identifier,
                        ['@level']      = vipLevel,
                        ['@expires']    = expiresAt
                    }, function()
                        NotifyPlayerVipUpdate(identifier, vipLevel, expiresAt)
                        SendVipCodeUsedWebhook(identifier, xPlayer.getName(), code, vipLevel, duration)
                        cb(true, "VIP " .. vipLevel .. " activé avec succès !")
                    end)
                end
            )
        end
    )
end)

-- ── Admin : attribuer directement un VIP à un joueur connecté ────

ESX.RegisterServerCallback('alz-boutique:adminGrantVip', function(source, cb, targetId, vipLevel, durationDays)
    local xAdmin = ESX.GetPlayerFromId(source)
    if not xAdmin then cb(false, "Admin introuvable") return end

    MySQL.Async.fetchAll(
        'SELECT id FROM boutique_admins WHERE identifier = @identifier',
        { ['@identifier'] = xAdmin.identifier },
        function(rows)
            local isAdmin = (rows and #rows > 0) or (xAdmin.getGroup() == Config.Permissions.addCredits)
            if not isAdmin then
                cb(false, "Vous n'avez pas les permissions")
                return
            end

            if not VALID_VIP_LEVELS[vipLevel] then
                cb(false, "Niveau VIP invalide")
                return
            end

            local xTarget = ESX.GetPlayerFromId(targetId)
            if not xTarget then
                cb(false, "Joueur cible introuvable (doit être connecté)")
                return
            end

            local expiresAt  = CalcExpiry(durationDays)
            local identifier = xTarget.identifier

            MySQL.Async.execute([[
                INSERT INTO player_vip (identifier, vip_level, expires_at, granted_by, granted_at)
                VALUES (@identifier, @level, @expires, @admin, NOW())
                ON DUPLICATE KEY UPDATE
                    vip_level  = @level,
                    expires_at = @expires,
                    granted_by = @admin,
                    granted_at = NOW()
            ]], {
                ['@identifier'] = identifier,
                ['@level']      = vipLevel,
                ['@expires']    = expiresAt,
                ['@admin']      = xAdmin.identifier
            }, function()
                NotifyPlayerVipUpdate(identifier, vipLevel, expiresAt)
                SendAdminGrantVipWebhook(xAdmin.identifier, xAdmin.getName(), identifier, xTarget.getName(), vipLevel, durationDays)
                cb(true, "VIP " .. vipLevel .. " attribué à " .. xTarget.getName())
            end)
        end
    )
end)

-- ── Admin : générer un code VIP ───────────────────────────────────

ESX.RegisterServerCallback('alz-boutique:adminGenerateVipCode', function(source, cb, vipLevel, durationDays)
    local xAdmin = ESX.GetPlayerFromId(source)
    if not xAdmin then cb(false, nil, "Admin introuvable") return end

    MySQL.Async.fetchAll(
        'SELECT id FROM boutique_admins WHERE identifier = @identifier',
        { ['@identifier'] = xAdmin.identifier },
        function(rows)
            local isAdmin = (rows and #rows > 0) or (xAdmin.getGroup() == Config.Permissions.addCredits)
            if not isAdmin then
                cb(false, nil, "Vous n'avez pas les permissions")
                return
            end

            if not VALID_VIP_LEVELS[vipLevel] then
                cb(false, nil, "Niveau VIP invalide")
                return
            end

            local function tryInsertCode(attempts)
                if attempts > 10 then
                    cb(false, nil, "Impossible de générer un code unique")
                    return
                end
                local code = GenerateVipCode()
                MySQL.Async.execute([[
                    INSERT IGNORE INTO vip_codes
                        (code, vip_level, duration_days, created_by, created_at)
                    VALUES
                        (@code, @level, @duration, @admin, NOW())
                ]], {
                    ['@code']     = code,
                    ['@level']    = vipLevel,
                    ['@duration'] = (durationDays > 0) and durationDays or nil,
                    ['@admin']    = xAdmin.identifier
                }, function(rowsAffected)
                    if rowsAffected == 0 then
                        tryInsertCode(attempts + 1)
                    else
                        SendAdminGenerateCodeWebhook(xAdmin.identifier, xAdmin.getName(), code, vipLevel, durationDays)
                        cb(true, code, "Code généré avec succès")
                    end
                end)
            end
            tryInsertCode(1)
        end
    )
end)

-- ── Admin : liste des VIP actifs ──────────────────────────────────

ESX.RegisterServerCallback('alz-boutique:adminGetAllVips', function(source, cb)
    local xAdmin = ESX.GetPlayerFromId(source)
    if not xAdmin then cb({}) return end

    MySQL.Async.fetchAll(
        'SELECT identifier, vip_level, expires_at, granted_by, granted_at FROM player_vip ORDER BY granted_at DESC',
        {},
        function(rows)
            cb(rows or {})
        end
    )
end)

-- ── Admin : révoquer le VIP d'un joueur ──────────────────────────

ESX.RegisterServerCallback('alz-boutique:adminRevokeVip', function(source, cb, targetIdentifier)
    local xAdmin = ESX.GetPlayerFromId(source)
    if not xAdmin then cb(false) return end

    MySQL.Async.execute(
        'DELETE FROM player_vip WHERE identifier = @identifier',
        { ['@identifier'] = targetIdentifier },
        function(rowsAffected)
            if rowsAffected and rowsAffected > 0 then
                -- Trouver le playerId si connecté pour notifier en temps réel
                local xPlayers = ESX.GetPlayers()
                for _, playerId in ipairs(xPlayers) do
                    local xPlayer = ESX.GetPlayerFromId(playerId)
                    if xPlayer and xPlayer.identifier == targetIdentifier then
                        NotifyVipExpired(playerId, nil)
                        break
                    end
                end
                SendAdminRevokeVipWebhook(xAdmin.identifier, xAdmin.getName(), targetIdentifier)
                cb(true)
            else
                cb(false)
            end
        end
    )
end)

-- ── Admin : liste des codes générés ──────────────────────────────

ESX.RegisterServerCallback('alz-boutique:adminGetAllCodes', function(source, cb)
    local xAdmin = ESX.GetPlayerFromId(source)
    if not xAdmin then cb({}) return end

    MySQL.Async.fetchAll(
        'SELECT id, code, vip_level, duration_days, created_by, created_at, used_by, used_at, is_used FROM vip_codes ORDER BY created_at DESC LIMIT 100',
        {},
        function(rows)
            cb(rows or {})
        end
    )
end)

-- ── Admin : supprimer un code non utilisé ────────────────────────

ESX.RegisterServerCallback('alz-boutique:adminDeleteVipCode', function(source, cb, codeId)
    local xAdmin = ESX.GetPlayerFromId(source)
    if not xAdmin then cb(false) return end

    MySQL.Async.execute(
        'DELETE FROM vip_codes WHERE id = @id AND is_used = 0',
        { ['@id'] = codeId },
        function(rowsAffected)
            cb(rowsAffected and rowsAffected > 0)
        end
    )
end)

-- ══════════════════════════════════════════════════════════════════
-- Vérification d'expiration VIP — toutes les minutes
-- Détecte les VIP expirés parmi les joueurs connectés et les notifie
-- Puis supprime tous les expirés en DB (connectés ou non)
-- ══════════════════════════════════════════════════════════════════

CreateThread(function()
    while true do
        Wait(60000)  -- toutes les 60 secondes

        local xPlayers = ESX.GetPlayers()

        -- 1. Vérifier chaque joueur connecté individuellement
        for _, playerId in ipairs(xPlayers) do
            local xPlayer = ESX.GetPlayerFromId(playerId)
            if xPlayer then
                local identifier = xPlayer.identifier
                MySQL.Async.fetchAll(
                    'SELECT vip_level FROM player_vip '
                    .. 'WHERE identifier = @id '
                    .. 'AND expires_at IS NOT NULL '
                    .. 'AND expires_at <= NOW()',
                    { ['@id'] = identifier },
                    function(rows)
                        if rows and #rows > 0 then
                            local expiredLevel = rows[1].vip_level

                            -- Supprimer en DB
                            MySQL.Async.execute(
                                'DELETE FROM player_vip WHERE identifier = @id AND expires_at IS NOT NULL AND expires_at <= NOW()',
                                { ['@id'] = identifier },
                                function(deleted)
                                    if deleted and deleted > 0 then
                                        -- Notifier le joueur en temps réel
                                        NotifyVipExpired(playerId, expiredLevel)
                                        print(string.format(
                                            '[alz-boutique] VIP expiré : %s (%s) — notifié en jeu',
                                            xPlayer.getName(), identifier
                                        ))
                                    end
                                end
                            )
                        end
                    end
                )
            end
        end

        -- 2. Nettoyage global : supprimer les VIP expirés des joueurs NON connectés
        MySQL.Async.execute(
            'DELETE FROM player_vip WHERE expires_at IS NOT NULL AND expires_at <= NOW()',
            {},
            function(rowsAffected)
                if rowsAffected and rowsAffected > 0 then
                    print(string.format('[alz-boutique] %d VIP expiré(s) supprimé(s) (hors ligne)', rowsAffected))
                end
            end
        )
    end
end)

-- ── Vérification VIP à la connexion ──────────────────────────────

AddEventHandler('esx:playerLoaded', function(playerId, xPlayer)
    local identifier = xPlayer.identifier
    MySQL.Async.fetchAll(
        'SELECT vip_level, expires_at FROM player_vip WHERE identifier = @identifier',
        { ['@identifier'] = identifier },
        function(rows)
            if not rows or #rows == 0 then return end

            local vipData   = rows[1]
            local vipLevel  = vipData.vip_level
            local expiresAt = vipData.expires_at

            if expiresAt then
                -- Vérifier si déjà expiré à la connexion
                MySQL.Async.execute(
                    'DELETE FROM player_vip WHERE identifier = @identifier AND expires_at IS NOT NULL AND expires_at <= NOW()',
                    { ['@identifier'] = identifier },
                    function(deleted)
                        if deleted and deleted > 0 then
                            -- VIP expiré pendant que le joueur était hors ligne
                            NotifyVipExpired(playerId, vipLevel)
                            print(string.format(
                                '[alz-boutique] VIP expiré à la connexion : %s (%s)',
                                xPlayer.getName(), identifier
                            ))
                        else
                            -- VIP encore valide, on informe le client
                            TriggerClientEvent('alz-boutique:vipStatusUpdate', playerId, vipLevel, expiresAt)
                        end
                    end
                )
            else
                -- VIP permanent
                TriggerClientEvent('alz-boutique:vipStatusUpdate', playerId, vipLevel, nil)
            end
        end
    )
end)