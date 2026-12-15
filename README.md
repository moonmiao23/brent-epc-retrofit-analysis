# Decarbonizing Brent’s Housing Stock: Domestic EPC & Retrofit Strategy (2017–2026)

* **Live Interactive Dashboard:** [Explore on Tableau Public](https://public.tableau.com/app/profile/fanfan.miao/viz/Brent_EPC_Retrofit_Dashboard/DecarbonisingBrentsHousingStockEPCRetrofitStrategy20172026)
* **Tech Stack:** Google BigQuery (SQL) • Tableau Public • GitHub
* **Dataset:** UK DLUHC Open Domestic EPC Data — London Borough of Brent (Jan 2017 – Nov 2026)

---

## 1. Executive Summary
This case study analyzes **90,426 domestic Energy Performance Certificate (EPC) records** and linked retrofit recommendations for the **London Borough of Brent** (2017–2026). The goal is to help local policymakers and housing stakeholders allocate decarbonization funding effectively and enforce Minimum Energy Efficiency Standards (MEES).

**Core Takeaway:** While **Bands C and D** make up the largest share of Brent’s housing stock, **Band E–G dwellings emit up to 5× more CO2 per home** (5.24–10.15 tonnes/year vs. 2.06 tonnes in Band C). Prioritizing fabric-first upgrades—specifically **50 mm internal/external wall insulation** and **suspended floor insulation**—on **pre-1950 Band D–G houses** (especially in the private rented sector) lifts average efficiency scores by **+19.1 to +22.9 points** into Band C while saving households **£485–£491/year** on heating bills.

---

## 2. Business Task & Analytical Approach
Local authorities face tight retrofit budgets and cannot subsidize every property equally. To turn raw administrative records into actionable policy guidance, I structured the analysis around four sequential questions:
1. **Baseline & Carbon Hotspots:** Which EPC bands dominate Brent’s housing stock, and where are per-dwelling CO2 emissions concentrated?
2. **Building Age Benchmark:** How sharply does energy efficiency drop in older construction eras, and how much heating bill relief is achievable?
3. **Tenure & Typology Leverage:** Which combinations of property type (House vs. Flat) and tenure (Owner-Occupied, Private Rented, Social Rented) offer the largest EPC score uplift?
4. **Intervention Prioritization:** Among Band D–G homes, which specific retrofit measures deliver the highest bill and carbon savings across Houses vs. Flats?

---

## 3. Data Preparation & Cleaning Process (BigQuery SQL)
Because the raw DLUHC dataset spans nearly a decade across two relational tables (`certificates_raw` and `recommendations_raw`), I used **Google BigQuery** to clean, deduplicate, and aggregate the data before visualization:

* **Deduplicating Repeat Lodgements:** A single property can receive multiple EPC assessments over 10 years. To avoid double-counting housing stock, I used `QUALIFY ROW_NUMBER() OVER (PARTITION BY UPRN/Address ORDER BY LODGEMENT_DATE DESC) = 1` to retain only each dwelling’s most recent certificate.
* **Standardizing Messy Categorical Fields:** Raw `CONSTRUCTION_AGE_BAND` and `TENURE` fields contained inconsistent labels, legacy sub-bands, and placeholder strings (`INVALID!`, `NO DATA!`). I consolidated these into 6 clean historical construction cohorts and 3 standardized tenure groups using `CASE` logic.
* **Type Casting & Filtering:** Cast string-formatted energy scores, CO2 figures, and heating cost fields to `FLOAT64` using `SAFE_CAST`, filtered out non-standard ratings outside A–G, and inner-joined cleaned certificates with `recommendations_raw` on `LMK_KEY` to isolate top interventions for **Band D–G** dwellings.

*(Full reproducible queries are available in [`sql/brent_epc_analysis.sql`](sql/brent_epc_analysis.sql), and aggregated outputs are stored in [`data/`](data/).)*

---

## 4. Key Findings & Executive Dashboard

![Brent EPC & Retrofit Strategy Dashboard](brent_epc_dashboard.png)

| Analytical Dimension | Key Quantitative Finding | Strategic Implication |
| :--- | :--- | :--- |
| **1. EPC Distribution & Emissions** | **Band C** (33,119) and **Band D** (28,974) represent the bulk of assessed homes, whereas **Band E–G** homes average **5.24 to 10.15 tonnes of CO2/year**—up to **5× higher** than Band C (2.06 tonnes). | Targeting the smaller tail of Band E–G properties yields disproportionate carbon abatement per pound spent. |
| **2. Construction Era Gap** | Pre-1950 homes average an EPC score of **~64.1–64.3** with **£290–£299/year** in potential heating savings, compared to **81.9** (£5/year saving) for post-2003 builds. | Grant eligibility criteria should weight pre-1950 solid-wall and uninsulated floor stock heavily. |
| **3. Tenure & Property Type** | **Houses and Bungalows** in both private rented and owner-occupied sectors show the largest efficiency uplift (**+19.1 to +22.9 EPC points**), comfortably crossing the Band C threshold (69+). | Private landlords of older houses represent the highest-leverage cohort for MEES compliance outreach. |
| **4. Top D–G Retrofit Measures** | **50 mm internal/external wall insulation** (£491/year saving) and **suspended floor insulation** (£485/year saving) lead in applicability and impact for houses, while **flat roof/sloping ceiling insulation** saves up to **£550/year**. | Prioritize fabric insulation packages over standalone lighting or control tweaks for deep bill and carbon reductions. |

---

## 5. Strategic Solutions & Trade-off Analysis
To reduce carbon emissions in pre-1950 Band D–G dwellings within constrained municipal budgets, three strategic options were evaluated:

| Strategy Option | Description | Pros | Cons |
| :--- | :--- | :--- | :--- |
| **Option A (Recommended): Targeted Fabric-First PRS Campaign** | Focus ECO4/GBIS grants and MEES enforcement on pre-1950 Band D–G Private Rented houses, bundling 50 mm internal/external wall insulation with suspended floor insulation. | • Highest EPC uplift (**+19.1 points**, moving homes straight into Band C)<br>• Delivers **£485–£491/year** in household bill cuts<br>• Concentrates public funds on highest-emitting stock | • Requires landlord engagement and upfront capital co-funding<br>• Internal wall insulation slightly reduces internal floor area |
| **Option B: Borough-Wide Light-Touch Upgrades** | Subsidize low-cost measures (LED lighting, smart heating controls, draught-proofing) across all Band D–G homes regardless of age or tenure. | • Fast rollout with minimal disruption to residents<br>• Lower upfront cost per household | • Insufficient efficiency gain to lift Band E–G homes to Band C<br>• Fails to address underlying heat loss through uninsulated solid walls |
| **Option C: Flat & Maisonette Roof/Heating Focus** | Prioritize sloping ceiling/flat roof insulation and heating controls across multi-unit apartment blocks. | • High bill savings (**up to £550/year**) for top-floor flats<br>• Avoids external facade planning hurdles | • Narrower applicability across the total housing stock<br>• Leasehold freeholder consent can delay delivery |

---

## 6. Conclusion, Key Learnings & Next Steps

### Key Takeaways & Learnings
* **Data Granularity Matters:** Deduplicating repeat lodgements by `UPRN` and segmenting by both construction era and property typology prevented inflated stock estimates and revealed that **houses and flats require fundamentally different retrofit packages**.
* **Targeted vs. Broad Allocation:** Because Band E–G homes emit up to **5× more CO2** than Band C homes, targeted fabric-first interventions outperform universal light-touch subsidies on carbon abatement per pound spent.

### Actionable Next Steps (What, Who, When)
* **Q1 (Months 1–3) — Data Targeting & Landlord Outreach:** **Brent Council Housing & Sustainability Team** to cross-reference pre-1950 Band D–G private rented properties against local landlord licensing registers and issue targeted MEES compliance & grant eligibility notices.
* **Q2–Q3 (Months 4–9) — Retrofit Delivery & Installer Partnership:** **Approved Retrofit Coordinators & Local Supply-Chain Contractors** to conduct archetype surveys and deliver bundled wall + floor insulation packages, prioritizing fuel-poor households first.
* **Q4 (Months 10–12) — Post-Retrofit Verification:** **Council Energy Data Analysts** to track newly lodged EPC certificates (`LODGEMENT_DATE` post-upgrade) to verify realized EPC band shifts toward Band C and measure actual carbon reductions.

---

## 7. Repository Structure
* `README.md` — End-to-end case study report, methodology, trade-off analysis, and dashboard preview.
* `brent_epc_dashboard.png` — High-resolution export of the 4-panel Tableau executive dashboard.
* `sql/brent_epc_analysis.sql` — BigQuery SQL script covering deduplication, cleaning, and 5 analytical aggregations.
* `data/` — Aggregated summary CSV files (`01` to `05`) powering the Tableau visualizations.
