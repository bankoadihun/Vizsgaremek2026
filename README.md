<div align="center">

![VendTrack Banner](docs/images/vendtrack-banner.jpg)

# VendTrack

### Ipari automata telemetria, flottakezelő és készletmenedzsment rendszer

Szoftverfejlesztő és -tesztelő szakmai vizsgaremek (2026) | **Székely Levente** & **Bankó Ádám**

[![.NET 8](https://img.shields.io/badge/.NET-8.0-512BD4?style=for-the-badge&logo=dotnet&logoColor=white)](https://dotnet.microsoft.com/)
[![ASP.NET Core](https://img.shields.io/badge/ASP.NET_Core-Web_API_+_SignalR-0078D4?style=for-the-badge&logo=dotnet&logoColor=white)](https://learn.microsoft.com/aspnet/core/)
[![MySQL 8](https://img.shields.io/badge/MySQL-8.0-4479A1?style=for-the-badge&logo=mysql&logoColor=white)](https://www.mysql.com/)
[![WPF](https://img.shields.io/badge/Desktop-C%23_WPF-68217A?style=for-the-badge&logo=windows&logoColor=white)](https://learn.microsoft.com/dotnet/desktop/wpf/)
[![Tailwind CSS](https://img.shields.io/badge/Web_UI-HTML_+_Tailwind_+_JS-06B6D4?style=for-the-badge&logo=tailwindcss&logoColor=white)](https://tailwindcss.com/)
[![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://www.docker.com/)
[![xUnit](https://img.shields.io/badge/Testing-xUnit_%7C_Postman_%7C_Playwright-10B981?style=for-the-badge)](https://xunit.net/)

[Áttekintés](#áttekintés) ·
[Célok](#projekt-céljai) ·
[Funkciók](#funkciók) ·
[Architektúra](#rendszerarchitektúra-és-technológiák) ·
[Adatbázis & ERD](#adatbázis-és-egyedkapcsolat-diagram-erd) ·
[Szimulátor](#automata-szimulátor) ·
[Mappastruktúra](#tervezett-mappastruktúra) ·
[Indítás](#indítás-dockerrel) ·
[Ütemterv](#ütemterv-és-további-ötletek)

</div>

---

## Áttekintés

A **VendTrack** egy étel- és italautomaták központi felügyeletére, készletkövetésére és kasszakezelésére készülő B2B rendszer.

Az automaták üzemeltetésénél gyakori probléma, hogy a cég nem látja pontosan, melyik gépből mi fogyott ki, van-e benne elég visszajáró, vagy éppen leállt-e a hűtése. A VendTrack ezt oldja meg: a diszpécserek és technikusok élőben látják az összes gép állapotát, rekeszenkénti készletét és kasszatartalmát, a rendszer pedig automatikusan összerakja a napi feltöltési listát és küldi a riasztásokat.

**Fontos megkülönböztetés:**
- Ez **nem egy webshop** és nincs vásárlói regisztráció. Az utcán vagy irodaházban bárki közvetlenül a gépnél vásárol készpénzzel vagy bankkártyával.
- A rendszerbe **kizárólag az üzemeltető cég munkatársai** (`Adminisztrátor`, `Diszpécser`, `Szerviztechnikus / Feltöltő`) léphetnek be, szerepkör szerinti jogosultságokkal.

---

## Projekt céljai

| Probléma a gyakorlatban | Amit a VendTrack csinál | Eredmény |
| :--- | :--- | :--- |
| Felesleges kiszállások félig teli gépekhez | Rekeszenkénti készletkövetés + okos feltöltési lista és útvonal-sorrend | Kevesebb üresjárat, célzottabb szervizkörök |
| Későn észrevett hibák (hűtésleállás, elakadt spirál, offline gép) | Valós idejű riasztások (.NET SignalR) 3 súlyossági szinttel | Gyorsabb beavatkozás, nem romlik meg az áru |
| Kifogyó visszajáró vagy megtelt bankjegykazetta | Címletszintű (5 Ft – 20 000 Ft) kasszakövetés minimum/maximum küszöbökkel | Kevesebb elmaradt készpénzes eladás |
| Nehezen követhető pénzmozgás és szervizelések | Tranzakciós és karbantartási napló, opcionális számlaadatokkal | Átlátható elszámolás és visszakereshető előzmények |

### Mit szeretnénk elérni vele technikailag?
1. **Élő eseménykezelés:** A szimulált automaták hibái és vásárlásai oldalfrissítés nélkül, azonnal megjelenjenek a diszpécseri kliensen SignalR-en keresztül.
2. **Hasznos napi feltöltési lista:** A backend a készletszint, a visszajáró állapota, az aktív hibák és a GPS-koordináták alapján állítsa sorba, melyik géphez érdemes először kimenni, és pontosan mit kell vinni.
3. **Tiszta relációs adatbázis:** 11 táblás MySQL 8.0 séma összetett kulcsokkal (`Rekeszek`, `KasszaCimletek`) és teljes hivatkozási integritással.
4. **Demózható háttér-szimulátor:** Állítható intenzitású szimulátor, amivel védésen élőben meg tudjuk mutatni, hogyan reagál a rendszer csúcsforgalomra és hibákra.

<div align="center">

![VendTrack UI Koncepció – WPF Dashboard és Mobil Feltöltési Lista](docs/images/dashboard-concept.jpg)

*Látványterv: asztali WPF diszpécseri felület (balra) és mobilbarát technikusi feltöltési lista (jobbra).*

</div>

---

## Funkciók

### 1. Valós idejű riasztások és értesítések
- Az ASP.NET Core **SignalR** hub azonnal továbbítja az új hibákat és eseményeket a WPF kliensnek és a webes felületnek.
- Három súlyossági szint:
  - `Info` – normál események (pl. gép újraindult, feltöltés kész).
  - `Figyelmeztetés` – közelgő teendő (pl. készlet 25% alatt, valamelyik érmetubus kezd kiürülni).
  - `Kritikus` – azonnali beavatkozás kell (pl. hűtőtér > 8 °C, váratlan ajtónyitás, motor elakadt, gép offline, elfogyott a visszajáró).
- A riasztások nyugtázhatók, a javítás pedig bekerül a `KarbantartasiNaplo` táblába.

### 2. Okos útvonal-prioritizálás és feltöltési lista
- A backend minden gépre számol egy prioritási pontszámot:
  - hány kritikus hiba aktív rajta,
  - mennyi üres vagy alacsony szintű rekesze van,
  - kritikus-e a visszajáró vagy megtelt-e a kassza,
  - hol található a többi géphez képest (`szelesseg_fok`, `hosszusag_fok`).
- A technikus a telefonról is használható webes felületen egy helyen látja:
  1. milyen sorrendben érdemes végigmenni a gépeken,
  2. összesen miből hány darabot kell bepakolnia indulás előtt,
  3. melyik gép melyik rekeszébe (`A1`, `A2`, `B1`...) mennyit kell tölteni, és kell-e pénzt üríteni vagy váltópénzt pótolni.

### 3. Telemetria és gépfelügyelet
- Online / Offline / Hiba státusz követése periodikus heartbeat pingek alapján (`utolso_ping`).
- Hűtőtér hőmérséklet-figyelés és ajtónyitás-érzékelés (`ajto_nyitva`).

### 4. Rekesz- és készletkezelés
- Spirálpozíciók (`A1`–`F8`) nyilvántartása gépenként: aktuális darabszám, max kapacitás, motorstátusz (`OK` / `Elakadt`).
- Sikeres vásárlásnál automatikus készletlevonás, párhuzamos kérések biztonságos kezelésével.

### 5. Kassza- és címletfigyelés
- Külön számolja az érmetubusokat (`5, 10, 20, 50, 100, 200 Ft`) és a bankjegykazettát (`500, 1000, 2000, 5000, 10000, 20000 Ft`).
- Figyeli a minimum visszajáró-szintet (`min_visszajaro_szint`) és a maximális kapacitást, plusz kiszámolja a visszaadandó címleteket.

### 6. Utcai vásárlások és opcionális számlázás
- Rögzíti a fizetési módot (`Keszpenz` / `Bankkartya`), a bedobott és visszaadott összeget, valamint az optikai kiadásérzékelő eredményét (`kiadas_sikeres`).
- Ha a vevő kártyás fizetésnél számlát kér, egy opcionális 1:1 rekord (`SzamlazasiAdatok`) tárolja a számlázási adatokat (név, adószám, cím, e-mail, NAV számlaszám).

### 7. Szerepkörök és jogosultságok (RBAC)

| Szerepkör | Fő felület | Feladatok és jogosultságok |
| :--- | :--- | :--- |
| **Adminisztrátor** | WPF + Web UI | Teljes hozzáférés, gépek és termékek kezelése, árazás, felhasználók kezelése, riportok |
| **Diszpécser** | WPF Desktop | Élő flotta- és térképnézet, valós idejű riasztások kezelése, feltöltési körök felügyelete |
| **Szerviztechnikus / Feltöltő** | Web UI | Napi feltöltési lista, rekeszfeltöltés, kasszaürítés és hibajavítás rögzítése |

---

## Rendszerarchitektúra és technológiák

<div align="center">

![VendTrack Rendszerarchitektúra](docs/images/system-architecture.jpg)

</div>

| Komponens | Technológia | Szerepe |
| :--- | :--- | :--- |
| **Backend & valós idejű kommunikáció** | ASP.NET Core 8 Web API + SignalR (C#) | REST végpontok, üzleti logika, JWT auth, SignalR riasztások, feltöltési lista számítás |
| **Adatbázis** | MySQL 8.0 (EF Core / Pomelo) | 11 relációs tábla, összetett kulcsok, tranzakciókezelés |
| **Diszpécseri kliens** | C# .NET WPF | Asztali dashboard, élő riasztás-panel, gépállapotok és kimutatások |
| **Karbantartói Web UI** | HTML5 + Tailwind CSS + Vanilla JS *(szükség esetén kisebb JS csomagokkal, pl. Chart.js / Leaflet)* | Mobilbarát felület a napi feltöltési listához és helyszíni szerviznaplózáshoz |
| **Hardver szimulátor** | C# .NET 8 Console | Háttérben futó, állítható intenzitású szimulátor (vásárlások, telemetria, hibák) |
| **Konténerizáció** | Docker & Docker Compose | Közös fejlesztői és futtatói környezet |
| **Tesztelés** | xUnit, Postman, Playwright | Unit tesztek, API végpont tesztek, UI folyamat tesztek |

---

## Adatbázis és Egyedkapcsolat-diagram (ERD)

Az adatbázis **11 relációs táblából** áll. A fizikai felépítés miatt a `Rekeszek` és a `KasszaCimletek` tábla összetett elsődleges kulcsot használ, a `Tranzakciok` és `SzamlazasiAdatok` között pedig opcionális 1:1 kapcsolat van.

```mermaid
erDiagram
    Szerepkorok ||--o{ Munkatarsak : "tartalmaz"
    Kategoriak ||--o{ Termekek : "besorol"

    Automatak ||--o{ Rekeszek : "tartalmaz"
    Termekek ||--o{ Rekeszek : "feltoltve"
    Automatak ||--o{ KasszaCimletek : "tarol"

    Automatak ||--o{ Hibajelzesek : "general"
    Automatak ||--o{ Tranzakciok : "kiszolgal"
    Termekek ||--o{ Tranzakciok : "ertekesit"
    Automatak ||--o{ KarbantartasiNaplo : "naploz"
    Munkatarsak ||--o{ KarbantartasiNaplo : "vegez"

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

### Táblák összefoglalása

| # | Tábla | Kulcsok | Szerepe |
| :-: | :--- | :--- | :--- |
| 1 | `Szerepkorok` | `id` (PK) | Jogosultsági szintek |
| 2 | `Munkatarsak` | `id` (PK), `szerepkor_id` (FK) | Belső felhasználói fiókok |
| 3 | `Kategoriak` | `id` (PK) | Termékkategóriák (Üdítők, Kávék, Snack) |
| 4 | `Termekek` | `id` (PK), `kategoria_id` (FK) | Terméktörzs árakkal, ÁFA-val, cikkszámmal |
| 5 | `Automatak` | `id` (PK) | Gépek adatai, GPS-koordinátái és állapota |
| 6 | `Rekeszek` | `automata_id` + `rekesz_szam` (összetett PK), `termek_id` (FK) | Spirálok készlete és motorstátusza |
| 7 | `KasszaCimletek` | `automata_id` + `cimlet_ertek` (összetett PK) | Érmetubusok és bankjegykazetta darabszámai |
| 8 | `Tranzakciok` | `id` (PK), `automata_id` (FK), `termek_id` (FK) | Utcai vásárlások naplója |
| 9 | `SzamlazasiAdatok` | `id` (PK), `tranzakcio_id` (FK, UNIQUE) | Opcionális 1:1 számlaadatok kártyás fizetéshez |
| 10 | `Hibajelzesek` | `id` (PK), `automata_id` (FK) | Telemetriai és hardveres riasztások |
| 11 | `KarbantartasiNaplo` | `id` (PK), `automata_id` (FK), `munkatars_id` (FK) | Feltöltések, ürítések és javítások naplója |

---

## Automata szimulátor

Fizikai automaták helyett egy háttérben futó **.NET Console szimulátor** generálja az eseményeket több gép nevében (heartbeat pingek, hőmérséklet-változás, utcai vásárlások, pénzbedobás és visszajáró, véletlenszerű hibák).

Az intenzitás konfigurációból vagy futásidőben állítható:

| Profil | Vásárlási gyakoriság | Hiba esélye | Mire használjuk |
| :--- | :--- | :--- | :--- |
| **Alacsony** | 30–60 mp | ~1% | Fejlesztés, nyugodt debuggolás |
| **Normál** | 5–15 mp | ~3–5% | Átlagos napi működés tesztelése |
| **Csúcsidő** | 1–3 mp | ~8% | Védési demó – gyorsan látszik a fogyás és a forgalom |
| **Stressz / Hiba-teszt** | < 1 mp | ~20% | SignalR riasztások és párhuzamos kérések terhelése |

---

## Tervezett mappastruktúra

```text
VendTrack/
├── docs/
│   ├── images/                     # Banner, architektúra-ábra, UI látványterv
│   ├── vendtrack_adatbazis_erd_magyar.mmd
│   └── rendszerterv.md
├── src/
│   ├── VendTrack.API/              # ASP.NET Core 8 Web API, SignalR, EF Core (MySQL)
│   ├── VendTrack.Shared/           # Közös DTO-k és enumok
│   ├── VendTrack.Desktop/          # C# WPF diszpécseri kliens
│   ├── VendTrack.Web/              # HTML + Tailwind + Vanilla JS technikusi felület
│   └── VendTrack.Simulator/        # Állítható intenzitású háttér-szimulátor
├── tests/
│   ├── VendTrack.UnitTests/        # xUnit tesztek
│   └── VendTrack.ApiTests/         # Postman kollekciók
├── Dockerfile
├── docker-compose.yml
├── naplo.md                        # Fejlesztési munkanapló
└── README.md
```

---

## Indítás Dockerrel

### Előfeltételek
- [Docker](https://www.docker.com/) és Docker Compose
- Lokális WPF fejlesztéshez: .NET 8 SDK (Windows)

### Parancsok

```bash
# Konténer build és indítás háttérben
docker compose up -d --build

# Belépés a konténerbe
docker exec -it vendtrack-app bash

# Leállítás
docker compose down
```

Használt portok: `8080`, `5000` (API / Web), `3306` (MySQL).

---

## Csapat és munkamegosztás

| Székely Levente – Backend, Adatbázis & Szimulátor | Bankó Ádám – Kliensek (WPF, Web UI) & QA |
| :--- | :--- |
| • ASP.NET Core 8 REST API és SignalR Hub | • C# WPF diszpécseri dashboard és élő riasztás-panel |
| • MySQL 8.0 adatbázis-séma, EF Core migrációk | • HTML + Tailwind + Vanilla JS technikusi Web UI |
| • Okos útvonal-prioritizálás és feltöltési lista | • Mobilbarát feltöltési lista és helyszíni rögzítés |
| • Kassza címletszint- és visszajáró-számítás | • Postman API és Playwright UI tesztek |
| • Állítható intenzitású .NET hardver szimulátor | • Dokumentáció, ERD és védési bemutató |
| • xUnit egységtesztek | • Tesztforgatókönyvek |

---

## Ütemterv és további ötletek

### Mérföldkövek
- [x] **1. fázis:** Koncepció, 11 táblás MySQL ERD, rendszerterv, Docker alapok
- [ ] **2. fázis:** ASP.NET Core 8 API váz, MySQL migrációk, JWT + RBAC, alap végpontok
- [ ] **3. fázis:** SignalR riasztások, kassza/visszajáró logika, feltöltési lista algoritmus, háttér-szimulátor
- [ ] **4. fázis:** WPF diszpécseri kliens és HTML/Tailwind/JS technikusi Web UI
- [ ] **5. fázis:** xUnit és Postman tesztek, finomhangolás, védési demó

### További ötletek (ha marad idő / v2)
- **Fogyás-előrejelzés:** Az utóbbi napok eladásai alapján becslés, kb. hány órán belül ürül ki egy rekesz.
- **PDF / CSV export:** Napi és havi forgalmi, illetve kasszaelszámolási riportok letöltése.
- **Térképes útvonal:** Leaflet.js térkép, ami színnel jelzi a gépek állapotát és az ajánlott szervizkört.
- **QR-kódos gépazonosítás:** A technikus a telefonjával beolvassa a gép QR-kódját, és rögtön megnyílik a feltöltési oldal.
- **Valódi szenzorok bekötése:** Később ESP32 / Raspberry Pi alapú hőmérő és ajtónyitás-érzékelő csatlakoztatása HTTP/MQTT-n.

---

<div align="center">

VendTrack © 2026 – Székely Levente & Bankó Ádám

</div>
