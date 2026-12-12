# Team Pulse — Relatório Final

**Gestão desportiva para treinadores e atletas**

Projeto Multidisciplinar · 2026/2027 · 3.º semestre
Universidade Europeia · IADE – Faculdade de Design, Tecnologia e Comunicação · Engenharia Informática

| Elemento | Número |
|---|---|
| Isabella Almeida | 20251497 |
| Leonor José | 20251351 |
| José Almeida | 20250810 |

Repositório GitHub: https://github.com/Leonor400/Projeto_TeamPulse

Versão PDF: [g02-relatorio-final.pdf](g02-relatorio-final.pdf)

---

## 1. Distribuição de tarefas

Contributo de cada elemento do grupo para cada tarefa principal, em percentagem. Cada tarefa soma 100%.

| Tarefa | Isabella Almeida | Leonor José | José Almeida |
|---|:---:|:---:|:---:|
| 1. Planeamento | 33,33 % | 33,34 % | 33,33 % |
| 2. UX/UI e Figma | 40 % | 30 % | 30 % |
| 3. Base de Dados | 30 % | 30 % | 40 % |
| 4. Backend (Node.js e REST) | 30 % | 30 % | 40 % |
| 5. Aplicação Flutter | 25 % | 40 % | 35 % |
| 6. Funcionalidades | 30 % | 40 % | 30 % |
| 7. Testes | 40 % | 30 % | 30 % |
| 8. Documentação e apresentações | 30 % | 35 % | 35 % |

## 2. Descrição da aplicação e do problema

Durante a época desportiva, os treinadores e atletas precisam de consultar e partilhar informações sobre os treinos, jogos, condições do atleta e presenças.

Muitas vezes, estas informações encontram-se dispersas por diferentes meios, como grupos de WhatsApp, folhas de cálculo ou outros registos, o que dificulta a organização, a consulta e a transmissão de informação entre os diferentes elementos da equipa.

O Team Pulse centraliza esta informação numa aplicação móvel destinada à gestão e acompanhamento de equipas de diferentes modalidades desportivas. A aplicação permite gerir atividades, acompanhar presenças, consultar calendários e estatísticas e recolher informação dos atletas através de formulários.

## 3. Objetivos e motivação

Os objetivos do Team Pulse são: reunir numa só aplicação o calendário, as presenças, os formulários, as estatísticas e os avisos da equipa; registar presenças de forma rápida através de QR Code; dar ao treinador acesso imediato às respostas e ao estado das atletas; e registar o jogo em tempo real (titulares, golos, cartões e substituições).

A ideia surgiu da necessidade de simplificar o acompanhamento diário de uma equipa e de reduzir a dispersão de informação por diferentes ferramentas.

## 4. Público-alvo

O Team Pulse destina-se a clubes e equipas que pretendam organizar melhor a sua atividade. Tem dois perfis de utilizador: o treinador, que gere e acompanha a equipa, e a atleta, que usa a aplicação para saber o que vai acontecer e para comunicar com a equipa técnica. Estes perfis foram estudados nas personas Rui Matos (treinador) e Inês Carvalho (atleta), criadas na unidade curricular de Interfaces e Usabilidade.

## 5. Pesquisa de mercado

| Aplicação | Principais funcionalidades | Comparação com Team Pulse |
|---|---|---|
| TeamSnap | Calendários, disponibilidade, comunicação, estatísticas e gestão da equipa | Partilha várias funcionalidades previstas para a nossa aplicação, principalmente calendário, estatísticas e acompanhamento da equipa |
| Spond | Eventos, treinos e jogos, presenças, notificações e comunicação | Aproxima-se da nossa aplicação na organização de atividades e acompanhamento das presenças |

## 6. Solução implementada

### 6.1 Descrição

O Team Pulse é composto por uma aplicação móvel em Flutter, ligada a um servidor Node.js através de serviços REST e a uma base de dados MySQL. Cada perfil (treinador ou atleta) tem permissões próprias e o código está organizado por camadas: ecrãs, serviços e modelos na aplicação; rotas, modelos e autenticação no servidor.

### 6.2 Enquadramento nas unidades curriculares

| Unidade Curricular | Contributo para o Team Pulse |
|---|---|
| Projeto de Desenvolvimento Móvel | Coordenação do projeto, análise, planeamento, documentação, acompanhamento das entregas e integração dos contributos das restantes unidades curriculares. |
| Programação de Dispositivos Móveis | Desenvolvimento da aplicação em Flutter/Dart, desenvolvimento do servidor em Node.js, comunicação REST, integração com a base de dados e utilização de Git. |
| Redes e Comunicação de Dados | Aplicação do modelo cliente-servidor e apoio à comunicação entre a aplicação móvel e o backend através de serviços REST. |
| Bases de Dados | Modelação e desenvolvimento da base de dados relacional em MySQL e criação de dados de exemplo para simular os contextos de utilização. |
| Interfaces e Usabilidade | Pesquisa e modelação dos utilizadores, desenho das interfaces e mockups, aplicação de princípios de usabilidade e avaliação da interface. |
| Matemática Discreta | Implementação de pelo menos um método numérico lecionado na UC e aplicação de conceitos de estatística, enquadrados nos dados do projeto quando definidos. |

### 6.3 Requisitos técnicos finais

- Aplicação móvel em Flutter/Dart (Android), com dois perfis: treinador e atleta.
- Servidor Node.js com Express a disponibilizar uma API REST (respostas em JSON).
- Base de dados relacional MySQL com 22 tabelas, 31 chaves estrangeiras e 4 views.
- Autenticação com email e palavra-passe: palavra-passe cifrada com bcrypt e sessão com token JWT.
- Acesso por perfil: cada rota do servidor verifica se o pedido vem de um treinador ou de uma atleta.
- Registo de presença por QR Code (gerar no telemóvel do treinador, ler no telemóvel da atleta).
- Consultas SQL com parâmetros (?) para evitar SQL injection; dados de ligação guardados no ficheiro .env, fora do GitHub.
- Dados de teste fictícios (RGPD) e código no GitHub.

### 6.4 Arquitetura

A arquitetura segue um modelo cliente-servidor. A aplicação Flutter é o cliente e comunica por HTTP com o servidor Node.js (Express), que disponibiliza os serviços REST e acede à base de dados MySQL.

| Camada | Componente | Responsabilidade |
|---|---|---|
| Apresentação | Flutter / Dart | Interfaces, interação com treinador/atleta e apresentação dos dados. |
| Lógica/serviços | Node.js / REST | Processamento dos pedidos, regras da aplicação e acesso aos dados. |
| Persistência | MySQL | Armazenamento relacional dos dados do sistema. |

### 6.5 Tecnologias

Tecnologias usadas e para que serve cada uma.

| Área | Tecnologia / ferramenta |
|---|---|
| Aplicação móvel | Flutter + Dart |
| Backend | Node.js |
| Comunicação | REST |
| Base de dados | MySQL |
| Arquitetura | MVC + REST |
| Versionamento e documentação | Git / GitHub |
| Gestão do projeto | GitHub Projects |
| Design e prototipagem | Figma |

Bibliotecas usadas na versão final. Aplicação: http (pedidos ao servidor), mobile_scanner (ler o QR Code) e qr_flutter (gerar o QR Code). Servidor: express, mysql, bcrypt (palavras-passe cifradas), jsonwebtoken (sessão com token JWT), cors e dotenv (configuração no ficheiro .env).

### 6.6 Casos de utilização

A aplicação tem dois perfis: atleta e o treinador. Ambos iniciam sessão com email e palavra-passe; o treinador cria conta com um código de convite da equipa.

**Atleta**

- UC01 – Iniciar sessão
- UC02 – Consultar o próximo treino e os avisos no Início
- UC03 – Consultar o calendário e os detalhes de cada atividade
- UC04 – Registar a presença lendo o QR Code do treino
- UC05 – Responder aos formulários pré-treino e pós-treino
- UC06 – Consultar as estatísticas individuais
- UC07 – Consultar as notificações e o perfil

**Treinador**

- UC08 – Criar conta com código de convite e iniciar sessão
- UC09 – Consultar os atletas da equipa e as estatísticas de cada atleta
- UC10 – Consultar o calendário e adicionar um jogo
- UC11 – Gerir um jogo: titulares, acontecimentos (golos, assistências, cartões, substituições) e resultado final
- UC12 – Gerar o QR Code de presença e gerir as presenças da atividade
- UC13 – Gerir formulários e consultar as respostas e a análise coletiva
- UC14 – Criar, fixar, editar e apagar avisos da equipa
- UC15 – Consultar as estatísticas da equipa

### 6.7 Diagrama de classes

Diagrama de classes final: as 21 classes do Team Pulse e as ligações entre elas. A seta com triângulo indica herança (Treinador e Atleta são Utilizador).

![Diagrama de classes](../04_Documentacao_Tecnica/diagrama-classes%20%282%29.png)

### 6.8 Dicionário de dados (modelo ER)

A base de dados é relacional e foi desenvolvida em MySQL. Na versão final tem 22 tabelas, 31 chaves estrangeiras e 8 restrições de valor único. O diagrama mostra as tabelas e as relações entre elas (o pé de galinha indica o lado «muitos»). Os atributos de cada tabela estão no dicionário de dados e no [BD Report](../04_Documentacao_Tecnica/BD-Report.md) (04_Documentacao_Tecnica).

![Modelo ER](../04_Documentacao_Tecnica/modelo-er%28final%29.png)

**Principais decisões de modelação**

- Hierarquia utilizador → treinador / atleta: os dois perfis partilham o login, mas têm dados próprios.
- Relações N:M resolvidas com tabelas intermédias: equipa_treinador, inscricao, presenca, disponibilidade, resposta, estatistica_jogo e alinhamento_jogo.
- Treino, jogo e torneio na mesma tabela atividade, distinguidos por tipo_atividade; nos jogos guarda também o resultado.
- Gestão do jogo: alinhamento_jogo guarda os titulares e acontecimento_jogo os golos, cartões e substituições.
- Listas fixas como entidades: tipo_atividade, estado_atividade e estado_presenca.
- codigo_qr único por atividade: o servidor encontra a atividade a partir do código lido (RF08).
- password_hash e dados fictícios: nenhuma password em texto e nenhum dado real (RGPD e RNF08).
- convite_treinador: um treinador só cria conta com um código de convite da equipa, guardado cifrado (SHA-256).

### 6.9 Guia de dados

A base de dados team_pulse é criada com create.sql e preenchida com populate.sql (pasta 05_Artefactos/Base_Dados). Os dados são fictícios e representam as equipas femininas do caso de estudo (Clube Futebol Benfica), entre setembro e dezembro de 2026.

**Quantidade de registos**

- 31 utilizadores: 4 treinadores e 27 atletas
- 77 atividades: 58 treinos e 9 jogos já realizados, 8 treinos e 2 jogos agendados
- 1377 presenças (presente, ausente ou justificada)
- 180 registos de alinhamento (titulares) e 61 acontecimentos de jogo
- 143 linhas de estatísticas de jogo
- 54 respostas de disponibilidade (Vou / Não vou) para 3 jogos
- 4 avisos (2 fixados), 1 formulário com 12 perguntas e 1 código de convite

**Contas de teste**

- Treinador: ruben.reboredo@teampulse.test - Palavra Passe: TeamPulse2026!
- Treinador: rodrigo.canhoto@teampulse.test - Palavra Passe: TeamPulse2026!
- Atleta: mariana.chibante@teampulse.test - Palavra Passe: TeamPulse2026!
- Atleta: matilde.silva@teampulse.test - Palavra Passe: TeamPulse2026!
- Atleta: diana.paquete@teampulse.test - Palavra Passe: TeamPulse2026!

O guia completo (contagens por tabela, exemplos de dados e 26 consultas SQL, incluindo 4 views) está no BD Report, em 04_Documentacao_Tecnica.

### 6.10 Documentação REST

A documentação da API REST (formato Bocoup): https://canva.link/l0wjxg97vufn38j

### 6.11 Manual do utilizador

Link para o manual do utilizador: https://canva.link/b53r9sxpj4likzi

## 7. Planeamento e calendarização final

Calendarização final das tarefas por semanas do semestre (S1 a S14). ■ = tarefa em curso; ● = entrega.

| Tarefa | S1 | S2 | S3 | S4 | S5–8 | S9 | S10–13 | S14 |
|---|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| Planeamento e requisitos | ■ | ■ | ■ | ■ | | | | |
| Guiões | ■ | ■ | ■ | | | | | |
| Modelo do domínio | | ■ | ■ | ■ | | | | |
| UX/UI e Figma | | ■ | ■ | ■ | ■ | ■ | ■ | ■ |
| Base de dados | | | ■ | ■ | ■ | ■ | ■ | ■ |
| Backend (Node.js e REST) | | | | ■ | ■ | ■ | ■ | ■ |
| Aplicação Flutter | | | | ■ | ■ | ■ | ■ | ■ |
| Integração | | | | | ■ | ■ | ■ | ■ |
| Testes | | | | | | ■ | ■ | ■ |
| Documentação | ■ | ■ | ■ | ■ | ■ | ■ | ■ | ■ |
| **1.ª entrega** | | | | ● | | | | |
| **2.ª entrega** | | | | | | ● | | |
| **3.ª entrega** | | | | | | | | ● |

## 8. Autoavaliação

Estado de cada requisito funcional definido na 1.ª entrega, na versão final da aplicação.

| Requisito | Estado | Observação |
|---|---|---|
| RF01 – Iniciar sessão de acordo com o tipo de utilizador | Feito | Login com palavra-passe cifrada (bcrypt) e token JWT |
| RF02 – Consultar e gerir os atletas da equipa | Feito | Consultar atletas e adicionar nova atleta |
| RF03 – Criar e consultar treinos | Feito | Criar treinos e consultar no Calendário |
| RF04 – Definir data, hora e localização de um treino | Feito | Data, hora e local definidos ao criar o treino |
| RF05 – Calendário com as atividades da equipa | Feito | Ecrã Calendário com treinos e jogos |
| RF06 – Atleta consulta treinos e jogos da equipa | Feito | Próximo treino no Início e Calendário |
| RF07 – Atleta consulta horários e localizações | Feito | Detalhes da atividade (Ver detalhes) |
| RF08 – Registar a presença através de QR Code | Feito | Ler QR Code (atleta) e Gerar QR Code (treinador) |
| RF09 – Criar e preencher formulários das atividades | Feito | Formulários pré-treino e pós-treino |
| RF10 – Atleta submete respostas aos formulários | Feito | Cada formulário só é enviado uma vez |
| RF11 – Treinador consulta as respostas dos atletas | Feito | Respostas e análise coletiva |
| RF12 – Estatísticas individuais e coletivas | Feito | Estatísticas da atleta e da equipa |
| RF13 – Introdução e consulta de dados GPS | Não feito | Não implementado |
| RF14 – Disponibilizar informações e avisos à equipa | Feito | Criar, fixar, editar e apagar avisos |

**Funcionalidades além do planeado**

Gestão do jogo em tempo real: escolha dos titulares, registo dos acontecimentos (golos, assistências, cartões e substituições) e resultado final. Notificações para as atletas.

Durante o desenvolvimento, percebeu-se que registar o jogo enquanto decorre era a forma mais simples de o treinador obter as estatísticas das atletas sem trabalho extra. As notificações foram acrescentadas para que as atletas saibam logo das novidades sem terem de abrir a app.

**Motivos**

RF13 (dados GPS): O grupo concluiu que não era um requisito obrigatório no briefing e por falta de tempo decidiu-se dar prioridade aos restantes requisitos, por isso foi retirado.

## 9. Bibliografia

- Bocoup. (s.d.). *Documenting your API*. https://bocoup.com/blog/documenting-your-api
- Design.com. (s.d.). *Crie o que quiser com IA*. https://www.design.com/pt-pt
- Express. (s.d.). *Express: Node.js web application framework*. https://expressjs.com
- Figma. (s.d.). *Figma Help Center*. https://help.figma.com
- Flutter. (s.d.). *Fetch data from the internet*. https://docs.flutter.dev/cookbook/networking/fetch-data
- GitHub. (s.d.). *GitHub Docs*. https://docs.github.com
- Interaction Design Foundation. (s.d.). *Personas*. https://www.interaction-design.org
- MySQL. (s.d.). *MySQL 8.0 Reference Manual*. https://dev.mysql.com/doc/refman/8.0/en/
- Spond. (s.d.). *Spond: team and club management app*. https://www.spond.com
- TeamSnap. (s.d.). *TeamSnap: team management app*. https://www.teamsnap.com
- Universidade Europeia, IADE. (2026). *Briefing do Projeto Mobile: Licenciatura em Engenharia Informática, 3.º semestre 2026/2027*.
