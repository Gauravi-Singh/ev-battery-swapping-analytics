# ⚡ EV Battery Swapping Network & Operational Analytics

A data analytics, machine learning, and business intelligence portfolio project analyzing an **Electric Vehicle (EV) Battery Swapping Ecosystem**. This project combines **SQL Data Engineering & Cleaning**, **Exploratory Data Analysis (EDA)**, **Python Machine Learning (Predictive Maintenance & Customer Lifetime Value)**, and an **Interactive Power BI Executive Dashboard**.

> **Note on Data:** The full dataset used in this project is available on Kaggle: [EV Swapping Dataset](https://www.kaggle.com/datasets/ruler45/ev-swapping-dataset). The datasets are synthetically generated to simulate real-world EV swapping network telematics and operational transactions. The `clv_predictions.csv` file was generated directly via Python modeling (`python_notebooks/02_clv_modeling.ipynb`).

---

## 📌 Project Overview

Electric Vehicle battery swapping infrastructure provides rapid energy replenishment for urban mobility fleets and commercial EV drivers. Managing an EV swapping network requires balancing station utilization, grid energy consumption costs, preventive battery maintenance, and customer retention.

This end-to-end project models and optimizes key operational and financial facets of an EV battery swapping network:
1. **Database Hygiene & SQL ETL**: Standardizing location identifiers, entity relationships, constraints, and data integrity across 6 core transactional tables.
2. **Exploratory SQL Analytics**: Multi-dimensional revenue analysis, station utilization against network benchmarks, city demand expansion, battery degradation metrics (State of Health loss per cycle), and net profitability modeling.
3. **Machine Learning - Predictive Maintenance**: A Random Forest classifier trained on battery telemetry (`age_in_days`, `no_of_swaps`, `no_of_charging_sessions`) to predict 30-day battery failure risk, with custom probability threshold tuning to minimize catastrophic breakdowns.
4. **Machine Learning - Customer Lifetime Value (CLV)**: Recency-based churn modeling and CLV forecasting using customer swap frequency, Average Order Value (AOV), and active tenure analysis.
5. **Geospatial Expansion & Composite Efficiency Scoring**: MinMaxScaler-normalized multi-factor station efficiency ranking (profit margin, failed swap rate, maintenance cost, charging cost) and interactive geographic mapping.
6. **Executive BI Reporting**: A Power BI dashboard (`dashboard.pbix`) delivering actionable operational insights to fleet operations, hardware maintenance, and finance teams.

---

## 🏗 System Architecture & Workflow

```mermaid
flowchart TD
    A[Synthetic Raw Data CSVs / Kaggle Dataset] --> B[SQL Database - Data Cleaning & Schema Integrity]
    B --> C[SQL Exploratory Data Analysis & Financial Modeling]
    A --> D[Python Notebook 1: Predictive Maintenance ML]
    A --> E[Python Notebook 2: CLV & Efficiency Scoring]
    D --> F[Battery Failure Prediction & Decision Thresholds]
    E --> G[Generated: clv_predictions.csv]
    E --> H[Composite Efficiency Index & Geospatial Map]
    B & C & F & G & H --> I[Power BI Executive Dashboard: dashboard.pbix]
```

---

## 📁 Repository Structure

```
.
├── data/
│   ├── stations.csv                 # Station metadata, location coordinates, & capacity
│   ├── batteries.csv                # Battery health (SOH, SOC), serials, models, & cycles
│   ├── customers.csv                # Customer demography, fleet type, & subscription plans
│   ├── charging_sessions.csv        # Battery charging telemetry & energy cost logs
│   ├── swap_transactions.csv        # Transaction logs for battery swap events
│   ├── maintenance_records.csv      # Hardware maintenance issues, costs, & repair times
│   └── clv_predictions.csv          # Output: CLV predictions derived from Python modeling
├── sql_analytics/
│   ├── cleaning_ev_data.sql         # Data cleaning, foreign key constraints & string standardization
│   └── EDA_ev_analytics.sql         # SQL queries for revenue, utilization, degradation, & profit
├── python_notebooks/
│   ├── 01_predictive_maintenance.ipynb # ML model for battery failure prediction & threshold tuning
│   └── 02_clv_modeling.ipynb           # Station profit efficiency, CLV model, & geospatial map
├── dashboard.pbix                   # Interactive Power BI Dashboard
└── README.md                        # Project documentation
```

---

## 🗃 Data Architecture & Schema

The dataset is published on Kaggle ([`ruler45/ev-swapping-dataset`](https://www.kaggle.com/datasets/ruler45/ev-swapping-dataset)) and consists of six primary transactional and dimension tables containing ~12,000 batteries, 150 stations, 50,000+ customers, and hundreds of thousands of swapping and charging events:

| Table Name | Description | Key Fields |
| :--- | :--- | :--- |
| [`stations.csv`](file:///C:/Users/sahin/Downloads/ev_swap_dataset/data/stations.csv) | Station geography & operational limits | `station_id`, `station_name`, `city`, `capacity`, `latitude`, `longitude` |
| [`batteries.csv`](file:///C:/Users/sahin/Downloads/ev_swap_dataset/data/batteries.csv) | Battery specifications & health state | `battery_id`, `battery_model`, `current_soh` (State of Health %), `current_soc`, `cycle_count`, `status` |
| [`customers.csv`](file:///C:/Users/sahin/Downloads/ev_swap_dataset/data/customers.csv) | Customer profiles & commercial fleets | `customer_id`, `customer_type`, `fleet_name`, `subscription_plan`, `joining_date` |
| [`charging_sessions.csv`](file:///C:/Users/sahin/Downloads/ev_swap_dataset/data/charging_sessions.csv) | Grid charging energy & electricity costs | `session_id`, `station_id`, `battery_id`, `start_time`, `energy_added`, `charging_cost` |
| [`swap_transactions.csv`](file:///C:/Users/sahin/Downloads/ev_swap_dataset/data/swap_transactions.csv) | Battery exchange activity logs | `swap_id`, `station_id`, `customer_id`, `old_battery_id`, `new_battery_id`, `swap_time`, `payment_amount` |
| [`maintenance_records.csv`](file:///C:/Users/sahin/Downloads/ev_swap_dataset/data/maintenance_records.csv) | Hardware issues & repair log | `maintenance_id`, `station_id`, `battery_id`, `issue_type`, `root_cause`, `repair_cost`, `reported_time`, `resolved_time` |
| [`clv_predictions.csv`](file:///C:/Users/sahin/Downloads/ev_swap_dataset/data/clv_predictions.csv) | Derived CLV & churn metrics | `customer_id`, `AOV`, `total_swaps`, `purchase_frequency`, `days_since_last_swap`, `churn_rate`, `CLV` |

---

## 🛢 SQL Analytics & Data Engineering

### 1. Data Hygiene & Cleaning ([`cleaning_ev_data.sql`](file:///C:/Users/sahin/Downloads/ev_swap_dataset/sql_analytics/cleaning_ev_data.sql))
- **String & Formatting Normalization**: Fixed inconsistent casing and naming conventions across city names (e.g., standardizing variants to `Bengaluru` and `Hyderabad`).
- **Data Integrity Constraints**: Cascading foreign keys were applied across dependent transactional tables (`swap_transactions`, `maintenance_records`, `charging_sessions`).
- **Telemetry Sanitization**: Removed invalid records exhibiting negative state of health (`current_soh < 0`), negative state of charge (`current_soc < 0`), or negative cycle counts. Standardized battery model names (`FleetMax` $\rightarrow$ `Fleet-Max`).

### 2. Exploratory Business Intelligence Querying ([`EDA_ev_analytics.sql`](file:///C:/Users/sahin/Downloads/ev_swap_dataset/sql_analytics/EDA_ev_analytics.sql))
- **Station Revenue & Network Utilization**: Calculated 30-day average daily swaps per station against the global network average to flag underutilized ($< 70\%$ avg) vs. overutilized ($> 130\%$ avg) locations.
- **Battery Health & Degradation Rate**: Calculated degradation metrics across battery models:
  $$\text{Degradation Rate} = \frac{100 - \text{SOH}}{\text{Cycle Count}}$$
  Flagged candidate batteries for retirement/refurbishment where $\text{SOH} < 71\%$ and $\text{Cycle Count} > 2,100$.
- **Station Net Profitability**: Modeled true station P&L:
  $$\text{Net Profit} = \text{Revenue}_{\text{swaps}} - (\text{Cost}_{\text{charging}} + \text{Cost}_{\text{maintenance}})$$
- **Customer Retention & Fleet Activity**: Analyzed recurring swap behavior, churned vs. active user segments, and revenue contribution breakdown by commercial fleet operator and subscription tier.

---

## 🤖 Python Machine Learning & Advanced Analytics

### 1. Predictive Battery Maintenance ([`01_predictive_maintenance.ipynb`](file:///C:/Users/sahin/Downloads/ev_swap_dataset/python_notebooks/01_predictive_maintenance.ipynb))

* **Objective**: Predict whether a battery unit will require maintenance failure intervention within a 30-day target window.
* **Feature Engineering**: Built rolling features from transaction histories prior to observation cutoff:
  - `age_in_days`: Elapsed time since battery acquisition date.
  - `no_of_swaps`: Total historical swaps performed by the battery unit.
  - `no_of_charging_sessions`: Total recharge cycles logged.
* **Handling Class Imbalance**: In real-world telematics, failures are rare (~6.2% positive class). Implemented `RandomForestClassifier(class_weight='balanced')`.
* **Decision Threshold Tuning**: 
  - Default $50\%$ decision threshold yielded high precision but missed critical battery failures (low recall).
  - Adjusted the decision probability threshold down to $10\%$. This operational trade-off accepts additional false positives (scheduled preventive inspections) to prevent high-cost field breakdowns and customer dissatisfaction.

```python
# Custom Threshold Adjustment
custom_threshold = 0.10
y_pred_adjusted = np.where(y_prob >= custom_threshold, 1, 0)
```

---

### 2. Customer Lifetime Value (CLV) & Churn Modeling ([`02_clv_modeling.ipynb`](file:///C:/Users/sahin/Downloads/ev_swap_dataset/python_notebooks/02_clv_modeling.ipynb))

* **Objective**: Quantify long-term monetary value per customer and export predictions to `clv_predictions.csv`.
* **Methodology**:
  1. **Tenure & Purchase Frequency**: Computed monthly purchase frequency ($\text{Swaps}/\text{Month}$) using true customer activity lifespan between first and last recorded swap date:
     $$\text{Lifespan Months} = \max\left(1.0, \frac{\text{Snapshot Date} - \text{First Swap Date}}{30.44}\right)$$
     $$\text{Purchase Frequency} = \frac{\text{Total Swaps}}{\text{Lifespan Months}}$$
  2. **Recency & Churn Rate**: Evaluated inactivity window ($\text{Days Since Last Swap}$). Applied a 60-day inactivity threshold bounded between $5\%$ and $100\%$:
     $$\text{Churn Rate} = \text{clip}\left(\frac{\text{Days Since Last Swap}}{60}, 0.05, 1.0\right)$$
  3. **Gross CLV Calculation**:
     $$\text{CLV} = \begin{cases} 0 & \text{if Churn Rate} = 1.0 \\ \frac{\text{AOV} \times \text{Purchase Frequency}}{\text{Churn Rate}} & \text{otherwise} \end{cases}$$

---

### 3. Station Composite Efficiency Index & Geospatial Mapping

To identify top-performing and underperforming stations, a multi-metric composite efficiency score was constructed using `MinMaxScaler`:

$$\text{Norm Margin} = \text{Scale}(\text{Profit Margin})$$
$$\text{Norm Maint} = 1 - \text{Scale}(\text{Maintenance Cost / Swap})$$
$$\text{Norm Failure} = 1 - \text{Scale}(\text{Failed Swap Rate})$$
$$\text{Norm Charge} = 1 - \text{Scale}(\text{Avg Charging Cost / Session})$$

$$\text{Efficiency Score} = \left(0.40 \cdot \text{Norm Margin} + 0.30 \cdot \text{Norm Failure} + 0.15 \cdot \text{Norm Maint} + 0.15 \cdot \text{Norm Charge}\right) \times 100$$

An interactive **Plotly Mapbox** visualization maps network demand (bubble size = total swaps) and operational efficiency (color scale = efficiency score) across Indian metro centers.

---

## 📊 Executive Power BI Dashboard (`dashboard.pbix`)

The accompanying Power BI report (`dashboard.pbix`) integrates raw transactional telematics, machine learning predictions, and financial data into interactive executive views designed for C-suite leadership, fleet operations, hardware maintenance, and financial analysts.

![Executive Operational Overview](./power_bi/Screenshot%202026-08-04%20193326.png)

---

### 1. 👥 Customer Analytics & True Retention Engine
To avoid inflated vanity metrics common in subscription and fleet business models, customer retention metrics were engineered using strict DAX filter logic rather than raw registered profile counts.

![Customer Analytics & True Retention](./power_bi/Screenshot%202026-08-05%20092440.png)

* **Dual-Gate 'True Active Customer' DAX Measure**: A strict filtering measure was built to isolate truly active accounts meeting both recency and engagement criteria:
  ```dax
  True Active Customers = 
  CALCULATE(
      DISTINCTCOUNT(customers[customer_id]),
      FILTER(
          clv_predictions,
          clv_predictions[days_since_last_swap] <= 60 &&
          clv_predictions[purchase_frequency] >= 1.0
      )
  )
  ```
  By filtering out dormant accounts (`days_since_last_swap > 60` or `purchase_frequency < 1.0`), executive leadership receives an accurate active user metric of **14K users** (down from ~50K total registered user profiles).
* **CLV Tier Distribution**: Visualizes customer distribution across Low, Medium, and High Customer Lifetime Value tiers. The dual-bar chart illustrates how the dual-gate filter strips out churned/inactive users from raw counts across each CLV tier.
* **Gig-Economy Fleet Dominance**: The Customer Type distribution donut chart reveals that commercial delivery fleets (**BigBasket 12.73%**, **Zomato 12.49%**, **Blinkit 12.38%**, **Zepto 12.37%**, **Porter 12.33%**, **Swiggy 12.31%**, **Amazon 11.89%**, **Shadowfax 11.86%**) comprise **~98.37%** of all active customers, while individual retail users represent only **1.63%**. This proves gig-economy workers are the core high-value demographic driving network utilization.

---

### 2. 🎛️ Interactive Financial Scenario Engine (What-If Analysis)
To enable real-time risk simulation and stress-testing for executive leadership, the dashboard incorporates dynamic What-If parameters powered by disconnected DAX parameter tables.

![Financial Scenario Engine & Price Elasticity Matrix](./power_bi/Screenshot%202026-08-07%20084319.png)

* **Disconnected Parameter Tables**: Built using the DAX `GENERATESERIES` function to create independent UI sliders without direct table relationships:
  ```dax
  Electricity Cost Adjustment % = GENERATESERIES(-0.50, 0.50, 0.05)
  Maintenance Cost Adjustment % = GENERATESERIES(-0.50, 0.50, 0.05)
  ```
* **Dynamic OPEX & Profit DAX Measures**: Real-time DAX measures calculate adjusted cost structures and simulated bottom-line profitability based on user slider inputs:
  ```dax
  Simulated Charging Cost = 
  SUM(charging_sessions[charging_cost]) * (1 + [Electricity Cost Adjustment % Value])

  Simulated Maintenance Cost = 
  SUM(maintenance_records[repair_cost]) * (1 + [Maintenance Cost Adjustment % Value])

  Simulated Gross Profit = 
  [Total Revenue] - ([Simulated Charging Cost] + [Simulated Maintenance Cost])
  ```
* **Executive Impact**: C-suite leadership can dynamically adjust sliders for energy tariffs and maintenance expenses (e.g., testing a 10% cost reduction) to see immediate recalculations of `Simulated Gross Profit` (e.g., reaching **₹15.99M**), allowing rapid financial stress-testing under changing operational conditions.

---

### 3. 📈 Price Elasticity of Demand Matrix
A matrix visual provides strategic pricing guidance by modeling price elasticity against customer drop-off.

* **Elasticity Simulation Logic**: Evaluates incremental swap tariff adjustments (`Price Increase %` from 0.00 to 0.80) against an empirical churn elasticity model to output `Projected Retained Customers` and `Optimized Revenue`.
* **Conditional Formatting Heatmap**: Color-coded conditional formatting highlights revenue growth vs. drop-off zones across pricing increments.
* **Optimal Revenue 'Sweet Spot'**: The matrix identifies the exact financial optimum at a **50% price increase** (`Price Increase % = 0.50`), driving gross revenue from a **₹16.13 Cr** baseline to a peak of **₹18.15 Cr**. Beyond this threshold (e.g., at 60%–80% price hikes), customer churn acceleration outpaces price gains, collapsing optimized revenue back down to ₹17.42 Cr.

---

### 4. ⚙️ Operations, Station Profitability & Hardware Telematics

![Station Performance & City Net Profitability](./power_bi/Screenshot%202026-08-04%20193337.png)

* **Volume vs. Profitability Paradox**: City-level operational drill-downs reveal that high swap volume does not always translate to high net profit. For example, **Delhi** generates high top-line revenue (~₹23.5M), but suffers negative net margins due to elevated municipal hardware maintenance costs (**₹12.0M**) and unoptimized charging expenses.
* **Hardware Reliability & Predictive ML Integration**: 

![Operations & Hardware Reliability](./power_bi/Screenshot%202026-08-04%20195946.png)

Monitors network failure rates (**2.63% Failure Rate**, **38.00 Swaps per Failure**, **87.86 Hours MTTR**) and root causes (*Battery degradation after prolonged usage* ~5.6K incidents; *Excessive charging cycles* ~3.7K incidents). Operationalizing the Python Random Forest model by lowering the decision probability threshold to **10%** balances the cost of false-positive station inspections against preventing high-cost field breakdowns and stranded commercial drivers.

---

## 🚀 How to Run & Reproduce

### 1. Database Setup & SQL Execution
1. Download the full dataset from Kaggle: [EV Swapping Dataset](https://www.kaggle.com/datasets/ruler45/ev-swapping-dataset) or use the local `data/` directory.
2. Import data files from `data/` into your SQL database instance (MySQL / PostgreSQL).
3. Execute `sql_analytics/cleaning_ev_data.sql` to clean city strings, establish foreign key constraints, and remove invalid rows.
4. Run `sql_analytics/EDA_ev_analytics.sql` to execute operational analysis queries.

### 2. Python Environment & Modeling
1. Install required Python packages:
   ```bash
   pip install pandas numpy scikit-learn plotly
   ```
2. Open and run Jupyter notebooks in `python_notebooks/`:
   - Run `01_predictive_maintenance.ipynb` for battery failure predictions and threshold evaluation.
   - Run `02_clv_modeling.ipynb` to calculate CLV metrics, export `data/clv_predictions.csv`, and render the interactive station efficiency map.

### 3. Power BI Dashboard
1. Open `dashboard.pbix` in Power BI Desktop.
2. Update data source file paths if required to point to your local `data/` folder directory.

---

## 💡 Key Business Insights

1. **Strategic Pricing & Revenue Maximization**: Price elasticity modeling proves that a 50% price increase optimizes total revenue at **₹18.15 Cr** while maintaining ~10,500 retained active customers. Pricing beyond 50% triggers rapid churn that degrades gross revenue, defining an explicit upper tariff bound.
2. **Preventive ML Thresholding vs. SLA Protection**: Lowering the predictive maintenance model decision threshold to **10%** increases false-positive inspection events. However, this trade-off is financially optimal—the marginal cost of station battery checks is far lower than the SLA penalties and customer churn caused by stranded commercial drivers.
3. **Volume vs. Net Profit Realignment**: Swap throughput alone does not guarantee net margin. Stations in cities like Delhi demonstrate high gross transaction volume but negative net profitability due to unoptimized charging schedules and high maintenance costs. Operational strategy must prioritize margin optimization over volume.
4. **Gig-Economy Fleet Focus**: Over **98%** of active users belong to commercial delivery fleets (Zomato, Blinkit, BigBasket, Zepto, Porter, Swiggy, Amazon, Shadowfax). Network expansion, marketing, and battery inventory allocation should focus heavily on B2B commercial fleet hubs rather than retail individual riders (1.63%).
5. **Dynamic OPEX Resilience**: Utilizing the interactive What-If scenario engine demonstrates that a 10% reduction in grid electricity and maintenance costs turns overall network profit positive to **₹15.99M**, identifying off-peak smart grid charging as the highest-leverage operational efficiency project.

---
