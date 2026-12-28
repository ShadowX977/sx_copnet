local QBCore = exports['qb-core']:GetCoreObject()

-- Alle Personen für die Übersicht abrufen
QBCore.Functions.CreateCallback('copnet:server:getAllAkten', function(source, cb)
    local result = exports.oxmysql:querySync('SELECT id, firstname, lastname, wanted FROM copnet_akten ORDER BY lastname ASC')
    cb(result or {})
end)

-- Einzelne Akte per ID abrufen
QBCore.Functions.CreateCallback('copnet:server:getAkteById', function(source, cb, akteId)
    local result = exports.oxmysql:singleSync('SELECT * FROM copnet_akten WHERE id = ? LIMIT 1', { akteId })
    
    if result then
        -- Lizenzen und Zusatzfelder aus JSON lesen
        local successLic, extraData = pcall(json.decode, result.licenses)
        local successCri, criData = pcall(json.decode, result.crimes)
        
        extraData = (successLic and type(extraData) == "table") and extraData or {}

        -- Wir extrahieren die neuen Felder aus dem JSON-Objekt
        result.job = extraData.job or ""
        result.address = extraData.address or ""
        result.business = extraData.business or ""

        -- Lizenzen-Objekt für NUI aufbereiten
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

-- Speichern (Ohne neue DB-Spalten zu benötigen!)
RegisterNetEvent('copnet:server:saveAkte', function(data)
    -- Wir bündeln Lizenzen + Job, Adresse und Gewerbe zusammen in EIN JSON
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
        ]], { 
            data.firstname, 
            data.lastname, 
            data.birthdate, 
            data.phone, 
            wantedVal, 
            extraDataJson, 
            crimesJson, 
            data.id 
        })
    else
        exports.oxmysql:insert([[
            INSERT INTO copnet_akten (firstname, lastname, birthdate, phone, wanted, licenses, crimes)
            VALUES (?, ?, ?, ?, ?, ?, ?)
        ]], { 
            data.firstname, 
            data.lastname, 
            data.birthdate, 
            data.phone, 
            wantedVal, 
            extraDataJson, 
            crimesJson 
        })
    end
end)

-- Akte Löschen
RegisterNetEvent('copnet:server:deleteAkte', function(id)
    exports.oxmysql:execute('DELETE FROM copnet_akten WHERE id = ?', { id })
end)