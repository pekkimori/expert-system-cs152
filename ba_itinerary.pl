% Optional walking itineraries. The initial trip is planned by ba_rules.pl.

% Set the maximum walking distance between consecutive stops.
maximum_walk_metres(1000).
% Set the maximum number of stops in the itinerary.
maximum_stops(3).

% Return the best itinerary so far and the walking routes still worth checking.
itinerary_json(RequestJson, ResultJson) :-
    atom_json_dict(RequestJson, Request, [value_string_as(atom)]),
    ranked_recommendations(Request, Recommendations),
    starting_states(Recommendations, Starts),
    subsequent_venues(Request, Later),
    findall(State, (member(Start, Starts), walking_plan(Request, Later, Start, State)), States),
    best_itinerary(States, Itinerary),
    outstanding_walks(Request, Later, States, Walks),
    atom_json_dict(ResultJson, _{itinerary: Itinerary, walks: Walks}, []).

% Start one possible itinerary at each confirmed recommendation with coordinates.
starting_states(Recommendations, Starts) :-
    findall(State,
            (nth0(Rank, Recommendations, Venue),
             Venue.status == recommended,
             Venue.routing_point \== null,
             first_stop(Venue, Rank, State)),
            Starts).

% Initialize the itinerary's departure, first visit, deadline, and admission cost.
first_stop(Venue, Rank, State) :-
    Departure is Venue.arrival - Venue.travel_min,
    Finish is Venue.arrival + Venue.visit_min,
    Deadline is min(1440, Departure + Venue.time_limit),
    Finish =< Deadline,
    add_fee(Venue.visitor_centavos, 0, no, Cost, Unpriced),
    Stop = stop{venue: Venue, arrival: Venue.arrival, finish: Finish, walk_min: 0, walk_metres: 0, wait_min: 0},
    State = itinerary{stops: [Stop], ids: [Venue.id], departed: Departure, finished: Finish,
                      deadline: Deadline, cost: Cost, unpriced: Unpriced, walked: 0,
                      interests: [Venue.interest], matching_stops: 1, rank: Rank}.

% Find possible later stops across all interests and arrival periods.
subsequent_venues(Request, Venues) :-
    askable(interest, AllInterests),
    append(Request.interest, AllInterests, InterestsWithDuplicates),
    list_to_set(InterestsWithDuplicates, Interests),
    put_dict(_{time_of_day: any, interest: Interests}, Request, LaterPlan),
    findall(Venue,
            subsequent_venue(LaterPlan, Venue),
            Venues).

% Require known visit details and account for both schedules if holiday status is unknown.
subsequent_venue(Plan, Venue) :-
    venue_hypothesis(Plan, Id, Usual),
    Usual.pending == [],
    Usual.routing_point \== null,
    (   get_dict(holiday_answered, Plan, no)
    ->  put_dict(holiday, Plan, yes, Holiday),
        venue_hypothesis(Holiday, Id, HolidayVenue),
        HolidayVenue.interest == Usual.interest,
        HolidayVenue.pending == [],
        HolidayVenue.visitor_centavos == Usual.visitor_centavos,
        Start is max(Usual.first_entry, HolidayVenue.first_entry),
        End is min(Usual.last_entry, HolidayVenue.last_entry),
        Start =< End,
        put_dict(_{first_entry: Start, last_entry: End}, Usual, Venue)
    ;   Venue = Usual
    ).

% Add known admission fees and flag any fee that is still unknown.
add_fee(null, Cost, _, Cost, yes).
add_fee(Fee, Cost, Flag, Total, Flag) :-
    number(Fee),
    Total is Cost + Fee.

% Keep the current plan or extend it recursively using a measured walk.
walking_plan(_, _, State, State).
walking_plan(Plan, Venues, State, Final) :-
    potential_next(Plan, Venues, State, From, Next, _),
    member(Walk, Plan.walks),
    Walk.from == From.id, Walk.to == Next.id, Walk.status == measured,
    maximum_walk_metres(MaxMetres),
    Walk.metres =< MaxMetres,
    extend_plan(Plan, State, Next, Walk.minutes, Walk.metres, Extended),
    walking_plan(Plan, Venues, Extended, Final).

% Find nearby unvisited stops that could fit before requesting walking directions.
potential_next(Plan, Venues, State, From, To, StraightLine) :-
    length(State.stops, Count),
    maximum_stops(MaxStops),
    Count < MaxStops,
    State.stops = [Last|_],
    From = Last.venue,
    member(To, Venues),
    \+ memberchk(To.id, State.ids),
    From.routing_point = [X1, Y1],
    To.routing_point = [X2, Y2],
    StraightLine is sqrt((X1-X2)^2 + (Y1-Y2)^2),
    (Plan.max_walk_minutes > 0 -> true ; StraightLine =:= 0),
    maximum_walk_metres(MaxWalk),
    StraightLine =< MaxWalk * 1.03 + 150,
    % Reject impossible time/budget combinations before requesting a route.
    extend_plan(Plan, State, To, 0, 0, _).

% Add a stop if walking, waiting, the visit, and admission fit the limits.
extend_plan(Plan, State, Venue, WalkMinutes, WalkMetres, Extended) :-
    WalkMinutes =< Plan.max_walk_minutes,
    Reached is State.finished + WalkMinutes,
    FirstArrival is max(Reached, Venue.first_entry),
    align_entry(Venue.id, FirstArrival, Arrival),
    Arrival =< Venue.last_entry,
    Finish is Arrival + Venue.visit_min,
    Finish =< State.deadline,
    add_fee(Venue.visitor_centavos, State.cost, State.unpriced, Total, Unpriced),
    within_budget(Plan.budget, Total),
    Wait is Arrival - Reached,
    Walked is State.walked + WalkMetres,
    (   memberchk(Venue.interest, Plan.interest)
    ->  sort([Venue.interest|State.interests], Interests),
        MatchingStops is State.matching_stops + 1
    ;   Interests = State.interests,
        MatchingStops = State.matching_stops
    ),
    Stop = stop{venue: Venue, arrival: Arrival, finish: Finish,
                walk_min: WalkMinutes, walk_metres: WalkMetres, wait_min: Wait},
    put_dict(_{stops: [Stop|State.stops], ids: [Venue.id|State.ids],
               finished: Finish, cost: Total, unpriced: Unpriced, walked: Walked,
               interests: Interests, matching_stops: MatchingStops}, State, Extended).

% Choose the plan with the most stops, then prefer interest coverage and less travel.
best_itinerary(States, Itinerary) :-
    findall(key(MoreStops, MoreInterests, MoreMatchingStops, Elapsed, Walked, Rank)-State,
            (member(State, States), length(State.stops, Count), Count >= 2,
             length(State.interests, Coverage), MoreStops is -Count, MoreInterests is -Coverage,
             MoreMatchingStops is -State.matching_stops,
             Elapsed is State.finished - State.departed,
             Walked = State.walked, Rank = State.rank),
            Options),
    (   keysort(Options, [_-Best|_])
    ->  reverse(Best.stops, InOrder),
        put_dict(stops, Best, InOrder, Itinerary)
    ;   Itinerary = null
    ).

% Prioritize possible walking legs that have yet to be checked.
outstanding_walks(Plan, Venues, States, Walks) :-
    findall(key(MoreStops, Rank, Distance)-Edge,
            (member(State, States),
             potential_next(Plan, Venues, State, From, To, Distance),
             \+ (member(Checked, Plan.walks), Checked.from == From.id, Checked.to == To.id),
             length(State.stops, Count), MoreStops is -Count, Rank = State.rank,
             Edge = edge{from: From.id, to: To.id, origin: From.routing_point,
                         destination: To.routing_point}),
            Options),
    keysort(Options, Ranked),
    pairs_values(Ranked, Edges),
    list_to_set(Edges, Walks).
