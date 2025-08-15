# Salt Rock EARD Complete Implementation Guide

This guide provides comprehensive instructions for completing the Salt Rock Productions Entity-Attribute-Relationship Diagram (EARD) in DrawIO.

## File Setup

1. Open [draw.io](https://app.diagrams.net/)
2. Open your existing file: "Salt Rock - incomplete EARD (logical schema).drawio" 
3. Save a new copy as "Salt Rock - complete EARD (logical schema).drawio"

## Diagram Structure Overview

Your completed diagram will contain:
- 7 main entities (Genre, Venue, Act, Member, Song, User, Playlist)
- 7 junction tables for many-to-many relationships
- All required attributes with data types
- All relationships with proper cardinality notation
- Business rules documentation

## Step 1: Expand Existing Entities

### Act Table Expansion
1. Click on the Act table
2. Add additional rows by right-clicking → Insert Row After
3. Add these attributes:
   ```
   ActBio TEXT
   GigRateperhr DECIMAL(10,2)
   ```
4. The Act table should now contain:
   - PK: ActID INT
   - ActName VARCHAR(50)
   - ActBio TEXT
   - GigRateperhr DECIMAL(10,2)

### Venue Table Expansion
1. Click on the Venue table
2. Add additional rows
3. Add these attributes:
   ```
   VenueOwner VARCHAR(50)
   VenuePostcode VARCHAR(10)
   MaxGigCost DECIMAL(10,2)
   MaxGigLength INT
   ```
4. The Venue table should now contain:
   - PK: VenueID INT
   - VenueName VARCHAR(30)
   - VenueOwner VARCHAR(50)
   - VenuePostcode VARCHAR(10)
   - MaxGigCost DECIMAL(10,2)
   - MaxGigLength INT

### Song Table Expansion
1. Click on the Song table
2. Add additional rows
3. Add these attributes:
   ```
   SongLength TIME
   SongYear INT
   SongLyrics TEXT
   NumPlays INT DEFAULT 0
   FK: ActID INT (references Act)
   ```
4. For the foreign key, use "FK" in the left column
5. The Song table should now contain:
   - PK: SongID INT
   - SongTitle VARCHAR(75)
   - SongLength TIME
   - SongYear INT
   - SongLyrics TEXT
   - NumPlays INT
   - FK: ActID INT (references Act)

### User Table Expansion
1. Click on the User table
2. Add additional rows
3. Add these attributes:
   ```
   Email VARCHAR(100)
   Password VARCHAR(255)
   ```
4. The User table should now contain:
   - PK: UserID INT
   - Username VARCHAR(50)
   - Email VARCHAR(100)
   - Password VARCHAR(255)

## Step 2: Create New Entities

### Create Playlist Table
1. Add a new table using the table tool (look for a table icon in the left sidebar)
2. Set the table header to "Playlist"
3. Add these rows:
   ```
   PK: PlaylistID INT
   PlaylistName VARCHAR(50)
   FK: UserID INT (references User)
   ```
4. Position near the User table

### Create Junction Tables
Follow these steps for each junction table:

#### Act_Member Junction Table
1. Add a new table
2. Set the header to "Act_Member"
3. Add these rows:
   ```
   PK, FK: ActID INT (references Act)
   PK, FK: MemberID INT (references Member)
   ```
4. Position between Act and Member tables

#### Act_Genre Junction Table
1. Add a new table
2. Set the header to "Act_Genre"
3. Add these rows:
   ```
   PK, FK: ActID INT (references Act)
   PK, FK: GenreID INT (references Genre)
   ```
4. Position between Act and Genre tables

#### Song_Genre Junction Table
1. Add a new table
2. Set the header to "Song_Genre"
3. Add these rows:
   ```
   PK, FK: SongID INT (references Song)
   PK, FK: GenreID INT (references Genre)
   ```
4. Position between Song and Genre tables

#### User_Genre Junction Table
1. Add a new table
2. Set the header to "User_Genre"
3. Add these rows:
   ```
   PK, FK: UserID INT (references User)
   PK, FK: GenreID INT (references Genre)
   ```
4. Position between User and Genre tables

#### Venue_Genre Junction Table
1. Add a new table
2. Set the header to "Venue_Genre"
3. Add these rows:
   ```
   PK, FK: VenueID INT (references Venue)
   PK, FK: GenreID INT (references Genre)
   ```
4. Position between Venue and Genre tables

#### Playlist_Song Junction Table
1. Add a new table
2. Set the header to "Playlist_Song"
3. Add these rows:
   ```
   PK, FK: PlaylistID INT (references Playlist)
   PK, FK: SongID INT (references Song)
   ```
4. Position between Playlist and Song tables

#### Gig_booking Junction Table
1. Add a new table
2. Set the header to "Gig_booking"
3. Add these rows:
   ```
   PK, FK: Act_ActID INT (references Act)
   PK, FK: venue_VenueID INT (references Venue)
   PK: StartTime DATETIME
   EndTime DATETIME
   ```
4. Position between Act and Venue tables

## Step 3: Create Relationships with Proper Cardinality

In DrawIO, use the connector tool to create relationships. For crow's foot notation:

1. **One-to-Many (1:N) Relationship**
   - Connect from the "one" side with a single line
   - Connect to the "many" side with a crow's foot (three lines)

2. **One-to-One (1:1) Relationship**
   - Connect both sides with a single line

3. **Many-to-Many (M:N) Relationship**
   - Create through junction tables
   - Two One-to-Many relationships through the junction table

### Create These Relationships

#### Direct Relationships

1. **Act to Song (1:N)**: 
   - Connect Act.ActID to Song.ActID
   - Act side: single line (1)
   - Song side: crow's foot (N)
   - Meaning: "An Act has many Songs"

2. **User to Playlist (1:1)**:
   - Connect User.UserID to Playlist.UserID
   - Both sides: single line (1)
   - Meaning: "A User has one Playlist"

#### Junction Table Relationships

3. **Act to Member (M:N) via Act_Member**:
   - Connect Act.ActID to Act_Member.ActID (1:N)
   - Connect Member.MemberID to Act_Member.MemberID (1:N)
   - Meaning: "Acts have multiple Members, Members can be in multiple Acts"

4. **Act to Genre (M:N) via Act_Genre**:
   - Connect Act.ActID to Act_Genre.ActID (1:N)
   - Connect Genre.GenreID to Act_Genre.GenreID (1:N)
   - Meaning: "Acts can be in multiple Genres, Genres contain multiple Acts"

5. **Song to Genre (M:N) via Song_Genre**:
   - Connect Song.SongID to Song_Genre.SongID (1:N)
   - Connect Genre.GenreID to Song_Genre.GenreID (1:N)
   - Meaning: "Songs can have multiple Genres, Genres contain multiple Songs"

6. **User to Genre (M:N) via User_Genre**:
   - Connect User.UserID to User_Genre.UserID (1:N)
   - Connect Genre.GenreID to User_Genre.GenreID (1:N)
   - Meaning: "Users like multiple Genres, Genres are liked by multiple Users"

7. **Venue to Genre (M:N) via Venue_Genre**:
   - Connect Venue.VenueID to Venue_Genre.VenueID (1:N)
   - Connect Genre.GenreID to Venue_Genre.GenreID (1:N)
   - Meaning: "Venues accept multiple Genres, Genres are accepted at multiple Venues"

8. **Playlist to Song (M:N) via Playlist_Song**:
   - Connect Playlist.PlaylistID to Playlist_Song.PlaylistID (1:N)
   - Connect Song.SongID to Playlist_Song.SongID (1:N)
   - Meaning: "Playlists include multiple Songs, Songs can be in multiple Playlists"

9. **Act to Venue (M:N) via Gig_booking**:
   - Connect Act.ActID to Gig_booking.Act_ActID (1:N)
   - Connect Venue.VenueID to Gig_booking.venue_VenueID (1:N)
   - Meaning: "Acts perform at multiple Venues, Venues host multiple Acts"

## Step 4: Add Business Rules Documentation

1. Add a text box to your diagram
2. Insert this content:

```
Business Rules:
1. A User will be interested in different genres of music and will have a single Playlist of songs.
2. Acts (bands or solo) will make music across one or more genres.
3. Act Members need to be associated with Acts (one Member if solo).
4. Acts have at least one Song, and normally many songs.
5. Venues will book gigs directly from acts, but only acts that meet their chosen musical genres.
6. Each Act has an hourly gig rate in £ Sterling.
7. Songs are connected to Acts, and also Genres. Songs have length, year, lyrics and plays.
8. Songs can have one or many Genres.
9. Users can like zero or many Genres.
```

## Step 5: Final Formatting and Layout

1. Arrange entities for clarity
   - Main entities should be prominently positioned
   - Junction tables between the entities they connect
   - Related entities close to each other

2. Ensure all relationships are clearly visible
   - Minimize crossing lines
   - Use different colors for clarity if needed

3. Verify completeness
   - All entities present
   - All attributes included with proper data types
   - All relationships shown with correct cardinality
   - Business rules documented

## Verification Checklist

Use this checklist to verify your EARD is complete:

- [ ] Genre entity with all attributes
- [ ] Venue entity with expanded attributes
- [ ] Act entity with expanded attributes
- [ ] Member entity with attributes
- [ ] Song entity with expanded attributes
- [ ] User entity with expanded attributes
- [ ] New Playlist entity with attributes
- [ ] All 7 junction tables created
- [ ] All relationships drawn with proper cardinality notation
- [ ] Business rules documented
- [ ] Diagram is well-organized and readable

Save your completed diagram for inclusion in your assignment submission. 