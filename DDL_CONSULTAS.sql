		-- CONSULTAS: INTERMEDIARIAS
		
		-- Q1. LISTAR CONTRATOS ATIVOS - NOME INFLUENCER, NOME CAMPANHA E VALOR
		SELECT 
			i.nm_influencer,
			c.nm_campanha,
			ct.vl_contrato,
			COUNT(ent.uid_entregavel) AS total_entregaveis
		FROM tb_contrato ct
		JOIN tb_influencer i ON ct.uid_influencer = i.uid_influencer
		JOIN tb_campanha c ON ct.uid_campanha = c.uid_campanha
		LEFT JOIN tb_entregavel ent ON ct.uid_contrato = ent.uid_contrato
		WHERE ct.co_status = 2  -- Ativo
		GROUP BY i.nm_influencer, c.nm_campanha, ct.vl_contrato
		ORDER BY ct.vl_contrato DESC;
		
		-- Q2. TOTAL SEGUIDORES MEDIA POR PLATAFORMA (INFLUENCERS COM AGENCIA)
		SELECT 
			p.nm_plataforma,
			COUNT(DISTINCT m.uid_influencer) AS qtd_influencers,
			AVG(m.cnt_seguidores)::int AS media_seguidores
		FROM tb_metrica m
		JOIN tb_influencer i ON m.uid_influencer = i.uid_influencer
		JOIN tb_plataforma p ON m.uid_plataforma = p.uid_plataforma
		WHERE i.uid_agencia IS NOT NULL
		GROUP BY p.nm_plataforma
		ORDER BY media_seguidores DESC;
		
		-- Q3. QUANTOS CONTRATOS CADA INFLUENCER TEM, MOSTRAR QUEM NAO TEM CONTRATO
		SELECT 
			i.nm_influencer,
			COUNT(ct.uid_contrato) AS num_contratos
		FROM tb_influencer i
		LEFT JOIN tb_contrato ct ON i.uid_influencer = ct.uid_influencer
		GROUP BY i.uid_influencer, i.nm_influencer
		ORDER BY num_contratos DESC;
		
		-- Q4. MEDIA NOTA AVALIACAO CAMPANHA
		SELECT 
			c.nm_campanha,
			ROUND(AVG(av.vl_nota), 2) AS nota_media,
			COUNT(av.uid_avaliacao) AS total_avaliacoes
		FROM tb_avaliacao av
		JOIN tb_campanha c ON av.uid_campanha = c.uid_campanha
		GROUP BY c.nm_campanha
		ORDER BY nota_media DESC;
		
		-- Q5. ENTREGAVEIS ATRASADOS (PRAZO < HOJE) POR CONTRATO
		SELECT 
			c.nm_campanha,
			ROUND(AVG(av.vl_nota), 2) AS nota_media,
			COUNT(av.uid_avaliacao) AS total_avaliacoes
		FROM tb_avaliacao av
		JOIN tb_campanha c ON av.uid_campanha = c.uid_campanha
		GROUP BY c.nm_campanha
		ORDER BY nota_media DESC;
		
		-- Q6. VALOR TOTAL PAGAMENTOS RECEBIDOS POR INFLUENCER, CONVERSAO BRL
		SELECT 
			i.nm_influencer,
			SUM(p.vl_convertido) AS total_brl
		FROM tb_pagamento p
		JOIN tb_contrato ct ON p.uid_contrato = ct.uid_contrato
		JOIN tb_influencer i ON ct.uid_influencer = i.uid_influencer
		WHERE p.co_status = 'A'  -- Pago
		GROUP BY i.nm_influencer
		ORDER BY total_brl DESC;
		
		-- Q7. CAMPANHA FINALIZADA COM NUMERO DE INFLUENCERS PRESENTES
		SELECT 
			c.nm_campanha,
			COUNT(DISTINCT ct.uid_influencer) AS num_influencers
		FROM tb_campanha c
		JOIN tb_contrato ct ON c.uid_campanha = ct.uid_campanha
		WHERE c.date_fim < CURRENT_DATE
		GROUP BY c.nm_campanha
		ORDER BY num_influencers DESC;
		
		-- Q8. NICHO MAIS POPULARES (QUANTIDADE DE INFLUENCERS POR NICHO)
		SELECT 
			n.nm_nicho,
			COUNT(rt.uid_influencer) AS qtd_influencers
		FROM rt_influencer_nicho rt
		JOIN dm_nicho n ON rt.co_nicho = n.co_nicho
		GROUP BY n.nm_nicho
		ORDER BY qtd_influencers DESC;
		
		-- Q9. CONTEUDO PUBLICADO EM 30 DIAS
		SELECT 
			p.nm_plataforma,
			COUNT(cp.uid_conteudo) AS total_publicacoes
		FROM tb_conteudo_publicado cp
		JOIN tb_plataforma p ON cp.uid_plataforma = p.uid_plataforma
		WHERE cp.datetime_publicacao >= CURRENT_DATE - INTERVAL '30 days'
		GROUP BY p.nm_plataforma;
		
		-- Q10. INFLUENCER SEM CONTRATOS
		SELECT 
			i.nm_influencer,
			COUNT(ct.uid_contrato) AS num_contratos
		FROM tb_influencer i
		LEFT JOIN tb_contrato ct ON i.uid_influencer = ct.uid_influencer
		GROUP BY i.nm_influencer
		HAVING COUNT(ct.uid_contrato) = 0;
		
		
		-- CONSULTAS AVANCADAS 
		
		-- Q1. TOP 3 INFLUENCES COM MIOR TAXA DE ENGAJAMENTO
		SELECT nm_influencer, taxa_media
	FROM (
		SELECT 
			i.nm_influencer,
			AVG(m.pc_taxa_engajamento) AS taxa_media,
			RANK() OVER (ORDER BY AVG(m.pc_taxa_engajamento) DESC) AS rank
		FROM tb_metrica m
		JOIN tb_influencer i ON m.uid_influencer = i.uid_influencer
		GROUP BY i.nm_influencer
	) sub
	WHERE rank < 3;
		
		-- Q2. EVOLUCAO MENSAL DE SEGUIDORES DE UM ID_INFLUENCER (UID=1)
		SELECT 
		i.nm_influencer,
		DATE_TRUNC('month', m.datetime_coleta) AS mes,
		AVG(m.cnt_seguidores) AS seguidores_medio,
		LAG(AVG(m.cnt_seguidores)) OVER (PARTITION BY i.uid_influencer ORDER BY DATE_TRUNC('month', m.datetime_coleta)) AS mes_anterior
	FROM tb_metrica m
	JOIN tb_influencer i ON m.uid_influencer = i.uid_influencer
	WHERE i.uid_influencer = 1   -- substitua por um ID real da sua base
	GROUP BY i.nm_influencer, i.uid_influencer, DATE_TRUNC('month', m.datetime_coleta)
	ORDER BY mes;
	
	--Q3. CONTRATOS COM VALOR ACIMA DA MEDIA DA CAMPANHA CORRESPONDENTE
	SELECT 
		ct.uid_contrato,
		c.nm_campanha,
		ct.vl_contrato,
		(SELECT AVG(vl_contrato) FROM tb_contrato WHERE uid_campanha = c.uid_campanha) AS media_campanha
	FROM tb_contrato ct
	JOIN tb_campanha c ON ct.uid_campanha = c.uid_campanha
	WHERE ct.vl_contrato > (SELECT AVG(vl_contrato) FROM tb_contrato WHERE uid_campanha = c.uid_campanha);
	
	-- Q4. INFLUENCERS QUE ATUAM EM MAIS DE 2 NICHOS 
	SELECT i.nm_influencer, COUNT(rt.co_nicho) AS qtd_nichos
	FROM tb_influencer i
	JOIN rt_influencer_nicho rt ON i.uid_influencer = rt.uid_influencer
	GROUP BY i.nm_influencer
	HAVING COUNT(rt.co_nicho) > 2;
	
	-- Q5. RANKING DE MARCAS POR TOTAL GASTOS EM CONTRATOS
	SELECT 
		m.nm_marca,
		SUM(ct.vl_contrato) AS total_gasto,
		RANK() OVER (ORDER BY SUM(ct.vl_contrato) DESC) AS rank
	FROM tb_marca m
	JOIN tb_campanha c ON m.uid_marca = c.uid_marca
	JOIN tb_contrato ct ON c.uid_campanha = ct.uid_campanha
	GROUP BY m.nm_marca;
	
	-- Q6. PORCENTUAL DE ENTREGAVEIS NO PRAZO VS ATRASADOS
	SELECT 
		CASE WHEN e.date_prazo >= cp.datetime_publicacao THEN 'No prazo' ELSE 'Atrasado' END AS situacao,
		COUNT(*) AS total,
		ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS percentual
	FROM tb_entregavel e
	JOIN tb_conteudo_publicado cp ON e.uid_entregavel = cp.uid_entregavel
	WHERE cp.datetime_publicacao IS NOT NULL
	GROUP BY situacao;
	
	-- Q7. MEDIA DE DIAS ENTRE ASSINATURA DE CONTRATO E PRIMEIRO PAGAMENTO
	SELECT 
		i.nm_influencer,
		AVG(p.primeiro_pagamento - ct.date_assinatura) AS media_dias
	FROM tb_contrato ct
	JOIN tb_influencer i ON ct.uid_influencer = i.uid_influencer
	JOIN LATERAL (
		SELECT MIN(datetime_pagamento) AS primeiro_pagamento
		FROM tb_pagamento
		WHERE uid_contrato = ct.uid_contrato AND co_status = 'A'
	) p ON true
	WHERE p.primeiro_pagamento IS NOT NULL
	GROUP BY i.nm_influencer;
	
	-- Q8. CAMPAHAS COM ORCAMENTO MAIOR QUE A MEDIA DAS CAMPANHAS DA MESMA MARCA
	SELECT 
	c.nm_campanha,
	c.vl_orcamento,
	m.nm_marca,
	(SELECT AVG(vl_orcamento) FROM tb_campanha WHERE uid_marca = m.uid_marca) AS media_marca
	FROM tb_campanha c
	JOIN tb_marca m ON c.uid_marca = m.uid_marca
	WHERE c.vl_orcamento > (SELECT AVG(vl_orcamento) FROM tb_campanha WHERE uid_marca = m.uid_marca);
	
	-- Q9. INFLUENCERS QUR TRABALHA COM MAIS DE 5 MARCAS DISTINTAS
	SELECT i.nm_influencer, COUNT(DISTINCT c.uid_marca) AS marcas_distintas
	FROM tb_influencer i
	JOIN tb_contrato ct ON i.uid_influencer = ct.uid_influencer
	JOIN tb_campanha c ON ct.uid_campanha = c.uid_campanha
	GROUP BY i.nm_influencer
	HAVING COUNT(DISTINCT c.uid_marca) > 5;
	
	-- Q10. RECEITA ACUMULADA TOTAL POR MES (PAGAMENTO EM BRL) ACUMULADO 
	SELECT 
	DATE_TRUNC('month', datetime_pagamento) AS mes,
	SUM(vl_convertido) AS receita_mes,
	SUM(SUM(vl_convertido)) OVER (ORDER BY DATE_TRUNC('month', datetime_pagamento)) AS receita_acumulada
	FROM tb_pagamento
	WHERE co_moeda_original = 'BRL' AND co_status = 'A'
	GROUP BY mes
	ORDER BY mes;
	
	-- Q11. TAXA DE APROVACAO ENTREGAVEIS POR CAMPANHA 
	SELECT 
	c.nm_campanha,
	COUNT(e.uid_entregavel) AS total_entregaveis,
	COUNT(CASE WHEN e.co_status = 'aprovado' THEN 1 END) AS aprovados,
	ROUND(100.0 * COUNT(CASE WHEN e.co_status = 'aprovado' THEN 1 END) / NULLIF(COUNT(e.uid_entregavel), 0), 2) AS taxa_aprovacao
	FROM tb_campanha c
	JOIN tb_contrato ct ON c.uid_campanha = ct.uid_campanha
	JOIN tb_entregavel e ON ct.uid_contrato = e.uid_contrato
	GROUP BY c.nm_campanha
	HAVING COUNT(e.uid_entregavel) > 0
	ORDER BY taxa_aprovacao DESC;
	
	-- Q12. MAIR ENGAJAMENTO POR PLATAFORMA (RANK POR PLATAFORMA
	SELECT 
	plataforma,
	nm_influencer,
	taxa_engajamento,
	rank
	FROM (
	SELECT 
		p.nm_plataforma AS plataforma,
		i.nm_influencer,
		AVG(m.pc_taxa_engajamento) AS taxa_engajamento,
		RANK() OVER (PARTITION BY p.nm_plataforma ORDER BY AVG(m.pc_taxa_engajamento) DESC) AS rank
	FROM tb_metrica m
	JOIN tb_influencer i ON m.uid_influencer = i.uid_influencer
	JOIN tb_plataforma p ON m.uid_plataforma = p.uid_plataforma
	GROUP BY p.nm_plataforma, i.nm_influencer
	) sub
	WHERE rank <= 3;
	
	-- Q13. MEDIA DE AVALIACAO POR TIPO DE AVALIADOR (INFLUENCER VS MARCA)
	SELECT 
	tp_avaliador,
	AVG(vl_nota) AS nota_media
	FROM tb_avaliacao
	GROUP BY tp_avaliador;
	
	-- Q14. CAMPANHA QUE NAO RECEBERAM NENHUMA AVALIACAO 
	SELECT c.nm_campanha
	FROM tb_campanha c
	WHERE NOT EXISTS (SELECT 1 FROM tb_avaliacao av WHERE av.uid_campanha = c.uid_campanha);
	
	-- Q15. EVOLUCAO MENSAL DO NUMERO DE CONTRATOS ATIVOS (ACUMULADO)
	SELECT 
	DATE_TRUNC('month', date_assinatura) AS mes,
	COUNT(uid_contrato) AS novos_contratos,
	SUM(COUNT(uid_contrato)) OVER (ORDER BY DATE_TRUNC('month', date_assinatura)) AS total_ativos_acumulado
	FROM tb_contrato
	WHERE co_status IN (1,2)  -- rascunho ou ativo
	GROUP BY mes
	ORDER BY mes;
	
	-- Q16. PAGEMENTO COM TAXA DE CONVERSAO ACIMA DA MEDIA GERAL
	SELECT 
	p.uid_pagamento,
	p.vl_taxa_conversao,
	ct.uid_contrato
	FROM tb_pagamento p
	JOIN tb_contrato ct ON p.uid_contrato = ct.uid_contrato
	WHERE p.vl_taxa_conversao > (SELECT AVG(vl_taxa_conversao) FROM tb_pagamento WHERE vl_taxa_conversao IS NOT NULL);
	
	-- Q17. CONTEUDO MAIS POPULAR (CURTIDA + COMENTARIO) POR PLATAFORMA (APROXIMADO COM METRICAS INFLUENCER)
	
	SELECT 
	p.nm_plataforma,
	cp.nm_url,
	(m.cnt_curtidas_media + m.cnt_comentarios_media) AS popularidade,
	RANK() OVER (PARTITION BY p.nm_plataforma ORDER BY (m.cnt_curtidas_media + m.cnt_comentarios_media) DESC) AS rank
	FROM tb_conteudo_publicado cp
	JOIN tb_plataforma p ON cp.uid_plataforma = p.uid_plataforma
	JOIN tb_entregavel e ON cp.uid_entregavel = e.uid_entregavel
	JOIN tb_contrato ct ON e.uid_contrato = ct.uid_contrato
	JOIN tb_metrica m ON ct.uid_influencer = m.uid_influencer AND cp.uid_plataforma = m.uid_plataforma
	WHERE m.cnt_curtidas_media IS NOT NULL
	GROUP BY p.nm_plataforma, cp.nm_url, m.cnt_curtidas_media, m.cnt_comentarios_media
	ORDER BY p.nm_plataforma, rank
	LIMIT 20;  -- LIMITE DE RESULTADO
	
	-- Q18. INFLUENCERS QUE MUDARAM DE AGENCIA (PELO MENOS UMA ALTERACAO)
	SELECT DISTINCT i.nm_influencer
	FROM tb_influencer i
	WHERE EXISTS (
	SELECT 1 FROM (
		SELECT uid_agencia,
			   LAG(uid_agencia) OVER (PARTITION BY uid_influencer ORDER BY uid_influencer) AS agencia_anterior
		FROM tb_influencer
	) hist
	WHERE hist.uid_agencia IS DISTINCT FROM hist.agencia_anterior
	);
	
	-- Q19. MARCA COM MAIOR (NOTA MEDIA / GASTO TOTAL)
	SELECT 
	m.nm_marca,
	SUM(ct.vl_contrato) AS total_gasto,
	AVG(av.vl_nota) AS nota_media,
	(AVG(av.vl_nota) / NULLIF(SUM(ct.vl_contrato), 0)) * 100000 AS roi_aproximado
	FROM tb_marca m
	JOIN tb_campanha c ON m.uid_marca = c.uid_marca
	JOIN tb_contrato ct ON c.uid_campanha = ct.uid_campanha
	LEFT JOIN tb_avaliacao av ON c.uid_campanha = av.uid_campanha AND av.tp_avaliador = 'M'
	GROUP BY m.nm_marca
	HAVING SUM(ct.vl_contrato) > 0
	ORDER BY roi_aproximado DESC;
	
	
	-- Q20. PAGAMENTOS PENDENTES COM MAIS DE 30 DIAS DO CONTRATO
	SELECT 
	i.nm_influencer,
	c.nm_campanha,
	ct.date_vigencia_fim,
	CURRENT_DATE - ct.date_vigencia_fim AS dias_atraso
	FROM tb_contrato ct
	JOIN tb_influencer i ON ct.uid_influencer = i.uid_influencer
	JOIN tb_campanha c ON ct.uid_campanha = c.uid_campanha
	LEFT JOIN tb_pagamento p ON ct.uid_contrato = p.uid_contrato AND p.co_status = 'P'
	WHERE (p.uid_pagamento IS NULL OR p.co_status = 'P')
	AND ct.date_vigencia_fim < CURRENT_DATE - INTERVAL '30 days';
	
	
