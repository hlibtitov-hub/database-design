# CodeCLA – Database Model

Full structured description of the data model. See [`README.md`](./README.md) for the assignment summary and assumptions, and [`er-diagram.md`](./er-diagram.md) for the visual diagram.

## 1. Manager

Account that owns and manages Challenges.

| Column | Type | Constraints |
|---|---|---|
| id | integer | PK |
| first_name | varchar(100) | NOT NULL |
| last_name | varchar(100) | NOT NULL |
| email | varchar(255) | NOT NULL, UNIQUE |
| password | varchar(255) | NOT NULL |
| avatar | varchar(500) | NULL |

## 2. Coder

Account that solves Challenges and appears on the leaderboard.

| Column | Type | Constraints |
|---|---|---|
| id | integer | PK |
| first_name | varchar(100) | NOT NULL |
| last_name | varchar(100) | NOT NULL |
| email | varchar(255) | NOT NULL, UNIQUE |
| password | varchar(255) | NOT NULL |
| avatar | varchar(500) | NULL |
| description | text | NULL |
| score | numeric(10,2) | NOT NULL, DEFAULT 0 |

## 3. Challenge

A coding challenge owned by a Manager.

| Column | Type | Constraints |
|---|---|---|
| id | integer | PK |
| manager_id | integer | FK → manager(id), NOT NULL |
| title | varchar(255) | NOT NULL |
| category | varchar(100) | NOT NULL |
| description | text | NOT NULL (Markdown) |
| difficulty | varchar(10) | NOT NULL, CHECK IN ('Easy','Moderate','Hard') |

## 4. Code

The starting code definition for a Challenge — one-to-one with Challenge.

| Column | Type | Constraints |
|---|---|---|
| id | integer | PK |
| challenge_id | integer | FK → challenge(id), NOT NULL, UNIQUE |
| function_name | varchar(255) | NOT NULL |

## 5. CodeSnippet

The code content for a Code definition, organized by language.

| Column | Type | Constraints |
|---|---|---|
| id | integer | PK |
| code_id | integer | FK → code(id), NOT NULL |
| language | varchar(50) | NOT NULL |
| content | text | NOT NULL |

Constraint: UNIQUE (`code_id`, `language`).

## 6. FunctionInputDefinition

Describes one argument of the function Coders must implement.

| Column | Type | Constraints |
|---|---|---|
| id | integer | PK |
| code_id | integer | FK → code(id), NOT NULL |
| name | varchar(100) | NOT NULL |
| type | varchar(50) | NOT NULL |

## 7. TestCase

Evaluates Submissions against a predefined input/output pair.

| Column | Type | Constraints |
|---|---|---|
| id | integer | PK |
| challenge_id | integer | FK → challenge(id), NOT NULL |
| weight | numeric(3,2) | NOT NULL, CHECK (weight BETWEEN 0 AND 1) |
| expected_output | text | NOT NULL |

## 8. FunctionInputValue

A concrete named input value supplied by a TestCase.

| Column | Type | Constraints |
|---|---|---|
| id | integer | PK |
| test_case_id | integer | FK → test_case(id), NOT NULL |
| name | varchar(100) | NOT NULL |
| value | text | NOT NULL |

## 9. Submission

A Coder's graded attempt at a Challenge.

| Column | Type | Constraints |
|---|---|---|
| id | integer | PK |
| coder_id | integer | FK → coder(id), NOT NULL |
| challenge_id | integer | FK → challenge(id), NOT NULL |
| submission_time | timestamp | NOT NULL, DEFAULT now |
| passed | boolean | NOT NULL, DEFAULT false |
| final_score | numeric(5,2) | NULL |
| submitted_code | text | NOT NULL |

## Relationship summary

```
Manager  (1) ───< (N) Challenge
Challenge (1) ───  (1) Code
Code     (1) ───< (N) CodeSnippet
Code     (1) ───< (N) FunctionInputDefinition
Challenge (1) ───< (N) TestCase
TestCase (1) ───< (N) FunctionInputValue
Coder    (1) ───< (N) Submission
Challenge (1) ───< (N) Submission
```

- No many-to-many relationships exist in this domain; every relationship is 1:N except Challenge↔Code, which is 1:1.
- Deleting a Manager cascades to their Challenges (and transitively to Code, CodeSnippet, FunctionInputDefinition, TestCase, FunctionInputValue, Submission), and deleting a Coder cascades to their Submissions. This mirrors the assignment's statement that Managers "create, update, and delete" their Challenges.

## Constraints

- `manager.email` and `coder.email` are each UNIQUE within their own table.
- `challenge.difficulty` is restricted to `Easy`, `Moderate`, `Hard` via CHECK constraint (enum-like, portable across SQL dialects).
- `test_case.weight` is restricted to the range [0, 1] via CHECK constraint.
- `avatar` is nullable on both Manager and Coder (optional field).
- `code.challenge_id` is UNIQUE to enforce the 1:1 Challenge–Code relationship.
- `code_snippet(code_id, language)` is UNIQUE so a Code definition has at most one snippet per language.
- All foreign keys use `ON DELETE CASCADE` so dependent rows are cleaned up when their parent (Manager, Coder, Challenge, Code, or TestCase) is deleted.

## Normalization notes

The schema is in **Third Normal Form (3NF)**:

- **1NF**: every column holds a single atomic value; the multi-valued "code content organized by language" and "set of input values/definitions" are each split into their own child tables (`code_snippet`, `function_input_definition`, `function_input_value`) rather than stored as repeating groups or serialized lists in one column.
- **2NF**: every table uses a single-column surrogate primary key (`id`), so there are no partial-key dependencies to violate.
- **3NF**: no non-key attribute depends on another non-key attribute. For example, `challenge.difficulty` and `challenge.category` depend only on `challenge.id`, not on each other or on `manager_id`; `submission.final_score` depends only on `submission.id`, not on `coder_id` or `challenge_id`.
- Coder and Manager remain separate tables rather than a single `user` table with a discriminator column, since their attribute sets diverge (Coder-only: `description`, `score`) and merging them would force nullable columns and blur two distinct roles the assignment treats as separate entities — see [`README.md`](./README.md#assumptions) for the full rationale.
