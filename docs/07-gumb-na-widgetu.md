# Korak 7: gumb za sljedeći grad

## Cilj
Grad se može promijeniti izravno na widgetu, bez otvaranja aplikacije. Gumb ima strelicu: pritisak prebacuje na sljedeći grad u popisu.

## Što radimo
1. Radnju koju gumb izvršava opisujemo kao `AppIntent`. Pri pritisku sustav pokrene `perform()` u procesu widgeta. U njoj čitamo odabrani grad iz zajedničke pohrane i zapisujemo sljedeći:

```swift
struct NextCityIntent: AppIntent {
    static var title: LocalizedStringResource = "Sljedeći grad"

    func perform() async throws -> some IntentResult {
        let store = SharedStore()
        store.selectedCity = CityCatalog.city(after: store.selectedCity)
        return .result()
    }
}
```

Datoteka je u mapi `Shared`, pa je vide i aplikacija i widget. Intent stvara sustav, pa u njemu izravno stvaramo `SharedStore()`.

2. U prikazu widgeta dodajemo zaglavlje s imenom grada i gumbom. Od iOS-a 17 gumb u widgetu prima intent:

```swift
Button(intent: NextCityIntent()) {
    Image(systemName: "arrow.right.circle.fill")
        .font(.title3)
}
.buttonStyle(.plain)
```

Nakon što `perform()` završi, sustav sam osvježava timeline widgeta, pa ne zovemo `reloadAllTimelines()`.

3. Aplikacija mora znati da je grad promijenjen dok je bila u pozadini. U `ContentView` zato pri povratku u aktivno stanje ponovno čitamo grad iz pohrane:

```swift
.onChange(of: scenePhase) { _, newPhase in
    if newPhase == .active {
        selectedCity = SharedStore().selectedCity
    }
}
```

## Provjera
Pokreni aplikaciju i na početnom zaslonu pritisni strelicu na widgetu. Grad se promijeni (npr. Rijeka u Split), a aplikacija se ne otvara. Kad otvoriš aplikaciju, kvačica je uz novi grad.

![Prije pritiska](slike/07-prije.png)

![Poslije pritiska](slike/07-poslije.png)

## Zašto ovako
- **Interakcija bez aplikacije.** `AppIntent` se izvršava u procesu widgeta, pa korisnik ne mora otvoriti aplikaciju za jednostavnu radnju.
- **Isti izvor istine.** Intent, aplikacija i provider čitaju i pišu isti `SharedStore`, pa je odabrani grad uvijek isti na svim mjestima.

## Izvori
- [Adding interactivity to widgets and Live Activities](https://developer.apple.com/documentation/widgetkit/adding-interactivity-to-widgets-and-live-activities)
- [App Intents](https://developer.apple.com/documentation/appintents)
- [ScenePhase](https://developer.apple.com/documentation/swiftui/scenephase)
