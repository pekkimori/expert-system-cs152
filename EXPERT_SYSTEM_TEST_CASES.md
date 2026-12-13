# Buenos Aires expert system test cases

**Result. Four cases passed.** The consultation produced a walking itinerary, selected transit within separate travel and walking limits, kept an uncertain venue conditional, and excluded a venue on a recorded closure date.

The tests use project revision `6c0a1aa` and were documented on 13 December 2026, Buenos Aires time. Test 1 uses the supplied terminal transcript. Tests 2 and 3 ran through the Python console with live route estimates. Test 4 queried the Prolog rules with a fixed route to isolate the date exception. Live execution times are single runs with the software already available. They include address lookup, route requests, and inference. Travel times describe the proposed trip. [Buenos Aires USIG](https://usig.buenosaires.gob.ar/)

| Test | Rule exercised | Observed result | Execution time |
| --- | --- | --- | --- |
| 1. Free historical walk | Opening hours, free admission, short walking legs, and remaining time | Three stops in 80 minutes, with 39 minutes left | Unrecorded |
| 2. Museum by public transit | One-way travel limit, walking limit, and Wednesday admission | Museo Moderno via transit in 24 minutes, including about 10 minutes walking | 8.88 s |
| 3. Event with missing facts | Conditional recommendation and adaptive questions | Centro Costa Salguero required two checks before it could be recommended | 1.89 s |
| 4. Recorded closure | A date exception overrides regular hours | Bellas Artes qualified on 17 December and was excluded on 24 December | 0.58 s for both queries |

## 1. Free historical walk from Avenida Huergo

**Inputs.** History and architecture, Monday 14 December 2026, morning, under two hours, free admission, either setting, ordinary day. Start at Huergo 475, walk only, up to 30 minutes to the first stop, and accept nearby stops.

**Expected.** Recommend places with free admission and a qualifying walking route. If the user accepts extra stops, keep each walk between venues at or under 1 km and keep the itinerary within the time available.

**Observed.** The system returned five confirmed matches. The Obelisco qualified at exactly the 30-minute limit. Café Tortoni appeared under **Matches to verify** with two open questions about the visit schedule and adult admission. The selected itinerary was free.

| Time | Stop | Walk from previous point |
| --- | --- | --- |
| 08:00–08:15 | Puente de la Mujer | 10 min, 0.67 km from Huergo 475 |
| 08:27–08:47 | Plaza de Mayo | 12 min, 0.79 km |
| 09:00–09:10 | Obelisco | 13 min, 0.86 km |

**Check.** From the 07:50 departure to the 09:10 finish, the route used 35 minutes of walking and 45 minutes of visiting. Both walks between venues were within 1 km. The under-two-hours option allows 119 minutes, leaving 39 minutes.

## 2. Free museum visit by public transit

**Inputs.** Museums and art, Wednesday 16 December 2026, afternoon, half day, free admission, either setting, ordinary day. Start at Avenida del Libertador 1473, prefer public transit, allow up to 35 minutes one way and 12 minutes of walking, and decline nearby stops.

**Expected.** Recommend Museo Moderno if a route meets both time limits. Apply the Wednesday free-admission rule and respect the decision to decline a multi-stop plan.

**Observed.** Museo Moderno appeared under **Recommendations** with free admission and a 24-minute public-transit route, including about 10 minutes of walking. A separate live lookup from the same origin to the museum returned an 81-minute walking route. The consultation ended after the user declined nearby stops.

```text
- Museo Moderno (San Telmo)
  Matches Museums and art.
  Arrive around 12:00. Estimated one-way public transit route 24 min including about 10 min walking, 5.90 km.
  Visit 60–90 min. Adult visitor free, resident free.
```

**Check.** The suggested trip was 11 minutes below the total limit and about 2 minutes below the walking limit. The all-walking route exceeded both limits. Transit walking minutes are estimated from the route's walking segments at 4 km/h.

## 3. Event venue with an unverified schedule and admission

**Inputs.** Events and exhibitions, Wednesday 16 December 2026, afternoon, under four hours, free admission. Start at Avenida del Libertador 1473, walk only, up to 45 minutes one way. The system skipped the setting and holiday questions.

**Expected.** Keep Centro Costa Salguero conditional when the walking route fits but the event schedule and admission are unresolved. Skip questions that cannot change the match.

**Observed.** The 35-minute walk met the travel limit. Centro Costa Salguero was the sole result and appeared under **Matches to verify**. No confirmed recommendation or itinerary prompt appeared.

```text
- Centro Costa Salguero (Palermo)
  Matches Events and exhibitions.
  Arrive around 12:00. Estimated one-way walking route 35 min, 2.35 km.
  Visit 90–180 min. Adult visitor check venue, resident check venue.
  Verify: confirm a visit slot on the venue calendar, confirm adult visitor admission
```

**Check.** The route and 90-minute minimum visit totaled 125 minutes, within the selected time. The two unresolved facts explain why the venue remained conditional.

## 4. Bellas Artes on a recorded closure date

**Inputs.** Compare Thursday 17 December and Thursday 24 December 2026. Both requests used museums and art, an afternoon arrival, half a day, indoor setting, free admission, and the same five-minute walking route against a 20-minute limit. The holiday answer was held at `no` in both requests to isolate the explicit closure date.

**Expected.** Recommend Museo Nacional de Bellas Artes on the regular Thursday and exclude it on 24 December under the dated `closed_on/2` fact.

**Observed.** The rule-level test printed the following.

```text
2026-12-17: Bellas Artes recommended
2026-12-24: Bellas Artes excluded
Elapsed for both queries: 0.577 s
```

**Check.** Both requests provided the same feasible route. The date exception removed Bellas Artes from the results on 24 December, including from conditional matches.

## Rerun after code cleanup

All four cases passed after removing the unused `preview_json/2` predicate and moving the transport-mode selection into `get_routes()`. Tests 1–3 ran again with live routing and the original visit dates. I replayed the exact route responses against revision `6c0a1aa` and compared both the console output and the returned recommendations. Test 4 used the same two fixed-date queries in both versions. The outputs matched in all four cases.

| Test | Result on rerun | Execution time |
| --- | --- | --- |
| 1. Free historical walk | Puente de la Mujer → Plaza de Mayo → Obelisco in 80 minutes, with 39 minutes left | 4.77 s |
| 2. Museum by public transit | Free admission at Museo Moderno and 24 minutes by transit, including about 10 minutes on foot | 8.32 s |
| 3. Event with missing facts | Centro Costa Salguero remained conditional on the event schedule and admission | 2.17 s |
| 4. Recorded closure | Bellas Artes qualified on 17 December and was excluded on 24 December | 0.65 s for both queries |

On the first rerun of Test 2, the city service returned no transit options for Museo Moderno. Both versions produced identical results with that response. The live retry returned the 24-minute route shown above.

## Reproduce

For Tests 1–3, run `python -u ba_expert_system.py` from the project folder and enter the named choices above. The console picks the next occurrence of the selected weekday and queries the city service for route estimates. Later runs may use different visit dates and report different routes or times.

For Test 4, run the following from the project folder. The dates and route are fixed, so the two classifications can be checked without live routing.

```python
from ba_expert_system import query_json
from ba_runtime import start_engine

engine = start_engine()
base = {
    "day": "thursday", "time_of_day": "afternoon", "year": 2026, "month": 12,
    "days_in_month": 31, "good_friday": "no", "first_minute": 0,
    "interest": ["museum_art"], "holiday": "no", "time_available": "half_day",
    "setting": "indoor", "budget": "free", "transport": "walk_only",
    "max_travel_minutes": 20, "max_walk_minutes": 20,
    "routes": [
        {"id": "bellas_artes", "mode": "walk", "status": "measured",
         "metres": 300, "minutes": 5, "walking_min": 5},
    ],
}
for day, expected in [(17, "recommended"), (24, "excluded")]:
    results = query_json(engine, "recommend_json", {**base, "day_of_month": day})["results"]
    status = next((place["status"] for place in results if place["id"] == "bellas_artes"), "excluded")
    print(f"2026-12-{day}: Bellas Artes {status}")
    assert status == expected
```
