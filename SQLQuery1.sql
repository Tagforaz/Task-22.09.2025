CREATE DATABASE Task22_09_2025
USE Task22_09_2025
CREATE TABLE Genders
(
Id INT PRIMARY KEY IDENTITY,
Name VARCHAR(6) NOT NULL
)

CREATE TABLE Users
(
Id INT PRIMARY KEY IDENTITY,
[Name] NVARCHAR(25) NOT NULL,
Surname NVARCHAR(25) NOT NULL,
Username VARCHAR(50) NOT NULL UNIQUE ,
[Password] VARCHAR(50) CHECK(LEN([Password])>=8)	NOT NULL,
UserGender INT FOREIGN KEY REFERENCES Genders(Id) NOT NULL
)
CREATE TABLE Artists
(
Id INT PRIMARY KEY IDENTITY,
[Name] NVARCHAR(25) NOT NULL,
Surname NVARCHAR(25) NOT NULL,
Birthday DATETIME NOT NULL,
ArtistGender INT FOREIGN KEY REFERENCES Genders(Id) NOT NULL
)
CREATE TABLE Categories
(
Id INT PRIMARY KEY IDENTITY,
[Name] NVARCHAR(50) UNIQUE NOT NULL 
)
CREATE TABLE Musics
(
Id INT PRIMARY KEY IDENTITY,
[Name] NVARCHAR(100) NOT NULL,
Duration INT CHECK(Duration>0) NOT NULL,
CategoryID INT FOREIGN KEY REFERENCES Categories(Id) NOT NULL,
ArtistID INT FOREIGN KEY REFERENCES Artists(Id) NOT NULL
)
CREATE TABLE Playlist 
(
UserID INT FOREIGN KEY REFERENCES Users(Id) NOT NULL,
MusicID INT FOREIGN KEY REFERENCES Musics(Id) NOT NULL
)
INSERT INTO Genders VALUES 
('Male'),('Female')
INSERT INTO Users VALUES
('Ferid','Aghayev','Fako34','adfsd42ddd',1),
('Gulshen','Aghayeva','Gulka43','ttttd42ddd',2),
('Albert','Ressamovic','Reska43','tt1111d42ddd',1),
('Ilkane','Meryemova','Ilkka43','tt333d42ddd',2)
INSERT INTO Artists VALUES 
('Muslum','Magomayev','1990-04-03',1),
('Qara','Qarayev','1970-02-01',1),
('Ag','Agayev','1970-02-01',1),
('Sari','Sarayeva','1970-02-01',2),
('Fira','Merova','1970-02-01',2),
('Bara','Balayev','1970-02-01',1)
INSERT INTO Categories VALUES
('Pop'),('Jazz'),('Rock'),('Techno'),('Trap'),('Phonk')
INSERT INTO Musics VALUES
('Azerbaycan',300,1,2),
('Baki',200,2,1),
('Mastaga',220,3,4),
('Tokyo',234,6,3),
('Novxani',330,4,5),
('Zira',450,5,6),
('Corat',340,4,4),
('Nardaran',700,5,4),
('Hovsan',320,2,5),
('Turkan',180,2,6)
INSERT INTO Playlist VALUES
(1,2),(2,1),(3,3),(4,5),(1,4),(2,6),(3,7),(4,8),(1,10),(2,9),(3,5),(1,7)

CREATE VIEW MusicDesc
AS
SELECT m.Name AS [Music Name],m.Duration AS [Music Duration],C.Name [Category Name],A.Name AS [Artist Name] FROM Musics AS m
JOIN Categories AS c
ON M.CategoryID = C.Id
JOIN Artists AS a
ON M.ArtistID=A.Id
SELECT * FROM MusicDesc

CREATE PROCEDURE usp_GetUserPlaylist @userid INT
AS
SELECT m.Name  FROM Playlist AS p
JOIN Musics AS m
ON m.Id=p.MusicID
WHERE P.UserID=@userid

EXEC  usp_GetUserPlaylist @userid=1
--Music, User və Category üçün müvafiq olaraq usp_CreateMusic, usp_CreateUser və usp_CreateCategory procedurlarini yazın.
CREATE FUNCTION Capitalize (@word NVARCHAR(100))
RETURNS NVARCHAR(100)
AS
BEGIN
SET @word=UPPER(LEFT(@word,1))+LOWER(SUBSTRING(@word,2,LEN(@word)-1))
RETURN @word
END

CREATE PROCEDURE usp_CreateMusic @name NVARCHAR(100),@duration INT,@categorID INT,@artistID INT
AS
SET @name=(SELECT dbo.Capitalize(@name))
INSERT INTO Musics VALUES (@name,@duration,@categorID,@artistID)

EXEC usp_CreateMusic 'tAFGa',254,1,5

CREATE PROCEDURE  usp_CreateUser @name NVARCHAR(25),@surname NVARCHAR(25),@username VARCHAR(50),@password VARCHAR(50),@userGender INT
AS
SET @name=(SELECT dbo.Capitalize(@name))
SET @surname=(SELECT dbo.Capitalize(@surname))
INSERT INTO Users VALUES (@name,@surname,@username,@password,@userGender)

EXEC usp_CreateUser 'Aliyar','MagaMed','Maga34','afaga131dcf',1

CREATE PROCEDURE usp_CreateCategory @name NVARCHAR(50)
AS
SET @name=(SELECT dbo.Capitalize(@name))
INSERT INTO Categories VALUES (@name)

EXEC usp_CreateCategory 'cLASSic'
--Function yazirsiz . Id qebul edir gonderilen Id-li Userin dinlediyi Ifacilarin sayini geriye qaytarir (Ifacilarin sayini mahnilarin yox)
CREATE FUNCTION GetUserArtist (@userID INT)
RETURNS INT
AS 
BEGIN
DECLARE  @count INT
SELECT @count =COUNT(*) FROM
(
SELECT m.ArtistID FROM Playlist p
JOIN Musics m 
ON m.Id = p.MusicID
WHERE p.UserID = @userID
GROUP BY m.ArtistID
) AS sub;
RETURN  @count;
END

SELECT  dbo.GetUserArtist(2)
--Mahnıları uzunluğuna görə sıralayın
SELECT m.Name AS [Music Name],m.Duration FROM Musics AS m
ORDER BY  m.Duration
--Saytda ən çox mahnı çıxaran ifaçını(ları) seçin (Komek ucun functionlar tapa bilersiz muxtelif cur yazmaq olur)
SELECT a.Name AS [Artist Name],COUNT(m.Id) AS [Music Count] FROM Artists AS a
JOIN Musics AS m
ON a.Id=m.ArtistID
GROUP BY a.Name
HAVING COUNT(m.Id) = (SELECT  MAX(MusicCount) FROM (SELECT COUNT(m2.Id) AS MusicCount FROM Musics m2 GROUP BY m2.ArtistID) AS sub)
--Users cedveline Trigger vasitesile SoftDelete mentiqini tetbiq edirsiz
ALTER TABLE Users
ADD IsDeleted BIT 

CREATE TRIGGER SoftDelete
ON Users
INSTEAD OF DELETE
AS
BEGIN
DECLARE @isDeleted BIT
DECLARE @id INT
SELECT @isDeleted=IsDeleted,@id=Id FROM DELETED
IF(@isDeleted=0 OR @isDeleted IS NULL)
	BEGIN
	 UPDATE Users SET IsDeleted=1 WHERE Id=@id
	END
ELSE
	BEGIN
	DELETE FROM Users WHERE Id=@id
	END
END

DELETE FROM Users WHERE Id=3