:- encoding(utf8).
:- ensure_loaded(ba_attractions).
:- use_module(library(http/json)).
:- use_module(library(lists)).
:- use_module(library(pairs)).

% Define interview fields and choices, using venue tags for the interest choices.
askable(interest, Interests) :-
    findall(Tag, (venue(_, _, _, _, Tags, _, _, _, _, _), member(Tag, Tags)), All),
    sort(All, Interests).
askable(day, [monday, tuesday, wednesday, thursday, friday, saturday, sunday]).
askable(holiday, [yes, no]).
askable(time_of_day, [morning, afternoon, evening]).
askable(time_available, [under_2h, under_4h, half_day, full_day]).
askable(budget, [free, low, medium, high]).
askable(start_place, address).
askable(transport, [walk_only, prefer_walk, fastest, prefer_transit]).
askable(max_travel_minutes, positive_minutes).
askable(max_walk_minutes, nonnegative_minutes).
askable(setting, [indoor, outdoor, either]).

% Send the interview fields and choices to Python as JSON.
askables_json(Json) :-
    findall(_{name: A, choices: Choices}, askable(A, Choices), Items),
    atom_json_dict(Json, _{askables: Items}, []).

% Return ranked recommendations as JSON for the completed request.
recommend_json(RequestJson, ResultJson) :-
    atom_json_dict(RequestJson, Request, [value_string_as(atom)]),
    ranked_recommendations(Request, Results),
    atom_json_dict(ResultJson, _{results: Results}, []).

% Fill in permissive defaults to test what fits the answers so far.
preview_plan(Answers, Holiday, Plan) :-
    put_dict(Answers, _{holiday: Holiday, setting: either, budget: high, time_available: full_day}, Plan),
    Plan.holiday == Holiday.

% Find the venues that fit under the given holiday answer.
holiday_candidates(Answers, Holiday, Venues) :-
    findall(Candidate, (preview_plan(Answers, Holiday, Plan), candidate(Plan, Candidate)), Venues).

% Return the day and time slots with at least one possible match.
schedule_options_json(RequestJson, ResultJson) :-
    atom_json_dict(RequestJson, Request, [value_string_as(atom)]),
    findall(Slot,
            (member(Slot, Request.slots),
             put_dict(interest, Slot, Request.interest, Answers),
             once((member(Holiday, [no, yes]), preview_plan(Answers, Holiday, Plan),
                   candidate(Plan, _)))),
            Slots),
    atom_json_dict(ResultJson, _{slots: Slots}, []).

% Choose the next relevant unanswered question, or finish the interview.
interview_question(Answers, _, _, _, time_available) :-
    \+ get_dict(time_available, Answers, _), !.
interview_question(Answers, Venues, _, _, budget) :-
    \+ get_dict(budget, Answers, _),
    member(Venue, Venues), Venue.visitor_centavos \== 0, !.
interview_question(Answers, Venues, _, _, setting) :-
    \+ get_dict(setting, Answers, _),
    findall(Setting, (member(Venue, Venues), Setting = Venue.setting), Settings),
    sort(Settings, [_, _|_]), !.
interview_question(Answers, _, Normal, Holiday, holiday) :-
    \+ get_dict(holiday, Answers, _),
    \+ Normal =@= Holiday, !.
interview_question(_, _, _, _, none).

% Return the next question or the final candidates and preferences as JSON.
interview_json(RequestJson, ResultJson) :-
    atom_json_dict(RequestJson, Answers, [value_string_as(atom)]),
    holiday_candidates(Answers, no, Normal),
    holiday_candidates(Answers, yes, Holiday),
    append(Normal, Holiday, Possible),
    (   Possible == []
    ->  Reply = _{next: none, candidates: [], plan: Answers}
    ;   interview_question(Answers, Possible, Normal, Holiday, Next),
        (   Next == none
        ->  put_dict(Answers, _{holiday: no, setting: either, budget: free}, Plan),
            findall(Candidate, candidate(Plan, Candidate), Candidates),
            Reply = _{next: none, candidates: Candidates, plan: Plan}
        ;   Reply = _{next: Next}
        )
    ),
    atom_json_dict(ResultJson, Reply, []).

% Define each arrival period in minutes since midnight.
period(morning,  480,  720).
period(afternoon, 720, 1080).
period(evening, 1080, 1440).
period(any,        0, 1440).  % Used for optional stops after the requested arrival window.

% Convert the user's available-time choice into a minute limit.
time_limit(under_2h, 119).
time_limit(under_4h, 239).
time_limit(half_day, 360).
time_limit(full_day, 480).

% Convert dollar budget tiers to ARS centavos using the recorded exchange rate.
ars_centavos_per_usd(165500).  % Banco Nación selling rate, 2026-12-11

% Check whether the visit date matches a calendar exception or price rule.
calendar_matches(annual(Month, Day), Plan) :-
    Month =:= Plan.month, Day =:= Plan.day_of_month.
calendar_matches(date(Year, Month, Day), Plan) :-
    Year =:= Plan.year, calendar_matches(annual(Month, Day), Plan).
calendar_matches(weekday(Day), Plan) :- Day == Plan.day.
calendar_matches(last_weekday(Day), Plan) :-
    Day == Plan.day, Plan.day_of_month + 7 > Plan.days_in_month.
calendar_matches(good_friday, Plan) :- Plan.good_friday == yes.

% Check whether a seasonal schedule applies on the visit date.
season_matches(any, _).
season_matches(warm, Plan) :- warm_month_day(Plan.month, Plan.day_of_month).
season_matches(cool, Plan) :- \+ warm_month_day(Plan.month, Plan.day_of_month).
season_matches(reserve_summer, Plan) :- (Plan.month >= 11 ; Plan.month =< 3).
season_matches(reserve_winter, Plan) :- between(4, 10, Plan.month).
season_matches(fair_season, Plan) :- between(3, 12, Plan.month).

% Recognize the warm-season dates used by the venue schedules.
warm_month_day(Month, Day) :-
    Stamp is Month * 100 + Day,
    (Stamp >= 922 ; Stamp =< 321).

% Use a venue's holiday schedule when its policy calls for one.
schedule_day(Id, Plan, Day) :-
    holiday_policy(Id, Policy),
    (   Plan.holiday == yes, Policy == holiday_window
    ->  Day = holiday
    ;   Day = Plan.day
    ).

% Flag holiday hours that still need verification.
holiday_issue(Id, Plan, [confirm_holiday_hours]) :-
    Plan.holiday == yes, holiday_policy(Id, check), !.
holiday_issue(_, _, []).

% Find the applicable opening hours and account for any earlier closing.
window(Id, Plan, Opening, LastEntry, Closing) :-
    schedule_day(Id, Plan, Day),
    regular_hours(Id, Days, Season, Opening, NormalLast, NormalClose),
    memberchk(Day, Days),
    season_matches(Season, Plan),
    (   special_close(Id, Date, EarlierLast, EarlierClose), calendar_matches(Date, Plan)
    ->  LastEntry is min(EarlierLast, NormalLast),
        Closing is min(EarlierClose, NormalClose)
    ;   LastEntry = NormalLast, Closing = NormalClose
    ).

% Move the arrival to the next scheduled entry slot when required.
align_entry(Id, Earliest, Slot) :-
    (   entry_grid(Id, First, Interval)
    ->  Steps is max(0, (Earliest - First + Interval - 1) // Interval),
        Slot is First + Interval * Steps
    ;   Slot = Earliest
    ).

% Find the arrivals that fit the requested period, opening hours, and visit length.
known_visit_window(Id, Plan, Duration, Start, End) :-
    period(Plan.time_of_day, PeriodStart, PeriodEnd),
    window(Id, Plan, Opening, LastEntry, Closing),
    Earliest is max(Plan.first_minute, max(PeriodStart, Opening)),
    align_entry(Id, Earliest, Start),
    End is min(LastEntry, min(Closing - Duration, PeriodEnd - 1)),
    Start =< End.

% Identify cases where the venue schedule still needs confirmation.
uncertain_schedule(Id, _) :-
    hours_policy(Id, Policy), memberchk(Policy, [unverified, calendar]), !.
uncertain_schedule(tierra_santa, Plan) :-
    \+ (regular_hours(tierra_santa, _, Season, _, _, _), season_matches(Season, Plan)), !.
uncertain_schedule(Id, Plan) :-
    Plan.holiday == yes, holiday_policy(Id, check).

% Rule out known closures and flag any provisional visit window.
visit_window(Id, Plan, Duration, Start, End, Needs) :-
    \+ (closed_on(Id, Date), calendar_matches(Date, Plan)),
    \+ (Plan.holiday == yes, holiday_policy(Id, closed)),
    (   known_visit_window(Id, Plan, Duration, Start, End),
        holiday_issue(Id, Plan, Needs)
    ;   \+ known_visit_window(Id, Plan, Duration, _, _),
        uncertain_schedule(Id, Plan),
        period(Plan.time_of_day, PeriodStart, PeriodEnd),
        Start is max(PeriodStart, Plan.first_minute),
        End is PeriodEnd - 1,
        Start =< End,
        Needs = [confirm_schedule]
    ).

% Apply any admission price override for the visit date.
current_price(Id, Plan, Price) :-
    (   price_override(Id, Rule, Resident, Visitor), calendar_matches(Rule, Plan)
    ->  Price = ars_centavos(Resident, Visitor)
    ;   price(Id, Price)
    ).

% Check an admission amount against the chosen budget tier.
within_budget(free, 0).
within_budget(low, Price) :- ars_centavos_per_usd(Rate), Price < 5 * Rate.
within_budget(medium, Price) :- ars_centavos_per_usd(Rate), Price =< 15 * Rate.
within_budget(high, _).

% Apply the visitor budget and flag unknown admission prices when needed.
budget_fit(ars_centavos(Resident, Visitor), Budget, Resident, Visitor, []) :-
    within_budget(Budget, Visitor).
budget_fit(Price, Budget, null, null, Needs) :-
    memberchk(Price, [varies, unverified]),
    (Budget == high -> Needs = [] ; Needs = [confirm_visitor_price]).

% Check the requested setting and flag mixed venues that need confirmation.
setting_fit(either, _, []).
setting_fit(Setting, Setting, []) :- memberchk(Setting, [indoor, outdoor]).
setting_fit(Setting, mixed, [confirm_setting]) :- memberchk(Setting, [indoor, outdoor]).

% Apply any activity-specific hours and flag sessions that need confirmation.
interest_window(Id, Interest, Plan, Minimum, Start, End, From, To, Needs) :-
    (   interest_hours(Id, Interest, Days, Opens, Closes)
    ->  memberchk(Plan.day, Days),
        From is max(Start, Opens), To is min(End, Closes - Minimum),
        From =< To, Needs = []
    ;   interest_schedule(Id, Interest)
    ->  From = Start, To = End, Needs = [confirm_activity]
    ;   From = Start, To = End, Needs = []
    ).

% Build a possible visit for a matching activity and collect the facts to verify.
venue_hypothesis(Plan, Id, Candidate) :-
    venue(Id, Name, Area, Address, Tags, Setting, Minimum, TypicalMax, Booking, Rating),
    intersection(Plan.interest, Tags, Matches),
    Matches = [_|_],
    setting_fit(Plan.setting, Setting, SettingNeeds),
    time_limit(Plan.time_available, TimeLimit),
    Minimum =< TimeLimit,
    current_price(Id, Plan, Price),
    budget_fit(Price, Plan.budget, Resident, Visitor, PriceNeeds),
    visit_window(Id, Plan, Minimum, Start, End, TimeNeeds),
    member(Interest, Matches),
    interest_window(Id, Interest, Plan, Minimum, Start, End, From, To, InterestNeeds),
    findall(Check, visit_check(Id, Check), Checks),
    evidence(Id, _, _, Notes, Sources),
    (   routing_point(Id, X, Y, _)
    ->  Point = [X, Y]
    ;   Point = null
    ),
    append([SettingNeeds, PriceNeeds, TimeNeeds, InterestNeeds], Assumptions),
    sort(Assumptions, Needs),
    Candidate = _{id: Id, name: Name, neighborhood: Area, address: Address,
                  setting: Setting, interest: Interest, matches: Matches, routing_point: Point,
                  visit_min: Minimum, visit_max: TypicalMax,
                  time_limit: TimeLimit, booking: Booking, rating: Rating,
                  resident_centavos: Resident, visitor_centavos: Visitor,
                  first_entry: From, last_entry: To, pending: Needs,
                  visit_checks: Checks, notes: Notes, sources: Sources}.

% Pick each venue's strongest match before checking travel routes.
candidate(Plan, Candidate) :-
    venue(Id, _, _, _, _, _, _, _, _, _),
    findall(Key-Hypothesis,
            (venue_hypothesis(Plan, Id, Hypothesis),
             length(Hypothesis.pending, Count),
             NegativeEnd is -Hypothesis.last_entry,
             Key = key(Count, NegativeEnd, Hypothesis.first_entry)),
            Options),
    keysort(Options, [_-Candidate|_]).

% Assign priority to allowed travel modes, with lower numbers preferred.
transport_mode(walk_only, walk, 0).
transport_mode(prefer_walk, walk, 0).
transport_mode(prefer_walk, transit, 1).
transport_mode(fastest, walk, 0).
transport_mode(fastest, transit, 0).
transport_mode(prefer_transit, transit, 0).
transport_mode(prefer_transit, walk, 1).

% Check whether a measured route fits the travel limit and allows a timely visit.
route_in_time(Plan, Candidate, Route, Preference, Arrival) :-
    Route.id == Candidate.id,
    transport_mode(Plan.transport, Route.mode, Preference),
    Route.status == measured,
    Route.minutes =< Plan.max_travel_minutes,
    Route.minutes + Candidate.visit_min =< Candidate.time_limit,
    FirstArrival is max(Candidate.first_entry, Plan.first_minute + Route.minutes),
    align_entry(Candidate.id, FirstArrival, Arrival),
    Arrival =< Candidate.last_entry.

% Bound walking time using the full trip duration when the walking portion is unknown.
walking_bound(Route, Walking) :-
    (number(Route.walking_min) -> Walking = Route.walking_min ; Walking = Route.minutes).

% Check whether a lookup provided a measured route or confirmed there was none.
checked_mode(Routes, Id, Mode) :-
    member(Route, Routes), Route.id == Id, Route.mode == Mode,
    memberchk(Route.status, [measured, no_route]), !.

% Identify missing walking or route details that could affect the recommendation.
route_assumption(Plan, Candidate, confirm_transit_walk) :-
    member(Route, Plan.routes),
    Route.mode == transit,
    Route.status == measured,
    Route.walking_min == null,
    route_in_time(Plan, Candidate, Route, _, _), !.
route_assumption(Plan, Candidate, confirm_route) :-
    \+ forall(transport_mode(Plan.transport, Mode, _), checked_mode(Plan.routes, Candidate.id, Mode)).

% Choose the best route within both limits or return a match that still needs checking.
evaluate_routes(Plan, Candidate, Result) :-
    findall(Key-(Route-Arrival),
            (member(Route, Plan.routes),
             route_in_time(Plan, Candidate, Route, Preference, Arrival),
             walking_bound(Route, Walking),
             Walking =< Plan.max_walk_minutes,
             Key = key(Preference, Route.minutes, Walking, Route.metres)), Options),
    (   keysort(Options, [_-(Best-Arrival)|_])
    ->  ( Candidate.pending == [] -> Status = recommended ; Status = conditional ),
        put_dict(_{status: Status, mode: Best.mode, metres: Best.metres,
                   travel_min: Best.minutes, walking_min: Best.walking_min, arrival: Arrival}, Candidate, Result)
    ;   route_assumption(Plan, Candidate, Assumption),
        append(Candidate.pending, [Assumption], Needs),
        put_dict(_{status: conditional, pending: Needs}, Candidate, Result)
    ).

% Rank by fewest assumptions, most matching interests, shortest travel, and highest rating.
recommendation_key(Recommendation, key(Assumptions, NegativeMatches, Travel, NegativeRating, Id)) :-
    length(Recommendation.pending, Assumptions),
    length(Recommendation.matches, Count),
    NegativeMatches is -Count,
    (get_dict(travel_min, Recommendation, Travel) -> true ; Travel = 1440),
    (number(Recommendation.rating) -> NegativeRating is -Recommendation.rating ; NegativeRating = 0),
    Id = Recommendation.id.

% Compare a venue's possible visits and keep its highest-ranked explanation.
venue_recommendation(Plan, Id, Key, Recommendation) :-
    findall(Result,
            (venue_hypothesis(Plan, Id, Hypothesis), evaluate_routes(Plan, Hypothesis, Result)),
            Explanations),
    findall(OptionKey-Option,
            (member(Explanation, Explanations),
             findall(Tag,
                     (member(Other, Explanations), subset(Other.pending, Explanation.pending),
                      Tag = Other.interest),
                     Tags),
             sort(Tags, Matches),
             put_dict(matches, Explanation, Matches, Option),
             recommendation_key(Option, OptionKey)),
            Options),
    keysort(Options, [Key-Recommendation|_]).

% Rank the best result from each venue with a viable match.
ranked_recommendations(Plan, Recommendations) :-
    findall(Key-Recommendation,
            (venue(Id, _, _, _, _, _, _, _, _, _),
             venue_recommendation(Plan, Id, Key, Recommendation)),
            Options),
    keysort(Options, Ranked),
    pairs_values(Ranked, Recommendations).

:- ensure_loaded(ba_itinerary).
