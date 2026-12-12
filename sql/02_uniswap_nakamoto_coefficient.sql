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
nakamoto_per_proposal AS (
    SELECT 
        proposal_id,
        MIN(CASE WHEN cumulative_votes > (proposal_total_votes * 0.50) THEN voter_rank END) AS nakamoto_coefficient,
        MAX(CASE WHEN voter_rank = 1 THEN ROUND(votes * 100.0 / proposal_total_votes, 2) END) AS top_1_voter_share_pct,
        MAX(CASE WHEN voter_rank <= 3 THEN ROUND(cumulative_votes * 100.0 / proposal_total_votes, 2) END) AS top_3_voters_share_pct,
        MAX(CASE WHEN voter_rank <= 5 THEN ROUND(cumulative_votes * 100.0 / proposal_total_votes, 2) END) AS top_5_voters_share_pct
    FROM ranked_votes
    GROUP BY 1
)
SELECT 
    p.proposal_id,
    p.created_at,
    p.status,
    COALESCE(p.number_of_voters, 0) AS total_voters,
    ROUND(COALESCE(p.votes_total, 0) / 1e6, 2) AS total_votes_millions_uni,
    n.nakamoto_coefficient,
    n.top_1_voter_share_pct,
    n.top_3_voters_share_pct,
    n.top_5_voters_share_pct
FROM dao.proposals p
INNER JOIN nakamoto_per_proposal n 
    ON p.proposal_id = n.proposal_id
WHERE p.dao_name = 'DAO: Uniswap'
ORDER BY p.created_at DESC
