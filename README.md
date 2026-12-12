# Uniswap DAO — On-Chain Governance Participation & Voting Power Concentration

![Static Badge](https://img.shields.io/badge/SQL-DuneSQL-orange) ![Static Badge](https://img.shields.io/badge/BI-Dune_Analytics-blue) ![Static Badge](https://img.shields.io/badge/Domain-DAO_Governance-purple)

## Executive Summary
On-chain governance analysis of **Uniswap DAO** on **Ethereum Mainnet** (Aug 2021 – Dec 2026) using **DuneSQL** and **Dune Analytics** to evaluate proposal outcomes, quorum dynamics, delegate participation rates, and voting power centralization across **105 on-chain governance proposals**:

* **High Execution Rate Constrained by Quorum Thresholds:** Out of **105 total proposals**, **74 were executed (70.48%)**, **15 were defeated (14.29%)**, and **16 were canceled (15.24%)**. Proposals averaged **729.3 unique voters** and **49.20M UNI** in total votes—just above Uniswap's **40M UNI quorum threshold**. Notably, recent Dec 2026 proposals (#103–#105) achieved **100% "For" approval** among active voters yet failed solely due to low turnout (**15.05M UNI**, or **1.51%** of total supply).
* **Concentrated Governance Control (Low Nakamoto Coefficient):** Across all voted proposals, Uniswap DAO exhibits a historical **average Nakamoto Coefficient of 5** (meaning 5 individual voter addresses suffice to surpass 50% of cast votes), while the **Top 3 voters control an average of 43.68%** of proposal voting power. In 2026 executed proposals (#96–#102), concentration tightened further to a **Nakamoto Coefficient of 2–3**, with the Top 5 voters controlling **70.31% to 89.67%** of total votes.
* **Bifurcated Delegate Behavior (Active Stewards vs. Selective Whales):** Among the top 25 historical voters by cumulative UNI cast, active governance stewards maintain over **73%–83% participation rates** (e.g., `0x683a...6c02` voted in **70 of 86 proposals** with **387.11M cumulative UNI**), whereas large institutional whales (`14.7M–15.0M UNI` per vote) participate selectively in only **10%–19%** of proposals.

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

### 4. Top 25 Delegates by Cumulative Voting Power
![Top 25 Uniswap Delegates](images/05_top_delegates_voting_power.png)

---

## Key Findings & SQL Queries

### 1. Proposal Outcomes, Quorum & Voter Turnout
* **Query:** [`sql/01_uniswap_proposals_overview.sql`](sql/01_uniswap_proposals_overview.sql)
* Extracted all 105 on-chain governance proposals (`dao_name = 'DAO: Uniswap'`), parsing proposal titles from markdown descriptions and tracking voter turnout, supply participation %, and `For / Against / Abstain` vote splits.

### 2. Voting Power Centralization & Nakamoto Coefficient
* **Query:** [`sql/02_uniswap_nakamoto_coefficient.sql`](sql/02_uniswap_nakamoto_coefficient.sql)
* Ranked voters per proposal using window functions (`ROW_NUMBER()`, cumulative `SUM() OVER`) to compute the exact **Nakamoto Coefficient** (`>50%` cumulative cast vote threshold) alongside Top-1, Top-3, and Top-5 voter concentration shares.

### 3. Top 25 Delegates by Cumulative Voting Power & Participation
* **Query:** [`sql/03_uniswap_top_delegates.sql`](sql/03_uniswap_top_delegates.sql)
* Ranked the top 25 voter addresses by cumulative UNI cast across all voted proposals, measuring historical participation rates, average voting power, and alignment with executed outcomes.

### 4. Global DAO Governance KPIs
* **Query:** [`sql/04_uniswap_governance_kpis.sql`](sql/04_uniswap_governance_kpis.sql)
* Aggregated protocol-wide governance benchmarks (`105` proposals, `70.48%` execution rate, `729.3` avg. voters, `49.20M UNI` avg. turnout, `5` avg. Nakamoto Coefficient, and `43.68%` avg. Top-3 share).

---

## Tech Stack & Methodological Limitations
* **Query Engine & Visualization:** DuneSQL (Trino) over standardized `dao.proposals` and `dao.votes` tables (`dao_name = 'DAO: Uniswap'`), visualized via **Dune Analytics**.
* **On-Chain Governance Scope:** Analysis covers binding on-chain Governor Bravo / v3 proposals on Ethereum Mainnet and excludes off-chain temperature/consensus checks conducted on Snapshot.
* **Delegated Address Attribution (`voter_address`):** Voting power reflects delegated on-chain addresses (`voter_address`) rather than individual token holders; single delegate addresses may represent pooled community delegations, institutional funds, or university governance clubs.
* **Nakamoto Coefficient Definition:** Calculated relative to **cast votes per proposal** (`>50%` of total votes cast on that proposal) rather than total circulating UNI supply.
