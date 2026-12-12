# EV Charging Impact on a 400 kVA Distribution Transformer (MATLAB)

This project simulates how home Electric Vehicle (EV) charging affects a standard 400 kVA, 34.5/0.4 kV, 50 Hz, Dyn11 oil-immersed distribution transformer using MATLAB.

## What This Project Does
- Calculates the per-phase equivalent circuit using open-circuit and short-circuit test formulas (Chapman).
- Compares three 24-hour scenarios:
  - Scenario A: Normal neighborhood (no EVs)
  - Scenario B: 20 EVs charging at the same time between 18:00 and 22:00 (uncontrolled)
  - Scenario C: 20 EVs shifted to 00:00-06:00 night hours (smart charging)
- Calculates 24-hour losses, all-day efficiency, peak voltage regulation, hot-spot temperature, and estimated insulation life using IEEE Std C57.91-2011.

## Results

| Metric | Scenario A (No EV) | Scenario B (Uncontrolled EV) | Scenario C (Smart EV) |
| --- | --- | --- | --- |
| Peak Load (kVA) | 364.0 | 547.9 | 364.0 |
| Peak Loading (%) | 91.0% | 137.0% | 91.0% |
| Daily Copper Loss (kWh) | 41.94 | 60.89 | 50.27 |
| All-Day Efficiency (%) | 98.83% | 98.66% | 98.84% |
| Peak Voltage Regulation (%) | 2.71% | 3.72% | 2.71% |
| Peak Hot-Spot Temp. (C) | 98.6 | 144.9 | 98.6 |
| Estimated Life (Years) | >20.55 (Normal) | 8.4 | >20.55 (Normal) |


## How to Run
Open ev_transformer_analysis.m in MATLAB and click Run.

## References
- S. J. Chapman, Electric Machinery Fundamentals, 5th ed., McGraw-Hill, 2012.
- IEEE Std C57.91-2011.
