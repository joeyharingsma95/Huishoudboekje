# Huishoudboekje online

Een gedeeld huishoudboekje voor twee personen, bruikbaar op de Mac en de iPhone.

| Onderdeel | Waar | Wat |
|---|---|---|
| De app (`index.html`) | GitHub Pages | Alleen de code, **geen** bedragen of namen |
| De gegevens | Supabase (database, EU) | Alleen zichtbaar na inloggen, per e-mailadres afgeschermd |

Wijzigingen worden automatisch opgeslagen en verschijnen binnen ongeveer 20 seconden bij de ander.

---

## Stap 1 · Supabase-project aanmaken (± 10 min)

1. Maak een gratis account op [supabase.com](https://supabase.com).
2. Kies **New project**:
   - **Name:** `huishoudboekje`
   - **Database password:** laat Supabase er een genereren en bewaar het in je wachtwoordbeheer.
   - **Region:** een regio in Europa, bijvoorbeeld Frankfurt (Central EU).
3. Wacht tot het project klaar is.

## Stap 2 · Database inrichten

1. Open `supabase.sql` en vervang de twee voorbeeld-e-mailadressen door die van jullie:
   ```sql
   ('jouw-email@voorbeeld.nl'),
   ('email-van-je-vrouw@voorbeeld.nl')
   ```
2. Ga in Supabase naar **SQL Editor → New query**, plak het hele script en klik **Run**.
3. Onderaan zie je dan 1 rij met `version = 0`. Dat betekent dat het gelukt is.

## Stap 3 · Accounts aanmaken en registreren uitzetten

1. Ga naar **Authentication → Users → Add user → Create new user**.
   - Vul je e-mailadres en een wachtwoord in.
   - Vink **Auto Confirm User** aan.
   - Doe hetzelfde voor je vrouw. Gebruik precies de e-mailadressen uit stap 2.
2. Ga naar **Authentication → Sign In / Providers** en zet **Allow new users to sign up** **uit**. Dan kan niemand anders een account maken.

## Stap 4 · Sleutels in de app zetten

1. Zoek in Supabase twee gegevens op, via **Project Settings** of de knop **Connect** bovenaan:
   - **Project URL**, bijvoorbeeld `https://abcdefgh.supabase.co`
   - **Publishable key**, die begint met `sb_publishable_`
2. Open `index.html` en zoek de regel:
   ```js
   const CFG={url:'https://JOUWPROJECT.supabase.co',key:'sb_publishable_JOUWSLEUTEL'};
   ```
   Vervang beide waarden door die van jullie. Dit kan ook later op GitHub (zie stap 5.4).

> De publishable key mag openbaar zijn, want die is daarvoor bedoeld. De **secret key** en het **databasewachtwoord** komen nooit in de code of op GitHub.

## Stap 5 · Op GitHub Pages zetten (± 10 min)

1. Maak een account op [github.com](https://github.com) en kies **New repository**:
   - **Name:** `huishoudboekje`
   - **Public** (GitHub Pages is gratis voor openbare repositories; er staan geen persoonlijke gegevens in)
2. Klik **Add file → Upload files** en sleep deze bestanden erin:
   `index.html`, `manifest.webmanifest`, `icon-192.png`, `icon-512.png`, `apple-touch-icon.png`, `README.md`, `supabase.sql`
   Klik **Commit changes**.
3. De map `.github` is op een Mac verborgen. Maak dat bestand daarom zo aan:
   - **Add file → Create new file**
   - Typ als naam: `.github/workflows/keep-alive.yml`
   - Plak de inhoud van `keep-alive.yml` en klik **Commit changes**.
4. Heb je de sleutels nog niet ingevuld? Open `index.html` op GitHub, klik het potlood (✏️), pas de regel `const CFG=` aan en klik **Commit changes**.
5. Ga naar **Settings → Pages**:
   - **Source:** Deploy from a branch
   - **Branch:** `main` / `(root)`, klik **Save**
6. Na 1 tot 2 minuten staat de app op:
   `https://<jouw-gebruikersnaam>.github.io/huishoudboekje/`

## Stap 6 · Database wakker houden

Een gratis Supabase-project wordt gepauzeerd na een week zonder gebruik. De GitHub-taak voorkomt dat.

1. Ga op GitHub naar **Settings → Secrets and variables → Actions → New repository secret** en maak twee secrets aan:
   - `SUPABASE_URL` met jullie Project URL
   - `SUPABASE_KEY` met de publishable key
2. Ga naar **Actions → Supabase wakker houden → Run workflow** om te testen. Groen betekent dat het goed is.

> Wordt het project toch gepauzeerd? Dan krijg je een mail van Supabase. Open het dashboard en klik **Resume project**. Er gaan geen gegevens verloren.

## Stap 7 · Jullie huidige gegevens overzetten (één keer)

1. Open de **oude, lokale** `Huishoudboekje.html` en kies **Beheer → Back-up exporteren**.
2. Open de **online** versie, log in en kies **Beheer → Back-up terugzetten**. Selecteer de `.json` en bevestig.

## Stap 8 · Op de iPhone zetten

1. Open de link in **Safari**.
2. Tik op de **Deel**-knop en kies **Zet op beginscherm**.
3. Open de app via het nieuwe icoon en log één keer in.

Op de Mac kun je de link als bladwijzer opslaan in Safari.

---

## Goed om te weten

| Situatie | Wat er gebeurt |
|---|---|
| Jullie wijzigen tegelijk iets | De tweede wordt niet stil overschreven. Die persoon krijgt een melding, ziet de nieuwste versie en voert de wijziging opnieuw in. |
| Geen internet | Er verschijnt **Niet opgeslagen** met een knop **Opnieuw proberen**. |
| Oude versie terugzetten | Elke opgeslagen versie (de laatste 500) staat in de tabel `boekje_historie`. Zet er een terug via de SQL Editor: |

```sql
-- 1. Bekijk de versies
select version, updated_at, updated_by from public.boekje_historie order by version desc limit 20;
-- 2. Zet versie 123 terug (pas het nummer aan)
update public.boekje set data = (select data from public.boekje_historie where version = 123) where id = 1;
```

- **Back-up:** het gratis Supabase-abonnement maakt geen automatische back-ups. Exporteer daarom af en toe een JSON-back-up via Beheer en bewaar die in iCloud.
- **Wachtwoord vergeten:** ga in Supabase naar **Authentication → Users**, klik op de gebruiker en stel een nieuw wachtwoord in.
- **Wakker-houden-taak:** GitHub kan geplande taken in een openbare repository uitzetten als daar lange tijd niets verandert. Je krijgt dan een mail en kunt de taak met één klik weer aanzetten.
