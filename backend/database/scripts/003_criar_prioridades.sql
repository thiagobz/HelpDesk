-- SQL Server. Execute no banco de destino, nunca em master.
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() IN (N'master', N'model', N'msdb', N'tempdb')
    THROW 51200, N'Selecione o banco da aplicacao antes de executar.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
    IF OBJECT_ID(N'dbo.Prioridades', N'U') IS NOT NULL
        THROW 51201, N'A tabela Prioridades ja existe. Revise o esquema; nao reaplique este script.', 1;
    CREATE TABLE dbo.[Prioridades] (
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Prioridades PRIMARY KEY,
        Nome nvarchar(30) COLLATE Latin1_General_100_CI_AS NOT NULL,
        CONSTRAINT UQ_Prioridades_Nome UNIQUE (Nome),
        CONSTRAINT CK_Prioridades_Nome_Preenchido CHECK (
            LEN(REPLACE(REPLACE(REPLACE(Nome,CHAR(9),''),CHAR(10),''),CHAR(13),'')) > 0)
    );
    SET IDENTITY_INSERT dbo.[Prioridades] ON;
    INSERT INTO dbo.[Prioridades] (Id,Nome) VALUES
        (1,N'Baixa'),
        (2,N'Média'),
        (3,N'Alta'),
        (4,N'Crítica');
    SET IDENTITY_INSERT dbo.[Prioridades] OFF;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
