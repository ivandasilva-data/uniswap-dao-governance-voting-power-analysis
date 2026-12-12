# Uniswap DAO — On-Chain Governance Participation & Voting Power Concentration

![Static Badge](https://img.shields.io/badge/SQL-DuneSQL-orange) ![Static Badge](https://img.shields.io/badge/BI-Dune_Analytics-blue) ![Static Badge](https://img.shields.io/badge/Domain-DAO_Governance-purple)

> **Key Takeaway:** Historically, **5 delegate addresses** suffice to surpass 50% of cast votes in Uniswap DAO—tightening to just **2–3 addresses** across 2026 executed proposals—while low turnout has defeated unanimous upgrades below the 40M UNI quorum threshold (most recently across three Dec 2026 proposals).

## Executive Summary
On-chain governance analysis of **Uniswap DAO** on **Ethereum Mainnet** (Aug 2021 – Dec 2026) using **DuneSQL** and **Dune Analytics** to evaluate proposal outcomes, quorum dynamics, delegate participation rates, and voting power centralization across **105 on-chain governance proposals**:

* **High Execution Rate Constrained by Quorum Thresholds:** Out of **105 total proposals**, **74 were executed (70.48% overall; 83.15% across the 89 non-canceled proposals)**, **15 were defeated (14.29%)**, and **16 were canceled (15.24%)**. Voted proposals averaged **729.3 unique voter addresses** and **49.20M UNI** in cast votes—hovering just above Uniswap's **40M UNI quorum threshold**. Notably, Dec 2026 proposals (#103–#105) achieved **100% "For" approval** among active voters yet failed solely due to low turnout (**15.05M UNI**, or **1.51%** of total supply).
* **Concentrated Cast-Vote Control (Low Nakamoto Coefficient):** Across all voted proposals, Uniswap DAO exhibits a historical **average Nakamoto Coefficient of 5** (meaning 5 individual delegate addresses suffice to surpass 50% of cast votes in a proposal), while the **Top 3 voter addresses account for an average of 43.68%** of proposal voting power. In 2026 executed proposals (#96–#102), concentration tightened further to a **Nakamoto Coefficient of 2–3**, with the Top 5 addresses representing **70.31% to 89.67%** of cast votes.
* **Bifurcated Delegate Behavior (Active Stewards vs. Selective Whales):** Among the top 25 historical addresses by cumulative voting power cast across proposals, active governance stewards maintain **73%–83% participation rates** (e.g., `0x683a...6c02` voted in **70 of 86 voted proposals** with **387.11M cumulative UNI cast**), whereas large institutional whales (`14.7M–15.0M UNI` per vote) participate selectively in only **10%–19%** of proposals.

---

## Governance & Business Implications
* **Quorum Vulnerability & Voter Apathy:** Because average turnout (`49.20M UNI`) sits narrowly above the `40M UNI` quorum floor, routine protocol upgrades risk failing (`Defeated`) whenever 2–3 major delegates abstain, even with unanimous community support.
* **High Reliance on Core Stewards:** With a 2026 Nakamoto Coefficient of `2–3` on executed votes, protocol resilience depends heavily on the operational continuity and alignment of a small group of top delegated addresses.
* **Incentivizing Mid-Tier Delegation:** Because average voting power per proposal drops below the top 5 whales (with ranks 6–25 in Query 3 averaging `2M–4M UNI` per vote as reported in the query results), DAO initiatives such as delegate incentive programs should focus on mobilizing passive token holders and mid-tier delegates to broaden quorum resilience.

---

## Interactive Dune Analytics Dashboard

* **Live Dashboard:** [Explore the interactive Uniswap DAO Governance Dashboard on Dune](https://dune.com/ivan_data/uniswap-dao-governance-participation-and-voting-power-concentration)

### Protocol Governance KPIs
![Uniswap DAO Governance KPIs](images/01_governance_kpis.png)

### 1. Total Voting Power & Proposal Outcomes
![Uniswap DAO Total Voting Power & Status](images/02_voting_power_by_proposal.png)

### 2. Unique Voter Turnout Over Time
![Unique Voters per Governance Proposal](images/03_unique_voters_over_time.png)

### 3. Governance Centralization (Nakamoto Coefficient)
![Governance Centralization Over Time](images/04_nakamoto_coefficient.png)

### 4. Top 25 Delegates by Cumulative Voting Power Cast
![Top 25 Uniswap Delegates](images/05_top_delegates_voting_power.png)

---

## Key Findings & SQL Queries

### 1. Proposal Outcomes, Quorum & Voter Turnout
* **Query:** [`sql/01_uniswap_proposals_overview.sql`](sql/01_uniswap_proposals_overview.sql)
* Extracted all 105 on-chain governance proposals (`dao_name = 'DAO: Uniswap'`), parsing proposal titles from markdown descriptions and tracking voter turnout, supply participation %, and `For / Against / Abstain` vote splits.

### 2. Voting Power Centralization & Nakamoto Coefficient
* **Query:** [`sql/02_uniswap_nakamoto_coefficient.sql`](sql/02_uniswap_nakamoto_coefficient.sql)
* Ranked voters per proposal using window functions (`ROW_NUMBER()`, cumulative `SUM() OVER`) to compute the exact **Nakamoto Coefficient** (`>50%` cumulative cast vote threshold) alongside Top-1, Top-3, and Top-5 voter concentration shares.

### 3. Top 25 Delegates by Cumulative Voting Power Cast & Participation
* **Query:** [`sql/03_uniswap_top_delegates.sql`](sql/03_uniswap_top_delegates.sql)
* Ranked the top 25 voter addresses by cumulative UNI voting power cast across all voted proposals (`SUM(v.votes)`), measuring historical participation rates, average voting power per proposal, and alignment with executed outcomes.

### 4. Global DAO Governance KPIs
* **Query:** [`sql/04_uniswap_governance_kpis.sql`](sql/04_uniswap_governance_kpis.sql)
* Aggregated protocol-wide governance benchmarks (`105` proposals, `70.48%` overall execution rate / `83.15%` non-canceled, `729.3` avg. voters, `49.20M UNI` avg. turnout, `5` avg. Nakamoto Coefficient, and `43.68%` avg. Top-3 share).

---

## Tech Stack & Methodological Limitations
* **Query Engine & Visualization:** DuneSQL (Trino) over standardized `dao.proposals` and `dao.votes` tables (`dao_name = 'DAO: Uniswap'`), visualized via **Dune Analytics**.
* **Token Unit Normalization (`/ 1e6`):** In Dune's standardized `dao.proposals` and `dao.votes` schemas, vote columns (`votes`, `votes_total`) are already decimal-adjusted to standard UNI token units (18 decimals removed). Dividing by `1e6` expresses voting power in **millions of UNI** (validated against Uniswap's `40M UNI` quorum threshold).
* **Cumulative Voting Power vs. Unique Supply:** In Query 3, `cumulative_votes_millions_uni` sums voting power cast across multiple proposals (`SUM(v.votes)`), measuring **historical governance activity** rather than unique UNI tokens held by an address at a single point in time.
* **Cast-Vote Nakamoto Coefficient & Address Attribution:** The Nakamoto Coefficient is measured relative to **cast votes per proposal** (`>50%` of votes cast) rather than total circulating UNI supply (`1B UNI`). Additionally, `voter_address` represents delegated on-chain addresses rather than deduplicated individuals (institutional funds, custodians, or university clubs may operate through single or multiple delegated addresses).
* **On-Chain Scope:** Analysis covers binding on-chain Governor Bravo / v3 proposals on Ethereum Mainnet and excludes off-chain Snapshot temperature/consensus checks.
