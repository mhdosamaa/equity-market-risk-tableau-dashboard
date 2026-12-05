import numpy as np
import pandas as pd
import yfinance as yf


def build_tableau_dataset(ticker: str = "^NSEI", period: str = "2y", output_path: str = "equity_risk_extract.csv") -> pd.DataFrame:
    """Download OHLCV market data, compute risk and liquidity features, and export a clean Tableau CSV."""
    df = yf.download(ticker, period=period, progress=False).reset_index()
    if isinstance(df.columns, pd.MultiIndex):
        df.columns = [col[0] for col in df.columns]

    df = df.sort_values("Date").reset_index(drop=True)
    df["Ticker"] = ticker
    df["Daily_Return"] = df["Close"].pct_change()
    df["SMA_20"] = df["Close"].rolling(20).mean()
    df["Annualized_Vol_20D"] = df["Daily_Return"].rolling(20).std() * np.sqrt(252)

    running_peak = df["Close"].cummax()
    df["Drawdown_Pct"] = (df["Close"] - running_peak) / running_peak

    vol_mean = df["Volume"].rolling(20).mean()
    vol_std = df["Volume"].rolling(20).std().replace(0, np.nan)
    df["Volume_ZScore"] = (df["Volume"] - vol_mean) / vol_std

    df["Liquidity_Regime"] = np.where(
        df["Volume_ZScore"].abs() >= 2.0,
        "High-Volume Outlier (|Z| >= 2)",
        "Normal Liquidity Regime"
    )

    clean_df = df.dropna().reset_index(drop=True)
    clean_df.to_csv(output_path, index=False)
    print(f"Exported {len(clean_df)} clean rows to {output_path}")
    return clean_df


if __name__ == "__main__":
    build_tableau_dataset()
