local QBCore = exports['qb-core']:GetCoreObject()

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