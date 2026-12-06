# Korak 10: tjedni redak na widgetu i provjera zatvorene aplikacije

## Cilj
Srednji widget prikazuje tjedni sažetak koji je preuzet u koraku 9. Zatim dokazujemo glavnu tvrdnju tutoriala: preuzimanje završi i kad je aplikacija zatvorena.

## Što radimo
1. Unos dobiva tjedni sažetak. Dodajemo ga u `ForecastEntry` kao opcionalno polje, jer sažetak postoji tek nakon prvog preuzimanja:

```swift
struct ForecastEntry: TimelineEntry {
    let date: Date
    let cityName: String
    let state: ForecastState
    let weekly: WeeklySummary?
}
```

2. Provider ga čita iz zajedničke pohrane, i to samo ako vrijedi za odabrani grad (`weeklySummary(for:)` iz koraka 9). Čita ga i u stanju `unavailable`, jer tjedni podaci ne ovise o satnoj prognozi. Placeholder ga nema:

```swift
weekly: store.weeklySummary(for: city)
```

3. Prikaz dodaje redak ispod satne prognoze, samo na srednjem widgetu. Mali widget nema mjesta za njega:

```swift
if family != .systemSmall, let weekly = entry.weekly {
    weeklyLine(weekly)
}
```

```swift
Text("Tjedan: \(formatted(weekly.minimum)) do \(formatted(weekly.maximum)), preuzeto u \(weekly.downloadedAt, format: .dateTime.hour().minute())")
```

Vrijeme preuzimanja je u retku namjerno: tako se na widgetu vidi koliko su podaci svježi.

## Provjera
Pritisni "Preuzmi tjednu prognozu" u aplikaciji. Srednji widget pokaže redak "Tjedan: 3° do 13°, preuzeto u 10:30":

![Srednji widget s tjednim retkom](slike/10-widget-srednji.png)

### Dokaz: preuzimanje završava kad je aplikacija zatvorena
Obično preuzimanje traje djelić sekunde, pa se ne vidi tko ga je završio. Zato smo za probu privremeno usmjerili zahtjev na mali lokalni poslužitelj koji odgovori tek nakon 20 sekundi (i vrati zamjenske vrijednosti, najniža −7 i najviša 22). Potom smo pritisnuli gumb i odmah ugasili aplikaciju. Adresu u kodu smo nakon probe vratili.

| Vrijeme | Događaj |
| --- | --- |
| 10:29:43 | poslužitelj prima zahtjev (pritisak na gumb) |
| 10:29:45 | aplikacija je ugašena |
| 10:30:03 | poslužitelj šalje odgovor |
| 10:30:04 | u zajedničkoj pohrani pojavljuje se sažetak −7 do 22, vrijeme preuzimanja 10:30:04 |

Odgovor je stigao 18 sekundi nakon gašenja aplikacije, a sažetak je ipak spremljen. Tu je posao odradio sustav: preuzimanje je vodio on, a po završetku je ponovno pokrenuo aplikaciju u pozadini da obradi rezultat (`didFinishDownloadingTo`), zatim je `reloadAllTimelines()` osvježio widget. Korisnik za to ne mora otvoriti aplikaciju.

Jedno ograničenje: ako korisnik aplikaciju sam ugasi (povuče je prema gore u prikazu otvorenih aplikacija), iOS je neće ponovno pokrenuti u pozadini dok je korisnik opet ne otvori. Preuzimanje i tada završi, ali se rezultat obradi tek pri sljedećem pokretanju. Probu smo napravili gašenjem procesa iz alata za simulator, što je blaži slučaj od toga.

## Zašto ovako
- **Sažetak u unosu, ne čitanje u prikazu.** Prikaz (`View`) samo crta ono što je u unosu. Čitanje pohrane je posao providera, kao i dohvat prognoze, pa je prikaz jednostavan i lako se pregledava u Xcodeu.
- **Opcionalno polje.** Prije prvog preuzimanja sažetka nema. Redak se tada ne prikazuje, a widget radi kao i dosad.
- **Samo srednji widget.** Mali widget je tijesan. Redak bi ga zatrpao, a satna prognoza je važnija.

## Izvori
- [Keeping a widget up to date](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date)
- [Downloading files in the background](https://developer.apple.com/documentation/foundation/downloading-files-in-the-background)
- [WidgetCenter](https://developer.apple.com/documentation/widgetkit/widgetcenter)
