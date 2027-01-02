local QBCore = exports['qb-core']:GetCoreObject()

-- =========================================================
-- AUTH HELPERS
-- =========================================================
local function normalizeName(name)
    return string.lower((name or ''):gsub('%s+', ' '):match('^%s*(.-)%s*$'))
end

local function hashPassword(citizenid, password)
    local raw = tostring(citizenid or '') .. ':copnet_salt_v1:' .. tostring(password or '')
    return tostring(GetHashKey(raw))
end

local function getConfiguredPassword(fullName)
    local authCfg = (Config and Config.Auth) or {}
    local map = authCfg.OfficerPasswords or {}
    local target = normalizeName(fullName)

    for k, v in pairs(map) do
        if normalizeName(k) == target and tostring(v) ~= '' then
            return tostring(v)
        end
    end

    return tostring(authCfg.DefaultPassword or 'LSPD')
end

-- =========================================================
-- AUTH CALLBACKS
-- =========================================================
QBCore.Functions.CreateCallback('copnet:server:login', function(source, cb, username, password)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player or not Player.PlayerData.job or Player.PlayerData.job.name ~= 'police' then
        cb({ ok = false, message = L('no_access') })
        return
    end

    local authCfg = (Config and Config.Auth) or {}
    if authCfg.Enabled == false then
        cb({ ok = true, message = L('auth_success') })
        return
    end

    local char = Player.PlayerData.charinfo or {}
    local fullName = (char.firstname or '') .. ' ' .. (char.lastname or '')
    local expectedName = normalizeName(fullName)
    local inputName = normalizeName(username)
    local citizenid = Player.PlayerData.citizenid

    if inputName == '' or inputName ~= expectedName or not password or password == '' then
        cb({ ok = false, message = L('auth_invalid') })
        return
    end

    local row = exports.oxmysql:singleSync(
        'SELECT password_hash FROM copnet_users WHERE citizenid = ? LIMIT 1',
        { citizenid }
    )

    if row and row.password_hash and row.password_hash ~= '' then
        local givenHash = hashPassword(citizenid, password)
        if row.password_hash == givenHash or row.password_hash == tostring(password) then
            cb({ ok = true, message = L('auth_success') })
        else
            cb({ ok = false, message = L('auth_invalid') })
        end
        return
    end

    local expectedPass = getConfiguredPassword(fullName)
    if tostring(password) == expectedPass then
        cb({ ok = true, message = L('auth_success') })
    else
        cb({ ok = false, message = L('auth_invalid') })
    end
end)

QBCore.Functions.CreateCallback('copnet:server:changePassword', function(source, cb, newPassword)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player or not Player.PlayerData.job or Player.PlayerData.job.name ~= 'police' then
        cb({ ok = false, message = L('no_access') })
        return
    end

    local authCfg = (Config and Config.Auth) or {}
    if authCfg.AllowCustomPassword == false then
        cb({ ok = false, message = L('auth_required') })
        return
    end

    local minLen = tonumber(authCfg.MinPasswordLength) or 4
    if type(newPassword) ~= 'string' or #newPassword < minLen then
        cb({ ok = false, message = L('password_too_short') })
        return
    end

    local char = Player.PlayerData.charinfo or {}
    local fullName = (char.firstname or '') .. ' ' .. (char.lastname or '')
    local citizenid = Player.PlayerData.citizenid
    local pwHash = hashPassword(citizenid, newPassword)

    exports.oxmysql:execute([[
        INSERT INTO copnet_users (citizenid, username, password_hash)
        VALUES (?, ?, ?)
        ON DUPLICATE KEY UPDATE username = VALUES(username), password_hash = VALUES(password_hash)
    ]], { citizenid, fullName, pwHash })

    cb({ ok = true, message = L('password_changed') })
end)

-- =========================================================
-- AKTEN
-- =========================================================
QBCore.Functions.CreateCallback('copnet:server:getAllAkten', function(source, cb)
    local result = exports.oxmysql:querySync('SELECT id, firstname, lastname, wanted FROM copnet_akten ORDER BY lastname ASC')
    cb(result or {})
end)

QBCore.Functions.CreateCallback('copnet:server:getAkteById', function(source, cb, akteId)
    local result = exports.oxmysql:singleSync('SELECT * FROM copnet_akten WHERE id = ? LIMIT 1', { akteId })
    if result then
        local successLic, extraData = pcall(json.decode, result.licenses)
        local successCri, criData = pcall(json.decode, result.crimes)
        extraData = (successLic and type(extraData) == "table") and extraData or {}

        result.job = extraData.job or ""
        result.address = extraData.address or ""
        result.business = extraData.business or ""
        result.licenses = {
            weapon_small = extraData.weapon_small or false,
            weapon_large = extraData.weapon_large or false,
            weapon_hunting = extraData.weapon_hunting or false,
            driver_car = extraData.driver_car or false,
            driver_truck = extraData.driver_truck or false,
            driver_bike = extraData.driver_bike or false,
            driver_plane = extraData.driver_plane or false,
            driver_boat = extraData.driver_boat or false
        }
        result.crimes = (successCri and type(criData) == "table") and criData or {}
        cb(result)
    else
        cb(nil)
    end
end)

RegisterNetEvent('copnet:server:saveAkte', function(data)
    local combinedData = data.licenses or {}
    combinedData.job = data.job or ""
    combinedData.address = data.address or ""
    combinedData.business = data.business or ""

    local extraDataJson = json.encode(combinedData)
    local crimesJson = json.encode(data.crimes or {})
    local wantedVal = (data.wanted == true or data.wanted == 1) and 1 or 0

    if data.id then
        exports.oxmysql:execute([[
            UPDATE copnet_akten
            SET firstname = ?, lastname = ?, birthdate = ?, phone = ?, wanted = ?, licenses = ?, crimes = ?
            WHERE id = ?
        ]], { data.firstname, data.lastname, data.birthdate, data.phone, wantedVal, extraDataJson, crimesJson, data.id })
    else
        exports.oxmysql:insert([[
            INSERT INTO copnet_akten (firstname, lastname, birthdate, phone, wanted, licenses, crimes)
            VALUES (?, ?, ?, ?, ?, ?, ?)
        ]], { data.firstname, data.lastname, data.birthdate, data.phone, wantedVal, extraDataJson, crimesJson })
    end
end)

RegisterNetEvent('copnet:server:deleteAkte', function(id)
    exports.oxmysql:execute('DELETE FROM copnet_akten WHERE id = ?', { id })
end)

-- =========================================================
-- STRAFANZEIGEN
-- =========================================================
QBCore.Functions.CreateCallback('copnet:server:getAnzeigen', function(source, cb)
    local result = exports.oxmysql:querySync('SELECT * FROM copnet_anzeigen ORDER BY id DESC')
    cb(result or {})
end)

RegisterNetEvent('copnet:server:saveAnzeige', function(data)
    if data.id then
        exports.oxmysql:execute([[
            UPDATE copnet_anzeigen
            SET title = ?, suspect = ?, reporter = ?, officer = ?, date = ?, status = ?, description = ?
            WHERE id = ?
        ]], { data.title, data.suspect, data.reporter, data.officer, data.date, data.status, data.description, data.id })
    else
        exports.oxmysql:insert([[
            INSERT INTO copnet_anzeigen (title, suspect, reporter, officer, date, status, description)
            VALUES (?, ?, ?, ?, ?, ?, ?)
        ]], { data.title, data.suspect, data.reporter, data.officer, data.date, data.status, data.description })
    end
end)

RegisterNetEvent('copnet:server:deleteAnzeige', function(id)
    exports.oxmysql:execute('DELETE FROM copnet_anzeigen WHERE id = ?', { id })
end)

-- =========================================================
-- GESETZESBÜCHER
-- =========================================================
QBCore.Functions.CreateCallback('copnet:server:getGesetze', function(source, cb)
    local result = exports.oxmysql:querySync('SELECT * FROM copnet_gesetze ORDER BY category ASC, paragraph ASC')
    cb(result or {})
end)

RegisterNetEvent('copnet:server:saveGesetz', function(data)
    if data.id then
        exports.oxmysql:execute([[
            UPDATE copnet_gesetze
            SET category = ?, paragraph = ?, title = ?, content = ?
            WHERE id = ?
        ]], { data.category, data.paragraph, data.title, data.content, data.id })
    else
        exports.oxmysql:insert([[
            INSERT INTO copnet_gesetze (category, paragraph, title, content)
            VALUES (?, ?, ?, ?)
        ]], { data.category, data.paragraph, data.title, data.content })
    end
end)

RegisterNetEvent('copnet:server:deleteGesetz', function(id)
    exports.oxmysql:execute('DELETE FROM copnet_gesetze WHERE id = ?', { id })
end)

-- =========================================================
-- BUßGELDKATALOG
-- =========================================================
QBCore.Functions.CreateCallback('copnet:server:getBussgelder', function(source, cb)
    local result = exports.oxmysql:querySync('SELECT * FROM copnet_bussgelder ORDER BY category ASC, offense ASC')
    cb(result or {})
end)

RegisterNetEvent('copnet:server:saveBussgeld', function(data)
    if data.id then
        exports.oxmysql:execute([[
            UPDATE copnet_bussgelder
            SET category = ?, offense = ?, fine = ?, jail = ?, notes = ?
            WHERE id = ?
        ]], { data.category, data.offense, tonumber(data.fine) or 0, tonumber(data.jail) or 0, data.notes or "", data.id })
    else
        exports.oxmysql:insert([[
            INSERT INTO copnet_bussgelder (category, offense, fine, jail, notes)
            VALUES (?, ?, ?, ?, ?)
        ]], { data.category, data.offense, tonumber(data.fine) or 0, tonumber(data.jail) or 0, data.notes or "" })
    end
end)

RegisterNetEvent('copnet:server:deleteBussgeld', function(id)
    exports.oxmysql:execute('DELETE FROM copnet_bussgelder WHERE id = ?', { id })
end)

-- =========================================================
-- EINSATZBERICHTE
-- =========================================================
QBCore.Functions.CreateCallback('copnet:server:getEinsatzberichte', function(source, cb)
    local result = exports.oxmysql:querySync('SELECT * FROM copnet_einsatzberichte ORDER BY id DESC')
    cb(result or {})
end)

RegisterNetEvent('copnet:server:saveEinsatzbericht', function(data)
    if data.id then
        exports.oxmysql:execute([[
            UPDATE copnet_einsatzberichte
            SET title = ?, location = ?, date = ?, units = ?, lead_officer = ?, status = ?, report = ?
            WHERE id = ?
        ]], { data.title, data.location, data.date, data.units, data.lead_officer, data.status, data.report, data.id })
    else
        exports.oxmysql:insert([[
            INSERT INTO copnet_einsatzberichte (title, location, date, units, lead_officer, status, report)
            VALUES (?, ?, ?, ?, ?, ?, ?)
        ]], { data.title, data.location, data.date, data.units, data.lead_officer, data.status, data.report })
    end
end)

RegisterNetEvent('copnet:server:deleteEinsatzbericht', function(id)
    exports.oxmysql:execute('DELETE FROM copnet_einsatzberichte WHERE id = ?', { id })
end)

-- =========================================================
-- ILLEGALES (DROGENFELDER, LABORE, WAFFENWERKBANK ETC.)
-- =========================================================
QBCore.Functions.CreateCallback('copnet:server:getIllegales', function(source, cb)
    local result = exports.oxmysql:querySync('SELECT * FROM copnet_illegales ORDER BY id DESC')
    cb(result or {})
end)

RegisterNetEvent('copnet:server:saveIllegales', function(data)
    if not data or (data.title or '') == '' then return end
    if data.id then
        exports.oxmysql:execute([[
            UPDATE copnet_illegales
            SET category = ?, title = ?, location = ?, coords = ?, suspect = ?, officer = ?, date = ?, status = ?, notes = ?
            WHERE id = ?
        ]], {
            data.category or 'Drogenfeld',
            data.title,
            data.location or '',
            data.coords or '',
            data.suspect or '',
            data.officer or '',
            data.date or '',
            data.status or 'Aktiv',
            data.notes or '',
            data.id
        })
    else
        exports.oxmysql:insert([[
            INSERT INTO copnet_illegales (category, title, location, coords, suspect, officer, date, status, notes)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        ]], {
            data.category or 'Drogenfeld',
            data.title,
            data.location or '',
            data.coords or '',
            data.suspect or '',
            data.officer or '',
            data.date or '',
            data.status or 'Aktiv',
            data.notes or ''
        })
    end
end)

RegisterNetEvent('copnet:server:deleteIllegales', function(id)
    if not id then return end
    exports.oxmysql:execute('DELETE FROM copnet_illegales WHERE id = ?', { id })
end)

-- =========================================================
-- MITARBEITER IM DIENST (LIVE)
-- =========================================================
QBCore.Functions.CreateCallback('copnet:server:getDutyEmployees', function(source, cb)
    local players = QBCore.Functions.GetQBPlayers()
    local list = {}

    for _, Player in pairs(players) do
        if Player and Player.PlayerData and Player.PlayerData.job and Player.PlayerData.job.name == "police" then
            local char = Player.PlayerData.charinfo
            local meta = Player.PlayerData.metadata or {}
            table.insert(list, {
                name = (char.firstname or "") .. " " .. (char.lastname or ""),
                rank = (Player.PlayerData.job.grade and Player.PlayerData.job.grade.name) or "Officer",
                callsign = meta.callsign or L('no_callsign'),
                onduty = Player.PlayerData.job.onduty == true,
                phone = char.phone or L('not_available')
            })
        end
    end

    table.sort(list, function(a, b)
        if a.onduty ~= b.onduty then return a.onduty end
        return a.name < b.name
    end)

    cb(list)
end)