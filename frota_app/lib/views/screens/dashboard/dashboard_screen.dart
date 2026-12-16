import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/formatters.dart';
import '../../../data/repositories/dashboard_repository.dart';
import '../../../data/repositories/documento_repository.dart';
import '../../../data/repositories/manutencao_repository.dart';
import '../../../models/dashboard.dart';
import '../../../viewmodels/dashboard_viewmodel.dart';
import '../../../viewmodels/navigation_viewmodel.dart';
import '../../widgets/estados.dart';
import '../../widgets/secao_scaffold.dart';
import '../../widgets/visual.dart';
import '../documentos/documento_list_screen.dart';
import '../manutencoes/manutencao_list_screen.dart';

/// Painel com duas abas: Resumo (cards e alertas) e Custos (por veículo).
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => DashboardViewModel(
        c.read<DashboardRepository>(),
        c.read<ManutencaoRepository>(),
        c.read<DocumentoRepository>(),
      )
        ..carregarResumo()
        ..carregarCustos(),
      child: DefaultTabController(
        length: 2,
        child: Builder(builder: (context) {
          final vm = context.read<DashboardViewModel>();
          return SecaoScaffold(
            titulo: 'Painel da frota',
            actions: [
              IconButton(
                tooltip: 'Atualizar',
                icon: const Icon(Icons.refresh),
                onPressed: () {
                  vm.carregarResumo();
                  vm.carregarCustos();
                },
              ),
            ],
            bottom: const BarraAbas(abas: [
              AbaCompacta(Icons.space_dashboard_outlined, 'Resumo'),
              AbaCompacta(Icons.payments_outlined, 'Custos'),
            ]),
            body: const TabBarView(children: [_ResumoTab(), _CustosTab()]),
          );
        }),
      ),
    );
  }
}

// ---------------------------------------------------------------- Resumo

class _ResumoTab extends StatelessWidget {
  const _ResumoTab();

  @override
  Widget build(BuildContext context) => TransicaoSuave(child: _conteudo(context));

  Widget _conteudo(BuildContext context) {
    final vm = context.watch<DashboardViewModel>();
    if (vm.carregandoResumo && vm.resumo == null) return const Carregando(key: ValueKey('carregando'));
    if (vm.erroResumo != null && vm.resumo == null) {
      return ErroView(key: const ValueKey('erro'), mensagem: vm.erroResumo!, onTentarNovamente: vm.carregarResumo);
    }
    final r = vm.resumo!;
    final nav = context.read<NavigationViewModel>();
    return RefreshIndicator(
      key: const ValueKey('resumo'),
      onRefresh: vm.carregarResumo,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(0, 4, 0, 32),
        children: [
          if (vm.carregandoResumo) const LinearProgressIndicator(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Text(_saudacao(),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    )),
          ),
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: GradeCards(children: [
                _Indicador(
                    'Veículos ativos', '${r.veiculosAtivos}', Icons.directions_car_outlined, Colors.blue.shade600,
                    onTap: () => nav.irPara(Secao.veiculos)),
                _Indicador(
                    'Em manutenção', '${r.veiculosEmManutencao}', Icons.car_repair_outlined, Colors.orange.shade700,
                    onTap: () => nav.irPara(Secao.veiculos)),
                _Indicador('Em uso agora', '${r.veiculosEmUso}', Icons.key_outlined, Colors.teal.shade600,
                    onTap: () => nav.irPara(Secao.viagens)),
                _Indicador('Motoristas ativos', '${r.motoristasAtivos}', Icons.badge_outlined, Colors.indigo.shade400,
                    onTap: () => nav.irPara(Secao.motoristas)),
                _Indicador(
                    'Manutenções vencidas', '${r.manutencoesVencidas}', Icons.build_outlined, Colors.red.shade600,
                    alerta: true, onTap: () => nav.irPara(Secao.manutencoes)),
                _Indicador('Manutenções próximas', '${r.manutencoesProximas}', Icons.schedule, Colors.amber.shade800,
                    onTap: () => nav.irPara(Secao.manutencoes)),
                _Indicador(
                    'Documentos vencidos', '${r.documentosVencidos}', Icons.event_busy_outlined, Colors.red.shade600,
                    alerta: true, onTap: () => nav.irPara(Secao.documentos)),
                _Indicador('Documentos a vencer', '${r.documentosAVencer}', Icons.event_outlined, Colors.amber.shade800,
                    onTap: () => nav.irPara(Secao.documentos)),
              ])),
          const SizedBox(height: 28),
          TituloSecao('Alertas de manutenção',
              quantidade: vm.alertas.length, subtitulo: 'Vencidas ou previstas para os próximos 1.000 km / 30 dias'),
          if (vm.alertas.isEmpty) const _SemItens('Nenhuma manutenção vencida ou próxima.'),
          for (final a in vm.alertas) AlertaTile(a),
          const SizedBox(height: 20),
          TituloSecao('Documentos',
              quantidade: vm.vencimentos.length, subtitulo: 'Vencidos ou vencendo nos próximos 30 dias'),
          if (vm.vencimentos.isEmpty) const _SemItens('Nenhum documento vencendo.'),
          for (final d in vm.vencimentos) DocumentoTile(d),
        ],
      ),
    );
  }
}

class _Indicador extends StatelessWidget {
  const _Indicador(this.rotulo, this.valor, this.icone, this.cor, {this.onTap, this.alerta = false});
  final String rotulo;
  final String valor;
  final IconData icone;
  final Color cor;
  final VoidCallback? onTap;

  /// Destaca o card (borda colorida) quando o número pede atenção.
  final bool alerta;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final destacar = alerta && valor != '0';
    return Card(
      margin: EdgeInsets.zero,
      shape: destacar
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: cor.withValues(alpha: 0.45)),
            )
          : null,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              IconeSuave(icone, cor: cor, tamanho: 36),
              const Spacer(),
              if (onTap != null) Icon(Icons.arrow_outward_rounded, size: 16, color: tema.colorScheme.outline),
            ]),
            const SizedBox(height: 14),
            Text(valor,
                style: tema.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1,
                  color: destacar ? cor : null,
                )),
            const SizedBox(height: 2),
            Text(rotulo, style: tema.textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
          ]),
        ),
      ),
    );
  }
}

class _SemItens extends StatelessWidget {
  const _SemItens(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(children: [
            IconeSuave(Icons.check_rounded, cor: Colors.green.shade600, tamanho: 32),
            const SizedBox(width: 12),
            Expanded(child: Text(texto, style: Theme.of(context).textTheme.bodyMedium)),
          ]),
        ),
      );
}

// ---------------------------------------------------------------- Custos

class _CustosTab extends StatelessWidget {
  const _CustosTab();

  Future<void> _escolherPeriodo(BuildContext context, DashboardViewModel vm) async {
    final intervalo = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: DateTimeRange(start: vm.inicio, end: vm.fim),
    );
    if (intervalo != null) {
      vm.escolherPeriodo(PeriodoCustos.personalizado, inicio: intervalo.start, fim: intervalo.end);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DashboardViewModel>();
    final c = vm.custos;

    final periodos = Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ChoiceChip(
            label: const Text('Este mês'),
            selected: vm.periodo == PeriodoCustos.mesAtual,
            onSelected: (_) => vm.escolherPeriodo(PeriodoCustos.mesAtual)),
        ChoiceChip(
            label: const Text('Este ano'),
            selected: vm.periodo == PeriodoCustos.anoAtual,
            onSelected: (_) => vm.escolherPeriodo(PeriodoCustos.anoAtual)),
        ChoiceChip(
            label: const Text('Últimos 12 meses'),
            selected: vm.periodo == PeriodoCustos.ultimos12Meses,
            onSelected: (_) => vm.escolherPeriodo(PeriodoCustos.ultimos12Meses)),
        ActionChip(
          avatar: const Icon(Icons.date_range, size: 18),
          label: Text(vm.periodo == PeriodoCustos.personalizado
              ? '${formatarData(vm.inicio)} a ${formatarData(vm.fim)}'
              : 'Escolher período'),
          onPressed: () => _escolherPeriodo(context, vm),
        ),
      ],
    );

    Widget conteudo;
    if (vm.carregandoCustos && c == null) {
      conteudo = const Padding(key: ValueKey('carregando'), padding: EdgeInsets.all(48), child: Carregando());
    } else if (vm.erroCustos != null && c == null) {
      conteudo = SizedBox(
          key: const ValueKey('erro'),
          height: 360,
          child: ErroView(mensagem: vm.erroCustos!, onTentarNovamente: vm.carregarCustos));
    } else if (c == null) {
      conteudo = const SizedBox.shrink();
    } else {
      conteudo = _Custos(c, key: const ValueKey('custos'));
    }

    return RefreshIndicator(
      onRefresh: vm.carregarCustos,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
        children: [
          periodos,
          const SizedBox(height: 8),
          if (vm.carregandoCustos && c != null) const LinearProgressIndicator(),
          TransicaoSuave(child: conteudo),
        ],
      ),
    );
  }
}

const _corCombustivel = Color(0xFF1E88E5);
const _corManutencao = Color(0xFFF4511E);
const _corDocumentos = Color(0xFF8E24AA);

class _Custos extends StatelessWidget {
  const _Custos(this.c, {super.key});
  final DashboardCustos c;

  @override
  Widget build(BuildContext context) {
    final maior = c.veiculos.fold<double>(0, (m, v) => v.custoTotal > m ? v.custoTotal : m);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Período: ${formatarData(c.inicio)} a ${formatarData(c.fim)}',
            style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        GradeCards(children: [
          _Total('Total da frota', c.custoTotalFrota, Theme.of(context).colorScheme.primary),
          _Total('Combustível', c.custoCombustivel, _corCombustivel),
          _Total('Manutenção', c.custoManutencao, _corManutencao),
          _Total('Documentos', c.custoDocumentos, _corDocumentos),
        ]),
        const SizedBox(height: 20),
        const TituloSecao('Custo por veículo', subtitulo: 'Barra: combustível, manutenção e documentos'),
        if (c.veiculos.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Text('Nenhum veículo no período.')),
        for (final v in c.veiculos) _CustoVeiculoCard(v, maior: maior),
      ],
    );
  }
}

class _Total extends StatelessWidget {
  const _Total(this.rotulo, this.valor, this.cor);
  final String rotulo;
  final double valor;
  final Color cor;

  @override
  Widget build(BuildContext context) => Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: cor, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Expanded(child: Text(rotulo, style: Theme.of(context).textTheme.bodySmall)),
            ]),
            const SizedBox(height: 8),
            Text(formatarMoeda(valor),
                style:
                    Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.5)),
          ]),
        ),
      );
}

/// Card de um veículo com barra empilhada (combustível/manutenção/documentos)
/// proporcional ao veículo mais caro.
class _CustoVeiculoCard extends StatelessWidget {
  const _CustoVeiculoCard(this.v, {required this.maior});
  final CustoVeiculo v;
  final double maior;

  @override
  Widget build(BuildContext context) {
    final fracao = maior <= 0 ? 0.0 : v.custoTotal / maior;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text('${v.placa}  •  ${v.modelo ?? ''}', style: Theme.of(context).textTheme.titleSmall),
            ),
            Text(formatarMoeda(v.custoTotal), style: const TextStyle(fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 8),
          LayoutBuilder(builder: (context, box) {
            final largura = box.maxWidth * fracao;
            final total = v.custoTotal <= 0 ? 1 : v.custoTotal;
            return Container(
              height: 10,
              width: box.maxWidth,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.centerLeft,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: largura,
                  child: Row(children: [
                    if (v.custoCombustivel > 0)
                      Expanded(
                          flex: (v.custoCombustivel / total * 1000).round(), child: Container(color: _corCombustivel)),
                    if (v.custoManutencao > 0)
                      Expanded(
                          flex: (v.custoManutencao / total * 1000).round(), child: Container(color: _corManutencao)),
                    if (v.custoDocumentos > 0)
                      Expanded(
                          flex: (v.custoDocumentos / total * 1000).round(), child: Container(color: _corDocumentos)),
                  ]),
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          DefaultTextStyle.merge(
              style: Theme.of(context).textTheme.bodySmall,
              child: Wrap(spacing: 16, runSpacing: 4, children: [
                Text('Combustível ${formatarMoeda(v.custoCombustivel)}'),
                Text('Manutenção ${formatarMoeda(v.custoManutencao)}'),
                Text('Documentos ${formatarMoeda(v.custoDocumentos)}'),
                Text('${formatarNumero(v.litros)} L'),
                Text('${formatarKm(v.kmRodados)} rodados'),
                if (v.consumoMedioKmL != null) Text('Consumo ${formatarNumero(v.consumoMedioKmL)} km/l'),
                if (v.custoPorKm != null) Text('${formatarMoeda(v.custoPorKm)}/km'),
              ])),
        ]),
      ),
    );
  }
}

/// Cards em grade: 2 colunas no celular, mais colunas no Windows.
class GradeCards extends StatelessWidget {
  const GradeCards({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      const espaco = 12.0;
      final colunas = ((c.maxWidth + espaco) ~/ 220).clamp(2, 7);
      final largura = (c.maxWidth - espaco * (colunas - 1)) / colunas;
      return Wrap(
        spacing: espaco,
        runSpacing: espaco,
        children: [for (final w in children) SizedBox(width: largura, child: w)],
      );
    });
  }
}

/// Saudação conforme a hora do dia + data de hoje.
String _saudacao() {
  final agora = DateTime.now();
  final periodo = agora.hour < 12
      ? 'Bom dia'
      : agora.hour < 18
          ? 'Boa tarde'
          : 'Boa noite';
  return '$periodo! Resumo da frota em ${formatarData(agora)}.';
}
