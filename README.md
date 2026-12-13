# Buenos Aires Expert System

This terminal app recommends places to visit in Buenos Aires based on your interests, schedule, budget, and travel limits. It can also suggest a walking itinerary with nearby stops.

## Run the program

Run this command in a terminal from the project folder.

```bash
python3 -u ba_expert_system.py
```

Use Python 3.9 or newer. The program can download PySWIP 0.3.3 if needed and can set up SWI-Prolog automatically on macOS. On other systems, have SWI-Prolog installed and make sure `swipl` is on your PATH. An internet connection is needed for dependency downloads and live route estimates from Buenos Aires USIG.

Answer the numbered prompts in the terminal. To select multiple interests, enter their numbers separated by commas. The program lists recommendations and flags matches that still need verification.

## Project files

| File | What it does |
| --- | --- |
| [`ba_expert_system.py`](ba_expert_system.py) | Runs the terminal interview, fetches route estimates, and displays recommendations and itineraries. |
| [`ba_runtime.py`](ba_runtime.py) | Prepares SWI-Prolog and PySWIP and runs Prolog queries in a separate process. |
| [`ba_attractions.pl`](ba_attractions.pl) | Stores venue facts such as interests, opening hours, admission prices, exceptions, and locations. |
| [`ba_rules.pl`](ba_rules.pl) | Chooses relevant follow-up questions, checks user constraints, and ranks matches. |
| [`ba_itinerary.pl`](ba_itinerary.pl) | Combines nearby stops within the walking, time, and admission budget limits. |
| [`EXPERT_SYSTEM_TEST_CASES.md`](EXPERT_SYSTEM_TEST_CASES.md) | Documents four test cases and explains how to reproduce them. |
