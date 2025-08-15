-- Salt Rock Productions Database Setup Script

-- Drop database if exists and create new database
DROP DATABASE IF EXISTS salt_rock;
CREATE DATABASE salt_rock;
USE salt_rock;

-- Genre table
CREATE TABLE Genre (
    GenreID INT AUTO_INCREMENT PRIMARY KEY,
    GenreName VARCHAR(40) NOT NULL
);

-- Venue table
CREATE TABLE Venue (
    VenueID INT AUTO_INCREMENT PRIMARY KEY,
    VenueName VARCHAR(30) NOT NULL,
    VenueOwner VARCHAR(50),
    VenuePostcode VARCHAR(10),
    MaxGigCost DECIMAL(10, 2),
    MaxGigLength INT -- in whole hours
);

-- Act table
CREATE TABLE Act (
    ActID INT AUTO_INCREMENT PRIMARY KEY,
    ActName VARCHAR(50) NOT NULL,
    ActBio TEXT,
    GigRateperhr DECIMAL(10, 2)
);

-- Member table
CREATE TABLE Member (
    MemberID INT AUTO_INCREMENT PRIMARY KEY,
    MemberName VARCHAR(40) NOT NULL
);

-- Song table
CREATE TABLE Song (
    SongID INT AUTO_INCREMENT PRIMARY KEY,
    SongTitle VARCHAR(75) NOT NULL,
    SongLength TIME, -- in minutes and seconds
    SongYear INT,
    SongLyrics TEXT,
    NumPlays INT DEFAULT 0,
    ActID INT,
    FOREIGN KEY (ActID) REFERENCES Act(ActID) ON DELETE CASCADE
);

-- User table
CREATE TABLE User (
    UserID INT AUTO_INCREMENT PRIMARY KEY,
    Username VARCHAR(50) NOT NULL,
    Email VARCHAR(100),
    Password VARCHAR(255) -- In a real app, would be hashed
);

-- Playlist table
CREATE TABLE Playlist (
    PlaylistID INT AUTO_INCREMENT PRIMARY KEY,
    PlaylistName VARCHAR(50) NOT NULL,
    UserID INT,
    FOREIGN KEY (UserID) REFERENCES User(UserID) ON DELETE CASCADE
);

-- Associative entities for many-to-many relationships

-- Act_Member (links Acts and Members)
CREATE TABLE Act_Member (
    ActID INT,
    MemberID INT,
    PRIMARY KEY (ActID, MemberID),
    FOREIGN KEY (ActID) REFERENCES Act(ActID) ON DELETE CASCADE,
    FOREIGN KEY (MemberID) REFERENCES Member(MemberID) ON DELETE CASCADE
);

-- Act_Genre (links Acts and Genres)
CREATE TABLE Act_Genre (
    ActID INT,
    GenreID INT,
    PRIMARY KEY (ActID, GenreID),
    FOREIGN KEY (ActID) REFERENCES Act(ActID) ON DELETE CASCADE,
    FOREIGN KEY (GenreID) REFERENCES Genre(GenreID) ON DELETE CASCADE
);

-- Song_Genre (links Songs and Genres)
CREATE TABLE Song_Genre (
    SongID INT,
    GenreID INT,
    PRIMARY KEY (SongID, GenreID),
    FOREIGN KEY (SongID) REFERENCES Song(SongID) ON DELETE CASCADE,
    FOREIGN KEY (GenreID) REFERENCES Genre(GenreID) ON DELETE CASCADE
);

-- User_Genre (links Users and Genres they like)
CREATE TABLE User_Genre (
    UserID INT,
    GenreID INT,
    PRIMARY KEY (UserID, GenreID),
    FOREIGN KEY (UserID) REFERENCES User(UserID) ON DELETE CASCADE,
    FOREIGN KEY (GenreID) REFERENCES Genre(GenreID) ON DELETE CASCADE
);

-- Venue_Genre (links Venues and Genres they accept)
CREATE TABLE Venue_Genre (
    VenueID INT,
    GenreID INT,
    PRIMARY KEY (VenueID, GenreID),
    FOREIGN KEY (VenueID) REFERENCES Venue(VenueID) ON DELETE CASCADE,
    FOREIGN KEY (GenreID) REFERENCES Genre(GenreID) ON DELETE CASCADE
);

-- Playlist_Song (links Playlists and Songs)
CREATE TABLE Playlist_Song (
    PlaylistID INT,
    SongID INT,
    PRIMARY KEY (PlaylistID, SongID),
    FOREIGN KEY (PlaylistID) REFERENCES Playlist(PlaylistID) ON DELETE CASCADE,
    FOREIGN KEY (SongID) REFERENCES Song(SongID) ON DELETE CASCADE
);

-- Gig_booking (links Acts and Venues for specific gigs)
CREATE TABLE Gig_booking (
    Act_ActID INT,
    venue_VenueID INT,
    StartTime DATETIME NOT NULL,
    EndTime DATETIME NOT NULL,
    PRIMARY KEY (Act_ActID, venue_VenueID, StartTime),
    FOREIGN KEY (Act_ActID) REFERENCES Act(ActID) ON DELETE CASCADE,
    FOREIGN KEY (venue_VenueID) REFERENCES Venue(VenueID) ON DELETE CASCADE,
    -- Ensure EndTime is after StartTime
    CONSTRAINT chk_time_validity CHECK (EndTime > StartTime),
    -- Ensure gig is within a single day
    CONSTRAINT chk_same_day CHECK (DATE(StartTime) = DATE(EndTime))
);

-- Insert data from CSV files

-- Insert Genre data
INSERT INTO Genre (GenreID, GenreName) VALUES
(1, 'Rock'),
(2, 'Pop'),
(3, 'Jazz'),
(4, 'Classical'),
(5, 'Hip-Hop'),
(6, 'Country'),
(7, 'Blues'),
(8, 'Electronic'),
(9, 'Reggae'),
(10, 'Metal'),
(11, 'R&B'),
(12, 'Folk'),
(13, 'Punk'),
(14, 'Soul'),
(15, 'Disco'),
(16, 'Funk'),
(17, 'Gospel'),
(18, 'Latin'),
(19, 'Indie'),
(20, 'K-Pop'),
(21, 'Ambient'),
(22, 'Psychedelic Rock'),
(23, 'Progressive Rock'),
(24, 'Bumpkin Bop'),
(25, 'Psychobilly'),
(26, 'Hillbilly');

-- Insert Venue data
INSERT INTO Venue (VenueID, VenueName, VenueOwner, VenuePostcode, MaxGigCost, MaxGigLength) VALUES
(1, 'O3 Arena', 'William Andrews', 'BT34 7AS', 2000.00, NULL),
(2, 'The Railway Arms', 'Nita Patel', 'BS7 8EY', 500.00, NULL),
(3, 'We Are Jazz', 'Ian Stewart', 'NW17EJ', 5000.00, NULL),
(4, 'The Harmony Hall', 'Edward Harmon', 'WC2N 5DU', 7000.00, NULL),
(5, 'Groove Garden', 'Lily Green', 'BS1 5UH', 800.00, NULL),
(6, 'The Beat Basement', 'Max Turner', 'M1 1AE', 2500.00, NULL),
(7, 'Melody Mansion', 'Fiona Macleod', 'EH1 2NG', 3000.00, NULL),
(8, 'Sonic Santuary', 'Jamal Harris', 'B1 1AA', 950.00, NULL),
(9, 'Bike Ride To The Moon', 'Sir Brian Andrews', 'W1 7TR', 495.00, NULL),
(10, 'The Three Brooks', 'Yvonne Fleetwood', 'BS32 7ND', 250.00, NULL),
(11, 'The Rhythm Room', 'Chloe Bennett', 'BN1 1EE', 3000.00, NULL);

-- Insert User data
INSERT INTO User (UserID, Username) VALUES
(1, 'Eleanor Hayes'),
(2, 'Marcus Bennett'),
(3, 'Vito Salt'),
(4, 'Mohammed Khan'),
(5, 'Vivian Brookes'),
(6, 'Rida Hamid');

-- Insert Act data
INSERT INTO Act (ActID, ActName, ActBio, GigRateperhr) VALUES
(1, 'The Beatles', NULL, 1000000.00),
(2, 'The Rolling Stones', NULL, 200000.00),
(3, 'The Beach Boys', NULL, NULL),
(4, 'Queen', NULL, NULL),
(5, 'Led Zeppelin', NULL, NULL),
(6, 'Pink Floyd', NULL, NULL),
(7, 'Duran Duran', NULL, NULL),
(8, 'The Police', NULL, NULL),
(9, 'U2', NULL, NULL),
(10, 'Nirvana', NULL, NULL),
(11, 'R.E.M', NULL, NULL),
(12, 'Pearl Jam', NULL, NULL),
(13, 'Coldplay', NULL, NULL),
(14, 'Linkin Park', NULL, NULL),
(15, 'Green Day', NULL, NULL),
(16, 'Imagine Dragons', NULL, NULL),
(17, 'Twenty One Pilots', NULL, NULL),
(18, 'Arctic Monkeys', NULL, NULL),
(19, 'Billie Eilish', NULL, NULL),
(20, 'Tame Impala', NULL, NULL),
(21, 'The Weeknd', NULL, NULL),
(22, 'Neil Young', NULL, NULL),
(23, 'Bob Dylan', NULL, NULL),
(24, 'Lindsey Buckingham (solo)', NULL, NULL);

-- Insert Member data
INSERT INTO Member (MemberID, MemberName) VALUES
(1, 'John Lennon'),
(2, 'Paul McCartney'),
(3, 'George Harrison'),
(4, 'Ringo Starr'),
(5, 'Mick Jagger'),
(6, 'Keith Richards'),
(7, 'Neil Young'),
(8, 'Bob Dylan'),
(9, 'Lindsey Buckingham'),
(10, 'Mohammad Ahmad'),
(11, 'Ali Mohmamad'),
(12, 'Ahmad Ali'),
(13, 'Mahmoud Su'),
(14, 'Suliman Mo'),
(15, 'Mostafa Starrs'),
(16, 'Abed Shaalan'),
(17, 'Kahlan Mou'),
(18, 'Ahmad Mohammad'),
(19, 'Ali Mahmoud'),
(20, 'Mostafa Gaith'),
(21, 'Marwan Mo'),
(22, 'Allam Way'),
(23, 'Talha Zubair'),
(24, 'Hamza Suf'),
(25, 'Omar Mostafa'),
(26, 'Hussein Marr'),
(27, 'Hassan Zulf'),
(28, 'Karim Ka'),
(29, 'Jad Mez'),
(30, 'Ahmad Ahmad'),
(31, 'Mohammad Lmorr'),
(32, 'Sufian Saff'),
(33, 'Marwan Maa'),
(34, 'Moawia Suffian'),
(35, 'Zulfi Za'),
(36, 'Donald Donald');

-- Insert Song data
INSERT INTO Song (SongID, SongTitle, ActID) VALUES
(1, 'Hey Jude', 1),
(2, 'Paint It Black', 2),
(3, 'Good Vibrations', 3),
(4, 'Bohemian Rhapsody', 4),
(5, 'Stairway to Heaven', 5),
(6, 'Comfortably Numb', 6),
(7, 'Hungry Like the Wolf', 7),
(8, 'Every Breath You Take', 8),
(9, 'With or Without You', 9),
(10, 'Smells Like Teen Spirit', 10),
(11, 'Losing My Religion', 11),
(12, 'Alive', 12),
(13, 'Yellow', 13),
(14, 'In the End', 14),
(15, 'Boulevard of Broken Dreams', 15),
(16, 'Radioactive', 16),
(17, 'Stressed Out', 17),
(18, 'Do I Wanna Know?', 18),
(19, 'Bad Guy', 19),
(20, 'The Less I Know The Better', 20),
(21, 'Blinding Lights', 21);

-- Insert Gig_booking data
INSERT INTO Gig_booking (Act_ActID, venue_VenueID, StartTime, EndTime) VALUES
(1, 1, '2025-02-14 20:00:00', '2025-02-14 23:00:00'),
(1, 2, '2025-07-06 21:00:00', '2025-07-06 23:00:00'),
(2, 3, '2025-07-19 19:00:00', '2025-07-19 21:00:00'),
(2, 6, '2025-03-01 20:00:00', '2025-03-01 22:00:00');

-- Connect Acts to Members
-- The Beatles members
INSERT INTO Act_Member (ActID, MemberID) VALUES
(1, 1), -- John Lennon in The Beatles
(1, 2), -- Paul McCartney in The Beatles
(1, 3), -- George Harrison in The Beatles
(1, 4); -- Ringo Starr in The Beatles

-- The Rolling Stones members (just adding some - would need more in reality)
INSERT INTO Act_Member (ActID, MemberID) VALUES
(2, 5), -- Mick Jagger in The Rolling Stones
(2, 6); -- Keith Richards in The Rolling Stones

-- Solo acts
INSERT INTO Act_Member (ActID, MemberID) VALUES
(22, 7), -- Neil Young
(23, 8), -- Bob Dylan
(24, 9); -- Lindsey Buckingham (solo)

-- Add more act-member relationships for the other acts
-- For simplicity, adding random members to other acts
INSERT INTO Act_Member (ActID, MemberID) VALUES
(3, 10), (3, 11), (3, 12), -- The Beach Boys members
(4, 13), (4, 14), (4, 15), (4, 16), -- Queen members
(5, 17), (5, 18), (5, 19), (5, 20), -- Led Zeppelin members
(6, 21), (6, 22), (6, 23), (6, 24), -- Pink Floyd members
(7, 25), (7, 26), (7, 27), (7, 28), (7, 29), -- Duran Duran members
(8, 30), (8, 31), (8, 32), -- The Police members
(9, 33), (9, 34), (9, 35), (9, 36); -- U2 members

-- Connect Acts to Genres
-- The Beatles (Rock, Pop)
INSERT INTO Act_Genre (ActID, GenreID) VALUES
(1, 1), -- Rock
(1, 2); -- Pop

-- The Rolling Stones (Rock, Blues)
INSERT INTO Act_Genre (ActID, GenreID) VALUES
(2, 1), -- Rock
(2, 7); -- Blues

-- Add more act-genre connections
INSERT INTO Act_Genre (ActID, GenreID) VALUES
(3, 2), -- The Beach Boys (Pop)
(3, 1), -- The Beach Boys (Rock)
(4, 1), -- Queen (Rock)
(4, 2), -- Queen (Pop)
(5, 1), -- Led Zeppelin (Rock)
(5, 10), -- Led Zeppelin (Metal)
(6, 1), -- Pink Floyd (Rock)
(6, 23), -- Pink Floyd (Progressive Rock)
(7, 2), -- Duran Duran (Pop)
(7, 8), -- Duran Duran (Electronic)
(8, 1), -- The Police (Rock)
(8, 2), -- The Police (Pop)
(9, 1), -- U2 (Rock)
(9, 2), -- U2 (Pop)
(10, 1), -- Nirvana (Rock)
(10, 13), -- Nirvana (Punk)
(11, 1), -- R.E.M (Rock)
(11, 19), -- R.E.M (Indie)
(12, 1), -- Pearl Jam (Rock)
(12, 10), -- Pearl Jam (Metal)
(13, 1), -- Coldplay (Rock)
(13, 2), -- Coldplay (Pop)
(14, 1), -- Linkin Park (Rock)
(14, 10), -- Linkin Park (Metal)
(15, 1), -- Green Day (Rock)
(15, 13), -- Green Day (Punk)
(16, 1), -- Imagine Dragons (Rock)
(16, 2), -- Imagine Dragons (Pop)
(17, 1), -- Twenty One Pilots (Rock)
(17, 2), -- Twenty One Pilots (Pop)
(18, 1), -- Arctic Monkeys (Rock)
(18, 19), -- Arctic Monkeys (Indie)
(19, 2), -- Billie Eilish (Pop)
(19, 8), -- Billie Eilish (Electronic)
(20, 1), -- Tame Impala (Rock)
(20, 8), -- Tame Impala (Electronic)
(21, 2), -- The Weeknd (Pop)
(21, 11), -- The Weeknd (R&B)
(22, 1), -- Neil Young (Rock)
(22, 12), -- Neil Young (Folk)
(23, 1), -- Bob Dylan (Rock)
(23, 12), -- Bob Dylan (Folk)
(24, 1), -- Lindsey Buckingham (solo) (Rock)
(24, 2); -- Lindsey Buckingham (solo) (Pop)

-- Connect Songs to Genres
INSERT INTO Song_Genre (SongID, GenreID) VALUES
(1, 1), (1, 2), -- Hey Jude (Rock, Pop)
(2, 1), (2, 7), -- Paint It Black (Rock, Blues)
(3, 2), -- Good Vibrations (Pop)
(4, 1), (4, 23), -- Bohemian Rhapsody (Rock, Progressive Rock)
(5, 1), (5, 10), -- Stairway to Heaven (Rock, Metal)
(6, 1), (6, 23), -- Comfortably Numb (Rock, Progressive Rock)
(7, 2), (7, 8), -- Hungry Like the Wolf (Pop, Electronic)
(8, 1), (8, 2), -- Every Breath You Take (Rock, Pop)
(9, 1), (9, 2), -- With or Without You (Rock, Pop)
(10, 1), (10, 13), -- Smells Like Teen Spirit (Rock, Punk)
(11, 1), (11, 19), -- Losing My Religion (Rock, Indie)
(12, 1), (12, 10), -- Alive (Rock, Metal)
(13, 1), (13, 2), -- Yellow (Rock, Pop)
(14, 1), (14, 10), -- In the End (Rock, Metal)
(15, 1), (15, 13), -- Boulevard of Broken Dreams (Rock, Punk)
(16, 1), (16, 2), -- Radioactive (Rock, Pop)
(17, 1), (17, 2), -- Stressed Out (Rock, Pop)
(18, 1), (18, 19), -- Do I Wanna Know? (Rock, Indie)
(19, 2), (19, 8), -- Bad Guy (Pop, Electronic)
(20, 1), (20, 8), -- The Less I Know The Better (Rock, Electronic)
(21, 2), (21, 11); -- Blinding Lights (Pop, R&B)

-- Connect Venues to Genres
INSERT INTO Venue_Genre (VenueID, GenreID) VALUES
(1, 1), (1, 2), (1, 10), -- O3 Arena (Rock, Pop, Metal)
(2, 1), (2, 7), (2, 12), -- The Railway Arms (Rock, Blues, Folk)
(3, 3), (3, 7), (3, 14), -- We Are Jazz (Jazz, Blues, Soul)
(4, 3), (4, 4), (4, 12), -- The Harmony Hall (Jazz, Classical, Folk)
(5, 8), (5, 15), (5, 16), -- Groove Garden (Electronic, Disco, Funk)
(6, 5), (6, 11), (6, 18), -- The Beat Basement (Hip-Hop, R&B, Latin)
(7, 1), (7, 10), (7, 13), -- Melody Mansion (Rock, Metal, Punk)
(8, 1), (8, 19), (8, 22), -- Sonic Santuary (Rock, Indie, Psychedelic Rock)
(9, 1), (9, 2), (9, 19), -- Bike Ride To The Moon (Rock, Pop, Indie)
(10, 1), (10, 7), (10, 12), -- The Three Brooks (Rock, Blues, Folk)
(11, 2), (11, 8), (11, 20); -- The Rhythm Room (Pop, Electronic, K-Pop)

-- Connect Users to Genres (their preferences)
INSERT INTO User_Genre (UserID, GenreID) VALUES
(1, 1), (1, 2), (1, 10), -- Eleanor Hayes likes Rock, Pop, Metal
(2, 3), (2, 4), (2, 12), -- Marcus Bennett likes Jazz, Classical, Folk
(3, 1), (3, 2), (3, 19), -- Vito Salt likes Rock, Pop, Indie
(4, 5), (4, 11), (4, 18), -- Mohammed Khan likes Hip-Hop, R&B, Latin
(5, 8), (5, 15), (5, 16), -- Vivian Brookes likes Electronic, Disco, Funk
(6, 1), (6, 7), (6, 12); -- Rida Hamid likes Rock, Blues, Folk 