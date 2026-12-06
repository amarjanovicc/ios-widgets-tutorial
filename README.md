# Izrada aplikacijskih widgeta na iOS-u

Praktični dio seminara iz kolegija Razvoj aplikacija za mobilne i pametne uređaje (FOI).

Repozitorij je tutorial: svaki commit je jedan korak, a uz njega je poglavlje u mapi `docs/`. Slijedi ih redom i dobit ćeš aplikaciju koja registrira widget, šalje mu podatke i osvježava njegov sadržaj i kad je aplikacija zatvorena.

## Što gradimo
Aplikaciju "Vremenska prognoza" s widgetom u dvije veličine (mali i srednji):
- widget prikazuje temperaturu i prognozu po satima za odabrani grad (podaci s [Open-Meteo](https://open-meteo.com/en/docs), bez ključa)
- grad se bira u aplikaciji ili gumbom na widgetu, a jedinica (°C/°F) drugim gumbom
- aplikacija preuzima tjednu prognozu u pozadini, a srednji widget je prikaže i kad je aplikacija zatvorena
- bez mreže widget prikaže poruku i pokuša ponovno za 5 minuta

## Zahtjevi
- macOS i Xcode 16 ili noviji
- [XcodeGen](https://github.com/yonaskolb/XcodeGen): `brew install xcodegen`
- iOS 17 ili noviji (simulator ili uređaj)

## Pokretanje
```bash
xcodegen generate
open WidgetDemo.xcodeproj
```

Odaberi shemu `WidgetDemo` i simulator, pokreni aplikaciju, pa na početnom zaslonu dugo pritisni prazno mjesto, pritisni `+` i dodaj widget "Vremenska prognoza".

Testovi:
```bash
xcodebuild test -project WidgetDemo.xcodeproj -scheme WidgetDemo \
  -destination 'platform=iOS Simulator,name=iPhone 17'
```

## Poglavlja
1. [Projekt i struktura](docs/01-projekt-i-struktura.md): prazan projekt opisan datotekom `project.yml`.
2. [Widget extension](docs/02-widget-extension.md): prvi widget s ugrađenim podacima.
3. [App Group i zajednička pohrana](docs/03-app-group-i-pohrana.md): aplikacija i widget dijele odabrani grad.
4. [Aplikacija bira grad](docs/04-odabir-grada.md): popis gradova i ručno osvježavanje widgeta.
5. [Timeline](docs/05-timeline.md): više unosa unaprijed i politika `.after`, osvježavanje bez aplikacije.
6. [Prognoza s mreže](docs/06-prognoza-s-mreze.md): satna prognoza, ikone i prikaz po veličini widgeta.
7. [Gumb na widgetu](docs/07-gumb-na-widgetu.md): promjena grada bez otvaranja aplikacije.
8. [Pogreške i stanje bez mreže](docs/08-pogreske-i-stanje-bez-mreze.md): poruka i ponovni pokušaj za 5 minuta.
9. [Pozadinsko preuzimanje](docs/09-pozadinsko-preuzimanje.md): tjedna prognoza preko pozadinske `URLSession`.
10. [Tjedni redak i zatvorena aplikacija](docs/10-tjedni-redak-i-zatvorena-aplikacija.md): prikaz na widgetu i dokaz da radi bez aplikacije.
11. [Dodaci](docs/11-dodaci-jedinica-tamna-tema-ikona.md): °C/°F, tamna tema i ikona (neobavezno).
12. [Zaključak i literatura](docs/12-zakljucak.md)

## Struktura koda
```
WidgetDemo/          aplikacija: WidgetDemoApp, AppDelegate, ContentView, WeeklyDownloader
WidgetDemoWidgets/   widget: Bundle, Widget, Provider, Entry, View, WeatherService
Shared/              ono što dijele aplikacija i widget: modeli, SharedStore, intenti
WidgetDemoTests/     jedinični testovi za logiku bez sučelja
docs/                poglavlja tutoriala i slike
```

## Literatura
Popis izvora je na kraju [zaključka](docs/12-zakljucak.md), a uz svako poglavlje su izvori za taj korak.
