If Object_ID('dbo.v_ModelTrainingFeatures', 'V') Is Not Null
	Drop View dbo.v_ModelTrainingFeatures;
Go


Create View dbo.v_ModelTrainingFeatures As
With TeamMomentumCTE As (
	Select
		EventID,
		TeamID,
		RaceNumber,
		FinishingPosition,
		-- Calculate rolling average finish over last 5 fleet races
		Avg(Cast(FinishingPosition As Decimal(4,2))) Over (
			Partition By TeamID
			Order By EventID, RaceNumber
			Rows Between 5 Preceding And 1 Preceding
			) As Rolling_Avg_Finish_Last5,
		-- Track recent fleet races podium appearances
		Sum(
			Case
			When FinishingPosition <= 3 Then 1
			Else 0
			End) Over (
				Partition By TeamID
				Order By EventID, RaceNumber
				Rows Between 5 Preceding And 1 Preceding
				) As Recent_Podiums_Last5
	From dbo.Fact_RaceResults
	Where RaceNumber < 10
),

VenueExpertiseCTE As (
	Select
		e.VenueID,
		r.TeamID,
		Avg(Cast(r.FinishingPosition As Decimal(4,2))) As Historical_Venue_Avg_Finish
	From dbo.Fact_RaceResults As r 
	Join dbo.Dim_Events As e On r.EventID = e.EventID
	Where r.RaceNumber < 10
	Group By e.VenueID, r.TeamID
)

Select
	e.EventID,
	e.EventName,
	m.RaceNumber,
	t.TeamID,
	t.TeamNickName,
	m.Rolling_Avg_Finish_Last5,
	m.Recent_Podiums_Last5,
	v.Historical_Venue_Avg_Finish,
	ven.AvgWindSpeedKnots,

	Case ven.WaterType
		When 'Harbor'          Then 1
        When 'Tight Harbor'    Then 2
        When 'Open Bay'        Then 3
        When 'Tidal River'     Then 4
        When 'Open Strait'     Then 5
        When 'Open Water'      Then 6
        When 'Open Ocean'      Then 7
        When 'Freshwater Lake' Then 8
        Else 0
		End As WaterType_Encoded,
	m.FinishingPosition As Target_Actual_Finish
From TeamMomentumCTE As m
Join dbo.Dim_Events As e On m.EventID = e.EventID
Join dbo.Dim_Teams As t On m.TeamID = t.TeamID
Join VenueExpertiseCTE As v On e.VenueID = v.VenueID And m.TeamID = v.TeamID
Join dbo.Dim_Venues As ven On e.VenueID = ven.VenueID;
Go


-- Verify view's data
Select *
From dbo.v_ModelTrainingFeatures