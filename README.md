# PiramidGame IFPR-Pgua

App Flutter (IFPR – Campus Paranaguá) com Firebase Authentication + Firestore.

## Arquitetura (seção 4 da especificação)

```
services → repositories → use cases → facades → viewmodels → UI
```

| Camada | Pasta | Observação |
|---|---|---|
| Services | `lib/data/services` | `FirestoreService`, `FirebaseAuthService`, `FirebaseGoogleAuthService`, `FirebasePessoaPhotoStorageService`, `SharedPreferencesService` |
| Repositories | `lib/data/repositories` (impl) e `lib/domain/repositories` (contratos) | Auth, Pessoa, Avaliacao, Ranking, Preference |
| Use cases | `lib/domain/usecases` | Regras de negócio (autoavaliação, 1 avaliação por usuário+pessoa, rankings) |
| Facades | `lib/domain/facade` | `AuthFacade`, `PessoaFacade`, `AvaliacaoFacade`, `RankingFacade`, `TemaFacade` |
| ViewModels | `lib/presentation/viewmodels` | Flutter Signals + `Command` |
| UI | `lib/presentation/views` | Só conhece ViewModels (via `ViewModelFactory`) |

`Result` e `Command` estão em `lib/core`.

## Banco de dados desacoplado

Nada acima dos services conhece Firebase:

- `DocumentDatabaseService` (`lib/data/services/document_database_service.dart`) é o contrato do banco.
- `FirestoreService` é a implementação de produção; `InMemoryDatabaseService` é usada nos testes.
- `AuthService`, `GoogleAuthService` e `LocalStorageService` seguem o mesmo padrão.
- `lib/app/app_container.dart` é o único ponto que escolhe as implementações.
  Para trocar de banco: crie uma classe que implemente `DocumentDatabaseService` e passe-a ao `AppContainer`.

## Configuração do Firebase

1. Crie um projeto no [Firebase Console](https://console.firebase.google.com).
2. Ative **Authentication → Sign-in method**: *E-mail/senha* e *Google*.
3. Crie o banco **Cloud Firestore** e publique as regras de `firestore.rules`.
4. Ative **Storage** no Firebase Console e publique as regras de `storage.rules`
   (o `firebase.json` já aponta para esse arquivo).
5. Este zip não traz as pastas de plataforma. Na raiz do projeto:
   ```bash
   flutter create . --platforms=android,ios,web
   dart pub global activate flutterfire_cli
   flutterfire configure      # sobrescreve lib/firebase_options.dart
   flutter pub get
   flutter run
   ```
6. Android: cadastre o **SHA-1** do seu keystore no Firebase (necessário para o login Google).
7. Web: adicione o domínio em *Authentication → Settings → Authorized domains*.

## Estrutura do Firestore

```
usuarios/{uid}              nome, email, foto, provider
pessoas/{id}                nome, apelido, curso, turma, dataNascimento, criadoPor, usuarioUid?, fotoUrl?
avaliacoes/{uid}_{pessoaId} avaliadorUid, pessoaId, <15 critérios 1..5>, pontuacaoTotal, dataAvaliacao
```

O id determinístico da avaliação garante **uma avaliação ativa por usuário e pessoa**.
Fotos dos perfis são armazenadas no Firebase Storage; somente quem cadastrou a pessoa
pode enviar ou substituir sua foto.

## Testes

```bash
flutter test
```
