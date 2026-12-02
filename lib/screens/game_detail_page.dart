import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:catalogo_games_free/components/game_image.dart';
import 'package:catalogo_games_free/components/source_footer.dart';
import 'package:catalogo_games_free/components/state_views.dart';
import 'package:catalogo_games_free/components/tag_chip.dart';
import 'package:catalogo_games_free/controllers/game_controller.dart';
import 'package:catalogo_games_free/core/app_theme.dart';
import 'package:catalogo_games_free/core/utils.dart';
import 'package:catalogo_games_free/models/game_detail_model.dart';
import 'package:catalogo_games_free/models/game_model.dart';

/// Tela de detalhes: faz uma NOVA requisição GET /game?id=ID.
class GameDetailPage extends StatefulWidget {
  final GameModel jogo;

  const GameDetailPage({super.key, required this.jogo});

  @override
  State<GameDetailPage> createState() => _GameDetailPageState();
}

class _GameDetailPageState extends State<GameDetailPage> {
  final GameController c = GameController.to;

  @override
  void initState() {
    super.initState();
    // Executa após o primeiro frame para não alterar estado durante o build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) c.carregarDetalhe(widget.jogo.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Voltar',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
        title: Text(
          widget.jogo.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Obx(() {
            final fav = c.isFavorito(widget.jogo.id);
            return IconButton(
              tooltip: fav ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
              icon: Icon(
                fav ? Icons.favorite : Icons.favorite_border,
                color: fav ? AppColors.danger : null,
              ),
              onPressed: () => c.alternarFavorito(
                  c.detalhe.value?.toGameModel() ?? widget.jogo),
            );
          }),
          const SizedBox(width: 8),
        ],
      ),
      bottomNavigationBar: const SourceFooter(),
      body: Obx(() {
        final carregando = c.carregandoDetalhe.value;
        final erro = c.erroDetalhe.value;
        final d = c.detalhe.value;
        const carregandoView =
            LoadingView(mensagem: 'Carregando detalhes do jogo...');

        // Estado ainda é de outro jogo (antes da requisição começar)
        if (carregando || c.idDetalhe != widget.jogo.id) {
          return carregandoView;
        }
        if (erro != null) {
          return MessageView.erro(
            erro,
            () => c.carregarDetalhe(widget.jogo.id),
          );
        }
        if (d == null) return carregandoView;
        return _Conteudo(d: d);
      }),
    );
  }
}

class _Conteudo extends StatelessWidget {
  final GameDetailModel d;
  const _Conteudo({required this.d});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final largo = constraints.maxWidth >= 920;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Cabecalho(d: d),
                  const SizedBox(height: 20),
                  if (largo)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _ColunaPrincipal(d: d)),
                        const SizedBox(width: 24),
                        SizedBox(width: 360, child: _PainelInfo(d: d)),
                      ],
                    )
                  else ...[
                    _Galeria(d: d),
                    const SizedBox(height: 20),
                    _PainelInfo(d: d),
                    const SizedBox(height: 24),
                    _Sobre(d: d),
                    const SizedBox(height: 24),
                    _Requisitos(d: d),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Cabecalho extends StatelessWidget {
  final GameDetailModel d;
  const _Cabecalho({required this.d});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          d.title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 32,
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
        ),
        if (d.developer.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            d.developer,
            style: const TextStyle(color: AppColors.accent, fontSize: 15),
          ),
        ],
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            TagChip(texto: d.genre, icone: Icons.category),
            TagChip(
              texto: d.platform,
              icone: iconePlataforma(d.platform),
              cor: AppColors.textSecondary,
            ),
            if (d.status.isNotEmpty)
              TagChip(
                texto: d.status,
                icone: Icons.circle,
                cor: AppColors.play,
              ),
          ],
        ),
      ],
    );
  }
}

class _ColunaPrincipal extends StatelessWidget {
  final GameDetailModel d;
  const _ColunaPrincipal({required this.d});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Galeria(d: d),
        const SizedBox(height: 28),
        _Sobre(d: d),
        const SizedBox(height: 28),
        _Requisitos(d: d),
      ],
    );
  }
}

/// Imagem principal + miniaturas das screenshots (estilo Steam).
class _Galeria extends StatefulWidget {
  final GameDetailModel d;
  const _Galeria({required this.d});

  @override
  State<_Galeria> createState() => _GaleriaState();
}

class _GaleriaState extends State<_Galeria> {
  int _selecionada = 0;

  List<String> get _imagens => widget.d.screenshots.isNotEmpty
      ? widget.d.screenshots
      : [widget.d.thumbnail];

  @override
  Widget build(BuildContext context) {
    final imagens = _imagens;
    final atual = imagens[_selecionada.clamp(0, imagens.length - 1).toInt()];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: GameImage(url: atual, iconSize: 64),
          ),
        ),
        if (imagens.length > 1) ...[
          const SizedBox(height: 10),
          SizedBox(
            height: 70,
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(
                dragDevices: {
                  PointerDeviceKind.touch,
                  PointerDeviceKind.mouse,
                  PointerDeviceKind.trackpad,
                },
              ),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: imagens.length,
                itemBuilder: (context, i) {
                  final ativo = i == _selecionada;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () => setState(() => _selecionada = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 124,
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: ativo
                                  ? AppColors.accent
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Opacity(
                            opacity: ativo ? 1 : 0.6,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(5),
                              child: GameImage(url: imagens[i], iconSize: 20),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Secao extends StatelessWidget {
  final String titulo;
  final Widget child;
  const _Secao({required this.titulo, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo.toUpperCase(),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        Container(height: 2, width: 40, color: AppColors.accent),
        const SizedBox(height: 14),
        child,
      ],
    );
  }
}

class _Sobre extends StatelessWidget {
  final GameDetailModel d;
  const _Sobre({required this.d});

  @override
  Widget build(BuildContext context) {
    final texto = d.description.isNotEmpty
        ? d.description
        : (d.shortDescription.isNotEmpty
            ? d.shortDescription
            : 'Descrição não informada pela API.');
    return _Secao(
      titulo: 'Sobre o jogo',
      child: SelectableText(
        texto,
        style: const TextStyle(
          color: Color(0xFFC6D0DC),
          fontSize: 15,
          height: 1.6,
        ),
      ),
    );
  }
}

class _Requisitos extends StatelessWidget {
  final GameDetailModel d;
  const _Requisitos({required this.d});

  @override
  Widget build(BuildContext context) {
    final req = d.requirements;
    return _Secao(
      titulo: 'Requisitos mínimos do sistema',
      child: (req == null || req.isEmpty)
          ? Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: const Row(
                children: [
                  Icon(Icons.public, color: AppColors.textSecondary),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Requisitos não informados. Jogos de navegador '
                      'normalmente não exigem instalação.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            )
          : Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < req.itens.length; i++)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        border: i == 0
                            ? null
                            : const Border(
                                top: BorderSide(color: AppColors.border)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 150,
                            child: Text(
                              req.itens[i].key,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              req.itens[i].value,
                              style: const TextStyle(
                                  color: AppColors.textPrimary),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

/// Painel lateral: capa, dados do jogo, "Jogar grátis" e favoritos.
class _PainelInfo extends StatelessWidget {
  final GameDetailModel d;
  const _PainelInfo({required this.d});

  @override
  Widget build(BuildContext context) {
    final c = GameController.to;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: GameImage(url: d.thumbnail),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (d.shortDescription.isNotEmpty) ...[
                  Text(
                    d.shortDescription,
                    style: const TextStyle(
                        color: AppColors.textSecondary, height: 1.45),
                  ),
                  const SizedBox(height: 16),
                ],
                _LinhaInfo(rotulo: 'Gênero', valor: d.genre),
                _LinhaInfo(rotulo: 'Plataforma', valor: d.platform),
                _LinhaInfo(rotulo: 'Desenvolvedora', valor: d.developer),
                _LinhaInfo(rotulo: 'Publicadora', valor: d.publisher),
                _LinhaInfo(
                    rotulo: 'Lançamento', valor: formatarData(d.releaseDate)),
                const SizedBox(height: 18),
                // Preço "Gratuito" no estilo loja
                Row(
                  children: [
                    const Text(
                      'Gratuito',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 8),
                    TagChip(
                        texto: 'FREE TO PLAY', cor: AppColors.play),
                  ],
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => abrirLink(d.gameUrl),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Jogar grátis'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.play,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    textStyle: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(height: 10),
                Obx(() {
                  final fav = c.isFavorito(d.id);
                  return OutlinedButton.icon(
                    onPressed: () => fav
                        ? c.removerFavorito(d.id)
                        : c.adicionarFavorito(d.toGameModel()),
                    icon: Icon(
                      fav ? Icons.favorite : Icons.favorite_border,
                      color: fav ? AppColors.danger : AppColors.textPrimary,
                    ),
                    label: Text(
                      fav ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: BorderSide(
                        color: fav ? AppColors.danger : AppColors.border,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  );
                }),
                if (d.profileUrl.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  TextButton.icon(
                    onPressed: () => abrirLink(d.profileUrl),
                    icon: const Icon(Icons.open_in_new, size: 18),
                    label: const Text('Ver no FreeToGame.com'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LinhaInfo extends StatelessWidget {
  final String rotulo;
  final String valor;
  const _LinhaInfo({required this.rotulo, required this.valor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              rotulo,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              valor.isEmpty ? 'Não informado' : valor,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
