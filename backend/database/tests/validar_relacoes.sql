-- Executar APENAS em banco temporario criado para estes testes.
SET NOCOUNT ON;
SET XACT_ABORT OFF; -- Erros de integridade esperados nao devem invalidar toda a transacao.
IF DB_NAME() NOT LIKE N'HelpDeskScripts[_]Test[_]%'
    THROW 51300, N'Use um banco temporario com prefixo HelpDeskScripts_Test_.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
    IF (SELECT COUNT(*) FROM dbo.Categorias)<>4
       OR (SELECT COUNT(*) FROM dbo.Prioridades)<>4
       OR (SELECT COUNT(*) FROM dbo.[Status])<>5
        THROW 51301, N'Seeds inesperados.', 1;
    IF (SELECT COUNT(*) FROM sys.foreign_keys WHERE parent_object_id IN
        (OBJECT_ID('dbo.Chamados'),OBJECT_ID('dbo.Comentarios'))
        AND is_disabled=0 AND is_not_trusted=0 AND delete_referential_action=0)<>7
        THROW 51302, N'Esperadas sete FKs habilitadas e confiaveis, sem cascata.', 1;
    INSERT dbo.Usuarios(Nome,Email,SenhaHash,Papel)
        VALUES(N'Teste relacional',N'relacional@teste.invalid',N'hash-apenas-para-teste',N'Solicitante');
    DECLARE @usuario int=SCOPE_IDENTITY();
    INSERT dbo.Chamados(Titulo,Descricao,CategoriaId,PrioridadeId,UsuarioSolicitanteId)
        VALUES(N'Teste',N'Descricao de teste',1,2,@usuario);
    DECLARE @chamado int=SCOPE_IDENTITY();
    INSERT dbo.Comentarios(ChamadoId,UsuarioId,Texto) VALUES(@chamado,@usuario,N'Comentario de teste');
    DECLARE @comentario int=SCOPE_IDENTITY();
    IF NOT EXISTS(SELECT 1 FROM dbo.Chamados WHERE Id=@chamado AND StatusId=1
        AND TecnicoResponsavelId IS NULL AND DataFechamento IS NULL
        AND Versao IS NOT NULL AND DataAbertura BETWEEN DATEADD(minute,-1,SYSUTCDATETIME()) AND SYSUTCDATETIME())
        THROW 51303, N'Defaults de chamado incorretos.', 1;
    DECLARE @casos TABLE(Id int IDENTITY,Nome nvarchar(100),SqlTexto nvarchar(1000),Erro int);
    INSERT @casos(Nome,SqlTexto,Erro) VALUES
    (N'FK categoria',N'UPDATE dbo.Chamados SET CategoriaId=2147483647 WHERE Id=@chamado',547),
    (N'FK prioridade',N'UPDATE dbo.Chamados SET PrioridadeId=2147483647 WHERE Id=@chamado',547),
    (N'FK status',N'UPDATE dbo.Chamados SET StatusId=2147483647 WHERE Id=@chamado',547),
    (N'FK solicitante',N'UPDATE dbo.Chamados SET UsuarioSolicitanteId=2147483647 WHERE Id=@chamado',547),
    (N'FK tecnico',N'UPDATE dbo.Chamados SET TecnicoResponsavelId=2147483647 WHERE Id=@chamado',547),
    (N'FK chamado do comentario',N'UPDATE dbo.Comentarios SET ChamadoId=2147483647 WHERE Id=@comentario',547),
    (N'FK autor',N'UPDATE dbo.Comentarios SET UsuarioId=2147483647 WHERE Id=@comentario',547),
    (N'Titulo vazio',N'UPDATE dbo.Chamados SET Titulo=N'' '' WHERE Id=@chamado',547),
    (N'Descricao vazia',N'UPDATE dbo.Chamados SET Descricao=N'''' WHERE Id=@chamado',547),
    (N'Comentario vazio',N'UPDATE dbo.Comentarios SET Texto=N'''' WHERE Id=@comentario',547),
    (N'Data invalida',N'UPDATE dbo.Chamados SET DataFechamento=DATEADD(day,-1,DataAbertura) WHERE Id=@chamado',547),
    (N'Exclusao de usuario vinculado',N'DELETE dbo.Usuarios WHERE Id=@usuario',547),
    (N'Exclusao de chamado com comentario',N'DELETE dbo.Chamados WHERE Id=@chamado',547),
    (N'Categoria duplicada',N'INSERT dbo.Categorias(Nome) VALUES(N''hardware'')',2627);
    DECLARE @i int=1,@max int=(SELECT COUNT(*) FROM @casos),@nome nvarchar(100),@sql nvarchar(1000),@erro int,@recebido int;
    WHILE @i<=@max
    BEGIN
        SELECT @nome=Nome,@sql=SqlTexto,@erro=Erro FROM @casos WHERE Id=@i;
        SET @recebido=0;
        BEGIN TRY
            EXEC sys.sp_executesql @sql,N'@chamado int,@usuario int,@comentario int',@chamado,@usuario,@comentario;
        END TRY
        BEGIN CATCH
            SET @recebido=ERROR_NUMBER();
            IF @recebido<>@erro THROW;
        END CATCH;
        IF @recebido<>@erro THROW 51304, N'Uma operacao invalida foi aceita.', 1;
        SELECT @nome AS Teste,N'PASS' AS Resultado;
        SET @i+=1;
    END;
    ROLLBACK TRANSACTION;
    SET XACT_ABORT ON;
    SELECT N'PASS: seeds, sete FKs, fluxo chamado/comentario e 14 rejeicoes. Dados de teste desfeitos.' AS Resultado;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    SET XACT_ABORT ON;
    THROW;
END CATCH;
