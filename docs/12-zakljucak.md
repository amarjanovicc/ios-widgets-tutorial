# Korak 12: zaključak i literatura

## Što smo napravili
Napravili smo aplikaciju s widgetom i korak po korak dodavali ono što widget čini živim. Najvažnije pitanje bilo je kako se widget osvježava kad aplikacija nije otvorena. Widget sam ne radi ništa: sustav ga povremeno pokreće da izgradi timeline. Sadržaj možemo osvježiti na tri načina, a u tutorialu smo prošli sva tri:

| Način | Tko pokreće | Gdje u tutorialu |
| --- | --- | --- |
| Timeline s više unosa i politikom `.after` | sustav, prema vremenu koje provider zatraži | korak 5 |
| `WidgetCenter.reloadAllTimelines()` | aplikacija ili `AppIntent`, kad se nešto promijeni | koraci 4, 7 |
| Pozadinska `URLSession` | sustav, kad preuzimanje završi, čak i ako aplikacija nije pokrenuta | koraci 9, 10 |

## Što treba zapamtiti
- **Widget je zaseban proces.** Ne dijeli memoriju s aplikacijom, pa se podaci dijele preko App Groupa (`SharedStore`).
- **Sustav odlučuje kad.** `.after` je želja, a ne obveza. Sustav ograničava broj osvježavanja widgeta, pa iz jednog dohvata pripremamo više unosa unaprijed i ne tražimo osvježavanje češće nego što je potrebno.
- **Pogreška je normalno stanje.** Bez mreže widget treba prikazati poruku i kratko pričekati, a ne ostati prazan (korak 8).
- **Dugi poslovi idu u aplikaciju.** Widget ne smije dugo čekati. Preuzimanje vodi pozadinska sesija u aplikaciji, a rezultat se sprema u zajedničku pohranu i traži se osvježavanje widgeta.
- **Ograničenje.** Ako korisnik sam ugasi aplikaciju (povuče je iz prikaza otvorenih aplikacija), iOS neće pokrenuti aplikaciju u pozadini dok je korisnik ponovno ne otvori (vidi korak 10).

## Što nismo obradili
Ostalo u teoriji (seminar): konfigurabilni widget, veliki widget, widget na zaključanom zaslonu, kontrole, otvaranje dijela aplikacije iz widgeta (poveznice) i osvježavanje pomoću push obavijesti.

## Literatura
- [WidgetKit](https://developer.apple.com/documentation/widgetkit)
- [Keeping a widget up to date](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date)
- [TimelineProvider](https://developer.apple.com/documentation/widgetkit/timelineprovider)
- [TimelineReloadPolicy](https://developer.apple.com/documentation/widgetkit/timelinereloadpolicy)
- [WidgetCenter](https://developer.apple.com/documentation/widgetkit/widgetcenter)
- [Adding interactivity to widgets and Live Activities](https://developer.apple.com/documentation/widgetkit/adding-interactivity-to-widgets-and-live-activities)
- [App Intents](https://developer.apple.com/documentation/appintents)
- [Downloading files in the background](https://developer.apple.com/documentation/foundation/downloading-files-in-the-background)
- [UIApplicationDelegateAdaptor](https://developer.apple.com/documentation/swiftui/uiapplicationdelegateadaptor)
- [Configuring App Groups](https://developer.apple.com/documentation/xcode/configuring-app-groups)
- [UserDefaults](https://developer.apple.com/documentation/foundation/userdefaults)
- [Open-Meteo API](https://open-meteo.com/en/docs)
- [XcodeGen](https://github.com/yonaskolb/XcodeGen)
