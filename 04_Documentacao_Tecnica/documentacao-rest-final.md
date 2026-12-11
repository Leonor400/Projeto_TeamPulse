# Documentação REST — Team Pulse (versão final)

Formato: [Documenting your API (bocoup)](https://bocoup.com/blog/documenting-your-api).

Servidor local: `http://localhost:3000`. Os URLs abaixo não incluem esta raiz. Todas as respostas são em JSON.

## Autenticação

Exceto `/api`, `/api/health`, `/api/login` e `/api/login/registar`, todas as rotas precisam do token devolvido pelo login, no cabeçalho:

`Authorization: Bearer <token>`

Erros comuns a todas as rotas protegidas:

| Code | Content | Quando |
|---|---|---|
| 401 | `{ "mensagem": "Token de autenticação não fornecido." }` | o pedido não traz token |
| 401 | `{ "mensagem": "Token de autenticação inválido." }` | o token está errado |
| 401 | `{ "mensagem": "Sessão expirada. Inicia sessão novamente." }` | o token expirou |
| 403 | `{ "mensagem": "Acesso reservado a treinadores." }` | uma atleta chama uma rota só de treinadores |
| 403 | `{ "mensagem": "Acesso reservado a atletas." }` | um treinador chama uma rota só de atletas |
| 404 | `{ "mensagem": "Endpoint não encontrado." }` | o URL não existe |
| 500 | `{ "mensagem": "Erro interno do servidor." }` | erro inesperado no servidor |

## Índice

- **Geral**
  - 1. `GET /api`
  - 2. `GET /api/health`
- **Autenticação**
  - 3. `POST /api/login`
  - 4. `POST /api/login/registar`
- **Atletas**
  - 5. `GET /api/atletas`
  - 6. `GET /api/atletas/equipa/:idEquipa`
  - 7. `GET /api/atletas/:id/detalhes`
  - 8. `GET /api/atletas/:id`
  - 9. `POST /api/atletas`
- **Treinadores**
  - 10. `GET /api/treinadores/:id/resumo`
- **Atividades**
  - 11. `GET /api/atividades/equipa/:idEquipa`
  - 12. `POST /api/atividades/treinos`
- **Jogos**
  - 13. `GET /api/jogos`
  - 14. `GET /api/jogos/locais`
  - 15. `GET /api/jogos/atletas`
  - 16. `POST /api/jogos`
  - 17. `GET /api/jogos/:idJogo/atletas`
  - 18. `GET /api/jogos/:idJogo/alinhamento`
  - 19. `PUT /api/jogos/:idJogo/alinhamento`
  - 20. `GET /api/jogos/:idJogo/acontecimentos`
  - 21. `POST /api/jogos/:idJogo/acontecimentos`
  - 22. `PUT /api/jogos/:idJogo/acontecimentos/:idAcontecimento`
  - 23. `DELETE /api/jogos/:idJogo/acontecimentos/:idAcontecimento`
  - 24. `GET /api/jogos/:idJogo/resultado`
  - 25. `PUT /api/jogos/:idJogo/resultado`
- **Presenças**
  - 26. `GET /api/presencas/qrcode/:idAtividade`
  - 27. `POST /api/presencas/registar`
  - 28. `GET /api/presencas/atividade/:idAtividade`
  - 29. `PUT /api/presencas/atividade/:idAtividade/atleta/:idAtleta`
- **Formulários**
  - 30. `GET /api/formularios/atleta/:id/estado`
  - 31. `GET /api/formularios/atividade/:id`
  - 32. `GET /api/formularios/treinador/:id/atividade/:idAtividade`
  - 33. `GET /api/formularios/atividade/:idAtividade/atleta/:idAtleta/:tipo`
  - 34. `GET /api/formularios/:id`
  - 35. `POST /api/formularios/:id/respostas`
  - 36. `POST /api/formularios/atividade/:id/criar`
  - 37. `GET /api/formularios/atividade/:id/analise/:tipo`
- **Estatísticas**
  - 38. `GET /api/estatisticas/atleta/:id`
  - 39. `GET /api/estatisticas/equipa/:idEquipa`
- **Avisos**
  - 40. `GET /api/avisos/equipa/:idEquipa`
  - 41. `POST /api/avisos/equipa/:idEquipa`
  - 42. `PUT /api/avisos/:idAviso`
  - 43. `DELETE /api/avisos/:idAviso`
- **Notificações**
  - 44. `GET /api/notificacoes/equipa/:idEquipa`

---

## Geral

### 1. Informação da API

| | |
|---|---|
| **Title** | Informação da API. Devolve o nome e a versão da API. |
| **URL** | `/api` |
| **Method** | `GET` |
| **URL Params** | Nenhum. |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `{"nome": "API Team Pulse", "versao": "1.0.0", "mensagem": "Bem-vindo à API REST do Team Pulse."}` |
| **Error Response** | Nenhum específico (ver erros comuns). |
| **Sample Call** | `curl http://localhost:3000/api` |
| **Notes** | — |

### 2. Estado do servidor

| | |
|---|---|
| **Title** | Estado do servidor. Serve para confirmar que o servidor está a funcionar. |
| **URL** | `/api/health` |
| **Method** | `GET` |
| **URL Params** | Nenhum. |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `{"estado": "ok", "mensagem": "O servidor está a funcionar.", "data": "2026-12-11T14:47:50.028Z"}` |
| **Error Response** | Nenhum específico (ver erros comuns). |
| **Sample Call** | `curl http://localhost:3000/api/health` |
| **Notes** | — |

---

## Autenticação

### 3. Iniciar sessão

| | |
|---|---|
| **Title** | Iniciar sessão. Confirma o email e a palavra-passe e devolve um token JWT e os dados do utilizador (treinador ou atleta). |
| **URL** | `/api/login` |
| **Method** | `POST` |
| **URL Params** | Nenhum. |
| **Data Params** | `{ "email": [string], "password": [string] }`<br>Exemplo: `{ "email": "ruben.reboredo@teampulse.test", "password": "TeamPulse2026!" }` |
| **Success Response** | **Code:** 200<br>**Content:** `{"mensagem": "Login efetuado com sucesso.", "token": "eyJhbGciOiJIUzI1NiIs...", "utilizador": {"id": 1, "nome": "Ruben Reboredo", "email": "ruben.reboredo@teampulse.test", "tipo": "treinador"}}` |
| **Error Response** | **Code:** 401<br>**Content:** `{"mensagem": "Email ou palavra-passe incorretos."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Preenche o email e a palavra-passe."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Utilizador sem perfil associado."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro na configuração do servidor."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro interno do servidor."}` |
| **Sample Call** | `curl -X POST -H "Content-Type: application/json" -d '{"email": "ruben.reboredo@teampulse.test", "password": "TeamPulse2026!"}' http://localhost:3000/api/login` |
| **Notes** | A palavra-passe é comparada com o hash bcrypt guardado na base de dados. O token é enviado nos pedidos seguintes no cabeçalho `Authorization: Bearer <token>`. |

### 4. Criar conta de treinador

| | |
|---|---|
| **Title** | Criar conta de treinador. Cria um treinador novo a partir de um código de convite válido da equipa. |
| **URL** | `/api/login/registar` |
| **Method** | `POST` |
| **URL Params** | Nenhum. |
| **Data Params** | `{ "nome": [string], "email": [string], "password": [string], "tipo": "treinador", "codigoConvite": [string] }` |
| **Success Response** | **Code:** 201<br>**Content:** `{"mensagem": "Conta de treinador criada com sucesso.", "id": 32}` |
| **Error Response** | **Code:** 400<br>**Content:** `{"mensagem": "Introduz um código de convite válido."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Código de convite inválido, expirado ou utilizado."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "As contas das atletas são criadas pelo treinador."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Introduz um nome válido."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Introduz um email válido."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "A palavra-passe deve ter pelo menos 8 caracteres e não exceder 72 bytes."}`<br><br>OR<br><br>**Code:** 409<br>**Content:** `{"mensagem": "Este email já está registado."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao criar conta de treinador."}` |
| **Sample Call** | `curl -X POST -H "Content-Type: application/json" -d '{"nome": "Treinador Teste", "email": "treinador.teste@teampulse.test", "password": "TeamPulse2026!", "tipo": "treinador", "codigoConvite": "f3c1ddbe7d43155db782e19b6756738d"}' http://localhost:3000/api/login/registar` |
| **Notes** | O código de convite é guardado cifrado (SHA-256) e só pode ser usado uma vez. |

---

## Atletas

### 5. Mostrar as atletas da equipa do treinador

| | |
|---|---|
| **Title** | Mostrar as atletas da equipa do treinador. Devolve a lista das atletas com inscrição ativa, com os dados de perfil e o número de camisola. |
| **URL** | `/api/atletas` |
| **Method** | `GET` |
| **URL Params** | Nenhum. |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `[ {"id": 7, "nome": "Ines Pereira", "data_nascimento": "2009-02-21", "idade": 17, "genero": "F", "posicao": "Guarda-redes", "altura_cm": 172, "peso_kg": 61.3, "numero_camisola": 1, "id_equipa": 2, "equipa": "CF Benfica Sub-19 Femininos", "escalao": "Sub-19"}, ... ]` |
| **Error Response** | **Code:** 403<br>**Content:** `{"mensagem": "Acesso reservado a treinadores."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não tens acesso a esta equipa."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao carregar atletas."}` |
| **Sample Call** | `curl -H "Authorization: Bearer <token do treinador>" http://localhost:3000/api/atletas` |
| **Notes** | Só para treinadores. Não devolve email nem palavra-passe. |

### 6. Mostrar as atletas de uma equipa

| | |
|---|---|
| **Title** | Mostrar as atletas de uma equipa. Versão resumida do plantel, usada pelo treinador e pelas atletas da equipa. |
| **URL** | `/api/atletas/equipa/:idEquipa` |
| **Method** | `GET` |
| **URL Params** | **Required:**<br>`idEquipa=[integer]` — id da equipa. Exemplo: `idEquipa=2` |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `[ {"id": 7, "nome": "Ines Pereira", "posicao": "Guarda-redes", "idade": 17, "numero_camisola": 1, "id_equipa": 2, "equipa": "CF Benfica Sub-19 Femininos"}, ... ]` |
| **Error Response** | **Code:** 400<br>**Content:** `{"mensagem": "ID da equipa inválido."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "Equipa não disponível."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não tens acesso a esta equipa."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao carregar atletas."}` |
| **Sample Call** | `curl -H "Authorization: Bearer <token da atleta>" http://localhost:3000/api/atletas/equipa/2` |
| **Notes** | — |

### 7. Mostrar os detalhes de uma atleta

| | |
|---|---|
| **Title** | Mostrar os detalhes de uma atleta. Devolve o perfil completo da atleta. |
| **URL** | `/api/atletas/:id/detalhes` |
| **Method** | `GET` |
| **URL Params** | **Required:**<br>`id=[integer]` — id da atleta. Exemplo: `id=12` |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `{"id": 12, "nome": "Mariana Chibante", "data_nascimento": "2008-03-11", "idade": 18, "genero": "F", "posicao": "Defesa", "altura_cm": 166, "peso_kg": 57.5, "numero_camisola": 3, "id_equipa": 2, "equipa": "CF Benfica Sub-19 Femininos", "escalao": "Sub-19"}` |
| **Error Response** | **Code:** 400<br>**Content:** `{"mensagem": "ID da atleta inválido."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não tens autorização para consultar esta atleta."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "Atleta não encontrada nos Sub-19."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao carregar os dados da atleta."}` |
| **Sample Call** | `curl -H "Authorization: Bearer <token do treinador>" http://localhost:3000/api/atletas/12/detalhes` |
| **Notes** | A atleta só pode consultar o próprio perfil. |

### 8. Mostrar uma atleta

| | |
|---|---|
| **Title** | Mostrar uma atleta. Igual a `/api/atletas/:id/detalhes` (mantida por compatibilidade). |
| **URL** | `/api/atletas/:id` |
| **Method** | `GET` |
| **URL Params** | **Required:**<br>`id=[integer]` — id da atleta. Exemplo: `id=12` |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `{"id": 12, "nome": "Mariana Chibante", "data_nascimento": "2008-03-11", "idade": 18, "genero": "F", "posicao": "Defesa", "altura_cm": 166, "peso_kg": 57.5, "numero_camisola": 3, "id_equipa": 2, "equipa": "CF Benfica Sub-19 Femininos", "escalao": "Sub-19"}` |
| **Error Response** | **Code:** 403<br>**Content:** `{"mensagem": "Não tens autorização para consultar esta atleta."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "ID da atleta inválido."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "Atleta não encontrada nos Sub-19."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao carregar os dados da atleta."}` |
| **Sample Call** | `curl -H "Authorization: Bearer <token do treinador>" http://localhost:3000/api/atletas/12` |
| **Notes** | — |

### 9. Adicionar uma atleta

| | |
|---|---|
| **Title** | Adicionar uma atleta. Cria o utilizador, a atleta e a inscrição na equipa do treinador. |
| **URL** | `/api/atletas` |
| **Method** | `POST` |
| **URL Params** | Nenhum. |
| **Data Params** | `{ "nome": [string], "email": [string], "password": [string], "dataNascimento": [string AAAA-MM-DD], "posicao": [string], "numero": [integer] }` |
| **Success Response** | **Code:** 201<br>**Content:** `{"id": 33}` |
| **Error Response** | **Code:** 409<br>**Content:** `{"mensagem": "Email ou número de camisola já utilizado."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Sem autorização."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Dados da atleta inválidos."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Data de nascimento inválida."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao guardar atleta."}` |
| **Sample Call** | `curl -X POST -H "Authorization: Bearer <token do treinador>" -H "Content-Type: application/json" -d '{"nome": "Beatriz Teste", "email": "beatriz.teste@teampulse.test", "password": "TeamPulse2026!", "dataNascimento": "2008-05-10", "posicao": "Médio", "numero": 40}' http://localhost:3000/api/atletas` |
| **Notes** | Só para treinadores. A palavra-passe é guardada com bcrypt. |

---

## Treinadores

### 10. Resumo do treinador

| | |
|---|---|
| **Title** | Resumo do treinador. Devolve as equipas do treinador, a função em cada uma e o número de atletas. |
| **URL** | `/api/treinadores/:id/resumo` |
| **Method** | `GET` |
| **URL Params** | **Required:**<br>`id=[integer]` — id do treinador. Exemplo: `id=1` |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `{"treinadorId": 1, "totalAtletas": 28, "equipas": [{"id_equipa": 2, "equipa": "CF Benfica Sub-19 Femininos", "escalao": "Sub-19", "epoca": "2026/2027", "funcao": "principal", "total_atletas": 28}]}` |
| **Error Response** | **Code:** 400<br>**Content:** `{"mensagem": "ID do treinador inválido."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não tens autorização para consultar este treinador."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao obter dados do treinador."}` |
| **Sample Call** | `curl -H "Authorization: Bearer <token do treinador>" http://localhost:3000/api/treinadores/1/resumo` |
| **Notes** | Só para treinadores. |

---

## Atividades

### 11. Mostrar as atividades de uma equipa

| | |
|---|---|
| **Title** | Mostrar as atividades de uma equipa. Devolve os treinos e jogos da equipa, com local, estado e resultado (nos jogos). |
| **URL** | `/api/atividades/equipa/:idEquipa` |
| **Method** | `GET` |
| **URL Params** | **Required:**<br>`idEquipa=[integer]` — id da equipa. Exemplo: `idEquipa=2` |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `[ {"id": 14, "id_equipa": 2, "tipo": "treino", "data_inicio": "2026-09-01 19:30:00", "data_fim": "2026-09-01 20:30:00", "local": "Ginásio", "morada": "Estádio Francisco Lázaro, Lisboa", "adversario": null, "observacoes": "Ginásio e vídeo", "id_estado_atividade": 4, "em_casa": null, "golos_marcados": null, "golos_sofridos": null, "minuto_fim": null}, ... ]` |
| **Error Response** | **Code:** 400<br>**Content:** `{"mensagem": "ID da equipa inválido."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "Equipa não disponível."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não tens autorização para consultar esta equipa."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao carregar atividades."}` |
| **Sample Call** | `curl -H "Authorization: Bearer <token da atleta>" http://localhost:3000/api/atividades/equipa/2` |
| **Notes** | — |

### 12. Adicionar um treino

| | |
|---|---|
| **Title** | Adicionar um treino. Cria um treino agendado na equipa do treinador. |
| **URL** | `/api/atividades/treinos` |
| **Method** | `POST` |
| **URL Params** | Nenhum. |
| **Data Params** | `{ "dataHoraInicio": [string AAAA-MM-DD HH:MM:SS], "idLocal": [integer], "observacoes": [string, opcional] }` |
| **Success Response** | **Code:** 201<br>**Content:** `{"mensagem": "Treino adicionado com sucesso.", "id": 107}` |
| **Error Response** | **Code:** 403<br>**Content:** `{"mensagem": "Apenas o treinador pode adicionar treinos."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não tens autorização para esta equipa."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Introduz uma data, hora e local válidos."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Data ou hora inválida."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Observações inválidas."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "O local selecionado não existe."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao adicionar treino."}` |
| **Sample Call** | `curl -X POST -H "Authorization: Bearer <token do treinador>" -H "Content-Type: application/json" -d '{"dataHoraInicio": "2026-12-22 19:00:00", "idLocal": 1, "observacoes": "Treino técnico"}' http://localhost:3000/api/atividades/treinos` |
| **Notes** | Só para treinadores. |

---

## Jogos

### 13. Mostrar os jogos da equipa

| | |
|---|---|
| **Title** | Mostrar os jogos da equipa. Devolve os jogos com data, hora, local, casa/fora, resultado e estado. |
| **URL** | `/api/jogos` |
| **Method** | `GET` |
| **URL Params** | Nenhum. |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `[ {"id": 106, "adversario": "SL Teste", "data": "27/12/2026", "hora": "15:00", "id_local": 1, "local": "Campo 1", "em_casa": 1, "golos_marcados": null, "golos_sofridos": null, "minuto_fim": null, "id_estado_atividade": 1}, ... ]` |
| **Error Response** | **Code:** 403<br>**Content:** `{"mensagem": "Acesso reservado a treinadores."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não tens acesso a esta equipa."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao consultar os jogos."}` |
| **Sample Call** | `curl -H "Authorization: Bearer <token do treinador>" http://localhost:3000/api/jogos` |
| **Notes** | Todas as rotas dos jogos são só para treinadores da equipa. |

### 14. Mostrar os locais

| | |
|---|---|
| **Title** | Mostrar os locais. Lista dos locais para escolher ao criar um jogo ou treino. |
| **URL** | `/api/jogos/locais` |
| **Method** | `GET` |
| **URL Params** | Nenhum. |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `[ {"id_local": 6, "nome": "Adidas Benfica Campus", "morada": null}, ... ]` |
| **Error Response** | **Code:** 403<br>**Content:** `{"mensagem": "Não tens acesso a esta equipa."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao consultar os locais."}` |
| **Sample Call** | `curl -H "Authorization: Bearer <token do treinador>" http://localhost:3000/api/jogos/locais` |
| **Notes** | Todas as rotas dos jogos são só para treinadores da equipa. |

### 15. Mostrar as atletas disponíveis para jogos

| | |
|---|---|
| **Title** | Mostrar as atletas disponíveis para jogos. Lista das atletas da equipa com o número de camisola. |
| **URL** | `/api/jogos/atletas` |
| **Method** | `GET` |
| **URL Params** | Nenhum. |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `[ {"id_atleta": 10, "nome": "Ana Carvalho", "numero_camisola": 18}, ... ]` |
| **Error Response** | **Code:** 403<br>**Content:** `{"mensagem": "Não tens acesso a esta equipa."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao consultar as atletas."}` |
| **Sample Call** | `curl -H "Authorization: Bearer <token do treinador>" http://localhost:3000/api/jogos/atletas` |
| **Notes** | Todas as rotas dos jogos são só para treinadores da equipa. |

### 16. Adicionar um jogo

| | |
|---|---|
| **Title** | Adicionar um jogo. Cria um jogo agendado. |
| **URL** | `/api/jogos` |
| **Method** | `POST` |
| **URL Params** | Nenhum. |
| **Data Params** | `{ "adversario": [string], "dataHoraInicio": [string AAAA-MM-DD HH:MM:SS], "emCasa": [boolean], "idLocal": [integer] }` |
| **Success Response** | **Code:** 201<br>**Content:** `{"mensagem": "Jogo adicionado com sucesso.", "id": 108}` |
| **Error Response** | **Code:** 403<br>**Content:** `{"mensagem": "Não tens acesso a esta equipa."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Indica um adversário válido."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Indica uma data e hora válidas."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "A data ou a hora é inválida."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Seleciona um local válido."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Indica se o jogo é em casa ou fora."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "O local selecionado não existe."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao adicionar o jogo."}` |
| **Sample Call** | `curl -X POST -H "Authorization: Bearer <token do treinador>" -H "Content-Type: application/json" -d '{"adversario": "SL Teste", "dataHoraInicio": "2026-12-27 15:00:00", "emCasa": true, "idLocal": 1}' http://localhost:3000/api/jogos` |
| **Notes** | Todas as rotas dos jogos são só para treinadores da equipa. |

### 17. Mostrar as atletas de um jogo

| | |
|---|---|
| **Title** | Mostrar as atletas de um jogo. Atletas que podem ser escolhidas para o jogo. |
| **URL** | `/api/jogos/:idJogo/atletas` |
| **Method** | `GET` |
| **URL Params** | **Required:**<br>`idJogo=[integer]` — id do jogo. Exemplo: `idJogo=86` |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `[ {"id_atleta": 10, "nome": "Ana Carvalho", "numero_camisola": 18}, ... ]` |
| **Error Response** | **Code:** 403<br>**Content:** `{"mensagem": "Não tens acesso a esta equipa."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Identificador do jogo inválido."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "Jogo não encontrado."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao consultar as atletas do jogo."}` |
| **Sample Call** | `curl -H "Authorization: Bearer <token do treinador>" http://localhost:3000/api/jogos/86/atletas` |
| **Notes** | Todas as rotas dos jogos são só para treinadores da equipa. |

### 18. Mostrar o alinhamento de um jogo

| | |
|---|---|
| **Title** | Mostrar o alinhamento de um jogo. Devolve as convocadas e indica quem é titular. |
| **URL** | `/api/jogos/:idJogo/alinhamento` |
| **Method** | `GET` |
| **URL Params** | **Required:**<br>`idJogo=[integer]` — id do jogo. Exemplo: `idJogo=85` |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `[ {"id_alinhamento": 200, "id_atividade": 85, "id_atleta": 10, "nome": "Ana Carvalho", "titular": 1}, ... ]` |
| **Error Response** | **Code:** 403<br>**Content:** `{"mensagem": "Não tens acesso a esta equipa."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Identificador do jogo inválido."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "Jogo não encontrado."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao consultar o alinhamento."}` |
| **Sample Call** | `curl -H "Authorization: Bearer <token do treinador>" http://localhost:3000/api/jogos/85/alinhamento` |
| **Notes** | Todas as rotas dos jogos são só para treinadores da equipa. |

### 19. Guardar o alinhamento de um jogo

| | |
|---|---|
| **Title** | Guardar o alinhamento de um jogo. Grava as titulares (as restantes atletas ficam como suplentes). |
| **URL** | `/api/jogos/:idJogo/alinhamento` |
| **Method** | `PUT` |
| **URL Params** | **Required:**<br>`idJogo=[integer]` — id do jogo. Exemplo: `idJogo=86` |
| **Data Params** | `{ "titulares": [array de integer] }` — ids das atletas titulares (11). |
| **Success Response** | **Code:** 200<br>**Content:** `{"mensagem": "Alinhamento guardado com sucesso.", "idJogo": 86, "totalAtletas": 28, "totalTitulares": 11}` |
| **Error Response** | **Code:** 403<br>**Content:** `{"mensagem": "Não tens acesso a esta equipa."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Identificador do jogo inválido."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "Jogo não encontrado."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Indica uma lista de titulares."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Seleciona entre 1 e 11 titulares."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Existem identificadores de atletas inválidos."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "O alinhamento contém atletas duplicadas."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Uma das atletas não pertencia à equipa na data do jogo."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao guardar o alinhamento."}` |
| **Sample Call** | `curl -X PUT -H "Authorization: Bearer <token do treinador>" -H "Content-Type: application/json" -d '{"titulares": [5, 7, 8, 9, 10, 11, 13, 15, 17, 19, 27]}' http://localhost:3000/api/jogos/86/alinhamento` |
| **Notes** | Todas as rotas dos jogos são só para treinadores da equipa. |

### 20. Mostrar os acontecimentos de um jogo

| | |
|---|---|
| **Title** | Mostrar os acontecimentos de um jogo. Golos, assistências, cartões e substituições, por minuto. |
| **URL** | `/api/jogos/:idJogo/acontecimentos` |
| **Method** | `GET` |
| **URL Params** | **Required:**<br>`idJogo=[integer]` — id do jogo. Exemplo: `idJogo=85` |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `[ {"id_acontecimento": 62, "id_atividade": 85, "id_atleta": 8, "atleta": "Constança Rodrigues", "tipo": "Cartão amarelo", "minuto": 40, "descricao": null, "id_atleta_entra": null, "atleta_entra": null}, ... ]` |
| **Error Response** | **Code:** 403<br>**Content:** `{"mensagem": "Não tens acesso a esta equipa."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Identificador do jogo inválido."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "Jogo não encontrado."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao consultar os acontecimentos."}` |
| **Sample Call** | `curl -H "Authorization: Bearer <token do treinador>" http://localhost:3000/api/jogos/85/acontecimentos` |
| **Notes** | Todas as rotas dos jogos são só para treinadores da equipa. |

### 21. Adicionar um acontecimento a um jogo

| | |
|---|---|
| **Title** | Adicionar um acontecimento a um jogo. |
| **URL** | `/api/jogos/:idJogo/acontecimentos` |
| **Method** | `POST` |
| **URL Params** | **Required:**<br>`idJogo=[integer]` — id do jogo. Exemplo: `idJogo=86` |
| **Data Params** | `{ "idAtleta": [integer], "tipo": [string], "minuto": [integer], "descricao": [string, opcional], "idAtletaEntra": [integer, só nas substituições] }`<br>`tipo` = Golo, Assistência, Cartão amarelo, Cartão vermelho ou Substituição. |
| **Success Response** | **Code:** 201<br>**Content:** `{"mensagem": "Acontecimento adicionado com sucesso.", "id": 67}` |
| **Error Response** | **Code:** 403<br>**Content:** `{"mensagem": "Não tens acesso a esta equipa."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Identificador do jogo inválido."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "Jogo não encontrado."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao adicionar o acontecimento."}` |
| **Sample Call** | `curl -X POST -H "Authorization: Bearer <token do treinador>" -H "Content-Type: application/json" -d '{"idAtleta": 7, "tipo": "Golo", "minuto": 30, "descricao": "Remate de fora da área"}' http://localhost:3000/api/jogos/86/acontecimentos` |
| **Notes** | Todas as rotas dos jogos são só para treinadores da equipa. |

### 22. Editar um acontecimento de um jogo

| | |
|---|---|
| **Title** | Editar um acontecimento de um jogo. |
| **URL** | `/api/jogos/:idJogo/acontecimentos/:idAcontecimento` |
| **Method** | `PUT` |
| **URL Params** | **Required:**<br>`idJogo=[integer]` — id do jogo<br>`idAcontecimento=[integer]` — id do acontecimento |
| **Data Params** | `{ "idAtleta": [integer], "tipo": [string], "minuto": [integer], "descricao": [string, opcional], "idAtletaEntra": [integer, só nas substituições] }`<br>`tipo` = Golo, Assistência, Cartão amarelo, Cartão vermelho ou Substituição. |
| **Success Response** | **Code:** 200<br>**Content:** `{"mensagem": "Acontecimento atualizado com sucesso.", "id": 67}` |
| **Error Response** | **Code:** 403<br>**Content:** `{"mensagem": "Não tens acesso a esta equipa."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Identificadores inválidos."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "Jogo não encontrado."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "Acontecimento não encontrado."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao editar o acontecimento."}` |
| **Sample Call** | `curl -X PUT -H "Authorization: Bearer <token do treinador>" -H "Content-Type: application/json" -d '{"idAtleta": 7, "tipo": "Golo", "minuto": 32, "descricao": "Remate de fora da área"}' http://localhost:3000/api/jogos/86/acontecimentos/67` |
| **Notes** | Todas as rotas dos jogos são só para treinadores da equipa. |

### 23. Eliminar um acontecimento de um jogo

| | |
|---|---|
| **Title** | Eliminar um acontecimento de um jogo. |
| **URL** | `/api/jogos/:idJogo/acontecimentos/:idAcontecimento` |
| **Method** | `DELETE` |
| **URL Params** | **Required:**<br>`idJogo=[integer]` — id do jogo<br>`idAcontecimento=[integer]` — id do acontecimento |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `{"mensagem": "Acontecimento eliminado com sucesso."}` |
| **Error Response** | **Code:** 403<br>**Content:** `{"mensagem": "Não tens acesso a esta equipa."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Identificadores inválidos."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "Jogo não encontrado."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "Acontecimento não encontrado."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao eliminar o acontecimento."}` |
| **Sample Call** | `curl -X DELETE -H "Authorization: Bearer <token do treinador>" http://localhost:3000/api/jogos/86/acontecimentos/67` |
| **Notes** | Todas as rotas dos jogos são só para treinadores da equipa. |

### 24. Mostrar o resultado de um jogo

| | |
|---|---|
| **Title** | Mostrar o resultado de um jogo. |
| **URL** | `/api/jogos/:idJogo/resultado` |
| **Method** | `GET` |
| **URL Params** | **Required:**<br>`idJogo=[integer]` — id do jogo. Exemplo: `idJogo=85` |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `{"id_atividade": 85, "golos_marcados": 0, "golos_sofridos": 1, "minuto_fim": 95, "id_estado_atividade": 4}` |
| **Error Response** | **Code:** 403<br>**Content:** `{"mensagem": "Não tens acesso a esta equipa."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Identificador do jogo inválido."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "Jogo não encontrado."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao consultar o resultado do jogo."}` |
| **Sample Call** | `curl -H "Authorization: Bearer <token do treinador>" http://localhost:3000/api/jogos/85/resultado` |
| **Notes** | Todas as rotas dos jogos são só para treinadores da equipa. |

### 25. Guardar o resultado final de um jogo

| | |
|---|---|
| **Title** | Guardar o resultado final de um jogo. Grava os golos e o minuto final e marca o jogo como realizado. |
| **URL** | `/api/jogos/:idJogo/resultado` |
| **Method** | `PUT` |
| **URL Params** | **Required:**<br>`idJogo=[integer]` — id do jogo. Exemplo: `idJogo=86` |
| **Data Params** | `{ "golosMarcados": [integer], "golosSofridos": [integer], "minutoFim": [integer] }` |
| **Success Response** | **Code:** 200<br>**Content:** `{"mensagem": "Resultado guardado com sucesso.", "id_atividade": 86, "golos_marcados": 2, "golos_sofridos": 1, "minuto_fim": 94, "id_estado_atividade": 4}` |
| **Error Response** | **Code:** 403<br>**Content:** `{"mensagem": "Não tens acesso a esta equipa."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Identificador do jogo inválido."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Indica um número válido de golos marcados."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Indica um número válido de golos sofridos."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "A duração do jogo deve estar entre 1 e 130 minutos."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "Jogo não encontrado."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao guardar o resultado do jogo."}` |
| **Sample Call** | `curl -X PUT -H "Authorization: Bearer <token do treinador>" -H "Content-Type: application/json" -d '{"golosMarcados": 2, "golosSofridos": 1, "minutoFim": 94}' http://localhost:3000/api/jogos/86/resultado` |
| **Notes** | Todas as rotas dos jogos são só para treinadores da equipa. |

---

## Presenças

### 26. Gerar o QR Code de uma atividade

| | |
|---|---|
| **Title** | Gerar o QR Code de uma atividade. Devolve o código QR da atividade, que a app do treinador mostra no ecrã. |
| **URL** | `/api/presencas/qrcode/:idAtividade` |
| **Method** | `GET` |
| **URL Params** | **Required:**<br>`idAtividade=[integer]` — id da atividade. Exemplo: `idAtividade=95` |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `{"id_atividade": 95, "id_equipa": 2, "codigo_qr": "490AC63D84EA", "adversario": null, "id_estado_atividade": 1, "tipo": "treino", "local": "Campo 1", "data_inicio": "2026-12-11 14:47:39", "data_fim": "2026-12-11 16:17:39"}` |
| **Error Response** | **Code:** 400<br>**Content:** `{"mensagem": "ID da atividade inválido."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não tens autorização para consultar esta atividade."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "Atividade indisponível para gerar QR Code."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao consultar QR Code."}` |
| **Sample Call** | `curl -H "Authorization: Bearer <token do treinador>" http://localhost:3000/api/presencas/qrcode/95` |
| **Notes** | Só para treinadores. |

### 27. Registar presença por QR Code

| | |
|---|---|
| **Title** | Registar presença por QR Code. A atleta envia o código lido e fica registada como presente. |
| **URL** | `/api/presencas/registar` |
| **Method** | `POST` |
| **URL Params** | Nenhum. |
| **Data Params** | `{ "codigoQR": [string] }` |
| **Success Response** | **Code:** 201<br>**Content:** `{"mensagem": "Presença registada com sucesso.", "id_presenca": 2136, "id_atividade": 95, "id_atleta": 12, "id_estado_presenca": 1, "metodo": "QR"}` |
| **Error Response** | **Code:** 400<br>**Content:** `{"mensagem": "Esta atividade não permite o registo de presenças."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Código QR inválido."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "Código QR não reconhecido."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não estás autorizada a registar presença nesta atividade."}`<br><br>OR<br><br>**Code:** 409<br>**Content:** `{"mensagem": "A tua presença já foi registada."}`<br><br>OR<br><br>**Code:** 409<br>**Content:** `{"mensagem": "Já existe um registo para esta atividade. Contacta o treinador."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "O período de registo de presenças não está disponível ou a atividade deixou de ser válida."}`<br><br>OR<br><br>**Code:** 409<br>**Content:** `{"mensagem": "Já existe um registo de presença para esta atividade."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao registar presença."}` |
| **Sample Call** | `curl -X POST -H "Authorization: Bearer <token da atleta>" -H "Content-Type: application/json" -d '{"codigoQR": "490AC63D84EA"}' http://localhost:3000/api/presencas/registar` |
| **Notes** | Só para atletas. O registo só é aceite entre 60 minutos antes do início e 120 minutos depois. |

### 28. Mostrar as presenças de uma atividade

| | |
|---|---|
| **Title** | Mostrar as presenças de uma atividade. Devolve o resumo (presentes, ausentes, justificadas) e o estado de cada atleta. |
| **URL** | `/api/presencas/atividade/:idAtividade` |
| **Method** | `GET` |
| **URL Params** | **Required:**<br>`idAtividade=[integer]` — id da atividade. Exemplo: `idAtividade=14` |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `{"atividade": {"id_atividade": 14, "id_equipa": 2, "id_estado_atividade": 4, "adversario": null, "tipo": "treino", "local": "Ginásio", "data_inicio": "2026-09-01 19:30:00", "data_fim": "2026-09-01 20:30:00", "permite_edicao": 1}, "resumo": {"total_atletas": 27, "presentes": 22, "ausentes": 1, "justificadas": 4, "sem_registo": 0}, "atletas": [{"id_atleta": 7, "nome": "Ines Pereira", "numero_camisola": 1, "posicao": "Guarda-redes", "id_presenca": 172, "id_estado_presenca": 1, "estado_presenca": "presente", "metodo": "manual", "data_hora_registo": "2026-11-29 11:35:59", "justificacao": null}, "..."]}` |
| **Error Response** | **Code:** 400<br>**Content:** `{"mensagem": "ID da atividade inválido."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não tens autorização para consultar esta atividade."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "Atividade não encontrada."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao consultar as presenças da atividade."}` |
| **Sample Call** | `curl -H "Authorization: Bearer <token do treinador>" http://localhost:3000/api/presencas/atividade/14` |
| **Notes** | Só para treinadores. |

### 29. Alterar a presença de uma atleta

| | |
|---|---|
| **Title** | Alterar a presença de uma atleta. O treinador marca presente, ausente ou falta justificada. |
| **URL** | `/api/presencas/atividade/:idAtividade/atleta/:idAtleta` |
| **Method** | `PUT` |
| **URL Params** | **Required:**<br>`idAtividade=[integer]` — id da atividade<br>`idAtleta=[integer]` — id da atleta |
| **Data Params** | `{ "id_estado_presenca": [integer], "justificacao": [string] }`<br>`id_estado_presenca` = 1 presente, 2 ausente, 3 justificada (a justificação é obrigatória no 3). |
| **Success Response** | **Code:** 200<br>**Content:** `{"mensagem": "Presença guardada com sucesso.", "presenca": {"id_presenca": 376, "id_atividade": 14, "id_atleta": 12, "id_estado_presenca": 3, "metodo": "manual", "data_hora_registo": "2026-12-11T14:47:50.000Z", "justificacao": "Consulta médica"}}` |
| **Error Response** | **Code:** 400<br>**Content:** `{"mensagem": "ID da atividade ou da atleta inválido."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Estado de presença inválido."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Justificação inválida."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "A justificação não pode ultrapassar 255 caracteres."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "É obrigatório indicar uma justificação."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não tens autorização para gerir esta atividade."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "Atividade não encontrada."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Esta atividade não permite alterações de presenças."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "A atleta não pertence à equipa à data desta atividade."}`<br><br>OR<br><br>**Code:** 409<br>**Content:** `{"mensagem": "Não foi possível confirmar a atualização da presença."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao guardar a presença."}` |
| **Sample Call** | `curl -X PUT -H "Authorization: Bearer <token do treinador>" -H "Content-Type: application/json" -d '{"id_estado_presenca": 3, "justificacao": "Consulta médica"}' http://localhost:3000/api/presencas/atividade/14/atleta/12` |
| **Notes** | Só para treinadores. |

---

## Formulários

### 30. Mostrar o estado dos formulários de uma atleta

| | |
|---|---|
| **Title** | Mostrar o estado dos formulários de uma atleta. Indica se cada formulário já foi preenchido e se ainda aceita respostas. |
| **URL** | `/api/formularios/atleta/:id/estado` |
| **Method** | `GET` |
| **URL Params** | **Required:**<br>`id=[integer]` — id da atleta. Exemplo: `id=12` |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `[ {"id_formulario": 3, "id_atividade": 85, "titulo": "Formulário Pré-Jogo", "tipo_formulario": "Pre", "data_limite": "2026-12-05T16:00:00.000Z", "id_equipa": 2, "preenchido": 0, "prazo_terminado": 1, "permite_resposta": 0}, ... ]` |
| **Error Response** | **Code:** 400<br>**Content:** `{"mensagem": "ID da atleta inválido."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não tens autorização para consultar estes formulários."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao consultar estado dos formulários."}` |
| **Sample Call** | `curl -H "Authorization: Bearer <token da atleta>" http://localhost:3000/api/formularios/atleta/12/estado` |
| **Notes** | Só para atletas (a própria). |

### 31. Mostrar os formulários de uma atividade

| | |
|---|---|
| **Title** | Mostrar os formulários de uma atividade. |
| **URL** | `/api/formularios/atividade/:id` |
| **Method** | `GET` |
| **URL Params** | **Required:**<br>`id=[integer]` — id da atividade. Exemplo: `id=85` |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `[ {"id_formulario": 3, "id_atividade": 85, "id_treinador": 1, "titulo": "Formulário Pré-Jogo", "descricao": "Como te sentes hoje?", "data_criacao": "2026-12-04T01:10:39.000Z", "data_limite": "2026-12-05T16:00:00.000Z", "tipo_formulario": "Pre"}, ... ]` |
| **Error Response** | **Code:** 400<br>**Content:** `{"mensagem": "ID da atividade inválido."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não tens autorização para consultar esta atividade."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao carregar formulários."}` |
| **Sample Call** | `curl -H "Authorization: Bearer <token do treinador>" http://localhost:3000/api/formularios/atividade/85` |
| **Notes** | — |

### 32. Mostrar quem preencheu os formulários de uma atividade

| | |
|---|---|
| **Title** | Mostrar quem preencheu os formulários de uma atividade. Para cada atleta, indica se preencheu o pré e o pós. |
| **URL** | `/api/formularios/treinador/:id/atividade/:idAtividade` |
| **Method** | `GET` |
| **URL Params** | **Required:**<br>`id=[integer]` — id do treinador<br>`idAtividade=[integer]` — id da atividade |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `[ {"id_atleta": 10, "nome": "Ana Carvalho", "pre_preenchido": 0, "pos_preenchido": 0, "existe_pre": 1, "existe_pos": 0}, ... ]` |
| **Error Response** | **Code:** 400<br>**Content:** `{"mensagem": "Identificadores inválidos."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não podes consultar formulários em nome de outro treinador."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não tens autorização para consultar esta atividade."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao consultar formulários das atletas."}` |
| **Sample Call** | `curl -H "Authorization: Bearer <token do treinador>" http://localhost:3000/api/formularios/treinador/1/atividade/85` |
| **Notes** | Só para treinadores. |

### 33. Mostrar as respostas de uma atleta a um formulário

| | |
|---|---|
| **Title** | Mostrar as respostas de uma atleta a um formulário. |
| **URL** | `/api/formularios/atividade/:idAtividade/atleta/:idAtleta/:tipo` |
| **Method** | `GET` |
| **URL Params** | **Required:**<br>`idAtividade=[integer]` — id da atividade<br>`idAtleta=[integer]` — id da atleta<br>`tipo=[Pre|Pos]` — tipo de formulário |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `[ {"id_atleta": 12, "nome": "Mariana Chibante", "id_formulario": 6, "tipo_formulario": "Pre", "id_pergunta": 55, "ordem": 1, "pergunta": "Vens Jogar?", "chave": "vaiParticipar", "tipo_resposta": "sim_nao", "valor_minimo": null, "valor_maximo": null, "opcoes": null, "valor_numero": 1, "valor_texto": null, "data_submissao": "2026-12-11T14:47:59.000Z"}, ... ]` |
| **Error Response** | **Code:** 400<br>**Content:** `{"mensagem": "Dados inválidos."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não tens autorização para consultar estas respostas."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "Não existem respostas disponíveis para esta consulta."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao consultar as respostas da atleta."}` |
| **Sample Call** | `curl -H "Authorization: Bearer <token do treinador>" http://localhost:3000/api/formularios/atividade/87/atleta/12/Pre` |
| **Notes** | Só para treinadores. |

### 34. Mostrar um formulário com as perguntas

| | |
|---|---|
| **Title** | Mostrar um formulário com as perguntas. |
| **URL** | `/api/formularios/:id` |
| **Method** | `GET` |
| **URL Params** | **Required:**<br>`id=[integer]` — id do formulário. Exemplo: `id=6` |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `{"formulario": {"id_formulario": 6, "id_atividade": 87, "id_treinador": 1, "titulo": "Formulário Pré-Jogo", "descricao": "Como te sentes hoje?", "data_criacao": "2026-12-11T14:47:59.000Z", "data_limite": "2026-12-19T14:00:00.000Z", "tipo_formulario": "Pre"}, "perguntas": [{"id_pergunta": 55, "id_formulario": 6, "ordem": 1, "texto": "Vens Jogar?", "tipo_resposta": "sim_nao", "chave": "vaiParticipar", "obrigatoria": 1, "valor_minimo": null, "valor_maximo": null, "opcoes": null, "condicao": null}, "..."]}` |
| **Error Response** | **Code:** 400<br>**Content:** `{"mensagem": "ID do formulário inválido."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "Formulário não encontrado."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não tens autorização para consultar este formulário."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao carregar formulário."}` |
| **Sample Call** | `curl -H "Authorization: Bearer <token da atleta>" http://localhost:3000/api/formularios/6` |
| **Notes** | — |

### 35. Submeter as respostas a um formulário

| | |
|---|---|
| **Title** | Submeter as respostas a um formulário. |
| **URL** | `/api/formularios/:id/respostas` |
| **Method** | `POST` |
| **URL Params** | **Required:**<br>`id=[integer]` — id do formulário. Exemplo: `id=6` |
| **Data Params** | `{ "idAtleta": [integer], "respostas": { "<chave da pergunta>": valor, ... } }`<br>Exemplo: `{ "idAtleta": 12, "respostas": { "vaiParticipar": true, "qualidadeSono": 4, "nivelStress": 2, ... } }` |
| **Success Response** | **Code:** 200<br>**Content:** `{"mensagem": "Formulário submetido com sucesso.", "totalRespostas": 10}` |
| **Error Response** | **Code:** 400<br>**Content:** `{"mensagem": "Resposta obrigatória: Qualidade do Sono"}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Dados do formulário inválidos."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não podes submeter respostas em nome de outra atleta."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "Formulário não encontrado."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não tens autorização para responder a este formulário."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao guardar formulário."}` |
| **Sample Call** | `curl -X POST -H "Authorization: Bearer <token da atleta>" -H "Content-Type: application/json" -d '{"idAtleta": 12, "respostas": {"vaiParticipar": true, "qualidadeSono": 4, "nivelStress": 2, "cansaco": 2, "doresMusculares": 1, "corUrina": 2, "faseCiclo": 2, "perdaSangue": 0, "sintomas": ["Sem sintomas"], "nivelProntidao": 5, "comentarios": ""}}' http://localhost:3000/api/formularios/6/respostas` |
| **Notes** | Só para atletas. Cada formulário só pode ser submetido uma vez. |

### 36. Criar um formulário para uma atividade

| | |
|---|---|
| **Title** | Criar um formulário para uma atividade. Cria o formulário pré ou pós com as perguntas predefinidas. |
| **URL** | `/api/formularios/atividade/:id/criar` |
| **Method** | `POST` |
| **URL Params** | **Required:**<br>`id=[integer]` — id da atividade. Exemplo: `id=87` |
| **Data Params** | `{ "tipoFormulario": [Pre|Pos], "dataLimite": [string AAAA-MM-DD HH:MM:SS] }` |
| **Success Response** | **Code:** 201<br>**Content:** `{"mensagem": "Formulário criado com sucesso.", "id_formulario": 6, "id_atividade": 87, "titulo": "Formulário Pré-Jogo", "tipo_formulario": "Pre", "data_limite": "2026-12-19 14:00:00", "total_perguntas": 12}` |
| **Error Response** | **Code:** 400<br>**Content:** `{"mensagem": "Identificadores inválidos."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "O tipo de formulário deve ser Pre ou Pos."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não tens autorização para criar formulários nesta atividade."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao criar formulário."}` |
| **Sample Call** | `curl -X POST -H "Authorization: Bearer <token do treinador>" -H "Content-Type: application/json" -d '{"tipoFormulario": "Pre", "dataLimite": "2026-12-19 14:00:00"}' http://localhost:3000/api/formularios/atividade/87/criar` |
| **Notes** | Só para treinadores. |

### 37. Análise coletiva de um formulário

| | |
|---|---|
| **Title** | Análise coletiva de um formulário. Devolve o resumo das respostas da equipa por pergunta. |
| **URL** | `/api/formularios/atividade/:id/analise/:tipo` |
| **Method** | `GET` |
| **URL Params** | **Required:**<br>`id=[integer]` — id da atividade<br>`tipo=[Pre|Pos]` — tipo de formulário |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `{"id_formulario": 6, "id_atividade": 87, "titulo": "Formulário Pré-Jogo", "tipo_formulario": "Pre", "resumo": {"total_atletas": 28, "preenchidos": 1, "pendentes": 27, "percentagem": 3.6}, "indicadores": {"vaiParticipar": {"pergunta": "Vens Jogar?", "tipo": "sim_nao", "total_respostas": 1, "bloqueado": false, "minimo_respostas": 1, "sim": 1, "nao": 0}, "qualidadeSono": {"pergunta": "Qualidade do Sono", "tipo": "escala", "total_respostas": 1, "bloqueado": true, "minimo_respostas": 5, "media": null, "minimo": 1, "maximo": 5}, "nivelStress": {"pergunta": "Nível de Stress", "tipo": "escala", "total_respostas": 1, "bloqueado": true, "minimo_respostas": 5, "media": null, "minimo": 1, "maximo": 5}, "cansaco": {"pergunta": "Cansaço", "tipo": "escala", "total_respostas": 1, "bloqueado": true, "minimo_respostas": 5, "media": null, "minimo": 1, "maximo": 5}, "doresMusculares": {"pergunta": "Dores Musculares", "tipo": "escala", "total_respostas": 1, "bloqueado": true, "minimo_respostas": 5, "media": null, "minimo": 1, "maximo": 5}, "nivelProntidao": {"pergunta": "Nível de Prontidão para o Treino/Jogo", "tipo": "escala", "total_respostas": 1, "bloqueado": true, "minimo_respostas": 5, "media": null, "minimo": 1, "maximo": 5}}}` |
| **Error Response** | **Code:** 400<br>**Content:** `{"mensagem": "Dados inválidos."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao consultar análise coletiva."}` |
| **Sample Call** | `curl -H "Authorization: Bearer <token do treinador>" http://localhost:3000/api/formularios/atividade/87/analise/Pre` |
| **Notes** | Só para treinadores. |

---

## Estatísticas

### 38. Estatísticas de uma atleta

| | |
|---|---|
| **Title** | Estatísticas de uma atleta. Totais da época e histórico jogo a jogo. |
| **URL** | `/api/estatisticas/atleta/:id` |
| **Method** | `GET` |
| **URL Params** | **Required:**<br>`id=[integer]` — id da atleta. Exemplo: `id=12` |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `{"id_atleta": 12, "estatisticas": {"jogos": 3, "minutos": 89, "golos": 0, "assistencias": 0, "cartoes_amarelos": 0, "cartoes_vermelhos": 0}, "historico": [{"id_atividade": 85, "data": "2026-12-05T16:00:00.000Z", "adversario": "FC Porto", "id_local": 1, "minutos_jogados": 24, "golos": 0, "assistencias": 0, "cartoes_amarelos": 0, "cartoes_vermelhos": 0, "distancia_km": null, "velocidade_max_kmh": null}, "..."], "assiduidade": {"total_registados": 51, "presencas": 44, "ausencias": 2, "justificadas": 5, "percentagem": 86}}` |
| **Error Response** | **Code:** 400<br>**Content:** `{"mensagem": "ID da atleta inválido."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não tens autorização para consultar estas estatísticas."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não tens autorização para consultar esta equipa."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não tens acesso a esta atleta."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Acesso não autorizado."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "Atleta não encontrada."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao consultar as estatísticas da atleta."}` |
| **Sample Call** | `curl -H "Authorization: Bearer <token da atleta>" http://localhost:3000/api/estatisticas/atleta/12` |
| **Notes** | — |

### 39. Estatísticas de uma equipa

| | |
|---|---|
| **Title** | Estatísticas de uma equipa. Vitórias, empates e derrotas e as melhores marcadoras. |
| **URL** | `/api/estatisticas/equipa/:idEquipa` |
| **Method** | `GET` |
| **URL Params** | **Required:**<br>`idEquipa=[integer]` — id da equipa. Exemplo: `idEquipa=2` |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `{"id_equipa": 2, "classificacao": {"jogos": 10, "vitorias": 3, "empates": 2, "derrotas": 5}, "marcadoras": [{"id_atleta": 10, "nome": "Ana Carvalho", "golos": 1, "assistencias": 0}, "..."], "resultados": [{"id_atividade": 86, "data": "2026-12-13T11:00:00", "adversario": "Marítimo", "golos_marcados": 2, "golos_sofridos": 1}, "..."]}` |
| **Error Response** | **Code:** 400<br>**Content:** `{"mensagem": "ID da equipa inválido."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não tens autorização para consultar esta equipa."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao consultar as estatísticas da equipa."}` |
| **Sample Call** | `curl -H "Authorization: Bearer <token do treinador>" http://localhost:3000/api/estatisticas/equipa/2` |
| **Notes** | — |

---

## Avisos

### 40. Mostrar os avisos de uma equipa

| | |
|---|---|
| **Title** | Mostrar os avisos de uma equipa. Os avisos fixados aparecem primeiro. |
| **URL** | `/api/avisos/equipa/:idEquipa` |
| **Method** | `GET` |
| **URL Params** | **Required:**<br>`idEquipa=[integer]` — id da equipa. Exemplo: `idEquipa=2` |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `[ {"id_aviso": 4, "id_equipa": 2, "id_treinador": 1, "nome_treinador": "Ruben Reboredo", "titulo": "Exames médicos", "mensagem": "Todas as atletas têm de entregar o exame médico até ao fim do mês.", "fixado": "S", "data_publicacao": "2026-12-01T10:00:00.000Z"}, ... ]` |
| **Error Response** | **Code:** 400<br>**Content:** `{"mensagem": "ID da equipa inválido."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não tens autorização para consultar esta equipa."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao consultar os avisos."}` |
| **Sample Call** | `curl -H "Authorization: Bearer <token da atleta>" http://localhost:3000/api/avisos/equipa/2` |
| **Notes** | — |

### 41. Publicar um aviso para a equipa

| | |
|---|---|
| **Title** | Publicar um aviso para a equipa. |
| **URL** | `/api/avisos/equipa/:idEquipa` |
| **Method** | `POST` |
| **URL Params** | **Required:**<br>`idEquipa=[integer]` — id da equipa. Exemplo: `idEquipa=2` |
| **Data Params** | `{ "titulo": [string, máx. 100], "mensagem": [string], "fixado": [S|N, opcional] }` |
| **Success Response** | **Code:** 201<br>**Content:** `{"mensagem": "Aviso publicado com sucesso.", "id_aviso": 8}` |
| **Error Response** | **Code:** 403<br>**Content:** `{"mensagem": "Acesso reservado a treinadores."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "ID da equipa inválido."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Os dados do aviso são inválidos."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não tens autorização para publicar nesta equipa."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao publicar o aviso."}` |
| **Sample Call** | `curl -X POST -H "Authorization: Bearer <token do treinador>" -H "Content-Type: application/json" -d '{"titulo": "Treino adiado", "mensagem": "O treino de segunda passa para as 20h00.", "fixado": "N"}' http://localhost:3000/api/avisos/equipa/2` |
| **Notes** | Só para treinadores. |

### 42. Editar um aviso

| | |
|---|---|
| **Title** | Editar um aviso. |
| **URL** | `/api/avisos/:idAviso` |
| **Method** | `PUT` |
| **URL Params** | **Required:**<br>`idAviso=[integer]` — id do aviso |
| **Data Params** | `{ "titulo": [string, máx. 100], "mensagem": [string], "fixado": [S|N, opcional] }` |
| **Success Response** | **Code:** 200<br>**Content:** `{"mensagem": "Aviso atualizado com sucesso."}` |
| **Error Response** | **Code:** 400<br>**Content:** `{"mensagem": "ID do aviso inválido."}`<br><br>OR<br><br>**Code:** 400<br>**Content:** `{"mensagem": "Os dados do aviso são inválidos."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "Aviso não encontrado."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não tens autorização para editar este aviso."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "Não foi possível atualizar o aviso."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao editar o aviso."}` |
| **Sample Call** | `curl -X PUT -H "Authorization: Bearer <token do treinador>" -H "Content-Type: application/json" -d '{"titulo": "Treino adiado", "mensagem": "O treino de segunda passa para as 20h30.", "fixado": "S"}' http://localhost:3000/api/avisos/8` |
| **Notes** | Só para treinadores. |

### 43. Eliminar um aviso

| | |
|---|---|
| **Title** | Eliminar um aviso. |
| **URL** | `/api/avisos/:idAviso` |
| **Method** | `DELETE` |
| **URL Params** | **Required:**<br>`idAviso=[integer]` — id do aviso |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `{"mensagem": "Aviso eliminado com sucesso."}` |
| **Error Response** | **Code:** 400<br>**Content:** `{"mensagem": "ID do aviso inválido."}`<br><br>OR<br><br>**Code:** 404<br>**Content:** `{"mensagem": "Aviso não encontrado."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não tens autorização para eliminar este aviso."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao eliminar o aviso."}` |
| **Sample Call** | `curl -X DELETE -H "Authorization: Bearer <token do treinador>" http://localhost:3000/api/avisos/8` |
| **Notes** | Só para treinadores. |

---

## Notificações

### 44. Mostrar as notificações da equipa

| | |
|---|---|
| **Title** | Mostrar as notificações da equipa. Últimas respostas de disponibilidade, formulários e presenças das atletas. |
| **URL** | `/api/notificacoes/equipa/:idEquipa` |
| **Method** | `GET` |
| **URL Params** | **Required:**<br>`idEquipa=[integer]` — id da equipa. Exemplo: `idEquipa=2` |
| **Data Params** | Nenhum. |
| **Success Response** | **Code:** 200<br>**Content:** `[ {"tipo": "disponibilidade", "mensagem": "Mariana Pinto respondeu à disponibilidade: Vou", "data_notificacao": "2026-12-18T00:00:00.000Z"}, ... ]` |
| **Error Response** | **Code:** 400<br>**Content:** `{"mensagem": "ID da equipa inválido."}`<br><br>OR<br><br>**Code:** 403<br>**Content:** `{"mensagem": "Não tens autorização para consultar esta equipa."}`<br><br>OR<br><br>**Code:** 500<br>**Content:** `{"mensagem": "Erro ao carregar notificações."}` |
| **Sample Call** | `curl -H "Authorization: Bearer <token do treinador>" http://localhost:3000/api/notificacoes/equipa/2` |
| **Notes** | Só para treinadores. |
