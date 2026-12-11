-- ЛР 26. Пользователи и права доступа (выполнять под sa)
USE master;
GO

-- 1. Имя входа на сервер (Login) с паролем SQL Server
CREATE LOGIN Labyntsev_Login
WITH PASSWORD = N'Labyntsev_Pass2026!',
     DEFAULT_DATABASE = ComponentShop,
     CHECK_EXPIRATION = OFF;
GO

USE ComponentShop;
GO

-- 2. Пользователь базы (User), связанный с именем входа
CREATE USER Labyntsev_User FOR LOGIN Labyntsev_Login;

-- роль db_datareader: чтение всех таблиц базы
ALTER ROLE db_datareader ADD MEMBER Labyntsev_User;

-- 3. Разрешить изменять комплектующие, запретить смотреть продажи
GRANT UPDATE ON dbo.Component TO Labyntsev_User;
DENY SELECT ON dbo.Sale TO Labyntsev_User;
GO
