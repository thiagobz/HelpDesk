-- Opcao para banco vazio sem EF Core. Se Usuarios ja existir, use migrations.
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() IN (N'master',N'model',N'msdb',N'tempdb')
    THROW 51200, N'Selecione o banco da aplicacao.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
    IF OBJECT_ID(N'dbo.Usuarios',N'U') IS NOT NULL
        THROW 51201, N'Usuarios ja existe. Nao recrie a tabela.', 1;
    CREATE TABLE dbo.Usuarios (
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Usuarios PRIMARY KEY,
        Nome nvarchar(150) NOT NULL,
        Email nvarchar(254) COLLATE Latin1_General_100_CI_AS NOT NULL,
        SenhaHash nvarchar(512) NOT NULL,
        Papel nvarchar(20) NOT NULL,
        Ativo bit NOT NULL CONSTRAINT DF_Usuarios_Ativo DEFAULT (1),
        DataCriacao datetime2(7) NOT NULL CONSTRAINT DF_Usuarios_DataCriacao DEFAULT (SYSUTCDATETIME())
    );
    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'dbo.Usuarios') AND name = N'CK_Usuarios_Nome_Preenchido')
        ALTER TABLE dbo.Usuarios WITH CHECK ADD CONSTRAINT CK_Usuarios_Nome_Preenchido
            CHECK (LEN(REPLACE(REPLACE(REPLACE(Nome, CHAR(9), ''), CHAR(10), ''), CHAR(13), '')) > 0);

    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'dbo.Usuarios') AND name = N'CK_Usuarios_Email_Normalizado')
        ALTER TABLE dbo.Usuarios WITH CHECK ADD CONSTRAINT CK_Usuarios_Email_Normalizado
            CHECK (LEN(REPLACE(REPLACE(REPLACE(Email, CHAR(9), ''), CHAR(10), ''), CHAR(13), '')) > 0
               AND Email COLLATE Latin1_General_100_BIN2 = LOWER(Email) COLLATE Latin1_General_100_BIN2
               AND DATALENGTH(Email) = DATALENGTH(LTRIM(RTRIM(Email))));

    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'dbo.Usuarios') AND name = N'CK_Usuarios_SenhaHash_Preenchido')
        ALTER TABLE dbo.Usuarios WITH CHECK ADD CONSTRAINT CK_Usuarios_SenhaHash_Preenchido
            CHECK (LEN(REPLACE(REPLACE(REPLACE(SenhaHash, CHAR(9), ''), CHAR(10), ''), CHAR(13), '')) > 0);

    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'dbo.Usuarios') AND name = N'CK_Usuarios_Papel_Valido')
        ALTER TABLE dbo.Usuarios WITH CHECK ADD CONSTRAINT CK_Usuarios_Papel_Valido
            CHECK (Papel COLLATE Latin1_General_100_BIN2 IN (N'Solicitante', N'Tecnico', N'Admin')
               AND DATALENGTH(Papel) = DATALENGTH(RTRIM(Papel)));

    IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.Usuarios') AND name = N'UX_Usuarios_Email')
        CREATE UNIQUE INDEX UX_Usuarios_Email ON dbo.Usuarios (Email);

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
