# Korak 5: timeline s više unosa i politikom `.after`

## Cilj
Widget ne mora tražiti nove podatke svaki sat. Provider odjednom daje sustavu više unosa unaprijed i kaže kad želi novi popis. To je način na koji se widget mijenja i kad je aplikacija zatvorena.

## Što radimo
1. U `getTimeline` više ne vraćamo jedan unos, nego dvanaest, po jedan za svaki sat unaprijed. Svaki unos ima svoj `date`, a sustav ga prikaže u to vrijeme:

```swift
let entries = (0..<Schedule.entryCount).map(makeEntry(hourOffset:))
```

2. Politika kaže sustavu kad da opet pozove `getTimeline`. Sa `.after` tražimo novi popis za šest sati:

```swift
let nextRefresh = Date.now.addingTimeInterval(Schedule.interval)
completion(Timeline(entries: entries, policy: .after(nextRefresh)))
```

3. Konstante držimo u `enum Schedule`, da nema "magičnih" brojeva:

```swift
private enum Schedule {
    static let interval: TimeInterval = 6 * 3600
    static let entryCount = 12
}
```

4. Temperature su još izmišljene (svaki sat za stupanj toplije), da se vidi da unosi stvarno različito izgledaju. Prave podatke dodajemo u koraku 6.

## Provjera
Pokreni aplikaciju. Widget na početnom zaslonu i dalje prikazuje 10°, jer je to prvi unos. Promjenu kroz sate možeš vidjeti u Xcodeu: otvori `ForecastWidget.swift` i u pregledu (canvas) pomakni vremensku crtu na iduće unose. Temperatura raste s 10° na 11° i 12°.

## Zašto ovako
- **Tri politike.** `.atEnd` traži novi popis kad se prikaže zadnji unos, `.after(datum)` u zadano vrijeme, a `.never` nikad (mi smo ga koristili u koraku 2).
- **`.after` je zahtjev, ne obećanje.** Sustav odlučuje kad će stvarno osvježiti widget, ovisno o bateriji i o tome gleda li korisnik widget. Zato pripremamo unose unaprijed: čak i ako osvježavanje kasni, widget prikazuje ispravan sat.
- **Ograničen broj osvježavanja.** Sustav ograničava koliko često widget smije tražiti nove podatke (spominje se okvirno 40 do 70 puta dnevno). Šest sati je daleko ispod toga, a jedan zahtjev pokriva dvanaest sati.
- **Radi bez aplikacije.** Sustav sam poziva provider, pa se widget osvježava i kad je aplikacija zatvorena.

## Izvori
- [Keeping a widget up to date](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date)
- [Timeline](https://developer.apple.com/documentation/widgetkit/timeline)
- [TimelineReloadPolicy](https://developer.apple.com/documentation/widgetkit/timelinereloadpolicy)
