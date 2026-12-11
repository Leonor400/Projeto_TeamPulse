import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../services/presencas_service.dart';

class GerarQrCodeScreen extends StatefulWidget {
  final int idAtividade;

  const GerarQrCodeScreen({super.key, required this.idAtividade});

  @override
  State<GerarQrCodeScreen> createState() => _GerarQrCodeScreenState();
}

class _GerarQrCodeScreenState extends State<GerarQrCodeScreen> {
  Map<String, dynamic>? atividade;

  bool aCarregar = true;
  String? erro;

  static const cartao = Color(0xFF702126);
  static const vermelho = Color(0xFFE50922);

  @override
  void initState() {
    super.initState();
    carregarQRCode();
  }

  // ==========================================
  // CARREGAR QR CODE DA BASE DE DADOS
  // ==========================================

  Future<void> carregarQRCode() async {
    if (!mounted) return;

    setState(() {
      aCarregar = true;
      erro = null;
      atividade = null;
    });

    try {
      final dados = await PresencasService.obterQRCode(widget.idAtividade);

      final codigo = dados['codigo_qr']?.toString() ?? '';

      if (codigo.trim().isEmpty) {
        throw Exception('Esta atividade não tem um QR Code associado.');
      }

      if (!mounted) return;

      setState(() {
        atividade = dados;
        aCarregar = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        erro = e.toString().replaceFirst('Exception: ', '');

        aCarregar = false;
      });
    }
  }

  // ==========================================
  // TÍTULO DA ATIVIDADE
  // ==========================================

  String obterTitulo() {
    final tipo = atividade?['tipo']?.toString() ?? 'Atividade';

    final adversario = atividade?['adversario']?.toString().trim() ?? '';

    if (tipo.toLowerCase() == 'jogo' && adversario.isNotEmpty) {
      return 'Jogo — $adversario';
    }

    return tipo;
  }

  // ==========================================
  // FORMATAR DATA
  // ==========================================

  String formatarData() {
    final data = DateTime.tryParse(atividade?['data_inicio']?.toString() ?? '');

    if (data == null) {
      return 'Data não definida';
    }

    const meses = [
      'janeiro',
      'fevereiro',
      'março',
      'abril',
      'maio',
      'junho',
      'julho',
      'agosto',
      'setembro',
      'outubro',
      'novembro',
      'dezembro',
    ];

    return '${data.day} de '
        '${meses[data.month - 1]} de ${data.year}';
  }

  // ==========================================
  // FORMATAR HORA
  // ==========================================

  String formatarHora() {
    final data = DateTime.tryParse(atividade?['data_inicio']?.toString() ?? '');

    if (data == null) {
      return 'Hora não definida';
    }

    final hora = data.hour.toString().padLeft(2, '0');

    final minutos = data.minute.toString().padLeft(2, '0');

    return '$hora:$minutos';
  }

  // ==========================================
  // CONSTRUIR CONTEÚDO
  // ==========================================

  Widget construirConteudo() {
    if (aCarregar) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (erro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.white, size: 50),

              const SizedBox(height: 15),

              Text(
                erro!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: carregarQRCode,
                style: ElevatedButton.styleFrom(
                  backgroundColor: vermelho,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    final codigo = atividade!['codigo_qr'].toString();

    final local = atividade?['local']?.toString() ?? 'Local não definido';

    return ListView(
      padding: const EdgeInsets.all(20),

      children: [
        // Informação inicial
        const Text(
          'QR Code de Presença',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        const Text(
          'Apresenta este código às atletas '
          'para registarem a presença.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70, fontSize: 15),
        ),

        const SizedBox(height: 25),

        // Informação da atividade
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),

          decoration: BoxDecoration(
            color: cartao,
            borderRadius: BorderRadius.circular(18),
          ),

          child: Column(
            children: [
              const Icon(Icons.event_available, color: Colors.white, size: 35),

              const SizedBox(height: 12),

              Text(
                obterTitulo(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                formatarData(),
                style: const TextStyle(color: Colors.white70, fontSize: 15),
              ),

              const SizedBox(height: 6),

              Text(
                '${formatarHora()} · $local',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 15),
              ),
            ],
          ),
        ),

        const SizedBox(height: 30),

        // QR CODE REAL
        Center(
          child: Container(
            padding: const EdgeInsets.all(18),

            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),

            child: QrImageView(
              data: codigo,
              version: QrVersions.auto,
              size: 230,
              backgroundColor: Colors.white,
              errorCorrectionLevel: QrErrorCorrectLevel.M,
            ),
          ),
        ),

        const SizedBox(height: 25),

        // Informação sobre o registo
        Container(
          padding: const EdgeInsets.all(18),

          decoration: BoxDecoration(
            color: cartao,
            borderRadius: BorderRadius.circular(16),
          ),

          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Icon(Icons.info_outline, color: Colors.white, size: 25),

              SizedBox(width: 12),

              Expanded(
                child: Text(
                  'As atletas devem utilizar o leitor '
                  'de QR Code da aplicação TeamPulse. '
                  'O registo de presença fica disponível '
                  '60 minutos antes do início da atividade '
                  'e até ao seu término.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),

        // Botão fechar
        SizedBox(
          width: double.infinity,
          height: 50,

          child: ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
            },

            style: ElevatedButton.styleFrom(
              backgroundColor: vermelho,
              foregroundColor: Colors.white,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),

            child: const Text(
              'Fechar',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // CONSTRUIR ECRÃ
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF200607),

      appBar: AppBar(
        title: const Text('Gerar QR Code'),
        backgroundColor: const Color(0xFF300B0E),
        foregroundColor: Colors.white,
      ),

      body: Container(
        width: double.infinity,
        height: double.infinity,

        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/imagens/FundoApp.png'),
            fit: BoxFit.cover,
          ),
        ),

        child: SafeArea(child: construirConteudo()),
      ),
    );
  }
}
