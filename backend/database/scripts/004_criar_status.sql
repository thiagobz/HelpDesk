-- SQL Server. Execute no banco de destino, nunca em master.
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() IN (N'master', N'model', N'msdb', N'tempdb')
    THROW 51200, N'Selecione o banco da aplicacao antes de executar.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
    IF OBJECT_ID(N'dbo.Status', N'U') IS NOT NULL
        THROW 51201, N'A tabela Status ja existe. Revise o esquema; nao reaplique este script.', 1;
    CREATE TABLE dbo.[Status] (
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Status PRIMARY KEY,
        Nome nvarchar(40) COLLATE Latin1_General_100_CI_AS NOT NULL,
        CONSTRAINT UQ_Status_Nome UNIQUE (Nome),
        CONSTRAINT CK_Status_Nome_Preenchido CHECK (
            LEN(REPLACE(REPLACE(REPLACE(Nome,CHAR(9),''),CHAR(10),''),CHAR(13),'')) > 0)
    );
    SET IDENTITY_INSERT dbo.[Status] ON;
    INSERT INTO dbo.[Status] (Id,Nome) VALUES
        (1,N'Aberto'),
        (2,N'Em andamento'),
        (3,N'Aguardando usuário'),
        (4,N'Resolvido'),
        (5,N'Fechado');
    SET IDENTITY_INSERT dbo.[Status] OFF;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
