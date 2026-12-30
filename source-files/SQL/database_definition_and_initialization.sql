-- Venues and Environment
If Object_Id('dbo.Dim_Venues', 'U') Is Null
Create Table Dim_Venues (
	VenueID Int Primary Key Identity(1,1),
	RaceTrackName Varchar(100),
	City Varchar(50),
	Country Varchar(50),
	CountryCode Varchar(3),
	WaterType Varchar(50),
	AvgWindSpeedKnots Decimal(4,2)
);

-- Teams
If Object_Id('dbo.Dim_Teams', 'U') Is Null
Create Table Dim_Teams (
	TeamID Int Primary Key Identity(1,1),
	Country Varchar(50),
	ThreeLetterCode Varchar(50),
);

-- Drivers
If Object_Id('dbo.Dim_Drivers', 'U') Is Null
Create Table Dim_Drivers (
	DriverID Int Primary Key Identity(1,1),
	DriverName Varchar(100),
	Nationality Varchar(50)
);

-- Events
If Object_Id('dbo.Dim_Events', 'U') Is Null
Create Table Dim_Events (
	EventID Int Primary Key Identity(1,1),
	VenueID Int Not Null Foreign Key References Dim_Venues(VenueID),
	Season Int Not Null,
	EventName Varchar(100) Not Null,
	EventDate Date Not Null
);

-- Individual Race Results (Core fact table)
If Object_Id('dbo.Fact_RaceResults', 'U') Is Null
Create Table Fact_RaceResults (
	ResultID Int Primary Key Identity (1,1),
	EventID Int Foreign Key References Dim_Events(EventID),
	RaceNumber Int, -- Fleet Race 1, 2, 3 ... or Grand Final (10)
	TeamID Int Foreign Key References Dim_Teams(TeamID),
	DriverID Int Foreign Key References Dim_Drivers(DriverID),
	FinishingPosition Int,
	PointsEarned Int
);


-- Retrieval test
Select *
From dbo.Dim_Events


-- Venues Data Population
Insert Into Dim_Venues (RaceTrackName, City, Country, CountryCode, WaterType, AvgWindSpeedKnots)
Values 
	('Mina Rashid', 'Dubai', 'United Arab Emirates', 'UAE', 'Harbor', 10.50),
	('Waitematā Harbour', 'Auckland', 'New Zealand', 'NZL', 'Harbor', 14.00),
	('Sydney Harbour', 'Sydney', 'Australia', 'AUS', 'Harbor', 13.50),
	('Port of Los Angeles', 'Los Angeles', 'United States', 'USA', 'Tight Harbor', 11.00),
	('San Francisco Bay', 'San Francisco', 'United States', 'USA', 'Open Bay', 18.00),
	('Governor’s Island', 'New York', 'United States', 'USA', 'Tidal River', 12.00),
	('The Solent', 'Portsmouth', 'United Kingdom', 'GBR', 'Open Strait', 15.50),
	('Baltic Sea', 'Sassnitz', 'Germany', 'GER', 'Open Water', 13.00),
	('Golfe de Saint-Tropez', 'Saint-Tropez', 'France', 'FRA', 'Open Ocean', 11.00),
	('Lake Geneva', 'Geneva', 'Switzerland', 'SUI', 'Freshwater Lake', 8.50),
	('Bay of Cádiz', 'Cádiz', 'Spain', 'ESP', 'Open Bay', 14.50),
	('Mina Zayed', 'Abu Dhabi', 'United Arab Emirates', 'UAE', 'Harbor', 9.50);


-- Add 'Nickname' column to the Teams Table
Alter Table dbo.Dim_Teams
Add Nickname Varchar(100);

-- Rename columns in the Teams Table
Exec sp_rename 'Dim_Teams.ThreeLetterCode', 'CountryCode', 'Column';
Exec sp_rename 'Dim_Teams.Nickname', 'TeamNickname', 'Column';


-- Teams Data Population
Insert Into Dim_Teams (Country, CountryCode, TeamNickname)
Values 
	('Australia', 'AUS', 'Bonds Flying Roos'),
	('New Zealand', 'NZL', 'Black Foils'),
	('United Kingdom', 'GBR', 'Emirates Great Britain'),
	('United States', 'USA', 'U.S. SailGP Team'),
	('Spain', 'ESP', 'Los Gallos'),
	('Denmark', 'DEN', 'ROCKWOOL Racing'),
	('France', 'FRA', 'DS Automobiles Team France'),
	('Germany', 'GER', 'Germany SailGP Team'),
	('Switzerland', 'SUI', 'Swiss SailGP Team'),
	('Canada', 'CAN', 'NorthStar SailGP Team'),
	('Brazil', 'BRA', 'Mubadala Brazil SailGP Team'),
	('Italy', 'ITA', 'Red Bull Italy SailGP Team');


-- Drivers Data Population
Insert Into Dim_Drivers (DriverName, Nationality)
Values 
	('Tom Slingsby', 'Australia'),
	('Peter Burling', 'New Zealand'),
	('Dylan Fletcher', 'United Kingdom'),
	('Taylor Canfield', 'United States'),
	('Diego Botín', 'Spain'),
	('Nicolai Sehested', 'Denmark'),
	('Quentin Delapierre', 'France'),
	('Erik Heil', 'Germany'),
	('Sébastien Schneiter', 'Switzerland'),
	('Giles Scott', 'United Kingdom'),
	('Martine Grael', 'Brazil'),
	('Ruggero Tito', 'Italy');

Insert Into Dim_Drivers (DriverName, Nationality)
Values 
	('Phil Robertson', 'New Zealand')


-- Events Data Population
Insert Into Dim_Events (VenueID, Season, EventName, EventDate)
Values 
	(1, 5, 'Emirates Dubai Sail Grand Prix', '2024-11-23'),
	(2, 5, 'ITM New Zealand Sail Grand Prix | Auckland', '2025-01-18'),
	(3, 5, 'KPMG Australia Sail Grand Prix | Sydney', '2025-02-08'),
	(4, 5, 'Los Angeles Sail Grand Prix', '2025-03-15'),
	(5, 5, 'San Francisco Sail Grand Prix', '2025-03-22'),
	(6, 5, 'Mubadala New York Sail Grand Prix', '2025-06-07'),
	(7, 5, 'Emirates Great Britain Sail Grand Prix | Portsmouth', '2025-07-19'),
	(8, 5, 'Germany Sail Grand Prix | Sassnitz', '2025-08-16'),
	(9, 5, 'ROCKWOOL France Sail Grand Prix | Saint-Tropez', '2025-09-12'),
	(10, 5, 'Rolex Switzerland Sail Grand Prix | Geneva', '2025-09-20'),
	(11, 5, 'DP World Spain Sail Grand Prix | Andalucía-Cádiz', '2025-10-04'),
	(12, 5, 'Middle Eastern Sail Grand Prix', '2025-11-07'),
	(12, 5, 'Mubadala Abu Dhabi SailGP Grand Final', '2025-11-29');


-- Drop tables
--If Object_Id('dbo.Fact_RaceResults', 'U') Is Not Null Drop Table dbo.Fact_RaceResults;
--If Object_Id('dbo.Dim_Events', 'U') Is Not Null Drop Table dbo.Dim_Events;
--If Object_Id('dbo.Dim_Venues', 'U') Is Not Null Drop Table dbo.Dim_Venues;
--If Object_Id('stg.Staging_Race_Results', 'U') Is Not Null Drop Table stg.Staging_Race_Results;


-- Verify source data
Select Top (20) *
From stg.SailGPSsn5_Cleaned_Results_Data;


-- Verify Join fields
Select Distinct Team
From stg.SailGPSsn5_Cleaned_Results_Data
Order By Team;

Select *
From dbo.Dim_Teams

Select
Round_Number,
Host_City
From stg.SailGPSsn5_Cleaned_Results_Data
Order By Round_Number;

Select *
From dbo.Dim_Events;


-- Define staging schema
If Not Exists (Select * From sys.schemas Where name = 'stg')
Begin
	Exec('Create Schema [stg]');
End
Go


-- Define a race results staging table
If Object_Id('stg.Staging_Race_Results', 'U') Is Null
Create Table stg.Staging_Race_Results
	(
		RoundNumber Int,
		Host_City Varchar(50),
		TeamCountry Varchar(50),
		DriverName VarChar(100),
		RaceNumber Int,
		FinishingPosition Int,
		PointsEarned Int
	);


-- Unpivoting columns in SailGPSsn5_Cleaned_Results_Data and assigning points earned
With resultsCTE As (
Select
	s.Round_Number As roundNumber,
    s.Host_City As hostCity,
    s.TeamCountry As teamCountry,
    v.RaceNumber As raceNumber,
    v.FinishingPosition As finishingPosition,
	Case
	When v.FinishingPosition <= 0 Then 0
	When (10 - v.FinishingPosition) < 0 Then 0
	Else 10 - v.FinishingPosition + 1
	End As pointsEarned
From stg.SailGPSsn5_Cleaned_Results_Data As s
Cross Apply
(
    Values
        (1, IsNull(S.Race_1, 0)),
        (2, IsNull(S.Race_2, 0)),
        (3, IsNull(S.Race_3, 0)),
        (4, IsNull(S.Race_4, 0)),
        (5, IsNull(S.Race_5, 0)),
        (6, IsNull(S.Race_6, 0)),
        (7, IsNull(S.Race_7, 0)),
		(10, S.Position)
) As v(RaceNumber, FinishingPosition)
)

-- Populating race results into the staging table
Insert Into stg.Staging_Race_Results (RoundNumber, Host_City, TeamCountry, RaceNumber, FinishingPosition, PointsEarned)
	Select
		roundNumber,
		hostCity,
		teamCountry,
		raceNumber,
		finishingPosition,
		pointsEarned
	From resultsCTE;


-- Verify staging table data
Select *
From stg.Staging_Race_Results;

--Select
--	distinct r.TeamCountry,
--	t.TeamID,
--	t.CountryCode,
--	t.TeamNickname
--From dbo.Dim_Teams As t Left Join stg.Staging_Race_Results As r On
--t.Country = r.TeamCountry


-- Append event driver for each team in the results staging table
Update stg.Staging_Race_Results
Set
	stg.Staging_Race_Results.DriverName = d.Driver
From stg.Drivers_Cleaned_Data As d Inner Join stg.Staging_Race_Results As r On
d.EventNumber = r.RoundNumber And d.TeamCountry = r.TeamCountry;


-- Filling missing Driver Names values
Update targetTable
Set
	targetTable.DriverName = sourceTable.DriverName
From stg.Staging_Race_Results As targetTable Join stg.Staging_Race_Results As sourceTable
On targetTable.TeamCountry = sourceTable.TeamCountry
Where (targetTable.RoundNumber = 1 Or targetTable.RoundNumber = 2)
And targetTable.TeamCountry = 'France'
And targetTable.DriverName Is Null
And sourceTable.RoundNumber = 8
And sourceTable.TeamCountry = 'France'
And sourceTable.DriverName Is Not Null;


-- Fill down or up empty DriverName values with similar values (Effecient and effective)
Update targetTable
Set targetTable.DriverName = fallback.DriverName
From stg.Staging_Race_Results As targetTable
Cross Apply (
    -- Safely scan the entire horizon to find the closest valid row for this team
    Select Top 1 sourceTable.DriverName
    From stg.Staging_Race_Results As sourceTable
    Where sourceTable.TeamCountry = targetTable.TeamCountry
      And sourceTable.DriverName Is Not Null
      And sourceTable.DriverName <> ''
    -- Order by absolute proximity to the broken round number
    Order By Abs(sourceTable.RoundNumber - targetTable.RoundNumber) Asc
) As fallback
Where targetTable.DriverName Is Null Or Trim(targetTable.DriverName) = '';


-- Verify join fields
Select 
	Distinct r.Host_City
From stg.Staging_Race_Results As r Left Join dbo.Dim_Venues as v On
r.Host_City = v.City
Where v.City Is Null;


-- Standardize City names
Update dbo.Dim_Venues
Set
	City = 'New York City'
Where City = 'New York';

-- Verify City names
Select
	City
From dbo.Dim_Venues;


-- Verify staging data
Select 
Count(*) As EmptyEntries
From stg.Staging_Race_Results
Where TeamCountry = 'Denmark'
And DriverName Is Null Or Trim(DriverName) = '';

Select *
From stg.Staging_Race_Results
Where TeamCountry = 'France';

Select *
From dbo.Dim_Venues;


-- Populate Race Results table
With factResultsCTE As (
Select
	r.RoundNumber As eventID,
	r.RaceNumber As raceNumber,
	r.FinishingPosition As finishingPosition,
	r.PointsEarned As pointsEarned,
	d.DriverID As driverID,
	t.TeamID As teamID
From stg.Staging_Race_Results As r 
Left Join dbo.Dim_Drivers As d On r.DriverName = d.DriverName
Left Join dbo.Dim_Teams As t On r.TeamCountry = t.Country
)

Insert Into dbo.Fact_RaceResults (EventID, RaceNumber, TeamID, DriverID, FinishingPosition, PointsEarned)
Select
	eventID,
	raceNumber,
	teamID,
	driverID,
	finishingPosition,
	pointsEarned
From factResultsCTE;


-- Verify production data
Select *
From dbo.Fact_RaceResults;


