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
            bottom: const TabBar(tabs: [
              Tab(icon: Icon(Icons.space_dashboard_outlined), text: 'Resumo'),
              Tab(icon: Icon(Icons.attach_money), text: 'Custos'),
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
  Widget build(BuildContext context) {
    final vm = context.watch<DashboardViewModel>();
    if (vm.carregandoResumo && vm.resumo == null) return const Carregando();
    if (vm.erroResumo != null && vm.resumo == null) {
      return ErroView(mensagem: vm.erroResumo!, onTentarNovamente: vm.carregarResumo);
    }
    final r = vm.resumo!;
    final nav = context.read<NavigationViewModel>();
    return RefreshIndicator(
      onRefresh: vm.carregarResumo,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          if (vm.carregandoResumo) const LinearProgressIndicator(),
          GradeCards(children: [
            _Indicador('Veículos ativos', '${r.veiculosAtivos}', Icons.directions_car, Colors.blue,
                onTap: () => nav.irPara(Secao.veiculos)),
            _Indicador('Em manutenção', '${r.veiculosEmManutencao}', Icons.car_repair, Colors.orange,
                onTap: () => nav.irPara(Secao.veiculos)),
            _Indicador('Em uso agora', '${r.veiculosEmUso}', Icons.key, Colors.teal,
                onTap: () => nav.irPara(Secao.viagens)),
            _Indicador('Motoristas ativos', '${r.motoristasAtivos}', Icons.badge, Colors.indigo,
                onTap: () => nav.irPara(Secao.motoristas)),
            _Indicador('Manutenções vencidas', '${r.manutencoesVencidas}', Icons.build, Colors.red,
                onTap: () => nav.irPara(Secao.manutencoes)),
            _Indicador('Manutenções próximas', '${r.manutencoesProximas}', Icons.schedule, Colors.amber.shade800,
                onTap: () => nav.irPara(Secao.manutencoes)),
            _Indicador('Documentos vencidos', '${r.documentosVencidos}', Icons.event_busy, Colors.red,
                onTap: () => nav.irPara(Secao.documentos)),
            _Indicador('Documentos a vencer', '${r.documentosAVencer}', Icons.event, Colors.amber.shade800,
                onTap: () => nav.irPara(Secao.documentos)),
          ]),
          const SizedBox(height: 24),
          _Titulo('Alertas de manutenção (até 1.000 km ou 30 dias)', vm.alertas.length),
          if (vm.alertas.isEmpty) const _SemItens('Nenhuma manutenção vencida ou próxima.'),
          for (final a in vm.alertas) AlertaTile(a),
          const SizedBox(height: 24),
          _Titulo('Documentos vencidos ou vencendo em 30 dias', vm.vencimentos.length),
          if (vm.vencimentos.isEmpty) const _SemItens('Nenhum documento vencendo.'),
          for (final d in vm.vencimentos) DocumentoTile(d),
        ],
      ),
    );
  }
}

class _Indicador extends StatelessWidget {
  const _Indicador(this.rotulo, this.valor, this.icone, this.cor, {this.onTap});
  final String rotulo;
  final String valor;
  final IconData icone;
  final Color cor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            CircleAvatar(backgroundColor: cor.withAlpha(38), child: Icon(icone, color: cor)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(valor, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                Text(rotulo, style: Theme.of(context).textTheme.bodySmall),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto, this.quantidade);
  final String texto;
  final int quantidade;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
        child: Text('$texto ($quantidade)', style: Theme.of(context).textTheme.titleMedium),
      );
}

class _SemItens extends StatelessWidget {
  const _SemItens(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Row(children: [
          const Icon(Icons.check_circle_outline, color: Colors.green),
          const SizedBox(width: 8),
          Text(texto),
        ]),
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
      conteudo = const Padding(padding: EdgeInsets.all(48), child: Carregando());
    } else if (vm.erroCustos != null && c == null) {
      conteudo = SizedBox(height: 360, child: ErroView(mensagem: vm.erroCustos!, onTentarNovamente: vm.carregarCustos));
    } else if (c == null) {
      conteudo = const SizedBox.shrink();
    } else {
      conteudo = _Custos(c);
    }

    return RefreshIndicator(
      onRefresh: vm.carregarCustos,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          periodos,
          const SizedBox(height: 8),
          if (vm.carregandoCustos && c != null) const LinearProgressIndicator(),
          conteudo,
        ],
      ),
    );
  }
}

const _corCombustivel = Color(0xFF1E88E5);
const _corManutencao = Color(0xFFF4511E);
const _corDocumentos = Color(0xFF8E24AA);

class _Custos extends StatelessWidget {
  const _Custos(this.c);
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
        const SizedBox(height: 16),
        const Wrap(spacing: 16, children: [
          _Legenda('Combustível', _corCombustivel),
          _Legenda('Manutenção', _corManutencao),
          _Legenda('Documentos', _corDocumentos),
        ]),
        const SizedBox(height: 8),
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
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(rotulo, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            Text(formatarMoeda(valor),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(color: cor, fontWeight: FontWeight.bold)),
          ]),
        ),
      );
}

class _Legenda extends StatelessWidget {
  const _Legenda(this.texto, this.cor);
  final String texto;
  final Color cor;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: cor, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 6),
        Text(texto),
      ]);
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
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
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
              height: 14,
              width: box.maxWidth,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(4),
              ),
              alignment: Alignment.centerLeft,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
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
          Wrap(spacing: 16, runSpacing: 4, children: [
            Text('Combustível ${formatarMoeda(v.custoCombustivel)}'),
            Text('Manutenção ${formatarMoeda(v.custoManutencao)}'),
            Text('Documentos ${formatarMoeda(v.custoDocumentos)}'),
            Text('${formatarNumero(v.litros)} L'),
            Text('${formatarKm(v.kmRodados)} rodados'),
            if (v.consumoMedioKmL != null) Text('Consumo ${formatarNumero(v.consumoMedioKmL)} km/l'),
            if (v.custoPorKm != null) Text('${formatarMoeda(v.custoPorKm)}/km'),
          ]),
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
      const espaco = 8.0;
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
