ANALYZE vocabulary.assignment, vocabulary.study_group;

EXPLAIN (ANALYZE, BUFFERS)
WITH weekly_assignments AS (
    SELECT group_id, COUNT(*) AS assignment_count
    FROM vocabulary.assignment
    WHERE assigned_on >= DATE '2026-11-24'
      AND assigned_on <  DATE '2026-12-01'
    GROUP BY group_id
)
SELECT g.group_name, w.assignment_count
FROM weekly_assignments AS w
INNER JOIN vocabulary.study_group AS g ON g.group_id = w.group_id
WHERE w.assignment_count >= 2
ORDER BY w.assignment_count DESC, g.group_id;

CREATE INDEX assignment_assigned_on_group_idx
    ON vocabulary.assignment (assigned_on, group_id);

EXPLAIN (ANALYZE, BUFFERS)
WITH weekly_assignments AS (
    SELECT group_id, COUNT(*) AS assignment_count
    FROM vocabulary.assignment
    WHERE assigned_on >= DATE '2026-11-24'
      AND assigned_on <  DATE '2026-12-01'
    GROUP BY group_id
)
SELECT g.group_name, w.assignment_count
FROM weekly_assignments AS w
INNER JOIN vocabulary.study_group AS g ON g.group_id = w.group_id
WHERE w.assignment_count >= 2
ORDER BY w.assignment_count DESC, g.group_id;

DROP INDEX vocabulary.assignment_assigned_on_group_idx;
