# =====================================================
# Team Pulse - queries.sql
# Pesquisas mais relevantes sobre a base de dados team_pulse
# =====================================================

use team_pulse;

-- 1. Pesquisas simples

# Q01 Jogos agendados a partir de hoje
select id_atividade, adversario, data_hora_inicio
from atividade
where id_tipo_atividade = 2 and id_estado_atividade = 1 and data_hora_inicio >= now()
order by data_hora_inicio;

# Q02 Treinos de outubro de 2026 que têm observações do treinador
select id_atividade, data_hora_inicio, observacoes
from atividade
where id_tipo_atividade = 1
and data_hora_inicio between str_to_date('2026-10-01','%Y-%m-%d') and str_to_date('2026-10-31 23:59','%Y-%m-%d %H:%i')
and observacoes is not null
order by data_hora_inicio;

# Q03 Locais sem coordenadas GPS registadas
select nome, morada
from local
where latitude is null or longitude is null;

# Q04 Atletas cujo nome começa por M ou termina em a, ordenadas
select nome, email
from utilizador
where (nome like 'M%' or nome like '%a') and id_utilizador in (select id_utilizador from atleta)
order by nome;

-- 2. Funções de linha

# Q05 Idade de cada atleta e escalão etário
select u.nome, date_format(a.data_nascimento,'%d/%m/%Y') as nascimento,
	   timestampdiff(year, a.data_nascimento, now()) as idade,
	   case when timestampdiff(year, a.data_nascimento, now()) < 17 then 'Sub-17'
			when timestampdiff(year, a.data_nascimento, now()) < 19 then 'Sub-19'
			else 'Sénior' end as escalao_etario
from atleta a
inner join utilizador u on u.id_utilizador = a.id_utilizador
order by idade, u.nome;

# Q06 Calendário legível das atividades de dezembro (dia, hora e tipo)
select date_format(at.data_hora_inicio,'%d/%m') as dia, date_format(at.data_hora_inicio,'%H:%i') as hora,
	   upper(t.nome) as tipo, ifnull(at.adversario,'-') as adversario
from atividade at
inner join tipo_atividade t on t.id_tipo_atividade = at.id_tipo_atividade
where month(at.data_hora_inicio) = 12 and year(at.data_hora_inicio) = 2026
order by at.data_hora_inicio;

# Q07 Ficha curta de cada atleta (nome, número e posição numa só coluna)
select concat(u.nome, ' (#', coalesce(i.numero_camisola,'?'), ', ', coalesce(a.posicao_preferida,'sem posição'), ')') as ficha
from atleta a
inner join utilizador u on u.id_utilizador = a.id_utilizador
inner join inscricao i on i.id_atleta = a.id_utilizador and i.data_saida is null
order by i.numero_camisola;

# Q08 Resultado de cada jogo realizado escrito por extenso
select date_format(data_hora_inicio,'%d/%m/%Y') as data, adversario,
	   concat(golos_marcados,'-',golos_sofridos) as resultado,
	   case when golos_marcados > golos_sofridos then 'Vitória'
			when golos_marcados = golos_sofridos then 'Empate' else 'Derrota' end as desfecho
from atividade
where id_tipo_atividade = 2 and id_estado_atividade = 4
order by data_hora_inicio;

-- 3. Funções de grupo

# Q09 Número de atividades por tipo e estado
select t.nome as tipo, e.nome as estado, count(*) as total
from atividade at
inner join tipo_atividade t on t.id_tipo_atividade = at.id_tipo_atividade
inner join estado_atividade e on e.id_estado_atividade = at.id_estado_atividade
group by t.nome, e.nome
order by t.nome, e.nome;

# Q10 Golos marcados, sofridos e média por jogo da equipa
select count(*) as jogos, sum(golos_marcados) as marcados, sum(golos_sofridos) as sofridos,
	   avg(golos_marcados) as media_marcados, max(golos_sofridos) as maior_derrota_golos
from atividade
where id_tipo_atividade = 2 and id_estado_atividade = 4;

# Q11 Atletas com mais de 3 faltas (ausentes ou justificadas)
select u.nome, count(*) as faltas
from presenca p
inner join utilizador u on u.id_utilizador = p.id_atleta
where p.id_estado_presenca in (2,3)
group by u.nome
having count(*) > 3
order by faltas desc;

# Q12 Acontecimentos registados por tipo
select tipo, count(*) as total, min(minuto) as primeiro_minuto, max(minuto) as ultimo_minuto
from acontecimento_jogo
group by tipo
order by total desc;

# Q13 Respostas "Vou" e "Não vou" por jogo agendado
select at.adversario, d.resposta, count(*) as atletas
from disponibilidade d
inner join atividade at on at.id_atividade = d.id_atividade
group by at.adversario, d.resposta
order by at.adversario, d.resposta;

-- 4. Junção de tabelas

# Q14 Treinadores de cada equipa com a função
select e.nome as equipa, u.nome as treinador, et.funcao, t.qualificacao
from equipa_treinador et
inner join equipa e on e.id_equipa = et.id_equipa
inner join treinador t on t.id_utilizador = et.id_treinador
inner join utilizador u on u.id_utilizador = t.id_utilizador
where et.data_fim is null
order by e.nome, et.funcao;

# Q15 Titulares de cada jogo realizado
select at.adversario, date_format(at.data_hora_inicio,'%d/%m') as dia, u.nome as titular
from alinhamento_jogo al
inner join atividade at on at.id_atividade = al.id_atividade
inner join utilizador u on u.id_utilizador = al.id_atleta
where al.titular = 1
order by at.data_hora_inicio, u.nome;

# Q16 Substituições: quem saiu, quem entrou e em que minuto
select at.adversario, ac.minuto, us.nome as sai, ue.nome as entra
from acontecimento_jogo ac
inner join atividade at on at.id_atividade = ac.id_atividade
inner join utilizador us on us.id_utilizador = ac.id_atleta
inner join utilizador ue on ue.id_utilizador = ac.id_atleta_entra
where ac.tipo = 'Substituição'
order by at.data_hora_inicio, ac.minuto;

# Q17 Faltas justificadas com motivo, atividade e local
select u.nome, date_format(at.data_hora_inicio,'%d/%m/%Y') as dia, l.nome as local, p.justificacao
from presenca p
inner join utilizador u on u.id_utilizador = p.id_atleta
inner join atividade at on at.id_atividade = p.id_atividade
inner join local l on l.id_local = at.id_local
where p.id_estado_presenca = 3
order by at.data_hora_inicio, u.nome;

# Q18 Perguntas do formulário pré-jogo com o jogo a que pertence
select f.titulo, at.adversario, pe.ordem, pe.texto, pe.tipo_resposta
from pergunta pe
inner join formulario f on f.id_formulario = pe.id_formulario
inner join atividade at on at.id_atividade = f.id_atividade
order by f.id_formulario, pe.ordem;

-- 5. Subconsultas

# Q19 Atletas que marcaram golos acima da média de golos por atleta
select u.nome, sum(s.golos) as golos
from estatistica_jogo s
inner join utilizador u on u.id_utilizador = s.id_atleta
group by u.nome
having sum(s.golos) > (select avg(g.total) from (select sum(golos) as total from estatistica_jogo group by id_atleta) g)
order by golos desc;

# Q20 Atletas do plantel que nunca foram titulares
select u.nome
from inscricao i
inner join utilizador u on u.id_utilizador = i.id_atleta
where i.data_saida is null
and i.id_atleta not in (select id_atleta from alinhamento_jogo where titular = 1)
order by u.nome;

# Q21 Jogo com mais golos marcados
select adversario, date_format(data_hora_inicio,'%d/%m/%Y') as data, golos_marcados
from atividade
where id_tipo_atividade = 2
and golos_marcados = (select max(golos_marcados) from atividade where id_tipo_atividade = 2);

# Q22 Atletas que ainda não responderam à disponibilidade do próximo jogo
select u.nome
from inscricao i
inner join utilizador u on u.id_utilizador = i.id_atleta
where i.data_saida is null
and i.id_atleta not in (select d.id_atleta from disponibilidade d
						where d.id_atividade = (select min(id_atividade) from atividade
												where id_tipo_atividade = 2 and id_estado_atividade = 1 and data_hora_inicio >= now()))
order by u.nome;

-- 6. Pesquisas com views

# Q23 Classificação de marcadoras e assistências
select atleta, jogos, golos, assistencias
from v_estatisticas_atleta
where golos > 0 or assistencias > 0
order by golos desc, assistencias desc;

# Q24 Percentagem de assiduidade de cada atleta (piores primeiro)
select atleta, registos, presencas, 100 * presencas / registos as percentagem
from v_assiduidade_atleta
order by percentagem, atleta;

# Q25 Vitórias, empates e derrotas
select resultado, count(*) as jogos
from v_resultados_jogos
group by resultado;

# Q26 Plantel atual por posição
select posicao_preferida, count(*) as atletas, avg(idade) as idade_media
from v_plantel_atual
group by posicao_preferida
order by atletas desc;
