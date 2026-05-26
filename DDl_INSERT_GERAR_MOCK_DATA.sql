-- -- TRUNCAR PARA REALIZAR INSERT
-- 	TRUNCATE TABLE 
--     RT_INFLUENCER_PLATAFORMA,
--     RT_INFLUENCER_NICHO,
--     TB_AVALIACAO,
--     TB_PAGAMENTO,
--     TB_METRICA,
--     TB_CONTEUDO_PUBLICADO,
--     TB_ENTREGAVEL,
--     TB_CONTRATO,
--     TB_CAMPANHA,
--     TB_INFLUENCER,
--     TB_MARCA,
--     TB_AGENCIA,
--     TB_PLATAFORMA,
--     DM_TP_ENTREGAVEL,
--     DM_NICHO,
--     DM_STATUS_CONTRATO,
--     DM_MOEDA
-- RESTART IDENTITY CASCADE;

	-- MOCK DATA - INSERT PARA CRIAÇAO DA TABELA
	
	-- 1-DOMINIOS 
	INSERT INTO DM_MOEDA (CO_MOEDA, NM_MOEDA, NM_SIMBOLO) VALUES
		('BRL', 'Real Brasileiro', 'R$'),
		('USD', 'Dólar Americano', 'US$'),
		('EUR', 'Euro', '€');
	
	INSERT INTO DM_STATUS_CONTRATO (CO_STATUS, NM_STATUS, NM_DESCRICAO) VALUES
		(1, 'Rascunho', 'Contrato em edição, não assinado'),
		(2, 'Ativo', 'Contrato vigente'),
		(3, 'Encerrado', 'Contrato finalização'),
		(4, 'Fitness', 'Academia, saúde, bem-estar'),
		(5, 'Gastronomia', 'Comidas, restaurantes, recado com sucesso'),
		(6, 'Cancelado', 'Contrato cancelado antes do fim');
	
	INSERT INTO DM_NICHO (CO_NICHO, NM_NICHO, NM_DESCRICAO) VALUES
		(1, 'Moda', 'Roupas, acessórios, estilo de vida'),
		(2, 'Tecnologia', 'Gadgets, software, inoveitas'),
		(5, 'Viagens', 'Turismo, roteiros, hospedagem'),
		(6, 'Beleza', 'Maquiagem, skincare, cosméticos'),
		(7, 'Games', 'Jogos, streaming, e-sports');
		
	INSERT INTO DM_NICHO (CO_NICHO, NM_NICHO, NM_DESCRICAO) VALUES
    (3, 'Fitness', 'Academia, saúde, bem-estar'),
    (4, 'Gastronomia', 'Comidas, restaurantes, receitas');
	
	INSERT INTO DM_TP_ENTREGAVEL (CO_TP_ENTREGAVEL, NM_TP, NM_DESCRICAO) VALUES
		(1, 'Post', 'Postagem estática no feed'),
		(2, 'Reel', 'Vídeo curto (reels)'),
		(3, 'Story', 'Story de 24h'),
		(4, 'Vídeo Longo', 'Vídeo para YouTube ou IGTV');
	
	-- 2 TABELAS AUXILIARES
	INSERT INTO TB_PLATAFORMA (NM_PLATAFORMA, NM_URL_BASE) VALUES
		('Instagram', 'https://instagram.com/'),
		('YouTube', 'https://youtube.com/'),
		('TikTok', 'https://tiktok.com/'),
		('Twitter', 'https://twitter.com/');
	
	--  AGENCIAS (GERAR 50 AGENCIAS)
	INSERT INTO TB_AGENCIA (NM_AGENCIA, NM_EMAIL, CODE_CNPJ)
	SELECT
		'Agência ' || i,
		'agencia' || i || '@exemplo.com',
		lpad(i::text, 14, '0') || '0001'  -- CNPJ GERADO UNICO
	FROM generate_series(1, 50) AS i;
	
	-- MARCAS (GERAR 200 MARCAS)
	INSERT INTO TB_MARCA (NM_MARCA, CODE_CNPJ, NM_SEGMENTO)
	SELECT
		'Marca ' || i,
		lpad(i::text, 14, '0') || '0002',
		CASE (i % 5)
			WHEN 0 THEN 'Tecnologia'
			WHEN 1 THEN 'Varejo'
			WHEN 2 THEN 'Alimentício'
			WHEN 3 THEN 'Automotivo'
			ELSE 'Serviços'
		END
	FROM generate_series(1, 200) AS i;
	
	-- INFLUENCERS (5000 GERADOS)
	INSERT INTO TB_INFLUENCER (NM_INFLUENCER, CODE_CPF, NM_EMAIL, DATE_NASCIMENTO, UID_AGENCIA)
	SELECT
		'Influencer ' || i,
		lpad(i::text, 11, '0'),  -- CPF UNICO PARA CADA INFLUENCER
		'inf' || i || '@exemplo.com',
		('1980-01-01'::date + (random() * 10000)::int * interval '1 day'),
		CASE WHEN random() < 0.7 THEN (random() * 49 + 1)::int ELSE NULL END  -- FAZ COM QUE 70%, TEM AGENCIA
	FROM generate_series(1, 5000) AS i;
	
	-- CAMPANHAS (1000 GERADAS)
	INSERT INTO TB_CAMPANHA (NM_CAMPANHA, UID_MARCA, DATE_INICIO, DATE_FIM, VL_ORCAMENTO, CO_MOEDA)
	SELECT
		'Campanha ' || i,
		floor(random() * 200) + 1,
		CURRENT_DATE - (random() * 365)::int,
		CURRENT_DATE + (random() * 180)::int,
		(random() * 50000 + 1000)::numeric(15,2),
		CASE floor(random() * 3)::int
			WHEN 0 THEN 'BRL'
			WHEN 1 THEN 'USD'
			ELSE 'EUR'
		END
	FROM generate_series(1, 1000) AS i;
	
	-- CONTRATOS 
	INSERT INTO TB_CONTRATO (UID_CAMPANHA, UID_INFLUENCER, DATE_ASSINATURA, DATE_VIGENCIA_FIM,
							 FLAG_EXCLUSIVIDADE, VL_CONTRATO, CO_MOEDA, CO_STATUS)
	SELECT
		(random() * 999 + 1)::int,
		(random() * 4999 + 1)::int,
		CURRENT_DATE - (random() * 90)::int,
		CURRENT_DATE + (random() * 120)::int,
		CASE WHEN random() < 0.3 THEN 'S' ELSE 'N' END,
		(random() * 20000 + 500)::numeric(15,2),
		CASE (random() * 2)::int WHEN 0 THEN 'BRL' WHEN 1 THEN 'USD' ELSE 'EUR' END,
		(random() * 3 + 1)::int  -- status entre 1 e 4
	FROM generate_series(1, 6000) AS i;
	
	-- ENTREGAVEIS
	INSERT INTO TB_ENTREGAVEL (UID_CONTRATO, CO_TP_ENTREGAVEL, NM_DESCRICAO, DATE_PRAZO, CO_STATUS)
	SELECT
		c.UID_CONTRATO,
		(random() * 3 + 1)::int,
		'Descrição do entregável ' || i,
		c.DATE_VIGENCIA_FIM - (random() * 30)::int,
		CASE (random() * 3)::int
			WHEN 0 THEN 'pendente'
			WHEN 1 THEN 'entregue'
			WHEN 2 THEN 'aprovado'
			ELSE 'rejeitado'
		END
	FROM TB_CONTRATO c
	CROSS JOIN generate_series(1, (random() * 4 + 1)::int) AS i
	LIMIT 15000;  -- APROXIMAR ATE 15000 ENTREGAVEIS
	
	-- CONTEÚDO PUBLICADO
	INSERT INTO TB_CONTEUDO_PUBLICADO (UID_ENTREGAVEL, UID_PLATAFORMA, NM_URL, DATETIME_PUBLICACAO)
	SELECT
		e.UID_ENTREGAVEL,
		(random() * 3 + 1)::int,
		'https://rede.com/post/' || e.UID_ENTREGAVEL,
		CURRENT_TIMESTAMP - (random() * 30 * interval '1 day')
	FROM TB_ENTREGAVEL e
	WHERE e.CO_STATUS IN ('entregue', 'aprovado')
	  AND random() < 0.7  -- 70% DOS CONTEUDOS VIRAR PUVLICADO
	LIMIT 8000;
	
	-- MÉTRICAS SNAPSHOT SEMNAL(INFLUENCER))
	INSERT INTO TB_METRICA (UID_INFLUENCER, UID_PLATAFORMA, DATETIME_COLETA, CNT_SEGUIDORES,
							CNT_CURTIDAS_MEDIA, CNT_COMENTARIOS_MEDIA, PC_TAXA_ENGAJAMENTO)
	SELECT
		i.UID_INFLUENCER,
		p.UID_PLATAFORMA,
		generate_series(
			CURRENT_DATE - interval '6 months',
			CURRENT_DATE,
			interval '1 week'
		) AS DATETIME_COLETA,
		(random() * 100000 + 1000)::int,
		(random() * 500 + 10)::numeric(10,2),
		(random() * 50 + 1)::numeric(10,2),
		(random() * 10)::numeric(5,2)
	FROM TB_INFLUENCER i
	CROSS JOIN TB_PLATAFORMA p
	WHERE i.UID_INFLUENCER <= 1000  
	ORDER BY i.UID_INFLUENCER, p.UID_PLATAFORMA, DATETIME_COLETA
	ON CONFLICT DO NOTHING;  
	
	-- PAGAMENTOS (
	INSERT INTO TB_PAGAMENTO (UID_CONTRATO, VL_ORIGINAL, CO_MOEDA_ORIGINAL, VL_CONVERTIDO,
							  VL_TAXA_CONVERSAO, DATETIME_PAGAMENTO, CO_STATUS)
	SELECT
		c.UID_CONTRATO,
		c.VL_CONTRATO / (random() * 3 + 1)::numeric,
		c.CO_MOEDA,
		c.VL_CONTRATO / (random() * 3 + 1)::numeric * 0.95,  -- CONVERTIDO SIMULACAO
		0.05 + random() * 0.1,
		c.DATE_ASSINATURA + (random() * (c.DATE_VIGENCIA_FIM - c.DATE_ASSINATURA))::int,
		CASE WHEN random() < 0.8 THEN 'A' ELSE 'P' END
	FROM TB_CONTRATO c
	CROSS JOIN generate_series(1, (random() * 2 + 1)::int)
	LIMIT 10000;
	
	-- AVALIAÇÕES (METADA RECEBE AVALIACAO)
	INSERT INTO TB_AVALIACAO (UID_CAMPANHA, TP_AVALIADOR, ID_AVALIADOR, VL_NOTA, NM_COMENTARIO)
	SELECT
		camp.UID_CAMPANHA,
		CASE WHEN random() < 0.5 THEN 'I' ELSE 'M' END,
		CASE WHEN random() < 0.5 THEN (random() * 4999 + 1)::int ELSE (random() * 199 + 1)::int END,
		(random() * 9 + 1)::int,
		'Comentário automático da avaliação.'
	FROM TB_CAMPANHA camp
	WHERE random() < 0.5
	LIMIT 500;
	
	-- 3. TABELAS ASSOCIATIVAS 
	-- RT_INFLUENCER_NICHO: cada influencer tem 1-3 nichos
	INSERT INTO RT_INFLUENCER_NICHO (UID_INFLUENCER, CO_NICHO)
	SELECT DISTINCT
		i.UID_INFLUENCER,
		(random() * 6 + 1)::int
	FROM TB_INFLUENCER i
	CROSS JOIN generate_series(1, (random() * 2 + 1)::int) AS g
	ON CONFLICT (UID_INFLUENCER, CO_NICHO) DO NOTHING;
	
	-- RT_INFLUENCER_PLATAFORMA: 
	INSERT INTO RT_INFLUENCER_PLATAFORMA (UID_INFLUENCER, UID_PLATAFORMA, NM_PERFIL_URL, CNT_SEGUIDORES_CONTRATO)
	SELECT
		i.UID_INFLUENCER,
		p.UID_PLATAFORMA,
		'https://' || lower(p.NM_PLATAFORMA) || '.com/' || i.NM_INFLUENCER,
		(random() * 50000 + 500)::int
	FROM TB_INFLUENCER i
	CROSS JOIN TB_PLATAFORMA p
	WHERE p.UID_PLATAFORMA <= 2  -- APENAS Instagram e YouTube 
	  AND random() < 0.3 
	ON CONFLICT (UID_INFLUENCER, UID_PLATAFORMA) DO NOTHING;
	
	-- VERIFICAÇÃO RÁPIDA 
	SELECT 'AGÊNCIAS' AS tabela, COUNT(*) FROM TB_AGENCIA
	UNION ALL SELECT 'INFLUENCERS', COUNT(*) FROM TB_INFLUENCER
	UNION ALL SELECT 'MARCAS', COUNT(*) FROM TB_MARCA
	UNION ALL SELECT 'CAMPANHAS', COUNT(*) FROM TB_CAMPANHA
	UNION ALL SELECT 'CONTRATOS', COUNT(*) FROM TB_CONTRATO
	UNION ALL SELECT 'ENTREGÁVEIS', COUNT(*) FROM TB_ENTREGAVEL
	UNION ALL SELECT 'CONTEÚDOS PUBLICADOS', COUNT(*) FROM TB_CONTEUDO_PUBLICADO
	UNION ALL SELECT 'MÉTRICAS', COUNT(*) FROM TB_METRICA
	UNION ALL SELECT 'PAGAMENTOS', COUNT(*) FROM TB_PAGAMENTO
	UNION ALL SELECT 'AVALIAÇÕES', COUNT(*) FROM TB_AVALIACAO
	UNION ALL SELECT 'INFLUENCER_NICHO', COUNT(*) FROM RT_INFLUENCER_NICHO
	UNION ALL SELECT 'INFLUENCER_PLATAFORMA', COUNT(*) FROM RT_INFLUENCER_PLATAFORMA;




	
	