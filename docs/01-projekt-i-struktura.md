# Korak 1: projekt i struktura

## Cilj
Napraviti prazan iOS projekt i dogovoriti pravila na kojima gradimo ostatak. Na kraju koraka aplikacija se pokreće i prikazuje naslov.

## Što radimo
1. Instaliramo XcodeGen: `brew install xcodegen`.
2. Projekt opisujemo u datoteci `project.yml`:

```yaml
name: WidgetDemo
options:
  bundleIdPrefix: hr.foi.rampu
  deploymentTarget:
    iOS: "17.0"
targets:
  WidgetDemo:
    type: application
    platform: iOS
    sources:
      - WidgetDemo
```

3. Slažemo mape. Za sada su dvije datoteke:

```
WidgetDemo/
  WidgetDemoApp.swift
  ContentView.swift
```

Mapu `Shared/` dodajemo tek kad prvi put zatrebamo kod koji dijele aplikacija i widget.

4. Pišemo ulaznu točku i prazan prikaz:

```swift
@main
struct WidgetDemoApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
```

```swift
struct ContentView: View {
    var body: some View {
        NavigationStack {
            Text("Vremenska prognoza")
                .navigationTitle("Vremenska prognoza")
        }
    }
}
```

## Provjera
```bash
xcodegen generate
open WidgetDemo.xcodeproj
```
Pokreni aplikaciju (⌘R). Vidi se zaslon s naslovom "Vremenska prognoza".

![Prazna aplikacija](slike/01-aplikacija.png)

## Zašto ovako
- **Jednostavna struktura.** Aplikacija ima jedan zaslon, pa stanje držimo izravno u `View`-u. ViewModel i protokoli dodali bi puno datoteka bez koristi za ovako malu aplikaciju.
- **iOS 17.** Potreban je zbog interaktivnih widgeta (gumbi koji rade bez otvaranja aplikacije).
- **XcodeGen.** `.xcodeproj` se generira iz `project.yml` i ne ide u repozitorij, pa svaki commit pokazuje samo ono što se stvarno promijenilo.

## Izvori
- [XcodeGen](https://github.com/yonaskolb/XcodeGen)
- [Swift API Design Guidelines](https://www.swift.org/documentation/api-design-guidelines/)
- [SwiftUI](https://developer.apple.com/documentation/swiftui)
