# Frota App (Flutter)

Front-end da **Frota API** (Spring Boot) que roda no **Windows** e no **celular (Android/iOS)** com o mesmo código.
Segue os padrões das aulas: **MVVM + Provider**, rotas nomeadas, abas (TabBar), Drawer, ListView dinâmica,
formulários com validação e persistência local com `shared_preferences`.

## O que o app faz

| Tela | Recursos da API usados |
|---|---|
| **Painel** (abas Resumo / Custos) | `GET /dashboard/resumo`, `GET /manutencoes/alertas`, `GET /documentos/vencimentos`, `GET /dashboard/custos?inicio=&fim=` (mês, ano, 12 meses ou período escolhido) |
| **Veículos** | lista paginada com filtro de status, cadastro/edição, mudar status (`PATCH /{id}/status`), inativar. Ao tocar abre o **detalhe** com abas de Viagens, Abastecimentos, Manutenções e Documentos daquele veículo |
| **Motoristas** | lista com filtro ativo/inativo, cadastro/edição (valida CPF e CNH), inativar. No cadastro já pede emissão e validade da CNH e cria o documento CNH junto (`POST /documentos`); na edição mostra a CNH atual e permite renovar |
| **Viagens** | `GET /viagens` com filtro Em andamento / Finalizadas / Todas (tabela no Windows, cards no celular), retirada (`POST /viagens`, data/hora e km opcionais), devolução (`PATCH /{id}/devolucao`) com km final, cancelar retirada aberta (`DELETE /{id}`). Também aparece como aba no detalhe do veículo e como card "Em uso agora" no painel |
| **Abastecimentos** | lista com consumo (km/l) e preço por litro, registrar (mostra o km atual do veículo), excluir o último |
| **Manutenções** (abas Histórico / Alertas) | registrar/editar com intervalo em km e/ou meses, excluir, alertas com antecedência configurável |
| **Documentos** (abas Todos / Vencimentos) | CNH (do motorista) ou Licenciamento/Seguro/IPVA/Outro (do veículo), filtro por tipo, vencimentos em X dias |
| **Configurações** | URL da API (com botão "Testar conexão") e tema escuro, salvos no aparelho |

Layout responsivo: com a janela larga (Windows, tablet) o menu fica fixo à esquerda (`NavigationRail`);
no celular o menu vira um `Drawer` (ícone ☰). Erros da API (400 com campos, 404, 409, 422) aparecem com a
mensagem que a API devolveu.

## Como rodar

Pré-requisitos: Flutter instalado (`flutter doctor` sem erros para a plataforma que vai usar) e a API rodando.

```bash
# 1. Suba a API (na pasta frota-api)
./mvnw spring-boot:run          # Windows: mvnw.cmd spring-boot:run

# 2. Na pasta deste projeto
flutter pub get
flutter run -d windows          # app de Windows
flutter run -d android          # emulador ou celular Android conectado
```

Para gerar o executável: `flutter build windows` (fica em `build/windows/x64/runner/Release/`) ou
`flutter build apk` (fica em `build/app/outputs/flutter-apk/app-release.apk`).

> Para compilar para Windows é preciso o **Visual Studio** (não o VS Code) com a carga de trabalho
> "Desenvolvimento para desktop com C++". O `flutter doctor` avisa se faltar.

### URL da API em cada aparelho

A URL fica em **Configurações** (menu ☰ → Configurações, ou a engrenagem no Windows) e é salva no aparelho.

| Onde o app roda | URL |
|---|---|
| Windows, com a API no mesmo PC | `http://localhost:8080/api/v1` (padrão) |
| Emulador Android | `http://10.0.2.2:8080/api/v1` (padrão no Android) |
| Celular de verdade na mesma rede Wi-Fi | `http://IP-DO-PC:8080/api/v1`, ex. `http://192.168.0.10:8080/api/v1` |

Para o celular de verdade: descubra o IP do PC com `ipconfig` e permita a porta 8080 no Firewall do Windows.
O Android já está configurado para aceitar HTTP sem TLS (`usesCleartextTraffic`) e com a permissão de Internet;
o iOS tem `NSAllowsArbitraryLoads` no `Info.plist` (só para desenvolvimento).

> CORS só vale para navegador: apps de Windows e celular não são afetados. Para rodar no Chrome
> (`flutter run -d chrome`), a API precisa liberar `http://localhost:*` no `WebConfig.java` (a versão
> corrigida está na pasta `frota-api-cors` do projeto).

### Se der erro nas pastas android/ ou windows/

As pastas de plataforma foram geradas com o Flutter 3.50. Se a sua versão for bem mais antiga e o build reclamar
de Gradle/CMake, recrie só as pastas de plataforma (o código em `lib/` não é alterado):

```bash
flutter create --platforms=windows,android,ios .
```

Depois confira se o `android/app/src/main/AndroidManifest.xml` ainda tem
`<uses-permission android:name="android.permission.INTERNET" />` e `android:usesCleartextTraffic="true"`.

## Arquitetura (MVVM + Provider)

```
lib/
├── main.dart                 carrega as preferências e registra os Providers (MultiProvider)
├── app.dart                  MaterialApp, temas claro/escuro, rotas
├── core/                     formatação (R$, km, datas) e validadores (placa, CPF, CNH...)
├── models/                   classes de dados + enums iguais aos da API (fromJson / toJson)
├── data/
│   ├── services/api_client.dart     HTTP (pacote http), timeout e erros ProblemDetail -> ApiException
│   └── repositories/                um por recurso: fonte única da verdade, JSON -> modelo
│                                    settings_repository.dart = shared_preferences
├── viewmodels/               ChangeNotifier com o estado das telas (carregando, erro, itens, paginação)
└── views/
    ├── app_routes.dart       rotas nomeadas + argumentos (pushNamed)
    ├── screens/              telas por recurso (lista, formulário, detalhe)
    └── widgets/              componentes reutilizáveis (lista paginada, campos, chips, diálogos)
```

Fluxo: **View** → chama o **ViewModel** (`context.read`) → que chama o **Repository** → que usa o **ApiClient**.
O ViewModel chama `notifyListeners()` e a View se reconstrói (`context.watch`, `Consumer` ou `ListenableBuilder`).
Os ViewModels de lista são criados por tela com `ChangeNotifierProvider`, então cada tela busca dados novos ao abrir
(e a tela de detalhe do veículo cria os seus já filtrados por `veiculoId`).

## Testes

```bash
flutter test
```

Testa os validadores/formatadores e abre o app com uma API falsa em tamanho de Windows e de celular.
