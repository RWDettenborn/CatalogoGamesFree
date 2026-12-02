import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'package:catalogo_games_free/core/utils.dart';
import 'package:catalogo_games_free/models/game_detail_model.dart';
import 'package:catalogo_games_free/models/game_model.dart';
import 'package:catalogo_games_free/services/game_service.dart';

/// Opções de filtro (valor enviado à API -> rótulo exibido).
const Map<String, String> kPlataformas = {
  'all': 'Todas',
  'windows': 'Windows',
  'browser': 'Navegador',
};

const Map<String?, String> kCategorias = {
  null: 'Todas',
  'shooter': 'Shooter',
  'mmorpg': 'MMORPG',
  'strategy': 'Strategy',
  'racing': 'Racing',
};

const Map<String?, String> kOrdenacoes = {
  null: 'Padrão',
  'popularity': 'Popularidade',
  'alphabetical': 'Alfabética',
  'release-date': 'Lançamento',
};

/// Coordena requisições, carregamento, erros, lista, busca, filtros e favoritos.
class GameController extends GetxController {
  final GameService _service = GameService();
  final GetStorage _storage = GetStorage();
  static const String _chaveFavoritos = 'favoritos';

  static GameController get to => Get.find<GameController>();

  // ---------- Listagem ----------
  final RxList<GameModel> jogos = <GameModel>[].obs;
  final RxBool carregando = false.obs;
  final RxnString erro = RxnString();
  int _requisicaoAtual = 0;

  // ---------- Busca (local) ----------
  final TextEditingController buscaController = TextEditingController();
  final RxString busca = ''.obs;

  // ---------- Filtros / ordenação (cada um gera nova requisição) ----------
  final RxString plataforma = 'all'.obs;
  final RxnString categoria = RxnString();
  final RxnString ordenacao = RxnString();

  // ---------- Detalhes ----------
  final Rxn<GameDetailModel> detalhe = Rxn<GameDetailModel>();
  final RxBool carregandoDetalhe = false.obs;
  final RxnString erroDetalhe = RxnString();
  int? _idDetalhe;
  int? get idDetalhe => _idDetalhe;

  // ---------- Favoritos ----------
  final RxList<GameModel> favoritos = <GameModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _lerFavoritosSalvos();
    carregarJogos();
  }

  @override
  void onClose() {
    buscaController.dispose();
    super.onClose();
  }

  String _msg(Object e) => e.toString().replaceFirst('Exception: ', '');

  // =================== LISTAGEM ===================

  Future<void> carregarJogos() async {
    final req = ++_requisicaoAtual;
    carregando.value = true;
    erro.value = null;
    try {
      final lista = await _service.fetchGames(
        platform: plataforma.value,
        category: categoria.value,
        sortBy: ordenacao.value,
      );
      if (req != _requisicaoAtual) return; // resposta antiga, ignora
      jogos.assignAll(lista);
    } catch (e) {
      if (req != _requisicaoAtual) return;
      erro.value = _msg(e);
      jogos.clear();
    } finally {
      if (req == _requisicaoAtual) carregando.value = false;
    }
  }

  // =================== BUSCA ===================

  void atualizarBusca(String texto) => busca.value = texto;

  void limparBusca() {
    buscaController.clear();
    busca.value = '';
  }

  /// Busca local, sem diferenciar maiúsculas/minúsculas.
  List<GameModel> get jogosVisiveis {
    final termo = busca.value.trim().toLowerCase();
    if (termo.isEmpty) return jogos.toList();
    return jogos.where((j) => j.title.toLowerCase().contains(termo)).toList();
  }

  // =================== FILTROS ===================

  bool get temFiltros =>
      plataforma.value != 'all' ||
      categoria.value != null ||
      ordenacao.value != null;

  void definirPlataforma(String valor) {
    if (plataforma.value == valor) return;
    plataforma.value = valor;
    carregarJogos();
  }

  void definirCategoria(String? valor) {
    if (categoria.value == valor) return;
    categoria.value = valor;
    carregarJogos();
  }

  void definirOrdenacao(String? valor) {
    if (ordenacao.value == valor) return;
    ordenacao.value = valor;
    carregarJogos();
  }

  void limparFiltros() {
    if (!temFiltros) return;
    plataforma.value = 'all';
    categoria.value = null;
    ordenacao.value = null;
    carregarJogos();
  }

  // =================== DETALHES ===================

  /// Sempre faz uma nova requisição GET /game?id=ID.
  Future<void> carregarDetalhe(int id) async {
    _idDetalhe = id;
    detalhe.value = null;
    erroDetalhe.value = null;
    carregandoDetalhe.value = true;
    try {
      final d = await _service.fetchGameById(id);
      if (_idDetalhe != id) return;
      detalhe.value = d;
    } catch (e) {
      if (_idDetalhe != id) return;
      erroDetalhe.value = _msg(e);
    } finally {
      if (_idDetalhe == id) carregandoDetalhe.value = false;
    }
  }

  // =================== FAVORITOS ===================

  bool isFavorito(int id) => favoritos.any((f) => f.id == id);

  void alternarFavorito(GameModel jogo) {
    if (isFavorito(jogo.id)) {
      removerFavorito(jogo.id);
    } else {
      adicionarFavorito(jogo);
    }
  }

  void adicionarFavorito(GameModel jogo) {
    if (isFavorito(jogo.id)) {
      mostrarAviso('Já está nos favoritos', jogo.title, icone: Icons.info);
      return;
    }
    favoritos.add(jogo);
    _salvarFavoritos();
    mostrarAviso('Adicionado aos favoritos', jogo.title, icone: Icons.favorite);
  }

  void removerFavorito(int id) {
    GameModel? removido;
    for (final f in favoritos) {
      if (f.id == id) {
        removido = f;
        break;
      }
    }
    if (removido == null) return;
    favoritos.removeWhere((f) => f.id == id);
    _salvarFavoritos();
    mostrarAviso('Removido dos favoritos', removido.title,
        icone: Icons.heart_broken);
  }

  // Extra: persistência com GetStorage (opcional no enunciado)
  void _salvarFavoritos() {
    try {
      _storage.write(
          _chaveFavoritos, favoritos.map((f) => f.toJson()).toList());
    } catch (_) {}
  }

  void _lerFavoritosSalvos() {
    try {
      final dados = _storage.read(_chaveFavoritos);
      if (dados is List) {
        favoritos.assignAll(dados
            .whereType<Map>()
            .map((m) => GameModel.fromJson(Map<String, dynamic>.from(m))));
      }
    } catch (_) {}
  }
}
