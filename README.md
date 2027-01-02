# CopNet OS — FiveM Qbox MDT / Tablet

Compact CopNet tablet for FiveM (**Qbox / `qbx_core`** + `oxmysql`) with multi-language support (`DE`, `EN`, `FR`, `ES`), citizen records, criminal complaints, penal code, fine catalog, incident reports, live on-duty overview, the **Illegal** category (drug fields, labs, weapon workbenches, etc.), and a login system with custom password support.

> **Default Password Notice:** On first login, the default password is **`LSPD`** (configured in `config.lua` under `Config.Auth.DefaultPassword`). Optionally, you can define fixed passwords per officer in `Config.Auth.OfficerPasswords`. After logging in, every officer can click **Password** in the sidebar to set their own custom password (stored hashed in `copnet_users`).

## Features

- **Authentication & Passwords:** Login with username (officer name) and password, config default password, optional officer overrides, and custom passwords per `citizenid`.
- **Citizen Records:** Personal data, warrant status, business/company, weapon & driver licenses, and criminal record with case reports.
- **Criminal Complaints:** Create, search, edit, and delete complaints.
- **Penal Code:** Manage categories, sections/paragraphs, and full statutory texts.
- **Fine Catalog:** Maintain fines, jail units, and additional notes/measures.
- **Incident Reports:** Document locations, involved units, status, and timelines.
- **Illegal Sites & Labs:** Track drug fields, labs, weapon workbenches, black market spots, and other illegal locations including GPS/coordinates, suspect/group, and status (`Active`, `Raid Planned`, `Seized`).
- **On Duty:** Live list of all `police` players including callsign, rank, phone number, and duty status.
- **Multi-Language:** German (`de`), English (`en`), French (`fr`), Spanish (`es`).

## Requirements

- FiveM server with **Qbox** (`qbx_core` / QBCore bridge)
- **oxmysql** (`@oxmysql/lib/MySQL.lua`)

## Installation

1. Place the resource into your `resources/` folder (e.g., `copnet`).
2. Import `SQL.txt` into your MySQL/MariaDB database (including `copnet_illegales` and `copnet_users`).
3. Adjust `config.lua` (locale and auth settings).
4. Ensure `oxmysql` and `qbx_core` start before this resource in your `server.cfg`:
   ```cfg
   ensure oxmysql
   ensure qbx_core
   ensure copnet

## Usage
- Command: `/copnet` (restricted to `police` job)

<img width="1821" height="1023" alt="image" src="https://github.com/user-attachments/assets/c93862a2-98b5-4157-8594-a32e061a8797" />
<img width="1084" height="785" alt="image" src="https://github.com/user-attachments/assets/b64a9328-b8fa-4ac5-bc09-7b5811f5c968" />
