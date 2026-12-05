-- Запрос с WITH — группы с двумя и более назначениями за неделю.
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

-- Запрос с JOIN — преподаватель и участники каждой группы.
SELECT g.group_name, t.login AS teacher_login, l.login AS learner_login
FROM vocabulary.study_group AS g
INNER JOIN vocabulary.user_role AS tr ON tr.user_role_id = g.teacher_role_id
INNER JOIN vocabulary.app_user AS t ON t.user_id = tr.user_id
LEFT JOIN vocabulary.group_membership AS m ON m.group_id = g.group_id
LEFT JOIN vocabulary.user_role AS lr ON lr.user_role_id = m.learner_role_id
LEFT JOIN vocabulary.app_user AS l ON l.user_id = lr.user_id
ORDER BY g.group_id, l.user_id;

-- Запрос с оконными функциями — номер назначения и число дней с предыдущего.
SELECT g.group_name, s.title, a.assigned_on,
       ROW_NUMBER() OVER (
           PARTITION BY a.group_id ORDER BY a.assigned_on, a.set_id
       ) AS assignment_number,
       a.assigned_on - LAG(a.assigned_on) OVER (
           PARTITION BY a.group_id ORDER BY a.assigned_on, a.set_id
       ) AS days_since_previous
FROM vocabulary.assignment AS a
INNER JOIN vocabulary.study_group AS g ON g.group_id = a.group_id
INNER JOIN vocabulary.word_set AS s ON s.set_id = a.set_id
ORDER BY a.group_id, assignment_number;
