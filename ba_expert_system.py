"""Interactive Python front end for the Buenos Aires Prolog knowledge base."""

from calendar import monthrange
from concurrent.futures import ThreadPoolExecutor
from datetime import date, datetime, timedelta
import json
import math
import re
from urllib.error import URLError
from urllib.parse import urlencode
from urllib.request import Request, urlopen
from zoneinfo import ZoneInfo

from ba_runtime import start_engine

BUENOS_AIRES = ZoneInfo("America/Argentina/Buenos_Aires")
USIG_GEOCODER = "https://servicios.usig.buenosaires.gob.ar/normalizar/"
USIG_ROUTER = "https://recorridos.usig.buenosaires.gob.ar/2.0/consultar_gba"
ROUTING_SOURCE = "https://usig.buenosaires.gob.ar/"
ROUTE_MODES = {"walk": ("pie", "walk"), "transit": ("transporte", "transporte_publico")}
WALK_METRES_PER_MINUTE = 4000 / 60
HTTP_ERRORS = (URLError, OSError, ValueError)
ROUTE_ERRORS = HTTP_ERRORS + (KeyError, TypeError)
PERIODS = {"morning": (8, 12), "afternoon": (12, 18), "evening": (18, 24)}
WEEKDAYS = "monday tuesday wednesday thursday friday saturday sunday".split()
PROMPTS = {
    "interest": "What would you like to do? Enter one or more option numbers, separated by commas.",
    "day": "Which day of the week do you want to go?",
    "time_of_day": "When would you like to arrive?",
    "time_available": "How much time do you have for travel and visiting places?",
    "budget": "What is your admission budget per adult?",
    "start_place": "What street address or intersection are you starting from in Buenos Aires?",
    "transport": "How would you prefer to get there?",
    "max_travel_minutes": "How many minutes can you spend getting there one way?",
    "max_walk_minutes": "Of those, how many minutes are you willing to walk, including to and from transit stops?",
    "setting": "Do you want an indoor or outdoor visit?",
}
LABELS = {
    "museum_art": "Museums and art",
    "history_architecture": "History and architecture",
    "park_nature": "Parks and nature",
    "market_shopping": "Markets and shopping",
    "performing_arts": "Performing arts",
    "food_culture": "Food culture",
    "science": "Science",
    "sports": "Sports",
    "events": "Events and exhibitions",
    "nightlife": "Nightlife",
    "morning": "Morning (08:00–12:00)", "afternoon": "Afternoon (12:00–18:00)",
    "evening": "Evening (18:00–midnight)",
    "under_2h": "Under 2 hours", "under_4h": "Under 4 hours",
    "half_day": "Half day (up to 6 hours)", "full_day": "Full day (up to 8 hours)",
    "free": "Free entry", "low": "Under US$5", "medium": "Up to US$15",
    "high": "No admission price cap",
    "walk_only": "Walk only",
    "prefer_walk": "Prefer walking, with public transit as a fallback",
    "fastest": "Whichever is faster within my walking limit",
    "prefer_transit": "Prefer public transit (bus, subway, or train), with walking as a fallback",
}
PENDING = {
    "confirm_holiday_hours": "confirm opening on the holiday",
    "confirm_schedule": "confirm a visit slot on the venue calendar",
    "confirm_visitor_price": "confirm adult visitor admission",
    "confirm_setting": "confirm the visit can stay in your preferred setting",
    "confirm_route": "check whether a route fits your travel and walking limits",
    "confirm_transit_walk": "check how much walking the transit route requires",
    "confirm_activity": "confirm a session for your selected activity",
}


def query_json(prolog, predicate, data=None):
    # Send an optional JSON argument to Prolog and decode its single reply.
    encoded = json.dumps(data, allow_nan=False, ensure_ascii=False)
    argument = json.dumps(encoded, ensure_ascii=False) + ", " if data is not None else ""
    results = list(prolog.query(f"{predicate}({argument}Reply)"))
    if len(results) != 1:
        raise RuntimeError(f"{predicate} should return exactly one answer.")
    return json.loads(results[0]["Reply"])


def choose(prompt, choices, *, multiple=False, read=input, select=None):
    # Show a numbered menu and validate the selected option numbers.
    if select is not None:
        return select(prompt, choices, multiple)
    print(prompt)
    for index, value in enumerate(choices, 1):
        print(f"  {index}. {LABELS.get(value, value.capitalize())}")
    while True:
        try:
            numbers = [int(piece) for piece in read("> ").split(",")]
            if all(1 <= number <= len(choices) for number in numbers) and (multiple or len(numbers) == 1):
                selected = [choices[number - 1] for number in dict.fromkeys(numbers)]
                return selected if multiple else selected[0]
        except ValueError:
            pass
        print("Enter a listed option number." if not multiple else "Enter listed option numbers, separated by commas.")


def read_address(read):
    # Keep prompting until the user enters a starting address or intersection.
    while True:
        address = read(PROMPTS["start_place"] + " ").strip()
        if address:
            return address
        print("Enter an address or named starting point.")


def read_minutes(prompt, read, *, minimum, maximum):
    # Read a whole number of minutes within the limits for this question.
    while True:
        try:
            minutes = int(read(prompt + " "))
            if minimum <= minutes <= maximum:
                return minutes
        except ValueError:
            pass
        print(f"Enter a whole number of minutes from {minimum} to {maximum}.")


def good_friday(day):
    # Flag Good Friday closures by calculating Gregorian Easter and subtracting two days.
    year = day.year
    century, remainder = divmod(year, 100)
    leap_centuries, century_remainder = divmod(century, 4)
    solar = (century + 8) // 25
    lunar = (century - solar + 1) // 3
    golden = year % 19
    epact = (19 * golden + century - leap_centuries - lunar + 15) % 30
    leap_years, year_remainder = divmod(remainder, 4)
    weekday_adjustment = (32 + 2 * century_remainder + 2 * leap_years - epact - year_remainder) % 7
    correction = (golden + 11 * epact + 22 * weekday_adjustment) // 451
    month, day_index = divmod(epact + weekday_adjustment - 7 * correction + 114, 31)
    easter = day.replace(month=month, day=day_index + 1)
    return day == easter - timedelta(days=2)


def choose_date(weekday, period, now):
    # Choose the next occurrence of the weekday with time left in the requested period.
    number = WEEKDAYS.index(weekday)
    date = now.date() + timedelta(days=(number - now.weekday()) % 7)
    if date == now.date() and now.hour >= PERIODS[period][1]:
        date += timedelta(days=7)
    return date


def calendar_fields(visit_date, now):
    # Supply calendar details and the earliest possible departure for Prolog's rules.
    first_minute = 0
    if visit_date == now.date():
        first_minute = now.hour * 60 + now.minute + (1 if now.second or now.microsecond else 0)
    return {
        "year": visit_date.year,
        "month": visit_date.month,
        "day_of_month": visit_date.day,
        "days_in_month": monthrange(visit_date.year, visit_date.month)[1],
        "good_friday": "yes" if good_friday(visit_date) else "no",
        "first_minute": first_minute,
    }


def choose_schedule(prolog, interests, days, periods, now, read, select=None):
    # Offer only day and period combinations with a possible match in the knowledge base.
    slots = []
    for weekday in days:
        for period in periods:
            date_ = choose_date(weekday, period, now)
            slots.append({
                **calendar_fields(date_, now),
                "day": weekday, "time_of_day": period, "date": date_.isoformat(),
            })
    possible = query_json(prolog, "schedule_options_json", {
        "interest": interests, "slots": slots,
    })["slots"]
    if not possible:
        return None
    available_days = list(dict.fromkeys(slot["day"] for slot in possible))
    weekday = choose(PROMPTS["day"], available_days, read=read, select=select)
    matching = [slot for slot in possible if slot["day"] == weekday]
    period = choose(PROMPTS["time_of_day"], [slot["time_of_day"] for slot in matching],
                    read=read, select=select)
    return next(slot for slot in matching if slot["time_of_day"] == period)


def ask_questions(prolog, read=input, select=None):
    # Follow Prolog's next-question choices, then gather travel details for viable places.
    schema = {
        item["name"]: item["choices"] for item in query_json(prolog, "askables_json")["askables"]
    }
    interests = choose(PROMPTS["interest"], schema["interest"], multiple=True, read=read, select=select)
    now = datetime.now(BUENOS_AIRES)
    slot = choose_schedule(prolog, interests, schema["day"], schema["time_of_day"], now, read, select)
    if slot is None:
        return {}, None, []
    visit_date = date.fromisoformat(slot.pop("date"))
    answers = {**slot, "interest": interests}
    holiday_prompt = f"Is {visit_date:%A %d %B %Y} a public holiday for this visit?"
    while True:
        state = query_json(prolog, "interview_json", answers)
        key = state["next"]
        if key == "none":
            break
        prompt = holiday_prompt if key == "holiday" else PROMPTS[key]
        answers[key] = choose(prompt, schema[key], read=read, select=select)
    venues = state["candidates"]
    plan = state["plan"]
    plan["holiday_answered"] = "yes" if "holiday" in answers else "no"
    if venues:
        plan["transport"] = choose(PROMPTS["transport"], schema["transport"], read=read, select=select)
        travel_limit = read_minutes(PROMPTS["max_travel_minutes"], read, minimum=1, maximum=1440)
        plan["max_travel_minutes"] = travel_limit
        plan["max_walk_minutes"] = (
            travel_limit if plan["transport"] == "walk_only"
            else read_minutes(PROMPTS["max_walk_minutes"], read, minimum=0, maximum=travel_limit)
        )
        plan["start_place"] = read_address(read)
    return plan, visit_date, venues


def request_json(url, parameters):
    # Send a query to the city service and decode its JSON response.
    request = Request(
        f"{url}?{urlencode(parameters)}",
        headers={"User-Agent": "CS152-Buenos-Aires-Expert-System/1.0", "Accept": "application/json"},
    )
    with urlopen(request, timeout=8) as response:
        return json.load(response)


def geocode_address(address):
    # Resolve an address or intersection to the city's metre-based GKBA coordinates.
    address = re.sub(r"\s+and\s+", " y ", address, flags=re.I)
    query = re.sub(r",\s*(?:ciudad(?: aut[oó]noma)? de )?buenos aires(?:,\s*argentina)?\s*$",
                   ", CABA", address, flags=re.I)
    if "," not in query:
        query += ", CABA"
    response = request_json(USIG_GEOCODER, {
        "direccion": query, "geocodificar": "true", "srid": 97433, "maxOptions": 5,
    })
    options = {}
    for entry in response.get("direccionesNormalizadas", []):
        # A street match without an intersection or house number cannot locate the origin.
        if entry.get("tipo") not in {"calle_altura", "calle_y_calle"}:
            continue
        coordinates = entry.get("coordenadas") or {}
        try:
            point = (float(coordinates["x"]), float(coordinates["y"]))
        except (KeyError, ValueError, TypeError):
            continue
        if all(math.isfinite(axis) and axis > 0 for axis in point):
            options[point] = entry["direccion"]
    return [(label, point) for point, label in options.items()]


def choose_origin(address, read, select=None):
    # Resolve the starting address and let the user choose among ambiguous matches.
    while address:
        try:
            matches = geocode_address(address)
        except HTTP_ERRORS:
            print("The city address service is unavailable. Route results will stay unverified.")
            return None
        if len(matches) == 1:
            print("Starting point: " + matches[0][0])
            return matches[0][1]
        if len(matches) > 1:
            if select is not None:
                choice = select(
                    "Which starting address did you mean?",
                    [label for label, _ in matches],
                    False,
                )
                return matches[[label for label, _ in matches].index(choice)][1]
            print("Which starting address did you mean?")
            for index, (label, _) in enumerate(matches, 1):
                print(f"  {index}. {label}")
            answer = read("Enter an option number, or press Enter to try another address: ").strip()
            if answer.isdigit() and len(answer) == 1 and 1 <= int(answer) <= len(matches):
                return matches[int(answer) - 1][1]
        else:
            print("The city could not locate that address.")
        address = read("Enter a street and number or intersection, or press Enter to skip routing: ").strip()
    return None


def transit_walk_minutes(steps):
    # Estimate walking minutes from the distances in a detailed transit plan.
    if not isinstance(steps, list) or not all(isinstance(step, dict) for step in steps):
        return None
    if not any(step.get("type") == "Board" for step in steps):
        return None
    if not any(step.get("type") == "FinishWalking" for step in steps):
        return None
    # The detailed plan records walking before each boarding and after the
    # last ride. The top-level walk field can include duplicate metres.
    try:
        legs = [float(step["walked"]) for step in steps if step.get("type") in {"Board", "FinishWalking"}]
    except (KeyError, TypeError, ValueError):
        return None
    if all(math.isfinite(metres) and metres >= 0 for metres in legs):
        return math.ceil(sum(legs) / WALK_METRES_PER_MINUTE)
    return None


def city_routes(origin, destination, mode, walk_limit=0):
    # Fetch one-way routes and extract distance, total time, and walking time.
    mode_parameter, plan_type = ROUTE_MODES[mode]
    result_limit = 5
    response = request_json(USIG_ROUTER, {
        "origen": f"{origin[0]},{origin[1]}",
        "destino": f"{destination[0]},{destination[1]}",
        "tipo": mode_parameter, "max_results": result_limit,
        "precargar": result_limit if mode == "transit" else 0, "gml": "false",
        "opciones_caminata": max(800, math.ceil(walk_limit * WALK_METRES_PER_MINUTE)) if mode == "transit" else 800,
        "opciones_medios_colectivo": "true", "opciones_medios_subte": "true",
        "opciones_medios_tren": "true",
    })
    planning = response["planning"]
    if not isinstance(planning, list):
        raise ValueError("The city returned an invalid route list.")
    routes = set()
    found_route = False
    straight_line = math.dist(origin, destination)
    for item in planning:
        plan = json.loads(item) if isinstance(item, str) else item
        if plan.get("type") == plan_type:
            found_route = True
            try:
                minutes = float(plan["tiempo"])
            except (KeyError, ValueError, TypeError):
                continue
            if not math.isfinite(minutes) or minutes <= 0:
                continue
            minutes = math.ceil(minutes)
            try:
                metres = float(plan["traveled_distance"])
            except (KeyError, ValueError, TypeError):
                metres = 0
            if not (math.isfinite(metres) and metres > 0 and metres >= straight_line * 0.97 - 85):
                metres = None
            if mode == "walk":
                if metres is None:
                    continue
                walking = minutes
            else:
                walking = transit_walk_minutes(plan.get("plan"))
                if walking is not None and walking > minutes:
                    continue
            routes.add((metres, minutes, walking))
    if found_route and not routes:
        raise ValueError("The city returned routes without usable measurements.")
    return sorted(routes, key=lambda route: (route[1], route[2] if route[2] is not None else math.inf,
                                             route[0] if route[0] is not None else math.inf))


def lookup_routes(origin, destination, mode, walk_limit=0):
    # Handle trips to the same point and distinguish failed lookups from empty results.
    if origin == destination:
        return [(0.0, 0, 0)] if mode == "walk" else []
    try:
        return city_routes(origin, destination, mode, walk_limit)
    except ROUTE_ERRORS:
        return None


def get_routes(answers, venues, read=input, select=None):
    # Collect route estimates from the starting address for Prolog to evaluate.
    print("\nCalculating one-way routes with Buenos Aires city services…", flush=True)
    origin = choose_origin(answers["start_place"], read, select)
    if origin is None:
        return []

    # Venues can share an entrance. Look up each distinct point and mode once.
    modes = ("walk",) if answers["transport"] == "walk_only" else ("walk", "transit")
    walk_limit = answers["max_walk_minutes"]
    queries = {}
    results = []
    for venue in venues:
        if venue["routing_point"] is None:
            continue
        point = tuple(venue["routing_point"])
        for mode in modes:
            if mode == "walk" and walk_limit == 0 and point != origin:
                results.append({"id": venue["id"], "mode": mode, "status": "no_route"})
            else:
                queries.setdefault((point, mode), []).append(venue["id"])

    def lookup(key):
        # Look up one destination and mode using the shared origin and walking limit.
        point, mode = key
        return lookup_routes(origin, point, mode, walk_limit)

    with ThreadPoolExecutor(max_workers=3) as pool:
        for (point, mode), estimates in zip(queries, pool.map(lookup, queries)):
            if estimates is None:
                continue
            for venue_id in queries[point, mode]:
                route = {"id": venue_id, "mode": mode}
                if not estimates:
                    results.append({**route, "status": "no_route"})
                results.extend({**route, "status": "measured", "metres": metres, "minutes": minutes,
                                "walking_min": walking} for metres, minutes, walking in estimates)
    return results


def measure_walks(edges):
    # Fetch walking estimates for the candidate legs between itinerary stops.
    # Different venue IDs may use the same public entrance. Share the lookup.
    by_points = {}
    for edge in edges:
        points = (tuple(edge["origin"]), tuple(edge["destination"]))
        by_points.setdefault(points, []).append((edge["from"], edge["to"]))
    walks = []
    with ThreadPoolExecutor(max_workers=3) as pool:
        routes = pool.map(lambda pair: lookup_routes(*pair, "walk"), by_points)
        for points, options in zip(by_points, routes):
            for origin_id, destination_id in by_points[points]:
                walk = {"from": origin_id, "to": destination_id}
                if options:
                    walks.extend({**walk, "status": "measured", "metres": metres, "minutes": minutes}
                                 for metres, minutes, _ in options)
                else:
                    walks.append({**walk, "status": "unavailable"})
    return walks


def offer_itinerary(prolog, plan, read, select=None):
    # Ask about extra stops when feasible, then fetch the walks needed to build a plan.
    request = {**plan, "walks": []}
    options = query_json(prolog, "itinerary_json", request)
    if not options["walks"]:
        return
    if choose("Add nearby stops, including other interests, within a 1 km walk of the previous stop?",
              ["yes", "no"], read=read, select=select) == "no":
        return
    print("\nChecking walking routes between stops…", flush=True)
    # Reprioritize after each batch as measured routes make new legs reachable.
    for _ in range(3):
        if not options["walks"]:
            break
        request["walks"].extend(measure_walks(options["walks"][:16]))
        options = query_json(prolog, "itinerary_json", request)
    show_itinerary(options["itinerary"])


def price_text(centavos):
    # Format admission as free, a peso amount, or a price to check with the venue.
    if centavos is None:
        return "check venue"
    if centavos == 0:
        return "free"
    return f"ARS {centavos / 100:,.2f}".removesuffix(".00")


def clock_text(minutes):
    # Turn minutes since midnight into a 24-hour clock time.
    hour, minute = divmod(minutes, 60)
    return f"{hour:02d}:{minute:02d}"


def travel_text(route):
    # Summarize travel time with the walking portion and distance when available.
    details = [f"{route['travel_min']} min"]
    if route["mode"] == "transit":
        walking = route["walking_min"]
        details[0] += " (walking time unavailable)" if walking is None else f" including about {walking} min walking"
    if route["metres"] is not None:
        details.append(f"{route['metres'] / 1000:.2f} km")
    return ", ".join(details)


def show_itinerary(itinerary):
    # Display the selected stops, walks, waiting time, and total admission.
    if itinerary is None:
        print("No additional stop could be verified within your walking, time, and budget limits.")
        return
    print("\nWalking itinerary")
    for number, stop in enumerate(itinerary["stops"], 1):
        venue = stop["venue"]
        if number == 1:
            if venue["metres"] == 0 and venue["travel_min"] == 0:
                print(f"  {clock_text(itinerary['departed'])} Start at the first stop.")
            else:
                mode = "Walk" if venue["mode"] == "walk" else "Take public transit"
                print(f"  {clock_text(itinerary['departed'])} {mode} to the first stop. {travel_text(venue)}.")
        else:
            print(f"  Walk {stop['walk_metres'] / 1000:.2f} km ({stop['walk_min']} min).")
            if stop["wait_min"]:
                print(f"  Wait {stop['wait_min']} min before entry.")
        print(f"{number}. {clock_text(stop['arrival'])}–{clock_text(stop['finish'])}  "
              f"{venue['name']} ({venue['neighborhood']})")
        if venue["booking"] == "required":
            print("  Check tickets or reservations in advance.")
        if venue["visit_checks"]:
            print(f"  {venue['notes']}")
    admission = price_text(itinerary["cost"])
    if itinerary["unpriced"] == "yes":
        admission = "unverified" if itinerary["cost"] == 0 else f"at least {admission}"
    print(f"Total {itinerary['finished'] - itinerary['departed']} min, "
          f"{itinerary['deadline'] - itinerary['finished']} min left. Admission per adult: {admission}.")


def show_results(results, visit_date):
    # Print ranked recommendations and explain which conditional matches need verification.
    if visit_date is not None:
        print(f"\nVisit date: {visit_date:%A %d %B %Y}")
    for status, title in (("recommended", "Recommendations"), ("conditional", "Matches to verify")):
        items = [item for item in results if item["status"] == status]
        if not items:
            continue
        print(f"\n{title}")
        for item in items:
            print(f"- {item['name']} ({item['neighborhood']})")
            print(f"  Matches {LABELS.get(item['interest'], item['interest'])}.")
            if "arrival" in item:
                mode = "walking" if item["mode"] == "walk" else "public transit"
                print(f"  Arrive around {clock_text(item['arrival'])}. Estimated one-way {mode} route "
                      f"{travel_text(item)}.")
            print(f"  Visit {item['visit_min']}–{item['visit_max']} min. "
                  f"Adult visitor {price_text(item['visitor_centavos'])}, "
                  f"resident {price_text(item['resident_centavos'])}.")
            if item["pending"]:
                print("  Verify: " + ", ".join(PENDING[reason] for reason in item["pending"]))
            print(f"  {item['notes']}")
            print(f"  {item['sources'][0]}")
    if not results:
        print("No venue in the KB fits the answers and available route data.")
    elif any("arrival" in item for item in results):
        print(f"\nRoute estimates: Buenos Aires USIG. {ROUTING_SOURCE}")


def run(read=None, *, engine=None, select=None):
    # Run the full consultation and return the ranked results.
    read = input if read is None else read
    results = []
    try:
        prolog = engine if engine is not None else start_engine()
        answers, visit_date, venues = ask_questions(prolog, read, select)
        if venues:
            answers["routes"] = get_routes(answers, venues, read, select)
            results = query_json(prolog, "recommend_json", answers)["results"]
        show_results(results, visit_date)
        if any(item["status"] == "recommended" for item in results):
            offer_itinerary(prolog, answers, read, select)
    except (EOFError, KeyboardInterrupt):
        print("\nConsultation stopped.")
    return results


if __name__ == "__main__":
    run()
