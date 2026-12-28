local QBCore = exports['qb-core']:GetCoreObject()

RegisterCommand('copnet', function()
    local Player = QBCore.Functions.GetPlayerData()
    if Player and Player.job and Player.job.name == "police" then
        SetNuiFocus(true, true)
        SendNUIMessage({ action = "open" })
    else
        QBCore.Functions.Notify("Kein Zugriff auf das CopNet!", "error")
    end
end)

RegisterNUICallback('close', function(_, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterNUICallback('getAllAkten', function(_, cb)
    QBCore.Functions.TriggerCallback('copnet:server:getAllAkten', function(result)
        cb(result or {})
    end)
end)

-- Akte gezielt per ID abrufen
RegisterNUICallback('getAkteById', function(data, cb)
    if not data.id then cb(false) return end
    QBCore.Functions.TriggerCallback('copnet:server:getAkteById', function(result)
        cb(result or false)
    end, data.id)
end)

RegisterNUICallback('saveAkte', function(data, cb)
    if data and data.firstname ~= "" and data.lastname ~= "" then
        TriggerServerEvent('copnet:server:saveAkte', data)
        QBCore.Functions.Notify("Akte gespeichert!", "success")
        cb({ success = true })
    else
        QBCore.Functions.Notify("Vor- und Nachname erforderlich!", "error")
        cb({ success = false })
    end
end)

RegisterNUICallback('deleteAkte', function(data, cb)
    if data and data.id then
        TriggerServerEvent('copnet:server:deleteAkte', data.id)
        QBCore.Functions.Notify("Akte gelöscht!", "primary")
        cb({ success = true })
    else
        cb({ success = false })
    end
end)