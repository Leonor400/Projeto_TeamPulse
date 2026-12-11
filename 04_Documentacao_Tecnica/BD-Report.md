<div class="capa">

# BD Report

## Team Pulse

Base de dados da aplicação móvel Team Pulse

Universidade Europeia · IADE — Faculdade de Design, Tecnologia e Comunicação

Licenciatura em Engenharia Informática · Bases de Dados · 2026/2027

Docente: Miguel Boavida

Grupo g02: Isabella Almeida · José Almeida · Leonor Almeida

Dezembro de 2026

</div>

## Índice

1. Descrição e pressupostos
2. Modelo Entidade-Relação
3. Dicionário de dados
4. Scripts de criação (create e populate)
5. Guia de dados
6. Pesquisas relevantes e views

## 1. Descrição e pressupostos

A base de dados **team_pulse** guarda todos os dados da aplicação móvel Team Pulse, uma aplicação para treinadores e atletas de uma equipa de futebol feminino (caso de estudo: CF Benfica, Sub-19 Femininos). A aplicação Flutter comunica com um servidor Node.js (API REST), e é o servidor que lê e escreve nesta base de dados. A base de dados é relacional e foi desenvolvida em **MySQL**.

A base de dados permite:

- gerir os utilizadores (treinadores e atletas) e o login;
- gerir equipas, plantéis (inscrições) e equipas técnicas;
- planear treinos e jogos e registar presenças (manualmente ou por QR Code);
- registar a disponibilidade das atletas (vou / não vou);
- gerir o jogo em tempo real: titulares, golos, cartões, substituições e resultado;
- guardar estatísticas individuais por jogo;
- criar formulários pré e pós atividade e guardar as respostas das atletas;
- publicar avisos para a equipa.

**Pressupostos:**

- Treinador e atleta são utilizadores: os dados de login (nome, email, palavra-passe) estão em `utilizador`; os dados próprios de cada perfil estão em `treinador` e `atleta`, que usam a mesma chave (`id_utilizador`).
- O email é único. A palavra-passe nunca é guardada em texto: guarda-se apenas o hash bcrypt (`password_hash`).
- Uma atleta pode passar por várias equipas ao longo do tempo (`inscricao`, com data de entrada e de saída). A inscrição atual é a que tem `data_saida` a NULL.
- Uma equipa pode ter vários treinadores e um treinador várias equipas (`equipa_treinador`, com a função de cada um).
- Treinos, jogos e torneios estão na mesma tabela `atividade`, distinguidos por `tipo_atividade`. Os campos do jogo (adversário, casa/fora, golos, minuto final) ficam a NULL nos treinos.
- Os estados (de atividade e de presença) e os tipos de atividade são listas fixas guardadas em tabelas próprias.
- Cada atividade tem um `codigo_qr` único. A atleta lê o QR Code e o servidor encontra a atividade por esse código.
- Cada atleta só tem um registo de presença, uma disponibilidade, uma linha de estatísticas e uma linha de alinhamento por atividade (restrições `unique`). Cada atleta responde uma só vez a cada pergunta.
- Um treinador só cria conta com um código de convite válido (`convite_treinador`). O código é guardado cifrado (SHA-256) e só pode ser usado uma vez.
- Todos os dados de teste são fictícios (RGPD): emails do domínio `teampulse.test` e palavras-passe de teste.

A base de dados tem **22 tabelas**, **31 chaves estrangeiras**, **8 restrições de valor único** e **4 views**.

## 2. Modelo Entidade-Relação

![Modelo Entidade-Relação do Team Pulse](modelo-er(final).png)

O traço indica o lado «um» da relação e o pé de galinha o lado «muitos». As relações N:M foram resolvidas com tabelas intermédias: `equipa_treinador` (equipa–treinador), `inscricao` (equipa–atleta) e `presenca`, `disponibilidade`, `estatistica_jogo`, `alinhamento_jogo` (atividade–atleta). `resposta` liga a atleta às perguntas dos formulários. `treinador` e `atleta` são especializações de `utilizador`.

## 3. Dicionário de dados

Legenda: **PK** chave primária · **FK** chave estrangeira · **UQ** valor único · **NN** obrigatório (not null).

### modalidade

Modalidades desportivas.

| Coluna | Tipo | Chave | NN | Descrição |
|---|---|---|---|---|
| id_modalidade | int | PK | Sim | identificador (auto_increment) |
| nome | varchar(50) |  | Sim | nome da modalidade (ex.: Futebol) |

### tipo_atividade

Lista fixa dos tipos de atividade.

| Coluna | Tipo | Chave | NN | Descrição |
|---|---|---|---|---|
| id_tipo_atividade | int | PK | Sim | identificador (auto_increment) |
| nome | varchar(20) |  | Sim | treino, jogo ou torneio |

### estado_atividade

Lista fixa dos estados de uma atividade.

| Coluna | Tipo | Chave | NN | Descrição |
|---|---|---|---|---|
| id_estado_atividade | int | PK | Sim | identificador (auto_increment) |
| nome | varchar(20) |  | Sim | agendada, alterada, cancelada ou realizada |

### estado_presenca

Lista fixa dos estados de presença.

| Coluna | Tipo | Chave | NN | Descrição |
|---|---|---|---|---|
| id_estado_presenca | int | PK | Sim | identificador (auto_increment) |
| nome | varchar(20) |  | Sim | presente, ausente ou justificada |

### local

Campos e pavilhões onde decorrem as atividades.

| Coluna | Tipo | Chave | NN | Descrição |
|---|---|---|---|---|
| id_local | int | PK | Sim | identificador (auto_increment) |
| nome | varchar(100) |  | Sim | nome do campo ou pavilhão |
| morada | varchar(200) |  |  | morada do local |
| latitude | decimal(9,6) |  |  | coordenada GPS |
| longitude | decimal(9,6) |  |  | coordenada GPS |

### utilizador

Dados de login comuns a treinadores e atletas.

| Coluna | Tipo | Chave | NN | Descrição |
|---|---|---|---|---|
| id_utilizador | int | PK | Sim | identificador (auto_increment) |
| nome | varchar(100) |  | Sim | nome completo |
| email | varchar(150) | UQ | Sim | email usado no login (único) |
| password_hash | varchar(255) |  | Sim | palavra-passe cifrada com bcrypt |
| telefone | varchar(20) |  |  | contacto telefónico |
| data_registo | datetime |  | Sim | data e hora de criação da conta |

### treinador

Dados próprios do treinador.

| Coluna | Tipo | Chave | NN | Descrição |
|---|---|---|---|---|
| id_utilizador | int | PK · FK → utilizador(id_utilizador) | Sim | PK e FK para utilizador (o treinador é um utilizador) |
| numero_licenca | varchar(30) |  |  | número da licença de treinador |
| qualificacao | varchar(100) |  |  | grau de qualificação (ex.: UEFA C) |
| idade | tinyint(3) unsigned |  |  | idade do treinador |

### atleta

Dados próprios da atleta.

| Coluna | Tipo | Chave | NN | Descrição |
|---|---|---|---|---|
| id_utilizador | int | PK · FK → utilizador(id_utilizador) | Sim | PK e FK para utilizador (a atleta é um utilizador) |
| data_nascimento | date |  | Sim | data de nascimento |
| genero | char(1) |  |  | F ou M |
| altura_cm | smallint(6) |  |  | altura em centímetros |
| peso_kg | decimal(5,2) |  |  | peso em quilogramas |
| posicao_preferida | varchar(30) |  |  | posição em campo (ex.: Médio) |

### equipa

Equipas do clube.

| Coluna | Tipo | Chave | NN | Descrição |
|---|---|---|---|---|
| id_equipa | int | PK | Sim | identificador (auto_increment) |
| nome | varchar(100) |  | Sim | nome da equipa |
| escalao | varchar(30) |  | Sim | escalão (ex.: Sub-19) |
| epoca | char(9) |  | Sim | época desportiva (ex.: 2026/2027) |
| id_modalidade | int | FK → modalidade(id_modalidade) | Sim | FK para modalidade |

### equipa_treinador

Treinadores de cada equipa (N:M).

| Coluna | Tipo | Chave | NN | Descrição |
|---|---|---|---|---|
| id_equipa_treinador | int | PK | Sim | identificador (auto_increment) |
| id_equipa | int | FK → equipa(id_equipa) | Sim | FK para equipa |
| id_treinador | int | FK → treinador(id_utilizador) | Sim | FK para treinador |
| funcao | varchar(40) |  | Sim | função na equipa (ex.: Treinador principal) |
| data_inicio | date |  | Sim | data de início de funções |
| data_fim | date |  |  | data de saída (NULL = ainda em funções) |

### inscricao

Atletas inscritas em cada equipa (N:M, com histórico).

| Coluna | Tipo | Chave | NN | Descrição |
|---|---|---|---|---|
| id_inscricao | int | PK | Sim | identificador (auto_increment) |
| id_equipa | int | FK → equipa(id_equipa) | Sim | FK para equipa |
| id_atleta | int | FK → atleta(id_utilizador) | Sim | FK para atleta |
| data_entrada | date |  | Sim | data de entrada na equipa |
| data_saida | date |  |  | data de saída (NULL = inscrição atual) |
| numero_camisola | tinyint |  |  | número da camisola |

### convite_treinador

Códigos de convite para um treinador criar conta.

| Coluna | Tipo | Chave | NN | Descrição |
|---|---|---|---|---|
| id_convite | int | PK | Sim | identificador (auto_increment) |
| id_equipa | int | FK → equipa(id_equipa) | Sim | FK para equipa a que o convite dá acesso |
| codigo_hash | char(64) | UQ | Sim | código de convite cifrado com SHA-256 (único) |
| utilizado | tinyint(1) |  | Sim | 0 = por usar, 1 = já usado (por omissão 0) |
| validade | datetime |  | Sim | data e hora limite para usar o convite |

### atividade

Treinos, jogos e torneios.

| Coluna | Tipo | Chave | NN | Descrição |
|---|---|---|---|---|
| id_atividade | int | PK | Sim | identificador (auto_increment) |
| id_equipa | int | FK → equipa(id_equipa) | Sim | FK para equipa |
| id_tipo_atividade | int | FK → tipo_atividade(id_tipo_atividade) | Sim | FK para tipo_atividade |
| data_hora_inicio | datetime |  | Sim | data e hora de início |
| data_hora_fim | datetime |  |  | data e hora de fim |
| id_local | int | FK → local(id_local) | Sim | FK para local |
| adversario | varchar(100) |  |  | adversário (só nos jogos) |
| observacoes | varchar(500) |  |  | notas do treinador |
| codigo_qr | char(12) | UQ | Sim | código do QR Code para registar presença (único) |
| id_estado_atividade | int | FK → estado_atividade(id_estado_atividade) | Sim | FK para estado_atividade |
| em_casa | tinyint(1) |  |  | 1 = jogo em casa, 0 = fora (só jogos) |
| golos_marcados | int |  |  | golos marcados (só jogos) |
| golos_sofridos | int |  |  | golos sofridos (só jogos) |
| minuto_fim | int |  |  | minuto em que o jogo terminou |

### presenca

Presença de cada atleta em cada atividade.

| Coluna | Tipo | Chave | NN | Descrição |
|---|---|---|---|---|
| id_presenca | int | PK | Sim | identificador (auto_increment) |
| id_atividade | int | FK → atividade(id_atividade) · UQ | Sim | FK para atividade |
| id_atleta | int | FK → atleta(id_utilizador) · UQ | Sim | FK para atleta |
| id_estado_presenca | int | FK → estado_presenca(id_estado_presenca) | Sim | FK para estado_presenca |
| metodo | varchar(10) |  | Sim | qr ou manual |
| data_hora_registo | datetime |  |  | data e hora do registo |
| justificacao | varchar(255) |  |  | motivo da falta justificada |

### disponibilidade

Resposta vou / não vou da atleta.

| Coluna | Tipo | Chave | NN | Descrição |
|---|---|---|---|---|
| id_disponibilidade | int | PK | Sim | identificador (auto_increment) |
| id_atividade | int | FK → atividade(id_atividade) · UQ | Sim | FK para atividade |
| id_atleta | int | FK → atleta(id_utilizador) · UQ | Sim | FK para atleta |
| resposta | varchar(10) |  | Sim | Vou ou Não vou |
| motivo | varchar(255) |  |  | motivo de não ir |
| data_resposta | datetime |  | Sim | data e hora da resposta |

### estatistica_jogo

Estatísticas de cada atleta em cada jogo.

| Coluna | Tipo | Chave | NN | Descrição |
|---|---|---|---|---|
| id_estatistica | int | PK | Sim | identificador (auto_increment) |
| id_atividade | int | FK → atividade(id_atividade) · UQ | Sim | FK para atividade (jogo) |
| id_atleta | int | FK → atleta(id_utilizador) · UQ | Sim | FK para atleta |
| minutos_jogados | tinyint |  | Sim | minutos em campo |
| golos | tinyint |  | Sim | golos marcados |
| assistencias | tinyint |  | Sim | assistências |
| cartoes_amarelos | tinyint |  | Sim | cartões amarelos |
| cartoes_vermelhos | tinyint |  | Sim | cartões vermelhos |
| distancia_km | decimal(4,2) |  |  | distância percorrida (km) |
| velocidade_max_kmh | decimal(4,1) |  |  | velocidade máxima (km/h) |

### alinhamento_jogo

Convocadas e titulares de cada jogo.

| Coluna | Tipo | Chave | NN | Descrição |
|---|---|---|---|---|
| id_alinhamento | int | PK | Sim | identificador (auto_increment) |
| id_atividade | int | FK → atividade(id_atividade) · UQ | Sim | FK para atividade (jogo) |
| id_atleta | int | FK → atleta(id_utilizador) · UQ | Sim | FK para atleta convocada |
| titular | tinyint(1) |  | Sim | 1 = titular, 0 = suplente (por omissão 0) |

### acontecimento_jogo

Golos, cartões e substituições registados durante o jogo.

| Coluna | Tipo | Chave | NN | Descrição |
|---|---|---|---|---|
| id_acontecimento | int | PK | Sim | identificador (auto_increment) |
| id_atividade | int | FK → atividade(id_atividade) | Sim | FK para atividade (jogo) |
| id_atleta | int | FK → atleta(id_utilizador) | Sim | FK para atleta do acontecimento |
| tipo | enum('Golo','Assistência','Cartão amarelo','Cartão vermelho','Substituição') |  | Sim | Golo, Assistência, Cartão amarelo, Cartão vermelho ou Substituição |
| minuto | int |  | Sim | minuto do jogo |
| descricao | varchar(500) |  |  | descrição livre |
| id_atleta_entra | int | FK → atleta(id_utilizador) |  | FK para atleta que entra (só substituições) |

### formulario

Formulários pré e pós atividade.

| Coluna | Tipo | Chave | NN | Descrição |
|---|---|---|---|---|
| id_formulario | int | PK | Sim | identificador (auto_increment) |
| id_atividade | int | FK → atividade(id_atividade) | Sim | FK para atividade |
| id_treinador | int | FK → treinador(id_utilizador) | Sim | FK para treinador que criou |
| titulo | varchar(100) |  | Sim | título do formulário |
| descricao | varchar(500) |  |  | texto de apresentação |
| data_criacao | datetime |  | Sim | data e hora de criação |
| data_limite | datetime |  |  | prazo para responder |
| tipo_formulario | enum('Pre','Pos') |  |  | Pre (antes) ou Pos (depois da atividade) |

### pergunta

Perguntas de cada formulário.

| Coluna | Tipo | Chave | NN | Descrição |
|---|---|---|---|---|
| id_pergunta | int | PK | Sim | identificador (auto_increment) |
| id_formulario | int | FK → formulario(id_formulario) | Sim | FK para formulario |
| ordem | tinyint |  | Sim | ordem da pergunta no formulário |
| texto | varchar(255) |  | Sim | texto da pergunta |
| tipo_resposta | varchar(10) |  | Sim | sim_nao, escolha, multipla, escala ou texto |
| chave | varchar(50) |  |  | nome interno usado pela app |
| obrigatoria | tinyint(1) |  | Sim | 1 = obrigatória, 0 = opcional (por omissão 1) |
| valor_minimo | tinyint |  |  | mínimo da escala |
| valor_maximo | tinyint |  |  | máximo da escala |
| opcoes | json |  |  | opções de escolha (lista JSON) |
| condicao | json |  |  | condição para mostrar a pergunta (JSON) |

### resposta

Respostas das atletas às perguntas.

| Coluna | Tipo | Chave | NN | Descrição |
|---|---|---|---|---|
| id_resposta | int | PK | Sim | identificador (auto_increment) |
| id_pergunta | int | FK → pergunta(id_pergunta) · UQ | Sim | FK para pergunta |
| id_atleta | int | FK → atleta(id_utilizador) · UQ | Sim | FK para atleta |
| valor_numero | tinyint |  |  | resposta numérica (escala) |
| valor_texto | varchar(1000) |  |  | resposta em texto ou opção escolhida |
| data_submissao | datetime |  | Sim | data e hora de envio |

### aviso

Avisos do treinador para a equipa.

| Coluna | Tipo | Chave | NN | Descrição |
|---|---|---|---|---|
| id_aviso | int | PK | Sim | identificador (auto_increment) |
| id_equipa | int | FK → equipa(id_equipa) | Sim | FK para equipa |
| id_treinador | int | FK → treinador(id_utilizador) | Sim | FK para treinador que publicou |
| titulo | varchar(100) |  | Sim | título do aviso |
| mensagem | varchar(1000) |  | Sim | texto do aviso |
| fixado | char(1) |  | Sim | S = fixado no topo, N = normal |
| data_publicacao | datetime |  | Sim | data e hora de publicação |

## 4. Scripts de criação (create e populate)

A base de dados é criada apenas por scripts SQL (sem IDE visual), que estão no GitHub em `05_Artefactos/Base_Dados`:

| Ficheiro | Conteúdo |
|---|---|
| `create.sql` | Apaga e cria a base de dados `team_pulse`, cria as 22 tabelas (com chave primária e restrições `unique`), depois as chaves estrangeiras com `alter table … add constraint … foreign key` e, no fim, as 4 views. |
| `populate.sql` | Insere os dados de teste, tabela a tabela, pela ordem das dependências (primeiro as listas fixas e os utilizadores, depois equipas, atividades e o resto). Um `insert` por linha, com a lista de colunas e datas com `str_to_date`. |
| `queries.sql` | 26 pesquisas organizadas por tipo: simples, funções de linha, funções de grupo, junção de tabelas, subconsultas e pesquisas sobre as views. |

Exemplo do estilo usado no `create.sql`:

```sql
create table inscricao (
	id_inscricao int not null auto_increment,
	id_equipa int not null,		#FK para equipa
	id_atleta int not null,		#FK para atleta
	data_entrada date not null,	#data de entrada na equipa
	data_saida date,		#data de saída (NULL = inscrição atual)
	numero_camisola tinyint,	#número da camisola
	primary key (id_inscricao)
);

alter table inscricao
add constraint inscricao_fk_equipa
foreign key (id_equipa) references equipa(id_equipa)
ON DELETE NO ACTION ON UPDATE NO ACTION;
```

Exemplo do `populate.sql`:

```sql
insert into inscricao (id_inscricao, id_equipa, id_atleta, data_entrada, data_saida, numero_camisola) values (1, 2, 5, str_to_date('2026.09.01','%Y.%m.%d'), null, 99);
```

**Como instalar (MySQL / MAMP):**

1. Arrancar o MySQL (no MAMP: *Start*).
2. Correr o `create.sql` e depois o `populate.sql` (por exemplo no MySQL Workbench: *File → Open SQL Script* → executar).
3. Confirmar com `select count(*) from atleta;` (resultado: 27).
4. No servidor Node.js, o ficheiro `.env` tem de ter `DB_NAME=team_pulse`.

## 5. Guia de dados

A base de dados exemplo simula a época 2026/2027 da equipa **CF Benfica Sub-19 Femininos** (id_equipa 2), entre 1 de setembro e 19 de dezembro de 2026. Todos os dados são fictícios.

| Tabela | Registos | O que contém |
|---|---|---|
| modalidade | 1 | Futebol |
| tipo_atividade | 3 | 1 treino, 2 jogo, 3 torneio |
| estado_atividade | 4 | 1 agendada, 2 alterada, 3 cancelada, 4 realizada |
| estado_presenca | 3 | 1 presente, 2 ausente, 3 justificada |
| local | 8 | campos do clube e dos adversários |
| utilizador | 31 | 4 treinadores (ids 1–4) e 27 atletas (ids 5–31) |
| treinador | 4 | treinador principal, adjunto, treinador de guarda-redes e preparador físico |
| atleta | 27 | 27 atletas nascidas entre 2007 e 2010 |
| equipa | 1 | CF Benfica Sub-19 Femininos, época 2026/2027 |
| equipa_treinador | 4 | os 4 treinadores da equipa |
| inscricao | 27 | plantel atual (27 atletas com número de camisola) |
| convite_treinador | 1 | 1 convite por usar, válido até 31/07/2027 |
| atividade | 62 | 51 treinos realizados, 8 jogos realizados e 3 jogos agendados |
| presenca | 1377 | presenças dos 51 treinos (presentes, faltas e faltas justificadas) |
| disponibilidade | 54 | respostas vou / não vou aos 3 jogos agendados |
| estatistica_jogo | 127 | minutos, golos, assistências e cartões de cada atleta nos jogos |
| alinhamento_jogo | 160 | convocadas e titulares dos jogos realizados |
| acontecimento_jogo | 53 | golos, assistências, cartões e substituições dos jogos |
| formulario | 1 | formulário pré-jogo do jogo com o FC Porto |
| pergunta | 12 | 12 perguntas (sim/não, escolha, escala 1–5, múltipla, texto) |
| resposta | 0 | vazia: é preenchida pela aplicação quando as atletas respondem |
| aviso | 4 | avisos da equipa técnica (2 fixados no topo) |

**Contas de teste** (a palavra-passe de teste das restantes contas é a mesma das atletas):

| Perfil | Email | Palavra-passe |
|---|---|---|
| Treinador principal | ruben.reboredo@teampulse.test | 123 |
| Preparador físico | rodrigo.canhoto@teampulse.test | TeamPulse#2026 |
| Atleta | matilde.duarte@teampulse.test | TeamPulse#2026 |
| Atleta | mariana.chibante@teampulse.test | TeamPulse2026! |

**Código de convite de treinador** (ecrã «Criar conta»): `f3c1ddbe7d43155db782e19b6756738d`

**Exemplos de dados:**

*Jogos da época*

| Data | Adversário | Campo | Resultado | Estado |
|---|---|---|---|---|
| 19/09/2026 | SL Benfica | Fora | 0-6 | realizada |
| 27/09/2026 | Vitória SC | Casa | 0-1 | realizada |
| 18/10/2026 | SC Braga | Fora | 0-4 | realizada |
| 25/10/2026 | Clube de Albergaria | Casa | 2-1 | realizada |
| 01/11/2026 | SC Rio Tinto | Fora | 1-0 | realizada |
| 07/11/2026 | FC Famalicão | Casa | 2-2 | realizada |
| 14/11/2026 | Racing Power FC | Fora | 0-1 | realizada |
| 28/11/2026 | Torreense | Casa | 0-0 | realizada |
| 05/12/2026 | FC Porto | Casa | --- | agendada |
| 13/12/2026 | Marítimo | Fora | --- | agendada |
| 19/12/2026 | Sporting | Casa | --- | agendada |

*Plantel (primeiras 8 atletas por número)*

| Nº | Atleta | Posição | Idade |
|---|---|---|---|
| 1 | Ines Pereira | Guarda-redes | 17 |
| 2 | Carolina Morais | Defesa | 19 |
| 3 | Mariana Chibante | Defesa | 18 |
| 4 | Matilde Silva | Defesa | 17 |
| 5 | Constança Rodrigues | Defesa | 17 |
| 6 | Sofia Espanhol | Defesa | 17 |
| 7 | Sofia Barreiro | Avançado | 19 |
| 8 | Mafalda Jota | Médio | 18 |

## 6. Pesquisas relevantes e views

### 6.1 Views

As views ficam criadas no fim do `create.sql` e simplificam as pesquisas mais usadas.

| View | O que mostra |
|---|---|
| `v_plantel_atual` | Atletas com inscrição ativa, equipa, número, posição e idade |
| `v_resultados_jogos` | Jogos realizados com resultado (V/E/D), casa/fora e local |
| `v_assiduidade_atleta` | Por atleta: registos, presenças, faltas e faltas justificadas |
| `v_estatisticas_atleta` | Por atleta: jogos, minutos, golos, assistências e cartões |

Exemplo (`v_resultados_jogos`):

```sql
create view v_resultados_jogos as
select	at.id_atividade, at.id_equipa, at.data_hora_inicio, at.adversario,
		case when at.em_casa = 1 then 'Casa' else 'Fora' end as campo,
		at.golos_marcados, at.golos_sofridos,
		case when at.golos_marcados > at.golos_sofridos then 'V'
			 when at.golos_marcados = at.golos_sofridos then 'E'
			 else 'D' end as resultado,
		l.nome as local
from	atividade at
inner join local l on l.id_local = at.id_local
where	at.id_tipo_atividade = 2
and		at.id_estado_atividade = 4
and		at.golos_marcados is not null;
```

### 6.2 Pesquisas do queries.sql

| # | Tipo | Pesquisa |
|---|---|---|
| Q01 | Pesquisas simples | Jogos agendados a partir de hoje |
| Q02 | Pesquisas simples | Treinos de outubro de 2026 que têm observações do treinador |
| Q03 | Pesquisas simples | Locais sem coordenadas GPS registadas |
| Q04 | Pesquisas simples | Atletas cujo nome começa por M ou termina em a, ordenadas |
| Q05 | Funções de linha | Idade de cada atleta e escalão etário |
| Q06 | Funções de linha | Calendário legível das atividades de dezembro (dia, hora e tipo) |
| Q07 | Funções de linha | Ficha curta de cada atleta (nome, número e posição numa só coluna) |
| Q08 | Funções de linha | Resultado de cada jogo realizado escrito por extenso |
| Q09 | Funções de grupo | Número de atividades por tipo e estado |
| Q10 | Funções de grupo | Golos marcados, sofridos e média por jogo da equipa |
| Q11 | Funções de grupo | Atletas com mais de 3 faltas (ausentes ou justificadas) |
| Q12 | Funções de grupo | Acontecimentos registados por tipo |
| Q13 | Funções de grupo | Respostas "Vou" e "Não vou" por jogo agendado |
| Q14 | Junção de tabelas | Treinadores de cada equipa com a função |
| Q15 | Junção de tabelas | Titulares de cada jogo realizado |
| Q16 | Junção de tabelas | Substituições: quem saiu, quem entrou e em que minuto |
| Q17 | Junção de tabelas | Faltas justificadas com motivo, atividade e local |
| Q18 | Junção de tabelas | Perguntas do formulário pré-jogo com o jogo a que pertence |
| Q19 | Subconsultas | Atletas que marcaram golos acima da média de golos por atleta |
| Q20 | Subconsultas | Atletas do plantel que nunca foram titulares |
| Q21 | Subconsultas | Jogo com mais golos marcados |
| Q22 | Subconsultas | Atletas que ainda não responderam à disponibilidade do próximo jogo |
| Q23 | Pesquisas com views | Classificação de marcadoras e assistências |
| Q24 | Pesquisas com views | Percentagem de assiduidade de cada atleta (piores primeiro) |
| Q25 | Pesquisas com views | Vitórias, empates e derrotas |
| Q26 | Pesquisas com views | Plantel atual por posição |

Exemplos de resultado (base de dados exemplo):

*Q11 Atletas com mais de 3 faltas*

| Atleta | Faltas |
|---|---|
| Catarina Lameira | 8 |
| Íris Araújo | 7 |
| Leonor José | 7 |
| Mariana Pinto | 7 |
| Mafalda Jota | 7 |

*Q25 Vitórias, empates e derrotas*

| Resultado | Jogos |
|---|---|
| D | 4 |
| E | 2 |
| V | 2 |
