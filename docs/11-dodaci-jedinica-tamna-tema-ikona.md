# Korak 11: dodaci (jedinica °C/°F, tamna tema i ikona)

Ovo poglavlje je neobavezno i kratko. Aplikacija radi i bez njega, ali pokazuje još dvije stvari: kako se widgetom upravlja pomoću drugog gumba i kako se prilagođava temi sustava.

## Cilj
Korisnik mijenja jedinicu (°C ili °F) i u aplikaciji i izravno na widgetu. Widget ima tamniju pozadinu u tamnoj temi, a aplikacija ikonu.

## Što radimo
1. **Jedinica.** `TemperatureUnit` je `enum` u mapi `Shared`. Temperature se uvijek čuvaju i prenose u °C, a pretvaraju se tek pri prikazu (`format`). Tako jedinica ne mijenja podatke, samo način na koji ih prikazujemo:

```swift
func convert(_ celsius: Double) -> Double {
    switch self {
    case .celsius: return celsius
    case .fahrenheit: return celsius * 9 / 5 + 32
    }
}
```

2. **Pohrana.** `SharedStore` dobiva `temperatureUnit` na isti način kao odabrani grad: sprema se `rawValue`, a zadana vrijednost je °C. `ForecastEntry` dobiva polje `unit`, provider ga puni iz pohrane, a prikaz ga koristi za sve temperature (`entry.unit.format(...)`).

3. **Prekidač u aplikaciji.** U `ContentView` dodajemo odjeljak "Jedinica" sa `Picker` u segmentiranom obliku. Pri promjeni zapisujemo jedinicu i zovemo `reloadAllTimelines()`, a pri povratku u aplikaciju je ponovno čitamo, jer ju je widget mogao promijeniti.

4. **Drugi gumb na widgetu.** `ToggleTemperatureUnitIntent` radi isto kao `NextCityIntent` iz koraka 7: pročita jedinicu iz pohrane i zapiše suprotnu. Gumb u zaglavlju srednjeg widgeta prikazuje oznaku trenutne jedinice (`°C` ili `°F`). U malom widgetu ga nema zbog tijesnog prostora:

```swift
Button(intent: ToggleTemperatureUnitIntent()) {
    Text(entry.unit.symbol)
}
```

5. **Tamna tema.** Pozadina widgeta postaje zasebni prikaz `WidgetBackground` koji čita `colorScheme` iz okoline i u tamnoj temi koristi tamniji gradijent. Tekst je i dalje bijel, pa ostaje čitljiv u obje teme:

```swift
@Environment(\.colorScheme) private var colorScheme
```

6. **Ikona.** Ikona je slika 1024 × 1024 u `Assets.xcassets/AppIcon.appiconset`. U `project.yml` dodajemo `ASSETCATALOG_COMPILER_APPICON_NAME: AppIcon` da je projekt pronađe.

7. **Testovi.** `TemperatureUnitTests` provjerava pretvorbu i zamjenu jedinice, a `SharedStoreTests` dobiva test za spremanje jedinice. Ukupno je 19 testova.

## Provjera
Na srednjem widgetu pritisni `°C`. Sve temperature, uključujući tjedni redak, prikažu se u °F, a u aplikaciji se segmentirani odabir pomakne na °F:

![Widget u °F](slike/11-widget-fahrenheit.png)

![Aplikacija s odabirom jedinice](slike/11-aplikacija.png)

U tamnoj temi sustava pozadina widgeta je tamnija:

![Widget u tamnoj temi](slike/11-widget-tamna-tema.png)

Aplikacija na početnom zaslonu ima ikonu:

![Ikona aplikacije](slike/11-ikona.png)

## Zašto ovako
- **Pohrana u °C.** Jedna jedinica u podacima i pretvorba samo pri prikazu. Nema pogreške zbog dvostruke pretvorbe, a widget i aplikacija uvijek znaju što su dobili.
- **Isti obrazac kao u koraku 7.** Drugi gumb je isti `AppIntent` s drugom radnjom, pa nismo uveli ništa novo za razumjeti.
- **Tamna tema samo kroz pozadinu.** Tekst je bijel u obje teme, pa se mijenja samo gradijent. Manje grananja u prikazu.

## Izvori
- [Adding interactivity to widgets and Live Activities](https://developer.apple.com/documentation/widgetkit/adding-interactivity-to-widgets-and-live-activities)
- [ColorScheme](https://developer.apple.com/documentation/swiftui/colorscheme)
- [containerBackground(for:alignment:content:)](https://developer.apple.com/documentation/swiftui/view/containerbackground(for:alignment:content:))
- [Configuring your app icon](https://developer.apple.com/documentation/xcode/configuring-your-app-icon)
