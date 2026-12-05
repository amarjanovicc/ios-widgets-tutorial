# Korak 9: pozadinsko preuzimanje tjedne prognoze

## Cilj
Aplikacija preuzima tjednu prognozu (najniža i najviša temperatura za 7 dana) tako da preuzimanje završi i kad korisnik zatvori aplikaciju. Rezultat se sprema u zajedničku pohranu, a widget se osvježi. Prikaz na widgetu dolazi u koraku 10, a ovdje se vidi samo u aplikaciji.

## Što radimo
1. **Modeli.** `WeeklySummary` (u mapi `Shared`, jer ga čitaju aplikacija i widget) sadrži grad, najnižu i najvišu temperaturu te vrijeme preuzimanja. `WeeklyForecastResponse` opisuje JSON koji vraća Open-Meteo, a `WeeklySummary.init(json:cityID:downloadedAt:)` iz njega računa najnižu i najvišu vrijednost tjedna. Imena `temperature_2m_max` i `temperature_2m_min` ne odgovaraju Swift imenima, pa ih navodimo izravno u `CodingKeys`:

```swift
enum CodingKeys: String, CodingKey {
    case maximums = "temperature_2m_max"
    case minimums = "temperature_2m_min"
}
```

2. **Pohrana.** `SharedStore` dobiva `weeklySummary`. `UserDefaults` ne zna spremiti vlastiti tip, pa ga kodiramo u `Data` (JSON). Druga metoda vraća sažetak samo ako vrijedi za traženi grad, jer sažetak za Split ne smije završiti na widgetu za Rijeku:

```swift
func weeklySummary(for city: City) -> WeeklySummary? {
    weeklySummary.flatMap { $0.cityID == city.id ? $0 : nil }
}
```

3. **Preuzimanje.** `WeeklyDownloader` koristi `URLSession` s pozadinskom konfiguracijom. Takvu sesiju vodi sustav, a ne aplikacija, pa preuzimanje traje i kad aplikacije nema u memoriji:

```swift
URLSession(
    configuration: .background(withIdentifier: "hr.foi.rampu.widgetdemo.weekly"),
    delegate: self,
    delegateQueue: .main
)
```

Tri stvari su važne i lako ih je pogriješiti:
- Sesija se stvara pri pokretanju aplikacije (`init`), a ne tek pri pritisku gumba. Kad sustav ponovno pokrene aplikaciju zbog završenog preuzimanja, ista sesija s istim identifikatorom mora postojati da joj isporuči rezultat.
- Grad zapisujemo u `task.taskDescription`, jer se aplikacija mogla ponovno pokrenuti i izgubiti `@State`.
- U `didFinishDownloadingTo` datoteku čitamo odmah. Sustav je briše čim se metoda vrati.

Kad je sažetak spremljen, zovemo `WidgetCenter.shared.reloadAllTimelines()` da widget pokupi nove podatke.

4. **`AppDelegate`.** SwiftUI aplikacija nema svoj `AppDelegate`, pa ga dodajemo adaptorom u `WidgetDemoApp`. Sustav zove `handleEventsForBackgroundURLSession` kad pokrene aplikaciju zbog pozadinskog preuzimanja, a mi spremamo `completionHandler` i pozovemo ga kad sesija javi da je završila (`urlSessionDidFinishEvents`). Time sustavu kažemo da smije ponovno uspavati aplikaciju:

```swift
@UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
```

`WeeklyDownloader` stvara `AppDelegate`, a `ContentView` ga dobiva kao parametar, pa i delegat i sučelje koriste isti objekt.

5. **Sučelje.** U `ContentView` dodajemo odjeljak "Tjedna prognoza" s gumbom i retkom stanja ("Još nije preuzeto", "Preuzimanje u tijeku", "Preuzeto u 22:11" ili "Preuzimanje nije uspjelo"). Stanje dolazi iz `downloader.state`, a `WeeklyDownloader` je `@Observable`, pa se prikaz sam osvježava.

6. **Testovi.** `WeeklySummaryTests` provjerava da se iz JSON-a uzme najniža najniža i najviša najviša vrijednost te da prazan ili neispravan JSON baca grešku. `SharedStoreTests` dobiva dva testa: spremanje sažetka i vraćanje samo za pravi grad.

## Provjera
Pokreni aplikaciju i pritisni "Preuzmi tjednu prognozu". Redak ispod gumba kratko pokaže "Preuzimanje u tijeku", a zatim "Preuzeto u" i trenutno vrijeme. Svih 15 testova prolazi.

![Aplikacija nakon preuzimanja](slike/09-aplikacija.png)

Dokaz da se widget osvježava dok je aplikacija zatvorena obrađujemo u koraku 10.

## Zašto ovako
- **Pozadinska sesija umjesto obične.** Obična `URLSession` prestaje kad sustav ugasi aplikaciju. Pozadinsku vodi sustav, pa je to jedini način da preuzimanje završi kad aplikacija nije otvorena.
- **Preuzimanje u aplikaciji, ne u widgetu.** Widget je kratkotrajan proces koji sustav pokreće samo da izgradi timeline i ne smije čekati dugo. Aplikacija preuzima, sprema u zajedničku pohranu i traži osvježavanje widgeta.
- **Jedna klasa, bez protokola.** `WeeklyDownloader` je jedna mala klasa s delegatom. Za ovako malu aplikaciju dodatni slojevi samo bi otežali čitanje.
- **Spremamo sažetak, ne cijeli odgovor.** Widgetu trebaju samo najniža i najviša temperatura, pa je pohrana mala i čitanje jednostavno.

## Izvori
- [Downloading files in the background](https://developer.apple.com/documentation/foundation/downloading-files-in-the-background)
- [URLSessionConfiguration.background(withIdentifier:)](https://developer.apple.com/documentation/foundation/urlsessionconfiguration/1407496-background)
- [application(_:handleEventsForBackgroundURLSession:completionHandler:)](https://developer.apple.com/documentation/uikit/uiapplicationdelegate/1622941-application)
- [UIApplicationDelegateAdaptor](https://developer.apple.com/documentation/swiftui/uiapplicationdelegateadaptor)
- [Open-Meteo API](https://open-meteo.com/en/docs)
