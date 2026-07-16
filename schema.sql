-- =====================================================================
-- CodeCLA Coding Platform - Relational Schema
-- Target dialect: PostgreSQL (uses SERIAL, CHECK constraints, TIMESTAMP)
-- =====================================================================

-- -----------------------------------------------------------------
-- Manager: owns/manages Challenges
-- -----------------------------------------------------------------
CREATE TABLE manager (
    id         SERIAL PRIMARY KEY,
    first_name VARCHAR(100)  NOT NULL,
    last_name  VARCHAR(100)  NOT NULL,
    email      VARCHAR(255)  NOT NULL UNIQUE,
    password   VARCHAR(255)  NOT NULL,
    avatar     VARCHAR(500)      NULL
);

-- -----------------------------------------------------------------
-- Coder: submits Submissions, tracked on the leaderboard
-- -----------------------------------------------------------------
CREATE TABLE coder (
    id          SERIAL PRIMARY KEY,
    first_name  VARCHAR(100)   NOT NULL,
    last_name   VARCHAR(100)   NOT NULL,
    email       VARCHAR(255)   NOT NULL UNIQUE,
    password    VARCHAR(255)   NOT NULL,
    avatar      VARCHAR(500)       NULL,
    description TEXT               NULL,
    score       NUMERIC(10, 2) NOT NULL DEFAULT 0
);

-- -----------------------------------------------------------------
-- Challenge: a coding challenge created/managed by a Manager
-- -----------------------------------------------------------------
CREATE TABLE challenge (
    id          SERIAL PRIMARY KEY,
    manager_id  INTEGER      NOT NULL REFERENCES manager(id) ON DELETE CASCADE,
    title       VARCHAR(255) NOT NULL,
    category    VARCHAR(100) NOT NULL,
    description TEXT         NOT NULL, -- Markdown-formatted
    difficulty  VARCHAR(10)  NOT NULL,
    CONSTRAINT chk_challenge_difficulty CHECK (difficulty IN ('Easy', 'Moderate', 'Hard'))
);

-- -----------------------------------------------------------------
-- Code: the starting code definition for a Challenge (1:1)
-- -----------------------------------------------------------------
CREATE TABLE code (
    id            SERIAL PRIMARY KEY,
    challenge_id  INTEGER      NOT NULL UNIQUE REFERENCES challenge(id) ON DELETE CASCADE,
    function_name VARCHAR(255) NOT NULL
);

-- -----------------------------------------------------------------
-- CodeSnippet: per-language code content belonging to a Code definition
-- ("code content, organized by language")
-- -----------------------------------------------------------------
CREATE TABLE code_snippet (
    id       SERIAL PRIMARY KEY,
    code_id  INTEGER      NOT NULL REFERENCES code(id) ON DELETE CASCADE,
    language VARCHAR(50)  NOT NULL,
    content  TEXT         NOT NULL,
    CONSTRAINT uq_code_snippet_language UNIQUE (code_id, language)
);

-- -----------------------------------------------------------------
-- FunctionInputDefinition: describes one argument of the function
-- -----------------------------------------------------------------
CREATE TABLE function_input_definition (
    id      SERIAL PRIMARY KEY,
    code_id INTEGER      NOT NULL REFERENCES code(id) ON DELETE CASCADE,
    name    VARCHAR(100) NOT NULL,
    type    VARCHAR(50)  NOT NULL
);

-- -----------------------------------------------------------------
-- TestCase: evaluates Submissions against expected output
-- -----------------------------------------------------------------
CREATE TABLE test_case (
    id              SERIAL PRIMARY KEY,
    challenge_id    INTEGER        NOT NULL REFERENCES challenge(id) ON DELETE CASCADE,
    weight          NUMERIC(3, 2)  NOT NULL,
    expected_output TEXT           NOT NULL,
    CONSTRAINT chk_test_case_weight CHECK (weight >= 0 AND weight <= 1)
);

-- -----------------------------------------------------------------
-- FunctionInputValue: a named input value supplied by a TestCase
-- -----------------------------------------------------------------
CREATE TABLE function_input_value (
    id           SERIAL PRIMARY KEY,
    test_case_id INTEGER      NOT NULL REFERENCES test_case(id) ON DELETE CASCADE,
    name         VARCHAR(100) NOT NULL,
    value        TEXT         NOT NULL
);

-- -----------------------------------------------------------------
-- Submission: a Coder's graded attempt at a Challenge
-- -----------------------------------------------------------------
CREATE TABLE submission (
    id              SERIAL PRIMARY KEY,
    coder_id        INTEGER        NOT NULL REFERENCES coder(id) ON DELETE CASCADE,
    challenge_id    INTEGER        NOT NULL REFERENCES challenge(id) ON DELETE CASCADE,
    submission_time TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    passed          BOOLEAN        NOT NULL DEFAULT FALSE,
    final_score     NUMERIC(5, 2)      NULL,
    submitted_code  TEXT           NOT NULL
);

-- -----------------------------------------------------------------
-- Indexes to support foreign key lookups
-- -----------------------------------------------------------------
CREATE INDEX idx_challenge_manager_id             ON challenge (manager_id);
CREATE INDEX idx_code_snippet_code_id             ON code_snippet (code_id);
CREATE INDEX idx_function_input_definition_code_id ON function_input_definition (code_id);
CREATE INDEX idx_test_case_challenge_id           ON test_case (challenge_id);
CREATE INDEX idx_function_input_value_test_case_id ON function_input_value (test_case_id);
CREATE INDEX idx_submission_coder_id              ON submission (coder_id);
CREATE INDEX idx_submission_challenge_id          ON submission (challenge_id);
