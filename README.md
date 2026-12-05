# Equity Market Volatility & Liquidity Risk Dashboard (Tableau Public)

**Live Interactive Dashboard:** [Explore on Tableau Public](https://public.tableau.com/app/profile/md.osama.ali/viz/EquityMarketVolatilityLiquidityRiskNIFTY50/EquityMarketVolatilityLiquidityRiskNIFTY50)

![Equity Market Risk Dashboard](dashboard_preview.png)

---

### Business Question
How do abnormal intraday volume surges (Volume Z-Scores >= 2.0) and rolling volatility shifts correlate with peak-to-trough equity drawdowns across the NIFTY 50, and how can risk teams isolate high-severity outlier sessions interactively?

---

### End-to-End Workflow
1. **Data Extraction & Feature Engineering (`Python / Pandas`):** Automated ingestion of 2-year OHLCV market data (`src/prepare_tableau_extract.py`), computing 20-day rolling volatility, moving averages, cumulative peak-to-trough drawdowns, and volume Z-scores.
2. **SQL Metric Validation (`MySQL 8.0`):** Independent verification of window-function calculations (`LAG`, `AVG OVER`, `STDDEV_SAMP OVER`, running peak drawdowns) in `sql/market_kpis.sql`.
3. **Interactive Visual Analytics (`Tableau Public`):** Executive dashboard featuring cross-filtering liquidity regime scatter plots, dual-axis price/SMA overlays, and drawdown timelines.

---

### Repository Structure
```text
equity-market-risk-tableau-dashboard/
├── sql/
│   └── market_kpis.sql              # MySQL 8.0 window-function KPI validation queries
├── src/
│   └── prepare_tableau_extract.py   # Python data cleaning & feature extraction script
├── dashboard_preview.png            # High-resolution dashboard preview
├── requirements.txt
├── .gitignore
└── README.md
