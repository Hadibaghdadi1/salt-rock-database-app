# Salt Rock Productions Database Application

This is a database application for Salt Rock Productions, a fictional entertainment software company based in Emerson's Green, Bristol. The application manages music acts, venues, genres, and gig bookings through a MySQL database and Python interface.

## Project Structure

- `salt_rock_db_setup.sql`: SQL script to create and populate the database schema
- `salt_rock_app.py`: Python application for querying the database
- `nosql_essay.md`: Essay on NoSQL databases (Task 2)
- CSV files: Source data for various tables

## Database Schema

The database includes the following tables:
- Genre: Music genres
- Act: Bands and solo performers
- Member: Individual music artists
- Song: Music tracks
- User: System users
- Venue: Performance locations
- Gig_booking: Concert bookings
- Various associative tables for many-to-many relationships

## Setup Instructions

### Prerequisites
- Python 3.x
- MySQL Server
- MySQL Connector for Python

### Database Setup
1. Install MySQL Server if not already installed
2. Log in to MySQL and run the setup script:
```bash
mysql -u your_username -p < salt_rock_db_setup.sql
```

### Python Application Setup
1. Install the required Python packages:
```bash
pip install mysql-connector-python
```

2. Edit the database connection details in `salt_rock_app.py` to match your MySQL setup:
```python
connection = mysql.connector.connect(
    host="localhost",
    user="your_username",  # Replace with your MySQL username
    password="your_password",  # Replace with your MySQL password
    database="salt_rock"
)
```

3. Run the Python application:
```bash
python salt_rock_app.py
```

## Application Features

The application provides a menu-driven interface with the following features:
1. List artists suitable for a venue
2. List solo acts
3. List venues with acts from 3+ genres
4. Show members of non-solo acts
5. Calculate total gig cost
6. Add new act and members

## Task 2: NoSQL Essay

The file `nosql_essay.md` contains an essay discussing:
- Advantages and disadvantages of NoSQL databases
- Real-world scenarios where NoSQL databases are used
- How NoSQL techniques may have advantages for the Salt Rock scenario 