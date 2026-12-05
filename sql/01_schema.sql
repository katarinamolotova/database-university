CREATE SCHEMA vocabulary;

CREATE TABLE vocabulary.role (
    role_code text PRIMARY KEY,
    role_name text NOT NULL UNIQUE
);

CREATE TABLE vocabulary.app_user (
    user_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    login   varchar(64) NOT NULL UNIQUE
);

CREATE TABLE vocabulary.user_role (
    user_role_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id      bigint NOT NULL REFERENCES vocabulary.app_user (user_id),
    role_code    text NOT NULL REFERENCES vocabulary.role (role_code),
    UNIQUE (user_id, role_code)
);

CREATE TABLE vocabulary.study_group (
    group_id        bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    teacher_role_id bigint NOT NULL REFERENCES vocabulary.user_role (user_role_id),
    group_name      text NOT NULL,
    description     varchar(500),
    created_at      timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (teacher_role_id, group_name)
);

CREATE TABLE vocabulary.group_membership (
    group_id        bigint NOT NULL REFERENCES vocabulary.study_group (group_id),
    learner_role_id bigint NOT NULL REFERENCES vocabulary.user_role (user_role_id),
    joined_on       date NOT NULL DEFAULT CURRENT_DATE,
    PRIMARY KEY (group_id, learner_role_id)
);

CREATE TABLE vocabulary.topic (
    topic_id   bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    topic_name text NOT NULL UNIQUE
);

CREATE TABLE vocabulary.language (
    language_code text PRIMARY KEY CHECK (language_code ~ '^[a-z]{2}$'),
    language_name text NOT NULL UNIQUE
);

CREATE TABLE vocabulary.word (
    word_id       bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    language_code text NOT NULL REFERENCES vocabulary.language (language_code),
    value         varchar(120) NOT NULL,
    UNIQUE (language_code, value)
);

CREATE TABLE vocabulary.word_pair (
    pair_id             bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    base_word_id        bigint NOT NULL REFERENCES vocabulary.word (word_id),
    translation_word_id bigint NOT NULL REFERENCES vocabulary.word (word_id),
    UNIQUE (base_word_id, translation_word_id),
    CHECK (base_word_id <> translation_word_id)
);

CREATE TABLE vocabulary.word_set (
    set_id          bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    topic_id        bigint NOT NULL REFERENCES vocabulary.topic (topic_id),
    teacher_role_id bigint NOT NULL REFERENCES vocabulary.user_role (user_role_id),
    title           text NOT NULL,
    description     varchar(500),
    created_at      timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE vocabulary.word_set_item (
    set_id  bigint NOT NULL REFERENCES vocabulary.word_set (set_id),
    pair_id bigint NOT NULL REFERENCES vocabulary.word_pair (pair_id),
    PRIMARY KEY (set_id, pair_id)
);

CREATE TABLE vocabulary.assignment (
    group_id    bigint NOT NULL REFERENCES vocabulary.study_group (group_id),
    set_id      bigint NOT NULL REFERENCES vocabulary.word_set (set_id),
    assigned_on date NOT NULL DEFAULT CURRENT_DATE,
    PRIMARY KEY (group_id, set_id)
);
