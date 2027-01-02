Config = Config or {}

Config.Locale = 'de' -- 'de' | 'en' | 'fr' | 'es'

Config.Auth = {
    Enabled = true,
    DefaultPassword = 'LSPD',   -- Standardpasswort beim Erstlogin
    AllowCustomPassword = true, -- Officers dürfen eigenes Passwort setzen/ändern
    MinPasswordLength = 4,
    -- Optional: feste Start-/Override-Passwörter pro Name (Kleinschreibung egal)
    OfficerPasswords = {
        -- ['max mustermann'] = 'Geheim123',
    }
}

Config.IllegalCategories = {
    'Drogenfeld',
    'Labor',
    'Waffenwerkbank',
    'Schwarzmarkt',
    'Sonstiges'
}