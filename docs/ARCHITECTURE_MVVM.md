# Architettura MVVM (stile .NET MAUI) — mappa di migrazione

Questa app (Flutter) è stata portata a **MVVM** seguendo il modello
di **.NET MAUI + CommunityToolkit.Mvvm**: ogni schermata è una View
legata a un ViewModel, che chiama servizi/repository iniettati.
Nessuna dipendenza nuova: si riusa `provider` (già nel `pubspec`)
come contenitore di dependency injection.

> Nota: le parti Gitee, Gogs, Bitbucket, Gitea e il tema Cupertino
> erano state cancellate intenzionalmente da questo snapshot
> (Bitbucket e Gitea rimossi su richiesta esplicita perché sfuggiti
> alla cancellazione originaria; i loro file sono in backup fuori
> dal progetto).
> **Non sono state reinserite**: i loro riferimenti residui
> (router, branch in `home.dart`/`login.dart`, metodi API in
> `AuthModel`, costruttori nei widget) sono stati rimossi. Le
> piattaforme rimaste sono GitHub e GitLab.

## Corrispondenza concettuale MAUI → Flutter

| .NET MAUI / CommunityToolkit.Mvvm | Qui (Flutter) |
|---|---|
| `Page` (XAML + code-behind) | `lib/screens/*.dart` — "View" (il nome cartella storico `screens/` è rimasto per non rompere gli import del router) |
| `BindingContext = viewModel` nel costruttore della Page | il View crea il proprio ViewModel una sola volta in `initState` e lo passa allo scaffold |
| `partial class XViewModel : ObservableObject` | `class XViewModel extends BaseViewModel` (`lib/core/mvvm/view_model.dart`) |
| `[ObservableProperty] bool _isBusy` (setter generato) | getter/setter con `setProperty(...)` (`lib/core/mvvm/observable_object.dart`) — in Dart niente code-gen, quindi il setter è esplicito |
| `[RelayCommand] void Save()` / `async Task Load()` | `RelayCommand` / `AsyncRelayCommand` (`lib/core/mvvm/relay_command.dart`), esposti come campi `xCommand` |
| `AsyncRelayCommand` con `IsRunning`/`CanExecute` | `AsyncRelayCommand.isRunning/canExecute`, errori instradati a `onError` → `errorMessage` del VM |
| `{Binding IsBusy}`, `{Binding Items}` | `AnimatedBuilder(animation: viewModel, ...)` oppure `Consumer` — il binding si rilegge a ogni `notifyListeners()` |
| `builder.Services.AddSingleton<IService>()` | `AppServices.createAsync()` + `services.providers` in `MultiProvider` (`lib/core/di/service_collection.dart`) |
| `builder.Services.AddTransient<Page>()` / `AddTransient<ViewModel>()` | ogni View crea il suo ViewModel (transient) in `initState` dai servizi singleton via `context.read<...>()` |
| Costruttore del VM con servizi iniettati | costruttore Dart: `GhIssuesViewModel(this.auth, this.owner, this.name)` |
| Il comando di caricamento eseguito all'`OnAppearing` | `viewModel.initialize()` chiamato dallo scaffold nel suo `initState` |
| Repository/servizi HTTP | `AuthModel` (singleton): `ghClient` (GitHub REST), `fetchGitlab*` (GitLab REST). È il gateway API esistente dell'app: i VM lo ricevono iniettato e lo usano; estrarre repository per-piattaforma è un passo successivo possibile senza cambiare i VM. (GraphQL/ferry sono stati rimossi: tutto GitHub è REST, DTO in `lib/models/github_rest.dart`.) |

## Struttura cartelle

```
lib/
  core/
    mvvm/
      observable_object.dart   # ObservableObject (ChangeNotifier + SetProperty)
      relay_command.dart       # RelayCommand / AsyncRelayCommand (+ WithParam<T>)
      view_model.dart          # BaseViewModel: IsBusy, ErrorMessage, executeBusy()
      mvvm.dart                # barrel
    di/
      service_collection.dart  # AppServices: il "MauiProgram" (singleton + registerRoutes)
  viewmodels/
    paged_list_view_model.dart # base liste infinite (items/cursor/hasMore/refresh/loadMore)
    refresh_view_model.dart    # base dettaglio pull-to-refresh (data/setData/refresh)
    tab_view_model.dart        # base tab a caricamento lazy con cache per-tab
    long_list_view_model.dart  # base long-list issue/PR (+ LongListPayload)
    <schermata>_view_model.dart# un ViewModel per schermata (transient)
  scaffolds/                   # le "View" riutilizzabili che si legano a un VM
    list_stateful.dart         # ListScaffold        (ex ListStatefulScaffold)
    refresh_stateful.dart      # RefreshScaffold     (ex RefreshStatefulScaffold)
    tab_stateful.dart          # TabViewScaffold     (ex TabStatefulScaffold)
    long_list.dart             # LongListScaffold    (ex LongListStatefulScaffold)
    common.dart / single.dart / tab.dart / utils.dart  # controlli presentazionali invariati
  screens/                     # le View: solo binding, dialoghi, controller UI
  models/                      # entità + servizi singleton (ora ObservableObject)
  widgets/                     # controlli (equivalenti dei Control MAUI)
```

I servizi singleton delle app (`AuthModel`, `ThemeModel`,
`CodeModel`, `NotificationModel`) sono `ObservableObject`: sono i
servizi registrati come `AddSingleton`, iniettati nei VM. I nomi
storici sono stati mantenuti per non rompere i molti
`Provider.of<AuthModel>(context)` nei widget/controlli.

## I quattro pattern di ViewModel (ereditati dagli scaffold originali)

1. **Lista infinita** — `PagedListViewModel<T, K>`:
   il VM implementa `fetchPage(cursor)`; lo scaffold `ListScaffold`
   mostra `items`, gestisce pull-to-refresh e scroll-infinito tramite
   `refreshCommand`/`loadMoreCommand`. Esempio: `GhIssuesViewModel`.
2. **Dettaglio** — `RefreshViewModel<T>`: il VM implementa
   `fetchData()`; lo scaffold `RefreshScaffold` mostra `data`,
   spinner se `data == null`, errore da `errorMessage`.
   Le mutazioni (star, watch, ...) sono metodi VM che dopo la
   chiamata API aggiornano il payload con `setData(...)`.
   Esempio: `GtStatusViewModel`.
3. **Tab** — `TabViewModel<T>`: `fetchTab(activeTab)`, payload
   cachati per tab, `selectTabCommand`.
4. **Long list** (issue/PR) — `LongListViewModel<T, K>`:
   `fetchRefresh()`/`fetchLoadMore(cursor)`, payload con
   leading/trailing items.

Form e ricerca usano `BaseViewModel` direttamente: campi osservabili
e `submitCommand`/`searchCommand` (`AsyncRelayCommand`), errori in
`errorMessage` (via `executeBusy`), risultato in un campo osservabile.
La navigazione dopo il submit resta nella View perché richiede il
`BuildContext` (come i dialoghi: in MAUI corrispondono a chiamate
`Shell.Current.GoToAsync` dal code-behind o a un servizio di
navigazione — qui `ThemeModel.push`).

## Come aggiungere una schermata

1. Crea `lib/viewmodels/nuova_view_model.dart` estendendo la base
   adatta; nel costruttore ricevi `AuthModel` (+altri servizi) e i
   parametri di navigazione; implementa la fetch.
2. Crea/riscrivi la View in `lib/screens/`: `StatefulWidget` che in
   `initState` fa `_vm = NuovaViewModel(context.read<AuthModel>(), ...params)`,
   `dispose()` chiama `_vm.dispose()`, `build` restituisce lo
   scaffold con `viewModel: _vm` e i builder di presentazione.
3. Registra la route in `lib/router.dart` (la registrazione nel
   router avviene già in `AppServices.registerRoutes()`).

## Verifiche / limiti noti

- Flutter/Dart **non** erano installati in questo ambiente (su
  richiesta esplicita non sono stati installati): la migrazione è
  stata fatta per lettura/trasformazione del codice sorgente e
  **non** è stata compilata con `flutter analyze`. Alla prima
  occasione con un SDK Flutter compatibile con il `pubspec`
  originale (Dart `>=2.12 <3.0`, dipendenze 2021) va eseguita una
  verifica completa.
- Nello snapshot di partenza restavano riferimenti "troncati" alle
  parti cancellate (ternario Cupertino in `app.dart`,
  `transition:` in `ThemeModel.push`): sono stati ricondotti al
  solo tema Material; `AppThemeType.Material` è ora un alias
  documentato di `AppThemeType.material`.
