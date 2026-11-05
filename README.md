<div align="center">

![VendTrack Banner](docs/images/vendtrack-banner.jpg)

# VendTrack

### Ipari Automata Telemetriai, Flottakezelő és Készletmenedzsment Rendszer

*Szoftverfejlesztő és -tesztelő szakmai vizsgaremek (2026) — Készítették: **Székely Levente** • **Bankó Ádám***

[![.NET 8](https://img.shields.io/badge/.NET-8.0-512BD4?style=for-the-badge&logo=dotnet&logoColor=white)](https://dotnet.microsoft.com/)
[![ASP.NET Core](https://img.shields.io/badge/ASP.NET_Core-Web_API_+_SignalR-0078D4?style=for-the-badge&logo=dotnet&logoColor=white)](https://learn.microsoft.com/aspnet/core/)
[![MySQL 8](https://img.shields.io/badge/MySQL-8.0-4479A1?style=for-the-badge&logo=mysql&logoColor=white)](https://www.mysql.com/)
[![WPF](https://img.shields.io/badge/Desktop-C%23_WPF-68217A?style=for-the-badge&logo=windows&logoColor=white)](https://learn.microsoft.com/dotnet/desktop/wpf/)
[![Tailwind CSS](https://img.shields.io/badge/Web_UI-HTML_+_Tailwind_+_JS-06B6D4?style=for-the-badge&logo=tailwindcss&logoColor=white)](https://tailwindcss.com/)
[![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://www.docker.com/)
[![xUnit](https://img.shields.io/badge/Testing-xUnit_%7C_Postman_%7C_Playwright-10B981?style=for-the-badge)](https://xunit.net/)

[Áttekintés](#-áttekintés) •
[Projekt céljai](#-projekt-céljai-és-üzleti-érték) •
[Funkciók](#-főbb-funkcionális-modulok) •
[Architektúra](#-rendszerarchitektúra-és-technológiai-stack) •
[Adatbázis & ERD](#-adatbázis-terv-és-egyedkapcsolat-diagram-erd) •
[Szimulátor](#-automata-hardver-szimulátor) •
[Mappastruktúra](#-tervezett-mappastruktúra-koncepció) •
[Indítás](#-indítás-és-fejlesztői-környezet) •
[Ütemterv](#-fejlesztési-ütemterv-és-további-ötletek)

</div>

---

## 📌 Áttekintés

A **VendTrack** egy ipari étel- és italautomata-hálózatok központi felügyeletére, valós idejű telemetriájára, készletmenedzsmentjére és intelligens kasszakezelésére tervezett **B2B flottakezelő platform**.

A rendszer célja, hogy megszüntesse az automata-üzemeltetésben jellemző „vakrepülést”: a diszpécserek és szerviztechnikusok valós időben látják minden gép műszaki állapotát, rekeszenkénti készletét és pénzkazettájának címletszintű tartalmát, miközben a rendszer automatikusan prioritizált feltöltési listát és riasztásokat generál.

> [!IMPORTANT]
> **Üzleti modell és felhasználói kör:**
> * **Nem lakossági webshop vagy vásárlói app:** Az utcán, irodaházban vagy pályaudvaron járó vásárlók regisztráció nélkül, közvetlenül a fizikai automatánál vásárolnak készpénzzel vagy bankkártyával.
> * **Kizárólag belső B2B hozzáférés:** A rendszerbe csak az üzemeltető vállalkozás munkatársai (`Adminisztrátor`, `Diszpécser`, `Szerviztechnikus / Feltöltő`) léphetnek be szerepköralapú jogosultsággal (RBAC).

---

## 🎯 Projekt céljai és üzleti érték

### Milyen valós problémákat old meg a VendTrack?

| Üzemeltetési probléma | A VendTrack megoldása | Elvárt üzleti hatás |
| :--- | :--- | :--- |
| **Felesleges, „vakon” történő kiszállások** | Rekeszenkénti készlet- és kasszafigyelés + **Okos útvonal- és feltöltési lista** | Kevesebb üresjárat, célzott napi szervizkörök |
| **Későn észlelt műszaki hibák** (hűtésleállás, elakadt spirál, offline gép) | **Valós idejű riasztások (.NET SignalR)** 3 súlyossági szinttel | Gyors hibaelhárítás, romlandó áru megóvása |
| **Visszajáró-hiány vagy megtelt kazetta miatti bevételkiesés** | Címletszintű (`5 Ft`–`20 000 Ft`) érme- és bankjegy-nyilvántartás küszöbértékekkel | Folyamatos készpénzes eladás, tervezhető ürítés |
| **Átláthatatlan pénzmozgás és szervizelés** | Tranzakciós és karbantartási audit napló, opcionális számlaadat-kezelés | 100%-os elszámoltathatóság és pontos riportok |

### Konkrét szakmai célkitűzések
1. **Azonnali eseményfeldolgozás:** A szimulált automaták által küldött kritikus hibák és vásárlási események másodperceken belül, oldalfrissítés nélkül jelenjenek meg a diszpécseri kliensen SignalR-en keresztül.
2. **Adatvezérelt napi munkaszervezés:** A rendszer a gépek készletszintje, visszajáró-állapota, aktív hibái és GPS-koordinátái alapján automatikusan állítson össze priorizált szerviz- és feltöltési listát.
3. **Konzisztens relációs adatmodell:** Szabályos, 3NF-re törekvő, **11 táblás MySQL 8.0** adatbázis összetett elsődleges kulcsokkal és teljes hivatkozási integritással.
4. **Valósághű, skálázható tesztkörnyezet:** Állítható intenzitású háttér-szimulátor, amely különböző forgalmi profilok mellett bizonyítja a rendszer stabilitását a vizsgavédésen.

<div align="center">

![VendTrack UI Koncepció – WPF Dashboard és Mobil Feltöltési Lista](docs/images/dashboard-concept.jpg)

*Koncepciós látványterv: Diszpécseri asztali dashboard (balra) és mobilbarát technikusi feltöltési lista (jobbra).*

</div>

---

## 🧩 Főbb funkcionális modulok

### 1. 🔔 Valós idejű riasztások és értesítési központ *(Kiemelt modul)*
* **Azonnali push értesítések:** Az ASP.NET Core **SignalR** hub azonnal továbbítja az eseményeket a csatlakozott WPF és Web klienseknek.
* **Súlyossági besorolás:**
  * 🔵 `Info` – normál működési események (pl. sikeres újraindulás, elvégzett feltöltés).
  * 🟡 `Figyelmeztetés` – közelgő beavatkozás (pl. készlet 25% alatt, valamelyik érmetubus minimum szint közelében).
  * 🔴 `Kritikus` – azonnali intézkedést igényel (pl. hűtőtér > 8 °C, jogosulatlan ajtónyitás, motor-elakadás, gép offline, visszajáró elfogyott).
* **Értesítési életciklus:** Nyugtázás, felelős hozzárendelése, megoldás dokumentálása a `KarbantartasiNaplo` táblában.

### 2. 🗺️ Okos útvonal-prioritizálás és automatikus feltöltési lista *(Kiemelt modul)*
* **Prioritási pontszámítás:** A backend minden automatát automatikusan pontoz az alábbi tényezők súlyozásával:
  * Aktív kritikus hibák száma
  * Üres vagy kritikus szintű rekeszek aránya
  * Visszajáró-hiány / kazetta telítettség
  * Földrajzi elhelyezkedés (`szelesseg_fok`, `hosszusag_fok`)
* **Napi szerviz- és bevásárlólista:** A technikus a mobilbarát webes felületen egyetlen kattintással látja:
  1. Milyen sorrendben érdemes felkeresni a gépeket.
  2. Összesítve hány darab termékre van szükség a raktárból az indulás előtt.
  3. Gépenként és rekeszenként (`A1`, `A2`, `B1`…) pontosan mennyit kell betölteni, illetve mely címleteket kell pótolni vagy üríteni.

### 3. 📡 Telemetria és gépfelügyelet
* Online / Offline / Hiba állapot követése periodikus *heartbeat* pingek alapján (`utolso_ping`).
* Belső hűtőtér hőmérséklet-monitorozás (élelmiszerbiztonsági küszöbértékek).
* Ajtónyitás-érzékelés (`ajto_nyitva`) szabotázs és karbantartási hozzáférés detektálásához.

### 4. 📦 Fizikai rekesz- és készletmenedzsment
* Spirál/motor pozíciók (`A1`–`F8`) nyilvántartása gépenként, aktuális darabszámmal, maximális kapacitással és motorstátusszal (`OK` / `Elakadt`).
* Sikeres vásárlás esetén automatikus, versenyhelyzet-mentes készletcsökkentés.

### 5. 💰 Intelligens kassza- és címletkezelés
* Címletenkénti nyilvántartás az érmetubusokra (`5, 10, 20, 50, 100, 200 Ft`) és bankjegykazettára (`500, 1000, 2000, 5000, 10000, 20000 Ft`).
* Minimum visszajáró-küszöb (`min_visszajaro_szint`) és maximum kapacitás figyelése.
* Visszajáró-kalkulációs logika a készpénzes tranzakciókhoz.

### 6. 🧾 Utcai vásárlások naplózása és opcionális számlázás
* Minden vásárlás rögzítése: fizetési mód (`Keszpenz` / `Bankkartya`), bedobott és visszaadott összeg, optikai termékkiadás-érzékelő eredménye (`kiadas_sikeres`).
* Opcionális **1:1 számlázási rekord** (`SzamlazasiAdatok`), ha a vevő kártyás fizetésnél számlát kér (név, adószám, cím, e-mail, NAV számlaszám).

### 7. 🔐 Belső jogosultságkezelés (RBAC)

| Szerepkör | Fő kliens | Jogosultságok és feladatok |
| :--- | :--- | :--- |
| **Adminisztrátor** | WPF + Web UI | Teljes rendszerhozzáférés, gépek és terméktörzs kezelése, árazás, munkatársak kezelése, pénzügyi kimutatások |
| **Diszpécser** | WPF Desktop | Élő flotta- és térképnézet, valós idejű riasztások kezelése, okos feltöltési körök felügyelete |
| **Szerviztechnikus / Feltöltő** | Web UI (Mobilbarát) | Napi feltöltési lista megtekintése, rekeszfeltöltés, kasszaürítés és hibajavítás rögzítése a helyszínen |

---

## 🏗️ Rendszerarchitektúra és technológiai stack

<div align="center">

![VendTrack Rendszerarchitektúra](docs/images/system-architecture.jpg)

</div>

### Technológiai összefoglaló

| Réteg / Komponens | Technológia | Szerep és felelősség |
| :--- | :--- | :--- |
| **Backend API & Real-Time** | **ASP.NET Core 8 Web API + SignalR** (C#) | Üzleti logika, REST végpontok, JWT autentikáció, valós idejű riasztás-továbbítás, okos útvonal-prioritizálás |
| **Adatbázis** | **MySQL 8.0** (EF Core / Pomelo) | Relációs adattárolás, 11 normalizált tábla, összetett kulcsok, tranzakciókezelés |
| **Diszpécseri Asztali Kliens** | **C# .NET WPF** | Flottafelügyeleti dashboard, élő riasztás-panel, gépállapotok és statisztikák |
| **Karbantartói Web UI** | **HTML5 + Tailwind CSS + Vanilla JS** *(+ könnyűsúlyú JS libek, pl. Chart.js / Leaflet)* | Reszponzív, mobilról is kényelmesen használható technikusi felület a napi feltöltési listához és szerviznaplózáshoz |
| **Hardver Szimulátor** | **C# .NET 8 Console** | Háttérben futó, állítható intenzitású automata-szimulátor (vásárlások, telemetria, hibák) |
| **Konténerizáció** | **Docker & Docker Compose** | Egységes, reprodukálható fejlesztői és futtatói környezet |
| **Tesztelés & QA** | **xUnit, Postman, Playwright** | Üzleti logika egységtesztek, API integrációs tesztek, E2E felületi ellenőrzések |

---

## 🗄️ Adatbázis-terv és Egyedkapcsolat-diagram (ERD)

A VendTrack adatbázisa **11 relációs táblára** épül (illeszkedve a vizsgaremek 8–12 táblás szakmai követelményéhez). A tervezés kiemelt elemei a fizikai struktúrát leképező **összetett elsődleges kulcsok** (`Rekeszek`, `KasszaCimletek`) és az opcionális **1:1 számlázási kapcsolat** (`Tranzakciok` → `SzamlazasiAdatok`).

```mermaid
erDiagram
    %% 1. FELSŐ SZINT: Törzsadatok -> Kapcsolt entitások
    Szerepkorok ||--o{ Munkatarsak : "tartalmaz"
    Kategoriak ||--o{ Termekek : "besorol"

    %% 2. KÖZÉPSŐ SZINT: Automata flotta & Fizikai készlet / Kassza
    Automatak ||--o{ Rekeszek : "tartalmaz"
    Termekek ||--o{ Rekeszek : "feltoltve"
    Automatak ||--o{ KasszaCimletek : "tarol"

    %% 3. ALSÓ SZINT: Műveletek, Vásárlások és Telemetria
    Automatak ||--o{ Hibajelzesek : "general"
    Automatak ||--o{ Tranzakciok : "kiszolgal"
    Termekek ||--o{ Tranzakciok : "ertekesit"
    Automatak ||--o{ KarbantartasiNaplo : "naploz"
    Munkatarsak ||--o{ KarbantartasiNaplo : "vegez"

    %% 4. SZÁMLÁZÁS (Opcionális 1:1 kapcsolat)
    Tranzakciok ||--o| SzamlazasiAdatok : "kiallit"

    Szerepkorok {
        int id PK
        string megnevezes "Admin | Diszpecser | Technikus"
        string leiras
        text jogosultsagok
    }

    Munkatarsak {
        int id PK
        int szerepkor_id FK
        string nev
        string email
        string jelszo_hash
        string telefonszam
        datetime utolso_belepes
        boolean aktiv
    }

    Kategoriak {
        int id PK
        string kategoria_nev "Uditok | Kavek | Snack"
        string leiras
    }

    Termekek {
        int id PK
        int kategoria_id FK
        string termeknev
        int egysegar "HUF"
        int afa_kulcs "Szazalek"
        string cikkszam
        string kep_url
    }

    Automatak {
        int id PK
        string gepkod "pl. VEND-BP-01"
        string telepitesi_helyszin
        decimal szelesseg_fok
        decimal hosszusag_fok
        string halozati_statusz "Online | Offline | Hiba"
        decimal belso_homerseklet "Celsius"
        boolean ajto_nyitva
        datetime utolso_ping
    }

    Rekeszek {
        int automata_id PK,FK "Osszetett kulcs"
        string rekesz_szam PK "pl. A1, A2"
        int termek_id FK
        int aktualis_db
        int max_kapacitas
        string motor_statusz "OK | Elakadt"
        datetime utoljara_feltoltve
    }

    KasszaCimletek {
        int automata_id PK,FK "Osszetett kulcs"
        int cimlet_ertek PK "5..20000 HUF"
        string penz_tipus "Erme | Bankjegy"
        int aktualis_db
        int max_kapacitas
        int min_visszajaro_szint
        datetime utolso_urites
    }

    Tranzakciok {
        bigint id PK
        int automata_id FK
        int termek_id FK
        string rekesz_szam
        string fizetesi_mod "Keszpenz | Bankkartya"
        int fizetett_osszeg
        int bedobott_osszeg
        int visszajaro_osszeg
        boolean kiadas_sikeres
        datetime idobelyeg
    }

    SzamlazasiAdatok {
        bigint id PK
        bigint tranzakcio_id FK "UNIQUE (1:1)"
        string vevo_nev
        string adoszam
        string szamlazasi_cim
        string email_cim
        string nav_szamlaszam
        datetime letrehozva
    }

    Hibajelzesek {
        int id PK
        int automata_id FK
        string hiba_kategoria "Mechanika | Kassza | Hutes"
        string sulyossag "Info | Figyelmeztetes | Kritikus"
        string hibakod
        text leiras
        boolean megoldva
        datetime letrehozva
    }

    KarbantartasiNaplo {
        int id PK
        int automata_id FK
        int munkatars_id FK
        string muvelet_tipus "Arufeltoltes | Urites | Javitas"
        text megjegyzes
        datetime elvegezve
    }
```

### A 11 tábla összefoglalása

| # | Tábla | Elsődleges / Idegen kulcsok | Feladata |
| :-: | :--- | :--- | :--- |
| 1 | `Szerepkorok` | `id` (PK) | Belső RBAC jogosultsági szintek definíciója |
| 2 | `Munkatarsak` | `id` (PK), `szerepkor_id` (FK) | Üzemeltető cég munkatársainak fiókjai |
| 3 | `Kategoriak` | `id` (PK) | Termékkategóriák (pl. Üdítők, Kávék, Snack) |
| 4 | `Termekek` | `id` (PK), `kategoria_id` (FK) | Terméktörzs egységárral, ÁFA-kulccsal és cikkszámmal |
| 5 | `Automatak` | `id` (PK) | Fizikai gépek törzsadatai, GPS-koordinátái és aktuális telemetriája |
| 6 | `Rekeszek` | `automata_id` + `rekesz_szam` (**Összetett PK**), `termek_id` (FK) | Gépenkénti fizikai spirálok készlete és motorstátusza |
| 7 | `KasszaCimletek` | `automata_id` + `cimlet_ertek` (**Összetett PK**) | Érmetubusok és bankjegykazetta címletszintű darabszáma |
| 8 | `Tranzakciok` | `id` (PK), `automata_id` (FK), `termek_id` (FK) | Utcai készpénzes/kártyás vásárlások teljes eseménynaplója |
| 9 | `SzamlazasiAdatok` | `id` (PK), `tranzakcio_id` (FK, **UNIQUE**) | Opcionális 1:1 számlaadatok kártyás számlaigényhez |
| 10 | `Hibajelzesek` | `id` (PK), `automata_id` (FK) | Automatikus telemetriai és hardveres riasztások |
| 11 | `KarbantartasiNaplo` | `id` (PK), `automata_id` (FK), `munkatars_id` (FK) | Feltöltések, kasszaürítések és javítások audit naplója |

> [!TIP]
> A szerkeszthető Mermaid forrásfájl külön is megtalálható a projektben: [`vendtrack_adatbazis_erd_magyar.mmd`](vendtrack_adatbazis_erd_magyar.mmd).

---

## ⚙️ Automata Hardver Szimulátor

Mivel fizikai automaták nem állnak rendelkezésre a fejlesztéshez és a védéshez, a rendszer része egy **háttérben futó .NET Console szimulátor**, amely több automata valós idejű működését emulálja REST kéréseken keresztül (heartbeat, hőmérséklet-ingadozás, utcai vásárlások, pénzbedobás/visszajáró, véletlenszerű meghibásodások).

A szimulátor **futásidőben vagy konfigurációból állítható intenzitási profilokkal** rendelkezik:

| Intenzitási profil | Vásárlási gyakoriság | Hiba-valószínűség | Ajánlott felhasználás |
| :--- | :--- | :--- | :--- |
| 🟢 **Alacsony** | Ritka (30–60 mp) | Nagyon alacsony (~1%) | Nyugodt fejlesztés, alap debuggolás |
| 🟡 **Normál** | Életszerű (5–15 mp) | Mérsékelt (~3–5%) | Hétköznapi üzemi viselkedés tesztelése |
| 🟠 **Csúcsidő** | Gyakori (1–3 mp) | Közepes (~8%) | **Vizsgavédés demó** – látványos élő forgalom és gyors készletfogyás |
| 🔴 **Stressz / Hiba-teszt** | Folyamatos (< 1 mp) | Magas (~20%) | Riasztási rendszer, SignalR és konkurens tranzakciók terheléstesztje |

---

## 📁 Tervezett mappastruktúra (Koncepció)

```text
VendTrack/
├── docs/
│   ├── images/                     # README banner, architektúra-ábra, UI koncepciók
│   ├── vendtrack_adatbazis_erd_magyar.mmd
│   └── rendszerterv.md
├── src/
│   ├── VendTrack.API/              # ASP.NET Core 8 Web API, SignalR Hubs, EF Core (MySQL)
│   ├── VendTrack.Shared/           # Közös DTO-k, Enum-ok és konstansok
│   ├── VendTrack.Desktop/          # C# WPF Diszpécseri Dashboard kliens
│   ├── VendTrack.Web/              # HTML5 + Tailwind CSS + Vanilla JS technikusi Web UI
│   └── VendTrack.Simulator/        # Háttérben futó, állítható intenzitású hardver szimulátor
├── tests/
│   ├── VendTrack.UnitTests/        # xUnit üzleti logika tesztek (visszajáró, prioritizálás)
│   └── VendTrack.ApiTests/         # Postman kollekciók & integrációs tesztek
├── Dockerfile                      # .NET 8 SDK fejlesztői/futtatói konténer
├── docker-compose.yml              # Alkalmazás + MySQL 8.0 orchestráció
├── naplo.md                        # Automatikusan vezetett fejlesztési munkanapló
└── README.md
```

---

## 🐳 Indítás és fejlesztői környezet

A projekt alap Docker környezete már elő van készítve (`.NET 8 SDK` konténer + előkészített adatbázis-szolgáltatás a `docker-compose.yml`-ben).

### Előfeltételek
* [Docker](https://www.docker.com/) és Docker Compose
* *(Lokális WPF fejlesztéshez)* .NET 8 SDK + Visual Studio / Rider (Windows)

### Gyors indítás konténerben

```bash
# 1. Konténer felépítése és indítása a háttérben
docker compose up -d --build

# 2. Belépés a fejlesztői konténerbe
docker exec -it vendtrack-app bash

# 3. Konténer leállítása
docker compose down
```

* **Exponált fejlesztői portok:** `8080`, `5000` (API / Web), `3306` (MySQL – aktiváláskor)

---

## 👥 Csapat és munkamegosztás (2 fős projekt)

| 1. Fejlesztő (Székely Levente) – Backend, Adatbázis & Szimuláció | 2. Fejlesztő (Bankó Ádám) – Kliensek (WPF, Web UI) & QA |
| :--- | :--- |
| • ASP.NET Core 8 REST API & SignalR Hub | • C# WPF Diszpécseri Dashboard és élő riasztás-panel |
| • MySQL 8.0 adatbázis-séma, EF Core migrációk | • HTML + Tailwind + Vanilla JS technikusi Web UI |
| • Okos útvonal-prioritizálás és feltöltési lista logika | • Okos feltöltési lista nézet és mobilbarát interakciók |
| • Kassza címletszint- és visszajáró-algoritmus | • Postman API integrációs és Playwright UI tesztek |
| • Állítható intenzitású .NET Hardver Szimulátor | • Rendszerdokumentáció, ERD és bemutatóanyagok |
| • xUnit szerveroldali egységtesztek | • Felhasználói útmutató és védési demó forgatókönyv |

---

## 🗺️ Fejlesztési ütemterv és további ötletek

### Mérföldkövek (Roadmap)
- [x] **1. fázis – Tervezés és alapok:** Üzleti koncepció, 11 táblás MySQL ERD, rendszerdokumentáció, Docker fejlesztői környezet
- [ ] **2. fázis – Backend & Adatbázis:** ASP.NET Core 8 Web API váz, MySQL migrációk, JWT + RBAC jogosultságkezelés, alap CRUD végpontok
- [ ] **3. fázis – Valós idejű mag & Szimulátor:** SignalR értesítési hub, kassza/visszajáró logika, okos feltöltési lista algoritmus, állítható intenzitású háttér-szimulátor
- [ ] **4. fázis – Kliens felületek:** WPF Diszpécseri Dashboard (élő riasztásokkal) + mobilbarát HTML/Tailwind/JS karbantartói Web UI
- [ ] **5. fázis – Tesztelés & Vizsgavédés:** xUnit egységtesztek, Postman tesztcsomag, terheléses demó főpróba

### 💡 További ötletek (v2.0 / opcionális extrák)
* **Prediktív készletfogyás-előrejelzés:** Az elmúlt 7 nap tranzakciós átlaga alapján becslés (*„A `VEND-BP-01` gép `B2` rekesze várhatóan 12 órán belül kiürül”*).
* **Exportálható PDF / CSV riportok:** Napi/havi forgalmi és kasszaelszámolási kimutatások egy kattintással az adminisztrátoroknak.
* **Térképes útvonal-vizualizáció:** Leaflet.js alapú interaktív térkép, amely színkóddal jelzi a gépek sürgősségi szintjét és összeköti az ajánlott napi szervizkört.
* **QR-kódos helyszíni gépazonosítás:** A technikus a webes felületen beolvassa az automata QR-kódját, és azonnal megnyílik az adott gép feltöltési űrlapja.
* **Valós IoT hardver integráció (jövőbeli irány):** MQTT / HTTP bridge ESP32 vagy Raspberry Pi alapú valódi szenzorok (DHT22 hőmérő, mágneses ajtónyitás-érzékelő) bekötéséhez.

---

<div align="center">

*Készült a Szoftverfejlesztő és -tesztelő szakmai vizsgaremek keretében • VendTrack*

</div>
