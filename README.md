# 📊 Monte Carlo DCF Valuation — CipherGuard Networks
### Project Horizon | M&A Standalone Valuation Tool

> An interactive R Shiny application that values a cybersecurity target company using **Monte Carlo simulation** layered on top of a **5-year Discounted Cash Flow (DCF)** model. Built for M&A due diligence and investment analysis.

---

## 🚀 Live Demo

Deploy on [shinyapps.io](https://www.shinyapps.io/) for a shareable link:
```r
rsconnect::deployApp("R_Code.R")
```

---

## 📌 What This Project Does

Traditional DCF models produce a **single point estimate** — a false sense of precision in an uncertain world. This tool instead runs the DCF **10,000+ times**, each time drawing randomly sampled inputs, and produces a **full probability distribution** of intrinsic share prices.

**Output:** Instead of "CipherGuard is worth $19/share", you get:
- 80% confidence interval: **$10 – $28/share**
- Probability of exceeding $20: **~45%**
- Downside (P5): **~$8/share**

---

## 🧠 Methodology

### DCF Framework
```
Revenue (Year 0: $100M) 
  × (1 + Revenue Growth)^t         → Revenue_t
  × EBIT Margin                     → EBIT_t
  × (1 – Tax Rate 25%)              → NOPAT_t
  + D&A (5% of rev) – CapEx (7%) – ΔNWC (2%)  → FCFF_t
  ÷ (1 + WACC)^t                   → PV(FCFF_t)

Terminal Value = FCFF_Y5 × (1+g) / (WACC – g)
Enterprise Value = Σ PV(FCFF) + PV(Terminal Value)
Share Price = (EV – Net Debt $30M) / Shares 10M
```

### WACC (Weighted Average Cost of Capital)
```
Ke   = Rf + β × MRP     [CAPM: 4% + β × 6%]
WACC = 80% × Ke + 20% × 6.5% × (1 – 25%)
```

### Monte Carlo Inputs — Probability Distributions

| Input | Distribution | Parameters | Rationale |
|-------|-------------|-----------|-----------|
| Revenue Growth | Normal | μ = 15%, σ = 3% | Symmetric uncertainty around analyst estimate |
| EBIT Margin | Triangle | min=15%, mode=20%, max=23% | Bounded with known floor/ceiling |
| Beta (Market Risk) | Uniform | [1.1, 1.6] | Deep uncertainty — only range is known |
| Perpetuity Growth Rate | Normal | μ = 2.5%, σ = 0.5% | GDP-anchored with small uncertainty |

---

## 📂 Project Structure

```
📁 monte-carlo-dcf/
├── R_Code.R              ← Main Shiny app (all logic + UI)
├── README.md             ← This file
└── requirements.R        ← Package installation script
```

---

## ⚙️ Setup & Installation

### Prerequisites
- [R ≥ 4.0](https://cran.r-project.org/)
- [RStudio](https://posit.co/download/rstudio-desktop/) (recommended)

### Install Dependencies
```r
# Run this once in your R console
source("requirements.R")

# Or install manually:
install.packages(c(
  "shiny",       # Interactive web app framework
  "triangle",    # Triangular distribution sampling
  "ggplot2",     # Plotting (base)
  "dplyr",       # Data manipulation
  "scales",      # Number formatting
  "DT",          # Interactive data tables
  "plotly"       # Interactive charts
))
```

### Run the App
```r
# Option 1: From RStudio — click "Run App" button
# Option 2: From R console
shiny::runApp("R_Code.R")

# Option 3: From terminal
Rscript -e "shiny::runApp('R_Code.R')"
```

---

## 🖥️ App Features (5 Tabs)

### Tab 1 — Distribution
- Histogram of all simulated share prices
- Mean, P5, P95 vertical markers
- Cumulative Distribution Function (CDF) curve

### Tab 2 — Cash Flow Model
- Base-case 5-year FCFF projection table
- Annual cash flow bar chart (Revenue, EBIT, FCFF, PV(FCFF))
- Equity bridge: EV → Equity Value → Intrinsic Share Price

### Tab 3 — Sensitivity Analysis
- Heatmap 1: WACC vs Perpetuity Growth Rate → Share Price
- Heatmap 2: Revenue Growth vs EBIT Margin → Share Price
- Color scale: 🔴 value-destroying → 🟢 value-creating

### Tab 4 — Scenarios
- Bear / Base / Bull scenario comparison table
- Percentile fan chart (P5 through P95)

### Tab 5 — Statistical Summary
- Full descriptive statistics (mean, median, SD, skewness)
- Probability threshold table (P < $10, P > $15, P > $20, etc.)

---

## 🎛️ Adjustable Parameters (Sidebar)

| Parameter | Default | Range |
|-----------|---------|-------|
| Simulation Iterations | 10,000 | 1,000 – 50,000 |
| Mean Revenue Growth | 15% | 5% – 30% |
| Revenue Growth Std Dev | 3% | 1% – 8% |
| EBIT Margin (Mode) | 20% | 10% – 40% |
| EBIT Min Offset | 5% below mode | 2% – 10% |
| EBIT Max Offset | 3% above mode | 1% – 8% |
| Min Beta | 1.1 | 0.8 – 1.4 |
| Max Beta | 1.6 | 1.2 – 3.0 |
| Mean PGR | 2.5% | 1% – 5% |
| PGR Std Dev | 0.5% | 0.1% – 1% |

---

## 📐 Fixed Assumptions

| Assumption | Value |
|-----------|-------|
| Tax Rate | 25% |
| D&A | 5% of Revenue |
| CapEx | 7% of Revenue |
| ΔNWC | 2% of Revenue |
| Risk-Free Rate (Rf) | 4% |
| Market Risk Premium (MRP) | 6% |
| Cost of Debt (Rd) | 6.5% |
| Debt Weight (D/V) | 20% |
| Net Debt | $30M |
| Shares Outstanding | 10M |
| Base Revenue (Year 0) | $100M |

---

## 📊 Key Concepts Explained

**DCF (Discounted Cash Flow):** Values a company by estimating future free cash flows and discounting them back to today at the WACC rate.

**FCFF (Free Cash Flow to Firm):** Cash generated by the business available to all capital providers (debt and equity holders), after reinvestment needs.

**WACC:** The blended cost of capital — what the firm must earn to satisfy both its debt holders and shareholders.

**Terminal Value:** Captures value beyond the 5-year projection period, assuming perpetual growth at rate g.

**Monte Carlo Simulation:** Runs thousands of scenarios by randomly sampling uncertain inputs from their probability distributions, producing a distribution of outcomes rather than a single estimate.

---

## 🎓 Academic Context

This tool was developed as part of an MBA quantitative methods module at BML Munjal University. It demonstrates the application of:
- Corporate valuation (DCF)
- Risk modelling (Monte Carlo simulation)
- Statistical distributions (Normal, Triangular, Uniform)
- Interactive data visualization (R Shiny + Plotly)

---

## 📄 License

Academic use. Built with R + Shiny.

---

*Built with ❤️ using R, Shiny, and Plotly*
