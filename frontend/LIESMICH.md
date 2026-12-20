# To-gether – Flutter-App (UI-Prototyp)

Alle Screens aus dem High-Fi-Design als Flutter-Code. Die Daten sind Beispieldaten im Speicher,
es gibt noch kein Backend. State Management: **Provider**.

## Starten

Voraussetzung: Flutter 3.22 oder neuer (`flutter --version`).

```bash
cd to_gether_app

# 1. Einmalig: Plattform-Ordner (android/, ios/, web/ …) erzeugen.
#    Bestehende Dateien (lib/, pubspec.yaml) werden dabei NICHT überschrieben.
flutter create . --project-name to_gether

# 2. flutter create legt eine Beispiel-Testdatei an, die nicht zu unserer App passt:
#    test/widget_test.dart bitte löschen.

# 3. Pakete laden und starten
flutter pub get
flutter run

# Prüfen
flutter analyze
flutter test
```

Die Schrift **Outfit** wird über das Paket `google_fonts` beim ersten Start aus dem Internet geladen.
Für eine Offline-Version die Schriftdateien unter `assets/fonts/` ablegen (siehe Doku von google_fonts).

## Aufbau

```
lib/
  main.dart                  App-Start, Provider, Theme nach persönlicher Farbe
  theme/                     Farben (Carbon, Stone, Dust Grey, Paper …) und Theme/Schrift
  models/                    UserProfile, Friend, Todo, Participant, TodoPart, PersonalColor …
  data/sample_data.dart      Beispieldaten (Tim, Alex, Aleyna, Ali, Jolien …)
  state/app_state.dart       ChangeNotifier mit allen Aktionen (abhaken, einladen, verlassen …)
  utils/format.dart          Datum/Uhrzeit, "To-day" / "To-morrow"
  widgets/                   Buttons, Eingabefelder, Avatare, Fortschrittsbalken, Kalender, Dialoge
  screens/
    auth/                    Login, Registrieren (+ Farbwahl)
    home/home_shell.dart     Tab-Leiste: Home · Activity · Profile
    dashboard/               Dashboard (inkl. leerer Tag), Monatsansicht
    todo/                    Neues ToDo, Bearbeiten, Team-ToDo-Detail, Frist-Picker, Einladen
    activity/                Anfragen, Einladungen, "Earlier"
    profile/                 Profil, Meine Farbe, Username/E-Mail/Passwort, Account löschen, Erledigte ToDos
    friends/                 Freundesliste, Freund suchen
test/app_state_test.dart     Tests für die Kernregel, Farbkonflikt und Freundschaften
```

## Was im Code umgesetzt ist

- **Kernregel** (`Todo.isCompleted`):
  - *Each does their own*: erledigt, wenn alle **verbliebenen** Teilnehmer abgehakt haben.
  - *Split into parts*: erledigt, wenn alle Teile abgehakt sind. Teile von Leuten, die gegangen sind,
    bleiben sichtbar und können mit „I'll do it“ übernommen werden.
- **Persönliche Farbe** als Value Object `PersonalColor` (4 Werte). Das ganze Theme richtet sich danach.
- **Farbkonflikt** (`displayColorsFor`): Ich behalte meine Farbe, ein Freund mit derselben Farbe
  bekommt nur in meiner Ansicht eine freie Farbe. Neben Farben stehen immer Name oder Initiale.
- **Linien-Regel**: Stone für Bedienelemente, Dust Grey für Trenner und Karten.
- **„To-“-Wortspiel** an den emotionalen Stellen (Back to-gether, To-day, Done to-gether! …).
- **Freundschaft beenden**: offene Einladungen werden zurückgezogen, gemeinsame ToDos laufen weiter.

## Nächste Schritte

- **Backend anbinden:** Die Methoden in `AppState` (z. B. `toggleMine`, `addTodo`, `leaveTodo`) sind die
  Stellen, an denen später Aufrufe an euren Spring-Server kommen. Die Screens müssen dafür nicht geändert werden.
- **Login/Registrierung** prüfen aktuell nichts – das kommt mit dem Backend.
- **Push-Benachrichtigungen** (motivierende Nachrichten) sind nur im Design, noch nicht im Code.
