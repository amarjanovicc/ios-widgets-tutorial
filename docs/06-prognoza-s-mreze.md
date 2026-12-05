# Korak 6: satna prognoza s mreže i ikone

## Cilj
Widget prikazuje stvarnu temperaturu i prognozu po satima za odabrani grad, s ikonom vremena. Mali widget pokazuje tri sata, a srednji pet.

## Što radimo
1. Podatke dohvaćamo s [Open-Meteo](https://open-meteo.com/en/docs) API-ja, koji ne traži ključ. `WeatherService` šalje zahtjev za temperaturu, vremenski kod i podatak je li dan, za dva dana unaprijed:

```swift
URLQueryItem(name: "hourly", value: "temperature_2m,weather_code,is_day"),
URLQueryItem(name: "forecast_days", value: "2"),
URLQueryItem(name: "timeformat", value: "unixtime")
```

2. Imena polja u odgovoru (`temperature_2m`, `weather_code`) ne odgovaraju Swift imenima, pa ih izričito navodimo u `CodingKeys`:

```swift
enum CodingKeys: String, CodingKey {
    case time
    case temperatures = "temperature_2m"
    case weatherCodes = "weather_code"
    case isDay = "is_day"
}
```

Pazi: `keyDecodingStrategy = .convertFromSnakeCase` ovdje ne radi, jer `temperature_2m` pretvara u `temperature2M`, a ne u `temperature2m`.

3. `HourlyForecast` je jedan sat prognoze, a `WeatherCondition` pretvara vremenski kod (WMO) u stanje i ime ikone:

```swift
func symbolName(isDay: Bool) -> String {
    switch self {
    case .clear: return isDay ? "sun.max.fill" : "moon.stars.fill"
    case .partlyCloudy: return isDay ? "cloud.sun.fill" : "cloud.moon.fill"
    ...
```

Ta preslikavanja imaju testove (`WeatherConditionTests`).

4. `ForecastEntry` sada nosi trenutni sat i listu sljedećih sati (`current` i `upcoming`).

5. Provider dohvaća prognozu i od nje slaže unose. Sustav poziva `getTimeline` s completion handlerom, a mi radimo `async`, pa ih spajamo kroz `Task`:

```swift
func getTimeline(in context: Context, completion: @escaping (Timeline<ForecastEntry>) -> Void) {
    Task {
        completion(await makeTimeline(for: store.selectedCity))
    }
}
```

Ako dohvat ne uspije, za sada samo tražimo novi pokušaj za pet minuta. Pravu obradu pogrešaka dodajemo u koraku 8.

6. `ForecastWidgetView` crta ime grada, trenutnu temperaturu s ikonom i red sati. Veličinu widgeta čitamo iz okoline (`widgetFamily`) i prema njoj biramo koliko sati prikazati:

```swift
@Environment(\.widgetFamily) private var family
```

## Provjera
Pokreni aplikaciju i na početnom zaslonu pogledaj widgete. Prikazuju stvarnu temperaturu odabranog grada, ikonu i prognozu po satima. Za provjeru preslikavanja kodova pokreni testove (⌘U): prolazi deset testova.

![Srednji widget](slike/06-widget-srednji.png)

![Mali widget](slike/06-widget-mali.png)

## Zašto ovako
- **Dohvat u provideru.** Provider je jedino mjesto koje sustav sigurno pokreće i kad aplikacija nije pokrenuta, pa podaci moraju dolaziti odatle. Prikaz (`View`) samo crta već pripremljene unose.
- **Jedan zahtjev, više unosa.** Iz jednog dohvata pripremamo dvanaest sati unaprijed (korak 5), pa ne trošimo ograničeni broj osvježavanja.
- **Ikone po dobu dana.** Isti vremenski kod izgleda drukčije po danu i po noći (sunce ili mjesec), pa `WeatherCondition` prima `isDay`.

## Izvori
- [Open-Meteo dokumentacija](https://open-meteo.com/en/docs)
- [URLSession](https://developer.apple.com/documentation/foundation/urlsession)
- [WidgetFamily](https://developer.apple.com/documentation/widgetkit/widgetfamily)
- [SF Symbols](https://developer.apple.com/sf-symbols/)
