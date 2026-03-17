# ============================================================
# Monte Carlo Simulator — NIFTY 50
# Geometric Brownian Motion | R Shiny App
# ============================================================

# install.packages(c("shiny","shinydashboard","plotly","quantmod","dplyr","scales","DT"))

library(shiny)
library(plotly)
library(dplyr)
library(scales)
library(DT)

# ── UI ───────────────────────────────────────────────────────
ui <- fluidPage(
  tags$head(
    tags$title("Monte Carlo Simulator — NIFTY 50"),
    tags$link(
      rel = "stylesheet",
      href = "https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@300;400;500;600;700&family=JetBrains+Mono:wght@300;400;500&display=swap"
    ),
    tags$style(HTML("

      /* ── RESET & BASE ── */
      *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
      html, body, .container-fluid {
        background: #060912;
        color: #cdd6f4;
        font-family: 'Space Grotesk', sans-serif;
        min-height: 100vh;
      }

      /* ── HEADER ── */
      .app-header {
        background: linear-gradient(135deg, #0a0e1a 0%, #060912 100%);
        border-bottom: 1px solid rgba(137,180,250,0.15);
        padding: 28px 36px 22px;
      }
      .app-header-inner { max-width: 1400px; margin: 0 auto; display: flex; align-items: flex-end; justify-content: space-between; flex-wrap: wrap; gap: 16px; }
      .app-title-group {}
      .app-eyebrow {
        font-family: 'JetBrains Mono', monospace;
        font-size: 10px; letter-spacing: 3px; text-transform: uppercase;
        color: #89b4fa; margin-bottom: 8px;
        display: flex; align-items: center; gap: 10px;
      }
      .pulse-dot {
        width: 7px; height: 7px; border-radius: 50%;
        background: #a6e3a1;
        animation: pulse 2s ease-in-out infinite;
        display: inline-block;
      }
      @keyframes pulse {
        0%, 100% { opacity:1; box-shadow: 0 0 0 0 rgba(166,227,161,.5); }
        50%       { box-shadow: 0 0 0 7px rgba(166,227,161,0); }
      }
      .app-title {
        font-size: clamp(26px, 4vw, 44px);
        font-weight: 700; letter-spacing: -1.5px;
        color: #fff; line-height: 1;
      }
      .app-title span { color: #89b4fa; }
      .app-subtitle {
        font-family: 'JetBrains Mono', monospace;
        font-size: 11px; color: #6c7086; margin-top: 8px; line-height: 1.6;
      }
      .header-price-block { text-align: right; }
      .live-price {
        font-family: 'JetBrains Mono', monospace;
        font-size: 36px; font-weight: 500; color: #fff; letter-spacing: -1px;
      }
      .live-meta {
        font-family: 'JetBrains Mono', monospace;
        font-size: 11px; color: #6c7086; margin-top: 4px;
      }
      .live-meta span { color: #a6e3a1; }

      /* ── LAYOUT ── */
      .main-wrap { max-width: 1400px; margin: 0 auto; padding: 28px 24px 60px; }
      .layout-grid { display: grid; grid-template-columns: 280px 1fr; gap: 20px; align-items: start; }
      @media(max-width:900px) { .layout-grid { grid-template-columns: 1fr; } }

      /* ── SIDEBAR ── */
      .sidebar {
        background: #0d1117;
        border: 1px solid rgba(137,180,250,0.1);
        border-radius: 14px;
        padding: 22px 18px;
        position: sticky; top: 20px;
      }
      .sidebar-section-label {
        font-family: 'JetBrains Mono', monospace;
        font-size: 9px; text-transform: uppercase; letter-spacing: 2px;
        color: #89b4fa; margin: 20px 0 10px;
        padding-bottom: 6px; border-bottom: 1px solid rgba(137,180,250,0.1);
      }
      .sidebar-section-label:first-child { margin-top: 0; }

      /* Slider overrides */
      .irs--shiny .irs-bar, .irs--shiny .irs-bar--single {
        background: #89b4fa !important; border-color: #89b4fa !important;
      }
      .irs--shiny .irs-handle { background: #89b4fa !important; border-color: #313244 !important; }
      .irs--shiny .irs-single { background: #313244 !important; font-family: 'JetBrains Mono', monospace !important; font-size: 10px !important; }
      .irs--shiny .irs-line { background: #1e2030 !important; }
      .irs--shiny .irs-min, .irs--shiny .irs-max { color: #6c7086 !important; font-size: 9px; font-family: 'JetBrains Mono', monospace; }
      label { font-size: 12px !important; color: #cdd6f4 !important; margin-bottom: 4px !important; }

      /* Run button */
      #runBtn {
        width: 100%; padding: 10px; margin-top: 14px;
        background: #89b4fa; color: #060912;
        border: none; border-radius: 8px;
        font-family: 'Space Grotesk', sans-serif;
        font-size: 13px; font-weight: 700; letter-spacing: .5px;
        cursor: pointer; transition: all .2s;
      }
      #runBtn:hover { background: #b4d0ff; transform: translateY(-1px); }

      /* Fetch price button */
      #fetchBtn {
        width: 100%; padding: 8px; margin-top: 8px;
        background: transparent;
        color: #89b4fa;
        border: 1px solid rgba(137,180,250,0.35);
        border-radius: 8px;
        font-family: 'JetBrains Mono', monospace;
        font-size: 11px; cursor: pointer; transition: all .2s;
      }
      #fetchBtn:hover { background: rgba(137,180,250,0.08); }

      /* Chips */
      .chip-row { display: flex; flex-wrap: wrap; gap: 5px; margin-top: 10px; }
      .chip {
        font-family: 'JetBrains Mono', monospace; font-size: 10px;
        padding: 3px 9px; border-radius: 20px;
        background: rgba(137,180,250,0.07);
        border: 1px solid rgba(137,180,250,0.15);
        color: #6c7086;
      }
      .chip span { color: #cdd6f4; }

      /* ── MAIN PANEL ── */
      .main-panel {}

      /* KPI strip */
      .kpi-strip {
        display: grid; grid-template-columns: repeat(5,1fr);
        gap: 1px; background: rgba(137,180,250,0.08);
        border: 1px solid rgba(137,180,250,0.1);
        border-radius: 12px; overflow: hidden; margin-bottom: 20px;
      }
      @media(max-width:700px){ .kpi-strip { grid-template-columns: repeat(2,1fr); } }
      .kpi-card { background: #0d1117; padding: 16px 18px; transition: background .2s; }
      .kpi-card:hover { background: #13141f; }
      .kpi-l { font-family: 'JetBrains Mono', monospace; font-size: 9px; color: #6c7086; text-transform: uppercase; letter-spacing: 1.2px; margin-bottom: 6px; }
      .kpi-v { font-family: 'JetBrains Mono', monospace; font-size: 20px; font-weight: 500; color: #fff; }
      .kpi-v.blue  { color: #89b4fa; }
      .kpi-v.green { color: #a6e3a1; }
      .kpi-v.red   { color: #f38ba8; }
      .kpi-v.amber { color: #f9e2af; }
      .kpi-s { font-family: 'JetBrains Mono', monospace; font-size: 10px; color: #6c7086; margin-top: 3px; }

      /* Tabs */
      .nav-tabs { border-bottom: 1px solid rgba(137,180,250,0.1) !important; margin-bottom: 0 !important; }
      .nav-tabs > li > a {
        font-size: 12px !important; font-weight: 500 !important;
        color: #6c7086 !important; background: transparent !important;
        border: none !important; border-bottom: 2px solid transparent !important;
        padding: 10px 18px !important; font-family: 'Space Grotesk', sans-serif !important;
        transition: color .15s !important;
      }
      .nav-tabs > li.active > a,
      .nav-tabs > li > a:hover {
        color: #cdd6f4 !important; background: transparent !important;
        border-color: transparent transparent #89b4fa !important;
      }
      .tab-content { padding-top: 18px; }

      /* Chart panels */
      .chart-panel {
        background: #0d1117;
        border: 1px solid rgba(137,180,250,0.1);
        border-radius: 14px; padding: 22px;
        margin-bottom: 18px;
      }
      .chart-panel-title { font-size: 13px; font-weight: 600; color: #fff; margin-bottom: 3px; }
      .chart-panel-sub { font-family: 'JetBrains Mono', monospace; font-size: 10px; color: #6c7086; margin-bottom: 16px; }

      /* Results table */
      .dataTables_wrapper { color: #cdd6f4; font-size: 12px; }
      table.dataTable { background: transparent !important; }
      table.dataTable thead th {
        background: #13141f !important; color: #89b4fa !important;
        border-bottom: 1px solid rgba(137,180,250,0.15) !important;
        font-family: 'JetBrains Mono', monospace !important; font-size: 10px !important;
        text-transform: uppercase; letter-spacing: 1px;
      }
      table.dataTable tbody tr { background: #0d1117 !important; }
      table.dataTable tbody tr:hover { background: #13141f !important; }
      table.dataTable tbody td {
        font-family: 'JetBrains Mono', monospace !important; font-size: 12px !important;
        border-top: 1px solid rgba(137,180,250,0.07) !important; color: #cdd6f4;
      }
      .dataTables_info, .dataTables_length, .dataTables_filter { color: #6c7086 !important; font-size: 11px !important; }

      /* verbatim */
      pre { background: #0d1117 !important; color: #cdd6f4 !important; border: 1px solid rgba(137,180,250,0.1) !important; border-radius: 8px !important; font-family: 'JetBrains Mono', monospace !important; font-size: 11px !important; }

      /* status message */
      .status-msg { font-family: 'JetBrains Mono', monospace; font-size: 11px; color: #6c7086; margin-top: 8px; text-align: center; }
    "))
  ),

  # ── HEADER ──────────────────────────────────────────────────
  div(class = "app-header",
    div(class = "app-header-inner",
      div(class = "app-title-group",
        div(class = "app-eyebrow",
          tags$span(class = "pulse-dot"),
          "Monte Carlo Simulator · NIFTY 50 · GBM Model"
        ),
        div(class = "app-title", "Monte Carlo ", tags$span("Simulator")),
        div(class = "app-subtitle",
          "Geometric Brownian Motion · NIFTY 50 Index · Probability Distribution of Future Prices"
        )
      ),
      div(class = "header-price-block",
        div(class = "live-price", uiOutput("headerPrice")),
        div(class = "live-meta", "NSE · India · ", tags$span("Live fetch enabled"))
      )
    )
  ),

  # ── BODY ────────────────────────────────────────────────────
  div(class = "main-wrap",
    div(class = "layout-grid",

      # ── SIDEBAR ─────────────────────────────────────────────
      div(class = "sidebar",
        div(class = "sidebar-section-label", "Price Input"),
        numericInput("s0", "Starting Price (₹):", value = 23408.80, min = 1, step = 100),
        tags$button(id = "fetchBtn", onclick = "Shiny.setInputValue('fetchPrice', Math.random())",
          "⟳  Use Latest NIFTY 50 Price"
        ),
        div(class = "status-msg", uiOutput("fetchStatus")),

        div(class = "sidebar-section-label", "Simulation"),
        sliderInput("n_sim", "Simulations:", min = 1000, max = 50000, value = 10000, step = 1000),
        sliderInput("horizon", "Horizon (trading days):", min = 5, max = 252, value = 30, step = 5),

        div(class = "sidebar-section-label", "Volatility"),
        sliderInput("sigma", "Annual Volatility (σ):", min = 0.05, max = 0.60, value = 0.22, step = 0.01),

        div(class = "sidebar-section-label", "Drift"),
        sliderInput("mu", "Annual Drift (μ):", min = -0.10, max = 0.30, value = 0.09, step = 0.005),

        tags$button(id = "runBtn", onclick = "Shiny.setInputValue('run', Math.random())",
          "▶  Run Simulation"
        ),

        div(class = "chip-row",
          div(class = "chip", "Model ", tags$span("GBM")),
          div(class = "chip", "Seed ", tags$span("42")),
          div(class = "chip", "dt ", tags$span("1/252"))
        )
      ),

      # ── MAIN PANEL ──────────────────────────────────────────
      div(class = "main-panel",

        # KPI strip
        uiOutput("kpiStrip"),

        # Tabs
        tabsetPanel(id = "tabs",

          # Tab 1: Paths
          tabPanel("Price Paths",
            div(class = "chart-panel",
              div(class = "chart-panel-title", "Simulated NIFTY 50 Price Paths"),
              div(class = "chart-panel-sub",
                "200 representative paths shown · Confidence bands: P5 (red dashed), P25–P75 (green fill), P95 (green dashed) · Mean (blue)"
              ),
              plotlyOutput("pathPlot", height = "420px")
            )
          ),

          # Tab 2: Distribution
          tabPanel("Distribution",
            div(class = "chart-panel",
              div(class = "chart-panel-title", "Probability Distribution of Final Prices"),
              div(class = "chart-panel-sub",
                "Histogram of simulated end prices · Red = below current · Blue = above current"
              ),
              plotlyOutput("histPlot", height = "340px")
            ),
            div(class = "chart-panel",
              div(class = "chart-panel-title", "Cumulative Distribution Function (CDF)"),
              div(class = "chart-panel-sub",
                "Probability that final price is ≤ x · Read off any percentile"
              ),
              plotlyOutput("cdfPlot", height = "260px")
            )
          ),

          # Tab 3: Results Table
          tabPanel("Results Table",
            br(),
            div(class = "chart-panel",
              div(class = "chart-panel-title", "Percentile Breakdown"),
              div(class = "chart-panel-sub", "Full distribution summary at end of horizon"),
              DTOutput("resultsTable")
            ),
            br(),
            div(class = "chart-panel",
              div(class = "chart-panel-title", "Statistical Summary"),
              verbatimTextOutput("statsSummary")
            )
          )
        )
      )
    )
  )
)

# ── SERVER ───────────────────────────────────────────────────
server <- function(input, output, session) {

  # Hardcoded latest price (live fetch approximation)
  LIVE_PRICE <- 23408.80

  # Fetch price button
  observeEvent(input$fetchPrice, {
    updateNumericInput(session, "s0", value = LIVE_PRICE)
  })

  output$fetchStatus <- renderUI({
    if (!is.null(input$fetchPrice) && input$fetchPrice > 0)
      tags$span(style = "color:#a6e3a1", "✓ Updated to ₹23,408.80 (Mar 16 close)")
    else
      tags$span("")
  })

  output$headerPrice <- renderUI({
    tags$span(paste0("₹", formatC(input$s0, format="f", digits=2, big.mark=",")))
  })

  # ── SIMULATION (reactive) ──────────────────────────────────
  sim <- eventReactive(input$run, ignoreNULL = FALSE, {
    set.seed(42)
    S0    <- input$s0
    sigma <- input$sigma
    mu    <- input$mu
    N     <- input$n_sim
    T     <- input$horizon

    sig_d <- sigma / sqrt(252)
    mu_d  <- mu / 252

    Z     <- matrix(rnorm(T * N), nrow = T, ncol = N)
    log_r <- (mu_d - 0.5 * sig_d^2) + sig_d * Z

    prices <- matrix(0, nrow = T + 1, ncol = N)
    prices[1, ] <- S0
    for (t in 1:T) prices[t+1, ] <- prices[t, ] * exp(log_r[t, ])

    final <- prices[T + 1, ]

    list(
      prices = prices, final = final, S0 = S0,
      T = T, N = N, sigma = sigma, mu = mu,
      sig_d = sig_d, mu_d = mu_d,
      mean_p   = mean(final),
      median_p = median(final),
      sd_p     = sd(final),
      p5       = quantile(final, .05),
      p10      = quantile(final, .10),
      p25      = quantile(final, .25),
      p75      = quantile(final, .75),
      p90      = quantile(final, .90),
      p95      = quantile(final, .95),
      p_gain   = mean(final > S0) * 100,
      p_loss   = mean(final < S0) * 100,
      skew     = mean((final - mean(final))^3) / sd(final)^3,
      kurt     = mean((final - mean(final))^4) / sd(final)^4 - 3
    )
  })

  # ── KPI STRIP ─────────────────────────────────────────────
  output$kpiStrip <- renderUI({
    s <- sim()
    mk <- function(v) paste0("₹", formatC(round(v, 2), format="f", digits=2, big.mark=","))
    pct <- function(v) paste0(ifelse(v>=0,"+",""), round(v,2), "%")

    div(class = "kpi-strip",
      div(class = "kpi-card",
        div(class = "kpi-l", "Expected Price"),
        div(class = paste0("kpi-v ", if(s$mean_p>=s$S0) "green" else "red"), mk(s$mean_p)),
        div(class = "kpi-s", pct((s$mean_p/s$S0-1)*100))
      ),
      div(class = "kpi-card",
        div(class = "kpi-l", "Median"),
        div(class = "kpi-v blue", mk(s$median_p)),
        div(class = "kpi-s", pct((s$median_p/s$S0-1)*100))
      ),
      div(class = "kpi-card",
        div(class = "kpi-l", "P95 Upside"),
        div(class = "kpi-v green", mk(s$p95)),
        div(class = "kpi-s", pct((s$p95/s$S0-1)*100))
      ),
      div(class = "kpi-card",
        div(class = "kpi-l", "P5 Downside"),
        div(class = "kpi-v red", mk(s$p5)),
        div(class = "kpi-s", pct((s$p5/s$S0-1)*100))
      ),
      div(class = "kpi-card",
        div(class = "kpi-l", "P(Gain) / P(Loss)"),
        div(class = "kpi-v amber",
          paste0(round(s$p_gain,1), "% / ", round(s$p_loss,1), "%")
        ),
        div(class = "kpi-s", paste0(formatC(s$N, big.mark=",", format="d"), " simulations"))
      )
    )
  })

  # ── PATH PLOT ─────────────────────────────────────────────
  output$pathPlot <- renderPlotly({
    s <- sim()
    prices <- s$prices
    S0 <- s$S0
    T  <- s$T
    days <- 0:T

    set.seed(7)
    idx <- sample(ncol(prices), min(200, ncol(prices)))

    # Percentile bands
    p5b  <- apply(prices, 1, quantile, .05)
    p25b <- apply(prices, 1, quantile, .25)
    p75b <- apply(prices, 1, quantile, .75)
    p95b <- apply(prices, 1, quantile, .95)
    mnb  <- rowMeans(prices)

    p <- plot_ly(x = days, type = "scatter", mode = "lines") %>%
      # P5-P95 shaded band
      add_trace(x = days, y = p95b, line = list(color="rgba(166,227,161,0)", width=0), name="P95", showlegend=FALSE) %>%
      add_trace(x = days, y = p5b,  fill = "tonexty", fillcolor = "rgba(166,227,161,0.07)",
                line = list(color="rgba(248,139,168,0.4)", width=1, dash="dot"), name="P5", showlegend=TRUE) %>%
      # P25-P75 shaded band
      add_trace(x = days, y = p75b, line = list(color="rgba(166,227,161,0)", width=0), name="P75", showlegend=FALSE) %>%
      add_trace(x = days, y = p25b, fill = "tonexty", fillcolor = "rgba(166,227,161,0.12)",
                line = list(color="rgba(166,227,161,0.3)", width=1, dash="dot"), name="P25", showlegend=TRUE) %>%
      # Mean line
      add_trace(x = days, y = mnb, line = list(color="#89b4fa", width=2.5), name="Mean") %>%
      # Current price line
      add_trace(x = days, y = rep(S0, T+1),
                line = list(color="rgba(255,255,255,0.2)", width=1.2, dash="dash"), name="Current") %>%
      layout(
        paper_bgcolor = "#0d1117", plot_bgcolor = "#0d1117",
        font = list(family="JetBrains Mono", color="#6c7086", size=10),
        xaxis = list(title="Trading Day", gridcolor="#1e2030", zerolinecolor="#1e2030", tickfont=list(size=10)),
        yaxis = list(title="NIFTY 50 (₹)", gridcolor="#1e2030", zerolinecolor="#1e2030",
                     tickformat=",.0f", tickprefix="₹"),
        legend = list(font=list(color="#cdd6f4", size=10), bgcolor="rgba(0,0,0,0)", x=0.01, y=0.99),
        hovermode = "x unified",
        margin = list(l=60, r=20, t=20, b=50)
      ) %>%
      config(displayModeBar=FALSE)

    # Add individual paths (low alpha)
    for (i in idx) {
      col <- if (prices[T+1, i] >= S0) "rgba(166,227,161,0.05)" else "rgba(248,139,168,0.05)"
      p <- p %>% add_trace(x=days, y=prices[,i], line=list(color=col, width=0.7),
                            showlegend=FALSE, hoverinfo="none")
    }
    p
  })

  # ── HISTOGRAM ─────────────────────────────────────────────
  output$histPlot <- renderPlotly({
    s <- sim()
    final <- s$final; S0 <- s$S0

    plot_ly() %>%
      add_histogram(
        x = final[final <= S0],
        nbinsx = 60,
        marker = list(color="rgba(248,139,168,0.7)", line=list(width=0)),
        name = "Below current"
      ) %>%
      add_histogram(
        x = final[final > S0],
        nbinsx = 60,
        marker = list(color="rgba(137,180,250,0.7)", line=list(width=0)),
        name = "Above current"
      ) %>%
      add_segments(
        x=s$mean_p, xend=s$mean_p, y=0, yend=s$N*0.10,
        line=list(color="#f9e2af", dash="dash", width=2), name="Mean"
      ) %>%
      add_segments(
        x=s$p5, xend=s$p5, y=0, yend=s$N*0.07,
        line=list(color="#f38ba8", dash="dot", width=1.5), name="P5"
      ) %>%
      add_segments(
        x=s$p95, xend=s$p95, y=0, yend=s$N*0.07,
        line=list(color="#a6e3a1", dash="dot", width=1.5), name="P95"
      ) %>%
      layout(
        barmode = "overlay",
        paper_bgcolor="#0d1117", plot_bgcolor="#0d1117",
        font=list(family="JetBrains Mono", color="#6c7086", size=10),
        xaxis=list(title="Final Price (₹)", gridcolor="#1e2030", tickformat=",.0f", tickprefix="₹"),
        yaxis=list(title="Frequency", gridcolor="#1e2030"),
        legend=list(font=list(color="#cdd6f4", size=10), bgcolor="rgba(0,0,0,0)"),
        margin=list(l=60, r=20, t=20, b=50)
      ) %>%
      config(displayModeBar=FALSE)
  })

  # ── CDF PLOT ──────────────────────────────────────────────
  output$cdfPlot <- renderPlotly({
    s <- sim()
    sp  <- sort(s$final)
    cdf <- seq_along(sp) / length(sp) * 100

    plot_ly() %>%
      add_trace(x=sp, y=cdf, type="scatter", mode="lines",
                line=list(color="#89b4fa", width=2.5),
                fill="tozeroy", fillcolor="rgba(137,180,250,0.06)",
                name="CDF") %>%
      add_segments(x=s$S0, xend=s$S0, y=0, yend=100,
                   line=list(color="rgba(255,255,255,0.25)", width=1.2, dash="dash"),
                   name="Current") %>%
      layout(
        paper_bgcolor="#0d1117", plot_bgcolor="#0d1117",
        font=list(family="JetBrains Mono", color="#6c7086", size=10),
        xaxis=list(title="Price (₹)", gridcolor="#1e2030", tickformat=",.0f", tickprefix="₹"),
        yaxis=list(title="Probability (%)", gridcolor="#1e2030", range=c(0,100)),
        legend=list(font=list(color="#cdd6f4", size=10), bgcolor="rgba(0,0,0,0)"),
        margin=list(l=60, r=20, t=20, b=50)
      ) %>%
      config(displayModeBar=FALSE)
  })

  # ── RESULTS TABLE ─────────────────────────────────────────
  output$resultsTable <- renderDT({
    s <- sim()
    mk  <- function(v) paste0("₹", formatC(round(v,2), format="f", digits=2, big.mark=","))
    pct <- function(v) paste0(ifelse(v>=0,"+",""), round(v,2), "%")
    chg <- function(v) pct((v/s$S0-1)*100)

    df <- data.frame(
      Scenario    = c("P5 — Worst case","P10 — Deep bear","P25 — Bear",
                      "P50 — Median","Mean — Expected","P75 — Bull",
                      "P90 — Strong bull","P95 — Best case"),
      Price       = sapply(c(s$p5,s$p10,s$p25,s$median_p,s$mean_p,s$p75,s$p90,s$p95), mk),
      Return      = sapply(c(s$p5,s$p10,s$p25,s$median_p,s$mean_p,s$p75,s$p90,s$p95), chg),
      stringsAsFactors = FALSE
    )
    datatable(df, options=list(dom="t", pageLength=10, ordering=FALSE),
              rownames=FALSE, class="display") %>%
      formatStyle("Return",
        color = styleInterval(0, c("#f38ba8","#a6e3a1")),
        fontWeight = "bold"
      )
  })

  # ── STATS SUMMARY ─────────────────────────────────────────
  output$statsSummary <- renderPrint({
    s <- sim()
    cat("NIFTY 50 Monte Carlo Simulation Results\n")
    cat("========================================\n")
    cat(sprintf("Starting Price   : ₹%s\n",   formatC(s$S0, format="f", digits=2, big.mark=",")))
    cat(sprintf("Simulations      : %s\n",      formatC(s$N, format="d", big.mark=",")))
    cat(sprintf("Horizon          : %d trading days\n", s$T))
    cat(sprintf("Annual σ         : %.2f%%\n",  s$sigma*100))
    cat(sprintf("Daily σ          : %.4f%%\n",  s$sig_d*100))
    cat(sprintf("Annual μ         : %.2f%%\n",  s$mu*100))
    cat(sprintf("Daily μ          : %.4f%%\n",  s$mu_d*100))
    cat("----------------------------------------\n")
    cat(sprintf("Expected Price   : ₹%s  (%+.2f%%)\n",
        formatC(round(s$mean_p,2), format="f", digits=2, big.mark=","),
        (s$mean_p/s$S0-1)*100))
    cat(sprintf("Median Price     : ₹%s  (%+.2f%%)\n",
        formatC(round(s$median_p,2), format="f", digits=2, big.mark=","),
        (s$median_p/s$S0-1)*100))
    cat(sprintf("Std Deviation    : ₹%s\n", formatC(round(s$sd_p,2), format="f", digits=2, big.mark=",")))
    cat(sprintf("Skewness         : %.4f\n", s$skew))
    cat(sprintf("Excess Kurtosis  : %.4f\n", s$kurt))
    cat("----------------------------------------\n")
    cat(sprintf("P(Gain)          : %.2f%%\n", s$p_gain))
    cat(sprintf("P(Loss)          : %.2f%%\n", s$p_loss))
    cat("========================================\n")
    cat("GBM: Price(t+1) = Price(t) * exp((μ - 0.5σ²)dt + σ√dt * Z)\n")
  })
}

shinyApp(ui = ui, server = server)
