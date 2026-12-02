-- Somente leitura. Metadados de tabelas, colunas, FKs, CHECKs e indices.
SELECT t.name AS Tabela, c.name AS Coluna, TYPE_NAME(c.user_type_id) AS Tipo,
       c.max_length AS TamanhoBytes, c.is_nullable AS AceitaNulo
FROM sys.tables t JOIN sys.columns c ON c.object_id=t.object_id
WHERE t.schema_id=SCHEMA_ID('dbo') AND t.name IN
 ('Usuarios','Categorias','Prioridades','Status','Chamados','Comentarios')
ORDER BY t.name,c.column_id;
SELECT fk.name AS Relacao, OBJECT_NAME(fk.parent_object_id) AS TabelaFilha,
       pc.name AS ColunaFilha, OBJECT_NAME(fk.referenced_object_id) AS TabelaPai,
       rc.name AS ColunaPai, fk.delete_referential_action_desc AS Exclusao,
       fk.is_disabled, fk.is_not_trusted
FROM sys.foreign_keys fk
JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id=fk.object_id
JOIN sys.columns pc ON pc.object_id=fkc.parent_object_id AND pc.column_id=fkc.parent_column_id
JOIN sys.columns rc ON rc.object_id=fkc.referenced_object_id AND rc.column_id=fkc.referenced_column_id
WHERE fk.parent_object_id IN (OBJECT_ID('dbo.Chamados'),OBJECT_ID('dbo.Comentarios'));
SELECT OBJECT_NAME(parent_object_id) AS Tabela,name,definition,is_disabled,is_not_trusted
FROM sys.check_constraints WHERE parent_object_id IN
(OBJECT_ID('dbo.Usuarios'),OBJECT_ID('dbo.Categorias'),OBJECT_ID('dbo.Prioridades'),
 OBJECT_ID('dbo.Status'),OBJECT_ID('dbo.Chamados'),OBJECT_ID('dbo.Comentarios'));
SELECT OBJECT_NAME(object_id) AS Tabela,name,is_unique,is_disabled FROM sys.indexes
WHERE object_id IN (OBJECT_ID('dbo.Chamados'),OBJECT_ID('dbo.Comentarios'));
