WITH total_proposals AS (
    SELECT COUNT(DISTINCT proposal_id) AS total_voted_proposals
    FROM dao.votes
    WHERE dao_name = 'DAO: Uniswap'
      AND votes > 0
),
delegate_stats AS (
    SELECT 
        v.voter_address,
        COUNT(DISTINCT v.proposal_id) AS proposals_voted,
        AVG(v.votes) AS avg_voting_power_uni,
        MAX(v.votes) AS max_voting_power_uni,
        SUM(v.votes) AS cumulative_votes_uni,
        SUM(CASE WHEN LOWER(v.support) = 'for' THEN 1 ELSE 0 END) AS votes_for_count,
        SUM(CASE WHEN LOWER(v.support) = 'against' THEN 1 ELSE 0 END) AS votes_against_count,
        SUM(CASE WHEN LOWER(v.support) = 'abstain' THEN 1 ELSE 0 END) AS votes_abstain_count,
        SUM(CASE WHEN p.status = 'Executed' AND LOWER(v.support) = 'for' THEN 1 ELSE 0 END) AS aligned_with_executed_count
    FROM dao.votes v
    INNER JOIN dao.proposals p 
        ON v.proposal_id = p.proposal_id 
       AND v.dao_name = p.dao_name
    WHERE v.dao_name = 'DAO: Uniswap'
      AND v.votes > 0
    GROUP BY 1
)
SELECT 
    d.voter_address,
    d.proposals_voted,
    ROUND(d.proposals_voted * 100.0 / tp.total_voted_proposals, 2) AS participation_rate_pct,
    ROUND(d.avg_voting_power_uni / 1e6, 2) AS avg_voting_power_millions_uni,
    ROUND(d.max_voting_power_uni / 1e6, 2) AS max_voting_power_millions_uni,
    ROUND(d.cumulative_votes_uni / 1e6, 2) AS cumulative_votes_millions_uni,
    d.votes_for_count,
    d.votes_against_count,
    d.votes_abstain_count,
    d.aligned_with_executed_count
FROM delegate_stats d
CROSS JOIN total_proposals tp
ORDER BY d.cumulative_votes_uni DESC
LIMIT 25
