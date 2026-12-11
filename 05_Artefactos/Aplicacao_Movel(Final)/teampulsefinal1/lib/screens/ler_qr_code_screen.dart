import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../services/presencas_service.dart';

class LerQrCodeScreen extends StatefulWidget {
  final String nomeAtleta;
  final String numeroCamisola;
  final String descricaoTreino;

  const LerQrCodeScreen({
    super.key,
    this.nomeAtleta = 'Atleta',
    this.numeroCamisola = '—',
    this.descricaoTreino = 'Próximo treino',
  });

  @override
  State<LerQrCodeScreen> createState() => _LerQrCodeScreenState();
}

class _LerQrCodeScreenState extends State<LerQrCodeScreen> {
  final MobileScannerController scannerController = MobileScannerController();

  bool aProcessar = false;

  // ==========================================
  // PROCESSAR QR CODE E REGISTAR PRESENÇA
  // ==========================================

  Future<void> processarCodigo(String codigo) async {
    if (aProcessar || codigo.trim().isEmpty) return;

    setState(() => aProcessar = true);

    bool sucesso = false;
    String mensagem = '';

    try {
      await scannerController.stop();

      if (!mounted) return;

      final resposta = await PresencasService.registarPresenca(codigo);

      sucesso = true;

      mensagem =
          resposta['mensagem']?.toString() ?? 'Presença registada com sucesso.';
    } catch (erro) {
      mensagem = erro.toString().replaceFirst('Exception: ', '');
    }

    if (!mounted) return;

    // Apresentar resultado do registo
    await showDialog<void>(
      context: context,
      barrierDismissible: false,

      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF702126),

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

        title: Column(
          children: [
            Icon(
              sucesso ? Icons.check_circle_outline : Icons.error_outline,

              color: sucesso ? Colors.greenAccent : Colors.orangeAccent,

              size: 60,
            ),

            const SizedBox(height: 15),

            Text(
              sucesso ? 'Presença registada' : 'Não foi possível registar',

              textAlign: TextAlign.center,

              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),

        content: Text(
          mensagem,

          textAlign: TextAlign.center,

          style: const TextStyle(color: Colors.white70, fontSize: 16),
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),

            child: Text(
              sucesso ? 'Concluir' : 'Tentar novamente',

              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (!mounted) return;

    // Se a presença foi registada,
    // regressar ao ecrã anterior.
    if (sucesso) {
      Navigator.pop(context, true);
      return;
    }

    // Se ocorreu um erro, reiniciar a câmara.
    try {
      await scannerController.start();
    } catch (erro) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível reiniciar a câmara.')),
      );
    }

    if (!mounted) return;

    setState(() => aProcessar = false);
  }

  // ==========================================
  // LIBERTAR CONTROLADOR DA CÂMARA
  // ==========================================

  @override
  void dispose() {
    scannerController.dispose();
    super.dispose();
  }

  // ==========================================
  // CONSTRUIR ECRÃ
  // ==========================================

  @override
  Widget build(BuildContext context) {
    const cartao = Color(0xFF702126);
    const vermelho = Color(0xFFE50922);

    return Scaffold(
      backgroundColor: const Color(0xFF200607),

      appBar: AppBar(
        title: const Text('Registo de Presença'),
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

        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),

            children: [
              const Text(
                'Lê o QR Code do treinador',

                style: TextStyle(color: Colors.white, fontSize: 16),
              ),

              const SizedBox(height: 18),

              // ==================================
              // LEITOR QR CODE
              // ==================================
              Container(
                height: 320,
                clipBehavior: Clip.antiAlias,

                decoration: BoxDecoration(
                  color: cartao,
                  borderRadius: BorderRadius.circular(22),
                ),

                child: Stack(
                  alignment: Alignment.center,

                  children: [
                    MobileScanner(
                      controller: scannerController,

                      onDetect: (capture) {
                        if (capture.barcodes.isEmpty) return;

                        final codigo = capture.barcodes.first.rawValue;

                        if (codigo != null) {
                          processarCodigo(codigo);
                        }
                      },
                    ),

                    IgnorePointer(
                      child: Container(
                        width: 215,
                        height: 215,

                        decoration: BoxDecoration(
                          border: Border.all(color: vermelho, width: 3),

                          borderRadius: BorderRadius.circular(20),
                        ),

                        child: const Center(
                          child: Icon(
                            Icons.qr_code_scanner,
                            color: Colors.white70,
                            size: 56,
                          ),
                        ),
                      ),
                    ),

                    const Positioned(
                      bottom: 15,

                      child: Text(
                        'Aponta a câmara para o QR Code',

                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ==================================
              // INFORMAÇÃO DA ATLETA
              // ==================================
              Container(
                padding: const EdgeInsets.all(18),

                decoration: BoxDecoration(
                  color: cartao,
                  borderRadius: BorderRadius.circular(16),
                ),

                child: Row(
                  children: [
                    const Icon(Icons.person_outline, color: vermelho, size: 34),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Text(
                            '${widget.nomeAtleta} · #${widget.numeroCamisola}',

                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            widget.descricaoTreino,

                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ==================================
              // INFORMAÇÃO SOBRE O REGISTO
              // ==================================
              const Text(
                'Aponta a câmara para o QR Code apresentado '
                'pelo treinador. A tua presença será registada '
                'automaticamente após a validação do código.',

                style: TextStyle(color: Colors.white70, fontSize: 13),

                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
