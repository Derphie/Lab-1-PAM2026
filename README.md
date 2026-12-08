# Learnspace — laborator Flutter, varianta 4

Aplicație Android realizată cu **Flutter**, **Cubit (`flutter_bloc`)** și programare asincronă. Datele sunt citite din fișierul original **`assets/data/lab_v4.json`**, descărcat din folderul furnizat pentru laborator. Interfața este în română; titlurile și valorile din JSON sunt păstrate.

## Deschidere în Android Studio

1. **File → Open** și selectează `/home/derphie/Work/flutter_state_lab` (rădăcina cu `pubspec.yaml`, nu subfolderul `android`).
2. Dacă IDE-ul cere Flutter SDK: `/home/derphie/development/flutter`.
3. Rulează `flutter pub get` în terminalul proiectului.
4. Conectează telefonul Android prin USB, activează **Developer options → USB debugging** și acceptă autorizarea pe telefon. Selectează telefonul în lista de dispozitive și rulează `lib/main.dart` cu ▶.

Din terminal:

```bash
flutter pub get
flutter devices
flutter run -d <id-telefon>
```

## Funcționalități

- Dashboard cu progresul zilnic, cursul și planurile de învățare din JSON.
- Listă de lecții cu navigare către pagina de detalii.
- Căutare după titlu, fără diferențiere între majuscule și minuscule.
- Filtre: toate, disponibile, blocate, finalizate; filtru suplimentar pentru favorite.
- Sortare: ordine originală, titlu A–Z, durată crescătoare sau descrescătoare.
- Adăugare/eliminare favorite din listă și detalii, cu actualizare comună prin Cubit.
- Favorite salvate asincron cu `SharedPreferencesAsync`, păstrate la repornire.
- Stări Loading, Success, Empty și Error; reîncărcare și retry.
- Fallback pentru imaginea de copertă dacă nu există conexiune. Datele și lecțiile funcționează offline; numai coperta folosește URL-ul din JSON.

## Arhitectură

```text
lib/
  main.dart                             # Theme, MaterialApp, BlocProvider
  core/widgets/feedback_panel.dart      # Empty/Error reutilizabil
  features/learning/
    models/learning_data.dart           # LearningData, Lesson, LearningPlan
    data/learning_repository.dart       # Asset JSON + persistența favoritelor
    cubit/learning_state.dart           # Stare imutabilă, filtre, sortare
    cubit/learning_cubit.dart            # Operații și tranziții de stare
    screens/                            # Home, Course, LessonDetail
    widgets/                            # LessonCard, LessonControls, ProgressCard
assets/data/lab_v4.json                  # Datele originale
```

`BlocProvider` este deasupra `MaterialApp`, deci toate rutele folosesc aceeași instanță de Cubit. Widgeturile folosesc `BlocBuilder` pentru reconstruire și `BlocListener` pentru notificarea erorilor de salvare. `TextEditingController` gestionează doar câmpul de text; datele și filtrele sunt în Cubit.

Flux: **UI → Cubit → Repository → asset / preferences → stare nouă → UI**.

`load()` folosește `async/await` pentru citirea fișierului și a favoritelor. `rootBundle.loadString` permite și decodarea UTF-8 în afara firului principal pentru asset-uri mari. Un număr de versiune previne suprascrierea rezultatului unei încărcări noi de către o cerere veche. Favoritul este actualizat după confirmarea salvării; în caz de eroare, selecția anterioară este păstrată și utilizatorul poate reîncerca.

## Corespondența cu cerințele

| Cerință | Implementare |
| --- | --- |
| Package de state management | `flutter_bloc`, `LearningCubit` |
| JSON inclus, încărcat asincron | `AssetLearningRepository.load()` |
| Modelare de date | Modele tipizate cu `fromJson` |
| Loading | Indicator de progres în timpul încărcării |
| Success | Dashboard și lista de lecții |
| Empty | Căutare fără rezultate, filtre fără potriviri, favorite goale |
| Error | Mesaj + buton de reîncercare la eroare de citire/parsare |
| Căutare, filtrare, sortare | Metode Cubit și `visibleLessons` |
| Favorite | Listă + detalii, persistente local |
| Navigare | `Navigator` și `MaterialPageRoute` |
| Componente reutilizabile | `LessonCard`, `ProgressCard`, `FeedbackPanel`, `LessonControls` |

## Particularitățile fișierului furnizat

- Sumarul declară **7 lecții** și **6h 30min**, dar fișierul include efectiv **4 lecții**. Aplicația explică diferența și afișează numai cele patru înregistrări existente.
- Descrierea este goală. Pagina de detalii afișează un mesaj explicit.
- Lecția „Build React” este blocată. Detaliile pot fi consultate, dar aplicația nu pretinde că poate reda sau debloca lecția.
- Nu există URL-uri video, iar eticheta imaginii „SPOKEN ENGLISH” nu corespunde titlului React. Coperta este folosită ca imagine decorativă, fără a inventa funcționalitate video.
- Nicio lecție nu este inițial finalizată; filtrul „Finalizate” demonstrează starea Empty.
- Această lucrare implementează cerințele de gestiune a datelor; nu simulează înscriere, plăți sau redare video.

## Demonstrarea la laborator

1. Pornește aplicația: încărcarea asincronă conduce la dashboard.
2. Apasă **Explorează cursul** și caută `React` sau `Build`.
3. Aplică filtrul **Blocate**, apoi **Finalizate** pentru starea Empty.
4. Resetează filtrele și compară sortarea după durată.
5. Adaugă o lecție la favorite, deschide detaliile și elimin-o de acolo.
6. Adaug-o din nou, repornește aplicația și verifică persistența.
7. Testele automate demonstrează și Loading/Error/retry. Pentru a vedea Error în aplicație, fă o copie a JSON-ului, introdu temporar o eroare de sintaxă, repornește aplicația, apoi restaurează fișierul și repornește. Nu preda JSON-ul modificat.

## Verificare

```bash
flutter analyze
flutter test
flutter build apk --debug
```

Testele verifică parsarea JSON, erorile de parsare, Loading/Success/Error și retry, combinarea căutării cu filtrele și sortarea, Empty, persistența favoritelor prin repository, erorile de salvare, cereri asincrone suprapuse și navigarea UI până la detalii.

Sursa datelor: https://drive.google.com/drive/folders/1Y7wpHAzF-j8c1gNUKcqV1iCDH6QkEAoC

## Resurse limitate

Se recomandă depanare pe telefonul fizic. Gradle este limitat la heap de 2 GB și 2 workeri, iar daemonul Kotlin la 768 MB. Emulatorul nu este necesar.

## Depanare pe telefon

Telefonul detectat pe acest calculator: **Pixel 4, Android 13**.

În Android Studio, deschide proiectul Flutter, selectează **Pixel 4** în lista de dispozitive, apoi **Run → Debug 'main.dart'**. Poți pune un breakpoint în `LearningCubit.toggleFavorite`, apăsa inima unei lecții pe telefon și urmări variabilele `state` și `updated`. Hot Reload aplică modificările UI fără reinstalarea întregului APK.

Din terminal, cu telefonul conectat și USB debugging autorizat:

```bash
flutter devices
flutter run -d 99011FFAZ000W6
```

În sesiunea `flutter run`, `r` face Hot Reload, `R` face Hot Restart și `d` detașează depanatorul lăsând aplicația pornită. Nu este necesar să pornești emulatorul.
