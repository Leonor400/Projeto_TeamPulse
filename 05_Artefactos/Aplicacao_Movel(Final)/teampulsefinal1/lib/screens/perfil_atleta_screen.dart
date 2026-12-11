import 'package:flutter/material.dart';

import '../models/atleta.dart';
import '../services/sessao_service.dart';
import 'login_screen.dart';

class PerfilAtletaScreen extends StatefulWidget {
  final Atleta atleta;

  const PerfilAtletaScreen({super.key, required this.atleta});

  @override
  State<PerfilAtletaScreen> createState() => _PerfilAtletaScreenState();
}

class _PerfilAtletaScreenState extends State<PerfilAtletaScreen> {
  static const Color cartao = Color(0xFF702126);
  static const Color cartaoSecundario = Color(0xFF54262A);
  static const Color vermelho = Color(0xFFF20D35);

  bool notificacaoAtiva = true;

  // Obter as iniciais da atleta
  String obterIniciais(String nome) {
    final partes = nome.trim().split(RegExp(r'\s+'));

    if (nome.trim().isEmpty) return 'A';

    if (partes.length == 1) {
      return partes.first[0].toUpperCase();
    }

    return '${partes.first[0]}${partes.last[0]}'.toUpperCase();
  }

  // Confirmar o fim da sessão
  Future<void> confirmarTerminarSessao() async {
    final terminar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cartao,
          title: const Text(
            'Terminar sessão?',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Tens a certeza de que queres terminar a sessão?',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Cancelar',
                style: TextStyle(color: Colors.white),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Terminar sessão',
                style: TextStyle(color: vermelho),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted || terminar != true) return;

    SessaoService.terminarSessao();

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const LoginScreen(perfil: 'Atleta'),
      ),
      (route) => false,
    );
  }

  // Título das secções
  Widget tituloSecao(String titulo) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        titulo,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.white70,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  // Cartão de identificação da atleta
  Widget cartaoConta() {
    final atleta = widget.atleta;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cartao,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 58,
                height: 58,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: vermelho,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Text(
                  obterIniciais(atleta.nome),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      atleta.nome,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      'N.º ${atleta.numero} · ${atleta.posicao}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'Sub-19',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                atleta.disponivel ? '● Disponível' : '● Indisponível',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: atleta.disponivel
                      ? Colors.greenAccent
                      : Colors.orangeAccent,
                ),
              ),

              const Text(
                'Época 26/27',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white70,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Cartão da equipa
  Widget cartaoEquipa() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
      decoration: BoxDecoration(
        color: cartaoSecundario,
        borderRadius: BorderRadius.circular(13),
      ),
      child: const Row(
        children: [
          Icon(Icons.shield_outlined, color: vermelho, size: 26),

          SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'EQUIPA',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white60,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 4),

                Text(
                  'Sub-19 FF',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Informação individual
  Widget etiquetaDado(String titulo, String valor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.white70,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 5),

        Text(
          valor,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // Cartão dos dados pessoais
  Widget cartaoDados() {
    final atleta = widget.atleta;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cartao,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          etiquetaDado('IDADE', '${atleta.idade} anos'),

          const SizedBox(height: 17),

          etiquetaDado('POSIÇÃO', atleta.posicao),

          const SizedBox(height: 17),

          etiquetaDado('PÉ DOMINANTE', atleta.peDominante),
        ],
      ),
    );
  }

  // Cartão das preferências
  Widget cartaoPreferencias() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: cartao,
        borderRadius: BorderRadius.circular(14),
      ),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        activeThumbColor: vermelho,
        activeTrackColor: Colors.white,
        inactiveThumbColor: Colors.white70,
        inactiveTrackColor: Colors.white24,

        title: const Text(
          'Notificações',
          style: TextStyle(
            fontSize: 14,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: const Text(
          'Avisos da equipa e alterações',
          style: TextStyle(fontSize: 11, color: Colors.white70),
        ),

        value: notificacaoAtiva,

        onChanged: (valor) {
          setState(() {
            notificacaoAtiva = valor;
          });
        },
      ),
    );
  }

  // Botão para terminar sessão
  Widget botaoTerminarSessao() {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: OutlinedButton(
        onPressed: confirmarTerminarSessao,
        style: OutlinedButton.styleFrom(
          foregroundColor: vermelho,
          side: const BorderSide(color: vermelho),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text(
          'Terminar Sessão',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CONTA PESSOAL',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.white70,
              letterSpacing: 1.1,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            'Perfil',
            style: TextStyle(
              fontSize: 29,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 20),

          cartaoConta(),

          const SizedBox(height: 12),

          cartaoEquipa(),

          const SizedBox(height: 24),

          tituloSecao('DADOS PESSOAIS'),

          cartaoDados(),

          const SizedBox(height: 24),

          tituloSecao('PREFERÊNCIAS'),

          cartaoPreferencias(),

          const SizedBox(height: 20),

          botaoTerminarSessao(),

          const SizedBox(height: 18),

          const Center(
            child: Text(
              'TeamPulse • versão 1.0',
              style: TextStyle(color: Colors.white54, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}
