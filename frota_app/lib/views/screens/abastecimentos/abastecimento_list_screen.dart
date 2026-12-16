import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/formatters.dart';
import '../../../data/repositories/abastecimento_repository.dart';
import '../../../models/abastecimento.dart';
import '../../../viewmodels/abastecimento_viewmodel.dart';
import '../../app_routes.dart';
import '../../widgets/chips.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/paged_list.dart';
import '../../widgets/secao_scaffold.dart';
import '../../widgets/visual.dart';

class AbastecimentoListScreen extends StatelessWidget {
  const AbastecimentoListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AbastecimentoListViewModel(context.read<AbastecimentoRepository>())..carregar(),
      child: Builder(builder: (context) {
        final vm = context.read<AbastecimentoListViewModel>();
        return SecaoScaffold(
          titulo: 'Abastecimentos',
          actions: [IconButton(onPressed: vm.carregar, icon: const Icon(Icons.refresh), tooltip: 'Atualizar')],
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () async {
              final salvou = await Navigator.pushNamed(context, AppRoutes.abastecimentoForm);
              if (salvou == true) vm.carregar();
            },
            icon: const Icon(Icons.local_gas_station),
            label: const Text('Abastecer'),
          ),
          body: const AbastecimentoLista(),
        );
      }),
    );
  }
}

/// Corpo da lista. Usa o [AbastecimentoListViewModel] que estiver acima na
/// árvore (tela geral ou aba do detalhe do veículo).
class AbastecimentoLista extends StatelessWidget {
  const AbastecimentoLista({super.key, this.mostrarPlaca = true});
  final bool mostrarPlaca;

  @override
  Widget build(BuildContext context) {
    return PagedList<Abastecimento>(
      viewModel: context.read<AbastecimentoListViewModel>(),
      textoVazio: 'Nenhum abastecimento registrado.',
      iconeVazio: Icons.local_gas_station_outlined,
      itemBuilder: (context, a) => _AbastecimentoTile(a, mostrarPlaca: mostrarPlaca),
    );
  }
}

class _AbastecimentoTile extends StatelessWidget {
  const _AbastecimentoTile(this.a, {required this.mostrarPlaca});
  final Abastecimento a;
  final bool mostrarPlaca;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: const IconeSuave(Icons.local_gas_station_outlined, cor: Color(0xFF1E88E5)),
        title: Text([
          formatarData(a.data),
          if (mostrarPlaca && a.placa != null) a.placa!,
          formatarMoeda(a.valorTotal),
        ].join('  •  ')),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                  '${formatarNumero(a.litros, casas: 2)} L • ${formatarMoeda(a.precoPorLitro)}/L • ${formatarKm(a.km)}'),
              if (a.tanqueCheio) Etiqueta('Tanque cheio', cor: tema.colorScheme.primary),
              if (a.consumoKmL != null)
                Etiqueta('${formatarNumero(a.consumoKmL)} km/l', cor: Colors.teal.shade700, icone: Icons.speed),
              if (a.motoristaNome != null) Text('Motorista: ${a.motoristaNome}'),
              if (a.posto != null) Text(a.posto!),
            ],
          ),
        ),
        trailing: IconButton(
          tooltip: 'Excluir',
          icon: const Icon(Icons.delete_outline),
          onPressed: () async {
            final vm = context.read<AbastecimentoListViewModel>();
            final ok = await confirmar(context,
                titulo: 'Excluir abastecimento',
                mensagem: 'A API só permite excluir o abastecimento mais recente do veículo. Continuar?',
                botao: 'Excluir');
            if (ok && context.mounted) {
              final erro = await vm.excluir(a);
              if (context.mounted) mostrarResultado(context, erro, 'Abastecimento excluído');
            }
          },
        ),
      ),
    );
  }
}
