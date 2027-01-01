local QBCore = exports['qb-core']:GetCoreObject()

RegisterCommand('copnet', function()
    local Player = QBCore.Functions.GetPlayerData()
    if Player and Player.job and Player.job.name == "police" then
        local langData = Locales[Config.Locale] or Locales.de
        SetNuiFocus(true, true)
        SendNUIMessage({
            action = "open",
            officerName = (Player.charinfo.firstname or "") .. " " .. (Player.charinfo.lastname or ""),
            locale = Config.Locale,
            ui = langData.ui
        })
    else
        QBCore.Functions.Notify(L('no_access'), "error")
    end
end)

RegisterNUICallback('close', function(_, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)

-- AKTEN
RegisterNUICallback('getAllAkten', function(_, cb)
    QBCore.Functions.TriggerCallback('copnet:server:getAllAkten', function(result)
        cb(result or {})
    end)
end)

RegisterNUICallback('getAkteById', function(data, cb)
    if not data.id then cb(false) return end
    QBCore.Functions.TriggerCallback('copnet:server:getAkteById', function(result)
        cb(result or false)
    end, data.id)
end)

RegisterNUICallback('saveAkte', function(data, cb)
    if data and data.firstname ~= "" and data.lastname ~= "" then
        TriggerServerEvent('copnet:server:saveAkte', data)
        QBCore.Functions.Notify(L('akte_saved'), "success")
        cb({ success = true })
    else
        QBCore.Functions.Notify(L('name_required'), "error")
        cb({ success = false })
    end
end)

RegisterNUICallback('deleteAkte', function(data, cb)
    if data and data.id then
        TriggerServerEvent('copnet:server:deleteAkte', data.id)
        QBCore.Functions.Notify(L('akte_deleted'), "primary")
        cb({ success = true })
    else
        cb({ success = false })
    end
end)

-- STRAFANZEIGEN
RegisterNUICallback('getAnzeigen', function(_, cb)
    QBCore.Functions.TriggerCallback('copnet:server:getAnzeigen', function(result)
        cb(result or {})
    end)
end)

RegisterNUICallback('saveAnzeige', function(data, cb)
    if data and data.title ~= "" then
        TriggerServerEvent('copnet:server:saveAnzeige', data)
        QBCore.Functions.Notify(L('anzeige_saved'), "success")
        cb({ success = true })
    else
        QBCore.Functions.Notify(L('title_required'), "error")
        cb({ success = false })
    end
end)

RegisterNUICallback('deleteAnzeige', function(data, cb)
    if data and data.id then
        TriggerServerEvent('copnet:server:deleteAnzeige', data.id)
        QBCore.Functions.Notify(L('anzeige_deleted'), "primary")
        cb({ success = true })
    else
        cb({ success = false })
    end
end)

-- GESETZESBÜCHER
RegisterNUICallback('getGesetze', function(_, cb)
    QBCore.Functions.TriggerCallback('copnet:server:getGesetze', function(result)
        cb(result or {})
    end)
end)

RegisterNUICallback('saveGesetz', function(data, cb)
    if data and data.title ~= "" then
        TriggerServerEvent('copnet:server:saveGesetz', data)
        QBCore.Functions.Notify(L('gesetz_saved'), "success")
        cb({ success = true })
    else
        QBCore.Functions.Notify(L('gesetz_title_required'), "error")
        cb({ success = false })
    end
end)

RegisterNUICallback('deleteGesetz', function(data, cb)
    if data and data.id then
        TriggerServerEvent('copnet:server:deleteGesetz', data.id)
        QBCore.Functions.Notify(L('gesetz_deleted'), "primary")
        cb({ success = true })
    else
        cb({ success = false })
    end
end)

-- BUßGELDKATALOG
RegisterNUICallback('getBussgelder', function(_, cb)
    QBCore.Functions.TriggerCallback('copnet:server:getBussgelder', function(result)
        cb(result or {})
    end)
end)

RegisterNUICallback('saveBussgeld', function(data, cb)
    if data and data.offense ~= "" then
        TriggerServerEvent('copnet:server:saveBussgeld', data)
        QBCore.Functions.Notify(L('bussgeld_saved'), "success")
        cb({ success = true })
    else
        QBCore.Functions.Notify(L('offense_required'), "error")
        cb({ success = false })
    end
end)

RegisterNUICallback('deleteBussgeld', function(data, cb)
    if data and data.id then
        TriggerServerEvent('copnet:server:deleteBussgeld', data.id)
        QBCore.Functions.Notify(L('bussgeld_deleted'), "primary")
        cb({ success = true })
    else
        cb({ success = false })
    end
end)

-- EINSATZBERICHTE
RegisterNUICallback('getEinsatzberichte', function(_, cb)
    QBCore.Functions.TriggerCallback('copnet:server:getEinsatzberichte', function(result)
        cb(result or {})
    end)
end)

RegisterNUICallback('saveEinsatzbericht', function(data, cb)
    if data and data.title ~= "" then
        TriggerServerEvent('copnet:server:saveEinsatzbericht', data)
        QBCore.Functions.Notify(L('einsatz_saved'), "success")
        cb({ success = true })
    else
        QBCore.Functions.Notify(L('einsatz_title_required'), "error")
        cb({ success = false })
    end
end)

RegisterNUICallback('deleteEinsatzbericht', function(data, cb)
    if data and data.id then
        TriggerServerEvent('copnet:server:deleteEinsatzbericht', data.id)
        QBCore.Functions.Notify(L('einsatz_deleted'), "primary")
        cb({ success = true })
    else
        cb({ success = false })
    end
end)

-- MITARBEITER IM DIENST
RegisterNUICallback('getDutyEmployees', function(_, cb)
    QBCore.Functions.TriggerCallback('copnet:server:getDutyEmployees', function(result)
        cb(result or {})
    end)
end)