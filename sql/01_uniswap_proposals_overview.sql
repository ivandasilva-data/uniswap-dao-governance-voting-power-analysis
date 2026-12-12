SELECT 
    proposal_id,
    created_at,
    version,
    status,
    REGEXP_REPLACE(SPLIT_PART(description, CHR(10), 1), '^#+\s*', '') AS proposal_title,
    proposer,
    COALESCE(number_of_voters, 0) AS unique_voters,
    ROUND(COALESCE(votes_total, 0) / 1e6, 2) AS total_votes_millions_uni,
    ROUND(COALESCE(participation, 0), 2) AS supply_participation_pct,
    ROUND(COALESCE(votes_for, 0) * 100.0 / NULLIF(votes_total, 0), 2) AS pct_for,
    ROUND(COALESCE(votes_against, 0) * 100.0 / NULLIF(votes_total, 0), 2) AS pct_against,
    ROUND(COALESCE(votes_abstain, 0) * 100.0 / NULLIF(votes_total, 0), 2) AS pct_abstain
FROM dao.proposals
WHERE dao_name = 'DAO: Uniswap'
ORDER BY created_at DESC
