import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/formatters.dart';
import '../../../data/repositories/abastecimento_repository.dart';
import '../../../data/repositories/documento_repository.dart';
import '../../../data/repositories/manutencao_repository.dart';
import '../../../data/repositories/veiculo_repository.dart';
import '../../../data/repositories/viagem_repository.dart';
import '../../../data/services/api_client.dart';
import '../../../models/veiculo.dart';
import '../../../viewmodels/abastecimento_viewmodel.dart';
import '../../../viewmodels/documento_viewmodel.dart';
import '../../../viewmodels/manutencao_viewmodel.dart';
import '../../../viewmodels/viagem_viewmodel.dart';
import '../../app_routes.dart';
import '../../widgets/chips.dart';
import '../../widgets/visual.dart';
import '../abastecimentos/abastecimento_list_screen.dart';
import '../documentos/documento_form_screen.dart';
import '../documentos/documento_list_screen.dart';
import '../manutencoes/manutencao_form_screen.dart';
import '../manutencoes/manutencao_list_screen.dart';
import '../viagens/viagem_list_screen.dart';

/// Detalhe do veículo com abas: Viagens, Abastecimentos, Manutenções e Documentos
/// (todas filtradas por este veículo).
class VeiculoDetailScreen extends StatefulWidget {
  const VeiculoDetailScreen({super.key, required this.veiculo});
  final Veiculo veiculo;

  @override
  State<VeiculoDetailScreen> createState() => _VeiculoDetailScreenState();
}

class _VeiculoDetailScreenState extends State<VeiculoDetailScreen> {
  late Veiculo _veiculo = widget.veiculo;

  /// Recarrega os dados do veículo (o km muda após abastecer/manutenção).
  Future<void> _atualizarVeiculo() async {
    try {
      final v = await context.read<VeiculoRepository>().buscar(_veiculo.id);
      if (mounted) setState(() => _veiculo = v);
    } on ApiException {
      // mantém os dados antigos
    }
  }

  @override
  Widget build(BuildContext context) {
    final id = _veiculo.id;
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (c) => ViagemListViewModel(c.read<ViagemRepository>(), veiculoId: id)..carregar()),
        ChangeNotifierProvider(
            create: (c) => AbastecimentoListViewModel(c.read<AbastecimentoRepository>(), veiculoId: id)..carregar()),
        ChangeNotifierProvider(
            create: (c) => ManutencaoListViewModel(c.read<ManutencaoRepository>(), veiculoId: id)..carregar()),
        ChangeNotifierProvider(
            create: (c) => DocumentoListViewModel(c.read<DocumentoRepository>(), veiculoId: id)..carregar()),
      ],
      child: DefaultTabController(
        length: 4,
        child: Builder(builder: (context) {
          return Scaffold(
            appBar: AppBar(
              title: Text('${_veiculo.placa} • ${_veiculo.descricao}'),
              actions: [
                IconButton(
                  tooltip: 'Editar veículo',
                  icon: const Icon(Icons.edit),
                  onPressed: () async {
                    final salvou = await Navigator.pushNamed(context, AppRoutes.veiculoForm, arguments: _veiculo);
                    if (salvou == true) _atualizarVeiculo();
                  },
                ),
              ],
              bottom: const BarraAbas(abas: [
                AbaCompacta(Icons.alt_route_outlined, 'Viagens'),
                AbaCompacta(Icons.local_gas_station_outlined, 'Abastecimentos'),
                AbaCompacta(Icons.build_outlined, 'Manutenções'),
                AbaCompacta(Icons.description_outlined, 'Documentos'),
              ]),
            ),
            body: Column(children: [
              _Resumo(veiculo: _veiculo),
              Expanded(
                child: TabBarView(children: [
                  const ViagemLista(mostrarVeiculo: false),
                  const AbastecimentoLista(mostrarPlaca: false),
                  const ManutencaoLista(mostrarPlaca: false),
                  DocumentoLista(aoAlterar: () {}),
                ]),
              ),
            ]),
            floatingActionButton: _BotaoNovo(veiculoId: id, aoSalvar: _atualizarVeiculo),
          );
        }),
      ),
    );
  }
}

class _Resumo extends StatelessWidget {
  const _Resumo({required this.veiculo});
  final Veiculo veiculo;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          const IconeSuave(Icons.directions_car_outlined, tamanho: 48),
          const SizedBox(width: 16),
          Expanded(
            child: Wrap(
              spacing: 24,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusVeiculoChip(veiculo.status),
                _Dado('Ano', '${veiculo.ano}'),
                _Dado('Combustível', veiculo.combustivel?.rotulo ?? '-'),
                _Dado('Hodômetro', formatarKm(veiculo.kmAtual), destaque: true),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class _Dado extends StatelessWidget {
  const _Dado(this.rotulo, this.valor, {this.destaque = false});
  final String rotulo;
  final String valor;
  final bool destaque;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Text(rotulo, style: tema.textTheme.labelSmall?.copyWith(color: tema.colorScheme.onSurfaceVariant)),
      Text(valor,
          style: tema.textTheme.titleSmall?.copyWith(
            color: destaque ? tema.colorScheme.primary : null,
            fontWeight: FontWeight.w700,
          )),
    ]);
  }
}

/// O botão "+" muda conforme a aba selecionada.
class _BotaoNovo extends StatefulWidget {
  const _BotaoNovo({required this.veiculoId, required this.aoSalvar});
  final int veiculoId;
  final VoidCallback aoSalvar;

  @override
  State<_BotaoNovo> createState() => _BotaoNovoState();
}

class _BotaoNovoState extends State<_BotaoNovo> {
  TabController? _tabs;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tabs?.removeListener(_mudou);
    _tabs = DefaultTabController.of(context)..addListener(_mudou);
  }

  void _mudou() => setState(() {});

  @override
  void dispose() {
    _tabs?.removeListener(_mudou);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final aba = _tabs?.index ?? 0;
    final (rotulo, icone) = switch (aba) {
      0 => ('Retirar', Icons.key),
      1 => ('Abastecer', Icons.local_gas_station),
      2 => ('Manutenção', Icons.build),
      _ => ('Documento', Icons.note_add),
    };
    return FloatingActionButton.extended(
      icon: Icon(icone),
      label: Text(rotulo),
      onPressed: () async {
        final id = widget.veiculoId;
        final Object? salvou;
        switch (aba) {
          case 0:
            salvou = await Navigator.pushNamed(context, AppRoutes.retiradaForm, arguments: id);
            if (salvou == true && context.mounted) context.read<ViagemListViewModel>().carregar();
          case 1:
            salvou = await Navigator.pushNamed(context, AppRoutes.abastecimentoForm, arguments: id);
            if (salvou == true && context.mounted) context.read<AbastecimentoListViewModel>().carregar();
          case 2:
            salvou = await Navigator.pushNamed(context, AppRoutes.manutencaoForm,
                arguments: ManutencaoFormArgs(veiculoId: id));
            if (salvou == true && context.mounted) context.read<ManutencaoListViewModel>().carregar();
          default:
            salvou = await Navigator.pushNamed(context, AppRoutes.documentoForm,
                arguments: DocumentoFormArgs(veiculoId: id));
            if (salvou == true && context.mounted) context.read<DocumentoListViewModel>().carregar();
        }
        if (salvou == true) widget.aoSalvar();
      },
    );
  }
}
