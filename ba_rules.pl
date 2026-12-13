:- encoding(utf8).
:- ensure_loaded(ba_attractions).
:- use_module(library(http/json)).
:- use_module(library(lists)).

askable(interest, [museum_art, history_architecture, park_nature, market_shopping,
                   performing_arts, food_culture]).
askable(day, [monday, tuesday, wednesday, thursday, friday, saturday, sunday]).
askable(holiday, [yes, no]).
askable(time_of_day, [morning, afternoon, evening]).
askable(time_available, [under_2h, under_4h, half_day, full_day]).
askable(budget, [free, low, medium, high]).
askable(start_place, address).
askable(max_travel, positive_kilometres).
askable(walk_only, [yes, no]).
askable(setting, [indoor, outdoor]).

% The Python interface reads this schema, and the same data filters every venue.
askables_json(Json) :-
    findall(_{name: A, choices: Choices}, askable(A, Choices), Items),
    atom_json_dict(Json, _{askables: Items}, []).

preview_json(RequestJson, ResultJson) :-
    atom_json_dict(RequestJson, Request, [value_string_as(atom)]),
    findall(Candidate, candidate(Request, Candidate), Candidates),
    atom_json_dict(ResultJson, _{candidates: Candidates}, []).

recommend_json(RequestJson, ResultJson) :-
    atom_json_dict(RequestJson, Request, [value_string_as(atom)]),
    findall(Result, (candidate(Request, Candidate),
                     evaluate_routes(Request, Candidate, Result)), Results),
    atom_json_dict(ResultJson, _{results: Results}, []).

period(morning,  480,  720).
period(afternoon, 720, 1080).
period(evening, 1080, 1440).

time_limit(under_2h, 119).
time_limit(under_4h, 239).
time_limit(half_day, 360).
time_limit(full_day, 480).

% Reprice the ARS entry facts by changing this dated benchmark.
ars_centavos_per_usd(165500).  % Banco Nación selling rate, 2026-12-11

calendar_matches(annual(Month, Day), Plan) :-
    Month =:= Plan.month, Day =:= Plan.day_of_month.
calendar_matches(date(Year, Month, Day), Plan) :-
    Year =:= Plan.year, calendar_matches(annual(Month, Day), Plan).
calendar_matches(weekday(Day), Plan) :- Day == Plan.day.
calendar_matches(last_weekday(Day), Plan) :-
    Day == Plan.day, Plan.day_of_month + 7 > Plan.days_in_month.
calendar_matches(good_friday, Plan) :- Plan.good_friday == yes.

season_matches(any, _).
season_matches(warm, Plan) :- warm_month_day(Plan.month, Plan.day_of_month).
season_matches(cool, Plan) :- \+ warm_month_day(Plan.month, Plan.day_of_month).
season_matches(reserve_summer, Plan) :- (Plan.month >= 11 ; Plan.month =< 3).
season_matches(reserve_winter, Plan) :- between(4, 10, Plan.month).
season_matches(fair_season, Plan) :- between(3, 12, Plan.month).

warm_month_day(Month, Day) :-
    Stamp is Month * 100 + Day,
    (Stamp >= 922 ; Stamp =< 321).

schedule_day(Id, Plan, Day) :-
    holiday_policy(Id, Policy),
    (   Plan.holiday == yes, Policy == holiday_window
    ->  Day = holiday
    ;   Day = Plan.day
    ).

holiday_issue(Id, Plan, [confirm_holiday_hours]) :-
    Plan.holiday == yes, holiday_policy(Id, check), !.
holiday_issue(_, _, []).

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

align_entry(Id, Earliest, Slot) :-
    (   entry_grid(Id, First, Interval)
    ->  Steps is max(0, (Earliest - First + Interval - 1) // Interval),
        Slot is First + Interval * Steps
    ;   Slot = Earliest
    ).

known_visit_window(Id, Plan, Duration, Start, End) :-
    period(Plan.time_of_day, PeriodStart, PeriodEnd),
    window(Id, Plan, Opening, LastEntry, Closing),
    Earliest is max(Plan.first_minute, max(PeriodStart, Opening)),
    align_entry(Id, Earliest, Start),
    End is min(LastEntry, min(Closing - Duration, PeriodEnd - 1)),
    Start =< End.

uncertain_schedule(Id, _) :-
    hours_policy(Id, Policy), memberchk(Policy, [unverified, calendar]), !.
uncertain_schedule(tierra_santa, Plan) :-
    \+ (regular_hours(tierra_santa, _, Season, _, _, _), season_matches(Season, Plan)), !.
uncertain_schedule(Id, Plan) :-
    Plan.holiday == yes, holiday_policy(Id, check).

visit_window(Id, Plan, Duration, Start, End, Needs) :-
    \+ (closed_on(Id, Date), calendar_matches(Date, Plan)),
    \+ (Plan.holiday == yes, holiday_policy(Id, closed)),
    (   known_visit_window(Id, Plan, Duration, Start, End)
    ->  holiday_issue(Id, Plan, Needs)
    ;   uncertain_schedule(Id, Plan),
        period(Plan.time_of_day, PeriodStart, PeriodEnd),
        Start is max(PeriodStart, Plan.first_minute),
        End is PeriodEnd - 1,
        Start =< End,
        Needs = [confirm_schedule]
    ).

current_price(Id, Plan, Price) :-
    (   price_override(Id, Rule, Resident, Visitor), calendar_matches(Rule, Plan)
    ->  Price = ars_centavos(Resident, Visitor)
    ;   price(Id, Price)
    ).

within_budget(free, 0).
within_budget(low, Price) :- ars_centavos_per_usd(Rate), Price < 5 * Rate.
within_budget(medium, Price) :- ars_centavos_per_usd(Rate), Price =< 15 * Rate.
within_budget(high, _).

budget_fit(ars_centavos(Resident, Visitor), Budget, Resident, Visitor, []) :-
    within_budget(Budget, Visitor).
budget_fit(Price, Budget, null, null, Needs) :-
    memberchk(Price, [varies, unverified]),
    (Budget == high -> Needs = [] ; Needs = [confirm_visitor_price]).

setting_fit(Setting, Setting, []).
setting_fit(Setting, mixed, [confirm_setting]) :- memberchk(Setting, [indoor, outdoor]).

interest_window(Id, Interest, Plan, Minimum, Start, End, From, To, Needs) :-
    (   interest_hours(Id, Interest, Days, Opens, Closes)
    ->  memberchk(Plan.day, Days),
        From is max(Start, Opens), To is min(End, Closes - Minimum),
        From =< To, Needs = []
    ;   interest_schedule(Id, Interest)
    ->  From = Start, To = End, Needs = [confirm_activity]
    ;   From = Start, To = End, Needs = []
    ).

best_interest(Id, Tags, Plan, Minimum, Start, End, Interest, From, To, Needs) :-
    findall(key(Count, NegativeEnd, Begin)-visit(Tag, Begin, Finish, Issues),
            (member(Tag, Plan.interest), memberchk(Tag, Tags),
             interest_window(Id, Tag, Plan, Minimum, Start, End, Begin, Finish, Issues),
             length(Issues, Count), NegativeEnd is -Finish),
            Options),
    keysort(Options, [_-visit(Interest, From, To, Needs)|_]).

candidate(Plan, Candidate) :-
    venue(Id, Name, Area, Address, Tags, Setting, Minimum, TypicalMax, Booking, Rating),
    setting_fit(Plan.setting, Setting, SettingNeeds),
    time_limit(Plan.time_available, TimeLimit),
    Minimum =< TimeLimit,
    current_price(Id, Plan, Price),
    budget_fit(Price, Plan.budget, Resident, Visitor, PriceNeeds),
    visit_window(Id, Plan, Minimum, Start, End, TimeNeeds),
    best_interest(Id, Tags, Plan, Minimum, Start, End, Interest, From, To, InterestNeeds),
    findall(Check, visit_check(Id, Check), Checks),
    evidence(Id, _, _, Notes, Sources),
    (   routing_point(Id, X, Y, _)
    ->  Point = [X, Y]
    ;   Point = null
    ),
    append([SettingNeeds, PriceNeeds, TimeNeeds, InterestNeeds], Needs),
    Candidate = _{id: Id, name: Name, neighborhood: Area, address: Address,
                  setting: Setting, interest: Interest, routing_point: Point,
                  visit_min: Minimum, visit_max: TypicalMax,
                  time_limit: TimeLimit, booking: Booking, rating: Rating,
                  resident_centavos: Resident, visitor_centavos: Visitor,
                  first_entry: From, last_entry: To, pending: Needs,
                  visit_checks: Checks, notes: Notes, sources: Sources}.

allowed_mode(yes, walk).
allowed_mode(no, walk).
allowed_mode(no, transit).

% Routes are measurements supplied at run time, never venue facts.
fit_route(Plan, Candidate, Route, Arrival) :-
    Route.id == Candidate.id,
    allowed_mode(Plan.walk_only, Route.mode),
    Route.status == measured,
    Route.metres =< rationalize(Plan.max_travel) * 1000,
    Route.minutes + Candidate.visit_min =< Candidate.time_limit,
    FirstArrival is max(Candidate.first_entry, Plan.first_minute + Route.minutes),
    align_entry(Candidate.id, FirstArrival, Arrival),
    Arrival =< Candidate.last_entry.

measured_mode(Routes, Id, Mode) :-
    member(Route, Routes), Route.id == Id, Route.mode == Mode,
    memberchk(Route.status, [measured, no_route, over_distance]), !.

evaluate_routes(Plan, Candidate, Result) :-
    findall(Key-(Route-Arrival),
            (member(Route, Plan.routes),
             fit_route(Plan, Candidate, Route, Arrival),
             Key = key(Route.minutes, Route.metres, Route.mode)), Options),
    (   keysort(Options, [_-(Best-Arrival)|_])
    ->  ( Candidate.pending == [] -> Status = recommended ; Status = conditional ),
        put_dict(_{status: Status, mode: Best.mode, metres: Best.metres,
                   travel_min: Best.minutes, arrival: Arrival}, Candidate, Result)
    ;   \+ forall(allowed_mode(Plan.walk_only, Mode), measured_mode(Plan.routes, Candidate.id, Mode)),
        append(Candidate.pending, [confirm_route], Needs),
        put_dict(_{status: conditional, pending: Needs}, Candidate, Result)
    ).
