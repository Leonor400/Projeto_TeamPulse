# =====================================================
# Team Pulse - create.sql
# Cria a base de dados team_pulse: tabelas, chaves e views
# =====================================================

drop database if exists team_pulse;
create database team_pulse character set utf8mb4 collate utf8mb4_unicode_ci;
use team_pulse;

-- Tabelas

# Modalidades desportivas
create table modalidade (
					id_modalidade int not null auto_increment,
					nome varchar(50) not null,		#nome da modalidade (ex.: Futebol)
					primary key (id_modalidade)
);

# Lista fixa dos tipos de atividade
create table tipo_atividade (
					id_tipo_atividade int not null auto_increment,
					nome varchar(20) not null,		#treino, jogo ou torneio
					primary key (id_tipo_atividade)
);

# Lista fixa dos estados de uma atividade
create table estado_atividade (
					id_estado_atividade int not null auto_increment,
					nome varchar(20) not null,		#agendada, alterada, cancelada ou realizada
					primary key (id_estado_atividade)
);

# Lista fixa dos estados de presença
create table estado_presenca (
					id_estado_presenca int not null auto_increment,
					nome varchar(20) not null,		#presente, ausente ou justificada
					primary key (id_estado_presenca)
);

# Campos e pavilhões onde decorrem as atividades
create table local (
					id_local int not null auto_increment,
					nome varchar(100) not null,		#nome do campo ou pavilhão
					morada varchar(200),		#morada do local
					latitude decimal(9,6),		#coordenada GPS
					longitude decimal(9,6),		#coordenada GPS
					primary key (id_local)
);

# Dados de login comuns a treinadores e atletas
create table utilizador (
					id_utilizador int not null auto_increment,
					nome varchar(100) not null,		#nome completo
					email varchar(150) not null,		#email usado no login (único)
					password_hash varchar(255) not null,		#palavra-passe cifrada com bcrypt
					telefone varchar(20),		#contacto telefónico
					data_registo datetime not null,		#data e hora de criação da conta
					primary key (id_utilizador),
					constraint utilizador_uq_email unique (email)
);

# Dados próprios do treinador
create table treinador (
					id_utilizador int not null,		#PK e FK para utilizador (o treinador é um utilizador)
					numero_licenca varchar(30),		#número da licença de treinador
					qualificacao varchar(100),		#grau de qualificação (ex.: UEFA C)
					idade tinyint(3) unsigned,		#idade do treinador
					primary key (id_utilizador)
);

# Dados próprios da atleta
create table atleta (
					id_utilizador int not null,		#PK e FK para utilizador (a atleta é um utilizador)
					data_nascimento date not null,		#data de nascimento
					genero char(1),		#F ou M
					altura_cm smallint,		#altura em centímetros
					peso_kg decimal(5,2),		#peso em quilogramas
					posicao_preferida varchar(30),		#posição em campo (ex.: Médio)
					primary key (id_utilizador)
);

# Equipas do clube
create table equipa (
					id_equipa int not null auto_increment,
					nome varchar(100) not null,		#nome da equipa
					escalao varchar(30) not null,		#escalão (ex.: Sub-19)
					epoca char(9) not null,		#época desportiva (ex.: 2026/2027)
					id_modalidade int not null,		#FK para modalidade
					primary key (id_equipa)
);

# Treinadores de cada equipa (N:M)
create table equipa_treinador (
					id_equipa_treinador int not null auto_increment,
					id_equipa int not null,		#FK para equipa
					id_treinador int not null,		#FK para treinador
					funcao varchar(40) not null,		#função na equipa (ex.: Treinador principal)
					data_inicio date not null,		#data de início de funções
					data_fim date,		#data de saída (NULL = ainda em funções)
					primary key (id_equipa_treinador)
);

# Atletas inscritas em cada equipa (N:M, com histórico)
create table inscricao (
					id_inscricao int not null auto_increment,
					id_equipa int not null,		#FK para equipa
					id_atleta int not null,		#FK para atleta
					data_entrada date not null,		#data de entrada na equipa
					data_saida date,		#data de saída (NULL = inscrição atual)
					numero_camisola tinyint,		#número da camisola
					primary key (id_inscricao)
);

# Códigos de convite para um treinador criar conta
create table convite_treinador (
					id_convite int not null auto_increment,
					id_equipa int not null,		#FK para equipa a que o convite dá acesso
					codigo_hash char(64) not null,		#código de convite cifrado com SHA-256 (único)
					utilizado tinyint(1) not null default 0,		#0 = por usar, 1 = já usado
					validade datetime not null,		#data e hora limite para usar o convite
					primary key (id_convite),
					constraint convite_treinador_uq_codigo unique (codigo_hash)
);

# Treinos, jogos e torneios
create table atividade (
					id_atividade int not null auto_increment,
					id_equipa int not null,		#FK para equipa
					id_tipo_atividade int not null,		#FK para tipo_atividade
					data_hora_inicio datetime not null,		#data e hora de início
					data_hora_fim datetime,		#data e hora de fim
					id_local int not null,		#FK para local
					adversario varchar(100),		#adversário (só nos jogos)
					observacoes varchar(500),		#notas do treinador
					codigo_qr char(12) not null,		#código do QR Code para registar presença (único)
					id_estado_atividade int not null,		#FK para estado_atividade
					em_casa tinyint(1),		#1 = jogo em casa, 0 = fora (só jogos)
					golos_marcados int,		#golos marcados (só jogos)
					golos_sofridos int,		#golos sofridos (só jogos)
					minuto_fim int,		#minuto em que o jogo terminou
					primary key (id_atividade),
					constraint atividade_uq_codigo_qr unique (codigo_qr)
);

# Presença de cada atleta em cada atividade
create table presenca (
					id_presenca int not null auto_increment,
					id_atividade int not null,		#FK para atividade
					id_atleta int not null,		#FK para atleta
					id_estado_presenca int not null,		#FK para estado_presenca
					metodo varchar(10) not null,		#qr ou manual
					data_hora_registo datetime,		#data e hora do registo
					justificacao varchar(255),		#motivo da falta justificada
					primary key (id_presenca),
					constraint presenca_uq_atividade_atleta unique (id_atividade, id_atleta)
);

# Resposta vou / não vou da atleta
create table disponibilidade (
					id_disponibilidade int not null auto_increment,
					id_atividade int not null,		#FK para atividade
					id_atleta int not null,		#FK para atleta
					resposta varchar(10) not null,		#Vou ou Não vou
					motivo varchar(255),		#motivo de não ir
					data_resposta datetime not null,		#data e hora da resposta
					primary key (id_disponibilidade),
					constraint disponibilidade_uq_atividade_atleta unique (id_atividade, id_atleta)
);

# Estatísticas de cada atleta em cada jogo
create table estatistica_jogo (
					id_estatistica int not null auto_increment,
					id_atividade int not null,		#FK para atividade (jogo)
					id_atleta int not null,		#FK para atleta
					minutos_jogados tinyint not null,		#minutos em campo
					golos tinyint not null,		#golos marcados
					assistencias tinyint not null,		#assistências
					cartoes_amarelos tinyint not null,		#cartões amarelos
					cartoes_vermelhos tinyint not null,		#cartões vermelhos
					distancia_km decimal(4,2),		#distância percorrida (km)
					velocidade_max_kmh decimal(4,1),		#velocidade máxima (km/h)
					primary key (id_estatistica),
					constraint estatistica_jogo_uq_atividade_atleta unique (id_atividade, id_atleta)
);

# Convocadas e titulares de cada jogo
create table alinhamento_jogo (
					id_alinhamento int not null auto_increment,
					id_atividade int not null,		#FK para atividade (jogo)
					id_atleta int not null,		#FK para atleta convocada
					titular tinyint(1) not null default 0,		#1 = titular, 0 = suplente
					primary key (id_alinhamento),
					constraint alinhamento_jogo_uq_atividade_atleta unique (id_atividade, id_atleta)
);

# Golos, cartões e substituições registados durante o jogo
create table acontecimento_jogo (
					id_acontecimento int not null auto_increment,
					id_atividade int not null,		#FK para atividade (jogo)
					id_atleta int not null,		#FK para atleta do acontecimento
					tipo enum('Golo','Assistência','Cartão amarelo','Cartão vermelho','Substituição') not null,		#Golo, Assistência, Cartão amarelo, Cartão vermelho ou Substituição
					minuto int not null,		#minuto do jogo
					descricao varchar(500),		#descrição livre
					id_atleta_entra int,		#FK para atleta que entra (só substituições)
					primary key (id_acontecimento)
);

# Formulários pré e pós atividade
create table formulario (
					id_formulario int not null auto_increment,
					id_atividade int not null,		#FK para atividade
					id_treinador int not null,		#FK para treinador que criou
					titulo varchar(100) not null,		#título do formulário
					descricao varchar(500),		#texto de apresentação
					data_criacao datetime not null,		#data e hora de criação
					data_limite datetime,		#prazo para responder
					tipo_formulario enum('Pre','Pos'),		#Pre (antes) ou Pos (depois da atividade)
					primary key (id_formulario)
);

# Perguntas de cada formulário
create table pergunta (
					id_pergunta int not null auto_increment,
					id_formulario int not null,		#FK para formulario
					ordem tinyint not null,		#ordem da pergunta no formulário
					texto varchar(255) not null,		#texto da pergunta
					tipo_resposta varchar(10) not null,		#sim_nao, escolha, multipla, escala ou texto
					chave varchar(50),		#nome interno usado pela app
					obrigatoria tinyint(1) not null default 1,		#1 = obrigatória, 0 = opcional
					valor_minimo tinyint,		#mínimo da escala
					valor_maximo tinyint,		#máximo da escala
					opcoes json,		#opções de escolha (lista JSON)
					condicao json,		#condição para mostrar a pergunta (JSON)
					primary key (id_pergunta)
);

# Respostas das atletas às perguntas
create table resposta (
					id_resposta int not null auto_increment,
					id_pergunta int not null,		#FK para pergunta
					id_atleta int not null,		#FK para atleta
					valor_numero tinyint,		#resposta numérica (escala)
					valor_texto varchar(1000),		#resposta em texto ou opção escolhida
					data_submissao datetime not null,		#data e hora de envio
					primary key (id_resposta),
					constraint resposta_uq_pergunta_atleta unique (id_pergunta, id_atleta)
);

# Avisos do treinador para a equipa
create table aviso (
					id_aviso int not null auto_increment,
					id_equipa int not null,		#FK para equipa
					id_treinador int not null,		#FK para treinador que publicou
					titulo varchar(100) not null,		#título do aviso
					mensagem varchar(1000) not null,		#texto do aviso
					fixado char(1) not null,		#S = fixado no topo, N = normal
					data_publicacao datetime not null,		#data e hora de publicação
					primary key (id_aviso)
);


-- Foreign Keys

alter table treinador
add constraint treinador_fk_utilizador
foreign key (id_utilizador) references utilizador(id_utilizador)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table atleta
add constraint atleta_fk_utilizador
foreign key (id_utilizador) references utilizador(id_utilizador)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table equipa
add constraint equipa_fk_modalidade
foreign key (id_modalidade) references modalidade(id_modalidade)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table equipa_treinador
add constraint equipa_treinador_fk_equipa
foreign key (id_equipa) references equipa(id_equipa)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table equipa_treinador
add constraint equipa_treinador_fk_treinador
foreign key (id_treinador) references treinador(id_utilizador)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table inscricao
add constraint inscricao_fk_atleta
foreign key (id_atleta) references atleta(id_utilizador)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table inscricao
add constraint inscricao_fk_equipa
foreign key (id_equipa) references equipa(id_equipa)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table convite_treinador
add constraint convite_treinador_fk_equipa
foreign key (id_equipa) references equipa(id_equipa)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table atividade
add constraint atividade_fk_equipa
foreign key (id_equipa) references equipa(id_equipa)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table atividade
add constraint atividade_fk_estado_atividade
foreign key (id_estado_atividade) references estado_atividade(id_estado_atividade)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table atividade
add constraint atividade_fk_local
foreign key (id_local) references local(id_local)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table atividade
add constraint atividade_fk_tipo_atividade
foreign key (id_tipo_atividade) references tipo_atividade(id_tipo_atividade)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table presenca
add constraint presenca_fk_atividade
foreign key (id_atividade) references atividade(id_atividade)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table presenca
add constraint presenca_fk_atleta
foreign key (id_atleta) references atleta(id_utilizador)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table presenca
add constraint presenca_fk_estado_presenca
foreign key (id_estado_presenca) references estado_presenca(id_estado_presenca)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table disponibilidade
add constraint disponibilidade_fk_atividade
foreign key (id_atividade) references atividade(id_atividade)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table disponibilidade
add constraint disponibilidade_fk_atleta
foreign key (id_atleta) references atleta(id_utilizador)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table estatistica_jogo
add constraint estatistica_jogo_fk_atividade
foreign key (id_atividade) references atividade(id_atividade)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table estatistica_jogo
add constraint estatistica_jogo_fk_atleta
foreign key (id_atleta) references atleta(id_utilizador)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table alinhamento_jogo
add constraint alinhamento_jogo_fk_atividade
foreign key (id_atividade) references atividade(id_atividade)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table alinhamento_jogo
add constraint alinhamento_jogo_fk_atleta
foreign key (id_atleta) references atleta(id_utilizador)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table acontecimento_jogo
add constraint acontecimento_jogo_fk_atividade
foreign key (id_atividade) references atividade(id_atividade)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table acontecimento_jogo
add constraint acontecimento_jogo_fk_atleta
foreign key (id_atleta) references atleta(id_utilizador)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table acontecimento_jogo
add constraint acontecimento_jogo_fk_atleta_entra
foreign key (id_atleta_entra) references atleta(id_utilizador)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table formulario
add constraint formulario_fk_atividade
foreign key (id_atividade) references atividade(id_atividade)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table formulario
add constraint formulario_fk_treinador
foreign key (id_treinador) references treinador(id_utilizador)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table pergunta
add constraint pergunta_fk_formulario
foreign key (id_formulario) references formulario(id_formulario)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table resposta
add constraint resposta_fk_atleta
foreign key (id_atleta) references atleta(id_utilizador)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table resposta
add constraint resposta_fk_pergunta
foreign key (id_pergunta) references pergunta(id_pergunta)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table aviso
add constraint aviso_fk_equipa
foreign key (id_equipa) references equipa(id_equipa)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table aviso
add constraint aviso_fk_treinador
foreign key (id_treinador) references treinador(id_utilizador)
ON DELETE NO ACTION ON UPDATE NO ACTION;

-- Views

# Plantel atual: atletas com inscrição ativa, equipa, número e idade
create view v_plantel_atual as
select	u.id_utilizador as id_atleta, u.nome as atleta, e.nome as equipa, e.escalao,
		i.numero_camisola, a.posicao_preferida,
		timestampdiff(year, a.data_nascimento, now()) as idade
from	atleta a
inner join utilizador u on u.id_utilizador = a.id_utilizador
inner join inscricao i on i.id_atleta = a.id_utilizador
inner join equipa e on e.id_equipa = i.id_equipa
where	i.data_saida is null;

# Resultados dos jogos já realizados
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

# Assiduidade de cada atleta (todas as atividades com registo de presença)
create view v_assiduidade_atleta as
select	u.id_utilizador as id_atleta, u.nome as atleta,
		count(*) as registos,
		sum(case when p.id_estado_presenca = 1 then 1 else 0 end) as presencas,
		sum(case when p.id_estado_presenca = 2 then 1 else 0 end) as faltas,
		sum(case when p.id_estado_presenca = 3 then 1 else 0 end) as justificadas
from	presenca p
inner join utilizador u on u.id_utilizador = p.id_atleta
group by u.id_utilizador, u.nome;

# Estatísticas acumuladas de cada atleta nos jogos
create view v_estatisticas_atleta as
select	u.id_utilizador as id_atleta, u.nome as atleta,
		count(*) as jogos, sum(s.minutos_jogados) as minutos,
		sum(s.golos) as golos, sum(s.assistencias) as assistencias,
		sum(s.cartoes_amarelos) as amarelos, sum(s.cartoes_vermelhos) as vermelhos
from	estatistica_jogo s
inner join utilizador u on u.id_utilizador = s.id_atleta
group by u.id_utilizador, u.nome;
