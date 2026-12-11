import 'package:flutter/material.dart';

import '../controllers/equipa_controller.dart';
import '../controllers/jogo_controller.dart';
import '../controllers/acontecimento_controller.dart';

import 'equipa_screen.dart';

class AtletaEquipaScreen extends StatefulWidget {
  const AtletaEquipaScreen({super.key});

  @override
  State<AtletaEquipaScreen> createState() => _AtletaEquipaScreenState();
}

class _AtletaEquipaScreenState extends State<AtletaEquipaScreen> {
  final Equipacontroller equipaController = Equipacontroller();

  final JogoController jogoController = JogoController();

  final AcontecimentoController acontecimentoController =
      AcontecimentoController();

  @override
  void dispose() {
    equipaController.dispose();
    jogoController.dispose();
    acontecimentoController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return EquipasScreen(
      equipaController: equipaController,
      jogoController: jogoController,
      acontecimentoController: acontecimentoController,
      modoAtleta: true,
    );
  }
}
