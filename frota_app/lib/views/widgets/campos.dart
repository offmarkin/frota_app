import 'package:flutter/material.dart';

import '../../core/formatters.dart';

/// Campo de data: abre o DatePicker ao tocar.
class CampoData extends StatelessWidget {
  const CampoData({
    super.key,
    required this.rotulo,
    required this.valor,
    required this.onChanged,
    this.primeiraData,
    this.ultimaData,
    this.obrigatorio = true,
    this.validator,
  });

  final String rotulo;
  final DateTime? valor;
  final ValueChanged<DateTime?> onChanged;
  final DateTime? primeiraData;
  final DateTime? ultimaData;
  final bool obrigatorio;
  final String? Function(DateTime?)? validator;

  @override
  Widget build(BuildContext context) {
    return FormField<DateTime>(
      initialValue: valor,
      validator: (_) {
        if (obrigatorio && valor == null) return 'Informe a data';
        return validator?.call(valor);
      },
      builder: (state) => InkWell(
        onTap: () async {
          final escolhida = await showDatePicker(
            context: context,
            initialDate: valor ?? hoje(),
            firstDate: primeiraData ?? DateTime(1990),
            lastDate: ultimaData ?? DateTime(2100),
          );
          if (escolhida != null) {
            onChanged(escolhida);
            state.didChange(escolhida);
          }
        },
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: rotulo,
            suffixIcon: const Icon(Icons.calendar_today),
            errorText: state.errorText,
          ),
          child: Text(formatarData(valor)),
        ),
      ),
    );
  }
}

/// Organiza os campos em 2 colunas em telas largas (Windows) e 1 coluna no celular.
class LinhaResponsiva extends StatelessWidget {
  const LinhaResponsiva({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth < 560) {
        return Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: 16),
              children[i],
            ],
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: 16),
            Expanded(child: children[i]),
          ],
        ],
      );
    });
  }
}

/// Caixa com o erro devolvido pela API no formulário.
class ErroFormulario extends StatelessWidget {
  const ErroFormulario(this.mensagem, {super.key});
  final String? mensagem;

  @override
  Widget build(BuildContext context) {
    if (mensagem == null) return const SizedBox.shrink();
    final cores = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cores.errorContainer.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cores.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, color: cores.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(child: Text(mensagem!, style: TextStyle(color: cores.onErrorContainer))),
        ],
      ),
    );
  }
}

/// Estrutura comum das telas de formulário: largura máxima no desktop,
/// rolagem e botão Salvar.
class FormularioBase extends StatelessWidget {
  const FormularioBase({
    super.key,
    required this.titulo,
    required this.formKey,
    required this.salvando,
    required this.onSalvar,
    required this.children,
    this.erro,
  });

  final String titulo;
  final GlobalKey<FormState> formKey;
  final bool salvando;
  final VoidCallback onSalvar;
  final List<Widget> children;
  final String? erro;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: Form(
        key: formKey,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                ErroFormulario(erro),
                for (final c in children) ...[c, const SizedBox(height: 16)],
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: salvando ? null : onSalvar,
                  icon: salvando
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.check_rounded),
                  label: Text(salvando ? 'Salvando...' : 'Salvar'),
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Campo de data e hora opcional: vazio = "agora" (a API usa a hora do envio).
class CampoDataHora extends StatelessWidget {
  const CampoDataHora({
    super.key,
    required this.rotulo,
    required this.valor,
    required this.onChanged,
    this.primeiraData,
    this.validator,
  });

  final String rotulo;
  final DateTime? valor;
  final ValueChanged<DateTime?> onChanged;
  final DateTime? primeiraData;
  final String? Function(DateTime?)? validator;

  Future<void> _escolher(BuildContext context, FormFieldState<DateTime> state) async {
    final agora = DateTime.now();
    final base = valor ?? agora;
    final data = await showDatePicker(
      context: context,
      initialDate: base,
      firstDate: primeiraData ?? DateTime(2000),
      lastDate: agora,
    );
    if (data == null || !context.mounted) return;
    final hora = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(base));
    if (hora == null) return;
    final escolhida = DateTime(data.year, data.month, data.day, hora.hour, hora.minute);
    onChanged(escolhida);
    state.didChange(escolhida);
  }

  @override
  Widget build(BuildContext context) {
    return FormField<DateTime>(
      initialValue: valor,
      validator: (_) {
        if (valor != null && valor!.isAfter(DateTime.now())) return 'Não pode estar no futuro';
        return validator?.call(valor);
      },
      builder: (state) => InkWell(
        onTap: () => _escolher(context, state),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: rotulo,
            errorText: state.errorText,
            suffixIcon: valor == null
                ? const Icon(Icons.schedule)
                : IconButton(
                    tooltip: 'Usar agora',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      onChanged(null);
                      state.didChange(null);
                    },
                  ),
          ),
          child: Text(valor == null ? 'Agora (hora do registro)' : formatarDataHora(valor)),
        ),
      ),
    );
  }
}
