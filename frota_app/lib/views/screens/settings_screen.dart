import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/settings_repository.dart';
import '../../viewmodels/settings_viewmodel.dart';
import '../widgets/dialogs.dart';
import '../widgets/visual.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _url = TextEditingController(text: context.read<SettingsViewModel>().baseUrl);
  bool _testando = false;
  String? _resultado;
  bool _ok = false;

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  String? _validarUrl(String? v) {
    final uri = Uri.tryParse(v?.trim() ?? '');
    if (uri == null || !uri.hasScheme || !(uri.scheme == 'http' || uri.scheme == 'https') || uri.host.isEmpty) {
      return 'Informe uma URL como http://192.168.0.10:8080/api/v1';
    }
    return null;
  }

  Future<void> _testar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _testando = true;
      _resultado = null;
    });
    final erro = await context.read<SettingsViewModel>().testarConexao(_url.text.trim());
    if (!mounted) return;
    setState(() {
      _testando = false;
      _ok = erro == null;
      _resultado = erro ?? 'Conectado! A API respondeu.';
    });
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<SettingsViewModel>().salvarBaseUrl(_url.text.trim());
    if (mounted) mostrarMensagem(context, 'URL salva');
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SettingsViewModel>();
    final cores = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 32),
              children: [
                const TituloSecao('Conexão com a API', subtitulo: 'Endereço onde o app encontra o servidor'),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      TextFormField(
                        controller: _url,
                        decoration: const InputDecoration(
                          labelText: 'URL base da API',
                          hintText: 'http://localhost:8080/api/v1',
                          prefixIcon: Icon(Icons.link),
                        ),
                        keyboardType: TextInputType.url,
                        validator: _validarUrl,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '• Windows (API no mesmo PC): http://localhost:8080/api/v1\n'
                        '• Emulador Android: http://10.0.2.2:8080/api/v1\n'
                        '• Celular de verdade: use o IP do PC na rede Wi-Fi, ex.: http://192.168.0.10:8080/api/v1 '
                        '(descubra com "ipconfig" no Windows e libere a porta 8080 no firewall).',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.6),
                      ),
                      const SizedBox(height: 16),
                      Wrap(spacing: 8, runSpacing: 8, children: [
                        FilledButton.icon(
                            onPressed: _salvar, icon: const Icon(Icons.check_rounded), label: const Text('Salvar')),
                        OutlinedButton.icon(
                          onPressed: _testando ? null : _testar,
                          icon: _testando
                              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.wifi_tethering),
                          label: const Text('Testar conexão'),
                        ),
                        TextButton(
                          onPressed: () => setState(() => _url.text = SettingsRepository.urlPadrao),
                          child: const Text('Restaurar padrão'),
                        ),
                      ]),
                      if (_resultado != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: (_ok ? Colors.green : cores.error).withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(children: [
                            Icon(_ok ? Icons.check_circle : Icons.error_outline,
                                color: _ok ? Colors.green.shade600 : cores.error),
                            const SizedBox(width: 12),
                            Expanded(child: Text(_resultado!)),
                          ]),
                        ),
                      ],
                    ]),
                  ),
                ),
                const SizedBox(height: 20),
                const TituloSecao('Aparência'),
                Card(
                  child: SwitchListTile(
                    value: vm.isDark,
                    onChanged: vm.alterarTema,
                    title: const Text('Tema escuro'),
                    subtitle: const Text('Mais confortável à noite'),
                    secondary: Icon(vm.isDark ? Icons.dark_mode : Icons.light_mode_outlined),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
