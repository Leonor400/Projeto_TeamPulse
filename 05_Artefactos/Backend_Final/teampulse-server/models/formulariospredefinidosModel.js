// ==========================================
// FORMULÁRIOS PREDEFINIDOS DO TEAMPULSE
// ==========================================

const motivosAusencia = [
    'Seniores',
    'Seleção',
    'Doença',
    'Lesão (Tratamento no Clube)',
    'Lesão (Não Vou)',
    'Não Convocada',
    'Outra'
];

const sintomas = [
    'Sem sintomas',
    'Lesionada',
    'Doente',
    'Febre',
    'Dificuldades respiratórias',
    'Fraqueza',
    'Formigueiro',
    'Dor de cabeça',
    'Diarreia',
    'Prisão de ventre',
    'Pernas pesadas',
    'Dificuldade de concentração',
    'Náusea',
    'Desejo de doces'
];

// ==========================================
// CONDIÇÕES DAS PERGUNTAS
// ==========================================

const participa = {
    vaiParticipar: true
};

const naoParticipa = {
    vaiParticipar: false
};

const temLesao = {
    contraiuLesao: true
};

// ==========================================
// FORMULÁRIO PRÉ-ATIVIDADE
// ==========================================

function obterFormularioPre(tipoAtividade) {

    const jogo = tipoAtividade === 'Jogo';

    return {
        titulo: jogo
            ? 'Formulário Pré-Jogo'
            : 'Formulário Pré-Treino',

        descricao: 'Como te sentes hoje?',

        tipo_formulario: 'Pre',

        perguntas: [
            {
                ordem: 1,
                texto: jogo
                    ? 'Vens Jogar?'
                    : 'Vens Treinar?',
                chave: 'vaiParticipar',
                tipo_resposta: 'sim_nao',
                obrigatoria: 1
            },

            {
                ordem: 2,
                texto: 'Motivo para não participar',
                chave: 'motivoAusencia',
                tipo_resposta: 'escolha',
                obrigatoria: 1,
                opcoes: motivosAusencia,
                condicao: naoParticipa
            },

            {
                ordem: 3,
                texto: 'Qualidade do Sono',
                chave: 'qualidadeSono',
                tipo_resposta: 'escala',
                obrigatoria: 1,
                valor_minimo: 1,
                valor_maximo: 5,
                condicao: participa
            },

            {
                ordem: 4,
                texto: 'Nível de Stress',
                chave: 'nivelStress',
                tipo_resposta: 'escala',
                obrigatoria: 1,
                valor_minimo: 1,
                valor_maximo: 5,
                condicao: participa
            },

            {
                ordem: 5,
                texto: 'Cansaço',
                chave: 'cansaco',
                tipo_resposta: 'escala',
                obrigatoria: 1,
                valor_minimo: 1,
                valor_maximo: 5,
                condicao: participa
            },

            {
                ordem: 6,
                texto: 'Dores Musculares',
                chave: 'doresMusculares',
                tipo_resposta: 'escala',
                obrigatoria: 1,
                valor_minimo: 1,
                valor_maximo: 5,
                condicao: participa
            },

            {
                ordem: 7,
                texto: 'Urina',
                chave: 'corUrina',
                tipo_resposta: 'escala',
                obrigatoria: 1,
                valor_minimo: 0,
                valor_maximo: 6,
                condicao: participa
            },

            {
                ordem: 8,
                texto: 'Fase do Ciclo Menstrual',
                chave: 'faseCiclo',
                tipo_resposta: 'escolha',
                obrigatoria: 1,
                opcoes: [1, 2, 3, 4],
                condicao: participa
            },

            {
                ordem: 9,
                texto: 'Indica se tens alguma perda de sangue',
                chave: 'perdaSangue',
                tipo_resposta: 'escala',
                obrigatoria: 1,
                valor_minimo: 0,
                valor_maximo: 4,
                condicao: participa
            },

            {
                ordem: 10,
                texto: 'Sintomas',
                chave: 'sintomas',
                tipo_resposta: 'multipla',
                obrigatoria: 0,
                opcoes: sintomas,
                condicao: participa
            },

            {
                ordem: 11,
                texto: 'Nível de Prontidão para o Treino/Jogo',
                chave: 'nivelProntidao',
                tipo_resposta: 'escala',
                obrigatoria: 1,
                valor_minimo: 1,
                valor_maximo: 5,
                condicao: participa
            },

            {
                ordem: 12,
                texto: 'Outros Comentários',
                chave: 'comentarios',
                tipo_resposta: 'texto',
                obrigatoria: 0,
                condicao: participa
            }
        ]
    };
}

// ==========================================
// FORMULÁRIO PÓS-ATIVIDADE
// ==========================================

function obterFormularioPos(tipoAtividade) {

    const jogo = tipoAtividade === 'Jogo';

    return {
        titulo: jogo
            ? 'Formulário Pós-Jogo'
            : 'Formulário Pós-Treino',

        descricao: jogo
            ? 'Como correu o jogo?'
            : 'Como correu o treino?',

        tipo_formulario: 'Pos',

        perguntas: [
            {
                ordem: 1,
                texto: jogo
                    ? 'Gostaste do Jogo?'
                    : 'Gostaste do Treino?',
                chave: 'gostouTreino',
                tipo_resposta: 'escala',
                obrigatoria: 1,
                valor_minimo: 1,
                valor_maximo: 5
            },

            {
                ordem: 2,
                texto: 'Como foi o teu Desempenho?',
                chave: 'desempenho',
                tipo_resposta: 'escala',
                obrigatoria: 1,
                valor_minimo: 1,
                valor_maximo: 5
            },

            {
                ordem: 3,
                texto: 'Justifica a nota do teu Desempenho',
                chave: 'justificacaoDesempenho',
                tipo_resposta: 'texto',
                obrigatoria: 1
            },

            {
                ordem: 4,
                texto: 'Perceção de Esforço',
                chave: 'percecaoEsforco',
                tipo_resposta: 'escala',
                obrigatoria: 1,
                valor_minimo: 1,
                valor_maximo: 10
            },

            {
                ordem: 5,
                texto: 'Contraíste alguma lesão?',
                chave: 'contraiuLesao',
                tipo_resposta: 'sim_nao',
                obrigatoria: 1
            },

            {
                ordem: 6,
                texto: 'Descreve a lesão',
                chave: 'descricaoLesao',
                tipo_resposta: 'texto',
                obrigatoria: 1,
                condicao: temLesao
            }
        ]
    };
}

// ==========================================
// OBTER FORMULÁRIO PREDEFINIDO
// ==========================================

function obterFormularioPredefinido(
    tipoFormulario,
    tipoAtividade
) {

    if (!['Treino', 'Jogo'].includes(tipoAtividade)) {
        throw new Error('Tipo de atividade inválido.');
    }

    if (tipoFormulario === 'Pre') {
        return obterFormularioPre(tipoAtividade);
    }

    if (tipoFormulario === 'Pos') {
        return obterFormularioPos(tipoAtividade);
    }

    throw new Error('Tipo de formulário inválido.');
}

// ==========================================
// EXPORTAR FUNÇÕES
// ==========================================

module.exports = {
    obterFormularioPredefinido,
    obterFormularioPre,
    obterFormularioPos
};