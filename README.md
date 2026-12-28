
# sx_copnet (Qbox)

Kompaktes CopNet Akten- und Strafregister-System für FiveM (Qbox) mit NUI im Schwarz-Grün-Design.

## Features
- **Personenübersicht:** Schnelles Filtern nach Vor- oder Nachnamen inklusive Fahndungs-Status (`GESUCHT` / `OK`)
- **Aktenverwaltung:** Akten anlegen, bearbeiten und löschen (Stammdaten, Job, Wohnadresse, Gewerbe)
- **Lizenzen:** Umschaltbare Waffenscheine (klein, groß, Jagdschein) und Führerscheine (PKW, LKW, Motorrad, Flug, Boot)
- **Strafregister:** Taten & Delikte mit Datum, Geldstrafe ($), Hafteinheiten (HE), Status (`Offen` / `Abgeschlossen`) und eigenem Fallbericht-Modal für Sachverhalte

## Dependencies
- `qbx_core` (mit aktiver QBCore-Bridge)
- `oxmysql`

## Installation
1. Lade die Resource herunter und lege den Ordner `sx_copnet` in deinen `resources`-Ordner.
2. Führe die SQL-Datei `SQL.txt` in deiner Datenbank aus (erstellt die Tabelle `copnet_akten`).
3. Trage in deiner `server.cfg` folgendes ein:
   ```cfg
   ensure sx_copnet

Ingame kann das System von Spielern mit dem Job police über den Befehl /copnet geöffnet werden.

<img width="1169" height="856" alt="Strafakte" src="https://github.com/user-attachments/assets/943e5d57-79ed-441e-8ea7-2612ff09111c" />
<img width="1215" height="923" alt="Neue Akte" src="https://github.com/user-attachments/assets/084521c9-cadf-4c35-9b57-ae37c7e00411" />
<img width="966" height="716" alt="Hauptbild" src="https://github.com/user-attachments/assets/3d7a807a-2c79-4a6f-b2d6-dc74b600c682" />
