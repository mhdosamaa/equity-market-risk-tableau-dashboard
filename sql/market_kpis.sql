CREATE DATABASE IF NOT EXISTS equity_risk_analytics;
USE equity_risk_analytics;

CREATE TABLE IF NOT EXISTS index_ohlcv (
    record_id INT AUTO_INCREMENT PRIMARY KEY,
    ticker VARCHAR(20) NOT NULL,
    trade_date DATE NOT NULL,
    open_price DECIMAL(12, 4) NOT NULL,
    high_price DECIMAL(12, 4) NOT NULL,
    low_price DECIMAL(12, 4) NOT NULL,
    close_price DECIMAL(12, 4) NOT NULL,
    volume BIGINT NOT NULL,
    UNIQUE KEY uq_ticker_date (ticker, trade_date),
    INDEX idx_trade_date (trade_date)
);

-- Validate daily returns, 20-day SMA, rolling volatility, and peak-to-trough drawdown
WITH price_metrics AS (
    SELECT
        ticker,
        trade_date,
        close_price,
        volume,
        (close_price - LAG(close_price) OVER (PARTITION BY ticker ORDER BY trade_date))
            / NULLIF(LAG(close_price) OVER (PARTITION BY ticker ORDER BY trade_date), 0) AS daily_return,
        AVG(close_price) OVER (
            PARTITION BY ticker ORDER BY trade_date ROWS BETWEEN 19 PRECEDING AND CURRENT ROW
        ) AS sma_20,
        MAX(close_price) OVER (
            PARTITION BY ticker ORDER BY trade_date ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS running_peak,
        (volume - AVG(volume) OVER (
            PARTITION BY ticker ORDER BY trade_date ROWS BETWEEN 19 PRECEDING AND CURRENT ROW
        )) / NULLIF(STDDEV_SAMP(volume) OVER (
            PARTITION BY ticker ORDER BY trade_date ROWS BETWEEN 19 PRECEDING AND CURRENT ROW
        ), 0) AS volume_zscore
    FROM index_ohlcv
)
SELECT
    ticker,
    trade_date,
    ROUND(close_price, 2) AS close_price,
    ROUND(daily_return * 100, 4) AS daily_return_pct,
    ROUND(sma_20, 2) AS sma_20,
    ROUND((close_price - running_peak) / running_peak * 100, 2) AS drawdown_pct,
    ROUND(volume_zscore, 2) AS volume_zscore,
    CASE
        WHEN ABS(volume_zscore) >= 2.0 THEN 'Liquidity Spike'
        ELSE 'Normal Liquidity'
    END AS liquidity_regime
FROM price_metrics
ORDER BY trade_date DESC;
