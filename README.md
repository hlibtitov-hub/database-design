# CodeCLA – Database Design

## Assignment summary

CodeCLA is a coding platform where **Managers** create, update, and delete **Challenges**, and **Coders** solve those Challenges and submit graded **Submissions**. Each Challenge ships with a starting **Code** definition (a function name plus code content per programming language, and a set of **FunctionInputDefinitions** describing the function's arguments) and a set of **TestCases** (each with a weight, an expected output, and a set of **FunctionInputValues** used to invoke the function). This document extracts the entities, attributes, and relationships described in the assignment and models them as a relational schema, delivered as:

- [`database-design.md`](./database-design.md) – full structured description of the model, constraints, and normalization notes
- [`er-diagram.mmd`](./er-diagram.mmd) / [`er-diagram.md`](./er-diagram.md) – Mermaid ER diagram
- [`schema.sql`](./schema.sql) – relational SQL schema (PostgreSQL dialect)

## Entities

1. Manager
2. Coder
3. Challenge
4. Code
5. CodeSnippet
6. FunctionInputDefinition
7. TestCase
8. FunctionInputValue
9. Submission

## Attributes, primary keys, and foreign keys

### Manager
| Attribute | Type | Notes |
|---|---|---|
| id | PK | |
| first_name | string | required |
| last_name | string | required |
| email | string | required, **unique** |
| password | string | required |
| avatar | string | **optional** |

### Coder
| Attribute | Type | Notes |
|---|---|---|
| id | PK | |
| first_name | string | required |
| last_name | string | required |
| email | string | required, **unique** |
| password | string | required |
| avatar | string | **optional** |
| description | text | optional; lets the Coder express interests/passion |
| score | number | required; drives the leaderboard |

### Challenge
| Attribute | Type | Notes |
|---|---|---|
| id | PK | |
| manager_id | FK → Manager.id | required; the owning Manager |
| title | string | required |
| category | string | required, e.g. "data structures", "graphs" |
| description | text | required; Markdown-formatted |
| difficulty | enum | required; one of `Easy`, `Moderate`, `Hard` |

### Code
| Attribute | Type | Notes |
|---|---|---|
| id | PK | |
| challenge_id | FK → Challenge.id | required, **unique** (1:1 with Challenge) |
| function_name | string | required; name of the function Coders implement |

### CodeSnippet
| Attribute | Type | Notes |
|---|---|---|
| id | PK | |
| code_id | FK → Code.id | required |
| language | string | required |
| content | text | required; the code content for that language |

Unique constraint: (`code_id`, `language`) — a Code definition has at most one snippet per language.

### FunctionInputDefinition
| Attribute | Type | Notes |
|---|---|---|
| id | PK | |
| code_id | FK → Code.id | required |
| name | string | required; argument name |
| type | string | required; argument type |

### TestCase
| Attribute | Type | Notes |
|---|---|---|
| id | PK | |
| challenge_id | FK → Challenge.id | required |
| weight | number | required; **must be between 0 and 1** |
| expected_output | text | required |

### FunctionInputValue
| Attribute | Type | Notes |
|---|---|---|
| id | PK | |
| test_case_id | FK → TestCase.id | required |
| name | string | required; matches a FunctionInputDefinition name |
| value | text | required |

### Submission
| Attribute | Type | Notes |
|---|---|---|
| id | PK | |
| coder_id | FK → Coder.id | required; the submitting Coder |
| challenge_id | FK → Challenge.id | required; the Challenge attempted |
| submission_time | datetime | required |
| passed | boolean | required; whether grading succeeded |
| final_score | number | result of grading |
| submitted_code | text | required; the code that was submitted |

## Relationships and cardinalities

| Relationship | Cardinality | Explanation |
|---|---|---|
| Manager → Challenge | 1 : N | A Manager creates, updates, and deletes their own Challenges; each Challenge belongs to exactly one Manager. |
| Challenge → Code | 1 : 1 | Each Challenge has exactly one starting Code definition. |
| Code → CodeSnippet | 1 : N | A Code definition's content is organized by language, one CodeSnippet row per language. |
| Code → FunctionInputDefinition | 1 : N | A Code definition declares the function's arguments. |
| Challenge → TestCase | 1 : N | A Challenge is accompanied by a set of TestCases. |
| TestCase → FunctionInputValue | 1 : N | A TestCase provides the concrete input values used to invoke the function. |
| Coder → Submission | 1 : N | A Coder can create many Submissions over time. |
| Challenge → Submission | 1 : N | A Submission is always made against one specific Challenge. |

There are no many-to-many relationships in this domain — every relationship described in the assignment is a clean one-to-many (or one-to-one, for Challenge–Code), so no join/junction tables are required.

## Assumptions

The PDF is mostly explicit, but a few modeling decisions were needed where it described structure in prose rather than as discrete fields:

- **"Code content organized by language"** is modeled as a separate `CodeSnippet` entity (one row per language per Code definition) rather than a single field, since a Code definition can hold content for multiple languages simultaneously. This keeps the schema normalized instead of using a wide table or a serialized blob.
- **Coder and Manager are separate tables**, not a single `User` table with a role/discriminator column, because the PDF treats them as distinct entities with only partially overlapping attributes (Coder has `description` and `score`; Manager does not) and distinct behaviors (Manager manages Challenges, Coder makes Submissions). Email uniqueness is scoped per table since the PDF says email "should be unique for that user," which this satisfies; if the platform requires email uniqueness across both roles, that would need an application-level check or a shared `account` table.
- **`Submission.submitted_code`** is stored as a single text field (mirroring `Code.function_name` + snippet content), since the assignment does not indicate submissions are split per language the way the challenge's starting Code is.
- Numeric ID primary keys (surrogate keys) are used throughout for simplicity and portability; the PDF does not specify a key strategy.
- Timestamps (e.g., `created_at`/`updated_at`) were **not** added to Manager/Coder/Challenge, since the PDF only explicitly calls out `submission_time` on Submission — this avoids inventing fields not implied by the spec.
