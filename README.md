# 🎮 Game Hub — Catálogo de Jogos Gratuitos

Aplicativo Flutter + GetX que consome a API REST **[FreeToGame](https://www.freetogame.com)** para listar, filtrar, buscar e favoritar jogos gratuitos. Visual inspirado em lojas como Steam e Epic Games.

## 👤 Identificação

| | |
|---|---|
| **Aluno** | Robert William Dettenborn |
| **Curso / Turma** | Análise e Desenvolvimento de Sistemas — UniSENAI, turma 2025 |
| **Disciplina** | Desenvolvimento Mobile — Flutter |
| **Atividade** | Atividade Avaliativa — Projeto Game Hub |

- **Aplicação publicada (GitHub Pages):** https://rwdettenborn.github.io/CatalogoGamesFree/
- **Repositório:** https://github.com/RWDettenborn/CatalogoGamesFree

## 🌐 API utilizada

- Fonte dos dados: **FreeToGame.com** — https://www.freetogame.com
- Documentação: https://www.freetogame.com/api-doc
- URL base: `https://www.freetogame.com/api` (somente GET, sem chave de API)

| Endpoint | Uso no app |
|---|---|
| `GET /games` | Listagem inicial |
| `GET /game?id=ID` | Tela de detalhes (nova requisição a cada jogo aberto) |
| `GET /games?category=shooter` | Filtro por categoria |
| `GET /games?platform=windows` | Filtro por plataforma |
| `GET /games?sort-by=alphabetical` | Ordenação |

Os filtros podem ser combinados (ex.: `GET /games?platform=browser&category=mmorpg&sort-by=popularity`).

## ✅ Funcionalidades

- Listagem com imagem (`Image.network`), nome, gênero e plataforma em grade responsiva (`GridView.builder`)
- Carrossel de destaques no topo
- Busca local pelo nome (sem diferenciar maiúsculas/minúsculas)
- Filtros por plataforma e categoria + ordenação (cada um gera nova requisição) e ação "Limpar filtros"
- Tela de detalhes: descrição, gênero, plataforma, desenvolvedora, publicadora, lançamento, requisitos mínimos, screenshots, link para jogar (`game_url`) e botão de favoritos
- Favoritos com `RxList` + `Obx`, sem duplicados (comparação por ID)
- Tratamento de carregamento, erros (com "Tentar novamente"), listas vazias e imagens indisponíveis
- Link ativo para FreeToGame.com em todas as telas
- **Extras:** favoritos salvos com GetStorage, tema escuro personalizado, pull-to-refresh, layout responsivo, carrossel de destaques e de screenshots, combinação de filtros

## 🧱 Estrutura

```
lib/
  core/          app_theme.dart, utils.dart
  models/        game_model.dart, game_detail_model.dart
  services/      game_service.dart        (GetConnect – requisições)
  controllers/   game_controller.dart     (GetxController – estado)
  screens/       game_list_page.dart, game_detail_page.dart, favorite_page.dart
  components/    game_card.dart, game_grid.dart, game_image.dart, filter_bar.dart,
                 featured_carousel.dart, state_views.dart, tag_chip.dart, source_footer.dart
  controller_binding.dart
  main.dart
```

**Pacotes:** `get` (estado, navegação, GetConnect), `get_storage` (favoritos), `url_launcher` (links externos).

## ▶️ Como executar

Pré-requisitos: Flutter SDK instalado e Google Chrome.

```bash
git clone https://github.com/RWDettenborn/CatalogoGamesFree.git
cd CatalogoGamesFree
flutter pub get
flutter run -d chrome
```

## 🚀 Publicação no GitHub Pages

O GitHub Pages só hospeda arquivos estáticos, então o projeto precisa ser compilado com `flutter build web` e o `--base-href` com o nome do repositório:

```bash
flutter build web --release --base-href "/CatalogoGamesFree/"
```

Neste repositório isso é feito **automaticamente** pelo GitHub Actions (`.github/workflows/deploy.yml`) a cada push na branch `main`.
Configuração única: **Settings → Pages → Source: GitHub Actions**.

### Observação sobre CORS
A API não responde ao *preflight* de CORS. Por isso o `GameService` envia o GET com `contentType: 'text/plain'` (requisição "simples"), e as imagens usam `WebHtmlElementStrategy.prefer` (tag `<img>` do navegador). Nenhuma segurança do navegador é desativada e não há chaves no código.
