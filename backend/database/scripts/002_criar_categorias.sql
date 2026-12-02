-- SQL Server. Execute no banco de destino, nunca em master.
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() IN (N'master', N'model', N'msdb', N'tempdb')
    THROW 51200, N'Selecione o banco da aplicacao antes de executar.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
    IF OBJECT_ID(N'dbo.Categorias', N'U') IS NOT NULL
        THROW 51201, N'A tabela Categorias ja existe. Revise o esquema; nao reaplique este script.', 1;
    CREATE TABLE dbo.[Categorias] (
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Categorias PRIMARY KEY,
        Nome nvarchar(100) COLLATE Latin1_General_100_CI_AS NOT NULL,
        CONSTRAINT UQ_Categorias_Nome UNIQUE (Nome),
        CONSTRAINT CK_Categorias_Nome_Preenchido CHECK (
            LEN(REPLACE(REPLACE(REPLACE(Nome,CHAR(9),''),CHAR(10),''),CHAR(13),'')) > 0)
    );
    SET IDENTITY_INSERT dbo.[Categorias] ON;
    INSERT INTO dbo.[Categorias] (Id,Nome) VALUES
        (1,N'Hardware'),
        (2,N'Software'),
        (3,N'Rede'),
        (4,N'Acesso');
    SET IDENTITY_INSERT dbo.[Categorias] OFF;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
