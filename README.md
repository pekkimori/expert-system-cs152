# Buenos Aires Expert System

This expert system recommends places to visit in Buenos Aires based on your interests, schedule, budget, and travel limits. It can also suggest a walking itinerary with nearby stops. The Prolog rules decide which questions are relevant as the interview proceeds.

## Run the app

Run either command in a terminal from the project folder.

```bash
python ba_expert_system.py
# or
python ba_gui.py
```

The Tkinter GUI keeps the window responsive while Prolog and the city routing services work in the background. It presents only the next relevant question, with radio buttons or checkboxes for choices and text fields for addresses and travel limits. The terminal version remains available.

Use Python 3.9 or newer. The program can download PySWIP 0.3.3 if needed and can set up SWI-Prolog automatically on macOS. On other systems, have SWI-Prolog installed and make sure `swipl` is on your PATH. An internet connection is needed for dependency downloads and live route estimates from Buenos Aires USIG.

## Assignment alignment

| Requirement | Project evidence |
| --- | --- |
| Focus and at least eight askables | Buenos Aires attractions and walking itineraries; the interview defines 11 askables covering interests, date and time, budget, setting, origin, and travel limits. Some are asked only when relevant. |
| Online data collection | Venue facts in `ba_attractions.pl` include source URLs, schedules, prices, and notes about uncertainty. Buenos Aires USIG supplies live route estimates. Verify venue details against their cited sources before a visit. |
| Explain the decision logic | `ba_rules.pl` contains the eligibility, timing, budget, route, ranking, and itinerary rules. |
| Prolog implementation | SWI-Prolog rules are invoked from Python through PySWIP. |
| At least three test cases | `EXPERT_SYSTEM_TEST_CASES.md` documents four cases and their observed outcomes. |
| Real-world visit and group selfie | This repository does not include evidence of a group visit or a selfie. The group still needs to visit one recommended location, record how well the recommendation performed, and add its own photo/evidence to the submission. |
| Extension 2: natural-language prompts | Prompts use conversational wording and date context rather than exposing internal Prolog attribute names. |
| Extension 3: dynamic GUI | `ba_gui.py` displays only the question currently selected by the Prolog interview logic; it does not render a static checklist. |

### Decision logic

```text
Interests
   ↓
Keep only dates and arrival periods with a possible matching venue
   ↓
Apply visit duration, admission budget, preferred setting, and holiday hours
   ↓
Ask only follow-up questions that could change the candidate set
   ↓
Check live route and walking limits; rank matches
   ↓
Show confirmed recommendations separately from matches needing verification
```

| Askable answers | Effect on the result |
| --- | --- |
| Interest (one or more venue tags) | A venue must match at least one selected tag. |
| Day (Monday–Sunday) and arrival period (morning, afternoon, evening) | Only times with a possible venue schedule are offered; opening hours and dated closures are applied. |
| Time available (under 2h, under 4h, half day, full day) | The visit's minimum duration must fit within 119, 239, 360, or 480 minutes respectively. |
| Admission budget (free, low, medium, high) | Excludes known prices outside the tier; unknown prices may leave a candidate conditional. |
| Setting (indoor, outdoor, either) | Requires a compatible venue, or flags mixed/uncertain settings for confirmation. |
| Holiday (yes/no) | Applies holiday schedules and closures when the answer can affect the candidates. |
| Start address and transport preference | Requests walking and/or transit routes from the selected origin. |
| Maximum travel and walking minutes | Rejects measured routes that exceed either limit; missing route evidence is reported as conditional. |

## Project files

| File | What it does |
| --- | --- |
| [`ba_expert_system.py`](ba_expert_system.py) | Runs the terminal interview, fetches route estimates, and displays recommendations and itineraries. |
| [`ba_gui.py`](ba_gui.py) | Runs the responsive Tkinter interface and delegates the consultation to a background worker. |
| [`ba_runtime.py`](ba_runtime.py) | Prepares SWI-Prolog and PySWIP and runs Prolog queries in a separate process. |
| [`ba_attractions.pl`](ba_attractions.pl) | Stores venue facts such as interests, opening hours, admission prices, exceptions, and locations. |
| [`ba_rules.pl`](ba_rules.pl) | Chooses relevant follow-up questions, checks user constraints, and ranks matches. |
| [`ba_itinerary.pl`](ba_itinerary.pl) | Combines nearby stops within the walking, time, and admission budget limits. |
| [`EXPERT_SYSTEM_TEST_CASES.md`](EXPERT_SYSTEM_TEST_CASES.md) | Documents four test cases and explains how to reproduce them. |
