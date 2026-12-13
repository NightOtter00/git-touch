# Aggiornamento a Flutter 3.50 (Dart 3) + rimozione localizzazione

> Questo snapshot non contiene un'installazione Flutter (non è
> stato installato nulla in questo ambiente): le modifiche sono
> state fatte per analisi statica del codice e verifica delle API
> sulla documentazione/pub.dev. Prima esecuzione reale con
> `flutter pub get` + `flutter analyze` resta necessaria (vedi
> "Rischi residui").

## Pubspec

- `environment: sdk ">=3.5.0 <4.0.0"`, `flutter ">=3.44.0"`
  (il vecchio `>=2.12.0 <3.0.0` non risolve su Dart 3)
- Versioni aggiornate all'ultima stabile su pub.dev compatibile
  con Dart 3: `provider ^6.1.6`, `http ^1.7.0`, `intl ^0.20.3`,
  `url_launcher ^6.3.3`, `webview_flutter ^4.14.1`,
  `flutter_markdown_plus >=1.0.0 <2.0.0` (flutter_markdown è
  discontinuato; API verificata compatibile: `MarkdownBody`/
  `MarkdownStyleSheet` con gli stessi parametri usati),
  `github ^9.26.0`, `sentry_flutter ^10.8.0`,
  `shared_preferences ^2.5.6`, `json_annotation ^4.12.0`,
  `cupertino_icons ^2.0.0`, `universal_io ^2.3.1`, `timeago ^3.7.1`,
  `fimber ^0.7.0`, `pub_semver ^2.2.1`
- Pacchetti sostituiti (discontinuati → successori, call site aggiornati):
  - `flutter_markdown` → `flutter_markdown_plus` (stessa API)
  - `package_info` → `package_info_plus ^10.2.2`
  - `share` → `share_plus ^13.3.1` (`SharePlus.instance.share(ShareParams(text: ...))`)
  - `uni_links` → `app_links ^7.2.2` (`AppLinks().uriLinkStream` +
    gestione `getInitialLink()` per i cold start, che prima erano persi)
  - `launch_review` → rimossa: `launchStoreReview()` in
    `lib/utils/utils.dart` apre la pagina store via `url_launcher`
- Pacchetti rimossi perché inutilizzati nel codice: `ferry_flutter`, `flutter_svg`
- `github_trending`: **vendor** in `third_party/github_trending/`
  (l'upstream 1.1.0 pinnava `http ^0.13.0`, incompatibile con http 1.x;
  la copia vendored aggiorna solo sdk + `http ^1.7.0`, logica invariata)
- Dev: `build_runner >=2.16.2 <2.17.0`, `analyzer ^14.7.0`,
  `gql_build >=0.13.3 <0.13.5`, `json_serializable >=6.8.0 <7.0.0`
  per rigenerare codice GraphQL/JSON (matrice versioni qui sotto)

## Localizzazione rimossa

- Tutte le 130 chiamate `AppLocalizations.of(context)!.x` sono state
  sostituite con le stringhe inglesi letterali dall'ARB inglese
  v1.13.0 (la cartella `lib/l10n` non era più presente nello
  snapshot: valori recuperati dall'upstream alla stessa versione;
  nessuna chiave usa placeholder, verificate una per una)
- Rimossi: delegati/locali da `MaterialApp` (`lib/app.dart` riscritta),
  stato locale da `ThemeModel`, riga "App Language" e relativi metodi
  da Settings/ViewModel, `lib/utils/locale.dart`, `l10n.yaml`,
  `flutter_localizations`, `generate: true`, sezione `flutter_intl`
  (file spostati in backup fuori dal progetto)
- L'app è ora solo-inglese con stringhe baked-in nel codice.

## Material 3 completo (niente compat, niente Palette custom)

L'app è ora **solo Material 3 nativo** (`material_ui`, il pacchetto
ufficiale Google successore di `flutter/material.dart` da
Flutter 3.47). Il compatibility layer ant-design
(`lib/widgets/material_compat.dart`, 17 file) è stato **rimosso**
(file spostato in backup fuori dal progetto) e la vecchia
`Palette` custom (`theme.dart` + pacchetto `primer`) è eliminata:

- **Tema** (`lib/app.dart`): `ThemeData(useMaterial3: true)` con
  `ColorScheme.fromSeed(seedColor: 0xFF0969da)` (il vecchio
  "primary" Primer blue500 come seed), tipografia
  `Typography.material2021` derivata dallo scheme, e
  `InputDecorationTheme` filled M3 (surface-container, radius 12)
  per tutti i `TextField`. Nessun `scaffoldBackgroundColor` custom:
  lo surface viene dallo scheme.
- **Colori**: ogni `theme.palette.*` è sostituito da
  `Theme.of(context).colorScheme.*` con la mappatura
  primary→primary, text→onSurface, secondary/tertiaryText→
  onSurfaceVariant, background→surface,
  grayBackground→surfaceContainerHighest, border→outlineVariant.
  Restano colori letterali solo i **dati** GitHub: colori label/
  linguaggi, heatmap contributi, stati issue
  (`GithubStateColors`: open/closed/merged) e sfondi diff
  (errorContainer/tertiaryContainer).
- **Tipografia**: ogni `TextStyle(fontSize: N, color: ...)` fisso è
  sostituito dal ruolo M3 più vicino
  (`bodySmall/Medium/Large`, `titleMedium/Large`, `headline*`)
  con `copyWith(color/fontWeight/...)`. Eccezioni deliberate:
  il codice sorgente (font scelto dall'utente in Code Theme) e i
  heading del markdown (`headlineLarge/Medium/Small`).
- **Componenti**: `MaterialPageScaffold/NavigationBar` →
  `Scaffold`+`AppBar`; `MaterialScrollbar` → `Scrollbar`;
  `MaterialActivityIndicator` → `CircularProgressIndicator`;
  `MaterialTextField` → `TextField` (filled da tema);
  `MaterialSlidingSegmentedControl` → `SegmentedButton`;
  `MaterialPicker` (wheel Cupertino) → bottom sheet M3 con
  `ListTile` selezionabili + check; `MaterialActionSheet` →
  bottom sheet con `ListTile` (destructive = `scheme.error`);
  dialoghi → `AlertDialog`/`TextButton`; `BottomNavigationBar`
  → `NavigationBar` con `NavigationDestination`;
  `TableView`/`ListGroup` → `Card` outlined `surfaceContainerLow`
  radius 12 con `Divider` outlineVariant e righe `ListTile`;
  `MutationButton` → `FilledButton`/`OutlinedButton`;
  `BorderView` → `Divider` M3; `LinkWidget` → `InkWell` ripple.
- `AppThemeType`/`setTheme` rimossi (M3 è l'unico tema):
  `CommonScaffold` è sempre `Scaffold`+`AppBar`.
- Dipendenze rimosse dal pubspec: `primer`, `cupertino_ui`
  (nessun import residuo).

Da Flutter 3.47 la libreria Material è un pacchetto pub.dev:
`package:flutter/material.dart` è deprecato a favore di
`package:material_ui/material_ui.dart`. Tutti gli import sono
stati migrati (`material_ui: >=1.11.0 <2.0.0` in pubspec; gli
intervalli lasciano al solver la versione compatibile col Dart
installato — la 1.13.0 richiede Dart ^3.13).
`MaterialSliverRefreshControl` (non esiste un equivalente sliver
in Flutter) — i suoi call site (scaffolds lista/lunghezza/
refresh-wrapper) avvolgono lo scroll view in `RefreshIndicator`
+ `AlwaysScrollableScrollPhysics`.

## Altre API aggiornate nel codice

- `ThemeData`: via `accentColor`/`primaryColor` (rimossi) →
  `colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0969da), ...)`
- `url_launcher`: `canLaunch/launch` → `canLaunchUrl/launchUrl`;
  `closeWebView()` → `closeInAppWebView()`
- `html_view.dart`: riscritta su `WebViewController`/`WebViewWidget`
  (l'API `WebView(initialUrl: ...)` è stata rimossa in webview_flutter 4),
  stesso comportamento (data-URI HTML, auto-height via JS, link esterni → browser)
- `github` 8→9: `Authentication.withToken` e `getJSON` verificati
  ancora presenti nella 9.26 (nessun cambio ai call site)

## GraphQL rimosso: tutto REST, niente più codegen

GitHub non usa più GraphQL/ferry: tutte le operazioni (liste,
dettaglio repo/issue, timeline, gists, search, notifiche) sono
state portate alla REST API v3 con DTO scritti a mano in
`lib/models/github_rest.dart` (nessuna generazione: `fromJson`
diretto sui payload REST, paginazione a pagina intera, conteggi
via header `Link` in `AuthModel.githubCount`). Di conseguenza:

- rimosse le dipendenze `ferry`, `gql_http_link` e, lato dev,
  `build_runner`, `gql_build`/`ferry_generator`,
  `json_serializable`, `analyzer` (i `.g.dart` dei modelli
  esistenti sono committati e non vanno rigenerati)
- cancellati `lib/graphql/`, `lib/utils/nil_store.dart`,
  `lib/utils/date_time_serializer.dart` e `build.yaml`
  (backup fuori progetto): niente più tempi di generazione
  né warning di language version dell'analyzer
- login GitHub via REST (`GET /user` col token in arrivo),
  reactions commenti via endpoint REST dedicati

Perdite dichiarate (limiti REST vs GraphQL): niente sezione
contributions e niente pinned-items (sostituiti dai repo
popolari), i commenti di review arrivano come commenti piatti
(niente badge review), le reactions mostrano solo conteggi
(niente "già reagito"), icona di stato nei commit rimossa,
picker branch limitato a 100.

## Per eseguire (sulla tua macchina, con Flutter 3.50)

```bash
flutter pub get
flutter analyze
flutter run -d linux
```
(Niente più `build_runner`: GraphQL e codegen sono stati rimossi,
tutti i DTO sono scritti a mano. Nota Linux desktop:
`sentry_flutter` compila il modulo nativo `sentry-native` via
CMake, che richiede le librerie di sviluppo CURL sul sistema
host — senza, il build si ferma con `Could NOT find CURL`.
Fix: `sudo apt install libcurl4-openssl-dev`, più i soliti
prerequisiti Flutter Linux: clang, cmake, ninja-build,
pkg-config, libgtk-3-dev.)

Note sulla rigenerazione (dal run reale su Linux):

- `--delete-conflicting-outputs` è stato **rimosso** dalle opzioni
  di build_runner recenti (warning "ignored"): non usarlo più.
- Tutti i builder GraphQL sono quelli di **gql_build**
  (`ast/data/var/schema/serializer/req_builder` in `build.yaml`,
  con `reuse_fragments: true` sul data_builder: senza, le classi
  generate per le operazioni duplicano i tipi dei fragment e gli
  `implements` non compilano). Le classi req generate sono
  `Built` nude (`G<Name>`, solo `vars`+`operation`): i ViewModel
  le eseguono tramite `AuthModel.executeOperation`, che le
  avvolge in un `OperationRequest` ferry minimale
  (`_SimpleOperationRequest` in `auth.dart`).
  `ferry_generator|graphql_builder` è stato provato e scartato:
  rigenera tutto lo schema con possibleTypesMap e risoluzione
  analyzer dei serializer a ogni build (minuti, percepito come
  bloccato) contro i secondi dei builder gql_build cachati.
- I file generati vanno in **`lib/graphql/__generated__/`** e gli
  import dell'app sono stati aggiornati di conseguenza; i vecchi
  generati 2021 in `lib/graphql/*.gql.dart` sono stati rimossi
  (backup fuori progetto), perché resterebbero analizzati con i
  loro errori anche dopo una rigenerazione riuscita.
- `environment.sdk` è `>=3.8.0`: json_serializable attuale emette
  sintassi *null-aware elements* (`'k': ?value`) che il formatter
  non sa parsare con language version < 3.8 (errore visto su
  `account.dart` al primo run). Per lo stesso motivo
  `json_annotation` è fissato a `^4.12.0`.

Attenzione: questo snapshot **non contiene** le cartelle
`android/ ios/ images/ fonts/` (erano fuori dallo snapshot).
Gli asset sono stati **rimossi intenzionalmente** dal pubspec
(niente sezioni `assets:`/`fonts:`): la build deve funzionare
come se la cartella asset non fosse mai esistita — il CSS del
markdown è caricato in modo opzionale (`ThemeModel.init` con
fallback), l’avatar di fallback è un’icona generica
(`widgets/avatar.dart`) e il font del codice di default è
`System` (monospace di piattaforma). Le cartelle piattaforma
(`linux/` presente; `android/ ios/` ecc.) vanno rigenerate con
`flutter create --platforms=android,ios,linux,macos,windows,web .`
solo se servono quei target.

## Risoluzione versioni codegen (dopo il primo `pub get` fallito)

Il solver ha rifiutato la prima combinazione perché:

- `gql_build >=0.14.0` → `gql_code_builder ^0.15.1`, ma
  `ferry_generator 0.12.x` → `gql_code_builder ^0.13.4`
- `build_runner 2.17.x` → `build 5.x`, ma `ferry_generator`
  richiede `build ^4.0.0` (o `>=4.0.0 <6.0.0` nella +6)

Combinazione coerente scelta (intersezione verificata sui
vincoli pub.dev di ogni versione):

| Pacchetto | Vincolo | Perché |
|---|---|---|
| `ferry_generator` | `>=0.12.0+5 <0.13.0` | 0.12.0+6: `graphql_builder`+`serializer_builder`, `gql_code_builder ^0.13.4`, `build >=4 <6`, analyzer `>=9 <15`. `gql_build` rimosso: il suo req_builder genera classi nude incompatibili con ferry e la 0.14/gql_code_builder 0.15 genera fragment interfaces non compilanti per questo schema |
| `gql_build` | `>=0.14.0 <0.15.0` | 0.14.0: tutti i builder (ast/data/var/schema/serializer/req), `gql_code_builder ^0.15.1`, `build >=4 <6`, analyzer `>=9 <15`. `ferry_generator` rimosso: il suo `graphql_builder` è troppo lento su questo schema |
| `build_runner` | `>=2.16.2 <2.17.0` | 2.16.2: `build ^4.0.9`, analyzer `>=14.3.0 <15.0.0`, e passa ad `AnalysisOptionsBuilder` (la 2.15.x usa `AnalysisOptionsImpl.contextFeatures`, rimosso in analyzer 14 → AOT non compila). La 2.17.x resta impossibile: `built_value_generator >=8.11.2` (richiesto da gql_build) pinna `build >=3.0.0 <5.0.0` in **ogni** versione 8.11.2–8.13.0, mentre build_runner 2.17.1 vuole build 5.x |

### Warning language version analyzer (NON vendorizzare!)

`W SDK language version 3.14.0 is newer than analyzer language
version 3.13.0` — analyzer 14.7.0 è l'ultima esistente (sdk
`^3.13.0`) e tutta la catena codegen cappata `<15.0.0` impedisce
il futuro analyzer 15. **Tentativo di vendor con sdk floor
^3.14.0 REVOCATO**: l'override forza analyzer 14.7 (nuove API
AST: `Argument`/`NamedArgument`) su pacchetti compilati contro
API vecchie (`dart_style` 3.1.8: `NamedExpression`,
`DefaultFormalParameter` inesistenti; build_runner 2.15.1:
`contextFeatures`) e la snapshot AOT dei builders non compila
più. Il warning resta: è lag upstream innocuo, sparirà con
analyzer 15. Non reintrodurre override su analyzer.

### I 18 pacchetti "tenuti indietro" (pub outdated) — perché

Dopo il primo `pub get` riuscito, `pub outdated` segnalava 18
pacchetti con versioni più recenti incompatibili. Non tutti sono
sbloccabili, e non con lo stesso trucco:

- **Analyzer pinnato a 14.7.0** (dev-dependency diretta) insieme
  a build_runner ≥2.16.2: la 2.16.2 è la prima a usare
  `AnalysisOptionsBuilder` (compatibile analyzer 14; la 2.15.x
  usa `AnalysisOptionsImpl.contextFeatures`, rimosso → AOT non
  compila). Con analyzer 14.7 il solver sceglie anche
  dart_style 3.1.14 e source_gen 4.3.1 (le release dell'era
  analyzer 14). Sbloccati rispetto al primo lockfile:
  `analyzer 14.7.0`, `_fe_analyzer_shared`,
  `built_value(_generator) 8.13.x`, `dart_style`, `source_gen 4.3.1`,
  `package_config 3.0.0`. Restano indietro `build 5.0.0` e
  `build_config 1.4.0`: `built_value_generator >=8.11.2` pinna
  `build <5.0.0` in tutte le versioni — venderlo allentando il
  vincolo rischierebbe la codegen su API build 5 non verificate.
- **`gql_build 0.14.0` / `gql_code_builder 0.15.3`**: sbloccati
  rimuovendo del tutto `ferry_generator` dal pubspec (i req li
  genera `gql_build|req_builder`). Il vendor di ferry_generator
  resta sconsigliato: importa API interne
  (`package:gql_code_builder/src/...`) della 0.13.
  Resta indietro solo `built_collection 6.0.0` (pinnato `^5.0.0`
  da gql_build stesso).
- **Sbloccato via `dependency_overrides`**: `cupertino_icons
  ^2.0.0`. L'override `cross_file ^0.4.0` è stato **revocato**:
  la 0.4 rende `XFile` astratto e rompe la compilazione kernel di
  `share_plus_platform_interface` (`path`/`mimeType` inesistenti)
  pur con analyze pulito — cross_file resta alla 0.3.5+5.
- **Pinnati dall'SDK Flutter**: `test_api`, `vector_math`,
  `material_color_utilities`: forzarli rischia di rompere il
  framework; restano come dice l'SDK.

(Nota storica: con la matrice codegen qui sopra il runtime era
ferry 0.16.x; ferry e l'intero stack GraphQL sono stati poi
rimossi del tutto con la migrazione a REST — vedi sezione
"GraphQL rimosso".)

## Esito primo `flutter analyze` (Linux, Flutter 3.50)

64.156 issue segnalate, ma per cause radice:

1. **`flutter pub get` non risolto** sulla macchina di test:
   `uri_does_not_exist` per quasi tutti i pacchetti
   (`provider`, `ferry`, `github`, `primer`, …) e migliaia di
   errori a cascata (`undefined_identifier`, `creation_with_non_type`).
   I vincoli nel pubspec sono stati allentati a range
   (`>=x <next-major`) per risolversi su più timeline SDK;
   **se `pub get` fallisce ancora, il suo output è il prossimo
   passo da condividere** — senza risoluzione non ha senso
   inseguire gli altri errori.
2. **Codice GraphQL generato (2021)**: ~39k errori in
   `lib/graphql/*.g.dart` / `*.ast.gql.dart` (classi AST `const`
   non più costanti con le nuove `gql`, tipi `OperationResponse`
   mancanti a cascata). Si risolve **rigenerando** con
   build_runner (comando sopra) **dopo** che pub get riesce —
   non editando i generati a mano.
3. **Errori reali corretti** dopo l'analisi:
   ambiguità `MaterialButton` (framework vs compat layer →
   `hide MaterialButton` sugli import material dei file che
   usano la nostra versione), default con `:` obsoleti in
   `gt_issue.dart`/`gt_issue_comment.dart` (`{this.isPr = false}`),
   `final` estraneo nei parametri di `_Repos` (`gh_user.dart`),
   `OverlayVisibilityMode` ora da importare da cupertino
   (`gh_search`/`gl_search`), `return` mancante a fine
   `_buildScreen` in `home.dart`.
4. Info ignorabili: in Flutter 3.50 `package:flutter/material.dart`
   stesso è deprecato a favore di `material_ui` (solo info,
   non blocca la compilazione; migrazione non fatta).

## Rischi residui (non verificabili senza SDK qui)

1. **Codice generato GraphQL/JSON**: i file in `lib/graphql/*.g.dart`
   e `lib/models/*.g.dart` sono stati generati con versioni 2021 di
   ferry_generator/json_serializable. Con ferry ^0.16.1 / gql_build
   ^0.14 vanno **rigenerati** con build_runner (comando sopra);
   finché non lo fai, i tipi potrebbero non combaciare con le nuove API.
2. **Pacchetti storici** (`primer`, `fluro`, `flutter_highlight`,
   `file_icon`, `tuple`, `nanoid`, `filesize`, `uri`): restano alle
   uniche versioni esistenti (sdk `<3.0.0`, che Dart 3 accetta per i
   pacchetti null-safe con la regola `<3.0 → <4.0`). Il loro sorgente
   non è stato compilato qui: eventuali API Flutter rimosse
   (es. in `primer`) emergerebbero al primo `flutter analyze`.
3. **API maggiori non provate a runtime**: `gql_http_link` 1.x
   (`HttpLink` in `AuthModel`), `sentry_flutter` 10
   (`SentryFlutter.init` in `main.dart`), `share_plus` 13
   (`SharePlus.instance.share`), `app_links` 7: firme verificate su
   documentazione/pub.dev, non eseguite.
4. Interpretazione versione: si assume **Flutter 3.50 corrente con
   Dart 3.12** (i pacchetti recenti richiedono `^3.9–^3.12`).
   Se per "3.50" intendevi Flutter **3.5.0 (2022, Dart 2.18)**,
   questo pubspec non è quello giusto: va rifatto sul ramo Dart 2.18.
