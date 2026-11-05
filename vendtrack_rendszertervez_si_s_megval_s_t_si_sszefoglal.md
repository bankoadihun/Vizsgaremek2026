# VendTrack – Ipari Automata Telemetriai, Flottakezelő és Készletmenedzsment Rendszer

**Szakmai vizsgaremek összefoglaló dokumentáció és rendszerterv**  
*Szoftverfejlesztő és -tesztelő szakma (2 fős projekt)*

---

### 1. Projekt célja és üzleti háttere

A **VendTrack** egy ipari fizikai étel- és italautomata-hálózatok központi felügyeletére, készletmenedzsmentjére és telemetriai adatgyűjtésére tervezett felhőalapú B2B platform.

#### ⚠️ Üzleti modell és felhasználói kör tisztázása:
* **Nem fogyasztói webshop vagy vásárlói mobilalkalmazás:** Az automatákból bárki az utcán/irodaházban járó természetes személy vásárolhat közvetlenül a gép fizikai kezelőfelületén (készpénzzel vagy bankkártyával). Nincs szükségük előzetes regisztrációra vagy fiókra.
* **Célközönség:** Kizárólag az automatákat üzemeltető vállalkozás belső munkatársai (cégtulajdonos, flottamenedzser/diszpécser, szerviztechnikus és feltöltő személyzet).
* **Fő cél:** Az automata-hálózat valós idejű állapotának, hibáinak, termékkészletének és kasszatartalmának távoli felügyelete, ezáltal a felesleges kiszállások megelőzése és a bevételkiesések minimalizálása.

---

### 2. Főbb funkcionális modulok

1. **Valós idejű telemetria és gépfelügyelet:**
   * Automaták online/offline állapotának követése (heartbeat pingek alapján).
   * Belső környezeti paraméterek (hűtőtér hőmérséklete élelmiszerbiztonsági szempontból, ajtónyitás és szabotázs érzékelése, áramszünet naplózás).

2. **Fizikai rekesz- és készletmenedzsment:**
   * Rekeszenkénti készletszint (spirál/motor pozíciók, pl. A1, A2, B1) nyilvántartása.
   * Készlethiány előrejelzése és automatikus feltöltési listák összeállítása a technikusok számára.

3. **Intelligens kassza- és készpénzkezelés (Címletfigyelés):**
   * Az érmevizsgáló tubusok és a bankjegykazetta tartalmának valós idejű számlálása címletenként (pl. 5, 10, 20, 50, 100, 200 Ft érmék és 500, 1000, 2000, 5000, 10000, 20000 Ft bankjegyek).
   * Címletenkénti minimum (visszajáró-hiány) és maximum (kazetta megtelt) küszöbszintek figyelése.
   * Riasztás küldése, ha a gép kifogy a visszajáróból (így megelőzhető a tranzakció-megszakadás) vagy ha a kassza sürgős ürítésre szorul.

4. **Utcai vásárlások naplózása és kártyás számlázási adatkezelés:**
   * Minden utcai vásárlás rögzítése: automata, rekesz, termék, fizetési mód (*Készpénz* / *Bankkártya*), bedobott összeg, visszaadott apró, termékkiadás sikeressége (optikai érzékelő alapján).
   * **Kártyás fizetés és számlaigény:** Amennyiben a vásárló a gép érintőképernyőjén vagy számlázási QR-kódon keresztül számlát kér, a rendszer rögzíti a vevő számlázási adatait (név, adószám, e-mail cím) és generálja a digitális bizonylatot.

5. **Hibaelhárítás és szerviznapló:**
   * Meghibásodások azonnali rögzítése (pl. motor elakadás, érmebedobó eltömődés, hűtésleállás).
   * Karbantartási és készletfeltöltési műveletek, valamint a kasszaürítések pontos audit naplózása.

6. **Belső munkatársi jogosultságkezelés (RBAC):**
   * Kizárólag belső munkatársak léphetnek be a rendszerbe:
     * *Adminisztrátor / Üzemeltető:* Teljes hozzáférés, gépek telepítése, árazás, kimutatások.
     * *Diszpécser:* Gépek állapotának figyelése, feltöltési útvonalak kiosztása.
     * *Szerviztechnikus / Feltöltő:* Készletfeltöltés, kasszaürítés és hibajavítás rögzítése.

---

### 3. Rendszerarchitektúra és technológiai stack

| Komponens | Alkalmazott technológia | Felelősségi kör / Szerep |
| :--- | :--- | :--- |
| **Backend REST API & Real-Time** | ASP.NET Core 8 Web API + SignalR (C#) | Üzleti logika, telemetriai adatfogadás, valós idejű riasztások, okos útvonal-prioritizálás, JWT belső autentikáció |
| **Adatbázis** | MySQL 8.0 | Relációs adatbázis (11 tábla), integritási feltételek, összetett elsődleges kulcsok |
| **Diszpécseri Asztali Kliens** | C# .NET WPF | Diszpécseri és flottamenedzsment dashboard, valós idejű gépstátuszok, SignalR riasztások |
| **Karbantartói / Üzemeltetői Web UI** | HTML5, Tailwind CSS, Vanilla JS *(+ könnyűsúlyú JS csomagok)* | Reszponzív felület technikusoknak az okos feltöltési listához, helyszíni feltöltésekhez és készletellenőrzéshez |
| **Automata Hardver Szimulátor** | C# .NET Console (Háttér-szimulátor) | Állítható intenzitású háttér-szimulátor: telemetria, bedobott pénz, kiadás, hiba-szimuláció |
| **Tesztelés & Minőségbiztosítás** | xUnit, Postman, Playwright | Szerveroldali logikai tesztek, API végpont integrációs tesztek, UI folyamatok |

---

### 4. Adatbázis entitásmodell és kulcsszerkezet

A rendszer **11 relációs táblára** épül (illeszkedve a vizsgaremek 8–12 táblás követelményéhez), amelyek lefedik a flottakezelést, a készletet, a készpénzcímleteket és az utcai tranzakciókat:

```
[Szerepkorok] 1 ───< N [Munkatarsak] 1 ───< N [KarbantartasiNaplo]
                                                      │
                                                      N
                                                      │
[Automatak] 1 ───< N [Rekeszek (Összetett PK)] >─── 1 [Termekek] >─── 1 [Kategoriak]
    │       1 ───< N [KasszaCimletek (Összetett PK)]
    │       1 ───< N [Hibajelzesek]
    │
    1 ───< N [Tranzakciok] 1 ─── 0..1 [SzamlazasiAdatok]
```

#### Kulcstípusok és kiemelt táblák:
1. **`Munkatarsak`:** Belső céges felhasználók (`id` [PK], `szerepkor_id` [FK]).
2. **`Szerepkorok`:** Belső szerepkörök és jogosultsági szintek (`id` [PK]).
3. **`Automatak`:** Fizikai automaták adatai, koordinátái és állapota (`id` [PK]).
4. **`KasszaCimletek`:** **Összetett elsődleges kulcs** (`automata_id` [PK, FK] + `cimlet_ertek` [PK]). Tartalmazza a címlet típusát (Érme/Bankjegy), aktuális és maximális darabszámát, valamint a minimum visszajáró küszöböt.
5. **`Kategoriak`:** Termékkategóriák (`id` [PK]).
6. **`Termekek`:** Terméktörzs adatai, egységár, áfakulcs (`id` [PK], `kategoria_id` [FK]).
7. **`Rekeszek`:** **Összetett elsődleges kulcs** (`automata_id` [PK, FK] + `rekesz_szam` [PK]). Kapcsolódik a `Termekek.id` [FK] mezőhöz.
8. **`Tranzakciok`:** Utcai vásárlási események (`id` [PK], `automata_id` [FK], fizetési mód, bedobott/visszajáró összeg, sikeresség).
9. **`SzamlazasiAdatok`:** Opcionális számlaigény kártyás fizetésnél (`id` [PK], `tranzakcio_id` [FK, UNIQUE] - 1:1 kapcsolat).
10. **`Hibajelzesek`:** Telemetriai és hardveres események, riasztások (`id` [PK], `automata_id` [FK]).
11. **`KarbantartasiNaplo`:** Feltöltések, pénzürítések és javítások audit naplója (`id` [PK], `automata_id` [FK], `munkatars_id` [FK]).

---

### 5. Munkamegosztás a 2 fős fejlesztői csapatban

```
+-------------------------------------------------+    +-------------------------------------------------+
| 1. Fejlesztő (Backend API & Hardver Szimuláció) |    | 2. Fejlesztő (Desktop & Web UI & Minőségbizt.)  |
+-------------------------------------------------+    +-------------------------------------------------+
| • ASP.NET Core REST API telemetriai végpontok   |    | • WPF Diszpécseri Dashboard és Flottatérkép     |
| • Adatbázis architektúra, migrációk, triggerek  |    | • Webes karbantartói felület (helyszíni feltöltés)|
| • Kassza címletszint és visszajáró kalkuláció   |    | • Postman API integrációs tesztek               |
| • Automata hardver és szenzor szimulátor        |    | • Rendszer- és felhasználói dokumentáció        |
| • xUnit szerveroldali egységtesztek             |    | • Relációs ERD adatbázis diagramok elkészítése   |
+-------------------------------------------------+    +-------------------------------------------------+
```

---

### 6. Tesztelési stratégia és kódminőség

* **Egységtesztek (xUnit):**
  * Készpénzkezelési és visszajáró-kiadási algoritmus tesztelése (pl. optimális címletválasztás visszajáróhoz).
  * Készletlevonás és párhuzamos vásárlások kezelése race condition nélkül.
  * Címletszint minimum küszöb elérésekor automatikus hibajelzés generálásának tesztje.
* **API Integrációs tesztek (Postman):**
  * Végpontok tesztelése: telemetriai állapotfrissítés, tranzakció rögzítés, számlaadat mentés, szerviznaplózás.
  * JWT jogosultságvédelem (Admin vs Technikus végponti korlátozások).
* **E2E és szimulációs tesztek:**
  * Teljes vásárlási folyamat szimulációja az automatán: pénzbedobás $\to$ címletszámláló frissülés $\to$ termékkiadás szenzor $\to$ tranzakció rögzítés és készletcsökkenés a központi adatbázisban.