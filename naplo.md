# VendTrack Projekt Munkanapló

Ez a dokumentum rögzíti a projekt fejlesztési lépéseit, a felhasználói kéréseket és a rendszerterv módosításait időrendi sorrendben. A projekt szabályzata szerint minden egyes felhasználói interakció (prompt) után automatikusan bővül.

---

## [2026-10-19 20:32] – 1. Lépés: Kezdeti angol nyelvű prompt és ERD generálás
* **Felhasználói kérés:** Angol nyelvű képgenerálási prompt és A4-es adatbázis infografika készítése 8-9 táblával a kiinduló rendszerterv alapján.
* **Elvégzett feladatok:**
  * Eredeti `vendtrack_rendszertervez_si_s_megval_s_t_si_sszefoglal.md` elemzése.
  * 9 táblás angol nyelvű ERD infografika kép generálása fehér háttérrel (`vendtrack_database_infographic_A4.jpg`).
  * Részletes angol promptok kidolgozása Midjourney, DALL-E és Ideogram modellekhez.
  * Kiinduló Mermaid ERD diagram vázlat elkészítése.

---

## [2026-10-19 20:38] – 2. Lépés: Magyar nyelvű változat és kulcsok (PK, FK, Összetett kulcs)
* **Felhasználói kérés:** Magyar nyelvű változat generálása A4 méretben, helyes relációs kulcsokkal (PK, FK, összetett kulcs).
* **Elvégzett feladatok:**
  * Magyar relációs adatmodell kidolgozása explicit kulcsjelölésekkel:
    * `PK`: Elsődleges kulcs
    * `FK`: Idegen kulcs
    * `PK, FK`: Összetett elsődleges kulcs a `Rekeszek` táblánál (`automata_id` + `rekesz_szam`).
  * Magyar nyelvű ERD infografika kép generálása (`vendtrack_adatbazis_infografika_magyar_A4.jpg`).

---

## [2026-10-19 20:49] – 3. Lépés: Szerkeszthető magyar nyelvű Mermaid ERD
* **Felhasználói kérés:** A szerkeszthető Mermaid ERD diagramkód magyarítása és pontosítása.
* **Elvégzett feladatok:**
  * Elkészült a magyar nyelvű Mermaid forrásfájl: `vendtrack_adatbazis_erd_magyar.mmd`.
  * Minden tábla és mező magyar megnevezést és pontos típusleírást kapott.

---

## [2026-10-19 20:52] – 4. Lépés: Kapcsolatok egyértelműsítése a vonalakon
* **Felhasználói kérés:** A Mermaid kód kapcsolati vonalai nehezen voltak leolvashatók (sorok közé mutattak), a kapcsolatok egyértelműsítése volt a cél.
* **Elvégzett feladatok:**
  * A Mermaid kapcsolatok vonalaira explicit forrás- és célmező címkék kerültek (`ForrásTábla.mező -> CélTábla.mező (1:N)`).

---

## [2026-10-19 21:24] – 5. Lépés: Teljes koncepcióváltás – Ipari B2B Telemetria és Kasszakezelés
* **Felhasználói kérés:** A rendszer üzleti logikájának alapvető újratervezése:
  * Nem webshop / nincs vásárlói fiók: az utcai emberek közvetlenül a fizikai gépnél vásárolnak készpénzzel vagy kártyával.
  * Kizárólag az üzemeltető cég munkatársai rendelkeznek bejelentkezési fiókkal.
  * Pénztartály / kassza címletszint követése (aprópénz érmék és bankjegyek aktuális és maximális darabszáma címletenként).
  * Opcionális számlázási adatok tárolása kártyás fizetés esetén.
* **Elvégzett feladatok:**
  * **Rendszertervezési összefoglaló átírása és kibővítése:** [`vendtrack_rendszertervez_si_s_megval_s_t_si_sszefoglal.md`](file:///home/adi293/Documents/Suli/Vizsgaremek/vendtrack_rendszertervez_si_s_megval_s_t_si_sszefoglal.md) frissítve az ipari B2B flottakezelési modellre.
  * **Új adatbázis entitások bevezetése:**
    * `Munkatarsak` és `Szerepkorok` (belső jogosultságok).
    * `KasszaCimletek` (**Összetett kulcs:** `automata_id` + `cimlet_ertek`) – érmetubusok és bankjegykazetta kapacitásfigyelése, visszajáró-hiány riasztás.
    * `Tranzakciok` – utcai fizetési napló készpénz (bedobott/visszajáró) és bankkártya kezeléssel, optikai termékkiadás érzékelővel.
    * `SzamlazasiAdatok` – 1:1 opcionális kapcsolat kártyás számlaigény esetén.
  * Mermaid ERD frissítése az új táblákkal.

---

## [2026-10-19 21:34] – 6. Lépés: Letisztult Mermaid elrendezés és HTML táblázatok eltávolítása
* **Felhasználói kérés:** A Mermaid kód átlátható elrendezése felesleges vonalkeresztezések nélkül, valamint az összes generált HTML táblázat és kép törlése.
* **Elvégzett feladatok:**
  * Az összes `.html`, `.png` és `.jpg` fájl törölve lett a munkamappából.
  * **Mermaid ERD újrarendezése szigorú Top-Down hierarchiába:**
    1. Törzsadatok (`Szerepkorok`, `Kategoriak`)
    2. Alapentitások (`Munkatarsak`, `Termekek`, `Automatak`)
    3. Hálózati egységek (`Rekeszek`, `KasszaCimletek`, `Hibajelzesek`)
    4. Műveletek és naplók (`Tranzakciok`, `KarbantartasiNaplo`)
    5. Számlázás (`SzamlazasiAdatok`)
  * Visszafelé futó élek megszüntetése, a kapcsolatok vonalain lévő zavaró feliratok levétele.

---

## [2026-10-19 21:44] – 7. Lépés: Automatikus naplózási projekt-szabály élesítése
* **Felhasználói kérés:** Kötelező szabály létrehozása az Antigravity projekt agyában, hogy MINDEN felhasználói prompt után automatikusan bővüljön a `naplo.md` fájl.
* **Elvégzett feladatok:**
  * Szabályfájlok létrehozása a projekt gyökerében és felfedezési útvonalain:
    * [`GEMINI.md`](file:///home/adi293/Documents/Suli/Vizsgaremek/GEMINI.md)
    * [`AGENTS.md`](file:///home/adi293/Documents/Suli/Vizsgaremek/AGENTS.md)
    * [`.agents/rules/naplo_szabaly.md`](file:///home/adi293/Documents/Suli/Vizsgaremek/.agents/rules/naplo_szabaly.md)
  * A projekt eddigi összes lépésének részletes feldolgozása és rögzítése a [`naplo.md`](file:///home/adi293/Documents/Suli/Vizsgaremek/naplo.md) fájlban.
  * A szabály innentől kezdve minden további promt esetén kötelező érvényű.

---

## [2026-10-19 21:52] – 8. Lépés: Docker konténerizáció és futtatókörnyezet kialakítása
* **Felhasználói kérés:** Egy általános Docker konténer elkészítése a teljes projekt számára, amibe később mehet a kód és nem igényel egyelőre semmi különöset.
* **Elvégzett feladatok és logikai döntések:**
  * **Alapképernyő és technológia kiválasztása:** A rendszertervben rögzített ASP.NET Core 8 Web API és C# stackre építve a hivatalos `.NET 8 SDK` (`mcr.microsoft.com/dotnet/sdk:8.0`) Linux konténert választottuk alapnak. Ez biztosítja a teljes fordítási és futtatási környezetet, kiegészítve az alapvető eszközökkel (`curl`, `git`, `procps`).
  * **Munkakörnyezet és hálózat előkészítése:** A munkakönyvtár `/app`-ra lett állítva, a tipikus fejlesztői és API portok (`8080`, `5000`, `5001`) megnyitásra kerültek, és a konténer készenléti módban futtatható.
  * **Könnyű kezelhetőség Docker Compose-zal:** Elkészült a `docker-compose.yml`, ami azonnali kötet-szinkronizációt (`.:/app`) és portforwardot biztosít, valamint előkészítve tartalmazza a jövőbeli relációs adatbázis konténer konfigurációját is.
  * **Felesleges fájlok kizárása:** Létrejött a `.dockerignore` az ideiglenes build kimenetek (`bin/`, `obj/`), IDE konfigurációk és naplófájlok elfedésére.
  * **Build és futási teszt:** A konténer sikeresen felépült (`Image vizsgaremek-app Built`) és tesztelve lett a `docker compose up -d` / `down` parancsokkal.
* **Érintett fájlok:**
  * [`Dockerfile`](file:///home/adi293/Documents/Suli/Vizsgaremek/Dockerfile)
  * [`docker-compose.yml`](file:///home/adi293/Documents/Suli/Vizsgaremek/docker-compose.yml)
  * [`.dockerignore`](file:///home/adi293/Documents/Suli/Vizsgaremek/.dockerignore)
  * [`naplo.md`](file:///home/adi293/Documents/Suli/Vizsgaremek/naplo.md)
* **Aktuális projektállapot:** A projekt alap Docker konténere és Compose konfigurációja készen áll; a leendő ASP.NET Core backend és a frontend kód azonnal behelyezhető és konténerizált környezetben futtatható.


---

## [2026-11-05 14:42] – 9. Lépés: GitHub README átdolgozás és projektcélok mélyítése – 5 tisztázó kérdés
* **Felhasználói kérés:** A vizsgaremek GitHub `README.md` teljes átdolgozása képekkel és rendes egyedkapcsolat-diagrammal (ERD), a projekt céljainak mélyebb kidolgozása, valamint 5 projekt-specifikus kérdés feltevése a dokumentáció ötletekkel és konkrét célokkal való bővítéséhez.
* **Elvégzett műveletek:**
  * Átnézve a projekt jelenlegi dokumentációja ([`vendtrack_rendszertervez_si_s_megval_s_t_si_sszefoglal.md`](file:///home/adi293/Documents/Suli/Vizsgaremek/vendtrack_rendszertervez_si_s_megval_s_t_si_sszefoglal.md)) és a 11 táblás Mermaid ERD ([`vendtrack_adatbazis_erd_magyar.mmd`](file:///home/adi293/Documents/Suli/Vizsgaremek/vendtrack_adatbazis_erd_magyar.mmd)).
  * Ellenőrizve a munkamappa és a Git állapot (még nincs létrehozva `README.md` és Git repository).
  * Összeállítva 5 célzott kérdés a vizsgaremek kiemelt funkcióiról, végleges technológiai stackről, a hardver szimulátor működéséről, az ERD lehetséges üzleti bővítéseiről, valamint a README vizuális elemeiről és képeiről.
* **Érintett fájlok:**
  * [`naplo.md`](file:///home/adi293/Documents/Suli/Vizsgaremek/naplo.md)
* **Aktuális projektállapot:** A felhasználó válaszaira várunk az 5 kérdésre, ezt követően elkészül a kibővített, képekkel és végleges ERD-vel ellátott `README.md` és az aktualizált rendszerdokumentáció.


---

## [2026-11-05 14:55] – 10. Lépés: Teljes GitHub README.md, vizuális elemek, architektúra-ábra és 11 táblás ERD elkészítése
* **Felhasználói kérés:** A válaszok alapján a végleges, igényes GitHub `README.md` összeállítása badge-ekkel, képekkel, rendszerarchitektúra-ábrával, 11 táblás egyedkapcsolat-diagrammal (ERD), mélyebb üzleti és szakmai célokkal, koncepciós mappastruktúrával, valamint a végleges technológiai stack (MySQL 8.0, .NET/SignalR, HTML+Tailwind+Vanilla JS, állítható intenzitású háttér-szimulátor) rögzítése.
* **Elvégzett módosítások és műveletek:**
  * **Vizuális anyagok elkészítése (`docs/images/`):**
    * `vendtrack-banner.jpg` – Modern, egységes arculatú projekt Hero Banner.
    * `system-architecture.jpg` – Rendszerarchitektúra ábra (.NET Hardver Szimulátor, Docker Compose: ASP.NET Core 8 Web API + SignalR és MySQL 8.0, WPF Diszpécseri Kliens, Karbantartói Web UI).
    * `dashboard-concept.jpg` – UI látványterv koncepció (WPF diszpécseri dashboard + mobilbarát technikusi feltöltési lista).
  * **Teljes GitHub [`README.md`](file:///home/adi293/Documents/Suli/Vizsgaremek/README.md) létrehozása:**
    * Shields.io technológiai badge-ek és gyors navigációs fejléc.
    * Mélyebb üzleti és szakmai célkitűzések (probléma–megoldás–üzleti hatás mátrix).
    * Kiemelt funkcionális modulok részletezése: **Valós idejű riasztások (.NET SignalR)** és **Okos útvonal-prioritizálás & automatikus feltöltési lista**.
    * Beágyazott, GitHubon natívan renderelődő **11 táblás Mermaid ERD** és entitás-összefoglaló táblázat (a 8–12 táblás vizsgakövetelményhez igazítva).
    * Állítható intenzitású háttér-szimulátor profiltáblázat (`Alacsony`, `Normál`, `Csúcsidő`, `Stressz / Hiba-teszt`).
    * Koncepcionális mappastruktúra, Docker indítási útmutató, 2 fős munkamegosztás, Roadmap és v2.0 továbbfejlesztési ötletek.
  * **Rendszerterv szinkronizálása:** A [`vendtrack_rendszertervez_si_s_megval_s_t_si_sszefoglal.md`](file:///home/adi293/Documents/Suli/Vizsgaremek/vendtrack_rendszertervez_si_s_megval_s_t_si_sszefoglal.md) frissítve a végleges stackkel (MySQL 8.0, SignalR, állítható háttér-szimulátor) és a „10 tábla” elírás javítva 11 táblára.
* **Érintett fájlok:**
  * [`README.md`](file:///home/adi293/Documents/Suli/Vizsgaremek/README.md)
  * [`docs/images/vendtrack-banner.jpg`](file:///home/adi293/Documents/Suli/Vizsgaremek/docs/images/vendtrack-banner.jpg)
  * [`docs/images/system-architecture.jpg`](file:///home/adi293/Documents/Suli/Vizsgaremek/docs/images/system-architecture.jpg)
  * [`docs/images/dashboard-concept.jpg`](file:///home/adi293/Documents/Suli/Vizsgaremek/docs/images/dashboard-concept.jpg)
  * [`vendtrack_rendszertervez_si_s_megval_s_t_si_sszefoglal.md`](file:///home/adi293/Documents/Suli/Vizsgaremek/vendtrack_rendszertervez_si_s_megval_s_t_si_sszefoglal.md)
  * [`naplo.md`](file:///home/adi293/Documents/Suli/Vizsgaremek/naplo.md)
* **Aktuális projektállapot:** A vizsgaremek GitHub `README.md` dokumentációja képekkel, rendszerarchitektúra-ábrával és a végleges 11 táblás ERD-vel készen áll; a projekt következő mérföldköve a Git repó inicializálása és a 2. fázis (ASP.NET Core 8 Web API + MySQL alapok) elindítása.


---

## [2026-11-05 14:57] – 11. Lépés: Git inicializálás és feltöltés GitHubra (`bankoadihun/Vizsgaremek2026`)
* **Felhasználói kérés:** A frissített `README.md` és a projektfájlok feltöltése (push) a GitHub repository-ba.
* **Elvégzett módosítások és műveletek:**
  * A meglévő `bankoadihun/Vizsgaremek2026` GitHub repository azonosítása, a szerzők nevének (**Székely Levente**, **Bankó Ádám**) átvétele az új [`README.md`](file:///home/adi293/Documents/Suli/Vizsgaremek/README.md) fájlba.
  * [`.gitignore`](file:///home/adi293/Documents/Suli/Vizsgaremek/.gitignore) létrehozása (.NET, frontend, környezeti változók és IDE fájlok kizárására).
  * Lokális Git repó inicializálása, összekötése az `origin` (`https://github.com/bankoadihun/Vizsgaremek2026.git`) távoli tárolóval, tiszta commit létrehozása a meglévő `main` ág tetejére, majd push a GitHubra.
* **Érintett fájlok:**
  * [`README.md`](file:///home/adi293/Documents/Suli/Vizsgaremek/README.md)
  * [`.gitignore`](file:///home/adi293/Documents/Suli/Vizsgaremek/.gitignore)
  * [`naplo.md`](file:///home/adi293/Documents/Suli/Vizsgaremek/naplo.md)
* **Aktuális projektállapot:** A teljes átdolgozott dokumentáció, a generált képek (`docs/images/`), a 11 táblás ERD, a Docker konfiguráció és a munkanapló feltöltve és szinkronizálva a `bankoadihun/Vizsgaremek2026` GitHub repó `main` ágán.


---

## [2026-12-08 20:07] – 12. Lépés: README.md szövegének természetessé tétele és feltöltés GitHubra
* **Felhasználói kérés:** Az AI-hatású elemek (pl. `> [!TIP]` és `> [!IMPORTANT]` dobozok, túlzott emojik, sablonos fordulatok) eltávolítása a `README.md`-ből, természetes, emberi hangvételre átírás, majd push a GitHubra.
* **Elvégzett módosítások és műveletek:**
  * Eltávolítva a `> [!TIP]` és `> [!IMPORTANT]` callout doboz, a felesleges fejléc- és lista-emojik, valamint az AI-os/túl hivatalos megfogalmazások a [`README.md`](file:///home/adi293/Documents/Suli/Vizsgaremek/README.md) fájlból.
  * Átírva közvetlen, fejlesztői stílusú magyar szövegre a teljes tartalom, a 3 kép, a badge-ek és a 11 táblás Mermaid ERD megtartásával.
  * Commit és push a `bankoadihun/Vizsgaremek2026` `main` ágára.
* **Érintett fájlok:**
  * [`README.md`](file:///home/adi293/Documents/Suli/Vizsgaremek/README.md)
  * [`naplo.md`](file:///home/adi293/Documents/Suli/Vizsgaremek/naplo.md)
* **Aktuális projektállapot:** A letisztított, természetes hangvételű `README.md` feltöltve GitHubra.
