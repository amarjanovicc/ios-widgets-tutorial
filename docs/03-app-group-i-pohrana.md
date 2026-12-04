# Korak 3: App Group i zajednička pohrana

## Cilj
Aplikacija i widget su dva odvojena procesa i ne dijele memoriju. Da bi widget znao koji je grad odabran, oboje moraju čitati i pisati isto mjesto. U ovom koraku pravimo to mjesto i widget počinje čitati grad iz njega.

## Što radimo
1. U `project.yml` aplikaciji i widgetu dajemo isti App Group. To je dozvola (entitlement) koja im omogućuje zajednički prostor za podatke:

```yaml
    entitlements:
      path: WidgetDemo/WidgetDemo.entitlements
      properties:
        com.apple.security.application-groups:
          - group.hr.foi.rampu.widgetdemo
```

Isto dodajemo i widgetu (`WidgetDemoWidgets`). Oba targeta uz to uključuju mapu `Shared`, pa isti kod koriste i aplikacija i widget:

```yaml
    sources:
      - WidgetDemo
      - Shared
```

2. Ime grupe držimo na jednom mjestu:

```swift
enum AppGroup {
    static let identifier = "group.hr.foi.rampu.widgetdemo"
}
```

3. `City` opisuje grad, a `CityCatalog` je fiksni popis od pet gradova (Varaždin, Zagreb, Rijeka, Split, Osijek). Ima i funkcije `city(withID:)` i `city(after:)` koje trebamo kasnije:

```swift
struct City: Identifiable, Equatable {
    let id: String
    let name: String
    let latitude: Double
    let longitude: Double
}
```

4. `SharedStore` čita i piše odabrani grad u `UserDefaults` koji pripada App Groupu. Grad spremamo kao `id`, a pri čitanju ga tražimo u popisu. Ako ga nema, vraćamo zadani:

```swift
var selectedCity: City {
    get {
        defaults.string(forKey: Key.selectedCityID)
            .flatMap(CityCatalog.city(withID:)) ?? CityCatalog.defaultCity
    }
    nonmutating set { defaults.set(newValue.id, forKey: Key.selectedCityID) }
}
```

`init` prima `UserDefaults` kao parametar sa zadanom vrijednosti. Tako ga u testovima možemo pokrenuti s privremenom pohranom, a u aplikaciji se koristi App Group.

5. Widget sada ime grada čita iz pohrane umjesto da ga ima upisano u kodu:

```swift
private func makeEntry() -> ForecastEntry {
    ForecastEntry(date: .now, cityName: store.selectedCity.name, temperature: 10)
}
```

6. Dodajemo test target `WidgetDemoTests` s testovima za `CityCatalog` i `SharedStore`. To je prva logika koja se može provjeriti bez sučelja.

## Provjera
Pokreni testove (⌘U). Prolazi sedam testova. Widget na početnom zaslonu prikazuje "Varaždin", a to je zadani grad iz pohrane. Odabir drugog grada dolazi u sljedećem koraku.

## Zašto ovako
- **App Group.** Widget je zaseban proces pa ne vidi memoriju aplikacije. App Group je prostor koji oba procesa smiju čitati i pisati.
- **`UserDefaults`.** Dijelimo samo male vrijednosti (odabrani grad, kasnije tjedni sažetak), pa je to najmanji mehanizam koji radi. Za veće podatke bolja bi bila datoteka u zajedničkom spremniku.
- **Potpisivanje.** Bez App Group entitlementa `UserDefaults(suiteName:)` ne uspije i tiho se vraća na običnu pohranu, zasebnu za aplikaciju i widget. Zato pri pokretanju na simulatoru build mora biti potpisan (u Xcodeu odaberi svoj Team u "Signing & Capabilities").

## Izvori
- [Configuring App Groups](https://developer.apple.com/documentation/xcode/configuring-app-groups)
- [Sharing data with your containing app](https://developer.apple.com/documentation/widgetkit/making-a-configurable-widget#Share-data-between-your-app-and-widget)
- [UserDefaults](https://developer.apple.com/documentation/foundation/userdefaults)
