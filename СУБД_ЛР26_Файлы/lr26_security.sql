-- Задание 1. Имя входа с проверкой подлинности SQL Server
USE master;
CREATE LOGIN [Labyntsev_Login]
WITH PASSWORD = N'Labyntsev_Pass2026!',
     DEFAULT_DATABASE = [ComponentShop],
     CHECK_EXPIRATION = OFF,
     CHECK_POLICY = ON;
GO

SELECT CAST(name AS nvarchar(16)) AS [Имя входа],
       CAST(type_desc AS nvarchar(10)) AS [Тип],
       CAST(default_database_name AS nvarchar(17))
           AS [База по умолчанию],
       is_disabled AS [Отключено]
FROM sys.server_principals
WHERE name = N'Labyntsev_Login';
GO

-- Задание 2. Пользователь базы и роль только для чтения
USE [ComponentShop];
CREATE USER [Labyntsev_User] FOR LOGIN [Labyntsev_Login];
ALTER ROLE [db_datareader] ADD MEMBER [Labyntsev_User];
GO

SELECT CAST(u.name AS nvarchar(15)) AS [Пользователь],
       CAST(l.name AS nvarchar(16)) AS [Имя входа],
       CAST(r.name AS nvarchar(14)) AS [Роль]
FROM sys.database_principals AS u
JOIN sys.server_principals AS l ON l.sid = u.sid
JOIN sys.database_role_members AS m
     ON m.member_principal_id = u.principal_id
JOIN sys.database_principals AS r
     ON r.principal_id = m.role_principal_id
WHERE u.name = N'Labyntsev_User';
GO

-- Задание 3. Обновление только комплектующих,
-- запрет просмотра продаж
USE [ComponentShop];
GRANT UPDATE ON OBJECT::dbo.Component TO [Labyntsev_User];
DENY SELECT ON OBJECT::dbo.Sale TO [Labyntsev_User];
GO

SELECT CAST(OBJECT_NAME(p.major_id) AS nvarchar(10))
           AS [Таблица],
       CAST(p.permission_name AS nvarchar(8)) AS [Право],
       CAST(p.state_desc AS nvarchar(9)) AS [Состояние]
FROM sys.database_permissions AS p
JOIN sys.database_principals AS u
     ON u.principal_id = p.grantee_principal_id
WHERE u.name = N'Labyntsev_User' AND p.class = 1
ORDER BY [Таблица];
GO
