<div align="center">

# GAME HUB

### Catálogo de jogos gratuitos com Flutter, GetX e a API FreeToGame

[![Flutter](https://img.shields.io/badge/Flutter-Web-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![GetX](https://img.shields.io/badge/GetX-State%20%7C%20Rotas%20%7C%20GetConnect-8A2BE2?style=for-the-badge)](https://pub.dev/packages/get)
[![GitHub Pages](https://img.shields.io/badge/Deploy-GitHub%20Pages-222222?style=for-the-badge&logo=github&logoColor=white)](https://rwdettenborn.github.io/CatalogoGamesFree/)

**[Acessar a aplicação](https://rwdettenborn.github.io/CatalogoGamesFree/)** &nbsp;|&nbsp;
**[Documentação da API](https://www.freetogame.com/api-doc)**

</div>

---

## Sumário

1. [Sobre o projeto](#sobre-o-projeto)
2. [Identificação](#identificação)
3. [Funcionalidades](#funcionalidades)
4. [Telas](#telas)
5. [Tecnologias](#tecnologias)
6. [Arquitetura](#arquitetura)
7. [Estrutura de pastas](#estrutura-de-pastas)
8. [API FreeToGame](#api-freetogame)
9. [Requisitos atendidos](#requisitos-atendidos)
10. [Como executar](#como-executar)
11. [Publicação no GitHub Pages](#publicação-no-github-pages)
12. [Decisões técnicas](#decisões-técnicas)
13. [Créditos](#créditos)

---

## Sobre o projeto

O **Game Hub** é um catálogo de jogos gratuitos (free-to-play) desenvolvido em Flutter. Ele consome dados reais da API pública **FreeToGame** e permite explorar, pesquisar, filtrar, paginar e favoritar jogos.

A interface foi inspirada em lojas digitais como **Steam** e **Epic Games Store**: tema escuro, carrossel de destaques, cards com efeito de foco e uma página de detalhes com galeria de imagens e painel lateral de informações.

O layout é **responsivo**. A mesma aplicação se adapta ao celular (uma coluna, controles compactos) e ao computador (grade com várias colunas e detalhes em duas colunas).

---

## Identificação

| Campo | Informação |
|---|---|
| **Aluno** | Robert William Dettenborn |
| **Curso** | Análise e Desenvolvimento de Sistemas |
| **Instituição / Turma** | UniSENAI - turma 2025 |
| **Disciplina** | Desenvolvimento Mobile - Flutter |
| **Atividade** | Atividade Avaliativa - Projeto Game Hub |
| **Aplicação publicada** | https://rwdettenborn.github.io/CatalogoGamesFree/ |
| **Repositório** | https://github.com/RWDettenborn/CatalogoGamesFree |

---

## Funcionalidades

### Obrigatórias

- **Listagem de jogos** com imagem, nome, gênero e plataforma
- **Tela de detalhes** com nova requisição à API a cada jogo aberto
- **Filtro por plataforma**: Todas, Windows e Navegador
- **Filtro por categoria**: Shooter, MMORPG, Strategy e Racing
- **Ordenação**: popularidade, ordem alfabética e data de lançamento
- **Limpar filtros** com um clique
- **Busca local por nome**, sem diferenciar maiúsculas de minúsculas
- **Favoritos** com `RxList` e `Obx`, sem duplicados, com opção de remover
- **Tratamento de estados**: carregamento, erro com "Tentar novamente", lista vazia e imagem indisponível
- **Link ativo para FreeToGame.com** em todas as telas

### Extras

- **Paginação** com 24 jogos por página, números de página, anterior/próxima e primeira/última
- **Favoritos persistentes** com GetStorage (continuam salvos ao recarregar a página)
- **Carrossel de destaques** com troca automática
- **Galeria de screenshots** na tela de detalhes
- **Combinação de filtros** (plataforma + categoria + ordenação na mesma requisição)
- **Pull-to-refresh** e botão de atualizar
- **Tema escuro personalizado** e layout responsivo

---

## Telas

### Loja (tela inicial)
Barra superior com logo, campo de busca e acesso aos favoritos com contador. Abaixo ficam o carrossel com os jogos em destaque, o painel de filtros e ordenação e a grade de jogos paginada. No rodapé aparece a fonte dos dados com link para FreeToGame.com.

### Detalhes do jogo
Título, desenvolvedora e etiquetas de gênero, plataforma e status. Galeria com imagem principal e miniaturas das screenshots, descrição completa e requisitos mínimos do sistema (quando a API informa). Painel lateral com capa, desenvolvedora, publicadora, data de lançamento e os botões **Jogar grátis** (abre o `game_url`), **Adicionar aos favoritos** e **Ver no FreeToGame.com**.

### Favoritos
Grade com os jogos salvos, botão para remover cada um e mensagem orientando o usuário quando a lista está vazia.

---

## Tecnologias

| Tecnologia | Uso no projeto |
|---|---|
| **Flutter** | Interface e build para Web |
| **Dart** | Linguagem |
| **GetX** (`get`) | Gerência de estado (`GetxController`, `.obs`, `Obx`), injeção (`Get.put` / `Get.find`) e navegação (`Get.to` / `Get.back`) |
| **GetConnect** | Requisições HTTP à API |
| **GetStorage** (`get_storage`) | Persistência local dos favoritos |
| **url_launcher** | Abertura dos links externos |
| **GitHub Actions** | Build automático e publicação |
| **GitHub Pages** | Hospedagem da versão Web |

---

## Arquitetura

O projeto segue a organização em camadas utilizada nas aulas: **Model, Service, Controller, Screen e Component**.

```mermaid
flowchart LR
    A[Screens<br/>home / game_details / favorites] -->|Obx observa| B[GameController<br/>GetxController]
    A -->|usa| E[Components<br/>GameCard, GameGrid, FilterBar...]
    B -->|chama| C[GameService<br/>GetConnect]
    C -->|GET| D[(API FreeToGame)]
    C -->|converte JSON em| F[Models<br/>GameModel, ListGames, GameDetailModel]
    B -->|salva favoritos| G[(GetStorage)]
```

| Camada | Responsabilidade |
|---|---|
| **Models** | Representam os dados da API e fazem a conversão do JSON (`fromJson`) |
| **Services** | Concentram as requisições à API e o tratamento de falhas HTTP |
| **Controllers** | Guardam o estado da aplicação: lista, carregamento, erros, busca, filtros, paginação, detalhes e favoritos |
| **Screens** | Telas da aplicação, que reagem às mudanças do controller com `Obx` |
| **Components** | Widgets reutilizáveis usados pelas telas |
| **Utils** | Tema visual e funções auxiliares (formatação de data, links e mensagens) |

---

## Estrutura de pastas

```
lib/
├── main.dart                        Inicialização, tema e rota inicial
├── controller_binding.dart          Registro do GameController (Get.put)
├── models/
│   ├── game_model.dart              Jogo da listagem
│   ├── list_games_model.dart        Conversão da lista retornada pela API
│   └── game_detail_model.dart       Jogo completo e requisitos do sistema
├── services/
│   └── game_service.dart            GetConnect: /games e /game?id=
├── controllers/
│   └── game_controller.dart         Estado, filtros, busca, paginação e favoritos
├── screens/
│   ├── home.dart                    Loja: destaques, filtros, grade e paginação
│   ├── game_details.dart            Detalhes do jogo
│   └── favorites.dart               Lista de favoritos
├── components/
│   ├── game_card.dart               Card reutilizável do jogo
│   ├── game_grid.dart               Grade responsiva (GridView.builder)
│   ├── game_image.dart              Imagem com placeholder e tratamento de erro
│   ├── filter_bar.dart              Filtros e ordenação
│   ├── pagination_bar.dart          Navegação entre páginas
│   ├── featured_carousel.dart       Carrossel de destaques
│   ├── state_views.dart             Telas de carregamento, erro e lista vazia
│   ├── tag_chip.dart                Etiquetas de gênero e plataforma
│   └── source_footer.dart           Rodapé com link para FreeToGame.com
└── utils/
    ├── app_theme.dart               Cores e tema escuro
    └── app_utils.dart               Datas, ícones, links e mensagens
```

---

## API FreeToGame

- **Site:** https://www.freetogame.com
- **Documentação:** https://www.freetogame.com/api-doc
- **URL base:** `https://www.freetogame.com/api`
- Somente leitura (GET), sem cadastro e sem chave de acesso.

| Endpoint | Uso no aplicativo |
|---|---|
| `GET /games` | Listagem inicial |
| `GET /game?id={id}` | Tela de detalhes |
| `GET /games?platform={windows\|browser}` | Filtro por plataforma |
| `GET /games?category={shooter\|mmorpg\|strategy\|racing}` | Filtro por categoria |
| `GET /games?sort-by={popularity\|alphabetical\|release-date}` | Ordenação |

Os parâmetros podem ser combinados, por exemplo:
`GET /games?platform=browser&category=mmorpg&sort-by=popularity`

---

## Requisitos atendidos

| Requisito | Onde está implementado |
|---|---|
| Listagem com `Image.network`, nome, gênero e plataforma | `screens/home.dart`, `components/game_card.dart` |
| `ListView.builder` ou `GridView.builder` | `components/game_grid.dart` |
| Detalhes com nova requisição `GET /game?id=` | `screens/game_details.dart`, `GameService.fetchGameDetails` |
| Filtros por plataforma e categoria | `components/filter_bar.dart`, `GameController.setPlatform / setCategory` |
| Ordenação | `GameController.setSortBy` |
| Limpar filtros | `GameController.clearFilters` |
| Busca local sem diferenciar maiúsculas | `GameController.filteredGames` |
| Favoritos com `RxList` + `Obx`, sem duplicados | `GameController.favorites`, `screens/favorites.dart` |
| Componente reutilizável `GameCard` | `components/game_card.dart` |
| Loading, erro, lista vazia e imagem quebrada | `components/state_views.dart`, `components/game_image.dart` |
| `GetConnect` para as requisições | `services/game_service.dart` |
| Navegação com GetX | `Get.to` / `Get.back` nas telas |
| Link ativo para FreeToGame.com | `components/source_footer.dart` |
| Versão Web publicada no GitHub Pages | `.github/workflows/deploy.yml` |

---

## Como executar

### Pré-requisitos
- [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado
- Google Chrome

### Passo a passo

```bash
git clone https://github.com/RWDettenborn/CatalogoGamesFree.git
cd CatalogoGamesFree
flutter pub get
flutter run -d chrome
```

### Testes

```bash
flutter test
```

---

## Publicação no GitHub Pages

O GitHub Pages hospeda apenas arquivos estáticos. Por isso o código Flutter precisa ser compilado para Web, informando o nome do repositório no `--base-href`:

```bash
flutter build web --release --base-href "/CatalogoGamesFree/"
```

Neste repositório esse processo é **automático**. O workflow `.github/workflows/deploy.yml` roda a cada `push` na branch `main` e executa estes passos:

1. Instala o Flutter
2. Executa `flutter pub get`
3. Gera o build Web com o `--base-href` correto
4. Publica a pasta `build/web` no GitHub Pages

Configuração necessária (uma única vez): **Settings > Pages > Build and deployment > Source: GitHub Actions**.

---

## Decisões técnicas

**CORS na versão Web.** A API FreeToGame não responde à verificação prévia (*preflight*) que o navegador faz em algumas requisições. Por isso:
- o `GameService` envia o GET com `contentType: 'text/plain'`, o que o torna uma requisição "simples", sem preflight;
- as imagens usam `WebHtmlElementStrategy.prefer`, que exibe a capa com a tag `<img>` do navegador.

Nenhuma configuração de segurança do navegador foi desativada e não há chaves ou senhas no código.

**Paginação no aplicativo.** A API retorna todos os jogos em uma única resposta e não oferece parâmetros de página. A divisão em páginas de 24 itens é feita no `GameController` (`pagedGames`, `totalPages`, `goToPage`) e funciona junto com a busca e os filtros.

**Respostas antigas ignoradas.** Se o usuário troca de filtro rapidamente, o controller descarta as respostas de requisições anteriores, evitando que a lista mostre dados de um filtro que já não está selecionado.

---

## Créditos

- Dados e imagens dos jogos: **[FreeToGame.com](https://www.freetogame.com)**
- Projeto desenvolvido por **Robert William Dettenborn** para fins acadêmicos.
