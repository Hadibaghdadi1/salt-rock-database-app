import mysql.connector
from mysql.connector import Error
import os
from datetime import datetime

def create_connection():
    """Create a connection to the MySQL database."""
    try:
        connection = mysql.connector.connect(
            host="localhost",
            user="root",  # Replace with your MySQL username
            password="",  # Replace with your MySQL password
            database="salt_rock"
        )
        if connection.is_connected():
            return connection
    except Error as e:
        print(f"Error connecting to MySQL: {e}")
        return None

def execute_query(connection, query, params=None):
    """Execute a query on the MySQL database."""
    try:
        cursor = connection.cursor(dictionary=True)
        if params:
            cursor.execute(query, params)
        else:
            cursor.execute(query)
        
        if query.strip().upper().startswith("SELECT"):
            result = cursor.fetchall()
            return result
        else:
            connection.commit()
            return cursor.rowcount
    except Error as e:
        print(f"Error executing query: {e}")
        return None
    finally:
        if 'cursor' in locals():
            cursor.close()

def clear_screen():
    """Clear the terminal screen."""
    os.system('cls' if os.name == 'nt' else 'clear')

def display_menu():
    """Display the main menu."""
    clear_screen()
    print("=" * 50)
    print("SALT ROCK PRODUCTIONS DATABASE APP")
    print("=" * 50)
    print("1. List artists suitable for a venue")
    print("2. List solo acts")
    print("3. List venues with acts from 3+ genres")
    print("4. Show members of non-solo acts")
    print("5. Calculate total gig cost")
    print("6. Add new act and members")
    print("0. Exit")
    print("=" * 50)
    return input("Enter your choice: ")

def list_artists_for_venue(connection):
    """List artists whose genres are suitable to perform at a chosen venue."""
    # Get venues for selection
    venues = execute_query(connection, "SELECT VenueID, VenueName FROM Venue")
    
    if not venues:
        print("No venues found in the database.")
        return
    
    print("\nAvailable Venues:")
    for i, venue in enumerate(venues, 1):
        print(f"{i}. {venue['VenueName']}")
    
    try:
        choice = int(input("\nSelect a venue (number): "))
        if choice < 1 or choice > len(venues):
            print("Invalid venue selection.")
            return
        
        selected_venue = venues[choice-1]
        
        # Query to find artists suitable for the venue based on genres
        query = """
        SELECT DISTINCT a.ActID, a.ActName
        FROM Act a
        JOIN Act_Genre ag ON a.ActID = ag.ActID
        JOIN Venue_Genre vg ON ag.GenreID = vg.GenreID
        WHERE vg.VenueID = %s
        """
        
        artists = execute_query(connection, query, (selected_venue['VenueID'],))
        
        if not artists:
            print(f"No artists found for venue {selected_venue['VenueName']}.")
            return
        
        print(f"\nArtists suitable for {selected_venue['VenueName']}:")
        for artist in artists:
            print(f"- {artist['ActName']}")
            
    except ValueError:
        print("Please enter a valid number.")
    
    input("\nPress Enter to continue...")

def list_solo_acts(connection):
    """Output at least 2 solo acts (including member's full name)."""
    query = """
    SELECT a.ActID, a.ActName, m.MemberName
    FROM Act a
    JOIN Act_Member am ON a.ActID = am.ActID
    JOIN Member m ON am.MemberID = m.MemberID
    GROUP BY a.ActID
    HAVING COUNT(am.MemberID) = 1
    LIMIT 10
    """
    
    solo_acts = execute_query(connection, query)
    
    if not solo_acts:
        print("No solo acts found in the database.")
        return
    
    print("\nSolo Acts:")
    for act in solo_acts:
        print(f"- {act['ActName']} (Member: {act['MemberName']})")
    
    input("\nPress Enter to continue...")

def list_venues_with_diverse_genres(connection):
    """List venues that have acts from 3 or more genres."""
    query = """
    SELECT v.VenueID, v.VenueName, COUNT(DISTINCT ag.GenreID) as GenreCount
    FROM Venue v
    JOIN Gig_booking gb ON v.VenueID = gb.venue_VenueID
    JOIN Act a ON gb.Act_ActID = a.ActID
    JOIN Act_Genre ag ON a.ActID = ag.ActID
    GROUP BY v.VenueID
    HAVING GenreCount >= 3
    """
    
    venues = execute_query(connection, query)
    
    if not venues:
        print("No venues with acts from 3 or more genres found.")
        return
    
    print("\nVenues with Acts from 3+ Genres:")
    for venue in venues:
        print(f"- {venue['VenueName']} (Genres: {venue['GenreCount']})")
    
    input("\nPress Enter to continue...")

def show_act_members(connection):
    """Show members of 2 non-solo acts."""
    # Get non-solo acts for selection
    query = """
    SELECT a.ActID, a.ActName, COUNT(am.MemberID) as MemberCount
    FROM Act a
    JOIN Act_Member am ON a.ActID = am.ActID
    GROUP BY a.ActID
    HAVING MemberCount > 1
    """
    
    non_solo_acts = execute_query(connection, query)
    
    if not non_solo_acts:
        print("No non-solo acts found in the database.")
        return
    
    print("\nNon-Solo Acts:")
    for i, act in enumerate(non_solo_acts, 1):
        print(f"{i}. {act['ActName']} ({act['MemberCount']} members)")
    
    try:
        choices = input("\nSelect 2 acts (numbers separated by space): ").split()
        if len(choices) != 2:
            print("Please select exactly 2 acts.")
            return
        
        act_ids = []
        for choice in choices:
            idx = int(choice) - 1
            if idx < 0 or idx >= len(non_solo_acts):
                print(f"Invalid act selection: {choice}")
                return
            act_ids.append(non_solo_acts[idx]['ActID'])
        
        # Query to get members of selected acts
        query = """
        SELECT a.ActID, a.ActName, m.MemberName
        FROM Act a
        JOIN Act_Member am ON a.ActID = am.ActID
        JOIN Member m ON am.MemberID = m.MemberID
        WHERE a.ActID IN (%s, %s)
        ORDER BY a.ActName, m.MemberName
        """
        
        members = execute_query(connection, query, tuple(act_ids))
        
        if not members:
            print("No members found for the selected acts.")
            return
        
        current_act = None
        for member in members:
            if current_act != member['ActName']:
                current_act = member['ActName']
                print(f"\nMembers of {current_act}:")
            print(f"- {member['MemberName']}")
            
    except ValueError:
        print("Please enter valid numbers.")
    
    input("\nPress Enter to continue...")

def calculate_gig_cost(connection):
    """Calculate total gig cost based on act's hourly rate and gig duration."""
    # Get acts for selection
    acts = execute_query(connection, "SELECT ActID, ActName, GigRateperhr FROM Act WHERE GigRateperhr IS NOT NULL")
    
    if not acts:
        print("No acts with gig rates found in the database.")
        return
    
    print("\nAvailable Acts:")
    for i, act in enumerate(acts, 1):
        print(f"{i}. {act['ActName']} (£{act['GigRateperhr']}/hr)")
    
    try:
        act_choice = int(input("\nSelect an act (number): "))
        if act_choice < 1 or act_choice > len(acts):
            print("Invalid act selection.")
            return
        
        selected_act = acts[act_choice-1]
        
        # Get venues for selection
        venues = execute_query(connection, "SELECT VenueID, VenueName, MaxGigCost FROM Venue")
        
        if not venues:
            print("No venues found in the database.")
            return
        
        print("\nAvailable Venues:")
        for i, venue in enumerate(venues, 1):
            max_cost = "Unknown" if venue['MaxGigCost'] is None else f"£{venue['MaxGigCost']}"
            print(f"{i}. {venue['VenueName']} (Max Cost: {max_cost})")
        
        venue_choice = int(input("\nSelect a venue (number): "))
        if venue_choice < 1 or venue_choice > len(venues):
            print("Invalid venue selection.")
            return
        
        selected_venue = venues[venue_choice-1]
        
        # Get start and end times
        print("\nEnter gig details (in whole hours):")
        start_hour = int(input("Start hour (0-23): "))
        end_hour = int(input("End hour (0-23): "))
        
        if start_hour < 0 or start_hour > 23 or end_hour < 0 or end_hour > 23:
            print("Invalid hour entered.")
            return
        
        if start_hour >= end_hour:
            print("End time must be after start time.")
            return
        
        # Calculate gig duration and cost
        duration = end_hour - start_hour
        total_cost = duration * selected_act['GigRateperhr']
        
        print(f"\nGig Cost Calculation:")
        print(f"Act: {selected_act['ActName']}")
        print(f"Venue: {selected_venue['VenueName']}")
        print(f"Duration: {duration} hours")
        print(f"Hourly Rate: £{selected_act['GigRateperhr']}")
        print(f"TOTAL_GIG_COST: £{total_cost}")
        
        # Check if cost exceeds venue's maximum
        if selected_venue['MaxGigCost'] is not None and total_cost > selected_venue['MaxGigCost']:
            print(f"\nWARNING: The total cost exceeds the venue's maximum (£{selected_venue['MaxGigCost']})!")
        
    except ValueError:
        print("Please enter valid numbers.")
    
    input("\nPress Enter to continue...")

def add_new_act_and_members(connection):
    """Add a new act and at least 2 members."""
    try:
        print("\nAdd New Act:")
        act_name = input("Act Name: ")
        act_bio = input("Act Bio (optional): ") or None
        
        try:
            gig_rate = float(input("Gig Rate per hour (£): "))
        except ValueError:
            gig_rate = None
            print("Invalid rate format. Setting to NULL.")
        
        # Insert new act
        act_query = """
        INSERT INTO Act (ActName, ActBio, GigRateperhr)
        VALUES (%s, %s, %s)
        """
        
        result = execute_query(connection, act_query, (act_name, act_bio, gig_rate))
        
        if result is None or result <= 0:
            print("Failed to add new act.")
            return
        
        # Get the new act ID
        new_act_id = execute_query(connection, "SELECT LAST_INSERT_ID() as id")[0]['id']
        
        print(f"\nAct '{act_name}' added successfully with ID {new_act_id}")
        
        # Add members
        print("\nAdd at least 2 members for this act:")
        
        # Option to create new members or use existing ones
        choice = input("Do you want to (1) create new members or (2) use existing members? ")
        
        if choice == "1":
            # Create new members
            for i in range(2):
                print(f"\nMember {i+1}:")
                member_name = input("Member Name: ")
                
                # Insert new member
                member_query = """
                INSERT INTO Member (MemberName)
                VALUES (%s)
                """
                
                result = execute_query(connection, member_query, (member_name,))
                
                if result is None or result <= 0:
                    print(f"Failed to add member {i+1}.")
                    continue
                
                # Get the new member ID
                new_member_id = execute_query(connection, "SELECT LAST_INSERT_ID() as id")[0]['id']
                
                # Link member to act
                link_query = """
                INSERT INTO Act_Member (ActID, MemberID)
                VALUES (%s, %s)
                """
                
                result = execute_query(connection, link_query, (new_act_id, new_member_id))
                
                if result is None or result <= 0:
                    print(f"Failed to link member {i+1} to act.")
                    continue
                
                print(f"Member '{member_name}' added and linked to act successfully.")
                
            # Ask if user wants to add more members
            more = input("\nDo you want to add more members? (y/n): ").lower()
            member_count = 2
            
            while more == 'y' and member_count < 10:
                member_name = input(f"\nMember {member_count+1} Name: ")
                
                # Insert new member
                result = execute_query(connection, "INSERT INTO Member (MemberName) VALUES (%s)", (member_name,))
                
                if result is None or result <= 0:
                    print(f"Failed to add member {member_count+1}.")
                    continue
                
                new_member_id = execute_query(connection, "SELECT LAST_INSERT_ID() as id")[0]['id']
                
                # Link member to act
                result = execute_query(connection, "INSERT INTO Act_Member (ActID, MemberID) VALUES (%s, %s)", 
                                    (new_act_id, new_member_id))
                
                if result is None or result <= 0:
                    print(f"Failed to link member {member_count+1} to act.")
                    continue
                
                print(f"Member '{member_name}' added and linked to act successfully.")
                member_count += 1
                
                if member_count < 10:
                    more = input("\nDo you want to add more members? (y/n): ").lower()
                else:
                    print("Maximum number of members reached.")
        
        elif choice == "2":
            # Use existing members
            # Get list of available members
            members = execute_query(connection, "SELECT MemberID, MemberName FROM Member")
            
            if not members:
                print("No existing members found. Please create new members.")
                return
            
            print("\nAvailable Members:")
            for i, member in enumerate(members, 1):
                print(f"{i}. {member['MemberName']}")
            
            for i in range(2):
                try:
                    member_choice = int(input(f"\nSelect member {i+1} (number): "))
                    if member_choice < 1 or member_choice > len(members):
                        print("Invalid member selection.")
                        continue
                    
                    selected_member = members[member_choice-1]
                    
                    # Link member to act
                    link_query = """
                    INSERT INTO Act_Member (ActID, MemberID)
                    VALUES (%s, %s)
                    """
                    
                    result = execute_query(connection, link_query, (new_act_id, selected_member['MemberID']))
                    
                    if result is None or result <= 0:
                        print(f"Failed to link member {i+1} to act.")
                        continue
                    
                    print(f"Member '{selected_member['MemberName']}' linked to act successfully.")
                    
                except ValueError:
                    print("Please enter a valid number.")
            
            # Ask if user wants to add more members
            more = input("\nDo you want to add more members? (y/n): ").lower()
            member_count = 2
            
            while more == 'y' and member_count < 10:
                try:
                    print("\nAvailable Members:")
                    for i, member in enumerate(members, 1):
                        print(f"{i}. {member['MemberName']}")
                    
                    member_choice = int(input(f"\nSelect member {member_count+1} (number): "))
                    if member_choice < 1 or member_choice > len(members):
                        print("Invalid member selection.")
                        continue
                    
                    selected_member = members[member_choice-1]
                    
                    # Check if member is already linked to this act
                    check_query = """
                    SELECT COUNT(*) as count FROM Act_Member 
                    WHERE ActID = %s AND MemberID = %s
                    """
                    
                    count = execute_query(connection, check_query, 
                                        (new_act_id, selected_member['MemberID']))[0]['count']
                    
                    if count > 0:
                        print(f"Member '{selected_member['MemberName']}' is already linked to this act.")
                        continue
                    
                    # Link member to act
                    result = execute_query(connection, "INSERT INTO Act_Member (ActID, MemberID) VALUES (%s, %s)", 
                                        (new_act_id, selected_member['MemberID']))
                    
                    if result is None or result <= 0:
                        print(f"Failed to link member {member_count+1} to act.")
                        continue
                    
                    print(f"Member '{selected_member['MemberName']}' linked to act successfully.")
                    member_count += 1
                    
                    if member_count < 10:
                        more = input("\nDo you want to add more members? (y/n): ").lower()
                    else:
                        print("Maximum number of members reached.")
                    
                except ValueError:
                    print("Please enter a valid number.")
        
        else:
            print("Invalid choice. Returning to main menu.")
            return
        
        print(f"\nAct '{act_name}' with {member_count} members added successfully.")
        
    except Exception as e:
        print(f"Error adding new act and members: {e}")
    
    input("\nPress Enter to continue...")

def main():
    """Main application function."""
    connection = create_connection()
    if not connection:
        print("Failed to connect to the database. Please check your connection settings.")
        return
    
    try:
        while True:
            choice = display_menu()
            
            if choice == "1":
                list_artists_for_venue(connection)
            elif choice == "2":
                list_solo_acts(connection)
            elif choice == "3":
                list_venues_with_diverse_genres(connection)
            elif choice == "4":
                show_act_members(connection)
            elif choice == "5":
                calculate_gig_cost(connection)
            elif choice == "6":
                add_new_act_and_members(connection)
            elif choice == "0":
                print("Exiting application. Goodbye!")
                break
            else:
                print("Invalid choice. Please try again.")
                input("Press Enter to continue...")
    
    finally:
        if connection:
            connection.close()

if __name__ == "__main__":
    main() 