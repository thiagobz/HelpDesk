-- SQL Server. Execute no banco de destino, nunca em master.
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() IN (N'master', N'model', N'msdb', N'tempdb')
    THROW 51200, N'Selecione o banco da aplicacao antes de executar.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
    IF OBJECT_ID(N'dbo.Chamados', N'U') IS NOT NULL
        THROW 51201, N'Chamados ja existe. Revise o esquema antes de continuar.', 1;
    IF OBJECT_ID(N'dbo.Usuarios', N'U') IS NULL
       OR COL_LENGTH(N'dbo.Usuarios',N'Ativo') IS NULL
       OR OBJECT_ID(N'dbo.Categorias', N'U') IS NULL
       OR OBJECT_ID(N'dbo.Prioridades', N'U') IS NULL
       OR OBJECT_ID(N'dbo.Status', N'U') IS NULL
        THROW 51202, N'Crie Usuarios atualizado, Categorias, Prioridades e Status primeiro.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.[Status] WHERE Id=1 AND Nome=N'Aberto')
        THROW 51203, N'O status 1 deve ser Aberto para o default de novos chamados.', 1;
    CREATE TABLE dbo.Chamados (
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Chamados PRIMARY KEY,
        Titulo nvarchar(200) NOT NULL,
        Descricao nvarchar(4000) NOT NULL,
        CategoriaId int NOT NULL,
        PrioridadeId int NOT NULL,
        StatusId int NOT NULL CONSTRAINT DF_Chamados_StatusId DEFAULT (1),
        UsuarioSolicitanteId int NOT NULL,
        TecnicoResponsavelId int NULL,
        DataAbertura datetime2(7) NOT NULL CONSTRAINT DF_Chamados_DataAbertura DEFAULT (SYSUTCDATETIME()),
        DataFechamento datetime2(7) NULL,
        Versao rowversion NOT NULL,
        CONSTRAINT CK_Chamados_Titulo_Preenchido CHECK (
            LEN(REPLACE(REPLACE(REPLACE(Titulo,CHAR(9),''),CHAR(10),''),CHAR(13),'')) > 0),
        CONSTRAINT CK_Chamados_Descricao_Preenchida CHECK (
            LEN(REPLACE(REPLACE(REPLACE(Descricao,CHAR(9),''),CHAR(10),''),CHAR(13),'')) > 0),
        CONSTRAINT CK_Chamados_Datas CHECK (DataFechamento IS NULL OR DataFechamento >= DataAbertura),
        CONSTRAINT FK_Chamados_Categorias FOREIGN KEY (CategoriaId) REFERENCES dbo.Categorias(Id) ON DELETE NO ACTION,
        CONSTRAINT FK_Chamados_Prioridades FOREIGN KEY (PrioridadeId) REFERENCES dbo.Prioridades(Id) ON DELETE NO ACTION,
        CONSTRAINT FK_Chamados_Status FOREIGN KEY (StatusId) REFERENCES dbo.[Status](Id) ON DELETE NO ACTION,
        CONSTRAINT FK_Chamados_Solicitante FOREIGN KEY (UsuarioSolicitanteId) REFERENCES dbo.Usuarios(Id) ON DELETE NO ACTION,
        CONSTRAINT FK_Chamados_Tecnico FOREIGN KEY (TecnicoResponsavelId) REFERENCES dbo.Usuarios(Id) ON DELETE NO ACTION
    );
    CREATE INDEX IX_Chamados_CategoriaId ON dbo.Chamados(CategoriaId);
    CREATE INDEX IX_Chamados_PrioridadeId ON dbo.Chamados(PrioridadeId);
    CREATE INDEX IX_Chamados_StatusId_DataAbertura ON dbo.Chamados(StatusId,DataAbertura);
    CREATE INDEX IX_Chamados_Solicitante_DataAbertura ON dbo.Chamados(UsuarioSolicitanteId,DataAbertura);
    CREATE INDEX IX_Chamados_Tecnico_StatusId ON dbo.Chamados(TecnicoResponsavelId,StatusId);

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
