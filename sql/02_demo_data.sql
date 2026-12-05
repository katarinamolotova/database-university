INSERT INTO vocabulary.role (role_code, role_name) VALUES
    ('teacher', 'Преподаватель'),
    ('learner', 'Обучающийся');

INSERT INTO vocabulary.app_user (login) VALUES
    ('anna_ivanova'),
    ('mikhail_orlov'),
    ('viktoria_lebedeva'),
    ('daniil_volkov'),
    ('elena_sokolova');

INSERT INTO vocabulary.user_role (user_id, role_code) VALUES
    (1, 'teacher'), (2, 'teacher'), (3, 'learner'),
    (4, 'learner'), (5, 'learner'), (1, 'learner');

INSERT INTO vocabulary.study_group (teacher_role_id, group_name, description, created_at) VALUES
    (1, 'Английский А1', 'Стартовая группа по английскому языку', TIMESTAMPTZ '2026-10-23 17:00:00+03'),
    (1, 'Английский А2', 'Повседневная лексика и диалоги', TIMESTAMPTZ '2026-10-24 17:00:00+03'),
    (2, 'Испанский А1', 'Начальный курс испанского языка', TIMESTAMPTZ '2026-10-27 17:00:00+03'),
    (2, 'Разговорный клуб', 'Практика разговорной речи', TIMESTAMPTZ '2026-11-07 17:00:00+03');

INSERT INTO vocabulary.group_membership (group_id, learner_role_id, joined_on) VALUES
    (1, 3, DATE '2026-11-01'),
    (1, 4, DATE '2026-11-01'),
    (2, 3, DATE '2026-11-03'),
    (3, 5, DATE '2026-11-06');

INSERT INTO vocabulary.topic (topic_name) VALUES
    ('Путешествия'), ('Еда'), ('Знакомство');

INSERT INTO vocabulary.language (language_code, language_name) VALUES
    ('ru', 'Русский'), ('en', 'Английский'), ('es', 'Испанский');

INSERT INTO vocabulary.word (language_code, value) VALUES
    ('ru', 'посадочный талон'), ('en', 'boarding pass'),
    ('ru', 'багаж'), ('en', 'luggage'),
    ('ru', 'бронирование'), ('en', 'reservation'),
    ('ru', 'меню'), ('en', 'menu'),
    ('ru', 'привет'), ('es', 'hola'),
    ('ru', 'счёт'), ('es', 'la cuenta');

INSERT INTO vocabulary.word_pair (base_word_id, translation_word_id) VALUES
    (1, 2), (3, 4), (5, 6), (7, 8), (9, 10), (11, 12);

INSERT INTO vocabulary.word_set (topic_id, teacher_role_id, title, description, created_at) VALUES
    (1, 1, 'В аэропорту', 'Регистрация на рейс и багаж', TIMESTAMPTZ '2026-11-12 17:00:00+03'),
    (1, 1, 'В гостинице', 'Бронирование номера и заселение', TIMESTAMPTZ '2026-11-12 17:00:00+03'),
    (2, 1, 'В кафе', 'Меню и заказ в кафе', TIMESTAMPTZ '2026-11-13 17:00:00+03'),
    (3, 2, 'Первые фразы', 'Приветствие и знакомство на испанском языке', TIMESTAMPTZ '2026-11-14 17:00:00+03'),
    (2, 2, 'В ресторане', 'Заказ и оплата в ресторане', TIMESTAMPTZ '2026-11-14 17:00:00+03');

INSERT INTO vocabulary.word_set_item (set_id, pair_id) VALUES
    (1, 1), (1, 2), (2, 2), (2, 3), (3, 4), (4, 5), (5, 6);

INSERT INTO vocabulary.assignment (group_id, set_id, assigned_on) VALUES
    (1, 1, DATE '2026-11-20'),
    (1, 2, DATE '2026-11-25'),
    (1, 3, DATE '2026-11-27'),
    (2, 1, DATE '2026-11-26'),
    (2, 3, DATE '2026-11-26'),
    (3, 4, DATE '2026-11-24'),
    (3, 5, DATE '2026-11-29');

-- История назначений для замера индекса.
INSERT INTO vocabulary.word_set (topic_id, teacher_role_id, title, created_at)
SELECT 1, 1, 'Тестовый набор ' || n, TIMESTAMPTZ '2026-10-28 10:00:00+03'
FROM generate_series(1, 1000) AS series(n);

INSERT INTO vocabulary.assignment (group_id, set_id, assigned_on)
SELECT g.group_id, s.set_id, DATE '2026-10-29' + (s.set_id % 26)::integer
FROM vocabulary.study_group AS g
CROSS JOIN vocabulary.word_set AS s
WHERE g.group_id IN (1, 2, 3)
  AND s.title LIKE 'Тестовый набор %';
