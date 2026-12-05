# Korak 8: pogreške i stanje bez mreže

## Cilj
Kad mreža ne radi, widget ne smije ostati prazan. Prikazuje poruku "Prognoza nije dostupna" i sustavu kaže da pokuša ponovno za 5 minuta.

## Što radimo
1. Unos dobiva stanje. Prognoza je ili učitana ili nedostupna, pa to opisujemo s `enum` u `ForecastEntry.swift`. Podaci o temperaturi postoje samo u stanju `loaded`:

```swift
enum ForecastState {
    case loaded(current: HourlyForecast, upcoming: [HourlyForecast])
    case unavailable
}

struct ForecastEntry: TimelineEntry {
    let date: Date
    let cityName: String
    let state: ForecastState
}
```

Ime grada ostaje u unosu izvan stanja jer ga prikazujemo uvijek, i kad prognoze nema.

2. Kad dohvat ne uspije, provider vraća jedan unos sa stanjem `unavailable` i politiku `.after` s kraćim razmakom nego inače. U koraku 6 je ovdje bio prazan popis unosa, a widget bez unosa nema što prikazati:

```swift
} catch {
    return makeUnavailableTimeline(for: city)
}

private func makeUnavailableTimeline(for city: City) -> Timeline<ForecastEntry> {
    let entry = ForecastEntry(date: .now, cityName: city.name, state: .unavailable)
    let nextRefresh = Date.now.addingTimeInterval(Schedule.retryInterval)
    return Timeline(entries: [entry], policy: .after(nextRefresh))
}
```

`Schedule.retryInterval` je 5 minuta, a redovno osvježavanje je 6 sati. Pogreška je obično privremena, pa ne čekamo dugo.

3. Prikaz u `ForecastWidgetView` ovisi o stanju. `switch` je iscrpan, pa kompajler javi ako dodamo novo stanje, a ne obradimo ga:

```swift
switch entry.state {
case .loaded(let current, let upcoming):
    // temperatura i sati kao i prije
case .unavailable:
    Label("Prognoza nije dostupna", systemImage: "wifi.slash")
        .font(.subheadline.weight(.medium))
}
```

`Label` spaja ikonu i tekst, a zaglavlje s imenom grada i gumbom ostaje, pa se grad i dalje može promijeniti.

4. U pregled (`#Preview`) dodajemo unos sa stanjem `unavailable`, da se poruka može vidjeti u Xcodeu bez gašenja mreže.

## Provjera
Za probu bez mreže privremeno promijeni adresu u `WeatherService` u nepostojeću domenu (npr. `api.open-meteo.invalid`), pokreni aplikaciju i pogledaj početni zaslon. Na kraju vrati pravu adresu.

Widget prikazuje ime grada, gumb i poruku:

![Mali widget bez mreže](slike/08-widget-mali-bez-mreze.png)

![Srednji widget bez mreže](slike/08-widget-srednji-bez-mreze.png)

Kad se mreža vrati, sljedeći pokušaj (najkasnije za 5 minuta) dohvaća prognozu i widget se sam vraća na normalan prikaz.

## Zašto ovako
- **Stanje kao `enum`.** Nemoguće je napraviti unos s temperaturom koja ne postoji ili poruku o pogrešci uz podatke. Zamjena za to bila bi nekoliko opcionalnih polja, a prikaz bi morao pogađati što je od njih popunjeno.
- **Kratak ponovni pokušaj.** Sustav ograničava koliko često se widget smije osvježavati, ali `.after` je samo želja, ne obveza. Kratak razmak ne troši proračun ako sustav ionako odluči kasnije, a bez njega bi widget pokazivao pogrešku 6 sati zbog sekunde bez mreže.
- **Poruka umjesto starih podataka.** Prikaz stare temperature bez oznake bio bi netočan. Radije kažemo da prognoze nema.

## Izvori
- [Keeping a widget up to date](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date)
- [TimelineReloadPolicy](https://developer.apple.com/documentation/widgetkit/timelinereloadpolicy)
- [Label](https://developer.apple.com/documentation/swiftui/label)
