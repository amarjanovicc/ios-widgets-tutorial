# Korak 2: widget extension

## Cilj
Dodati widget koji se vidi u galeriji i na početnom zaslonu. Podaci su za sada upisani u kod ("Varaždin", 10°), a prave dolaze u idućim koracima.

## Što radimo
1. U `project.yml` dodajemo novi target `WidgetDemoWidgets` i kažemo aplikaciji da ovisi o njemu:

```yaml
  WidgetDemoWidgets:
    type: app-extension
    platform: iOS
    sources:
      - WidgetDemoWidgets
    settings:
      base:
        PRODUCT_BUNDLE_IDENTIFIER: hr.foi.rampu.widgetdemo.widgets
        GENERATE_INFOPLIST_FILE: YES
    info:
      path: WidgetDemoWidgets/Info.plist
      properties:
        CFBundleDisplayName: Vremenska prognoza
        NSExtension:
          NSExtensionPointIdentifier: com.apple.widgetkit-extension
```

Blok `info` je važan: bez ključa `NSExtension` sustav ne prepoznaje ekstenziju i instalacija ne uspije.

2. `ForecastEntry` je podatak za jedan trenutak. Sustav ga prikazuje u vrijeme `date`:

```swift
struct ForecastEntry: TimelineEntry {
    let date: Date
    let cityName: String
    let temperature: Int
}
```

3. `ForecastProvider` daje sustavu unose. Ima tri metode: `placeholder` (galerija i učitavanje), `getSnapshot` (pregled) i `getTimeline` (stvarni sadržaj):

```swift
func getTimeline(in context: Context, completion: @escaping (Timeline<ForecastEntry>) -> Void) {
    completion(Timeline(entries: [entry], policy: .never))
}
```

Politika `.never` znači da widget sam ne traži novo osvježavanje. To mijenjamo u koraku 5.

4. `ForecastWidgetView` je običan SwiftUI prikaz s imenom grada i temperaturom.

5. `ForecastWidget` povezuje provider i prikaz. Pozadinu widgeta u iOS-u 17 treba postaviti kroz `containerBackground`, inače je widget prazan:

```swift
StaticConfiguration(kind: kind, provider: ForecastProvider()) { entry in
    ForecastWidgetView(entry: entry)
        .containerBackground(for: .widget) {
            LinearGradient(colors: [Background.top, Background.bottom], startPoint: .top, endPoint: .bottom)
        }
}
.supportedFamilies([.systemSmall, .systemMedium])
```

6. `WidgetDemoBundle` je ulazna točka ekstenzije (`@main`) i navodi widgete koje ona nudi.

## Provjera
Pokreni aplikaciju na simulatoru. Na početnom zaslonu drži prst na praznom mjestu, pritisni `+` i potraži "Vremenska prognoza". Dodaj mali i srednji widget.

![Srednji widget](slike/02-widget-srednji.png)

![Mali widget](slike/02-widget-mali.png)

## Zašto ovako
- **Zaseban target.** Widget je zaseban proces koji sustav pokreće i zaustavlja neovisno o aplikaciji. Zato ne dijeli memoriju s njom, nego samo pohranu (korak 3).
- **Sustav traži opis, ne crta stalno.** Widget nije mala aplikacija: sustav od njega traži unose, sprema ih kao snimke i prikazuje u zadano vrijeme.

## Izvori
- [WidgetKit](https://developer.apple.com/documentation/widgetkit)
- [Creating a widget extension](https://developer.apple.com/documentation/widgetkit/creating-a-widget-extension)
- [TimelineProvider](https://developer.apple.com/documentation/widgetkit/timelineprovider)
