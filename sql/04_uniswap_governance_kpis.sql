WITH ranked_votes AS (
    SELECT 
        proposal_id,
        voter_address,
        votes,
        SUM(votes) OVER (PARTITION BY proposal_id) AS proposal_total_votes,
        SUM(votes) OVER (
            PARTITION BY proposal_id 
            ORDER BY votes DESC, voter_address ASC 
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_votes,
        ROW_NUMBER() OVER (
            PARTITION BY proposal_id 
            ORDER BY votes DESC, voter_address ASC
        ) AS voter_rank
    FROM dao.votes
    WHERE dao_name = 'DAO: Uniswap'
      AND votes > 0
),
proposal_concentration AS (
    SELECT 
        proposal_id,
        MIN(CASE WHEN cumulative_votes > (proposal_total_votes * 0.50) THEN voter_rank END) AS nakamoto_coeff,
        MAX(CASE WHEN voter_rank <= 3 THEN cumulative_votes * 100.0 / proposal_total_votes END) AS top_3_share_pct
    FROM ranked_votes
    GROUP BY 1
)
SELECT 
    COUNT(*) AS total_proposals,
    SUM(CASE WHEN p.status = 'Executed' THEN 1 ELSE 0 END) AS executed_proposals,
    SUM(CASE WHEN p.status = 'Defeated' THEN 1 ELSE 0 END) AS defeated_proposals,
    SUM(CASE WHEN p.status = 'Canceled' THEN 1 ELSE 0 END) AS canceled_proposals,
    ROUND(SUM(CASE WHEN p.status = 'Executed' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS execution_rate_pct,
    ROUND(
        SUM(CASE WHEN p.status = 'Executed' THEN 1 ELSE 0 END) * 100.0 / 
        NULLIF(SUM(CASE WHEN p.status IN ('Executed', 'Defeated') THEN 1 ELSE 0 END), 0), 
        2
    ) AS non_canceled_execution_rate_pct,
    ROUND(AVG(CASE WHEN p.votes_total > 0 THEN p.number_of_voters END), 1) AS avg_voters_per_proposal,
    ROUND(AVG(CASE WHEN p.votes_total > 0 THEN p.votes_total / 1e6 END), 2) AS avg_votes_millions_uni,
    ROUND(AVG(pc.nakamoto_coeff), 2) AS avg_nakamoto_coefficient,
    ROUND(AVG(pc.top_3_share_pct), 2) AS avg_top_3_share_pct
FROM dao.proposals p
LEFT JOIN proposal_concentration pc 
    ON p.proposal_id = pc.proposal_id
WHERE p.dao_name = 'DAO: Uniswap'
