
var express = require("express");
var router = express.Router();

var jogosModel = require("../models/jogosModel");

const {
    verificarToken,
    verificarTreinador
} = require("../middleware/authMiddleware");

// Proteger todas as rotas
router.use(verificarToken);
router.use(verificarTreinador);

// Verificar se o treinador pertence aos Sub-19
router.use(async function (req, res, next) {
    try {
        const autorizado =
            await jogosModel.treinadorTemAcesso(
                req.utilizador.id
            );

        if (!autorizado) {
            return res.status(403).json({
                mensagem: "Não tens acesso a esta equipa."
            });
        }

        next();

    } catch (erro) {
        console.error("Erro ao verificar acesso:", erro);

        return res.status(500).json({
            mensagem: "Erro ao verificar permissões."
        });
    }
});

// Consultar os jogos
router.get("/", async function (req, res) {
    try {
        const jogos = await jogosModel.getJogos();

        return res.status(200).json(jogos);

    } catch (erro) {
        console.error("Erro ao consultar jogos:", erro);

        return res.status(500).json({
            mensagem: "Erro ao consultar os jogos."
        });
    }
});

// Consultar os locais
router.get("/locais", async function (req, res) {
    try {
        const locais = await jogosModel.getLocais();

        return res.status(200).json(locais);

    } catch (erro) {
        console.error("Erro ao consultar locais:", erro);

        return res.status(500).json({
            mensagem: "Erro ao consultar os locais."
        });
    }
});

// Consultar as atletas
router.get("/atletas", async function (req, res) {
    try {
        const atletas = await jogosModel.getAtletas();

        return res.status(200).json(atletas);

    } catch (erro) {
        console.error("Erro ao consultar atletas:", erro);

        return res.status(500).json({
            mensagem: "Erro ao consultar as atletas."
        });
    }
});

// Adicionar um novo jogo
router.post("/", async function (req, res) {
    try {
        const {
            adversario,
            dataHoraInicio,
            idLocal,
            emCasa
        } = req.body || {};

        if (
            typeof adversario !== "string" ||
            adversario.trim().length === 0 ||
            adversario.trim().length > 100
        ) {
            return res.status(400).json({
                mensagem: "Indica um adversário válido."
            });
        }

        const formatoData =
            /^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$/;

        if (
            typeof dataHoraInicio !== "string" ||
            !formatoData.test(dataHoraInicio)
        ) {
            return res.status(400).json({
                mensagem: "Indica uma data e hora válidas."
            });
        }

        const dataValidacao = new Date(
            dataHoraInicio.replace(" ", "T") + "Z"
        );

        if (
            Number.isNaN(dataValidacao.getTime()) ||
            dataValidacao.toISOString().slice(0, 19)
                .replace("T", " ") !== dataHoraInicio ||
            Number(dataHoraInicio.slice(0, 4)) < 1000
        ) {
            return res.status(400).json({
                mensagem: "A data ou a hora é inválida."
            });
        }

        if (
            !Number.isInteger(idLocal) ||
            idLocal <= 0
        ) {
            return res.status(400).json({
                mensagem: "Seleciona um local válido."
            });
        }

        if (typeof emCasa !== "boolean") {
            return res.status(400).json({
                mensagem: "Indica se o jogo é em casa ou fora."
            });
        }

        const existe = await jogosModel.localExiste(idLocal);

        if (!existe) {
            return res.status(404).json({
                mensagem: "O local selecionado não existe."
            });
        }

        const idJogo = await jogosModel.adicionarJogo({
            adversario: adversario.trim(),
            dataHoraInicio,
            idLocal,
            emCasa
        });

        return res.status(201).json({
            mensagem: "Jogo adicionado com sucesso.",
            id: idJogo
        });

    } catch (erro) {
        console.error("Erro ao adicionar jogo:", erro);

        return res.status(500).json({
            mensagem: "Erro ao adicionar o jogo."
        });
    }
});

// Validar identificadores
function idValido(id) {
    return Number.isSafeInteger(id) && id > 0;
}

// ==========================================
// ALINHAMENTO INICIAL
// ==========================================

// Consultar as atletas inscritas na data do jogo
router.get("/:idJogo/atletas", async function (req, res) {
    try {
        const idJogo = Number(req.params.idJogo);

        if (!idValido(idJogo)) {
            return res.status(400).json({
                mensagem: "Identificador do jogo inválido."
            });
        }

        const jogo = await jogosModel.getJogoPorId(idJogo);

        if (!jogo) {
            return res.status(404).json({
                mensagem: "Jogo não encontrado."
            });
        }

        const atletas =
            await jogosModel.getAtletasDoJogo(idJogo);

        return res.status(200).json(atletas);

    } catch (erro) {
        console.error(
            "Erro ao consultar atletas do jogo:",
            erro
        );

        return res.status(500).json({
            mensagem: "Erro ao consultar as atletas do jogo."
        });
    }
});

// Consultar o alinhamento inicial
router.get("/:idJogo/alinhamento", async function (req, res) {
    try {
        const idJogo = Number(req.params.idJogo);

        if (!idValido(idJogo)) {
            return res.status(400).json({
                mensagem: "Identificador do jogo inválido."
            });
        }

        const jogo = await jogosModel.getJogoPorId(idJogo);

        if (!jogo) {
            return res.status(404).json({
                mensagem: "Jogo não encontrado."
            });
        }

        const alinhamento =
            await jogosModel.getAlinhamento(idJogo);

        return res.status(200).json(alinhamento);

    } catch (erro) {
        console.error(
            "Erro ao consultar alinhamento:",
            erro
        );

        return res.status(500).json({
            mensagem: "Erro ao consultar o alinhamento."
        });
    }
});

// Guardar ou corrigir o alinhamento inicial
router.put("/:idJogo/alinhamento", async function (req, res) {
    try {
        const idJogo = Number(req.params.idJogo);

        const { titulares } = req.body || {};

        // Validar o identificador do jogo
        if (!idValido(idJogo)) {
            return res.status(400).json({
                mensagem: "Identificador do jogo inválido."
            });
        }

        // Verificar se o jogo existe
        const jogo = await jogosModel.getJogoPorId(idJogo);

        if (!jogo) {
            return res.status(404).json({
                mensagem: "Jogo não encontrado."
            });
        }

        // Validar a lista de titulares
        if (!Array.isArray(titulares)) {
            return res.status(400).json({
                mensagem: "Indica uma lista de titulares."
            });
        }

        // Permitir entre 1 e 11 titulares
        if (
            titulares.length === 0 ||
            titulares.length > 11
        ) {
            return res.status(400).json({
                mensagem: "Seleciona entre 1 e 11 titulares."
            });
        }

        // Validar os identificadores das atletas
        if (titulares.some(id => !idValido(id))) {
            return res.status(400).json({
                mensagem: "Existem identificadores de atletas inválidos."
            });
        }

        // Impedir atletas duplicadas
        if (new Set(titulares).size !== titulares.length) {
            return res.status(400).json({
                mensagem: "O alinhamento contém atletas duplicadas."
            });
        }

        // Consultar as atletas inscritas na data do jogo
        const atletas =
            await jogosModel.getAtletasDoJogo(idJogo);

        const idsValidos = new Set(
            atletas.map(
                atleta => Number(atleta.id_atleta)
            )
        );

        // Verificar se todas as titulares pertencem à equipa
        for (const idAtleta of titulares) {
            if (!idsValidos.has(idAtleta)) {
                return res.status(400).json({
                    mensagem:
                        "Uma das atletas não pertencia à equipa na data do jogo."
                });
            }
        }

        // Guardar o alinhamento através de uma transação
        const resultado =
            await jogosModel.guardarAlinhamento(
                idJogo,
                titulares
            );

        return res.status(200).json({
            mensagem: "Alinhamento guardado com sucesso.",
            idJogo: resultado.idJogo,
            totalAtletas: resultado.totalAtletas,
            totalTitulares: resultado.totalTitulares
        });

    } catch (erro) {
        console.error(
            "Erro ao guardar alinhamento:",
            erro
        );

        return res.status(500).json({
            mensagem: "Erro ao guardar o alinhamento."
        });
    }
});

// ==========================================
// ACONTECIMENTOS DO JOGO
// ==========================================

// Validar os dados de um acontecimento
// Utilizado na criação e na edição
async function validarAcontecimento(idJogo, jogo, dados) {

    const {
        idAtleta,
        tipo,
        minuto,
        descricao,
        idAtletaEntra
    } = dados;

    const tiposValidos = [
        "Golo",
        "Assistência",
        "Cartão amarelo",
        "Cartão vermelho",
        "Substituição"
    ];

    if (!tiposValidos.includes(tipo)) {
        return "Tipo de acontecimento inválido.";
    }

    if (!idValido(idAtleta)) {
        return "Seleciona uma atleta válida.";
    }

    if (
        !Number.isInteger(minuto) ||
        minuto < 0 ||
        minuto > 130
    ) {
        return "O minuto deve estar entre 0 e 130.";
    }

    if (
        jogo.minuto_fim != null &&
        minuto > jogo.minuto_fim
    ) {
        return "O minuto ultrapassa o fim do jogo.";
    }

    if (
        descricao != null &&
        (
            typeof descricao !== "string" ||
            descricao.trim().length > 500
        )
    ) {
        return "Descrição inválida. Máximo de 500 caracteres.";
    }

    const atletaValida =
        await jogosModel.atletaPertenceAoJogo(
            idAtleta,
            idJogo
        );

    if (!atletaValida) {
        return "A atleta não pertencia à equipa na data do jogo.";
    }

    if (tipo === "Substituição") {

        if (!idValido(idAtletaEntra)) {
            return "Seleciona a atleta que entra.";
        }

        if (idAtleta === idAtletaEntra) {
            return "As duas atletas têm de ser diferentes.";
        }

        const atletaEntraValida =
            await jogosModel.atletaPertenceAoJogo(
                idAtletaEntra,
                idJogo
            );

        if (!atletaEntraValida) {
            return "A atleta que entra não pertencia à equipa na data do jogo.";
        }

    } else if (idAtletaEntra != null) {

        return "A atleta que entra só deve ser indicada numa substituição.";
    }

    return null;
}

// Preparar os dados para guardar no MySQL
function prepararAcontecimento(idJogo, dados) {
    return {
        idJogo,
        idAtleta: dados.idAtleta,
        tipo: dados.tipo,
        minuto: dados.minuto,
        descricao: dados.descricao?.trim() || null,
        idAtletaEntra:
            dados.tipo === "Substituição"
                ? dados.idAtletaEntra
                : null
    };
}

// Consultar os acontecimentos de um jogo
router.get("/:idJogo/acontecimentos", async function (req, res) {
    try {
        const idJogo = Number(req.params.idJogo);

        if (!idValido(idJogo)) {
            return res.status(400).json({
                mensagem: "Identificador do jogo inválido."
            });
        }

        const jogo = await jogosModel.getJogoPorId(idJogo);

        if (!jogo) {
            return res.status(404).json({
                mensagem: "Jogo não encontrado."
            });
        }

        const acontecimentos =
            await jogosModel.getAcontecimentos(idJogo);

        return res.status(200).json(acontecimentos);

    } catch (erro) {
        console.error("Erro ao consultar acontecimentos:", erro);

        return res.status(500).json({
            mensagem: "Erro ao consultar os acontecimentos."
        });
    }
});

// Adicionar um acontecimento
router.post("/:idJogo/acontecimentos", async function (req, res) {
    try {
        const idJogo = Number(req.params.idJogo);
        const dados = req.body || {};

        if (!idValido(idJogo)) {
            return res.status(400).json({
                mensagem: "Identificador do jogo inválido."
            });
        }

        const jogo = await jogosModel.getJogoPorId(idJogo);

        if (!jogo) {
            return res.status(404).json({
                mensagem: "Jogo não encontrado."
            });
        }

        const erroValidacao =
            await validarAcontecimento(idJogo, jogo, dados);

        if (erroValidacao) {
            return res.status(400).json({
                mensagem: erroValidacao
            });
        }

        const idAcontecimento =
            await jogosModel.adicionarAcontecimento(
                prepararAcontecimento(idJogo, dados)
            );

        return res.status(201).json({
            mensagem: "Acontecimento adicionado com sucesso.",
            id: idAcontecimento
        });

    } catch (erro) {
        console.error("Erro ao adicionar acontecimento:", erro);

        return res.status(500).json({
            mensagem: "Erro ao adicionar o acontecimento."
        });
    }
});

// Editar um acontecimento
router.put(
    "/:idJogo/acontecimentos/:idAcontecimento",
    async function (req, res) {
        try {
            const idJogo = Number(req.params.idJogo);

            const idAcontecimento =
                Number(req.params.idAcontecimento);

            const dados = req.body || {};

            if (
                !idValido(idJogo) ||
                !idValido(idAcontecimento)
            ) {
                return res.status(400).json({
                    mensagem: "Identificadores inválidos."
                });
            }

            const jogo =
                await jogosModel.getJogoPorId(idJogo);

            if (!jogo) {
                return res.status(404).json({
                    mensagem: "Jogo não encontrado."
                });
            }

            const acontecimento =
                await jogosModel.getAcontecimentoPorId(
                    idJogo,
                    idAcontecimento
                );

            if (!acontecimento) {
                return res.status(404).json({
                    mensagem: "Acontecimento não encontrado."
                });
            }

            const erroValidacao =
                await validarAcontecimento(
                    idJogo,
                    jogo,
                    dados
                );

            if (erroValidacao) {
                return res.status(400).json({
                    mensagem: erroValidacao
                });
            }

            const atualizado =
                await jogosModel.editarAcontecimento(
                    idJogo,
                    idAcontecimento,
                    prepararAcontecimento(idJogo, dados)
                );

            if (!atualizado) {
                const existente =
                    await jogosModel.getAcontecimentoPorId(
                        idJogo,
                        idAcontecimento
                    );

                if (!existente) {
                    return res.status(404).json({
                        mensagem: "Acontecimento não encontrado."
                    });
                }

                return res.status(200).json({
                    mensagem: "Não foram efetuadas alterações.",
                    id: idAcontecimento
                });
            }

            return res.status(200).json({
                mensagem: "Acontecimento atualizado com sucesso.",
                id: idAcontecimento
            });

        } catch (erro) {
            console.error("Erro ao editar acontecimento:", erro);

            return res.status(500).json({
                mensagem: "Erro ao editar o acontecimento."
            });
        }
    }
);

// Eliminar um acontecimento
router.delete(
    "/:idJogo/acontecimentos/:idAcontecimento",
    async function (req, res) {
        try {
            const idJogo = Number(req.params.idJogo);

            const idAcontecimento =
                Number(req.params.idAcontecimento);

            if (
                !idValido(idJogo) ||
                !idValido(idAcontecimento)
            ) {
                return res.status(400).json({
                    mensagem: "Identificadores inválidos."
                });
            }

            const jogo =
                await jogosModel.getJogoPorId(idJogo);

            if (!jogo) {
                return res.status(404).json({
                    mensagem: "Jogo não encontrado."
                });
            }

            const eliminado =
                await jogosModel.eliminarAcontecimento(
                    idJogo,
                    idAcontecimento
                );

            if (!eliminado) {
                return res.status(404).json({
                    mensagem: "Acontecimento não encontrado."
                });
            }

            return res.status(200).json({
                mensagem: "Acontecimento eliminado com sucesso."
            });

        } catch (erro) {
            console.error("Erro ao eliminar acontecimento:", erro);

            return res.status(500).json({
                mensagem: "Erro ao eliminar o acontecimento."
            });
        }
    }
);

// ==========================================
// RESULTADO E DURAÇÃO DO JOGO
// ==========================================

// Consultar o resultado e a duração
router.get("/:idJogo/resultado", async function (req, res) {
    try {
        const idJogo = Number(req.params.idJogo);

        // Validar o identificador do jogo
        if (!idValido(idJogo)) {
            return res.status(400).json({
                mensagem: "Identificador do jogo inválido."
            });
        }

        // Consultar o resultado guardado
        const resultado =
            await jogosModel.getResultadoJogo(idJogo);

        // Verificar se o jogo existe
        if (!resultado) {
            return res.status(404).json({
                mensagem: "Jogo não encontrado."
            });
        }

        return res.status(200).json(resultado);

    } catch (erro) {
        console.error(
            "Erro ao consultar resultado:",
            erro
        );

        return res.status(500).json({
            mensagem: "Erro ao consultar o resultado do jogo."
        });
    }
});

// Guardar ou corrigir o resultado e a duração
router.put("/:idJogo/resultado", async function (req, res) {
    try {
        const idJogo = Number(req.params.idJogo);

        const {
            golosMarcados,
            golosSofridos,
            minutoFim
        } = req.body || {};

        // Validar o identificador do jogo
        if (!idValido(idJogo)) {
            return res.status(400).json({
                mensagem: "Identificador do jogo inválido."
            });
        }

        // Validar os golos marcados
        if (
            !Number.isInteger(golosMarcados) ||
            golosMarcados < 0 ||
            golosMarcados > 2147483647
        ) {
            return res.status(400).json({
                mensagem:
                    "Indica um número válido de golos marcados."
            });
        }

        // Validar os golos sofridos
        if (
            !Number.isInteger(golosSofridos) ||
            golosSofridos < 0 ||
            golosSofridos > 2147483647
        ) {
            return res.status(400).json({
                mensagem:
                    "Indica um número válido de golos sofridos."
            });
        }

        // Validar a duração do jogo
        if (
            !Number.isInteger(minutoFim) ||
            minutoFim < 1 ||
            minutoFim > 130
        ) {
            return res.status(400).json({
                mensagem:
                    "A duração do jogo deve estar entre 1 e 130 minutos."
            });
        }

        // Verificar se o jogo existe
        const jogo =
            await jogosModel.getJogoPorId(idJogo);

        if (!jogo) {
            return res.status(404).json({
                mensagem: "Jogo não encontrado."
            });
        }

        // Guardar ou corrigir o resultado
        // através de uma transação
        const resultado =
            await jogosModel.guardarResultadoJogo(
                idJogo,
                {
                    golosMarcados,
                    golosSofridos,
                    minutoFim
                }
            );

        return res.status(200).json({
            mensagem: "Resultado guardado com sucesso.",
            ...resultado
        });

    } catch (erro) {

        // Devolver os erros de validação do modelo
        if (
            erro.status === 400 ||
            erro.status === 404
        ) {
            return res.status(erro.status).json({
                mensagem: erro.message
            });
        }

        console.error(
            "Erro ao guardar resultado:",
            erro
        );

        return res.status(500).json({
            mensagem: "Erro ao guardar o resultado do jogo."
        });
    }
});

// Exportar as rotas
module.exports = router;
