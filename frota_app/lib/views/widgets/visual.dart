import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/tema.dart';

/// Fundo do app: degradê suave com duas "manchas" de cor desfocadas.
/// É ele que aparece por trás das superfícies translúcidas.
class FundoApp extends StatelessWidget {
  const FundoApp({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final escuro = Theme.of(context).brightness == Brightness.dark;
    final base = escuro ? const Color(0xFF0B1113) : const Color(0xFFF3F6F6);
    return ColoredBox(
      color: base,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // As manchas não mudam: ficam numa camada própria que não é redesenhada.
          RepaintBoundary(
            child: Stack(fit: StackFit.expand, children: [
              Positioned(
                top: -180,
                right: -120,
                child: _Mancha(cor: cores.primary.withValues(alpha: escuro ? 0.22 : 0.16), tamanho: 520),
              ),
              Positioned(
                bottom: -220,
                left: -160,
                child: _Mancha(cor: cores.tertiary.withValues(alpha: escuro ? 0.16 : 0.12), tamanho: 560),
              ),
            ]),
          ),
          child,
        ],
      ),
    );
  }
}

class _Mancha extends StatelessWidget {
  const _Mancha({required this.cor, required this.tamanho});
  final Color cor;
  final double tamanho;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Container(
          width: tamanho,
          height: tamanho,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [cor, cor.withValues(alpha: 0)]),
          ),
        ),
      );
}

/// Painel de vidro fosco: desfoca o que está atrás e aplica uma camada
/// translúcida com borda fina. Use em áreas grandes e fixas (menu, cabeçalhos);
/// para itens de lista o Card do tema já é translúcido e mais leve.
class Vidro extends StatelessWidget {
  const Vidro({
    super.key,
    required this.child,
    this.raio = TemaApp.raio,
    this.padding,
    this.desfoque = 18,
  });

  final Widget child;
  final double raio;
  final EdgeInsetsGeometry? padding;
  final double desfoque;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final escuro = Theme.of(context).brightness == Brightness.dark;
    final borderRadius = BorderRadius.circular(raio);
    final painel = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: TemaApp.corVidro(cores, escuro),
        borderRadius: borderRadius,
        border: Border.all(color: TemaApp.corBorda(cores, escuro)),
      ),
      child: child,
    );
    // desfoque 0 = só translucidez, sem o custo do BackdropFilter.
    if (desfoque <= 0) return RepaintBoundary(child: painel);
    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(filter: ImageFilter.blur(sigmaX: desfoque, sigmaY: desfoque), child: painel),
      ),
    );
  }
}

/// Ícone dentro de um quadrado arredondado com fundo suave da mesma cor.
/// Substitui os CircleAvatar "chapados" das listas.
class IconeSuave extends StatelessWidget {
  const IconeSuave(this.icone, {super.key, this.cor, this.tamanho = 42, this.texto});

  /// Cria a versão com uma letra (ex.: inicial do nome do motorista).
  const IconeSuave.letra(String this.texto, {super.key, this.cor, this.tamanho = 42}) : icone = null;

  final IconData? icone;
  final String? texto;
  final Color? cor;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final c = cor ?? Theme.of(context).colorScheme.primary;
    final escuro = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: tamanho,
      height: tamanho,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.withValues(alpha: escuro ? 0.22 : 0.12),
        borderRadius: BorderRadius.circular(tamanho * 0.3),
      ),
      child: icone != null
          ? Icon(icone, color: c, size: tamanho * 0.52)
          : Text(texto!, style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: tamanho * 0.42)),
    );
  }
}

/// Título de seção com um contador em "pílula" ao lado.
class TituloSecao extends StatelessWidget {
  const TituloSecao(this.texto, {super.key, this.quantidade, this.subtitulo});
  final String texto;
  final int? quantidade;
  final String? subtitulo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Flexible(child: Text(texto, style: tema.textTheme.titleMedium)),
          if (quantidade != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: tema.colorScheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('$quantidade',
                  style: TextStyle(color: tema.colorScheme.primary, fontWeight: FontWeight.w700, fontSize: 12)),
            ),
          ],
        ]),
        if (subtitulo != null) ...[
          const SizedBox(height: 2),
          Text(subtitulo!, style: tema.textTheme.bodySmall),
        ],
      ]),
    );
  }
}

/// Aba compacta (ícone + texto na mesma linha), no formato "pílula" do tema.
class AbaCompacta extends StatelessWidget {
  const AbaCompacta(this.icone, this.texto, {super.key});
  final IconData icone;
  final String texto;

  @override
  Widget build(BuildContext context) => Tab(
        height: 40,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icone, size: 18),
          const SizedBox(width: 8),
          Text(texto),
        ]),
      );
}

/// Barra de abas para usar no `bottom` da AppBar, com respiro nas laterais.
class BarraAbas extends StatelessWidget implements PreferredSizeWidget {
  const BarraAbas({super.key, required this.abas, this.rolavel = true});
  final List<Widget> abas;
  final bool rolavel;

  @override
  Size get preferredSize => const Size.fromHeight(52);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: TabBar(
          isScrollable: rolavel,
          tabAlignment: rolavel ? TabAlignment.start : TabAlignment.fill,
          tabs: abas,
        ),
      );
}

/// Troca de conteúdo suave: o novo conteúdo entra com fade + um leve
/// deslize para cima. Só a tela nova é desenhada durante a animação
/// (a antiga sai na hora), o que evita "engasgos" ao trocar de seção.
class TransicaoSuave extends StatelessWidget {
  const TransicaoSuave({super.key, required this.child, this.duracao = const Duration(milliseconds: 200)});
  final Widget child;
  final Duration duracao;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duracao,
      switchInCurve: Curves.easeOutCubic,
      layoutBuilder: (atual, _) => atual ?? const SizedBox.shrink(),
      transitionBuilder: (child, animacao) => FadeTransition(
        opacity: animacao,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.015), end: Offset.zero).animate(animacao),
          child: child,
        ),
      ),
      child: RepaintBoundary(key: child.key, child: child),
    );
  }
}
