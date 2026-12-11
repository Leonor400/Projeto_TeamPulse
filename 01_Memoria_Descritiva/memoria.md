# Memória Descritiva - Team Pulse

## 1.Identificação

### Nome do projeto: Team Pulse
### Ano letivo: 2026/2027
### Semestre: 3.º semestre
### Unidades Curriculares
- Projeto de Desenvolvimento Móvel
- Programação de Dispositivos Móveis
- Redes e Comunicação de Dados
- Bases de Dados
- Interfaces e Usabilidade
- Matemática Discreta
  
### Docentes
- Fabio Guilherme
- Pedro Rosa
- João Pedro Duarte Barros Monge
- Miguel Boavida
- Paula Neves
- Ricardo Manuel Freitas de Sousa
  
## 2. Resumo
O **Team Pulse** é uma aplicação móvel desenvolvida no âmbito do Projeto Multidisciplinar da Licenciatura em Engenharia Informática, com o objetivo de facilitar a gestão e o acompanhamento de equipas desportivas. O projeto surge da necessidade de centralizar informação que, durante uma época desportiva, pode encontrar-se dispersa por diferentes meios, como grupos de comunicação, folhas de cálculo ou outros registos. Esta dispersão pode dificultar a organização, consulta e partilha de informação entre treinadores e atletas.

A aplicação tem como caso de estudo o Clube Futebol Benfica, mas foi pensada de forma a poder ser adaptada a diferentes clubes, equipas e modalidades desportivas. O **Team Pulse** apresenta dois tipos principais de utilizadores: treinadores e atletas, com diferentes permissões e funcionalidades de acordo com o seu perfil.

Entre as principais funcionalidades previstas encontram-se a gestão e consulta de treinos e jogos, um calendário com as atividades da equipa, o registo de presenças através da leitura de QR Code, a criação e preenchimento de formulários associados às atividades, a consulta das respostas dos atletas e a disponibilização de estatísticas individuais e coletivas. A aplicação poderá também permitir a introdução e consulta de dados GPS e disponibilização de informações e avisos à equipa.

A solução será desenvolvida segundo uma arquitetura cliente-servidor, sendo utilizada a tecnologia Flutter com Dart para a aplicação móvel, Node.js para o backend, serviços REST para a comunicação e MySQL para a base de dados relacional. O projeto segue uma organização modular, separando diferentes responsabilidades como interfaces, serviços, modelos e acesso aos dados.

O desenvolvimento do **Team Pulse** integra conhecimentos de várias unidades curriculares, nomeadamente Projeto de Desenvolvimento Móvel, Programação de Dispositivos Móveis, Redes e Comunicações de Dados, Bases de Dados, Interfaces e Usabilidade e Matemática Discreta. Desta forma, o projeto procura aplicar de forma integrada os conhecimentos adquiridos ao longo do semestre no desenvolvimento, documentação e avaliação de uma aplicação móvel.

## 3. Contexto
### 3.1. Problema abordado
Durante uma época desportiva, a gestão das atividades de uma equipa envolve diferentes tipos de informação e tarefas. A utilização de diferentes ferramentas para tratar estes dados pode tornar o acompanhamento menos organizado e dificultar o acesso à informação necessária no momento adequado.

### 3.2. Motivação
A motivação para desenvolver o **Team Pulse** surgiu da procura de uma solução que torne este processo mais simples e organizado. Pretende-se criar uma ferramenta que reúna num mesmo ambiente as principais necessidades de acompanhamento de uma equipa, proporcionando uma utilização prática tanto para treinadores como para os atletas.

### 3.3. Objetivos
O principal objetivo do **Team Pulse** é centralizar e facilitar a gestão e o acompanhamento de equipas desportivas, reunindo numa única aplicação informações como treinos, jogos, presenças, formulários e estatísticas, de forma a simplificar a organização e a comunicação entre treinadores e atletas.

## 4. Processo
### 4.1 Metodologia utilizada
O desenvolvimento do TeamPulse foi realizado de forma incremental, passando por diferentes fases, desde a identificação do problema e levantamento de requisitos até à conceção, implementação e teste da aplicação.

Inicialmente, foram identificadas as necessidades dos treinadores e atletas, tendo como caso de estudo o Clube Futebol Benfica. Posteriormente, foram desenvolvidos os protótipos das interfaces, definida a estrutura da base de dados e implementadas as funcionalidades da aplicação.

Ao longo do desenvolvimento, foram realizados testes e efetuados ajustes, procurando melhorar o funcionamento, a organização e a usabilidade da aplicação.

### 4.2. Ferramentas utilizadas
- Visual Studio Code – desenvolvimento da aplicação móvel e do backend.

- Figma – conceção e prototipagem das interfaces.

- MySQL Workbench – modelação, gestão e teste da base de dados.

- Android Studio – utilização do emulador Android para testar a aplicação.

- GitHub – armazenamento, partilha e controlo de versões do projeto.

- GitHub Projects – organização e acompanhamento das tarefas.

### 4.3. Tecnologias utilizadas

- Flutter – desenvolvimento da aplicação móvel.

- Dart – linguagem de programação utilizada na aplicação.

- Node.js e Express.js – desenvolvimento do backend.

- API REST – comunicação entre a aplicação móvel e o servidor.

- MySQL – armazenamento e gestão dos dados.

- JWT – autenticação dos utilizadores.

- bcrypt – proteção das palavras-passe.
  
### 4.4. Estrutura da equipa
A equipa é constituída por três elementos: Isabella Almeida, Leonor José Almeida e José Almeida.

O desenvolvimento do projeto envolveu a distribuição de tarefas entre os elementos do grupo, abrangendo a conceção das interfaces, o desenvolvimento da aplicação móvel, a implementação do backend, a construção da base de dados, a realização de testes e a elaboração da documentação.

## 5. Resultados
### 5.1. Descrição da solução desenvolvida
O TeamPulse é uma aplicação móvel que permite centralizar a gestão e o acompanhamento de equipas desportivas, disponibilizando diferentes funcionalidades de acordo com o perfil do utilizador: treinador ou atleta.

A solução segue uma arquitetura cliente-servidor, na qual a aplicação móvel comunica com o backend através de uma API REST. O backend é responsável pelo tratamento dos pedidos e pela comunicação com a base de dados MySQL.

A aplicação apresenta uma estrutura modular, separando as interfaces, os controladores, os modelos e os serviços, facilitando a manutenção e a evolução do código.

### 5.2. Funcionalidades principais
Perfil de treinador:

- Gestão do plantel e criação de contas de atletas.
- Consulta e gestão do calendário.
- Criação e gestão de treinos e jogos.
- Gestão de convocatórias e alinhamentos.
- Registo de presenças através de QR Code.
- Registo de resultados e acontecimentos de jogo.
- Criação de formulários e consulta das respostas.
- Publicação de avisos.
- Consulta de estatísticas individuais e coletivas.

Perfil de atleta:

- Consulta do calendário de atividades.
- Consulta de informações relativas a treinos e jogos.
- Registo de presenças através de QR Code.
- Preenchimento de formulários.
- Consulta de avisos.
- Consulta de estatísticas individuais.

### 5.3. Contributos relevantes
O TeamPulse permite reunir numa única aplicação informações que anteriormente poderiam encontrar-se dispersas por diferentes ferramentas e meios de comunicação.

A solução contribui para uma gestão mais organizada das atividades desportivas, facilita o acesso à informação e permite um acompanhamento mais estruturado do desempenho e da participação dos atletas.

O projeto permitiu ainda aplicar, de forma integrada, os conhecimentos adquiridos nas diferentes unidades curriculares ao longo do semestre.

## 6. Reflexão
### 6.1. Lições aprendidas
O desenvolvimento do TeamPulse permitiu compreender a importância do planeamento, da organização do código e da integração entre os diferentes componentes de uma aplicação.

Ao longo do projeto, foram desenvolvidas competências relacionadas com a programação de aplicações móveis, a criação de APIs, a modelação de bases de dados e a conceção de interfaces centradas no utilizador.

O trabalho em equipa permitiu também reconhecer a importância da comunicação, da distribuição de tarefas e da realização de testes ao longo do desenvolvimento.

### 6.2. Limitações
Apesar das funcionalidades implementadas, a aplicação apresenta algumas limitações. O desenvolvimento foi realizado dentro do período disponível para o projeto académico, o que condicionou a possibilidade de aprofundar determinadas funcionalidades.

A aplicação depende de uma ligação ao servidor para consultar e atualizar os dados. Seria igualmente importante realizar testes com um maior número de utilizadores e em diferentes contextos desportivos, de forma a identificar outras necessidades e oportunidades de melhoria.

### 6.3. Trabalho futuro
Numa futura evolução do TeamPulse, poderão ser consideradas as seguintes melhorias:
- Implementação de notificações automáticas.
- Integração automática de dados provenientes de dispositivos GPS.
- Desenvolvimento de estatísticas e indicadores de desempenho mais detalhados.
- Exportação de relatórios individuais e coletivos.
- Disponibilização da aplicação num servidor remoto.
- Realização de testes em diferentes clubes e modalidades desportivas.

