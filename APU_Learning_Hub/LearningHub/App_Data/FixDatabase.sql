-- Run this script in your SQL Server Object Explorer
-- 1. Right-click on your Database (Database1.mdf)
-- 2. Select "New Query"
-- 3. Paste the code below and press the "Play" (Execute) button

ALTER TABLE Resources ADD ResourceType NVARCHAR(20) DEFAULT 'File';
ALTER TABLE Resources ADD ResourceUrl NVARCHAR(1000) NULL;
GO

-- Update existing rows to have a default value
UPDATE Resources SET ResourceType = 'File' WHERE ResourceType IS NULL;
GO
