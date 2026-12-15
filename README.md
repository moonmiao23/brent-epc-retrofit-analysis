# brent-epc-retrofit-analysis
SQL &amp; Tableau analysis of 90,426 UK Domestic EPC records (2017–2026) in the London Borough of Brent to prioritize cost-effective residential retrofits.
# Decarbonizing Brent’s Housing Stock: Domestic EPC & Retrofit Strategy (2017–2026)

## 1. Executive Summary & Business Task
This capstone project analyzes domestic Energy Performance Certificate (EPC) records and retrofit recommendations for the **London Borough of Brent** spanning **January 2017 to November 2026**. The objective is to identify high-emission residential segments, benchmark energy performance across building eras and tenures, and prioritize cost-effective retrofit interventions to guide local authority decarbonization funding and Minimum Energy Efficiency Standards (MEES) compliance.

* **Interactive Dashboard:** [View Live on Tableau Public](https://public.tableau.com/app/profile/fanfan.miao/viz/Brent_EPC_Retrofit_Dashboard/DecarbonisingBrentsHousingStockEPCRetrofitStrategy20172026)
* **Tools Used:** Google BigQuery (SQL), Tableau Public, GitHub

---

## 2. Data Sources & Methodology
* **Dataset:** UK Department for Levelling Up, Housing and Communities (DLUHC) Open EPC Data for Brent (`certificates_raw` and `recommendations_raw`, Jan 2017 – Nov 2026).
* **Data Processing (BigQuery SQL):**
  * Cleaned duplicate lodgements and standardized property types, tenure categories, and construction age bands.
  * Aggregated environmental impact metrics (`CO2_EMISSIONS_CURRENT`), current vs. potential energy efficiency scores (`CURRENT_ENERGY_EFFICIENCY` vs. `POTENTIAL_ENERGY_EFFICIENCY`), and estimated annual heating cost savings.
  * Joined `certificates_raw` and `recommendations_raw` on `LMK_KEY` to isolate top-impact measures specifically for underperforming **Band D–G** dwellings.

---

## 3. Key Analytical Findings

| Dimension | Key Finding | Strategic Implication |
| :--- | :--- | :--- |
| **EPC Distribution & Emissions** | Bands **C** (33,119) and **D** (28,974) dominate Brent's housing stock, while **Band E–G** properties emit **5.24 to 10.15 tonnes of CO2/year**—up to **5× higher** than Band C (2.06 tonnes). | Targeted retrofits on the relatively small cohort of Band E–G homes yield disproportionate carbon reductions per dwelling. |
| **Construction Era Gap** | Pre-1950 dwellings average an EPC score of **~64.1–64.3** with **£290–£299/year** in achievable heating bill savings, compared to **81.9** (£5/year saving) for post-2003 builds. | Fabric-first insulation grants should prioritize pre-1950 solid-wall and uninsulated floor stock. |
| **Tenure & Property Type** | **Houses and Bungalows** across both owner-occupied and private rented sectors show the largest efficiency uplift potential (**+19.1 to +22.9 EPC points**), comfortably crossing the Band C threshold (69+). | Private landlords of older houses represent the highest-leverage group for MEES enforcement and grant co-funding. |
| **Top D–G Retrofit Measures** | **50 mm internal/external wall insulation** and **suspended floor insulation** offer the widest applicability alongside **£485–£491/year** average heating savings for houses, while **flat roof/sloping ceiling insulation** delivers up to **£550/year**. | Prioritize fabric insulation packages over standalone lighting or control upgrades for deep bill and carbon cuts. |

---

## 4. Executive Dashboard
![Brent EPC & Retrofit Strategy Dashboard](brent_epc_dashboard.png)

---

## 5. Strategic Recommendations (Act Phase)
1. **Launch a Private Rented Sector (PRS) House Retrofit Campaign:** Focus local council outreach and ECO4/GBIS grant signposting on private landlords owning pre-1950 Band D–G houses, where average gains of **+19.1 points** lift properties straight into Band C.
2. **Prioritize Solid Wall & Floor Insulation Packages:** Bundle internal/external wall insulation with floor insulation for houses to capture **~£485–£491/year** in household bill reductions while cutting peak winter gas demand.
3. **Tailor Flat vs. House Interventions:** Deploy targeted roof/ceiling insulation and heating control upgrades for Flats and Maisonettes where external wall alterations face leasehold or structural constraints.

---

## 6. Repository Structure
* `README.md` — Project overview, methodology, key findings, and dashboard preview.
* `brent_epc_dashboard.png` — High-resolution export of the 4-panel Tableau executive dashboard.
* `sql/` — BigQuery SQL scripts used for data cleaning, aggregation, and D–G retrofit joins.
* `data/` — Aggregated summary CSV outputs powering the Tableau visualizations.
