-- SQL Server. Execute no banco de destino, nunca em master.
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() IN (N'master', N'model', N'msdb', N'tempdb')
    THROW 51200, N'Selecione o banco da aplicacao antes de executar.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
    IF OBJECT_ID(N'dbo.Comentarios', N'U') IS NOT NULL
        THROW 51201, N'Comentarios ja existe. Revise o esquema antes de continuar.', 1;
    IF OBJECT_ID(N'dbo.Chamados', N'U') IS NULL OR OBJECT_ID(N'dbo.Usuarios', N'U') IS NULL
        THROW 51202, N'Crie Chamados e Usuarios primeiro.', 1;
    CREATE TABLE dbo.Comentarios (
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Comentarios PRIMARY KEY,
        ChamadoId int NOT NULL,
        UsuarioId int NOT NULL,
        Texto nvarchar(4000) NOT NULL,
        DataHora datetime2(7) NOT NULL CONSTRAINT DF_Comentarios_DataHora DEFAULT (SYSUTCDATETIME()),
        CONSTRAINT CK_Comentarios_Texto_Preenchido CHECK (
            LEN(REPLACE(REPLACE(REPLACE(Texto,CHAR(9),''),CHAR(10),''),CHAR(13),'')) > 0),
        CONSTRAINT FK_Comentarios_Chamados FOREIGN KEY (ChamadoId) REFERENCES dbo.Chamados(Id) ON DELETE NO ACTION,
        CONSTRAINT FK_Comentarios_Usuarios FOREIGN KEY (UsuarioId) REFERENCES dbo.Usuarios(Id) ON DELETE NO ACTION
    );
    CREATE INDEX IX_Comentarios_ChamadoId_DataHora ON dbo.Comentarios(ChamadoId,DataHora);
    CREATE INDEX IX_Comentarios_UsuarioId ON dbo.Comentarios(UsuarioId);

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
