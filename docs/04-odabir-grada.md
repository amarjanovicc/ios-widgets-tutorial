# Korak 4: aplikacija bira grad

## Cilj
Korisnik u aplikaciji bira grad, a widget odmah prikazuje odabrani grad.

## Što radimo
1. `ContentView` prikazuje popis gradova iz `CityCatalog`. Odabrani grad ima kvačicu. Početnu vrijednost čitamo iz zajedničke pohrane:

```swift
@State private var selectedCity = SharedStore().selectedCity
```

2. Pritisak na redak zove `select`. Ona radi tri stvari: pamti grad u prikazu, sprema ga u zajedničku pohranu i traži od widgeta novo osvježavanje:

```swift
private func select(_ city: City) {
    selectedCity = city
    SharedStore().selectedCity = city
    WidgetCenter.shared.reloadAllTimelines()
}
```

Zadnji redak je ključan. Widget je zaseban proces i sam ne zna da se grad promijenio. `reloadAllTimelines()` kaže sustavu da pozove `getTimeline` u našem provideru, koji sada pročita novi grad iz pohrane.

## Provjera
Pokreni aplikaciju, pritisni neki grad (npr. Rijeka) i pogledaj početni zaslon. Oba widgeta prikazuju odabrani grad. Temperatura je još uvijek upisana u kod (10°), a prava dolazi u koraku 6.

![Aplikacija](slike/04-aplikacija.png)

![Srednji widget](slike/04-widget-srednji.png)

![Mali widget](slike/04-widget-mali.png)

## Zašto ovako
- **Ručno osvježavanje.** Bez `reloadAllTimelines()` widget bi ostao na starom gradu dok sustav sam ne odluči osvježiti timeline, što može potrajati satima. To je prvi od načina osvježavanja widgeta, a ostali dolaze u koracima 5 i 9.
- **Stanje u prikazu.** Aplikacija ima jedan zaslon, pa odabrani grad držimo izravno u `@State`. Zajednička pohrana je izvor istine za widget.

## Izvori
- [WidgetCenter](https://developer.apple.com/documentation/widgetkit/widgetcenter)
- [Keeping a widget up to date](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date)
- [List](https://developer.apple.com/documentation/swiftui/list)
